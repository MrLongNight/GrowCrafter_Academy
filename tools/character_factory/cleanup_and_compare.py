#!/usr/bin/env python3
"""CHAR-15D: Clean up a raw Image-to-3D GLB (seam-free decimate + UV rebake) and render a 6-panel comparison sheet.

Usage (headless Blender 4.x, 100% CPU):
  blender --background --python-exit-code 1 --python tools/character_factory/cleanup_and_compare.py -- \
    --src /path/to/char15c_apose_raw.glb \
    --ref game_assets/source/characters/c07_frau_dutt_bomberjacke/apose.jpg \
    --out /tmp/char15d/char15d_apose_clean.glb \
    --sheet /tmp/char15d/char15d_comparison_sheet.png \
    --report /tmp/char15d/cleanup_report.json \
    --target-height 1.68 \
    [--target-tris 15000] [--yaw-deg 0] [--tex-size 2048]
"""

from __future__ import annotations

import argparse
import json
import math
import subprocess
import sys
import time
from pathlib import Path

import bpy
from mathutils import Vector

sys.path.insert(0, str(Path(__file__).resolve().parent))
from face_projection_geometry import (  # noqa: E402
    FACE_BAND_HI,
    FACE_BAND_LO,
    FACE_MAX_ABS_X,
    FACE_MIN_FRONT_NY,
    HEAD_PROTECT_FRAC,
    HEAD_UV_AREA_FACTOR,
    HEAD_UV_CHART_H,
    HEAD_UV_CHART_W,
    compute_face_bounds,
    head_uv_chart_dims,
)
from head_preserving_decimate import decimate_preserving_head  # noqa: E402
from face_blendshapes import apply_face_blendshapes  # noqa: E402
import style_projection  # noqa: E402


def parse_args() -> argparse.Namespace:
    argv = sys.argv
    if "--" in argv:
        argv = argv[argv.index("--") + 1 :]
    else:
        argv = []
    p = argparse.ArgumentParser(description="Clean up static GLB and render CHAR-15D comparison sheet.")
    p.add_argument("--src", required=True, help="Input raw GLB path.")
    p.add_argument("--ref", default="", help="Reference 2D A-pose PNG path (required with --face-projection).")
    p.add_argument("--out", required=True, help="Output cleaned GLB path.")
    p.add_argument("--sheet", required=True, help="Output 3x2 comparison sheet PNG path.")
    p.add_argument("--report", default="", help="Optional JSON report path.")
    p.add_argument("--work-dir", default="/tmp/char15d_renders", help="Temp directory for panel renders.")
    p.add_argument("--target-tris", type=int, default=15000, help="Target triangle count (CHAR-15A: 14000-16000).")
    p.add_argument("--target-height", type=float, required=True, help="Standing height in meters (required; pass targetHeight from the queue).")
    p.add_argument("--yaw-deg", type=float, default=0.0, help="Optional Z rotation in degrees to align front to -Y.")
    p.add_argument("--min-part-ratio", type=float, default=0.02, help="Drop loose islands < ratio of largest island tris.")
    p.add_argument("--tex-size", type=int, default=2048, help="Rebaked Base Color texture resolution (default: 2048).")
    p.add_argument(
        "--head-uv-scale",
        type=float,
        default=2.0,
        help="Head UV chart area factor vs. base chart (default: 2.0 = 2x head UV area, D3D-FACE-03).",
    )
    p.add_argument("--panel-size", type=int, default=512, help="Square panel render resolution in px.")
    p.add_argument("--samples", type=int, default=16, help="Cycles CPU render samples per panel.")
    p.add_argument(
        "--face-projection",
        action="store_true",
        default=False,
        help="Enable 2D frontal face projection onto the baked Base Color texture (CHAR-15F).",
    )
    p.add_argument(
        "--face-crop",
        default="auto",
        help="Face crop box 'x0,y0,x1,y1' in pixels on --ref, or 'auto' to detect from foreground bbox.",
    )
    p.add_argument(
        "--face-ref",
        default="",
        help="Optional RGBA cutout PNG (e.g. apose_cutout_rgba.png) used for auto face-crop bbox detection.",
    )
    p.add_argument(
        "--face-image",
        default="",
        help="Optional frontal portrait (queue faceImage, min. 1024 px); eye/mouth points place the face crop (2a).",
    )
    p.add_argument(
        "--face-blendshapes",
        action="store_true",
        default=False,
        help="Create facial blendshape shape keys (visemes, blink, smile, brows) before GLB export (D3D-BLEND-01).",
    )
    p.add_argument(
        "--face-blend-strength",
        type=float,
        default=1.0,
        help="Opacity of frontal face projection in [0.0, 1.0] (default: 1.0; crop alpha feathers the edge).",
    )
    p.add_argument(
        "--body-projection",
        action="store_true",
        default=False,
        help="Project the reference front lines onto the whole body by surface angle, align back tone and calm the palette (D3D-STYLE-01).",
    )
    p.add_argument(
        "--body-blend-strength",
        type=float,
        default=0.85,
        help="Opacity of the whole-body front projection in [0.0, 1.0] (default: 0.85).",
    )
    p.add_argument(
        "--palette-strength",
        type=float,
        default=style_projection.PALETTE_STRENGTH,
        help="Soft blend toward the palette colours in [0.0, 1.0] (default: 0.35).",
    )
    p.add_argument(
        "--back-tone-strength",
        type=float,
        default=style_projection.BACK_TONE_STRENGTH,
        help="Back colour alignment toward the reference tone in [0.0, 1.0] (default: 0.25).",
    )
    p.add_argument(
        "--character-id",
        default="c01",
        help="Character identifier for sheet header and JSON report (default: c01).",
    )
    return p.parse_args(argv)


def clear_scene() -> None:
    bpy.ops.wm.read_factory_settings(use_empty=True)


def tri_count(obj: bpy.types.Object) -> int:
    depsgraph = bpy.context.evaluated_depsgraph_get()
    eval_obj = obj.evaluated_get(depsgraph)
    mesh = eval_obj.to_mesh()
    mesh.calc_loop_triangles()
    count = len(mesh.loop_triangles)
    eval_obj.to_mesh_clear()
    return count


def world_bbox(obj: bpy.types.Object) -> tuple[Vector, Vector]:
    pts = [obj.matrix_world @ Vector(corner) for corner in obj.bound_box]
    xs = [p.x for p in pts]
    ys = [p.y for p in pts]
    zs = [p.z for p in pts]
    return Vector((min(xs), min(ys), min(zs))), Vector((max(xs), max(ys), max(zs)))


def remove_loose_parts(obj: bpy.types.Object, min_part_ratio: float) -> tuple[int, int]:
    """Separate loose mesh islands and drop tiny floating fragments while preserving UVs."""
    bpy.ops.object.select_all(action="DESELECT")
    obj.select_set(True)
    bpy.context.view_layer.objects.active = obj

    bpy.ops.object.mode_set(mode="EDIT")
    bpy.ops.mesh.select_all(action="SELECT")
    bpy.ops.mesh.delete_loose(use_verts=True, use_edges=True, use_faces=False)
    bpy.ops.mesh.separate(type="LOOSE")
    bpy.ops.object.mode_set(mode="OBJECT")

    parts = [o for o in bpy.context.selected_objects if o.type == "MESH"]
    if len(parts) <= 1:
        return len(parts), 0

    counts = [(o, len(o.data.polygons)) for o in parts]
    counts.sort(key=lambda item: item[1], reverse=True)
    max_polys = counts[0][1]
    threshold = max(16, int(max_polys * min_part_ratio))

    keep = [o for o, c in counts if c >= threshold]
    drop = [o for o, c in counts if c < threshold]

    for o in drop:
        bpy.data.objects.remove(o, do_unlink=True)

    bpy.ops.object.select_all(action="DESELECT")
    for o in keep:
        o.select_set(True)
    bpy.context.view_layer.objects.active = keep[0]
    if len(keep) > 1:
        bpy.ops.object.join()

    return len(parts), len(drop)


def normalize_transform(obj: bpy.types.Object, target_height: float, yaw_deg: float) -> None:
    bpy.ops.object.select_all(action="DESELECT")
    obj.select_set(True)
    bpy.context.view_layer.objects.active = obj
    bpy.ops.object.transform_apply(location=True, rotation=True, scale=True)

    if abs(yaw_deg) > 1e-4:
        obj.rotation_euler[2] += math.radians(yaw_deg)
        bpy.ops.object.transform_apply(location=False, rotation=True, scale=False)

    mn, mx = world_bbox(obj)
    raw_h = max(1e-5, mx.z - mn.z)
    scale = target_height / raw_h
    obj.scale = (scale, scale, scale)
    bpy.ops.object.transform_apply(location=False, rotation=False, scale=True)

    mn, mx = world_bbox(obj)
    cx = 0.5 * (mn.x + mx.x)
    cy = 0.5 * (mn.y + mx.y)
    obj.location = (-cx, -cy, -mn.z)
    bpy.ops.object.transform_apply(location=True, rotation=False, scale=False)


def _flatten_temple_locks(obj: bpy.types.Object, max_passes: int = 2) -> int:
    """Pull protruding raw hair-lock geometry near both temples (next to the eyes) back toward the local surface.

    The raw Image-to-3D mesh has thin hair strands that stick forward next to the eyes; they read as small
    skin-coloured bumps. Affected vertices are moved back toward the local (median-filtered) surface and their
    loops are marked with the color attribute 'lock' so the texture step can keep them dark (hair).
    """
    import bmesh
    import numpy as np
    from mathutils.bvhtree import BVHTree

    me = obj.data
    mw = obj.matrix_world.copy()
    mw_inv = mw.inverted()
    lock_w = np.zeros(len(me.vertices), dtype=np.float32)
    nx, nz = 19, 88
    x0, x1 = 0.050, 0.095
    z0, z1 = 1.548, 1.765
    gx = [x0 + (x1 - x0) * i / (nx - 1) for i in range(nx)]
    gz = [z0 + (z1 - z0) * j / (nz - 1) for j in range(nz)]

    def median_filter(grid: "np.ndarray", radius: int = 4) -> "np.ndarray":
        out = grid.copy()
        rows, cols = grid.shape
        for r in range(rows):
            for c in range(cols):
                sub = grid[max(0, r - radius): r + radius + 1, max(0, c - radius): c + radius + 1]
                vals = sub[~np.isnan(sub)]
                if len(vals):
                    out[r, c] = float(np.median(vals))
        return out

    for _pass in range(max_passes):
        bm = bmesh.new()
        bm.from_mesh(me)
        bm.transform(mw)
        bvh = BVHTree.FromBMesh(bm)
        moved = 0
        for side in (1.0, -1.0):
            grid = np.full((nz, nx), np.nan, dtype=np.float64)
            for jr, z in enumerate(gz):
                for ic, x in enumerate(gx):
                    hit = bvh.ray_cast(Vector((side * x, -1.0, z)), Vector((0.0, 1.0, 0.0)), 3.0)
                    if hit[0] is not None:
                        grid[jr, ic] = hit[0].y
            base = median_filter(grid, radius=3)
            prot = base - grid
            for vi, v in enumerate(me.vertices):
                co = mw @ v.co
                ax = abs(co.x)
                if not (x0 <= ax <= x1 + 0.004 and z0 <= co.z <= z1 and co.y < -0.02):
                    continue
                ic = int(round(min(max((ax - x0) / (x1 - x0) * (nx - 1), 0.0), nx - 1.0)))
                jr = int(round(min(max((co.z - z0) / (z1 - z0) * (nz - 1), 0.0), nz - 1.0)))
                if np.isnan(prot[jr, ic]) or np.isnan(base[jr, ic]):
                    continue
                w = float(np.clip((prot[jr, ic] - 0.0045) / 0.0055, 0.0, 1.0))
                fx = float(np.clip((ax - 0.055) / 0.005, 0.0, 1.0) * np.clip((0.094 - ax) / 0.006, 0.0, 1.0))
                fz = float(np.clip((co.z - 1.650) / 0.010, 0.0, 1.0) * np.clip((1.758 - co.z) / 0.010, 0.0, 1.0))
                w *= fx * fz
                # Side hair strands beside cheeks/jaw (lower z): mark as lock (keep dark hair tone)
                # without moving them.
                w_side = float(np.clip((prot[jr, ic] - 0.0045) / 0.005, 0.0, 1.0))
                fx2 = float(np.clip((ax - 0.062) / 0.005, 0.0, 1.0) * np.clip((0.090 - ax) / 0.006, 0.0, 1.0))
                fz2 = float(np.clip((co.z - 1.560) / 0.010, 0.0, 1.0) * np.clip((1.765 - co.z) / 0.010, 0.0, 1.0))
                w_side *= fx2 * fz2
                if w_side > 0.01 and 0.9 * w_side > lock_w[vi]:
                    lock_w[vi] = 0.9 * w_side
                if w <= 0.01:
                    continue
                target_y = float(base[jr, ic]) + 0.001
                if co.y < target_y:
                    new_y = co.y + w * 0.85 * (target_y - co.y)
                    v.co = mw_inv @ Vector((co.x, new_y, co.z))
                    moved += 1
                    if w > lock_w[vi]:
                        lock_w[vi] = w
        bm.free()
        me.update()
        if moved == 0:
            break

    attr = me.color_attributes.get("lock")
    if attr is None:
        attr = me.color_attributes.new(name="lock", type="BYTE_COLOR", domain="CORNER")
    for poly in me.polygons:
        vals = [lock_w[me.loops[li].vertex_index] for li in poly.loop_indices]
        w = sum(vals) / max(1, len(vals))
        c = 1.0 if w > 0.35 else 0.0
        for li in poly.loop_indices:
            attr.data[li].color = (c, c, c, 1.0)
    return int((lock_w > 0.05).sum())


def _apply_face_planar_uvs(obj: bpy.types.Object, chart_w: float = 0.25, chart_h: float = 0.36) -> set:
    """Give the front-face polygons one seamless planar UV chart (world X/Z, like a decal).

    A single large chart avoids the hundreds of tiny Smart-UV islands around the eyes/brows/mouth,
    so the projected illustration is sharp and free of seams and texel bleed. The chart aspect follows
    the face region (0.19m x 0.26m).
    """
    me = obj.data
    uv_data = me.uv_layers.active.data
    mat = obj.matrix_world
    mat3 = mat.to_3x3()
    gx0, gx1, gz0, gz1 = -0.10, 0.09, 1.54, 1.80
    xs = []
    for v in me.vertices:
        vw = mat @ v.co
        nw = (mat3 @ v.normal).normalized()
        if 1.60 <= vw.z <= 1.72 and abs(vw.x) <= 0.09 and nw.y < -0.45:
            xs.append(vw.x)
    cx = 0.5 * (min(xs) + max(xs)) if xs else 0.0
    face_loops = set()
    for poly in me.polygons:
        c = mat @ poly.center
        nrm = (mat3 @ poly.normal).normalized()
        if 1.546 <= c.z <= 1.762 and abs(c.x - cx) <= 0.082 and nrm.y < -0.35 and nrm.z < 0.55:
            for li in poly.loop_indices:
                vw = mat @ me.vertices[me.loops[li].vertex_index].co
                uv_data[li].uv.x = (vw.x - gx0) / (gx1 - gx0) * chart_w
                uv_data[li].uv.y = (vw.z - gz0) / (gz1 - gz0) * chart_h + 0.02
                face_loops.add(li)
    me.update()
    return face_loops


def weld_decimate_and_rebake(
    high_obj: bpy.types.Object,
    target_tris: int,
    tex_size: int,
    min_part_ratio: float,
    work_dir: Path,
    head_uv_scale: float = HEAD_UV_AREA_FACTOR,
    stats: dict | None = None,
) -> tuple[bpy.types.Object, int, int]:
    """Create a seam-free low-poly mesh by welding UV seams before removing loose parts & decimation,
    then baking unlit Base Color from the untouched high-poly mesh."""
    work_dir.mkdir(parents=True, exist_ok=True)

    # Duplicate high-poly mesh for clean low-poly topology (keep high_obj completely intact for baking!).
    low_obj = high_obj.copy()
    low_obj.data = high_obj.data.copy()
    low_obj.name = "CharacterMesh"
    bpy.context.scene.collection.objects.link(low_obj)

    bpy.ops.object.select_all(action="DESELECT")
    low_obj.select_set(True)
    bpy.context.view_layer.objects.active = low_obj

    # 1. Weld split UV-seam vertices FIRST so UV charts are connected before removing genuine floaters.
    bpy.ops.object.mode_set(mode="EDIT")
    bpy.ops.mesh.select_all(action="SELECT")
    bpy.ops.mesh.remove_doubles(threshold=0.0008)
    bpy.ops.object.mode_set(mode="OBJECT")

    # 2. Now remove only TRUE disconnected floating parts (not UV islands!).
    parts_total, parts_dropped = remove_loose_parts(low_obj, min_part_ratio=min_part_ratio)
    low_obj = bpy.context.view_layer.objects.active
    low_obj.name = "CharacterMesh"

    # 3. Decimate welded mesh to target triangle budget; the head band keeps a larger share of
    #    the budget (D3D-FACE-03) so facial topology stays dense for the frontal projection.
    if stats is not None:
        stats["head_protect"] = decimate_preserving_head(low_obj, target_tris, HEAD_PROTECT_FRAC)
    else:
        decimate_preserving_head(low_obj, target_tris, HEAD_PROTECT_FRAC)
    low_obj = bpy.context.view_layer.objects.active

    # 3b. Flatten the raw hair-lock spikes next to the eyes and mark them as 'lock'.
    _flatten_temple_locks(low_obj)

    # 4. Clean normals + fresh Smart UV Project atlas with tight packing; the front face
    #    islands get 2.4x UV space so projected facial features stay sharp in the 2048 atlas.
    bpy.ops.object.shade_smooth()
    low_obj.data.materials.clear()
    uv_layers = low_obj.data.uv_layers
    while len(uv_layers) > 0:
        uv_layers.remove(uv_layers[0])
    uv_layers.new(name="UVMap")

    bpy.ops.object.mode_set(mode="EDIT")
    bpy.ops.mesh.select_all(action="SELECT")
    bpy.ops.uv.smart_project(angle_limit=math.radians(89.0), island_margin=0.0005, area_weight=0.0, correct_aspect=True, scale_to_bounds=True)
    bpy.ops.object.mode_set(mode="OBJECT")

    # Replace the fragmented face islands with one seamless planar chart, shrink the remaining body
    # islands a little so the face chart keeps high resolution, then pack everything once.
    # D3D-FACE-03: the head chart area is doubled (linear scale sqrt(area_factor)).
    chart_w, chart_h = head_uv_chart_dims(HEAD_UV_CHART_W, HEAD_UV_CHART_H, head_uv_scale)
    face_loops = _apply_face_planar_uvs(low_obj, chart_w=chart_w, chart_h=chart_h)
    if stats is not None:
        stats["head_uv"] = {
            "area_factor": float(head_uv_scale),
            "chart_w": round(chart_w, 4),
            "chart_h": round(chart_h, 4),
            "body_shrink": 0.62,
            "face_loops": len(face_loops),
        }
    if face_loops:
        uv_data = low_obj.data.uv_layers.active.data
        for li in range(len(uv_data)):
            if li not in face_loops:
                uv_data[li].uv.x *= 0.62
                uv_data[li].uv.y *= 0.62
        bpy.ops.object.mode_set(mode="EDIT")
        bpy.ops.mesh.select_all(action="SELECT")
        bpy.ops.uv.select_all(action="SELECT")
        bpy.ops.uv.pack_islands(margin=0.0025)
        bpy.ops.object.mode_set(mode="OBJECT")

    # 5. Prepare emission-proxy bake material on high_obj so Cycles bakes pure unlit Base Color (no shadows!).
    high_orig_mats = list(high_obj.data.materials)
    bake_src_mat = bpy.data.materials.new("TempBakeSrc")
    bake_src_mat.use_nodes = True
    nt_src = bake_src_mat.node_tree
    nt_src.nodes.clear()
    out_src = nt_src.nodes.new("ShaderNodeOutputMaterial")
    emit_src = nt_src.nodes.new("ShaderNodeEmission")
    tex_src = nt_src.nodes.new("ShaderNodeTexImage")

    src_image = None
    for mat in high_orig_mats:
        if mat and mat.use_nodes and mat.node_tree:
            bsdf = next((n for n in mat.node_tree.nodes if n.type == "BSDF_PRINCIPLED"), None)
            if bsdf and bsdf.inputs["Base Color"].is_linked:
                link_node = bsdf.inputs["Base Color"].links[0].from_node
                if link_node.type == "TEX_IMAGE" and link_node.image:
                    src_image = link_node.image
                    break
            for n in mat.node_tree.nodes:
                if n.type == "TEX_IMAGE" and n.image:
                    src_image = n.image
                    break
        if src_image:
            break

    if src_image is None:
        raise RuntimeError("Could not locate source Base Color image on raw GLB for rebaking.")

    tex_src.image = src_image
    nt_src.links.new(tex_src.outputs["Color"], emit_src.inputs["Color"])
    nt_src.links.new(emit_src.outputs["Emission"], out_src.inputs["Surface"])
    high_obj.data.materials.clear()
    high_obj.data.materials.append(bake_src_mat)

    # 6. Create target material & image on low_obj.
    baked_img = bpy.data.images.new(name="Char15D_BaseColor", width=tex_size, height=tex_size, alpha=False)
    baked_img.colorspace_settings.name = "sRGB"

    low_mat = bpy.data.materials.new("CharacterMat")
    low_mat.use_nodes = True
    nt_low = low_mat.node_tree
    bsdf_low = next((n for n in nt_low.nodes if n.type == "BSDF_PRINCIPLED"), None)
    if bsdf_low is None:
        nt_low.nodes.clear()
        out_low = nt_low.nodes.new("ShaderNodeOutputMaterial")
        bsdf_low = nt_low.nodes.new("ShaderNodeBsdfPrincipled")
        nt_low.links.new(bsdf_low.outputs["BSDF"], out_low.inputs["Surface"])
    bsdf_low.inputs["Metallic"].default_value = 0.0
    bsdf_low.inputs["Roughness"].default_value = 0.88
    if "Specular IOR Level" in bsdf_low.inputs:
        bsdf_low.inputs["Specular IOR Level"].default_value = 0.08

    tex_low = nt_low.nodes.new("ShaderNodeTexImage")
    tex_low.image = baked_img
    nt_low.links.new(tex_low.outputs["Color"], bsdf_low.inputs["Base Color"])
    for n in nt_low.nodes:
        n.select = False
    tex_low.select = True
    nt_low.nodes.active = tex_low
    low_obj.data.materials.append(low_mat)

    # 7. Bake pure unlit Base Color via Cycles EMIT (Selected high -> Active low) with 16px bleed margin.
    scene = bpy.context.scene
    scene.render.engine = "CYCLES"
    scene.cycles.device = "CPU"
    scene.cycles.samples = 1
    scene.cycles.use_denoising = False
    scene.render.bake.use_selected_to_active = True
    scene.render.bake.cage_extrusion = 0.015
    scene.render.bake.max_ray_distance = 0.05
    scene.render.bake.margin = 2
    scene.render.bake.margin_type = "EXTEND"

    bpy.ops.object.select_all(action="DESELECT")
    high_obj.select_set(True)
    low_obj.select_set(True)
    bpy.context.view_layer.objects.active = low_obj
    bpy.ops.object.bake(type="EMIT")

    baked_path = work_dir / "char15d_basecolor.png"
    baked_img.filepath_raw = str(baked_path)
    baked_img.file_format = "PNG"
    baked_img.save()
    baked_img.pack()

    # 7b. Bake the temple hair-lock mask (vertex color attribute 'lock') for the skin-recolor step.
    if me_has_lock := ("lock" in low_obj.data.color_attributes):
        lock_img = bpy.data.images.new(name="Char15D_LockMask", width=tex_size, height=tex_size, alpha=False)
        lock_img.colorspace_settings.name = "Non-Color"
        lock_mat = bpy.data.materials.new("TempLockMaskMat")
        lock_mat.use_nodes = True
        ntl = lock_mat.node_tree
        ntl.nodes.clear()
        out_l = ntl.nodes.new("ShaderNodeOutputMaterial")
        emit_l = ntl.nodes.new("ShaderNodeEmission")
        attr_l = ntl.nodes.new("ShaderNodeAttribute")
        attr_l.attribute_name = "lock"
        ntl.links.new(attr_l.outputs["Color"], emit_l.inputs["Color"])
        ntl.links.new(emit_l.outputs["Emission"], out_l.inputs["Surface"])
        tgt_l = ntl.nodes.new("ShaderNodeTexImage")
        tgt_l.image = lock_img
        for n in ntl.nodes:
            n.select = False
        tgt_l.select = True
        ntl.nodes.active = tgt_l
        low_obj.data.materials.clear()
        low_obj.data.materials.append(lock_mat)
        scene.render.bake.use_selected_to_active = False
        scene.render.bake.margin = 2
        bpy.ops.object.select_all(action="DESELECT")
        low_obj.select_set(True)
        bpy.context.view_layer.objects.active = low_obj
        bpy.ops.object.bake(type="EMIT")
        lock_path = work_dir / "char15d_lockmask.png"
        lock_img.filepath_raw = str(lock_path)
        lock_img.file_format = "PNG"
        lock_img.save()
        low_obj.data.materials.clear()
        low_obj.data.materials.append(low_mat)
        bpy.data.materials.remove(lock_mat, do_unlink=True)
        lock_attr = low_obj.data.color_attributes.get("lock")
        if lock_attr is not None:
            low_obj.data.color_attributes.remove(lock_attr)

    bpy.data.objects.remove(high_obj, do_unlink=True)
    return low_obj, parts_total, parts_dropped


def prepare_face_crop_via_python(
    ref_path: str,
    face_ref_path: str,
    crop_spec: str,
    out_crop_png: Path,
    face_bounds: dict | None = None,
    mesh_min_z: float | None = None,
    mesh_max_z: float | None = None,
    face_image_path: str = "",
) -> dict:
    """Crop the frontal face and apply a feathered content mask.

    F1 (CHARACTER_PIPELINE_REVIEW): with `face_bounds` and crop 'auto' the crop is cut from
    the RGBA cutout using ONE common scale (cutout alpha bbox <-> mesh height). Explicit
    'x0,y0,x1,y1' crops stay on --ref. Without mesh bounds the old fraction fallback is used.
    2a (D3D-FACE-02): with `face_image_path` (frontal portrait, min. 1024 px) and crop 'auto'
    the crop is placed on the portrait from eye/mouth landmarks; fallback is the cutout crop.
    """
    payload = {
        "ref": ref_path,
        "face_ref": face_ref_path,
        "crop_spec": crop_spec,
        "out": str(out_crop_png),
        "face_bounds": face_bounds,
        "mesh_min_z": mesh_min_z,
        "mesh_max_z": mesh_max_z,
        "face_image": face_image_path,
        "geometry_dir": str(Path(__file__).resolve().parent),
    }
    code = r"""
import json, math, sys
from collections import deque
from pathlib import Path
from PIL import Image, ImageFilter

cfg = json.loads(sys.argv[1])
ref_path = Path(cfg["ref"])
face_ref_path = Path(cfg["face_ref"]) if cfg.get("face_ref") else None
face_image_path = Path(cfg["face_image"]) if cfg.get("face_image") else None
crop_spec = (cfg.get("crop_spec") or "auto").strip().lower()
out_path = Path(cfg["out"])
face_bounds = cfg.get("face_bounds")
mesh_min_z = cfg.get("mesh_min_z")
mesh_max_z = cfg.get("mesh_max_z")
if cfg.get("geometry_dir"):
    sys.path.insert(0, cfg["geometry_dir"])
from face_projection_geometry import (
    alpha_bbox_from_rgba,
    compute_portrait_face_crop,
    detect_portrait_landmarks,
    project_face_bounds_to_image,
    validate_portrait_size,
)

img = Image.open(ref_path).convert("RGB")
w, h = img.size

def detect_fg_bbox(path):
    im = Image.open(path)
    if im.mode in ("RGBA", "LA") or ("transparency" in im.info):
        rgba = im.convert("RGBA")
        alpha = rgba.split()[-1]
        bw, bh = rgba.size
        px = alpha.load()
        xs, ys = [], []
        for y in range(bh):
            for x in range(bw):
                if px[x, y] > 16:
                    xs.append(x)
                    ys.append(y)
        if xs and ys:
            return (min(xs), min(ys), max(xs) + 1, max(ys) + 1), (bw, bh)
    rgb = im.convert("RGB")
    bw, bh = rgb.size
    px = rgb.load()
    corners = [px[0, 0], px[bw - 1, 0], px[0, bh - 1], px[bw - 1, bh - 1]]
    bg_r = sum(c[0] for c in corners) / 4.0
    bg_g = sum(c[1] for c in corners) / 4.0
    bg_b = sum(c[2] for c in corners) / 4.0
    xs, ys = [], []
    step = max(1, min(bw, bh) // 256)
    for y in range(0, bh, step):
        for x in range(0, bw, step):
            r, g, b = px[x, y]
            dist = math.sqrt((r - bg_r) ** 2 + (g - bg_g) ** 2 + (b - bg_b) ** 2)
            if dist > 24.0:
                xs.append(x)
                ys.append(y)
    if xs and ys:
        return (min(xs), min(ys), max(xs) + 1, max(ys) + 1), (bw, bh)
    return (0, 0, bw, bh), (bw, bh)

portrait_rect = None
portrait_used = ""
if crop_spec == "auto" and face_image_path is not None and face_image_path.is_file():
    # 2a: frontal portrait -> eye/mouth landmarks -> face crop on the portrait.
    p_img = Image.open(face_image_path).convert("RGB")
    pw, ph = p_img.size
    validate_portrait_size((pw, ph))
    work = p_img.copy()
    work.thumbnail((192, 192), Image.BILINEAR)
    ww, wh = work.size
    lm = detect_portrait_landmarks(work.tobytes(), ww, wh)
    if lm.get("valid"):
        portrait_rect = compute_portrait_face_crop(lm, (pw, ph))
        img = p_img
        w, h = pw, ph
        portrait_used = str(face_image_path)
        print(
            f"[face-crop] faceImage={face_image_path.name} eyes=({lm['eye_left'][0]:.3f},{lm['eye_left'][1]:.3f})/({lm['eye_right'][0]:.3f},{lm['eye_right'][1]:.3f}) mouth=({lm['mouth'][0]:.3f},{lm['mouth'][1]:.3f}) rect={portrait_rect}",
            file=sys.stderr,
        )
    else:
        print("[face-crop] faceImage landmarks not found; fallback to cutout crop", file=sys.stderr)

cutout_ok = face_ref_path is not None and face_ref_path.is_file()
crop_source = "ref-explicit"
if crop_spec != "auto":
    parts = [int(round(float(p.strip()))) for p in crop_spec.split(",")]
    if len(parts) != 4:
        raise ValueError(f"Invalid --face-crop '{crop_spec}'; expected 'auto' or 'x0,y0,x1,y1'.")
    x0, y0, x1, y1 = parts
elif portrait_rect is not None:
    x0, y0, x1, y1 = portrait_rect
    crop_source = "portrait-landmarks"
elif face_bounds and cutout_ok:
    # F1: cut directly from the cutout; mesh face bounds -> cutout pixels via one common scale.
    cut = Image.open(face_ref_path).convert("RGBA")
    cut_w, cut_h = cut.size
    cut_bbox = alpha_bbox_from_rgba(cut_w, cut_h, cut.tobytes())
    x0, y0, x1, y1 = project_face_bounds_to_image(
        face_bounds=face_bounds,
        mesh_min_z=mesh_min_z,
        mesh_max_z=mesh_max_z,
        fg_bbox=cut_bbox,
        image_size=(cut_w, cut_h),
    )
    img = cut.convert("RGB")
    w, h = img.size
    crop_source = "cutout-shared-scale"
    print(f"[face-crop] cutout bbox={cut_bbox} ppm={((cut_bbox[3]-cut_bbox[1])/float(mesh_max_z-mesh_min_z)):.2f} rect={(x0, y0, x1, y1)}", file=sys.stderr)
elif face_bounds:
    # No cutout: same formula on --ref with its own detected foreground bbox.
    (bx0, by0, bx1, by1), (sw, sh) = detect_fg_bbox(ref_path)
    x0, y0, x1, y1 = project_face_bounds_to_image(
        face_bounds=face_bounds,
        mesh_min_z=mesh_min_z,
        mesh_max_z=mesh_max_z,
        fg_bbox=(bx0, by0, bx1, by1),
        image_size=(w, h),
    )
    crop_source = "ref-shared-scale"
else:
    # Legacy fraction fallback (only when no mesh face bounds were supplied).
    bbox_src = face_ref_path if cutout_ok else ref_path
    (bx0, by0, bx1, by1), (sw, sh) = detect_fg_bbox(bbox_src)
    sx = w / float(max(1, sw))
    sy = h / float(max(1, sh))
    rbx0, rby0 = bx0 * sx, by0 * sy
    rbw, rbh = (bx1 - bx0) * sx, (by1 - by0) * sy
    x0 = int(round(rbx0 + 0.38 * rbw))
    x1 = int(round(rbx0 + 0.62 * rbw))
    y0 = int(round(rby0 + 0.05 * rbh))
    y1 = int(round(rby0 + 0.21 * rbh))
    crop_source = "ref-legacy"

x0 = max(0, min(w - 2, x0))
y0 = max(0, min(h - 2, y0))
x1 = max(x0 + 2, min(w, x1))
y1 = max(y0 + 2, min(h, y1))

crop = img.crop((x0, y0, x1, y1)).convert("RGBA")
cw0, ch0 = crop.size
new_h = 512
new_w = max(2, int(round(cw0 * new_h / max(1, ch0))))
crop = crop.resize((new_w, new_h), Image.Resampling.LANCZOS)
cw, ch = crop.size
cx, cy = (cw - 1) * 0.5, (ch - 1) * 0.5
rx, ry = 0.48 * cw, 0.48 * ch
px = crop.load()

# Content-aware face mask: keep the skin region (plus enclosed features such as eyes,
# brows, lips) and drop hair/background/line-art. This prevents pale background rims
# and dark jaw outlines from being projected onto the 3D face.
def _is_skin(r, g, b):
    return r > 150 and r > g + 25 and g > b + 20 and b > 90 and (r - b) > 45

skin = [[False] * cw for _ in range(ch)]
for y in range(ch):
    for x in range(cw):
        cr, cg, cb, _ = px[x, y]
        skin[y][x] = _is_skin(cr, cg, cb)

seen = [[False] * cw for _ in range(ch)]
best = []
for sy in range(ch):
    for sx in range(cw):
        if skin[sy][sx] and not seen[sy][sx]:
            q = deque([(sx, sy)])
            seen[sy][sx] = True
            comp = []
            while q:
                qx, qy = q.popleft()
                comp.append((qx, qy))
                for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1)):
                    nx, ny = qx + dx, qy + dy
                    if 0 <= nx < cw and 0 <= ny < ch and skin[ny][nx] and not seen[ny][nx]:
                        seen[ny][nx] = True
                        q.append((nx, ny))
            if len(comp) > len(best):
                best = comp

mask = [[False] * cw for _ in range(ch)]
if len(best) >= 200:
    for mx, my in best:
        mask[my][mx] = True
    outside = [[False] * cw for _ in range(ch)]
    q = deque()
    for x in range(cw):
        for y in (0, ch - 1):
            if not mask[y][x] and not outside[y][x]:
                outside[y][x] = True
                q.append((x, y))
    for y in range(ch):
        for x in (0, cw - 1):
            if not mask[y][x] and not outside[y][x]:
                outside[y][x] = True
                q.append((x, y))
    while q:
        qx, qy = q.popleft()
        for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1)):
            nx, ny = qx + dx, qy + dy
            if 0 <= nx < cw and 0 <= ny < ch and not mask[ny][nx] and not outside[ny][nx]:
                outside[ny][nx] = True
                q.append((nx, ny))
    for y in range(ch):
        for x in range(cw):
            if not mask[y][x] and not outside[y][x]:
                mask[y][x] = True
    mask_img = Image.new("L", (cw, ch), 0)
    mp = mask_img.load()
    for y in range(ch):
        for x in range(cw):
            if mask[y][x]:
                mp[x, y] = 255
    mask_img = mask_img.filter(ImageFilter.GaussianBlur(radius=max(2.0, new_w * 0.014)))
    mp = mask_img.load()
else:
    mp = None

for y in range(ch):
    dy = (y - cy) / ry
    for x in range(cw):
        dx = (x - cx) / rx
        r = math.sqrt(dx * dx + dy * dy)
        if r <= 0.90:
            a = 255
        elif r >= 1.0:
            a = 0
        else:
            t = (r - 0.90) / 0.10
            a = int(round(255.0 * 0.5 * (1.0 + math.cos(math.pi * t))))
        if mp is not None:
            a = min(a, mp[x, y])
        cr, cg, cb, _ = px[x, y]
        px[x, y] = (cr, cg, cb, a)

out_path.parent.mkdir(parents=True, exist_ok=True)
crop.save(out_path, format="PNG")
border_alpha = [px[x, 0][3] for x in range(cw)] + [px[x, ch - 1][3] for x in range(cw)] + [px[0, y][3] for y in range(ch)] + [px[cw - 1, y][3] for y in range(ch)]
print(json.dumps({
    "crop_px": [x0, y0, x1, y1],
    "crop_source": crop_source,
    "source_size": [w, h],
    "crop_native_size": [cw0, ch0],
    "crop_size": [cw, ch],
    "face_image": portrait_used,
    "border_alpha_max": int(max(border_alpha)) if border_alpha else 0,
}))
"""
    try:
        import PIL  # noqa: F401
        import io
        from contextlib import redirect_stdout

        buf = io.StringIO()
        ns = {"__name__": "__main__"}
        old_argv = sys.argv
        sys.argv = ["prepare_face_crop", json.dumps(payload)]
        try:
            with redirect_stdout(buf):
                exec(compile(code, "prepare_face_crop", "exec"), ns)
        finally:
            sys.argv = old_argv
        return json.loads(buf.getvalue().strip().splitlines()[-1])
    except ImportError:
        proc = subprocess.run(["python3", "-c", code, json.dumps(payload)], capture_output=True, text=True, check=True)
        return json.loads(proc.stdout.strip().splitlines()[-1])


def _srgb_to_lin(v):
    import numpy as np

    return np.where(v <= 0.04045, v / 12.92, np.power((v + 0.055) / 1.055, 2.4))


def _rgb_to_hsv(rgb):
    import numpy as np

    r, g, b = rgb[..., 0], rgb[..., 1], rgb[..., 2]
    mx = np.maximum(np.maximum(r, g), b)
    mn = np.minimum(np.minimum(r, g), b)
    d = mx - mn
    s = np.where(mx > 1e-6, d / np.maximum(mx, 1e-6), 0.0)
    h = np.zeros_like(mx)
    rm = (mx == r) & (d > 1e-6)
    gm = (mx == g) & (d > 1e-6) & ~rm
    bm = (mx == b) & (d > 1e-6) & ~rm & ~gm
    h[rm] = np.mod((g - b)[rm] / d[rm], 6.0)
    h[gm] = ((b - r)[gm] / d[gm]) + 2.0
    h[bm] = ((r - g)[bm] / d[bm]) + 4.0
    return np.mod(h * 60.0, 360.0), s, mx


def _hsv_to_rgb(h, s, v):
    import numpy as np

    h6 = np.mod(h, 360.0) / 60.0
    c = v * s
    x = c * (1.0 - np.abs(np.mod(h6, 2.0) - 1.0))
    m = v - c
    z = np.zeros_like(c)
    r = np.where(h6 < 1, c, np.where(h6 < 2, x, np.where(h6 < 3, z, np.where(h6 < 4, z, np.where(h6 < 5, x, c)))))
    g = np.where(h6 < 1, x, np.where(h6 < 2, c, np.where(h6 < 3, c, np.where(h6 < 4, x, np.where(h6 < 5, z, z)))))
    b = np.where(h6 < 1, z, np.where(h6 < 2, z, np.where(h6 < 3, x, np.where(h6 < 4, c, np.where(h6 < 5, c, x)))))
    return np.stack([r + m, g + m, b + m], axis=-1)


def _prepare_baked_skin(base_img: bpy.types.Image, face_img: bpy.types.Image, work_dir: Path) -> dict:
    """Recolor all baked skin toward the original illustration skin tone and build a cleanup gate image.

    The baked body skin is far too red compared to the 2D illustration. Every skin pixel
    (face, neck, hands, ears) is remapped in HSV space to the median tone of the face crop,
    so body and projected face share the original colour. The gate image is 1 for skin and
    facial-feature pixels and 0 for hair pixels, so cleanup/projection never paint skin over hair.
    """
    import numpy as np

    bw, bh = base_img.size
    px = np.empty(bw * bh * 4, dtype=np.float32)
    base_img.pixels.foreach_get(px)
    arr = px.reshape(bh, bw, 4)
    rgb = arr[..., :3]
    r, g, b = rgb[..., 0], rgb[..., 1], rgb[..., 2]
    mx = np.maximum(np.maximum(r, g), b)
    mn = np.minimum(np.minimum(r, g), b)

    skin_raw = (r - g > 0.22) & (r > 0.42) & (g - b > 0.015)
    source_median = np.median(rgb[skin_raw], axis=0) if int(skin_raw.sum()) > 0 else np.zeros(3, dtype=np.float32)
    is_skin_or_lips = (r - g > 0.22) & (r > 0.40) & (g >= b * 0.9)
    neutral_black = (mx < 0.16) & ((mx - mn) < 0.025)
    eye_gray = (mx > 0.35) & (np.abs(r - g) < 0.09) & (np.abs(g - b) < 0.09) & (b > 0.30)
    lock_mask = None
    lock_img = bpy.data.images.get("Char15D_LockMask")
    if lock_img is not None and tuple(int(v) for v in lock_img.size) == (bw, bh):
        lp = np.empty(bw * bh * 4, dtype=np.float32)
        lock_img.pixels.foreach_get(lp)
        lock_mask = lp.reshape(bh, bw, 4)[..., 0] > 0.5
        if int(lock_mask.sum()) > 0:
            skin_raw = skin_raw & ~lock_mask
            is_skin_or_lips = is_skin_or_lips & ~lock_mask
    gate = (is_skin_or_lips | neutral_black | eye_gray).astype(np.float32)
    lock_soft = np.zeros((bh, bw), dtype=np.float32)
    if lock_mask is not None and int(lock_mask.sum()) > 0:
        gate[lock_mask] = 0.0
        lm = lock_mask.astype(np.float32)
        lock_soft = (lm + np.roll(lm, 1, 0) + np.roll(lm, -1, 0) + np.roll(lm, 1, 1) + np.roll(lm, -1, 1)) / 5.0
    gate = (gate + np.roll(gate, 1, 0) + np.roll(gate, -1, 0) + np.roll(gate, 1, 1) + np.roll(gate, -1, 1)) / 5.0

    # Target skin tone: median of the untinted illustration face crop.
    fw, fh = face_img.size
    fp = np.empty(fw * fh * 4, dtype=np.float32)
    face_img.pixels.foreach_get(fp)
    fpx = fp.reshape(fh, fw, 4)
    fr, fg, fb, fa = fpx[..., 0], fpx[..., 1], fpx[..., 2], fpx[..., 3]
    fskin = (fa > 0.5) & (fr > 0.60) & (fr - fg > 0.08) & (fg - fb > 0.03) & (fg > 0.35)
    if int(fskin.sum()) < 100 or int(skin_raw.sum()) < 100:
        return {"applied": False, "reason": "not enough skin pixels", "gate_img": None}
    target = np.median(fpx[fskin][:, :3], axis=0).astype(np.float32)

    hh, ss, vv = _rgb_to_hsv(rgb)
    hs = float(np.median(hh[skin_raw]))
    ss_s = float(np.median(ss[skin_raw]))
    vs = float(np.median(vv[skin_raw]))
    ht, st, vt = _rgb_to_hsv(target)
    ht, st, vt = float(ht), float(st), float(vt)
    dh = (ht - hs + 180.0) % 360.0 - 180.0
    new_rgb = np.clip(
        _hsv_to_rgb(
            np.mod(hh + dh, 360.0),
            ss * (st / max(ss_s, 1e-4)),
            vv * (vt / max(vs, 1e-4)),
        ),
        0.0,
        1.0,
    )
    w = skin_raw.astype(np.float32)
    w = (w + np.roll(w, 1, 0) + np.roll(w, -1, 0) + np.roll(w, 1, 1) + np.roll(w, -1, 1)) / 5.0
    arr[..., :3] = np.clip(rgb * (1.0 - w[..., None]) + new_rgb * w[..., None], 0.0, 1.0).astype(np.float32)
    # Hair-lock triangles near the temples keep a dark hair tone (derived from the raw hair colour).
    if lock_mask is not None and int(lock_mask.sum()) > 0:
        hairlike = (r > 0.12) & (r < 0.50) & (r - g > 0.04) & (r - g < 0.22) & (g - b > 0.015) & (b < g * 0.9)
        if int(hairlike.sum()) > 100:
            hair_src = np.median(rgb[hairlike], axis=0)
            hair_gain = (hair_src / np.maximum(source_median, 1e-4)).astype(np.float32)
            arr[..., :3][lock_mask] = np.clip(rgb[lock_mask] * hair_gain, 0.0, 1.0).astype(np.float32)
    base_img.pixels.foreach_set(arr.astype(np.float32).ravel())
    base_img.update()
    out_png = work_dir / "char15d_basecolor_skin.png"
    base_img.filepath_raw = str(out_png)
    base_img.file_format = "PNG"
    base_img.save()

    gate_img = bpy.data.images.new(name="Char15F_SkinGate", width=bw, height=bh, alpha=False)
    gate_img.colorspace_settings.name = "Non-Color"
    gp = np.ones((bh, bw, 4), dtype=np.float32)
    gp[..., 0] = gate          # R: raw skin/feature gate (1 = recolored skin / facial features)
    gp[..., 1] = 1.0 - lock_soft  # G: 1 = normal geometry, 0 = temple/side hair-lock strand (keep dark)
    gp[..., 2] = 1.0
    gate_img.pixels.foreach_set(gp.ravel())
    gate_img.update()
    gate_png = work_dir / "cleanup_gate.png"
    gate_img.filepath_raw = str(gate_png)
    gate_img.file_format = "PNG"
    gate_img.save()

    return {
        "applied": True,
        "source_skin_srgb": [round(float(x), 3) for x in source_median],
        "target_skin_srgb": [round(float(x), 3) for x in target],
        "target_skin_linear": [round(float(x), 4) for x in _srgb_to_lin(target)],
        "hue_shift_deg": round(dh, 2),
        "saturation_gain": round(st / max(ss_s, 1e-4), 3),
        "value_gain": round(vt / max(vs, 1e-4), 3),
        "skin_pixels_recolored": int(skin_raw.sum()),
        "gate_skin_pixels": int(is_skin_or_lips.sum()),
        "lock_mask_pixels": int(lock_mask.sum()) if lock_mask is not None else 0,
        "gate_img": gate_img,
    }


def _process_face_crop(face_img: bpy.types.Image, work_dir: Path) -> dict:
    """Mirror-symmetrize the frontal face crop and enlarge the mouth slightly."""
    import numpy as np

    fw, fh = face_img.size
    px = np.empty(fw * fh * 4, dtype=np.float32)
    face_img.pixels.foreach_get(px)
    arr = px.reshape(fh, fw, 4)

    # 1) Mirror symmetry about the vertical face axis (image centre) -> straight, symmetric
    #    eyes, brows, nose and lips.
    arr = 0.5 * (arr + arr[:, ::-1, :])

    # 2) Slightly enlarge the mouth region (lips) with a smooth radial falloff; the eyes
    #    and nose keep their position.
    yy, xx = np.mgrid[0:fh, 0:fw].astype(np.float32)
    cx = (fw - 1) * 0.5
    cy = (fh - 1) - 413.0  # lips centre row (top-down y=413) in bottom-up pixel coords
    rx, ry = 90.0, 52.0
    dx = xx - cx
    dy = yy - cy
    r = np.sqrt((dx / rx) ** 2 + (dy / ry) ** 2)
    t = np.clip((1.0 - r) / 0.55, 0.0, 1.0)
    w = t * t * (3.0 - 2.0 * t)
    sx = 1.0 + 0.20 * w
    sy = 1.0 + 0.14 * w
    src_x = cx + dx / sx
    src_y = cy + dy / sy
    x0 = np.floor(src_x).astype(np.int32)
    y0 = np.floor(src_y).astype(np.int32)
    fx = (src_x - x0.astype(np.float32))[..., None]
    fy = (src_y - y0.astype(np.float32))[..., None]
    x0c = np.clip(x0, 0, fw - 1)
    x1c = np.clip(x0 + 1, 0, fw - 1)
    y0c = np.clip(y0, 0, fh - 1)
    y1c = np.clip(y0 + 1, 0, fh - 1)
    top = arr[y0c, x0c] * (1.0 - fx) + arr[y0c, x1c] * fx
    bot = arr[y1c, x0c] * (1.0 - fx) + arr[y1c, x1c] * fx
    arr = (top * (1.0 - fy) + bot * fy).astype(np.float32)

    face_img.pixels.foreach_set(arr.ravel())
    face_img.update()
    out_png = work_dir / "face_crop_processed.png"
    face_img.filepath_raw = str(out_png)
    face_img.file_format = "PNG"
    face_img.save()

    alpha = arr[..., 3]
    ys, xs = np.where(alpha > 0.5)
    if len(xs) == 0:
        mask_x0, mask_x1, mask_y0, mask_y1 = 0, fw - 1, 0, fh - 1
    else:
        mask_x0, mask_x1 = int(xs.min()), int(xs.max())
        mask_y0, mask_y1 = int(ys.min()), int(ys.max())

    # 3) Squeeze the outer eye tails slightly inward (horizontal, smooth vertical falloff) so the lash
    #    tips and brow tails stay on the flat front face instead of wrapping around the temple.
    yy, xx = np.mgrid[0:fh, 0:fw].astype(np.float32)
    ye = float(fh - 1 - 266)
    eye_dx, rel0, squeeze = 75.0, 10.0, 0.30
    dxe = xx - cx
    side = np.sign(dxe)
    rel = np.abs(dxe) - eye_dx
    g = np.clip(1.0 - np.abs(yy - ye) / 30.0, 0.0, 1.0)
    g = g * g * (3.0 - 2.0 * g)
    scale = np.maximum(0.3, 1.0 - squeeze * g)
    src_rel = np.where(rel > rel0, rel0 + (rel - rel0) / scale, rel)
    src_x = np.clip(cx + side * (eye_dx + src_rel), 0.0, fw - 1.0)
    xf = np.floor(src_x).astype(np.int32)
    x0c = np.clip(xf, 0, fw - 1)
    x1c = np.clip(xf + 1, 0, fw - 1)
    fxw = (src_x - xf.astype(np.float32))[..., None]
    arr = (arr[yy.astype(np.int32), x0c] * (1.0 - fxw) + arr[yy.astype(np.int32), x1c] * fxw).astype(np.float32)

    # 4) Cut the dark drawn face-outline stroke (last few px of the mask) and fade over pure,
    #    edge-extended skin: the outer band becomes skin tone with a soft alpha feather so the
    #    projection blends into the cleaned 3D face without a visible border.
    orig_alpha = arr[..., 3].copy()
    core = orig_alpha > 0.85
    for _ in range(5):
        core = core & np.roll(core, 1, 0) & np.roll(core, -1, 0) & np.roll(core, 1, 1) & np.roll(core, -1, 1)
    rgb = arr[..., :3].copy()
    filled = core.copy()
    for _ in range(16):
        acc = np.zeros_like(rgb)
        cnt = np.zeros(filled.shape, dtype=np.float32)
        for dy_, dx_ in ((1, 0), (-1, 0), (0, 1), (0, -1)):
            sf = np.roll(filled, (dy_, dx_), (0, 1))
            srgb = np.roll(rgb, (dy_, dx_), (0, 1))
            acc += srgb * sf[..., None]
            cnt += sf
        newpx = (~filled) & (cnt > 0)
        if not newpx.any():
            break
        rgb[newpx] = (acc[newpx] / cnt[newpx][:, None]).astype(np.float32)
        filled |= newpx
    soft = core.astype(np.float32)
    for _ in range(3):
        soft = (soft + np.roll(soft, 1, 0) + np.roll(soft, -1, 0) + np.roll(soft, 1, 1) + np.roll(soft, -1, 1)) / 5.0
    arr[..., :3] = np.where(core[..., None], arr[..., :3], rgb)
    arr[..., 3] = soft.astype(np.float32)

    face_img.pixels.foreach_set(arr.ravel())
    face_img.update()
    face_img.filepath_raw = str(out_png)
    face_img.file_format = "PNG"
    face_img.save()

    return {
        "width": int(fw),
        "height": int(fh),
        "mask_bbox_px": [mask_x0, mask_y0, mask_x1, mask_y1],
        "mask_center_x_frac": round((mask_x0 + mask_x1 + 1) * 0.5 / fw, 5),
        "mask_center_y_frac": round((mask_y0 + mask_y1 + 1) * 0.5 / fh, 5),
        "mirrored": True,
        "mouth_scale": [1.20, 1.14],
        "eye_tail_squeeze": squeeze,
        "mask_erode_px": 5,
    }


def _match_face_skin_tone(
    base_img: bpy.types.Image,
    face_img: bpy.types.Image,
    low_obj: bpy.types.Object,
    face_z_min: float,
    face_z_max: float,
    work_dir: Path,
) -> dict:
    """Tint the skin pixels of the 2D face crop to the baked body/face skin tone."""
    import numpy as np

    def srgb_to_lin(v):
        return np.where(v <= 0.04045, v / 12.92, np.power((v + 0.055) / 1.055, 2.4))

    def lin_to_srgb(v):
        return np.where(v <= 0.0031308, v * 12.92, 1.055 * np.power(np.clip(v, 0.0, None), 1.0 / 2.4) - 0.055)

    bw, bh = base_img.size
    base_px = np.empty(bw * bh * 4, dtype=np.float32)
    base_img.pixels.foreach_get(base_px)
    base_px = base_px.reshape(bh, bw, 4)

    me = low_obj.data
    uv_layer = me.uv_layers.active or me.uv_layers[0]
    uv_data = uv_layer.data
    mat3 = low_obj.matrix_world.to_3x3()
    target_samples = []
    for poly in me.polygons:
        for li in poly.loop_indices:
            v = me.vertices[me.loops[li].vertex_index]
            vw = low_obj.matrix_world @ v.co
            nw = (mat3 @ v.normal).normalized()
            if not (face_z_min <= vw.z <= face_z_max and abs(vw.x) <= 0.10 and nw.y < -0.40):
                continue
            u, vv = uv_data[li].uv
            x = int((u % 1.0) * bw) % bw
            y = int((vv % 1.0) * bh) % bh
            c = base_px[y, x, :3]
            lum = 0.2126 * c[0] + 0.7152 * c[1] + 0.0722 * c[2]
            if c[0] > 0.50 and c[0] > c[1] * 1.15 and c[0] > c[2] * 1.10 and c[1] > 0.20 and lum > 0.30:
                target_samples.append(c)

    fw, fh = face_img.size
    face_px = np.empty(fw * fh * 4, dtype=np.float32)
    face_img.pixels.foreach_get(face_px)
    face_px = face_px.reshape(fh, fw, 4)
    rgb = face_px[..., :3]
    r, g, b = rgb[..., 0], rgb[..., 1], rgb[..., 2]
    skin_mask = (r > 0.55) & (r > g + 0.10) & (g > b + 0.03) & (b > 0.25) & ((r - b) > 0.18) & (g > 0.30)

    if len(target_samples) < 20 or int(skin_mask.sum()) < 100:
        return {"applied": False, "reason": "not enough skin samples"}

    target = np.median(np.array(target_samples, dtype=np.float32), axis=0)
    source = np.median(rgb[skin_mask], axis=0)
    gain_lin = np.clip(srgb_to_lin(target) / srgb_to_lin(source), 0.25, 2.0)
    matched = lin_to_srgb(np.clip(srgb_to_lin(rgb) * gain_lin, 0.0, 1.0))

    soft = skin_mask.astype(np.float32)
    soft = (
        soft
        + np.roll(soft, 1, axis=0)
        + np.roll(soft, -1, axis=0)
        + np.roll(soft, 1, axis=1)
        + np.roll(soft, -1, axis=1)
    ) / 5.0
    soft = soft[..., None]
    face_px[..., :3] = rgb * (1.0 - soft) + matched * soft
    face_img.pixels.foreach_set(face_px.ravel())
    face_img.update()

    matched_path = work_dir / "face_crop_skinmatched.png"
    face_img.filepath_raw = str(matched_path)
    face_img.file_format = "PNG"
    face_img.save()

    return {
        "applied": True,
        "source_skin_srgb": [round(float(x), 3) for x in source],
        "target_skin_srgb": [round(float(x), 3) for x in target],
        "target_skin_linear": [round(float(x), 4) for x in srgb_to_lin(target)],
        "gain_linear": [round(float(x), 3) for x in gain_lin],
        "skin_pixels_matched": int(skin_mask.sum()),
    }


def measure_front_face_points(obj: bpy.types.Object, mn: Vector, mx: Vector) -> list[tuple[float, float]]:
    """Collect front-facing head vertices (x, z) in mesh meters for F1 face bounds."""
    h = max(1e-5, mx.z - mn.z)
    mat3 = obj.matrix_world.to_3x3()
    points: list[tuple[float, float]] = []
    for v in obj.data.vertices:
        vw = obj.matrix_world @ v.co
        nw = (mat3 @ v.normal).normalized()
        if mn.z + FACE_BAND_LO * h <= vw.z <= mn.z + FACE_BAND_HI * h and nw.y < FACE_MIN_FRONT_NY and abs(vw.x) <= FACE_MAX_ABS_X:
            points.append((vw.x, vw.z))
    return points


def apply_frontal_face_projection(
    low_obj: bpy.types.Object,
    face_crop_png: Path,
    tex_size: int,
    blend_strength: float,
    work_dir: Path,
    face_bounds: dict | None = None,
) -> dict:
    """Project the feathered 2D frontal face crop onto the baked Base Color texture via Cycles EMIT."""
    mn, mx = world_bbox(low_obj)
    h = max(1e-5, mx.z - mn.z)
    mat3 = low_obj.matrix_world.to_3x3()

    front_xs: list[float] = []
    front_zs: list[float] = []
    for v in low_obj.data.vertices:
        vw = low_obj.matrix_world @ v.co
        nw = (mat3 @ v.normal).normalized()
        if mn.z + FACE_BAND_LO * h <= vw.z <= mn.z + FACE_BAND_HI * h and nw.y < FACE_MIN_FRONT_NY and abs(vw.x) <= FACE_MAX_ABS_X:
            front_xs.append(vw.x)
            front_zs.append(vw.z)

    face_img = bpy.data.images.load(str(face_crop_png), check_existing=False)
    face_img.colorspace_settings.name = "sRGB"
    crop_w, crop_h = face_img.size
    crop_aspect = crop_w / float(max(1, crop_h))
    crop_info = _process_face_crop(face_img, work_dir)
    mask_cx_frac = crop_info["mask_center_x_frac"]
    mask_cy_frac = crop_info["mask_center_y_frac"]
    bounds_source = "mesh"

    if face_bounds is not None:
        # F1: use the same mesh face rectangle that produced the image crop.
        face_x_min = float(face_bounds["x_min"])
        face_x_max = float(face_bounds["x_max"])
        face_z_min = float(face_bounds["z_min"])
        face_z_max = float(face_bounds["z_max"])
        span_x = face_x_max - face_x_min
        span_z = face_z_max - face_z_min
    elif len(front_xs) < 20:
        face_cx, face_cz = 0.0, mn.z + 0.89 * h
        raw_w = 0.19
        span_x = raw_w * 1.08
        span_z = span_x / crop_aspect
        face_x_min = face_cx - mask_cx_frac * span_x
        face_z_min = face_cz - mask_cy_frac * span_z
        face_x_max = face_x_min + span_x
        face_z_max = face_z_min + span_z
        bounds_source = "legacy"
    else:
        raw_x_min, raw_x_max = min(front_xs), max(front_xs)
        raw_z_min, raw_z_max = min(front_zs), max(front_zs)
        face_cx = 0.5 * (raw_x_min + raw_x_max)
        face_cz = 0.5 * (raw_z_min + raw_z_max)
        raw_w = max(1e-4, raw_x_max - raw_x_min)
        raw_h = max(1e-4, raw_z_max - raw_z_min)
        # Legacy mask-centre registration (only when no shared mesh face bounds were supplied).
        span_z_base = raw_h * 1.12
        span_x_base = min(span_z_base * crop_aspect, raw_w * 1.05)
        base_z_min = face_cz - 0.5 * span_z_base
        base_x_min = face_cx - 0.5 * span_x_base
        mask_center_z = base_z_min + mask_cy_frac * span_z_base
        mask_center_x = base_x_min + mask_cx_frac * span_x_base
        span_x = span_x_base * 1.08
        span_z = span_x / crop_aspect
        face_x_min = mask_center_x - mask_cx_frac * span_x
        face_z_min = mask_center_z - mask_cy_frac * span_z
        face_x_max = face_x_min + span_x
        face_z_max = face_z_min + span_z
        bounds_source = "legacy"

    face_cx = 0.5 * (face_x_min + face_x_max)
    span_x = max(1e-4, face_x_max - face_x_min)
    span_z = max(1e-4, face_z_max - face_z_min)

    orig_mat = low_obj.data.materials[0] if len(low_obj.data.materials) > 0 else None
    base_img = None
    if orig_mat and orig_mat.use_nodes and orig_mat.node_tree:
        for n in orig_mat.node_tree.nodes:
            if n.type == "TEX_IMAGE" and n.image:
                base_img = n.image
                break
    if base_img is None:
        raise RuntimeError("Base Color image missing on low_obj for face projection.")

    skin_prep = _prepare_baked_skin(base_img, face_img, work_dir)
    gate_img = skin_prep.get("gate_img")
    skin_prep_report = {k: v for k, v in skin_prep.items() if k != "gate_img"}
    if gate_img is not None:
        skin_prep_report["gate_png"] = str(work_dir / "cleanup_gate.png")
    skin_match = _match_face_skin_tone(base_img, face_img, low_obj, face_z_min, face_z_max, work_dir)

    proj_img = bpy.data.images.new(name="Char15F_BaseColor", width=tex_size, height=tex_size, alpha=False)
    proj_img.colorspace_settings.name = "sRGB"

    tmp_mat = bpy.data.materials.new("TempFaceProjMat")
    tmp_mat.use_nodes = True
    nt = tmp_mat.node_tree
    nt.nodes.clear()

    out_node = nt.nodes.new("ShaderNodeOutputMaterial")
    emit_node = nt.nodes.new("ShaderNodeEmission")

    def math_node(op, a=None, b=None, clamp=False):
        n = nt.nodes.new("ShaderNodeMath")
        n.operation = op
        n.use_clamp = clamp
        if a is not None:
            if hasattr(a, "is_output"):
                nt.links.new(a, n.inputs[0])
            else:
                n.inputs[0].default_value = a
        if b is not None:
            if hasattr(b, "is_output"):
                nt.links.new(b, n.inputs[1])
            else:
                n.inputs[1].default_value = b
        return n.outputs["Value"]

    base_tex = nt.nodes.new("ShaderNodeTexImage")
    base_tex.image = base_img

    lock_ch = None
    if gate_img is not None:
        gate_tex = nt.nodes.new("ShaderNodeTexImage")
        gate_tex.image = gate_img
        gate_sep = nt.nodes.new("ShaderNodeSeparateColor")
        nt.links.new(gate_tex.outputs["Color"], gate_sep.inputs["Color"])
        base_gate = gate_sep.outputs["Red"]
        lock_ch = gate_sep.outputs["Green"]
    else:
        gate_val_node = nt.nodes.new("ShaderNodeValue")
        gate_val_node.outputs[0].default_value = 1.0
        base_gate = gate_val_node.outputs[0]

    geom = nt.nodes.new("ShaderNodeNewGeometry")
    sep_pos = nt.nodes.new("ShaderNodeSeparateXYZ")
    sep_nrm = nt.nodes.new("ShaderNodeSeparateXYZ")
    nt.links.new(geom.outputs["Position"], sep_pos.inputs["Vector"])
    nt.links.new(geom.outputs["Normal"], sep_nrm.inputs["Vector"])

    # u = (X - face_x_min) / span_x
    u_sub = nt.nodes.new("ShaderNodeMath")
    u_sub.operation = "SUBTRACT"
    u_sub.inputs[1].default_value = face_x_min
    u_div = nt.nodes.new("ShaderNodeMath")
    u_div.operation = "DIVIDE"
    u_div.inputs[1].default_value = span_x
    nt.links.new(sep_pos.outputs["X"], u_sub.inputs[0])
    nt.links.new(u_sub.outputs["Value"], u_div.inputs[0])

    # v = (Z - face_z_min) / span_z
    v_sub = nt.nodes.new("ShaderNodeMath")
    v_sub.operation = "SUBTRACT"
    v_sub.inputs[1].default_value = face_z_min
    v_div = nt.nodes.new("ShaderNodeMath")
    v_div.operation = "DIVIDE"
    v_div.inputs[1].default_value = span_z
    nt.links.new(sep_pos.outputs["Z"], v_sub.inputs[0])
    nt.links.new(v_sub.outputs["Value"], v_div.inputs[0])

    comb_uv = nt.nodes.new("ShaderNodeCombineXYZ")
    nt.links.new(u_div.outputs["Value"], comb_uv.inputs["X"])
    nt.links.new(v_div.outputs["Value"], comb_uv.inputs["Y"])
    comb_uv.inputs["Z"].default_value = 0.0

    face_tex = nt.nodes.new("ShaderNodeTexImage")
    face_tex.image = face_img
    face_tex.extension = "CLIP"
    nt.links.new(comb_uv.outputs["Vector"], face_tex.inputs["Vector"])

    # front_mask = clamp((-Normal.Y - 0.20) / 0.25, 0.0, 1.0) -> full projection already at ~40 deg face turn
    # so the eye corners, lashes and cheek edges stay sharp.
    ny_neg = nt.nodes.new("ShaderNodeMath")
    ny_neg.operation = "MULTIPLY"
    ny_neg.inputs[1].default_value = -1.0
    ny_sub = nt.nodes.new("ShaderNodeMath")
    ny_sub.operation = "SUBTRACT"
    ny_sub.inputs[1].default_value = 0.20
    ny_div = nt.nodes.new("ShaderNodeMath")
    ny_div.operation = "DIVIDE"
    ny_div.inputs[1].default_value = 0.25
    ny_div.use_clamp = True
    nt.links.new(sep_nrm.outputs["Y"], ny_neg.inputs[0])
    nt.links.new(ny_neg.outputs["Value"], ny_sub.inputs[0])
    nt.links.new(ny_sub.outputs["Value"], ny_div.inputs[0])

    # World-space face override zone (same box as the skin cleanup): inside it the clean-skin fill
    # and the illustration may override raw facial-feature smudges (brows, eyes, lips, raw hair
    # strokes on the temples), except on hair-lock strand triangles (lock channel = 0).
    face_box = math_node(
        "MULTIPLY",
        math_node(
            "MULTIPLY",
            math_node("DIVIDE", math_node("SUBTRACT", sep_pos.outputs["X"], face_cx - 0.086), 0.010, clamp=True),
            math_node("DIVIDE", math_node("SUBTRACT", face_cx + 0.086, sep_pos.outputs["X"]), 0.010, clamp=True),
        ),
        math_node(
            "MULTIPLY",
            math_node("DIVIDE", math_node("SUBTRACT", sep_pos.outputs["Z"], face_z_min + 0.007), 0.008, clamp=True),
            math_node("DIVIDE", math_node("SUBTRACT", face_z_min + 0.176, sep_pos.outputs["Z"]), 0.008, clamp=True),
        ),
    )
    if lock_ch is not None:
        gate_eff = math_node("MAXIMUM", base_gate, math_node("MULTIPLY", face_box, lock_ch))
    else:
        gate_eff = math_node("MAXIMUM", base_gate, face_box)

    fac_mul1 = nt.nodes.new("ShaderNodeMath")
    fac_mul1.operation = "MULTIPLY"
    nt.links.new(face_tex.outputs["Alpha"], fac_mul1.inputs[0])
    nt.links.new(ny_div.outputs["Value"], fac_mul1.inputs[1])
    fac_gate = math_node("MULTIPLY", fac_mul1.outputs["Value"], gate_eff)

    clamped_strength = max(0.0, min(1.0, float(blend_strength)))
    fac_mul2 = nt.nodes.new("ShaderNodeMath")
    fac_mul2.operation = "MULTIPLY"
    fac_mul2.inputs[1].default_value = clamped_strength
    nt.links.new(fac_gate, fac_mul2.inputs[0])

    # Clean the baked raw facial features (blurry brows/eyes/lips) to flat skin tone inside
    # the face region before layering the sharp 2D face crop on top.
    base_clean = base_tex.outputs["Color"]
    if skin_match.get("applied"):
        # Erase all old raw facial features (brows, eyes, nose, lips, raw hair strokes) inside
        # face_box before projecting the clean crop.
        clean_gate = math_node("DIVIDE", ny_neg.outputs["Value"], 0.25, clamp=True)
        clean_shape = math_node("MULTIPLY", face_box, clean_gate)
        fill_fac = math_node("MULTIPLY", clean_shape, gate_eff)

        skin_color = nt.nodes.new("ShaderNodeRGB")
        lin = skin_match["target_skin_linear"]
        skin_color.outputs[0].default_value = (lin[0], lin[1], lin[2], 1.0)
        clean_mix = nt.nodes.new("ShaderNodeMix")
        clean_mix.data_type = "RGBA"
        clean_mix.blend_type = "MIX"
        c_fac = clean_mix.inputs.get("Factor", clean_mix.inputs[0])
        c_a = clean_mix.inputs.get("A", clean_mix.inputs[6])
        c_b = clean_mix.inputs.get("B", clean_mix.inputs[7])
        c_res = clean_mix.outputs.get("Result", clean_mix.outputs[2])
        nt.links.new(fill_fac, c_fac)
        nt.links.new(base_tex.outputs["Color"], c_a)
        nt.links.new(skin_color.outputs[0], c_b)
        base_clean = c_res

    mix_node = nt.nodes.new("ShaderNodeMix")
    mix_node.data_type = "RGBA"
    mix_node.blend_type = "MIX"
    mix_fac = mix_node.inputs.get("Factor", mix_node.inputs[0])
    mix_a = mix_node.inputs.get("A", mix_node.inputs[6])
    mix_b = mix_node.inputs.get("B", mix_node.inputs[7])
    mix_res = mix_node.outputs.get("Result", mix_node.outputs[2])
    nt.links.new(fac_mul2.outputs["Value"], mix_fac)
    nt.links.new(base_clean, mix_a)
    nt.links.new(face_tex.outputs["Color"], mix_b)
    nt.links.new(mix_res, emit_node.inputs["Color"])
    nt.links.new(emit_node.outputs["Emission"], out_node.inputs["Surface"])

    # Unlinked target image node for baking (2x supersampled, downsampled afterwards)
    bake_ss = 2
    bake_img = bpy.data.images.new(
        name="Char15F_BakeHi", width=tex_size * bake_ss, height=tex_size * bake_ss, alpha=False
    )
    bake_img.colorspace_settings.name = "sRGB"
    target_tex = nt.nodes.new("ShaderNodeTexImage")
    target_tex.image = bake_img
    for n in nt.nodes:
        n.select = False
    target_tex.select = True
    nt.nodes.active = target_tex

    low_obj.data.materials.clear()
    low_obj.data.materials.append(tmp_mat)

    scene = bpy.context.scene
    scene.render.engine = "CYCLES"
    scene.cycles.device = "CPU"
    scene.cycles.samples = 1
    scene.cycles.use_denoising = False
    scene.render.bake.use_selected_to_active = False
    scene.render.bake.margin = 4
    scene.render.bake.margin_type = "EXTEND"

    bpy.ops.object.select_all(action="DESELECT")
    low_obj.select_set(True)
    bpy.context.view_layer.objects.active = low_obj
    bpy.ops.object.bake(type="EMIT")

    import numpy as np

    hi_w = tex_size * bake_ss
    hi = np.empty(hi_w * hi_w * 4, dtype=np.float32)
    bake_img.pixels.foreach_get(hi)
    hi = hi.reshape(tex_size, bake_ss, tex_size, bake_ss, 4).mean(axis=(1, 3))
    proj_img.pixels.foreach_set(hi.ravel())
    proj_img.update()
    bpy.data.images.remove(bake_img)

    out_png = work_dir / "char15f_basecolor.png"
    proj_img.filepath_raw = str(out_png)
    proj_img.file_format = "PNG"
    proj_img.save()
    proj_img.pack()

    # Restore original material with projected texture
    if orig_mat is not None:
        for n in orig_mat.node_tree.nodes:
            if n.type == "TEX_IMAGE":
                n.image = proj_img
                break
        low_obj.data.materials.clear()
        low_obj.data.materials.append(orig_mat)
    bpy.data.materials.remove(tmp_mat, do_unlink=True)

    return {
        "enabled": True,
        "face_vertices_matched": len(front_xs),
        "face_bounds_source": bounds_source,
        "face_bounds_x": [round(face_x_min, 4), round(face_x_max, 4)],
        "face_bounds_z": [round(face_z_min, 4), round(face_z_max, 4)],
        "face_span": {"x": round(span_x, 4), "z": round(span_z, 4)},
        "blend_strength": round(clamped_strength, 3),
        "bake_supersample": bake_ss,
        "crop_processing": crop_info,
        "skin_recolor": skin_prep_report,
        "skin_match": skin_match,
    }


def apply_body_front_projection(
    low_obj: bpy.types.Object,
    ref_png: Path,
    tex_size: int,
    blend_strength: float,
    palette_strength: float,
    back_tone_strength: float,
    work_dir: Path,
    face_exclude_z: float | None = None,
) -> dict:
    """Project the reference front lines onto the whole body by surface angle (D3D-STYLE-01).

    Front-facing surfaces (normal.y <= BODY_FULL_NY) receive the reference lines, grazing
    side faces fade to zero so arms do not double-project onto the torso, the back keeps the
    baked colour aligned toward the reference tone, and the baked texture is calmed toward a
    small k-means palette.
    """
    import numpy as np

    mn, mx = world_bbox(low_obj)
    h = max(1e-5, mx.z - mn.z)
    mat3 = low_obj.matrix_world.to_3x3()

    arm_pts: list[tuple[float, float]] = []
    torso_pts: list[tuple[float, float]] = []
    arm_nys: list[float] = []
    for v in low_obj.data.vertices:
        vw = low_obj.matrix_world @ v.co
        if not (mn.z + 0.35 * h <= vw.z <= mn.z + 0.90 * h):
            continue
        ny = (mat3 @ v.normal).normalized().y
        if abs(vw.x) > 0.16 * h:
            arm_pts.append((vw.x, vw.z))
            arm_nys.append(ny)
        elif abs(vw.x) <= 0.12 * h:
            torso_pts.append((vw.x, vw.z))
    overlap = style_projection.arm_double_projection_risk(arm_pts, torso_pts)
    overlap["arm_side_facing_share"] = round(style_projection.side_facing_share(arm_nys), 4)

    ref_img = bpy.data.images.load(str(ref_png), check_existing=False)
    ref_img.colorspace_settings.name = "sRGB"
    img_w, img_h = ref_img.size
    ref_lin = np.empty(img_w * img_h * 4, dtype=np.float32)
    ref_img.pixels.foreach_get(ref_lin)
    ref_lin = ref_lin.reshape(img_h, img_w, 4)
    # Foreground mask: alpha when present, else colour distance from the corner background.
    alpha = ref_lin[:, :, 3]
    if float(alpha.min()) < 0.98:
        fg_mask = alpha > 0.06
    else:
        corners = np.array([
            ref_lin[0, 0, :3], ref_lin[0, -1, :3], ref_lin[-1, 0, :3], ref_lin[-1, -1, :3]
        ], dtype=np.float32)
        bg = corners.mean(axis=0)
        dist = np.sqrt(((ref_lin[:, :, :3] - bg) ** 2).sum(axis=2))
        fg_mask = dist > 0.03
    ys, xs = np.nonzero(fg_mask)
    if len(xs) == 0:
        raise RuntimeError(f"No foreground found in reference image: {ref_png}")
    bx0, bx1 = int(xs.min()), int(xs.max()) + 1
    by0, by1 = int(ys.min()), int(ys.max()) + 1  # image rows are bottom-up in Blender
    ppm = (by1 - by0) / float(h)

    def lin_to_srgb(v):
        v = np.clip(v, 0.0, 1.0)
        return np.where(v <= 0.0031308, v * 12.92, 1.055 * np.power(v, 1.0 / 2.4) - 0.055)

    def srgb_to_lin(v):
        v = np.clip(v, 0.0, 1.0)
        return np.where(v <= 0.04045, v / 12.92, np.power((v + 0.055) / 1.055, 2.4))

    # Sample foreground pixels for the back tone and palette (in sRGB 0..255).
    stride = max(1, int(np.sqrt(len(xs) / 6000.0)) + 1)
    sample_ys = ys[::stride]
    sample_xs = xs[::stride]
    srgb_sample = lin_to_srgb(ref_lin[sample_ys, sample_xs, :3])
    rgba_sample = [
        (float(srgb_sample[i, 0] * 255.0), float(srgb_sample[i, 1] * 255.0), float(srgb_sample[i, 2] * 255.0), 255.0)
        for i in range(len(srgb_sample))
    ]
    back_tone_srgb = style_projection.mean_opaque_color(rgba_sample, skip_skin=True)
    back_tone_lin = tuple(float(srgb_to_lin(np.float32(back_tone_srgb[i]))) for i in range(3))
    palette_samples = [(float(c[0]), float(c[1]), float(c[2])) for c in srgb_sample.tolist()]
    _, palette, palette_stats = style_projection.calm_palette(
        palette_samples, strength=palette_strength, palette_size=style_projection.PALETTE_SIZE
    )

    orig_mat = low_obj.data.materials[0] if len(low_obj.data.materials) > 0 else None
    base_img = None
    if orig_mat and orig_mat.use_nodes and orig_mat.node_tree:
        for n in orig_mat.node_tree.nodes:
            if n.type == "TEX_IMAGE" and n.image:
                base_img = n.image
                break
    if base_img is None:
        raise RuntimeError("Base Color image missing on low_obj for body projection.")

    z_cut = float(face_exclude_z) if face_exclude_z is not None else (mn.z + 0.86 * h)
    proj_img = bpy.data.images.new(name="Style01_BaseColor", width=tex_size, height=tex_size, alpha=False)
    proj_img.colorspace_settings.name = "sRGB"

    tmp_mat = bpy.data.materials.new("TempBodyProjMat")
    tmp_mat.use_nodes = True
    nt = tmp_mat.node_tree
    nt.nodes.clear()
    out_node = nt.nodes.new("ShaderNodeOutputMaterial")
    emit_node = nt.nodes.new("ShaderNodeEmission")

    def math_node(op, a=None, b=None, clamp=False):
        n = nt.nodes.new("ShaderNodeMath")
        n.operation = op
        n.use_clamp = clamp
        for idx, val in ((0, a), (1, b)):
            if val is None:
                continue
            if hasattr(val, "is_output"):
                nt.links.new(val, n.inputs[idx])
            else:
                n.inputs[idx].default_value = val
        return n.outputs["Value"]

    def smooth_node(t_out):
        t2 = math_node("MULTIPLY", t_out, t_out)
        three_minus = math_node("SUBTRACT", 3.0, math_node("MULTIPLY", t_out, 2.0))
        return math_node("MULTIPLY", t2, three_minus)

    base_tex = nt.nodes.new("ShaderNodeTexImage")
    base_tex.image = base_img
    geom = nt.nodes.new("ShaderNodeNewGeometry")
    sep_pos = nt.nodes.new("ShaderNodeSeparateXYZ")
    sep_nrm = nt.nodes.new("ShaderNodeSeparateXYZ")
    nt.links.new(geom.outputs["Position"], sep_pos.inputs["Vector"])
    nt.links.new(geom.outputs["Normal"], sep_nrm.inputs["Vector"])

    # u = (cx + X * ppm) / W ; v = (by0 + (Z - mn.z) * ppm) / H
    u_mul = math_node("MULTIPLY", sep_pos.outputs["X"], ppm / float(img_w))
    u_add = math_node("ADD", u_mul, (0.5 * (bx0 + bx1)) / float(img_w))
    v_mul = math_node("MULTIPLY", sep_pos.outputs["Z"], ppm / float(img_h))
    v_add = math_node("ADD", v_mul, (by0 - mn.z * ppm) / float(img_h))
    comb_uv = nt.nodes.new("ShaderNodeCombineXYZ")
    nt.links.new(u_add, comb_uv.inputs["X"])
    nt.links.new(v_add, comb_uv.inputs["Y"])
    ref_tex = nt.nodes.new("ShaderNodeTexImage")
    ref_tex.image = ref_img
    ref_tex.extension = "CLIP"
    nt.links.new(comb_uv.outputs["Vector"], ref_tex.inputs["Vector"])

    # Front weight: smoothstep(0,1, clamp((ZERO_NY - ny) / (ZERO_NY - FULL_NY)))
    front_t = math_node(
        "DIVIDE",
        math_node("SUBTRACT", style_projection.BODY_ZERO_NY, sep_nrm.outputs["Y"]),
        style_projection.BODY_ZERO_NY - style_projection.BODY_FULL_NY,
        clamp=True,
    )
    front_w = smooth_node(front_t)
    # Body zone: do not overwrite the face area (handled by FACE projection).
    zone = math_node("DIVIDE", math_node("SUBTRACT", z_cut, sep_pos.outputs["Z"]), 0.01, clamp=True)
    fac = math_node("MULTIPLY", ref_tex.outputs["Alpha"], front_w)
    fac = math_node("MULTIPLY", fac, zone)
    fac = math_node("MULTIPLY", fac, max(0.0, min(1.0, float(blend_strength))))

    # Back tone: smoothstep((ny - start) / (end - start)) * back_tone_strength
    back_t = math_node(
        "DIVIDE",
        math_node("SUBTRACT", sep_nrm.outputs["Y"], style_projection.BACK_TONE_START_NY),
        style_projection.BACK_TONE_END_NY - style_projection.BACK_TONE_START_NY,
        clamp=True,
    )
    back_w = smooth_node(back_t)
    back_fac = math_node("MULTIPLY", back_w, max(0.0, min(1.0, float(back_tone_strength))))

    back_col = nt.nodes.new("ShaderNodeRGB")
    back_col.outputs[0].default_value = (back_tone_lin[0], back_tone_lin[1], back_tone_lin[2], 1.0)
    back_mix = nt.nodes.new("ShaderNodeMix")
    back_mix.data_type = "RGBA"
    back_mix.blend_type = "MIX"
    nt.links.new(back_fac, back_mix.inputs.get("Factor", back_mix.inputs[0]))
    nt.links.new(base_tex.outputs["Color"], back_mix.inputs.get("A", back_mix.inputs[6]))
    nt.links.new(back_col.outputs[0], back_mix.inputs.get("B", back_mix.inputs[7]))
    base_clean = back_mix.outputs.get("Result", back_mix.outputs[2])

    mix_node = nt.nodes.new("ShaderNodeMix")
    mix_node.data_type = "RGBA"
    mix_node.blend_type = "MIX"
    nt.links.new(fac, mix_node.inputs.get("Factor", mix_node.inputs[0]))
    nt.links.new(base_clean, mix_node.inputs.get("A", mix_node.inputs[6]))
    nt.links.new(ref_tex.outputs["Color"], mix_node.inputs.get("B", mix_node.inputs[7]))
    nt.links.new(mix_node.outputs.get("Result", mix_node.outputs[2]), emit_node.inputs["Color"])
    nt.links.new(emit_node.outputs["Emission"], out_node.inputs["Surface"])

    bake_ss = 2
    hi_w = tex_size * bake_ss
    bake_img = bpy.data.images.new(name="Style01_BakeHi", width=hi_w, height=hi_w, alpha=False)
    bake_img.colorspace_settings.name = "sRGB"
    target_tex = nt.nodes.new("ShaderNodeTexImage")
    target_tex.image = bake_img
    for n in nt.nodes:
        n.select = False
    target_tex.select = True
    nt.nodes.active = target_tex

    low_obj.data.materials.clear()
    low_obj.data.materials.append(tmp_mat)
    scene = bpy.context.scene
    scene.render.engine = "CYCLES"
    scene.cycles.device = "CPU"
    scene.cycles.samples = 1
    scene.cycles.use_denoising = False
    scene.render.bake.use_selected_to_active = False
    scene.render.bake.margin = 4
    scene.render.bake.margin_type = "EXTEND"
    bpy.ops.object.select_all(action="DESELECT")
    low_obj.select_set(True)
    bpy.context.view_layer.objects.active = low_obj
    bpy.ops.object.bake(type="EMIT")

    hi = np.empty(hi_w * hi_w * 4, dtype=np.float32)
    bake_img.pixels.foreach_get(hi)
    hi = hi.reshape(tex_size, bake_ss, tex_size, bake_ss, 4).mean(axis=(1, 3))
    bpy.data.images.remove(bake_img)

    # Palette calming on the baked texture: blend each texel toward its nearest palette colour.
    palette_arr = np.array(palette, dtype=np.float32) if palette else np.zeros((0, 3), dtype=np.float32)
    pal_strength = max(0.0, min(1.0, float(palette_strength)))
    if len(palette_arr) > 0 and pal_strength > 0.0:
        rgb_lin = hi[:, :, :3]
        rgb_srgb = lin_to_srgb(rgb_lin).reshape(-1, 3)
        calmed = np.empty_like(rgb_srgb)
        chunk = 262144
        for start in range(0, rgb_srgb.shape[0], chunk):
            part = rgb_srgb[start:start + chunk]
            d = ((part[:, None, :] - palette_arr[None, :, :]) ** 2).sum(axis=2)
            idx = d.argmin(axis=1)
            nearest = palette_arr[idx]
            calmed[start:start + chunk] = part + (nearest - part) * pal_strength
        hi[:, :, :3] = srgb_to_lin(calmed.reshape(tex_size, tex_size, 3))
        palette_stats["applied_strength"] = round(pal_strength, 3)

    proj_img.pixels.foreach_set(hi.ravel())
    proj_img.update()
    out_png = work_dir / "style01_body_basecolor.png"
    proj_img.filepath_raw = str(out_png)
    proj_img.file_format = "PNG"
    proj_img.save()
    proj_img.pack()

    if orig_mat is not None:
        for n in orig_mat.node_tree.nodes:
            if n.type == "TEX_IMAGE":
                n.image = proj_img
                break
        low_obj.data.materials.clear()
        low_obj.data.materials.append(orig_mat)
    bpy.data.materials.remove(tmp_mat, do_unlink=True)
    bpy.data.images.remove(ref_img)

    return {
        "enabled": True,
        "blend_strength": round(max(0.0, min(1.0, float(blend_strength))), 3),
        "projection": {
            "full_ny": style_projection.BODY_FULL_NY,
            "zero_ny": style_projection.BODY_ZERO_NY,
            "face_exclude_z": round(z_cut, 4),
            "ref_fg_bbox": [bx0, by0, bx1, by1],
            "pixels_per_meter": round(ppm, 2),
        },
        "arm_double_projection": overlap,
        "back_tone": {
            "strength": round(max(0.0, min(1.0, float(back_tone_strength))), 3),
            "target_srgb": back_tone_srgb,
            "start_ny": style_projection.BACK_TONE_START_NY,
            "end_ny": style_projection.BACK_TONE_END_NY,
        },
        "palette": {
            "colors": palette,
            "stats": palette_stats,
        },
        "bake_supersample": bake_ss,
        "out_png": str(out_png),
    }


def collect_material_info(obj: bpy.types.Object) -> list[dict]:
    info = []
    for mat in obj.data.materials:
        if not mat:
            continue
        imgs = []
        if mat.use_nodes and mat.node_tree:
            for node in mat.node_tree.nodes:
                if node.type == "TEX_IMAGE" and node.image:
                    imgs.append(
                        {
                            "name": node.image.name,
                            "size": [int(node.image.size[0]), int(node.image.size[1])],
                            "file_format": node.image.file_format,
                        }
                    )
        info.append({"name": mat.name, "images": imgs})
    return info


def look_at(cam_obj: bpy.types.Object, pos: tuple[float, float, float], target: tuple[float, float, float]) -> None:
    cam_obj.location = Vector(pos)
    direction = Vector(target) - cam_obj.location
    cam_obj.rotation_euler = direction.to_track_quat("-Z", "Y").to_euler()


def setup_cycles_studio(panel_size: int, samples: int) -> bpy.types.Object:
    scene = bpy.context.scene
    scene.render.engine = "CYCLES"
    scene.cycles.device = "CPU"
    scene.cycles.samples = samples
    scene.cycles.use_adaptive_sampling = True
    scene.cycles.use_denoising = False
    scene.cycles.max_bounces = 2
    scene.cycles.diffuse_bounces = 1
    scene.cycles.glossy_bounces = 1
    scene.render.resolution_x = panel_size
    scene.render.resolution_y = panel_size
    scene.render.resolution_percentage = 100
    scene.render.image_settings.file_format = "PNG"
    scene.view_settings.view_transform = "Standard"
    scene.view_settings.exposure = 0.0

    world = bpy.data.worlds.new("StudioWorld")
    scene.world = world
    world.use_nodes = True
    bg = world.node_tree.nodes.get("Background")
    if bg:
        bg.inputs["Color"].default_value = (0.88, 0.90, 0.92, 1.0)
        bg.inputs["Strength"].default_value = 0.95

    def add_sun(name: str, rot_deg: tuple[float, float, float], energy: float) -> None:
        ld = bpy.data.lights.new(name=name, type="SUN")
        ld.energy = energy
        ld.angle = math.radians(18.0)
        lo = bpy.data.objects.new(name=name, object_data=ld)
        lo.rotation_euler = tuple(math.radians(a) for a in rot_deg)
        scene.collection.objects.link(lo)

    add_sun("KeyLight", (52, 0, -25), 2.1)
    add_sun("FillLight", (65, 0, 145), 1.4)
    add_sun("RimLight", (35, 0, 180), 0.7)

    cam_data = bpy.data.cameras.new("QACam")
    cam_data.lens = 50.0
    cam_data.clip_start = 0.01
    cam_data.clip_end = 100.0
    cam_obj = bpy.data.objects.new("QACam", cam_data)
    scene.collection.objects.link(cam_obj)
    scene.camera = cam_obj
    return cam_obj


def estimate_hand_center(obj: bpy.types.Object) -> tuple[float, float, float]:
    verts = [obj.matrix_world @ v.co for v in obj.data.vertices]
    band = [v for v in verts if 0.65 <= v.z <= 1.50 and v.x > 0.25]
    if not band:
        mn, mx = world_bbox(obj)
        return (mx.x * 0.85, 0.0, mn.z + 0.52 * (mx.z - mn.z))
    max_x = max(v.x for v in band)
    hand_verts = [v for v in band if v.x >= max_x - 0.14]
    return (
        sum(v.x for v in hand_verts) / len(hand_verts),
        sum(v.y for v in hand_verts) / len(hand_verts),
        sum(v.z for v in hand_verts) / len(hand_verts),
    )


def estimate_head_center(obj: bpy.types.Object) -> tuple[float, float, float]:
    mn, mx = world_bbox(obj)
    h = mx.z - mn.z
    verts = [obj.matrix_world @ v.co for v in obj.data.vertices]
    head_verts = [v for v in verts if v.z >= mn.z + 0.83 * h]
    if not head_verts:
        return (0.0, 0.0, mn.z + 0.89 * h)
    return (
        sum(v.x for v in head_verts) / len(head_verts),
        sum(v.y for v in head_verts) / len(head_verts),
        sum(v.z for v in head_verts) / len(head_verts),
    )


def render_panels(obj: bpy.types.Object, work_dir: Path, panel_size: int, samples: int) -> dict[str, Path]:
    work_dir.mkdir(parents=True, exist_ok=True)
    cam = setup_cycles_studio(panel_size, samples)
    scene = bpy.context.scene

    mn, mx = world_bbox(obj)
    h = mx.z - mn.z
    mid_z = mn.z + 0.50 * h
    head_c = estimate_head_center(obj)
    hand_c = estimate_hand_center(obj)

    views = {
        "front": ((0.0, -3.55, mid_z), (0.0, 0.0, mid_z), 50.0),
        "side": ((3.55, 0.0, mid_z), (0.0, 0.0, mid_z), 50.0),
        "back": ((0.0, 3.55, mid_z), (0.0, 0.0, mid_z), 50.0),
        "face_closeup": ((head_c[0], head_c[1] - 0.85, head_c[2] + 0.02), head_c, 65.0),
        "face_34_left": ((head_c[0] - 0.55, head_c[1] - 0.68, head_c[2] + 0.05), head_c, 65.0),
        "face_34_right": ((head_c[0] + 0.55, head_c[1] - 0.68, head_c[2] + 0.05), head_c, 65.0),
        "hand_closeup": ((hand_c[0] + 0.04, hand_c[1] - 0.62, hand_c[2] + 0.02), hand_c, 65.0),
    }

    paths: dict[str, Path] = {}
    for name, (pos, target, lens) in views.items():
        cam.data.lens = lens
        look_at(cam, pos, target)
        out_path = work_dir / f"{name}.png"
        scene.render.filepath = str(out_path)
        bpy.ops.render.render(write_still=True)
        paths[name] = out_path
    return paths


def compose_sheet_via_python(
    ref_path: str,
    panel_paths: dict[str, Path],
    out_sheet: Path,
    panel_size: int,
    stats_line: str,
    header_title: str = "CHAR-15D Comparison Sheet",
) -> None:
    """Compose the 3x2 sheet using PIL in-process or via system python3 if Blender lacks PIL."""
    payload = {
        "ref": ref_path,
        "panels": {k: str(v) for k, v in panel_paths.items()},
        "out": str(out_sheet),
        "panel_size": panel_size,
        "stats_line": stats_line,
        "header_title": header_title,
    }
    code = r"""
import json, sys
from pathlib import Path
from PIL import Image, ImageDraw, ImageFont

cfg = json.loads(sys.argv[1])
panel_size = int(cfg["panel_size"])
margin = 16
label_h = 34
header_h = 44
p = cfg["panels"]
slots = [
    ("1. Referenz (Porträt)", Path(cfg["ref"]) if cfg["ref"] and Path(cfg["ref"]).is_file() else None),
    ("2. Vorn (-Y)", Path(p["front"])),
    ("3. Seite (+X)", Path(p["side"])),
    ("4. Hinten (+Y)", Path(p["back"])),
    ("5. Nahaufnahme Gesicht (frontal)", Path(p["face_closeup"])),
    ("6. Nahaufnahme Hand", Path(p["hand_closeup"])),
]
if "face_34_left" in p and "face_34_right" in p:
    slots = [
        ("1. Referenz (Porträt)", Path(cfg["ref"]) if cfg["ref"] and Path(cfg["ref"]).is_file() else None),
        ("2. Vorn (-Y)", Path(p["front"])),
        ("3. Seite (+X)", Path(p["side"])),
        ("4. Hinten (+Y)", Path(p["back"])),
        ("5. Gesicht frontal", Path(p["face_closeup"])),
        ("6. Gesicht 3/4 links", Path(p["face_34_left"])),
        ("7. Gesicht 3/4 rechts", Path(p["face_34_right"])),
        ("8. Nahaufnahme Hand", Path(p["hand_closeup"])),
    ]
cols = 4 if len(slots) > 6 else 3
rows = (len(slots) + cols - 1) // cols
sheet_w = cols * panel_size + (cols + 1) * margin
sheet_h = header_h + rows * (panel_size + label_h) + (rows + 1) * margin

canvas = Image.new("RGB", (sheet_w, sheet_h), (26, 29, 34))
draw = ImageDraw.Draw(canvas)
try:
    font = ImageFont.truetype("/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf", 19)
    font_sm = ImageFont.truetype("/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf", 16)
except Exception:
    font = ImageFont.load_default()
    font_sm = font

draw.text((margin, 12), f"{cfg['header_title']}  |  {cfg['stats_line']}", fill=(240, 244, 248), font=font)

def fit_image(path: Path, bg=(232, 236, 240)):
    img = Image.open(path).convert("RGB")
    bg_img = Image.new("RGB", (panel_size, panel_size), bg)
    img.thumbnail((panel_size, panel_size), Image.Resampling.LANCZOS)
    bg_img.paste(img, ((panel_size - img.width) // 2, (panel_size - img.height) // 2))
    return bg_img

for idx, (label, path) in enumerate(slots):
    r, c = idx // cols, idx % cols
    x = margin + c * (panel_size + margin)
    y = header_h + margin + r * (panel_size + label_h + margin)
    if path is not None and path.is_file():
        panel_img = fit_image(path)
    else:
        panel_img = Image.new("RGB", (panel_size, panel_size), (45, 48, 56))
    canvas.paste(panel_img, (x, y + label_h))
    draw.rectangle([x, y, x + panel_size, y + label_h], fill=(42, 47, 56))
    draw.text((x + 12, y + 7), label, fill=(245, 247, 250), font=font_sm)

out_path = Path(cfg["out"])
out_path.parent.mkdir(parents=True, exist_ok=True)
canvas.save(out_path, format="PNG", optimize=True)
"""
    try:
        import PIL  # noqa: F401
        ns = {"__name__": "__main__"}
        old_argv = sys.argv
        sys.argv = ["compose", json.dumps(payload)]
        try:
            exec(compile(code, "compose_sheet", "exec"), ns)
        finally:
            sys.argv = old_argv
    except ImportError:
        subprocess.run(["python3", "-c", code, json.dumps(payload)], check=True)


def main() -> int:
    t0 = time.monotonic()
    args = parse_args()
    src_path = Path(args.src).resolve()
    out_glb = Path(args.out).resolve()
    out_sheet = Path(args.sheet).resolve()
    work_dir = Path(args.work_dir).resolve()

    if not src_path.is_file():
        raise FileNotFoundError(f"Source GLB not found: {src_path}")
    if args.target_height <= 0:
        raise ValueError("--target-height must be greater than 0 (pass targetHeight from the queue).")
    if args.face_projection:
        if not args.ref:
            raise ValueError("--face-projection requires --ref <input image>; no test-face fallback.")
        if not Path(args.ref).is_file():
            raise FileNotFoundError(f"--ref image not found: {args.ref}")
        if args.face_image and not Path(args.face_image).is_file():
            raise FileNotFoundError(f"--face-image not found: {args.face_image}")

    clear_scene()
    bpy.ops.import_scene.gltf(filepath=str(src_path))
    meshes = [o for o in bpy.context.scene.objects if o.type == "MESH"]
    if not meshes:
        raise RuntimeError("No mesh found in imported GLB.")

    bpy.ops.object.select_all(action="DESELECT")
    for m in meshes:
        m.select_set(True)
    bpy.context.view_layer.objects.active = meshes[0]
    if len(meshes) > 1:
        bpy.ops.object.join()
    high_obj = bpy.context.view_layer.objects.active
    high_obj.name = "RawHighMesh"

    raw_tris = tri_count(high_obj)
    raw_verts = len(high_obj.data.vertices)
    raw_mn, raw_mx = world_bbox(high_obj)

    normalize_transform(high_obj, target_height=args.target_height, yaw_deg=args.yaw_deg)

    cleanup_stats: dict = {}
    obj, parts_total, parts_dropped = weld_decimate_and_rebake(
        high_obj,
        target_tris=args.target_tris,
        tex_size=args.tex_size,
        min_part_ratio=args.min_part_ratio,
        work_dir=work_dir,
        head_uv_scale=args.head_uv_scale,
        stats=cleanup_stats,
    )

    face_proj_report: dict = {"enabled": False}
    if args.face_projection:
        # F1: measure the face bounds on the mesh first, then project them into the image.
        face_mn, face_mx = world_bbox(obj)
        front_points = measure_front_face_points(obj, face_mn, face_mx)
        face_bounds = compute_face_bounds(front_points, mesh_min_z=face_mn.z, mesh_max_z=face_mx.z)
        face_crop_png = work_dir / "face_crop_feathered.png"
        crop_info = prepare_face_crop_via_python(
            ref_path=args.ref,
            face_ref_path=args.face_ref,
            crop_spec=args.face_crop,
            out_crop_png=face_crop_png,
            face_bounds=face_bounds,
            mesh_min_z=face_mn.z,
            mesh_max_z=face_mx.z,
            face_image_path=args.face_image,
        )
        face_proj_report = apply_frontal_face_projection(
            low_obj=obj,
            face_crop_png=face_crop_png,
            tex_size=args.tex_size,
            blend_strength=args.face_blend_strength,
            work_dir=work_dir,
            face_bounds=face_bounds,
        )
        face_proj_report["crop_px"] = crop_info.get("crop_px")
        face_proj_report["crop_info"] = crop_info
        face_proj_report["face_image_used"] = crop_info.get("crop_source") == "portrait-landmarks"
        face_proj_report["edge_fade"] = {"crop_border_alpha_max": crop_info.get("border_alpha_max")}
        face_proj_report["face_vertices_matched"] = len(front_points)
        face_proj_report["mesh_height_m"] = round(face_mx.z - face_mn.z, 4)

    body_proj_report: dict = {"enabled": False}
    if args.body_projection:
        if not args.ref:
            raise ValueError("--body-projection requires --ref <input image>.")
        if not Path(args.ref).is_file():
            raise FileNotFoundError(f"--ref image not found: {args.ref}")
        b_mn, b_mx = world_bbox(obj)
        b_points = measure_front_face_points(obj, b_mn, b_mx)
        b_bounds = compute_face_bounds(b_points, mesh_min_z=b_mn.z, mesh_max_z=b_mx.z)
        body_proj_report = apply_body_front_projection(
            low_obj=obj,
            ref_png=Path(args.ref).resolve(),
            tex_size=args.tex_size,
            blend_strength=args.body_blend_strength,
            palette_strength=args.palette_strength,
            back_tone_strength=args.back_tone_strength,
            work_dir=work_dir,
            face_exclude_z=b_bounds["z_min"] - 0.005,
        )

    blendshape_report: dict = {"enabled": False}
    if args.face_blendshapes:
        bs_mn, bs_mx = world_bbox(obj)
        bs_points = measure_front_face_points(obj, bs_mn, bs_mx)
        bs_bounds = compute_face_bounds(bs_points, mesh_min_z=bs_mn.z, mesh_max_z=bs_mx.z)
        bs_names = apply_face_blendshapes(obj, bs_bounds, max_ny=-0.15)
        blendshape_report = {
            "enabled": True,
            "shapes": list(bs_names),
            "shape_count": len(bs_names),
            "face_bounds": {k: round(float(v), 4) for k, v in bs_bounds.items()},
            "front_normal_max_y": -0.15,
            "vertices_total": len(obj.data.vertices),
        }

    clean_tris = tri_count(obj)
    clean_verts = len(obj.data.vertices)
    mn, mx = world_bbox(obj)
    mat_info = collect_material_info(obj)

    out_glb.parent.mkdir(parents=True, exist_ok=True)
    bpy.ops.object.select_all(action="DESELECT")
    obj.select_set(True)
    bpy.context.view_layer.objects.active = obj
    bpy.ops.export_scene.gltf(
        filepath=str(out_glb),
        export_format="GLB",
        use_selection=True,
        export_yup=True,
        export_apply=True,
        export_texcoords=True,
        export_normals=True,
        export_materials="EXPORT",
        export_morph=bool(blendshape_report.get("shape_count")),
    )

    panel_paths = render_panels(obj, work_dir=work_dir, panel_size=args.panel_size, samples=args.samples)
    stats_line = (
        f"{raw_tris:,} -> {clean_tris:,} tris ({clean_verts:,} verts) | "
        f"{mx.z - mn.z:.2f}m | Z_min={mn.z:.4f}m | "
        f"{out_glb.stat().st_size / (1024 * 1024):.2f} MB"
    )
    sheet_title = (
        f"CHAR-15F ({args.character_id}) Face Projection"
        if face_proj_report.get("enabled")
        else f"CHAR-15D ({args.character_id}) Comparison Sheet"
    )
    compose_sheet_via_python(
        ref_path=args.ref,
        panel_paths=panel_paths,
        out_sheet=out_sheet,
        panel_size=args.panel_size,
        stats_line=stats_line,
        header_title=sheet_title,
    )

    report = {
        "task": "CHAR-15F" if face_proj_report.get("enabled") else "CHAR-15D",
        "character_id": args.character_id,
        "source_glb": str(src_path),
        "source_bytes": src_path.stat().st_size,
        "output_glb": str(out_glb),
        "output_bytes": out_glb.stat().st_size,
        "output_mb": round(out_glb.stat().st_size / (1024 * 1024), 2),
        "comparison_sheet": str(out_sheet),
        "face_projection": face_proj_report,
        "body_projection": body_proj_report,
        "blendshapes": blendshape_report,
        "raw": {
            "triangles": raw_tris,
            "vertices": raw_verts,
            "height_m": round(raw_mx.z - raw_mn.z, 4),
            "loose_parts_total": parts_total,
            "loose_parts_dropped": parts_dropped,
        },
        "clean": {
            "triangles": clean_tris,
            "vertices": clean_verts,
            "target_tris": args.target_tris,
            "tex_size": args.tex_size,
            "bbox_min": [round(mn.x, 4), round(mn.y, 4), round(mn.z, 4)],
            "bbox_max": [round(mx.x, 4), round(mx.y, 4), round(mx.z, 4)],
            "height_m": round(mx.z - mn.z, 4),
            "width_m": round(mx.x - mn.x, 4),
            "depth_m": round(mx.y - mn.y, 4),
            "target_height_applied": args.target_height,
            "yaw_deg_applied": args.yaw_deg,
            "head_uv": cleanup_stats.get("head_uv"),
            "head_protect": cleanup_stats.get("head_protect"),
            "materials": mat_info,
        },
        "elapsed_seconds": round(time.monotonic() - t0, 2),
    }

    if args.report:
        rp = Path(args.report).resolve()
        rp.parent.mkdir(parents=True, exist_ok=True)
        rp.write_text(json.dumps(report, indent=2) + "\n", encoding="utf-8")

    print("=== CHAR-15D REPORT ===")
    print(json.dumps(report, indent=2))
    return 0


if __name__ == "__main__":
    sys.exit(main())
