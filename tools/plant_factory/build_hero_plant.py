#!/usr/bin/env python3
"""Build GrowCrafter Academy's unified 3D timelapse Hero Cannabis GLB.

Combines:
- `sativa_plant_mods.blend`: stem (`stem.001`), lightweight 40-tri fan leaves (`leaf`),
  6 separate 3D buds (`top.003`..`top.010`), and single clean UV atlas (comic-harmonized
  and downscaled to 1024px).
- `hemp_bs.blend` (CC0) botanical posture & phase-shifted sine-wave wind principle.
- Procedural `SeedlingMesh` (cotyledons + first starter leaf pair) for seed germination.
- 16-bone timelapse rig (`Root`, `Stem_0..3`, `Branch_1..4`, `SeedlingBone`,
  `BudSocket_1..6`), 3 Morph Targets (`droop`, `taco_curl`, `bud_swell`),
  Vertex Color (`R=height_norm`, `G=wind_flex`, `B=zone_id`),
  auto-generated 512px `plant_symptom_mask.png`, and 3 baked glTF animation clips:
  `grow_cycle`, `circadian_breath`, and `wind_sway`.

NO pot is baked into the GLB (`Z = 0.0` at stem base) so the plant drops cleanly into
all 43 existing 2D comic shop pots as well as future 3D inspect views.

Usage:
  blender --background --python-exit-code 1 --python tools/plant_factory/build_hero_plant.py -- \
    --sativa-mods /path/to/sativa_plant_mods.blend \
    --output-dir game_assets/runtime/plants
"""
from __future__ import annotations

import argparse
from array import array
import json
import math
import sys
from pathlib import Path

import bmesh
import bpy
from mathutils import Euler, Vector


def parse_args() -> argparse.Namespace:
    argv = sys.argv
    args = argv[argv.index("--") + 1 :] if "--" in argv else []
    parser = argparse.ArgumentParser(description="Build GrowCrafter Hero 3D Plant GLB.")
    parser.add_argument("--sativa-mods", required=True, help="Path to sativa_plant_mods.blend")
    parser.add_argument("--output-dir", required=True, help="Output directory for GLB & mask")
    parser.add_argument("--leaf-count-a", type=int, default=110, help="ParticleSystem.002 leaf count")
    parser.add_argument("--leaf-count-b", type=int, default=100, help="ParticleSystem leaf count")
    parser.add_argument("--bud-tuft-count", type=int, default=20, help="Per-bud sugar-leaf tuft count")
    parser.add_argument("--bud-decimate", type=float, default=0.42, help="Bud body decimate ratio")
    parser.add_argument("--color-size", type=int, default=768, help="Color atlas max edge px")
    parser.add_argument("--aux-size", type=int, default=512, help="Normal/mask max edge px")
    return parser.parse_args(args)


def clear_scene_keep_sativa(blend_path: Path) -> None:
    bpy.ops.wm.open_mainfile(filepath=str(blend_path))
    keep_names = {
        "stem.001",
        "leaf",
        "top_particles",
        "top.003",
        "top.006",
        "top.007",
        "top.008",
        "top.009",
        "top.010",
    }
    for obj in list(bpy.data.objects):
        if obj.name not in keep_names:
            bpy.data.objects.remove(obj, do_unlink=True)


def comic_harmonize_color_image(img: bpy.types.Image, target_size: int) -> tuple[int, array]:
    """Downscale color atlas, apply Panel-B comic harmonization, and return (size, RGBA float array)."""
    img.scale(target_size, target_size)
    n = target_size * target_size
    buf = array("f", [0.0]) * (n * 4)
    img.pixels.foreach_get(buf)

    opaque = bytearray(n)
    for i in range(n):
        o = i * 4
        r, g, b, a = buf[o], buf[o + 1], buf[o + 2], buf[o + 3]
        if a > 0.5:
            opaque[i] = 1
        lum = r * 0.2126 + g * 0.7152 + b * 0.0722
        r = (lum + (r - lum) * 1.24) * 1.08
        g = (lum + (g - lum) * 1.24) * 1.16
        b = (lum + (b - lum) * 1.24) * 1.04
        r = (r - 0.42) * 1.14 + 0.44
        g = (g - 0.42) * 1.14 + 0.44
        b = (b - 0.42) * 1.14 + 0.44
        buf[o] = 0.0 if r < 0.0 else (1.0 if r > 1.0 else r)
        buf[o + 1] = 0.0 if g < 0.0 else (1.0 if g > 1.0 else g)
        buf[o + 2] = 0.0 if b < 0.0 else (1.0 if b > 1.0 else b)

    w = target_size
    for y in range(1, w - 1):
        row = y * w
        for x in range(1, w - 1):
            idx = row + x
            if opaque[idx] and (
                not opaque[idx - 1]
                or not opaque[idx + 1]
                or not opaque[idx - w]
                or not opaque[idx + w]
            ):
                o = idx * 4
                buf[o] *= 0.66
                buf[o + 1] *= 0.66
                buf[o + 2] *= 0.66

    img.pixels.foreach_set(buf)
    return target_size, buf


def generate_symptom_mask(src_size: int, color_rgba: array, mask_path: Path, mask_size: int = 512) -> None:
    """Auto-generate 512x512 plant_symptom_mask.png from UV atlas layout and alpha edges.

    Channels:
      R = leaf tip & serrated margin mask (crispyTips)
      G = leaf blade interior mask (yellowLowerLeaves, autumnFade, purpleFade)
      B = bud/pistil region mask (bud maturity, whiteFuzz)
      A = 1.0
    """
    n = mask_size * mask_size
    cur = bytearray(n)
    for y in range(mask_size):
        sy = min(src_size - 1, int(y * src_size / mask_size))
        srow = sy * src_size
        drow = y * mask_size
        for x in range(mask_size):
            sx = min(src_size - 1, int(x * src_size / mask_size))
            if color_rgba[(srow + sx) * 4 + 3] > 0.5:
                cur[drow + x] = 1

    orig = bytes(cur)
    dist = bytearray(n)
    w = mask_size
    for _ in range(7):
        nxt = bytearray(n)
        for y in range(1, w - 1):
            row = y * w
            for x in range(1, w - 1):
                i = row + x
                if cur[i] and cur[i - 1] and cur[i + 1] and cur[i - w] and cur[i + w]:
                    nxt[i] = 1
                    dist[i] += 1
        cur = nxt

    out = array("f", [0.0]) * (n * 4)
    inv_w = 1.0 / max(1, mask_size - 1)
    for y in range(mask_size):
        v = y * inv_w
        row = y * mask_size
        for x in range(mask_size):
            i = row + x
            o = i * 4
            out[o + 3] = 1.0
            if not orig[i]:
                continue
            u = x * inv_w
            is_bud = (
                ((0.355 <= u < 0.68) and (v >= 0.77))
                or ((0.31 <= u < 0.68) and (0.665 <= v < 0.77))
                or ((0.45 <= u < 0.68) and (0.56 <= v < 0.665))
            )
            is_big_leaf = (u < 0.65) and (v < 0.665) and not is_bud and not (u < 0.09 and v > 0.60)
            is_small_leaf = (0.095 <= u < 0.355) and (v >= 0.68) and not is_bud
            is_leaf = is_big_leaf or is_small_leaf

            tip = max(0.0, min(1.0, 1.0 - dist[i] / 6.0))
            if is_leaf:
                out[o] = min(1.0, tip * 1.15)
                out[o + 1] = 0.65 + 0.35 * (1.0 - tip)
            if is_bud:
                out[o + 2] = 1.0

    mask_img = bpy.data.images.new("plant_symptom_mask", width=mask_size, height=mask_size, alpha=True)
    mask_img.pixels.foreach_set(out)
    mask_img.filepath_raw = str(mask_path)
    mask_img.file_format = "PNG"
    mask_img.save()
    bpy.data.images.remove(mask_img)


def save_and_reload_clean(img: bpy.types.Image, out_path: Path, file_format: str, is_non_color: bool = False) -> bpy.types.Image:
    """Save scaled image to disk and load a fresh unbloated image datablock (no stale 4K packed bytes)."""
    scene = bpy.context.scene
    scene.render.image_settings.file_format = file_format
    if file_format == "JPEG":
        scene.render.image_settings.quality = 80
        scene.render.image_settings.color_mode = "RGB"
    else:
        scene.render.image_settings.compression = 100
        scene.render.image_settings.color_mode = "RGBA"
    img.filepath_raw = str(out_path)
    img.file_format = file_format
    img.save()
    fresh = bpy.data.images.load(str(out_path), check_existing=False)
    fresh.name = out_path.stem
    if is_non_color:
        fresh.colorspace_settings.name = "Non-Color"
    fresh.pack()
    return fresh


def prepare_material_and_textures(args: argparse.Namespace, mask_path: Path) -> bpy.types.Material:
    orig_color = bpy.data.images.get("sativa_plant_color.png")
    orig_normal = bpy.data.images.get("sativa_plant_normal.png")

    if orig_color is None:
        raise RuntimeError("Missing sativa_plant_color.png in sativa_plant_mods.blend")

    tmp_tex = mask_path.parent / "_tmp_tex"
    tmp_tex.mkdir(parents=True, exist_ok=True)

    src_size, color_rgba = comic_harmonize_color_image(orig_color, args.color_size)
    color_img = save_and_reload_clean(orig_color, tmp_tex / "hero_plant_color.png", "PNG", is_non_color=False)

    generate_symptom_mask(src_size, color_rgba, mask_path, args.aux_size)

    normal_img = None
    if orig_normal is not None:
        orig_normal.scale(args.aux_size, args.aux_size)
        normal_img = save_and_reload_clean(orig_normal, tmp_tex / "hero_plant_normal.jpg", "JPEG", is_non_color=True)

    keep_imgs = {i.name for i in (color_img, normal_img) if i is not None}
    for img in list(bpy.data.images):
        if img.name not in keep_imgs:
            bpy.data.images.remove(img)

    # Clean glTF-2.0 compliant Principled BSDF material (matte comic scalar roughness 0.68)
    mat = bpy.data.materials.get("sativa_plant_texture") or bpy.data.materials.new("sativa_plant_texture")
    mat.name = "hero_cannabis_mat"
    mat.use_nodes = True
    mat.blend_method = "CLIP"
    mat.alpha_threshold = 0.5
    mat.use_backface_culling = False

    nt = mat.node_tree
    nt.nodes.clear()
    out = nt.nodes.new("ShaderNodeOutputMaterial")
    bsdf = nt.nodes.new("ShaderNodeBsdfPrincipled")
    bsdf.inputs["Roughness"].default_value = 0.68
    if "Specular IOR Level" in bsdf.inputs:
        bsdf.inputs["Specular IOR Level"].default_value = 0.20

    tex_col = nt.nodes.new("ShaderNodeTexImage")
    tex_col.image = color_img
    nt.links.new(tex_col.outputs["Color"], bsdf.inputs["Base Color"])
    nt.links.new(tex_col.outputs["Alpha"], bsdf.inputs["Alpha"])

    if normal_img is not None:
        tex_n = nt.nodes.new("ShaderNodeTexImage")
        tex_n.image = normal_img
        nmap = nt.nodes.new("ShaderNodeNormalMap")
        nmap.inputs["Strength"].default_value = 0.60
        nt.links.new(tex_n.outputs["Color"], nmap.inputs["Color"])
        nt.links.new(nmap.outputs["Normal"], bsdf.inputs["Normal"])

    nt.links.new(bsdf.outputs["BSDF"], out.inputs["Surface"])
    return mat


def realize_particles_to_mesh(emitter: bpy.types.Object, new_name: str, mat: bpy.types.Material) -> bpy.types.Object:
    """Realize active HAIR particle instances on emitter into one merged mesh object."""
    depsgraph = bpy.context.evaluated_depsgraph_get()
    bm = bmesh.new()
    uv_layer = bm.loops.layers.uv.new("UVMap")

    # Cache source mesh polygons/UVs by object data
    eval_cache: dict[str, bpy.types.Mesh] = {}
    instance_count = 0

    for inst in depsgraph.object_instances:
        if not inst.is_instance or inst.parent is None or inst.parent.original != emitter:
            continue
        src = inst.object
        if src.type != "MESH":
            continue
        mesh = eval_cache.get(src.name)
        if mesh is None:
            mesh = src.to_mesh()
            eval_cache[src.name] = mesh

        src_uv = next((u for u in mesh.uv_layers if u.active_render), None) or mesh.uv_layers.get("bake") or mesh.uv_layers.active
        xform = inst.matrix_world.copy()
        vert_map = [bm.verts.new(xform @ v.co) for v in mesh.vertices]

        for poly in mesh.polygons:
            verts = [vert_map[vi] for vi in poly.vertices]
            try:
                face = bm.faces.new(verts)
            except ValueError:
                continue
            face.smooth = True
            if src_uv is not None:
                for loop, li in zip(face.loops, poly.loop_indices):
                    loop[uv_layer].uv = src_uv.data[li].uv
        instance_count += 1

    # Clear cached temp meshes
    for inst in depsgraph.object_instances:
        if inst.is_instance and inst.object.name in eval_cache:
            inst.object.to_mesh_clear()
            del eval_cache[inst.object.name]

    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    out_mesh = bpy.data.meshes.new(new_name)
    bm.to_mesh(out_mesh)
    bm.free()

    obj = bpy.data.objects.new(new_name, out_mesh)
    obj.data.materials.append(mat)
    bpy.context.scene.collection.objects.link(obj)
    print(f"Realized {new_name}: {instance_count} instances, {len(out_mesh.vertices)} verts, {len(out_mesh.polygons)} polys")
    return obj


def build_seedling_mesh(mat: bpy.types.Material) -> bpy.types.Object:
    """Build procedural seedling (~220 tris): slender stem + 2 cotyledons + 1st tiny true leaf pair."""
    bm = bmesh.new()
    uv_layer = bm.loops.layers.uv.new("UVMap")

    def add_stem_tube(p0: Vector, p1: Vector, r0: float, r1: float, segs: int = 8) -> None:
        rings = []
        for t, r in ((0.0, r0), (0.5, (r0 + r1) * 0.55), (1.0, r1)):
            c = p0.lerp(p1, t)
            ring = []
            for i in range(segs):
                a = 2.0 * math.pi * i / segs
                ring.append(bm.verts.new(c + Vector((r * math.cos(a), r * math.sin(a), 0.0))))
            rings.append(ring)
        for ri in range(len(rings) - 1):
            for i in range(segs):
                ni = (i + 1) % segs
                f = bm.faces.new((rings[ri][i], rings[ri][ni], rings[ri + 1][ni], rings[ri + 1][i]))
                f.smooth = True
                for lp in f.loops:
                    lp[uv_layer].uv = (0.79, 0.45)

    def add_leaf_card(origin: Vector, yaw: float, pitch: float, length: float, width: float, pointed: bool) -> None:
        rot = Euler((pitch, 0.0, yaw), "XYZ").to_matrix()
        rows = []
        for si in range(5):
            t = si / 4.0
            y = t * length
            arch = math.sin(t * math.pi) * length * 0.14
            half_w = width * 0.5 * (math.sin(t * math.pi) ** (0.65 if pointed else 0.45))
            if si == 0:
                half_w = width * 0.08
            elif si == 4:
                half_w = width * (0.04 if pointed else 0.18)
            v_l = bm.verts.new(origin + rot @ Vector((-half_w, y, arch)))
            v_c = bm.verts.new(origin + rot @ Vector((0.0, y, arch - 0.004)))
            v_r = bm.verts.new(origin + rot @ Vector((half_w, y, arch)))
            rows.append((v_l, v_c, v_r))
        for si in range(4):
            a0, b0, c0 = rows[si]
            a1, b1, c1 = rows[si + 1]
            for quad in ((a0, b0, b1, a1), (b0, c0, c1, b1)):
                f = bm.faces.new(quad)
                f.smooth = True
                for lp in f.loops:
                    # Solid bright green fan-leaf interior in bake atlas
                    lp[uv_layer].uv = (0.29, 0.23)

    # Clear, readable seedling (~20cm tall so it pops in the 2D grow tent pot!)
    add_stem_tube(Vector((0.0, 0.0, 0.0)), Vector((0.0, 0.0, 0.20)), 0.008, 0.0048)
    add_leaf_card(Vector((0.0, 0.0, 0.135)), 0.0, math.radians(-10), 0.085, 0.042, pointed=False)
    add_leaf_card(Vector((0.0, 0.0, 0.135)), math.pi, math.radians(-10), 0.085, 0.042, pointed=False)
    add_leaf_card(Vector((0.0, 0.0, 0.195)), math.pi * 0.5, math.radians(16), 0.135, 0.056, pointed=True)
    add_leaf_card(Vector((0.0, 0.0, 0.195)), math.pi * 1.5, math.radians(16), 0.135, 0.056, pointed=True)

    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    mesh = bpy.data.meshes.new("SeedlingMesh")
    bm.to_mesh(mesh)
    bm.free()
    obj = bpy.data.objects.new("SeedlingMesh", mesh)
    obj.data.materials.append(mat)
    bpy.context.scene.collection.objects.link(obj)
    return obj


def clean_uv_layers(obj: bpy.types.Object) -> None:
    """Keep only the active render UV layer ('bake') renamed to UVMap."""
    uvs = obj.data.uv_layers
    if not uvs:
        return
    target = next((u for u in uvs if u.active_render), None) or uvs.get("bake") or uvs.active
    for layer in list(uvs):
        if layer != target:
            uvs.remove(layer)
    target.name = "UVMap"


def build_unified_plant(args: argparse.Namespace, mat: bpy.types.Material):
    stem = bpy.data.objects["stem.001"]
    leaf_src = bpy.data.objects["leaf"]

    # Adjust particle counts on stem.001 for optimal mobile tri budget (~240 fan leaves)
    for ps in stem.particle_systems:
        if ps.name == "ParticleSystem.002":
            ps.settings.count = args.leaf_count_a
        else:
            ps.settings.count = args.leaf_count_b

    # Slightly lift the leaf template upward (+14 deg) for a healthy upright rest pose
    # inspired by hemp_bs.blend, so the `droop` morph produces a super clear visual change!
    leaf_src.rotation_euler = Euler((math.radians(-14.0), 0.0, 0.0), "XYZ")
    bpy.context.view_layer.update()

    leaves_obj = realize_particles_to_mesh(stem, "HeroLeaves", mat)

    # Clear particle modifiers from stem now that leaves are baked into HeroLeaves
    for mod in list(stem.modifiers):
        if mod.type == "PARTICLE_SYSTEM":
            stem.modifiers.remove(mod)
    clean_uv_layers(stem)
    stem.data.materials.clear()
    stem.data.materials.append(mat)

    # Collect & optimize the 6 separate 3D buds (`top.003`..`top.010`)
    bud_names = ["top.003", "top.006", "top.007", "top.008", "top.009", "top.010"]
    bud_centers: list[Vector] = []
    bud_meshes_info: list[tuple[bpy.types.Object, int, Vector]] = []

    for b_idx, bname in enumerate(bud_names):
        bud = bpy.data.objects[bname]
        # Reduce sugar-leaf tufts per bud for lean mobile performance
        for ps in bud.particle_systems:
            ps.settings.count = args.bud_tuft_count
        bpy.context.view_layer.update()

        tufts_obj = realize_particles_to_mesh(bud, f"BudTufts_{b_idx}", mat)

        # Strip particle modifier from bud body and decimate gently
        for mod in list(bud.modifiers):
            if mod.type == "PARTICLE_SYSTEM":
                bud.modifiers.remove(mod)
        dec = bud.modifiers.new("DecimateBud", type="DECIMATE")
        dec.ratio = args.bud_decimate

        depsgraph = bpy.context.evaluated_depsgraph_get()
        eval_bud = bud.evaluated_get(depsgraph)
        m_copy = bpy.data.meshes.new_from_object(eval_bud)
        bud_clean = bpy.data.objects.new(f"BudClean_{b_idx}", m_copy)
        bud_clean.matrix_world = bud.matrix_world.copy()
        bpy.context.scene.collection.objects.link(bud_clean)
        clean_uv_layers(bud_clean)
        bud_clean.data.materials.clear()
        bud_clean.data.materials.append(mat)

        # Apply world transform on bud_clean
        bpy.ops.object.select_all(action="DESELECT")
        bud_clean.select_set(True)
        bpy.context.view_layer.objects.active = bud_clean
        bpy.ops.object.transform_apply(location=True, rotation=True, scale=True)

        # Compute bud world center
        verts_w = [v.co for v in bud_clean.data.vertices]
        center = sum(verts_w, Vector((0.0, 0.0, 0.0))) / max(1, len(verts_w))
        bud_centers.append(center)

        bud_meshes_info.append((bud_clean, b_idx, center))
        bud_meshes_info.append((tufts_obj, b_idx, center))

    # Build procedural seedling mesh
    seedling_obj = build_seedling_mesh(mat)

    # Remove original template/bud objects now that clean baked copies exist
    for rem_name in ["leaf", "top_particles", *bud_names]:
        o = bpy.data.objects.get(rem_name)
        if o is not None:
            bpy.data.objects.remove(o, do_unlink=True)

    # Apply stem world transform so everything is in canonical world space with Z=0 at base
    bpy.ops.object.select_all(action="DESELECT")
    stem.select_set(True)
    bpy.context.view_layer.objects.active = stem
    bpy.ops.object.transform_apply(location=True, rotation=True, scale=True)

    # Tag each sub-object with per-vertex zone metadata before joining:
    # zone_id: 0=stem, 1=leaf, 2..7=bud 0..5, 8=seedling
    tagged_parts: list[tuple[bpy.types.Object, int]] = [
        (stem, 0),
        (leaves_obj, 1),
        (seedling_obj, 8),
    ]
    for b_obj, b_idx, _ in bud_meshes_info:
        tagged_parts.append((b_obj, 2 + b_idx))

    # Merge manually via bmesh so we keep EXACT per-vertex zone_id & bud_idx!
    merged_bm = bmesh.new()
    uv_dst = merged_bm.loops.layers.uv.new("UVMap")
    vert_zones: list[int] = []

    for part_obj, zone_code in tagged_parts:
        m = part_obj.data
        uv_src = m.uv_layers.get("UVMap") or m.uv_layers.active
        mw = part_obj.matrix_world
        vmap = []
        for v in m.vertices:
            nv = merged_bm.verts.new(mw @ v.co)
            vmap.append(nv)
            vert_zones.append(zone_code)
        for p in m.polygons:
            fverts = [vmap[vi] for vi in p.vertices]
            try:
                f = merged_bm.faces.new(fverts)
            except ValueError:
                continue
            f.smooth = True
            if uv_src is not None:
                for lp, li in zip(f.loops, p.loop_indices):
                    lp[uv_dst].uv = uv_src.data[li].uv

    merged_mesh = bpy.data.meshes.new("HeroCannabisMesh")
    merged_bm.to_mesh(merged_mesh)
    merged_bm.free()

    # Delete temporary part objects
    for part_obj, _ in tagged_parts:
        bpy.data.objects.remove(part_obj, do_unlink=True)

    hero = bpy.data.objects.new("HeroCannabis", merged_mesh)
    hero.data.materials.append(mat)
    bpy.context.scene.collection.objects.link(hero)

    # Shift Z slightly so min_z is strictly 0.0
    min_z = min(v.co.z for v in hero.data.vertices)
    if abs(min_z) > 1e-5:
        for v in hero.data.vertices:
            v.co.z -= min_z
        bud_centers = [c - Vector((0.0, 0.0, min_z)) for c in bud_centers]
    max_z = max(v.co.z for v in hero.data.vertices)

    # Populate Vertex Color attribute `Col`: R=height_norm, G=wind_flex, B=zone_id
    col_attr = hero.data.color_attributes.new(name="Col", type="BYTE_COLOR", domain="CORNER")
    verts = hero.data.vertices
    for poly in hero.data.polygons:
        for li in poly.loop_indices:
            vi = hero.data.loops[li].vertex_index
            co = verts[vi].co
            zc = vert_zones[vi]
            h_norm = max(0.0, min(1.0, co.z / max(max_z, 1e-4)))
            rad = math.hypot(co.x, co.y)
            if zc == 0:  # stem
                zone_b = 0.0
                wind_g = max(0.0, min(1.0, h_norm * 0.65))
            elif zc == 1 or zc == 8:  # leaf / seedling
                zone_b = 0.5
                wind_g = max(0.0, min(1.0, 0.25 + h_norm * 0.45 + min(1.0, rad / 0.35) * 0.30))
            else:  # bud
                zone_b = 1.0
                wind_g = max(0.0, min(1.0, 0.35 + h_norm * 0.55))
            col_attr.data[li].color = (h_norm, wind_g, zone_b, 1.0)

    # Add 3 Morph Targets (Shape Keys): droop, taco_curl, bud_swell
    hero.shape_key_add(name="Basis", from_mix=False)
    sk_droop = hero.shape_key_add(name="droop", from_mix=False)
    sk_taco = hero.shape_key_add(name="taco_curl", from_mix=False)
    sk_swell = hero.shape_key_add(name="bud_swell", from_mix=False)

    for vi, v in enumerate(verts):
        co = v.co
        zc = vert_zones[vi]
        rad = math.hypot(co.x, co.y)

        # 1. droop: leaves clearly sag downward proportional to radial distance from central stem
        if zc == 1 or zc == 8:
            sag = min(0.24, rad * 0.62) * (0.50 + 0.50 * (co.z / max(max_z, 1e-4)))
            inward = 0.14 * min(1.0, rad / 0.30)
            sk_droop.data[vi].co = Vector((co.x * (1.0 - inward), co.y * (1.0 - inward), co.z - sag))
        else:
            sk_droop.data[vi].co = co.copy()

        # 2. taco_curl: outer leaf blades curl upward & slightly inward under heat stress
        if zc == 1:
            curl_amt = min(0.085, rad * 0.22)
            ang = math.atan2(co.y, co.x)
            margin_wave = 0.65 + 0.35 * abs(math.sin(ang * 7.0 + co.z * 14.0))
            sk_taco.data[vi].co = Vector((
                co.x * 0.94,
                co.y * 0.94,
                co.z + curl_amt * margin_wave,
            ))
        else:
            sk_taco.data[vi].co = co.copy()

        # 3. bud_swell: buds expand radially outward from their local center (+36%)
        if 2 <= zc <= 7:
            bc = bud_centers[zc - 2]
            delta = co - bc
            sk_swell.data[vi].co = bc + delta * 1.36
        else:
            sk_swell.data[vi].co = co.copy()

    return hero, vert_zones, bud_centers, max_z


def build_16_bone_rig(hero: bpy.types.Object, vert_zones: list[int], bud_centers: list[Vector], max_z: float):
    """Build the clean 16-bone timelapse armature (all vertical axes -> zero scale shear)."""
    arm_data = bpy.data.armatures.new("PlantRigData")
    arm_obj = bpy.data.objects.new("PlantRig", arm_data)
    bpy.context.scene.collection.objects.link(arm_obj)
    bpy.context.view_layer.objects.active = arm_obj
    bpy.ops.object.mode_set(mode="EDIT")

    eb = arm_data.edit_bones

    def add_bone(name: str, head: tuple[float, float, float], tail: tuple[float, float, float], parent_name: str | None = None):
        b = eb.new(name)
        b.head = Vector(head)
        b.tail = Vector(tail)
        if parent_name:
            b.parent = eb[parent_name]
            b.inherit_scale = "FULL"
        return b

    # 1. Root
    add_bone("Root", (0.0, 0.0, 0.0), (0.0, 0.0, 0.06))
    # 2-5. Stem chain (4 vertical bones)
    z1, z2, z3, z4 = max_z * 0.25, max_z * 0.50, max_z * 0.76, max_z * 1.00
    add_bone("Stem_0", (0.0, 0.0, 0.0), (0.0, 0.0, z1), "Root")
    add_bone("Stem_1", (0.0, 0.0, z1), (0.0, 0.0, z2), "Stem_0")
    add_bone("Stem_2", (0.0, 0.0, z2), (0.0, 0.0, z3), "Stem_1")
    add_bone("Stem_3", (0.0, 0.0, z3), (0.0, 0.0, z4), "Stem_2")

    # 6-9. 4 progressive canopy tiers (strictly vertical on central stem -> zero shear!)
    add_bone("Branch_1", (0.0, 0.0, z1 * 0.72), (0.0, 0.0, z1 * 0.72 + 0.12), "Stem_0")
    add_bone("Branch_2", (0.0, 0.0, (z1 + z2) * 0.5), (0.0, 0.0, (z1 + z2) * 0.5 + 0.12), "Stem_1")
    add_bone("Branch_3", (0.0, 0.0, (z2 + z3) * 0.5), (0.0, 0.0, (z2 + z3) * 0.5 + 0.12), "Stem_2")
    add_bone("Branch_4", (0.0, 0.0, (z3 + z4) * 0.5), (0.0, 0.0, (z3 + z4) * 0.5 + 0.12), "Stem_3")

    # 10. SeedlingBone
    add_bone("SeedlingBone", (0.0, 0.0, 0.0), (0.0, 0.0, 0.18), "Root")

    # 11-16. 6 BudSocket bones positioned at each bud's exact center
    for i, bc in enumerate(bud_centers):
        if bc.z < z2:
            parent_stem = "Stem_1"
        elif bc.z < z3:
            parent_stem = "Stem_2"
        else:
            parent_stem = "Stem_3"
        add_bone(
            f"BudSocket_{i + 1}",
            (bc.x, bc.y, bc.z - 0.03),
            (bc.x, bc.y, bc.z + 0.06),
            parent_stem,
        )

    bpy.ops.object.mode_set(mode="OBJECT")
    assert len(arm_data.bones) == 16, f"Expected 16 bones, got {len(arm_data.bones)}"

    bone_names = [b.name for b in arm_data.bones]
    vgroups = {name: hero.vertex_groups.new(name=name) for name in bone_names}

    for vi, v in enumerate(hero.data.vertices):
        zc = vert_zones[vi]
        z = v.co.z
        if zc == 8:
            vgroups["SeedlingBone"].add([vi], 1.0, "REPLACE")
        elif 2 <= zc <= 7:
            vgroups[f"BudSocket_{zc - 1}"].add([vi], 1.0, "REPLACE")
        elif zc == 1:
            t = max(0.0, min(1.0, z / max(max_z, 1e-4)))
            if t < 0.28:
                vgroups["Branch_1"].add([vi], 1.0, "REPLACE")
            elif t < 0.54:
                vgroups["Branch_2"].add([vi], 1.0, "REPLACE")
            elif t < 0.78:
                vgroups["Branch_3"].add([vi], 1.0, "REPLACE")
            else:
                vgroups["Branch_4"].add([vi], 1.0, "REPLACE")
        else:
            t = max(0.0, min(1.0, z / max(max_z, 1e-4)))
            if t < 0.25:
                vgroups["Stem_0"].add([vi], 1.0, "REPLACE")
            elif t < 0.50:
                w = (t - 0.25) / 0.25
                vgroups["Stem_0"].add([vi], 1.0 - w, "REPLACE")
                vgroups["Stem_1"].add([vi], w, "REPLACE")
            elif t < 0.76:
                w = (t - 0.50) / 0.26
                vgroups["Stem_1"].add([vi], 1.0 - w, "REPLACE")
                vgroups["Stem_2"].add([vi], w, "REPLACE")
            else:
                w = (t - 0.76) / 0.24
                vgroups["Stem_2"].add([vi], 1.0 - w, "REPLACE")
                vgroups["Stem_3"].add([vi], w, "REPLACE")

    hero.parent = arm_obj
    mod = hero.modifiers.new("PlantArmature", type="ARMATURE")
    mod.object = arm_obj

    return arm_obj


def bake_timelapse_animations(arm_obj: bpy.types.Object, hero: bpy.types.Object) -> None:
    """Create 3 baked glTF animation clips and stash them as NLA tracks."""
    bpy.context.scene.render.fps = 24
    pbones = arm_obj.pose.bones
    for pb in pbones:
        pb.rotation_mode = "XYZ"

    def reset_pose() -> None:
        for pb in pbones:
            pb.location = (0.0, 0.0, 0.0)
            pb.rotation_euler = (0.0, 0.0, 0.0)
            pb.scale = (1.0, 1.0, 1.0)

    def key_all(frame: int) -> None:
        for pb in pbones:
            pb.keyframe_insert(data_path="scale", frame=frame)
            pb.keyframe_insert(data_path="rotation_euler", frame=frame)

    def push_to_nla(action: bpy.types.Action, track_name: str) -> None:
        if arm_obj.animation_data is None:
            arm_obj.animation_data_create()
        track = arm_obj.animation_data.nla_tracks.new()
        track.name = track_name
        strip = track.strips.new(name=track_name, start=int(action.frame_range[0]), action=action)
        strip.action_frame_end = action.frame_range[1]
        arm_obj.animation_data.action = None

    def smoothstep(edge0: float, edge1: float, x: float) -> float:
        t = max(0.0, min(1.0, (x - edge0) / max(edge1 - edge0, 1e-5)))
        return t * t * (3.0 - 2.0 * t)

    # --- CLIP 1: grow_cycle (0..120 frames = 5.0s normalized timeline 0.0 -> 1.0) ---
    arm_obj.animation_data_create()
    act_grow = bpy.data.actions.new("grow_cycle")
    arm_obj.animation_data.action = act_grow

    for frame in range(0, 121, 5):
        p = frame / 120.0
        reset_pose()

        # Seedling emerges early (0.01..0.14) and retracts cleanly as main stem overtakes (0.18..0.28)
        s_up = smoothstep(0.01, 0.13, p)
        s_down = 1.0 - smoothstep(0.18, 0.28, p)
        seed_sc = max(0.001, s_up * s_down)
        pbones["SeedlingBone"].scale = (seed_sc, seed_sc, seed_sc)

        # Uniform cumulative stem growth (zero shearing!) from base upward:
        # Stem_0 drives base emergence -> Stem_1..3 unlock sequentially as plant rises
        st0 = max(0.001, smoothstep(0.08, 0.42, p))
        st1 = max(0.001, smoothstep(0.20, 0.56, p))
        st2 = max(0.001, smoothstep(0.34, 0.70, p))
        st3 = max(0.001, smoothstep(0.46, 0.84, p))

        pbones["Stem_0"].scale = (st0, st0, st0)
        pbones["Stem_1"].scale = (st1, st1, st1)
        pbones["Stem_2"].scale = (st2, st2, st2)
        pbones["Stem_3"].scale = (st3, st3, st3)

        # Each canopy tier scales cleanly in sync with its parent stem (uniform scale, gentle unfold)
        tier_windows = [
            ("Branch_1", 0.14, 0.40),
            ("Branch_2", 0.26, 0.56),
            ("Branch_3", 0.38, 0.70),
            ("Branch_4", 0.50, 0.82),
        ]
        for bname, t0, t1 in tier_windows:
            u = smoothstep(t0, t1, p)
            sc = max(0.001, u)
            pbones[bname].scale = (sc, sc, sc)

        # 6 Buds emerge in preflower (0.54) and swell to full density through flowering -> ripe
        for bi in range(6):
            stagger = bi * 0.022
            b_u = smoothstep(0.54 + stagger, 0.94 + stagger * 0.4, p)
            bsc = max(0.001, b_u)
            pbones[f"BudSocket_{bi + 1}"].scale = (bsc, bsc, bsc)

        key_all(frame)

    push_to_nla(act_grow, "grow_cycle")

    # --- CLIP 2: circadian_breath (0..48 frames = 2.0s seamless praying/sleeping loop) ---
    act_circ = bpy.data.actions.new("circadian_breath")
    arm_obj.animation_data.action = act_circ
    for frame in range(0, 49, 4):
        phase = 2.0 * math.pi * (frame / 48.0)  # 0=midnight, pi=noon
        # -cos(phase): -1 at midnight (sleeping/drooped), +1 at noon (praying/raised)
        breath = -math.cos(phase)
        reset_pose()
        for idx, bname in enumerate(("Branch_1", "Branch_2", "Branch_3", "Branch_4")):
            amp = math.radians(6.5 + idx * 1.4)
            pbones[bname].rotation_euler = (-amp * breath, 0.0, 0.0)
            pbones[bname].keyframe_insert(data_path="rotation_euler", frame=frame)
    push_to_nla(act_circ, "circadian_breath")

    # --- CLIP 3: wind_sway (0..72 frames = 3.0s seamless phase-shifted sine wind loop) ---
    act_wind = bpy.data.actions.new("wind_sway")
    arm_obj.animation_data.action = act_wind
    for frame in range(0, 73, 4):
        t = 2.0 * math.pi * (frame / 72.0)
        reset_pose()
        for idx, sname in enumerate(("Stem_0", "Stem_1", "Stem_2", "Stem_3")):
            lag = idx * 0.55
            amp = math.radians(1.0 + idx * 1.35)
            rx = amp * math.sin(t - lag)
            rz = amp * 0.65 * math.cos(t * 2.0 - lag)
            pbones[sname].rotation_euler = (rx, 0.0, rz)
            pbones[sname].keyframe_insert(data_path="rotation_euler", frame=frame)
        for idx, bname in enumerate(("Branch_1", "Branch_2", "Branch_3", "Branch_4")):
            lag = idx * 0.75 + 0.4
            amp = math.radians(2.2 + idx * 1.1)
            pbones[bname].rotation_euler = (
                amp * math.sin(t * 2.0 - lag),
                amp * 0.7 * math.cos(t - lag),
                0.0,
            )
            pbones[bname].keyframe_insert(data_path="rotation_euler", frame=frame)
    push_to_nla(act_wind, "wind_sway")

    # Leave armature in clean mature rest pose for default preview
    reset_pose()


def export_glb(glb_path: Path) -> None:
    bpy.ops.object.select_all(action="SELECT")
    kwargs = {
        "filepath": str(glb_path),
        "export_format": "GLB",
        "use_selection": True,
        "export_apply": False,
        "export_texcoords": True,
        "export_normals": True,
        "export_tangents": False,
        "export_materials": "EXPORT",
        "export_image_format": "AUTO",
        "export_skins": True,
        "export_morph": True,
        "export_morph_normal": False,
        "export_animations": True,
        "export_nla_strips": True,
        "export_animation_mode": "NLA_TRACKS",
        "export_optimize_animation_size": True,
    }
    # Blender 4.0 vs 4.2 color attribute export kwarg compatibility
    op_props = bpy.ops.export_scene.gltf.get_rna_type().properties.keys()
    if "export_vertex_color" in op_props:
        kwargs["export_vertex_color"] = "MATERIAL"
    elif "export_colors" in op_props:
        kwargs["export_colors"] = True
    if "export_image_quality" in op_props:
        kwargs["export_image_quality"] = 85
    # Filter to supported kwargs on current Blender version
    filtered = {k: v for k, v in kwargs.items() if k in op_props}
    bpy.ops.export_scene.gltf(**filtered)


def main() -> None:
    args = parse_args()
    out_dir = Path(args.output_dir)
    out_dir.mkdir(parents=True, exist_ok=True)
    glb_path = out_dir / "hero_cannabis_v1.glb"
    mask_path = out_dir / "plant_symptom_mask.png"
    report_path = out_dir / "hero_plant_report.json"

    clear_scene_keep_sativa(Path(args.sativa_mods))
    mat = prepare_material_and_textures(args, mask_path)
    hero, vert_zones, bud_centers, max_z = build_unified_plant(args, mat)
    arm_obj = build_16_bone_rig(hero, vert_zones, bud_centers, max_z)
    bake_timelapse_animations(arm_obj, hero)
    export_glb(glb_path)

    tri_count = sum(max(0, len(p.vertices) - 2) for p in hero.data.polygons)
    report = {
        "glb_path": str(glb_path),
        "glb_bytes": glb_path.stat().st_size,
        "glb_mb": round(glb_path.stat().st_size / (1024 * 1024), 3),
        "mask_path": str(mask_path),
        "mask_bytes": mask_path.stat().st_size,
        "vertices": len(hero.data.vertices),
        "triangles": tri_count,
        "bones": [b.name for b in arm_obj.data.bones],
        "shape_keys": [k.name for k in hero.data.shape_keys.key_blocks],
        "animations": [t.name for t in arm_obj.animation_data.nla_tracks],
        "height_m": round(max_z, 4),
        "bud_centers": [[round(c.x, 4), round(c.y, 4), round(c.z, 4)] for c in bud_centers],
        "blender_version": bpy.app.version_string,
    }
    report_path.write_text(json.dumps(report, indent=2))
    print("HERO_PLANT_BUILD_OK:", json.dumps(report))


if __name__ == "__main__":
    main()
