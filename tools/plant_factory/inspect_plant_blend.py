#!/usr/bin/env python3
"""Inspect a Blender plant source and export a lightweight GLB probe."""
import argparse
import json
import os
import sys
from pathlib import Path

import bpy


def arguments():
    argv = sys.argv
    argv = argv[argv.index("--") + 1:] if "--" in argv else []
    parser = argparse.ArgumentParser()
    parser.add_argument("--blend", required=True)
    parser.add_argument("--output", required=True)
    return parser.parse_args(argv)


def image_info(image):
    path = bpy.path.abspath(image.filepath) if image.filepath else ""
    return {
        "name": image.name,
        "filepath": image.filepath,
        "packed": bool(image.packed_file),
        "external_exists": bool(path and os.path.isfile(path)),
        "width": int(image.size[0]),
        "height": int(image.size[1]),
        "channels": int(image.channels),
        "source": image.source,
    }


def mesh_counts(obj, depsgraph):
    evaluated = obj.evaluated_get(depsgraph)
    mesh = evaluated.to_mesh()
    try:
        mesh.calc_loop_triangles()
        return len(mesh.vertices), len(mesh.loop_triangles)
    finally:
        evaluated.to_mesh_clear()


def inspect_object(obj, depsgraph):
    vertices, triangles = (0, 0)
    if obj.type == "MESH":
        vertices, triangles = mesh_counts(obj, depsgraph)
    keys = []
    if obj.type == "MESH" and obj.data.shape_keys:
        keys = [key.name for key in obj.data.shape_keys.key_blocks]
    return {
        "name": obj.name,
        "type": obj.type,
        "vertices_evaluated": vertices,
        "triangles_evaluated": triangles,
        "materials": [
            slot.material.name if slot.material else None
            for slot in obj.material_slots
        ],
        "modifiers": [
            {"name": mod.name, "type": mod.type}
            for mod in obj.modifiers
        ],
        "shape_keys": keys,
        "parent": obj.parent.name if obj.parent else None,
        "animation_data": bool(obj.animation_data),
    }


def inspect_material(material):
    nodes, images = [], []
    if material.use_nodes and material.node_tree:
        for node in material.node_tree.nodes:
            nodes.append({"name": node.name, "type": node.bl_idname})
            if node.type == "TEX_IMAGE" and node.image:
                images.append(image_info(node.image))
    return {
        "name": material.name,
        "use_nodes": material.use_nodes,
        "shader_nodes": nodes,
        "images": images,
    }


def build_report(source):
    depsgraph = bpy.context.evaluated_depsgraph_get()
    objects = [
        inspect_object(obj, depsgraph) for obj in bpy.data.objects
    ]
    meshes = [obj for obj in objects if obj["type"] == "MESH"]
    images = [image_info(image) for image in bpy.data.images]
    armatures = [
        {
            "name": obj.name,
            "bones": len(obj.data.bones),
            "deform_bones": sum(
                1 for bone in obj.data.bones if bone.use_deform
            ),
        }
        for obj in bpy.data.objects if obj.type == "ARMATURE"
    ]
    actions = [
        {
            "name": action.name,
            "frame_start": float(action.frame_range[0]),
            "frame_end": float(action.frame_range[1]),
            "fcurves": len(action.fcurves),
        }
        for action in bpy.data.actions
    ]
    return {
        "source_file": source.name,
        "blender_version": bpy.app.version_string,
        "frame_range": [
            bpy.context.scene.frame_start,
            bpy.context.scene.frame_end,
        ],
        "object_count": len(objects),
        "mesh_count": len(meshes),
        "total_vertices_evaluated": sum(
            obj["vertices_evaluated"] for obj in meshes
        ),
        "total_triangles_evaluated": sum(
            obj["triangles_evaluated"] for obj in meshes
        ),
        "objects": objects,
        "materials": [
            inspect_material(mat) for mat in bpy.data.materials
        ],
        "images": images,
        "armatures": armatures,
        "actions": actions,
        "shape_key_objects": [
            obj["name"] for obj in meshes if obj["shape_keys"]
        ],
        "external_missing_images": [
            image["filepath"] for image in images
            if image["filepath"] and not image["packed"]
            and not image["external_exists"]
        ],
    }


def make_gltf_material_compatible(material):
    """Replace legacy diffuse/mix shaders with a glTF Principled material."""
    if not material.use_nodes or not material.node_tree:
        return {"material": material.name, "converted": False,
                "reason": "No node tree"}
    nodes = material.node_tree.nodes
    image_nodes = [
        node for node in nodes
        if node.type == "TEX_IMAGE" and node.image
    ]
    if not image_nodes:
        return {"material": material.name, "converted": False,
                "reason": "No image texture nodes"}

    base_node = None
    for node in image_nodes:
        for link in node.outputs.get("Color", []).links:
            if (link.to_node.type == "BSDF_DIFFUSE"
                    and link.to_socket.name == "Color"):
                base_node = node
                break
        if base_node:
            break
    if base_node is None:
        candidates = [
            node for node in image_nodes
            if not any(token in node.image.name.lower()
                       for token in ("_nrm", "normal", "_spec", "rough"))
        ]
        base_node = next(
            (node for node in candidates
             if "hempleave" in node.image.name.lower()),
            candidates[0] if candidates else image_nodes[0],
        )
    normal_node = next(
        (node for node in image_nodes
         if any(token in node.image.name.lower()
                for token in ("_nrm", "normal"))),
        None,
    )

    base_image = base_node.image
    normal_image = normal_node.image if normal_node else None
    nodes.clear()
    output = nodes.new("ShaderNodeOutputMaterial")
    output.location = (500, 80)
    principled = nodes.new("ShaderNodeBsdfPrincipled")
    principled.location = (220, 80)
    material.node_tree.links.new(
        principled.outputs["BSDF"], output.inputs["Surface"]
    )
    color_texture = nodes.new("ShaderNodeTexImage")
    color_texture.image = base_image
    color_texture.location = (-500, 180)
    material.node_tree.links.new(
        color_texture.outputs["Color"],
        principled.inputs["Base Color"],
    )
    if base_image.channels == 4:
        material.node_tree.links.new(
            color_texture.outputs["Alpha"],
            principled.inputs["Alpha"],
        )
        if hasattr(material, "surface_render_method"):
            material.surface_render_method = "DITHERED"
    if normal_image:
        normal_texture = nodes.new("ShaderNodeTexImage")
        normal_texture.image = normal_image
        normal_texture.location = (-700, -180)
        normal_texture.image.colorspace_settings.name = "Non-Color"
        normal_map = nodes.new("ShaderNodeNormalMap")
        normal_map.location = (-220, -120)
        material.node_tree.links.new(
            normal_texture.outputs["Color"], normal_map.inputs["Color"]
        )
        material.node_tree.links.new(
            normal_map.outputs["Normal"], principled.inputs["Normal"]
        )
    return {
        "material": material.name,
        "converted": True,
        "base_color_image": base_image.name,
        "normal_image": normal_image.name if normal_image else None,
        "alpha_connected": base_image.channels == 4,
    }


def export_probe(output_path):
    scene = bpy.context.scene
    originals = list(scene.objects)
    pairs, mesh_copies, material_copies = [], [], []
    decimate_ratios = {}
    excluded_objects = []
    for original in originals:
        if original.type not in {"MESH", "ARMATURE", "EMPTY"}:
            continue
        if original.type == "MESH" and original.name.lower() == "terrain":
            excluded_objects.append(original.name)
            continue
        duplicate = original.copy()
        if original.type == "MESH":
            duplicate.data = original.data.copy()
            mesh_copies.append(duplicate)
            for slot in duplicate.material_slots:
                if slot.material:
                    copied_material = slot.material.copy()
                    slot.material = copied_material
                    material_copies.append(copied_material)
                    make_gltf_material_compatible(copied_material)
        scene.collection.objects.link(duplicate)
        pairs.append((original, duplicate))
    mapping = {old: new for old, new in pairs}
    for old, new in pairs:
        if old.parent in mapping:
            new.parent = mapping[old.parent]
        new.matrix_world = old.matrix_world.copy()
    for duplicate in mesh_copies:
        decimate_ratios[duplicate.name] = 0.25
        modifier = duplicate.modifiers.new(
            name="Probe_Decimate", type="DECIMATE"
        )
        modifier.ratio = ratio
        bpy.context.view_layer.objects.active = duplicate
        duplicate.select_set(True)
        try:
            bpy.ops.object.modifier_apply(modifier=modifier.name)
        except RuntimeError:
            duplicate.modifiers.remove(modifier)
        duplicate.select_set(False)
    for image in bpy.data.images:
        width, height = image.size
        longest = max(width, height)
        if image.source == "FILE" and longest > 512:
            scale = 512 / longest
            image.scale(
                max(1, int(width * scale)),
                max(1, int(height * scale)),
            )
    bpy.ops.object.select_all(action="DESELECT")
    for _, duplicate in pairs:
        duplicate.select_set(True)
    bpy.context.view_layer.objects.active = (
        mesh_copies[0] if mesh_copies else None
    )
    bpy.ops.export_scene.gltf(
        filepath=str(output_path),
        export_format="GLB",
        use_selection=True,
        export_animations=True,
        export_skins=True,
        export_morph=True,
        export_materials="EXPORT",
        export_image_format="AUTO",
        export_apply=True,
    )
    for old, duplicate in reversed(pairs):
        data = duplicate.data if duplicate.type == "MESH" else None
        bpy.data.objects.remove(duplicate, do_unlink=True)
        if data:
            bpy.data.meshes.remove(data, do_unlink=True)
    for material in material_copies:
        if material.users == 0:
            bpy.data.materials.remove(material)
    return decimate_ratios, excluded_objects


def main():
    args = arguments()
    source = Path(args.blend).resolve()
    output = Path(args.output).resolve()
    output.mkdir(parents=True, exist_ok=True)
    if not source.is_file():
        raise SystemExit("Missing blend file: " + str(source))
    bpy.ops.wm.open_mainfile(filepath=str(source))
    report = build_report(source)
    glb = output / "plant_probe.glb"
    report["probe_decimate_ratios"], report["probe_excluded_objects"] = (
        export_probe(glb)
    )
    size = glb.stat().st_size
    report["probe_glb"] = {
        "file": glb.name,
        "bytes": size,
        "kb": round(size / 1024, 1),
        "target_kb": [150, 600],
        "within_target": 150 * 1024 <= size <= 600 * 1024,
    }
    report["probe_notes"] = [
        "Copied plant meshes use a 0.25 Decimate ratio.",
        "The environment Terrain mesh is excluded from the plant-focused GLB; "
        "it remains fully represented in the source inspection report.",
        "File textures are resized in-memory to a 512px maximum edge.",
        "Legacy diffuse/mix materials are converted on copied materials "
        "to glTF Principled BSDF nodes; packed color and normal images "
        "are connected explicitly.",
        "The source blend file is never saved or modified on disk.",
    ]
    (output / "plant_inspection.json").write_text(
        json.dumps(report, indent=2, ensure_ascii=False) + "\n",
        encoding="utf-8",
    )
    lines = [
        "# Plant source inspection", "",
        "- Source: " + source.name,
        "- Blender: " + report["blender_version"],
        "- Objects / meshes: " + str(report["object_count"])
        + " / " + str(report["mesh_count"]),
        "- Evaluated vertices: "
        + str(report["total_vertices_evaluated"]),
        "- Evaluated triangles: "
        + str(report["total_triangles_evaluated"]),
        "- Materials / images: " + str(len(report["materials"]))
        + " / " + str(len(report["images"])),
        "- Armatures / actions: " + str(len(report["armatures"]))
        + " / " + str(len(report["actions"])),
        "- Shape-key meshes: " + str(len(report["shape_key_objects"])),
        "- Missing external images: "
        + str(len(report["external_missing_images"])),
        "", "## Simplified GLB probe", "",
        "- File: " + glb.name,
        "- Size: " + str(report["probe_glb"]["kb"]) + " KB",
        "- Target: 150–600 KB",
        "- Within target: " + str(report["probe_glb"]["within_target"]),
        "", "## Objects", "",
        "| Object | Type | Vertices | Triangles |",
        "|---|---:|---:|---:|",
    ]
    for obj in report["objects"]:
        lines.append(
            "| {name} | {type} | {vertices_evaluated} | "
            "{triangles_evaluated} |".format(**obj)
        )
    lines.extend(["", "## Probe exclusions", ""])
    lines.extend("- " + name for name in report["probe_excluded_objects"])
    lines.extend(["", "## Probe decimation", ""])
    for name, ratio in report["probe_decimate_ratios"].items():
        lines.append(f"- {name}: {ratio:.2f}")
    lines.extend(["", "## Rig and animation", ""])
    lines.append("- Armatures: " + json.dumps(report["armatures"]))
    lines.append("- Actions: " + json.dumps(report["actions"]))
    lines.extend(["", "## Materials and textures", ""])
    for material in report["materials"]:
        lines.append("### " + material["name"])
        lines.append(
            "- Shader nodes: " + ", ".join(
                node["type"] for node in material["shader_nodes"]
            )
        )
        for image in material["images"]:
            lines.append(
                "- Image: {name} ({width}x{height}), packed={packed}, "
                "external_exists={external_exists}".format(**image)
            )
    (output / "plant_inspection.md").write_text(
        "\n".join(lines) + "\n", encoding="utf-8"
    )
    print(json.dumps(report["probe_glb"], indent=2))


if __name__ == "__main__":
    main()
