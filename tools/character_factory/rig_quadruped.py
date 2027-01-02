#!/usr/bin/env python3
"""Dedicated quadruped rig builder (D3D-PET-01 / D3D-QUAD-02).

NEVER send a quadruped through the 22-bone humanoid rig. This script builds
the separate ~25-bone quadruped armature, assigns nearest-bone weights and
bakes three loops (idle, walk, sleep). Input: a quadruped mesh GLB.
Run: blender --background --python tools/character_factory/rig_quadruped.py -- --src cat.glb --out cat_rigged.glb
"""

from __future__ import annotations

import argparse
import json
import os
import sys
from pathlib import Path

import bpy
from mathutils import Euler

sys.path.insert(0, str(Path(__file__).resolve().parent))
from rig_quadruped_spec import (  # noqa: E402
    CLIP_NAMES,
    DEFAULT_FPS,
    DEFAULT_HEIGHT_M,
    assign_vertex_bone,
    clip_frame_count,
    clip_pose,
    quadruped_bone_layout,
)


def parse_args() -> argparse.Namespace:
    argv = sys.argv
    argv = argv[argv.index("--") + 1 :] if "--" in argv else []
    p = argparse.ArgumentParser(description="Dedicated quadruped rig (idle/walk/sleep).")
    p.add_argument("--src", required=True, help="Quadruped mesh GLB (no humanoid pipeline).")
    p.add_argument("--out", required=True, help="Output rigged & animated GLB path.")
    p.add_argument("--character-id", default="c10_katze_orange", help="Character ID for the report.")
    p.add_argument("--height", type=float, default=DEFAULT_HEIGHT_M, help="Quadruped height in meters (default 0.28).")
    p.add_argument("--fps", type=int, default=DEFAULT_FPS, help="Frames per second (default 24).")
    p.add_argument("--report", default="", help="Optional JSON report path.")
    return p.parse_args(argv)


def _join_meshes() -> bpy.types.Object:
    meshes = [o for o in bpy.context.scene.objects if o.type == "MESH"]
    if not meshes:
        raise RuntimeError("No mesh found in source GLB.")
    bpy.ops.object.select_all(action="DESELECT")
    for m in meshes:
        m.select_set(True)
    bpy.context.view_layer.objects.active = meshes[0]
    if len(meshes) > 1:
        bpy.ops.object.join()
    obj = bpy.context.view_layer.objects.active
    obj.name = "QuadMesh"
    return obj


def _normalize(obj: bpy.types.Object, height: float) -> None:
    xs = [obj.matrix_world @ v.co for v in obj.data.vertices]
    min_z = min(p.z for p in xs)
    max_z = max(p.z for p in xs)
    min_x, max_x = min(p.x for p in xs), max(p.x for p in xs)
    min_y, max_y = min(p.y for p in xs), max(p.y for p in xs)
    cur_h = max(1e-5, max_z - min_z)
    s = height / cur_h
    cx, cy = 0.5 * (min_x + max_x), 0.5 * (min_y + max_y)
    obj.scale = (s, s, s)
    obj.location = (-cx * s, -cy * s, -min_z * s)
    bpy.ops.object.select_all(action="DESELECT")
    obj.select_set(True)
    bpy.context.view_layer.objects.active = obj
    bpy.ops.object.transform_apply(location=True, rotation=True, scale=True)


def main() -> int:
    args = parse_args()
    bpy.ops.wm.read_factory_settings(use_empty=True)
    bpy.ops.import_scene.gltf(filepath=str(Path(args.src).resolve()))
    mesh_obj = _join_meshes()
    _normalize(mesh_obj, args.height)
    tris = sum(max(1, len(p.vertices) - 2) for p in mesh_obj.data.polygons)

    layout = quadruped_bone_layout(args.height)
    arm_data = bpy.data.armatures.new("QuadRig")
    arm_obj = bpy.data.objects.new("QuadRig", arm_data)
    bpy.context.scene.collection.objects.link(arm_obj)
    bpy.context.view_layer.objects.active = arm_obj
    bpy.ops.object.mode_set(mode="EDIT")
    for bone in layout:
        eb = arm_data.edit_bones.new(bone["name"])
        eb.head = bone["head"]
        eb.tail = bone["tail"]
        if bone["parent"]:
            eb.parent = arm_data.edit_bones[bone["parent"]]
    bpy.ops.object.mode_set(mode="OBJECT")

    for bone in layout:
        mesh_obj.vertex_groups.new(name=bone["name"])
    for v in mesh_obj.data.vertices:
        group = assign_vertex_bone(tuple(v.co), layout)
        mesh_obj.vertex_groups[group].add([v.index], 1.0, "REPLACE")
    mod = mesh_obj.modifiers.new("Armature", "ARMATURE")
    mod.object = arm_obj
    mesh_obj.parent = arm_obj

    arm_obj.animation_data_create()
    ad = arm_obj.animation_data
    ad.action = None
    for pb in arm_obj.pose.bones:
        pb.rotation_mode = "QUATERNION"

    for clip in CLIP_NAMES:
        act = bpy.data.actions.new(clip)
        ad.action = act
        n_frames = clip_frame_count(clip, args.fps)
        for f in range(0, n_frames + 1, 2):
            pose = clip_pose(clip, f, args.fps)
            for pb in arm_obj.pose.bones:
                pb.rotation_quaternion = (1.0, 0.0, 0.0, 0.0)
                pb.location = (0.0, 0.0, 0.0)
            for bone_name, rot in pose.items():
                pb = arm_obj.pose.bones.get(bone_name)
                if pb is not None:
                    pb.rotation_quaternion = Euler(rot, "XYZ").to_quaternion()
            for pb in arm_obj.pose.bones:
                pb.keyframe_insert(data_path="rotation_quaternion", frame=f)
                pb.keyframe_insert(data_path="location", frame=f)
        for pb in arm_obj.pose.bones:
            pb.rotation_quaternion = (1.0, 0.0, 0.0, 0.0)
            pb.location = (0.0, 0.0, 0.0)
        track = ad.nla_tracks.new()
        track.name = clip
        track.strips.new(clip, 0, act)
        ad.action = None

    out_path = Path(args.out).resolve()
    out_path.parent.mkdir(parents=True, exist_ok=True)
    bpy.ops.object.select_all(action="DESELECT")
    arm_obj.select_set(True)
    mesh_obj.select_set(True)
    bpy.context.view_layer.objects.active = arm_obj
    bpy.ops.export_scene.gltf(
        filepath=str(out_path),
        export_format="GLB",
        use_selection=True,
        export_apply=False,
        export_texcoords=True,
        export_normals=True,
        export_materials="EXPORT",
        export_skins=True,
        export_animations=True,
        export_animation_mode="NLA_TRACKS",
        export_nla_strips=True,
    )

    report = {
        "task": "D3D-PET-01",
        "character_id": args.character_id,
        "rig": "quadruped",
        "humanoid_rig_used": False,
        "bones": len(layout),
        "bone_names": [b["name"] for b in layout],
        "clips": list(CLIP_NAMES),
        "fps": args.fps,
        "height_m": round(args.height, 4),
        "triangles": tris,
        "vertices": len(mesh_obj.data.vertices),
        "output_bytes": out_path.stat().st_size if out_path.is_file() else 0,
    }
    if args.report:
        rp = Path(args.report).resolve()
        rp.parent.mkdir(parents=True, exist_ok=True)
        rp.write_text(json.dumps(report, indent=2) + "\n", encoding="utf-8")
    print(f"[quadruped] {args.character_id}: {len(layout)} bones, clips={list(CLIP_NAMES)}, out={out_path} ({report['output_bytes']} bytes)")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
