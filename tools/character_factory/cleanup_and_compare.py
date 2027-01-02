#!/usr/bin/env python3
"""CHAR-15D: Clean up a raw Image-to-3D GLB (seam-free decimate + UV rebake) and render a 6-panel comparison sheet.

Usage (headless Blender 4.x, 100% CPU):
  blender --background --python-exit-code 1 --python tools/character_factory/cleanup_and_compare.py -- \
    --src /path/to/char15c_apose_raw.glb \
    --ref game_assets/source/characters/test/apose.png \
    --out /tmp/char15d/char15d_apose_clean.glb \
    --sheet /tmp/char15d/char15d_comparison_sheet.png \
    --report /tmp/char15d/cleanup_report.json \
    [--target-tris 15000] [--target-height 1.90] [--yaw-deg 0] [--tex-size 2048]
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


def parse_args() -> argparse.Namespace:
    argv = sys.argv
    if "--" in argv:
        argv = argv[argv.index("--") + 1 :]
    else:
        argv = []
    p = argparse.ArgumentParser(description="Clean up static GLB and render CHAR-15D comparison sheet.")
    p.add_argument("--src", required=True, help="Input raw GLB path.")
    p.add_argument("--ref", default="", help="Reference 2D A-pose PNG path.")
    p.add_argument("--out", required=True, help="Output cleaned GLB path.")
    p.add_argument("--sheet", required=True, help="Output 3x2 comparison sheet PNG path.")
    p.add_argument("--report", default="", help="Optional JSON report path.")
    p.add_argument("--work-dir", default="/tmp/char15d_renders", help="Temp directory for panel renders.")
    p.add_argument("--target-tris", type=int, default=15000, help="Target triangle count (CHAR-15A: 14000-16000).")
    p.add_argument("--target-height", type=float, default=1.90, help="Target standing height in meters.")
    p.add_argument("--yaw-deg", type=float, default=0.0, help="Optional Z rotation in degrees to align front to -Y.")
    p.add_argument("--min-part-ratio", type=float, default=0.02, help="Drop loose islands < ratio of largest island tris.")
    p.add_argument("--tex-size", type=int, default=2048, help="Rebaked Base Color texture resolution (default: 2048).")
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
        "--face-blend-strength",
        type=float,
        default=0.92,
        help="Opacity of frontal face projection in [0.0, 1.0] (default: 0.92).",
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


def weld_decimate_and_rebake(
    high_obj: bpy.types.Object,
    target_tris: int,
    tex_size: int,
    min_part_ratio: float,
    work_dir: Path,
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

    # 3. Decimate welded mesh smoothly to target triangle budget.
    current = tri_count(low_obj)
    if current > target_tris:
        ratio = max(0.01, min(1.0, float(target_tris) / float(current)))
        mod = low_obj.modifiers.new(name="Char15D_Decimate", type="DECIMATE")
        mod.decimate_type = "COLLAPSE"
        mod.ratio = ratio
        mod.use_collapse_triangulate = True
        bpy.ops.object.modifier_apply(modifier=mod.name)

    # 4. Clean normals + fresh Smart UV Project atlas with safe margins.
    bpy.ops.object.shade_smooth()
    low_obj.data.materials.clear()
    uv_layers = low_obj.data.uv_layers
    while len(uv_layers) > 0:
        uv_layers.remove(uv_layers[0])
    uv_layers.new(name="UVMap")

    bpy.ops.object.mode_set(mode="EDIT")
    bpy.ops.mesh.select_all(action="SELECT")
    bpy.ops.uv.smart_project(angle_limit=math.radians(66.0), island_margin=0.008, area_weight=0.0, correct_aspect=True, scale_to_bounds=True)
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
    scene.render.bake.margin = 16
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

    bpy.data.objects.remove(high_obj, do_unlink=True)
    return low_obj, parts_total, parts_dropped


def prepare_face_crop_via_python(
    ref_path: str,
    face_ref_path: str,
    crop_spec: str,
    out_crop_png: Path,
) -> list[int]:
    """Crop the frontal face from --ref (explicit x0,y0,x1,y1 or auto-detected bbox) and apply a feathered ellipse mask."""
    payload = {
        "ref": ref_path,
        "face_ref": face_ref_path,
        "crop_spec": crop_spec,
        "out": str(out_crop_png),
    }
    code = r"""
import json, math, sys
from collections import deque
from pathlib import Path
from PIL import Image, ImageFilter

cfg = json.loads(sys.argv[1])
ref_path = Path(cfg["ref"])
face_ref_path = Path(cfg["face_ref"]) if cfg.get("face_ref") else None
crop_spec = (cfg.get("crop_spec") or "auto").strip().lower()
out_path = Path(cfg["out"])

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

if crop_spec != "auto":
    parts = [int(round(float(p.strip()))) for p in crop_spec.split(",")]
    if len(parts) != 4:
        raise ValueError(f"Invalid --face-crop '{crop_spec}'; expected 'auto' or 'x0,y0,x1,y1'.")
    x0, y0, x1, y1 = parts
else:
    bbox_src = face_ref_path if (face_ref_path is not None and face_ref_path.is_file()) else ref_path
    (bx0, by0, bx1, by1), (sw, sh) = detect_fg_bbox(bbox_src)
    # Normalize bbox onto ref_path dimensions if face_ref had different size.
    sx = w / float(max(1, sw))
    sy = h / float(max(1, sh))
    rbx0, rby0 = bx0 * sx, by0 * sy
    rbw, rbh = (bx1 - bx0) * sx, (by1 - by0) * sy
    x0 = int(round(rbx0 + 0.38 * rbw))
    x1 = int(round(rbx0 + 0.62 * rbw))
    y0 = int(round(rby0 + 0.05 * rbh))
    y1 = int(round(rby0 + 0.21 * rbh))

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
print(json.dumps([x0, y0, x1, y1]))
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


def apply_frontal_face_projection(
    low_obj: bpy.types.Object,
    face_crop_png: Path,
    tex_size: int,
    blend_strength: float,
    work_dir: Path,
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
        if mn.z + 0.82 * h <= vw.z <= mn.z + 0.935 * h and nw.y < -0.45 and abs(vw.x) <= 0.14:
            front_xs.append(vw.x)
            front_zs.append(vw.z)

    face_img = bpy.data.images.load(str(face_crop_png), check_existing=False)
    face_img.colorspace_settings.name = "sRGB"
    crop_w, crop_h = face_img.size
    crop_aspect = crop_w / float(max(1, crop_h))

    if len(front_xs) < 20:
        face_cx, face_cz = 0.0, mn.z + 0.89 * h
        raw_w = 0.19
        span_z = 0.10 * h
        span_x = min(span_z * crop_aspect, raw_w * 1.05)
    else:
        raw_x_min, raw_x_max = min(front_xs), max(front_xs)
        raw_z_min, raw_z_max = min(front_zs), max(front_zs)
        face_cx = 0.5 * (raw_x_min + raw_x_max)
        face_cz = 0.5 * (raw_z_min + raw_z_max)
        raw_w = max(1e-4, raw_x_max - raw_x_min)
        raw_h = max(1e-4, raw_z_max - raw_z_min)
        # Keep the source crop aspect ratio (no horizontal stretching) and extend the
        # vertical span so the chin reaches the raw face/neck boundary.
        span_z = raw_h * 1.12
        span_x = min(span_z * crop_aspect, raw_w * 1.05)
    face_x_min, face_x_max = face_cx - 0.5 * span_x, face_cx + 0.5 * span_x
    face_z_min, face_z_max = face_cz - 0.5 * span_z, face_cz + 0.5 * span_z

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

    skin_match = _match_face_skin_tone(base_img, face_img, low_obj, face_z_min, face_z_max, work_dir)

    proj_img = bpy.data.images.new(name="Char15F_BaseColor", width=tex_size, height=tex_size, alpha=False)
    proj_img.colorspace_settings.name = "sRGB"

    tmp_mat = bpy.data.materials.new("TempFaceProjMat")
    tmp_mat.use_nodes = True
    nt = tmp_mat.node_tree
    nt.nodes.clear()

    out_node = nt.nodes.new("ShaderNodeOutputMaterial")
    emit_node = nt.nodes.new("ShaderNodeEmission")

    base_tex = nt.nodes.new("ShaderNodeTexImage")
    base_tex.image = base_img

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

    # front_mask = clamp((-Normal.Y - 0.35) / 0.35, 0.0, 1.0)
    ny_neg = nt.nodes.new("ShaderNodeMath")
    ny_neg.operation = "MULTIPLY"
    ny_neg.inputs[1].default_value = -1.0
    ny_sub = nt.nodes.new("ShaderNodeMath")
    ny_sub.operation = "SUBTRACT"
    ny_sub.inputs[1].default_value = 0.35
    ny_div = nt.nodes.new("ShaderNodeMath")
    ny_div.operation = "DIVIDE"
    ny_div.inputs[1].default_value = 0.35
    ny_div.use_clamp = True
    nt.links.new(sep_nrm.outputs["Y"], ny_neg.inputs[0])
    nt.links.new(ny_neg.outputs["Value"], ny_sub.inputs[0])
    nt.links.new(ny_sub.outputs["Value"], ny_div.inputs[0])

    fac_mul1 = nt.nodes.new("ShaderNodeMath")
    fac_mul1.operation = "MULTIPLY"
    nt.links.new(face_tex.outputs["Alpha"], fac_mul1.inputs[0])
    nt.links.new(ny_div.outputs["Value"], fac_mul1.inputs[1])

    clamped_strength = max(0.0, min(1.0, float(blend_strength)))
    fac_mul2 = nt.nodes.new("ShaderNodeMath")
    fac_mul2.operation = "MULTIPLY"
    fac_mul2.inputs[1].default_value = clamped_strength
    nt.links.new(fac_mul1.outputs["Value"], fac_mul2.inputs[0])

    # Clean the baked raw facial features (blurry brows/eyes/lips) to flat skin tone inside
    # the face region before layering the sharp 2D face crop on top.
    base_clean = base_tex.outputs["Color"]
    if skin_match.get("applied"):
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

        u_val = u_div.outputs["Value"]
        v_val = v_div.outputs["Value"]

        def window_box(vx, u_lo, u_hi, v_lo, v_hi, soft):
            wu = math_node(
                "MULTIPLY",
                math_node("DIVIDE", math_node("SUBTRACT", vx, u_lo), soft, clamp=True),
                math_node("DIVIDE", math_node("SUBTRACT", u_hi, vx), soft, clamp=True),
            )
            wv = math_node(
                "MULTIPLY",
                math_node("DIVIDE", math_node("SUBTRACT", v_val, v_lo), soft, clamp=True),
                math_node("DIVIDE", math_node("SUBTRACT", v_hi, v_val), soft, clamp=True),
            )
            return math_node("MULTIPLY", wu, wv)

        # Clean the raw blurry facial features (central face) and the wide raw brow
        # tails (brow band) while keeping the raw hairline and side hair intact.
        central_box = window_box(u_val, 0.14, 0.86, 0.08, 0.72, 0.05)
        brow_box = window_box(u_val, 0.04, 0.97, 0.47, 0.60, 0.04)
        clean_shape = math_node("MAXIMUM", central_box, brow_box)
        clean_gate = math_node("DIVIDE", ny_neg.outputs["Value"], 0.25, clamp=True)
        fill_fac = math_node("MULTIPLY", clean_shape, clean_gate)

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

    # Unlinked target image node for baking
    target_tex = nt.nodes.new("ShaderNodeTexImage")
    target_tex.image = proj_img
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
    scene.render.bake.margin = 16
    scene.render.bake.margin_type = "EXTEND"

    bpy.ops.object.select_all(action="DESELECT")
    low_obj.select_set(True)
    bpy.context.view_layer.objects.active = low_obj
    bpy.ops.object.bake(type="EMIT")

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
        "face_bounds_x": [round(face_x_min, 4), round(face_x_max, 4)],
        "face_bounds_z": [round(face_z_min, 4), round(face_z_max, 4)],
        "blend_strength": round(clamped_strength, 3),
        "skin_match": skin_match,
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
cols, rows = 3, 2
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

p = cfg["panels"]
slots = [
    ("1. Referenz (apose.png)", Path(cfg["ref"]) if cfg["ref"] and Path(cfg["ref"]).is_file() else None),
    ("2. Vorn (-Y)", Path(p["front"])),
    ("3. Seite (+X)", Path(p["side"])),
    ("4. Hinten (+Y)", Path(p["back"])),
    ("5. Nahaufnahme Gesicht", Path(p["face_closeup"])),
    ("6. Nahaufnahme Hand", Path(p["hand_closeup"])),
]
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

    obj, parts_total, parts_dropped = weld_decimate_and_rebake(
        high_obj,
        target_tris=args.target_tris,
        tex_size=args.tex_size,
        min_part_ratio=args.min_part_ratio,
        work_dir=work_dir,
    )

    face_proj_report: dict = {"enabled": False}
    if args.face_projection and args.ref and Path(args.ref).is_file():
        face_crop_png = work_dir / "face_crop_feathered.png"
        crop_px = prepare_face_crop_via_python(
            ref_path=args.ref,
            face_ref_path=args.face_ref,
            crop_spec=args.face_crop,
            out_crop_png=face_crop_png,
        )
        face_proj_report = apply_frontal_face_projection(
            low_obj=obj,
            face_crop_png=face_crop_png,
            tex_size=args.tex_size,
            blend_strength=args.face_blend_strength,
            work_dir=work_dir,
        )
        face_proj_report["crop_px"] = crop_px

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
            "yaw_deg_applied": args.yaw_deg,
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
