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
) -> None:
    """Compose the 3x2 sheet using PIL in-process or via system python3 if Blender lacks PIL."""
    payload = {
        "ref": ref_path,
        "panels": {k: str(v) for k, v in panel_paths.items()},
        "out": str(out_sheet),
        "panel_size": panel_size,
        "stats_line": stats_line,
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

draw.text((margin, 12), f"CHAR-15D Comparison Sheet  |  {cfg['stats_line']}", fill=(240, 244, 248), font=font)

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
    compose_sheet_via_python(
        ref_path=args.ref,
        panel_paths=panel_paths,
        out_sheet=out_sheet,
        panel_size=args.panel_size,
        stats_line=stats_line,
    )

    report = {
        "task": "CHAR-15D",
        "source_glb": str(src_path),
        "source_bytes": src_path.stat().st_size,
        "output_glb": str(out_glb),
        "output_bytes": out_glb.stat().st_size,
        "output_mb": round(out_glb.stat().st_size / (1024 * 1024), 2),
        "comparison_sheet": str(out_sheet),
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
