"""
Build a clean, rigged, animated GLB from a static A-pose Image-to-3D character mesh
using the repo's CC0 Quaternius Universal Animation Library (UAL).

Usage (headless Blender):
  blender --background --python-exit-code 1 --python tools/character_factory/rig_image_to_3d_glb.py -- \
    --src /path/to/textured_mesh.glb \
    --out game_assets/runtime/characters/C01_textured/c01_trellis2_v1.glb \
    --qa-dir /tmp/c01_qa \
    [--fbx-out /tmp/character_mixamo_ready.fbx]
"""
import argparse
import json
import math
import os
import sys
import numpy as np
import bpy
from mathutils import Matrix, Quaternion, Vector

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from anim_utils import quat_compatible, solve_two_bone_ik, twist_angle  # noqa: E402
from head_preserving_decimate import decimate_preserving_head  # noqa: E402
from pose2d_landmarks import (  # noqa: E402
    build_rig_landmarks,
    measure_cutout_pose,
    rigid_accessory_binding,
    weight_regions,
)

REPO_ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", ".."))
DEFAULT_UAL_GLTF = os.path.join(
    REPO_ROOT,
    "tools",
    "character_factory",
    "cc0_sources",
    "ual",
    "AnimationLibrary_Godot_Standard.gltf",
)
DEFAULT_OUT_GLB = os.path.join(
    REPO_ROOT,
    "game_assets",
    "runtime",
    "characters",
    "C01_textured",
    "c01_trellis2_v1.glb",
)

# Locomotion, interaction/pickup, sitting, and fun clips from CC0 UAL
SELECTED_CLIPS = [
    # Locomotion & Idle
    "Idle_Loop",
    "Idle_Talking_Loop",
    "Walk_Loop",
    "Walk_Formal_Loop",
    "Jog_Fwd_Loop",
    "Sprint_Loop",
    "Crouch_Idle_Loop",
    "Crouch_Fwd_Loop",
    # Interaction / Bedienen / Heben
    "Interact",
    "PickUp_Table",
    "Fixing_Kneeling",
    "Push_Loop",
    # Sitting
    "Sitting_Enter",
    "Sitting_Idle_Loop",
    "Sitting_Talking_Loop",
    "Sitting_Exit",
    # Fun / Ausdruck
    "Dance_Loop",
    "Jump_Start",
    "Jump_Loop",
    "Jump_Land",
    "Roll",
]

# Clean 22-bone humanoid skeleton (no brittle finger bones on merged AI hands)
KEEP_BONES = [
    "DEF-hips",
    "DEF-spine.001",
    "DEF-spine.002",
    "DEF-spine.003",
    "DEF-neck",
    "DEF-head",
    "DEF-shoulder.L",
    "DEF-upper_arm.L",
    "DEF-forearm.L",
    "DEF-hand.L",
    "DEF-shoulder.R",
    "DEF-upper_arm.R",
    "DEF-forearm.R",
    "DEF-hand.R",
    "DEF-thigh.L",
    "DEF-shin.L",
    "DEF-foot.L",
    "DEF-toe.L",
    "DEF-thigh.R",
    "DEF-shin.R",
    "DEF-foot.R",
    "DEF-toe.R",
]

ARM_AIM_BONES = {
    "DEF-upper_arm.L",
    "DEF-upper_arm.R",
    "DEF-forearm.L",
    "DEF-forearm.R",
    "DEF-hand.L",
    "DEF-hand.R",
}

# Locomotion clips run on the spot: horizontal root travel is removed, vertical bob stays.
IN_PLACE_CLIPS = frozenset(
    {
        "Walk_Loop",
        "Walk_Formal_Loop",
        "Jog_Fwd_Loop",
        "Sprint_Loop",
        "Crouch_Fwd_Loop",
    }
)


def parse_args():
    argv = sys.argv
    if "--" in argv:
        argv = argv[argv.index("--") + 1 :]
    else:
        argv = []
    p = argparse.ArgumentParser(description="Auto-rig and animate an A-pose GLB using CC0 UAL clips.")
    p.add_argument("--src", required=True, help="Source static textured GLB (A-pose).")
    p.add_argument("--ual", default=DEFAULT_UAL_GLTF, help="Path to UAL glTF animation library.")
    p.add_argument("--out", default=DEFAULT_OUT_GLB, help="Output rigged & animated GLB path.")
    p.add_argument("--fbx-out", default="", help="Optional Mixamo-ready static FBX output path.")
    p.add_argument("--qa-dir", default="", help="Optional directory for Workbench QA PNG renders.")
    p.add_argument("--target-tris", type=int, default=14000, help="Target triangle budget after decimation.")
    p.add_argument("--target-height", type=float, required=True, help="Standing height in meters (required; pass targetHeight from the queue).")
    p.add_argument("--yaw-deg", type=float, default=0.0, help="Optional Z rotation in degrees to align front to -Y.")
    p.add_argument("--sample-step", type=int, default=2, help="Keyframe sample step (2 = compact & smooth).")
    p.add_argument("--cutout", default="", help="Optional A-pose cutout RGBA PNG for 2D pose measurement.")
    p.add_argument("--character-id", default="", help="Character ID (enables rigid accessory binding for c02/c06).")
    p.add_argument(
        "--body-type",
        default="humanoid",
        help="Body type: humanoid (default) or quadruped (quadruped aborts in the humanoid rig, D3D-QUAD-01).",
    )
    p.add_argument(
        "--weights",
        choices=("auto", "transfer", "distance"),
        default="auto",
        help="auto/transfer = UAL Data Transfer weights with distance fallback; distance = distance weights only.",
    )
    p.add_argument("--report", default="", help="Optional JSON report path (pose, weights, clips).")
    return p.parse_args(argv)


def clear_scene():
    bpy.ops.wm.read_factory_settings(use_empty=True)


def clean_material(mesh_obj):
    """Strip bloated metallicRoughness map and enforce matte comic shading."""
    for slot in mesh_obj.material_slots:
        mat = slot.material
        if not mat or not mat.use_nodes:
            continue
        nt = mat.node_tree
        bsdf = next((n for n in nt.nodes if n.type == "BSDF_PRINCIPLED"), None)
        if not bsdf:
            continue
        for inp_name in ("Metallic", "Roughness", "Normal", "Specular IOR Level"):
            if inp_name in bsdf.inputs:
                inp = bsdf.inputs[inp_name]
                for link in list(inp.links):
                    nt.links.remove(link)
        bsdf.inputs["Metallic"].default_value = 0.0
        bsdf.inputs["Roughness"].default_value = 0.9
        if "Specular IOR Level" in bsdf.inputs:
            bsdf.inputs["Specular IOR Level"].default_value = 0.05

        used_nodes = set()
        if bsdf.inputs["Base Color"].is_linked:
            used_nodes.add(bsdf.inputs["Base Color"].links[0].from_node)
        for n in list(nt.nodes):
            if n.type == "TEX_IMAGE" and n not in used_nodes:
                nt.nodes.remove(n)


def import_and_clean_character(src_glb, target_tris, target_height, yaw_deg=0.0):
    if target_height <= 0:
        raise ValueError("--target-height must be greater than 0 (pass targetHeight from the queue).")
    bpy.ops.import_scene.gltf(filepath=src_glb)
    meshes = [o for o in bpy.context.scene.objects if o.type == "MESH"]
    if not meshes:
        raise RuntimeError(f"No mesh found in {src_glb}")
    char = meshes[0]
    bpy.ops.object.select_all(action="DESELECT")
    char.select_set(True)
    bpy.context.view_layer.objects.active = char
    bpy.ops.object.parent_clear(type="CLEAR_KEEP_TRANSFORM")
    for o in list(bpy.context.scene.objects):
        if o != char:
            bpy.data.objects.remove(o, do_unlink=True)

    bpy.ops.object.transform_apply(location=True, rotation=True, scale=True)

    if abs(yaw_deg) > 1e-4:
        char.rotation_euler[2] += math.radians(yaw_deg)
        bpy.ops.object.transform_apply(rotation=True)

    # Normalize height if requested, then place feet cleanly at Z=0 centered in X
    bbox = [char.matrix_world @ Vector(c) for c in char.bound_box]
    min_z = min(v.z for v in bbox)
    max_z = max(v.z for v in bbox)
    raw_h = max(0.01, max_z - min_z)
    if abs(raw_h - target_height) > 0.005:
        sf = target_height / raw_h
        char.scale = (sf, sf, sf)
        bpy.ops.object.transform_apply(scale=True)
        bbox = [char.matrix_world @ Vector(c) for c in char.bound_box]
        min_z = min(v.z for v in bbox)
        max_z = max(v.z for v in bbox)
    min_x = min(v.x for v in bbox)
    max_x = max(v.x for v in bbox)
    char.location.z -= min_z
    char.location.x -= (min_x + max_x) * 0.5
    bpy.ops.object.transform_apply(location=True, rotation=True, scale=True)

    print(f"[char] Raw verts={len(char.data.vertices)}, polys={len(char.data.polygons)}, raw_h={raw_h:.3f}, height={max_z-min_z:.3f}")
    clean_material(char)

    if len(char.data.polygons) > target_tris + 2000:
        info = decimate_preserving_head(char, target_tris)
        char = bpy.context.view_layer.objects.active
        print(
            f"[char] Decimated verts={len(char.data.vertices)}, polys={len(char.data.polygons)}, "
            f"tris={info.get('tris_after')}, head_tris={info.get('head_tris_after')}/{info.get('head_tris_before')}, "
            f"body_tris={info.get('body_tris_after')}/{info.get('body_tris_before')}"
        )

    char.name = "CharacterMesh"
    char.data.name = "CharacterMeshData"
    return char


def measure_character_landmarks(char, pose=None):
    """Measure landmarks from Blender Z-up mesh vertices, or from a measured 2D cutout pose."""
    if pose is not None:
        zs = [float(v.co.z) for v in char.data.vertices]
        raw = build_rig_landmarks(pose, max(zs) - min(zs))
        return {
            key: (Vector(value) if isinstance(value, tuple) else value) for key, value in raw.items()
        }
    verts = np.array([v.co[:] for v in char.data.vertices], dtype=np.float64)
    z_min = float(verts[:, 2].min())
    z_max = float(verts[:, 2].max())
    h = max(0.01, z_max - z_min)
    s = h / 1.988  # Normalize landmarks relative to ~2m reference height

    def band_center(z_lo, z_hi, x_lo=-9, x_hi=9):
        m = (
            (verts[:, 2] >= z_lo * s)
            & (verts[:, 2] <= z_hi * s)
            & (verts[:, 0] >= x_lo * s)
            & (verts[:, 0] <= x_hi * s)
        )
        if m.sum() == 0:
            return Vector(((x_lo + x_hi) * 0.5 * s, 0.0, (z_lo + z_hi) * 0.5 * s))
        c = verts[m].mean(axis=0)
        return Vector((float(c[0]), float(c[1]), float(c[2])))

    def sym_arm(z_lo, z_hi):
        cL = band_center(z_lo, z_hi, 0.25, 0.90)
        cR = band_center(z_lo, z_hi, -0.90, -0.25)
        x = (abs(cL.x) + abs(cR.x)) * 0.5
        y = (cL.y + cR.y) * 0.5
        z = (cL.z + cR.z) * 0.5
        return (Vector((x, y, z)), Vector((-x, y, z)))

    def sym_leg(z_lo, z_hi):
        cL = band_center(z_lo, z_hi, 0.02, 0.40)
        cR = band_center(z_lo, z_hi, -0.40, -0.02)
        x = (abs(cL.x) + abs(cR.x)) * 0.5
        y = (cL.y + cR.y) * 0.5
        z = (cL.z + cR.z) * 0.5
        return (Vector((x, y, z)), Vector((-x, y, z)))

    sh_L, sh_R = Vector((0.185 * s, 0.02 * s, 1.40 * s)), Vector((-0.185 * s, 0.02 * s, 1.40 * s))
    el_L, el_R = sym_arm(1.10, 1.22)
    wr_L, wr_R = sym_arm(0.86, 0.96)
    hd_L, hd_R = sym_arm(0.75, 0.85)
    el_L.y = max(el_L.y, 0.03 * s)
    el_R.y = max(el_R.y, 0.03 * s)

    th_L, th_R = sym_leg(0.82, 0.92)
    th_L.x = 0.105 * s
    th_R.x = -0.105 * s
    kn_L, kn_R = sym_leg(0.45, 0.55)
    ak_L, ak_R = sym_leg(0.08, 0.14)
    to_L = Vector((ak_L.x, ak_L.y - 0.15 * s, 0.03 * s))
    to_R = Vector((ak_R.x, ak_R.y - 0.15 * s, 0.03 * s))

    return {
        "scale": s,
        "height": h,
        "hips": Vector((0.0, 0.02 * s, 0.92 * s)),
        "spine1": Vector((0.0, 0.02 * s, 1.06 * s)),
        "spine2": Vector((0.0, 0.02 * s, 1.20 * s)),
        "spine3": Vector((0.0, 0.02 * s, 1.35 * s)),
        "neck": Vector((0.0, 0.03 * s, 1.54 * s)),
        "head": Vector((0.0, 0.02 * s, 1.63 * s)),
        "head_top": Vector((0.0, 0.02 * s, 1.97 * s)),
        "clav_L": Vector((0.06 * s, 0.02 * s, 1.42 * s)),
        "clav_R": Vector((-0.06 * s, 0.02 * s, 1.42 * s)),
        "sh_L": sh_L, "sh_R": sh_R,
        "el_L": el_L, "el_R": el_R,
        "wr_L": wr_L, "wr_R": wr_R,
        "hd_L": hd_L, "hd_R": hd_R,
        "th_L": th_L, "th_R": th_R,
        "kn_L": kn_L, "kn_R": kn_R,
        "ak_L": ak_L, "ak_R": ak_R,
        "to_L": to_L, "to_R": to_R,
    }


def create_apose_armature(lm):
    """Create a clean 22-bone armature matching the character's exact A-pose."""
    arm_data = bpy.data.armatures.new("CharacterRigData")
    arm_obj = bpy.data.objects.new("CharacterRig", arm_data)
    bpy.context.scene.collection.objects.link(arm_obj)
    bpy.ops.object.select_all(action="DESELECT")
    arm_obj.select_set(True)
    bpy.context.view_layer.objects.active = arm_obj
    bpy.ops.object.mode_set(mode="EDIT")
    eb = arm_data.edit_bones
    s = lm["scale"]

    def add_bone(name, head, tail, parent=None, connect=False):
        b = eb.new(name)
        b.head = head
        b.tail = tail
        if parent is not None:
            b.parent = eb[parent]
            b.use_connect = connect
        return b

    add_bone("DEF-hips", lm["hips"], lm["spine1"])
    add_bone("DEF-spine.001", lm["spine1"], lm["spine2"], "DEF-hips", True)
    add_bone("DEF-spine.002", lm["spine2"], lm["spine3"], "DEF-spine.001", True)
    add_bone("DEF-spine.003", lm["spine3"], lm["neck"], "DEF-spine.002", True)
    add_bone("DEF-neck", lm["neck"], lm["head"], "DEF-spine.003", True)
    add_bone("DEF-head", lm["head"], lm["head_top"], "DEF-neck", True)

    add_bone("DEF-shoulder.L", lm["clav_L"], lm["sh_L"], "DEF-spine.003", False)
    add_bone("DEF-upper_arm.L", lm["sh_L"], lm["el_L"], "DEF-shoulder.L", True)
    add_bone("DEF-forearm.L", lm["el_L"], lm["wr_L"], "DEF-upper_arm.L", True)
    add_bone("DEF-hand.L", lm["wr_L"], lm["hd_L"], "DEF-forearm.L", True)

    add_bone("DEF-shoulder.R", lm["clav_R"], lm["sh_R"], "DEF-spine.003", False)
    add_bone("DEF-upper_arm.R", lm["sh_R"], lm["el_R"], "DEF-shoulder.R", True)
    add_bone("DEF-forearm.R", lm["el_R"], lm["wr_R"], "DEF-upper_arm.R", True)
    add_bone("DEF-hand.R", lm["wr_R"], lm["hd_R"], "DEF-forearm.R", True)

    add_bone("DEF-thigh.L", lm["th_L"], lm["kn_L"], "DEF-hips", False)
    add_bone("DEF-shin.L", lm["kn_L"], lm["ak_L"], "DEF-thigh.L", True)
    add_bone("DEF-foot.L", lm["ak_L"], lm["to_L"], "DEF-shin.L", True)
    add_bone("DEF-toe.L", lm["to_L"], lm["to_L"] + Vector((0, -0.06 * s, 0)), "DEF-foot.L", True)

    add_bone("DEF-thigh.R", lm["th_R"], lm["kn_R"], "DEF-hips", False)
    add_bone("DEF-shin.R", lm["kn_R"], lm["ak_R"], "DEF-thigh.R", True)
    add_bone("DEF-foot.R", lm["ak_R"], lm["to_R"], "DEF-shin.R", True)
    add_bone("DEF-toe.R", lm["to_R"], lm["to_R"] + Vector((0, -0.06 * s, 0)), "DEF-foot.R", True)

    bpy.ops.object.mode_set(mode="OBJECT")
    return arm_obj


def point_to_segment_dist(pts, a, b):
    ab = b - a
    denom = float(np.dot(ab, ab))
    if denom < 1e-10:
        return np.linalg.norm(pts - a, axis=1)
    t = np.clip(((pts - a) @ ab) / denom, 0.0, 1.0)
    proj = a + t[:, None] * ab[None, :]
    return np.linalg.norm(pts - proj, axis=1)


def _legacy_weight_regions(scale):
    """Fallback thresholds of the pre-RIG-01 plane-separated distance weighting."""
    return {
        "arm_x": 0.235 * scale,
        "arm_z": (0.65 * scale, 1.44 * scale),
        "shoulder_blend_x": (0.16 * scale, 0.27 * scale),
        "shoulder_blend_z": (1.24 * scale, 1.47 * scale),
        "head_z": 1.54 * scale,
        "solid_head_z": 1.60 * scale,
        "leg_z": 0.86 * scale,
        "foot_z": 0.09 * scale,
        "strict_arm_x": 0.255 * scale,
        "strict_arm_z": (0.65 * scale, 1.26 * scale),
        "strict_torso_x": 0.225 * scale,
        "strict_torso_z": 1.26 * scale,
        "scale": scale,
    }


def transfer_ual_reference_weights(char, ual_gltf, target_height, arm_angle):
    """Copy weights from the CC0 UAL mannequin (posed to the measured A-pose) via Data Transfer.

    Returns (weights or None, stats). The mannequin sits in T-pose, so its upper arms are
    rotated down by the measured arm angle and the pose is baked before the transfer.
    """
    from mathutils import Matrix

    if not os.path.isfile(ual_gltf):
        print(f"[rig] UAL reference missing ({ual_gltf}); distance weighting fallback.")
        return None, {"enabled": False, "reason": "ual_missing"}
    before_objects = set(bpy.data.objects)
    before_actions = set(bpy.data.actions)
    bpy.ops.import_scene.gltf(filepath=ual_gltf)
    new_objects = [o for o in bpy.data.objects if o not in before_objects]
    src_mesh = next((o for o in new_objects if o.type == "MESH" and len(o.vertex_groups) > 0), None)
    src_arm = next((o for o in new_objects if o.type == "ARMATURE"), None)
    if src_mesh is None or src_arm is None:
        for o in new_objects:
            bpy.data.objects.remove(o, do_unlink=True)
        for act in set(bpy.data.actions) - before_actions:
            bpy.data.actions.remove(act)
        return None, {"enabled": False, "reason": "ual_reference_missing"}

    stats = {
        "enabled": True,
        "source_mesh": src_mesh.name,
        "source_vertices": len(src_mesh.data.vertices),
        "arm_angle_deg": round(math.degrees(arm_angle), 1),
    }

    # 1) Rotate the T-pose upper arms down around the shoulder joints to the measured A-pose.
    for name, sign in (("DEF-upper_arm.L", 1.0), ("DEF-upper_arm.R", -1.0)):
        pb = src_arm.pose.bones.get(name)
        if pb is None:
            continue
        head = pb.matrix.translation.copy()
        rot = Matrix.Translation(head) @ Matrix.Rotation(sign * arm_angle, 4, "Y") @ Matrix.Translation(-head)
        pb.matrix = rot @ pb.matrix
        bpy.context.view_layer.update()

    # 2) Bake the armature pose into the mannequin mesh and drop the source rig.
    src_mesh.parent = None
    src_mesh.matrix_world = Matrix.Identity(4)
    bpy.ops.object.select_all(action="DESELECT")
    src_mesh.select_set(True)
    bpy.context.view_layer.objects.active = src_mesh
    for modifier in list(src_mesh.modifiers):
        if modifier.type == "ARMATURE":
            bpy.ops.object.modifier_apply(modifier=modifier.name)
    for obj in new_objects:
        if obj != src_mesh and obj.name in bpy.data.objects:
            bpy.data.objects.remove(obj, do_unlink=True)

    # 3) Scale/translate the mannequin into the character's box (height, feet z, x/y centre).
    mesh = src_mesh.data
    coords = [v.co.copy() for v in mesh.vertices]
    src_xs = [float(v.x) for v in coords]
    src_ys = [float(v.y) for v in coords]
    src_zs = [float(v.z) for v in coords]
    src_height = max(1e-4, max(src_zs) - min(src_zs))
    sf = float(target_height) / src_height
    x_mid = 0.5 * (min(src_xs) + max(src_xs))
    y_mid = 0.5 * (min(src_ys) + max(src_ys))
    z_min = min(src_zs)
    char_world = [char.matrix_world @ v.co for v in char.data.vertices]
    char_ys = [float(p.y) for p in char_world]
    char_zs = [float(p.z) for p in char_world]
    char_y_mid = 0.5 * (min(char_ys) + max(char_ys))
    char_z_min = min(char_zs)
    for v in mesh.vertices:
        p = coords[v.index]
        v.co = (
            (float(p.x) - x_mid) * sf,
            (float(p.y) - y_mid) * sf + char_y_mid,
            (float(p.z) - z_min) * sf + char_z_min,
        )
    mesh.update()
    stats.update(
        {
            "source_height_m": round(src_height, 4),
            "scale_factor": round(sf, 4),
            "posed_to_apose": True,
        }
    )

    # 4) Data Transfer of the vertex-group weights from the mannequin onto the character.
    for bn in KEEP_BONES:
        if bn not in char.vertex_groups:
            char.vertex_groups.new(name=bn)
    modifier = char.modifiers.new("UALWeights", "DATA_TRANSFER")
    modifier.object = src_mesh
    modifier.use_vert_data = True
    modifier.data_types_verts = {"VGROUP_WEIGHTS"}
    modifier.vert_mapping = "POLYINTERP_NEAREST"
    modifier.layers_vgroup_select_src = "ALL"
    modifier.layers_vgroup_select_dst = "NAME"
    bpy.ops.object.select_all(action="DESELECT")
    char.select_set(True)
    bpy.context.view_layer.objects.active = char
    bpy.ops.object.modifier_apply(modifier=modifier.name)

    # 5) Read the transferred weights for the 22 kept bones; uncovered verts stay 0 (fallback).
    bone_idx = {name: i for i, name in enumerate(KEEP_BONES)}
    group_names = {g.index: g.name for g in char.vertex_groups}
    weights = np.zeros((len(char.data.vertices), len(KEEP_BONES)), dtype=np.float64)
    for v in char.data.vertices:
        for g in v.groups:
            name = group_names.get(g.group)
            if name in bone_idx:
                weights[v.index, bone_idx[name]] = float(g.weight)
    sums = weights.sum(axis=1)
    covered = sums > 0.05
    stats.update(
        {
            "transferred_vertices": int(covered.sum()),
            "covered_ratio": round(float(covered.mean()), 4) if len(covered) else 0.0,
            "mean_weight_sum": round(float(sums.mean()), 4) if len(sums) else 0.0,
        }
    )

    # 6) Remove the temporary mannequin and its imported actions.
    bpy.data.objects.remove(src_mesh, do_unlink=True)
    for act in set(bpy.data.actions) - before_actions:
        bpy.data.actions.remove(act)
    print(
        f"[rig] UAL Data Transfer: {stats['transferred_vertices']}/{len(char.data.vertices)} "
        f"verts covered ({stats['covered_ratio'] * 100:.1f}%), arm angle {stats['arm_angle_deg']} deg"
    )
    return weights, stats


def assign_clean_plane_separated_weights(
    char,
    arm_obj,
    scale,
    *,
    landmarks=None,
    region=None,
    transferred=None,
    character_id="",
    report=None,
):
    """
    Assign skin weights: transferred UAL reference weights where available, otherwise the
    plane-separated distance weighting (fallback only) with region masks from the measured
    2D pose. Hard masks before edge smoothing eliminate rubber-band bleed between
    arms/hands, torso/jacket/hips, and shoes; rigid accessories bind to one bone.
    """
    mesh = char.data
    n_verts = len(mesh.vertices)
    pts = np.array([v.co[:] for v in mesh.vertices], dtype=np.float64)
    b_idx = {n: i for i, n in enumerate(KEEP_BONES)}
    n_bones = len(KEEP_BONES)
    r = region if region is not None else _legacy_weight_regions(scale)

    segs = {}
    for bn in KEEP_BONES:
        b = arm_obj.data.bones[bn]
        segs[bn] = (
            np.array(b.head_local[:], dtype=np.float64),
            np.array(b.tail_local[:], dtype=np.float64),
        )

    xs = pts[:, 0]
    zs = pts[:, 2]
    abs_x = np.abs(xs)
    arm_x = float(r["arm_x"])
    arm_z0, arm_z1 = (float(v) for v in r["arm_z"])
    sbx0, sbx1 = (float(v) for v in r["shoulder_blend_x"])
    sbz0, sbz1 = (float(v) for v in r["shoulder_blend_z"])
    head_z = float(r["head_z"])
    solid_head_z = float(r["solid_head_z"])
    leg_z = float(r["leg_z"])
    foot_z = float(r["foot_z"])

    is_arm_L = (xs > arm_x) & (zs > arm_z0) & (zs < arm_z1)
    is_arm_R = (xs < -arm_x) & (zs > arm_z0) & (zs < arm_z1)
    is_sh_blend_L = (xs > sbx0) & (xs <= sbx1) & (zs >= sbz0) & (zs <= sbz1)
    is_sh_blend_R = (xs < -sbx0) & (xs >= -sbx1) & (zs >= sbz0) & (zs <= sbz1)
    is_head = zs >= head_z
    is_leg_L = (zs < leg_z) & (xs >= 0.0) & (~is_arm_L)
    is_leg_R = (zs < leg_z) & (xs < 0.0) & (~is_arm_R)
    is_torso = (~is_arm_L) & (~is_arm_R) & (~is_head) & (~is_leg_L) & (~is_leg_R)

    W_dist = np.zeros((n_verts, n_bones), dtype=np.float64)

    def add_group(mask, allowed_bones, power=4.5, eps=0.015):
        if not np.any(mask):
            return
        sub = pts[mask]
        dists = np.stack([point_to_segment_dist(sub, *segs[bn]) for bn in allowed_bones], axis=1)
        inv = 1.0 / ((dists + eps * scale) ** power)
        inv /= inv.sum(axis=1, keepdims=True)
        for j, bn in enumerate(allowed_bones):
            W_dist[mask, b_idx[bn]] += inv[:, j]

    add_group(is_head, ["DEF-neck", "DEF-head"], power=5.0)
    W_dist[zs >= solid_head_z, :] = 0.0
    W_dist[zs >= solid_head_z, b_idx["DEF-head"]] = 1.0

    add_group(is_arm_L, ["DEF-upper_arm.L", "DEF-forearm.L", "DEF-hand.L"], power=5.0)
    add_group(is_arm_R, ["DEF-upper_arm.R", "DEF-forearm.R", "DEF-hand.R"], power=5.0)

    add_group(is_leg_L, ["DEF-hips", "DEF-thigh.L", "DEF-shin.L", "DEF-foot.L", "DEF-toe.L"], power=5.0)
    add_group(is_leg_R, ["DEF-hips", "DEF-thigh.R", "DEF-shin.R", "DEF-foot.R", "DEF-toe.R"], power=5.0)
    foot_L = is_leg_L & (zs < foot_z)
    foot_R = is_leg_R & (zs < foot_z)
    W_dist[foot_L, :] = 0.0
    add_group(foot_L, ["DEF-foot.L", "DEF-toe.L"], power=6.0)
    W_dist[foot_R, :] = 0.0
    add_group(foot_R, ["DEF-foot.R", "DEF-toe.R"], power=6.0)

    add_group(
        is_torso,
        ["DEF-hips", "DEF-spine.001", "DEF-spine.002", "DEF-spine.003", "DEF-neck", "DEF-shoulder.L", "DEF-shoulder.R"],
        power=4.5,
    )
    if np.any(is_sh_blend_L):
        W_dist[is_sh_blend_L, :] = 0.0
        add_group(is_sh_blend_L, ["DEF-spine.003", "DEF-shoulder.L", "DEF-upper_arm.L"], power=4.0)
    if np.any(is_sh_blend_R):
        W_dist[is_sh_blend_R, :] = 0.0
        add_group(is_sh_blend_R, ["DEF-spine.003", "DEF-shoulder.R", "DEF-upper_arm.R"], power=4.0)

    rs = W_dist.sum(axis=1, keepdims=True)
    rs[rs < 1e-10] = 1.0
    W_dist /= rs

    if transferred is not None:
        sums = transferred.sum(axis=1)
        covered = sums > 0.05
        W = W_dist.copy()
        if np.any(covered):
            W[covered] = transferred[covered] / sums[covered][:, None]
    else:
        covered = np.zeros(n_verts, dtype=bool)
        W = W_dist

    edges = np.array([e.vertices[:] for e in mesh.edges], dtype=np.int32)
    adj_count = np.zeros(n_verts, dtype=np.float64)
    np.add.at(adj_count, edges[:, 0], 1.0)
    np.add.at(adj_count, edges[:, 1], 1.0)
    adj_count[adj_count < 1.0] = 1.0

    strict_arm_x = float(r["strict_arm_x"])
    strict_arm_z0, strict_arm_z1 = (float(v) for v in r["strict_arm_z"])
    strict_torso_x = float(r["strict_torso_x"])
    strict_torso_z = float(r["strict_torso_z"])
    strict_arm_L = (xs > strict_arm_x) & (zs > strict_arm_z0) & (zs < strict_arm_z1)
    strict_arm_R = (xs < -strict_arm_x) & (zs > strict_arm_z0) & (zs < strict_arm_z1)
    strict_torso = (abs_x < strict_torso_x) & (zs < strict_torso_z)
    arm_L_bones = [b_idx["DEF-upper_arm.L"], b_idx["DEF-forearm.L"], b_idx["DEF-hand.L"]]
    arm_R_bones = [b_idx["DEF-upper_arm.R"], b_idx["DEF-forearm.R"], b_idx["DEF-hand.R"]]

    for _ in range(8):
        W_acc = np.zeros_like(W)
        np.add.at(W_acc, edges[:, 0], W[edges[:, 1]])
        np.add.at(W_acc, edges[:, 1], W[edges[:, 0]])
        W = 0.55 * W + 0.45 * (W_acc / adj_count[:, None])

        keep_l = np.zeros_like(W)
        keep_l[strict_arm_L[:, None] & np.isin(np.arange(n_bones), arm_L_bones)[None, :]] = 1.0
        W[strict_arm_L] *= keep_l[strict_arm_L]
        keep_r = np.zeros_like(W)
        keep_r[strict_arm_R[:, None] & np.isin(np.arange(n_bones), arm_R_bones)[None, :]] = 1.0
        W[strict_arm_R] *= keep_r[strict_arm_R]
        W[np.ix_(strict_torso, arm_L_bones + arm_R_bones)] = 0.0

        rs = W.sum(axis=1, keepdims=True)
        rs[rs < 1e-10] = 1.0
        W /= rs

    # Rigid accessories (bag c02, glasses c06) bind 100% to one bone after smoothing.
    rigid_stats = {"character_id": character_id, "part": "", "bone": "", "vertices": 0}
    if character_id:
        height = float(landmarks["height"]) if landmarks is not None else float(zs.max() - zs.min())
        bone, indices, part = rigid_accessory_binding(character_id, pts, height)
        if bone is not None and bone in b_idx and indices:
            W[indices, :] = 0.0
            W[indices, b_idx[bone]] = 1.0
        rigid_stats.update({"part": part, "bone": bone or "", "vertices": len(indices)})

    # Keep max 4 influences per vertex (glTF standard)
    for v_i in range(n_verts):
        row = W[v_i]
        top4 = np.argpartition(row, -4)[-4:]
        mask = np.zeros(n_bones, dtype=bool)
        mask[top4] = True
        row[~mask] = 0.0
        s_row = row.sum()
        if s_row > 1e-10:
            row /= s_row

    for bn in KEEP_BONES:
        if bn in char.vertex_groups:
            char.vertex_groups.remove(char.vertex_groups[bn])
    vgs = {bn: char.vertex_groups.new(name=bn) for bn in KEEP_BONES}
    for j, bn in enumerate(KEEP_BONES):
        nz = np.where(W[:, j] > 0.004)[0]
        vg = vgs[bn]
        for v_i in nz:
            vg.add([int(v_i)], float(W[v_i, j]), "REPLACE")

    char.parent = arm_obj
    mod = char.modifiers.new("Armature", "ARMATURE")
    mod.object = arm_obj
    if report is not None:
        report.update(
            {
                "source": "ual-data-transfer+distance-fallback" if transferred is not None else "distance-fallback",
                "transferred_vertices": int(covered.sum()),
                "fallback_vertices": int((~covered).sum()),
                "rigid_accessory": rigid_stats,
            }
        )
    print(
        f"[rig] Assigned weights to {n_verts} verts across {n_bones} bones "
        f"(source={report.get('source') if report is not None else 'distance-fallback'}, "
        f"transferred={int(covered.sum())}, fallback={int((~covered).sum())}, "
        f"rigid={rigid_stats['part'] or 'none'}:{rigid_stats['vertices']})."
    )


def retarget_ual_animations(target_arm, ual_gltf, sample_step=2):
    before = set(bpy.data.objects)
    before_actions = set(bpy.data.actions)
    bpy.ops.import_scene.gltf(filepath=ual_gltf)
    new_objs = set(bpy.data.objects) - before
    src_arm = next((o for o in new_objs if o.type == "ARMATURE"), None)
    if not src_arm:
        raise RuntimeError(f"No armature found in {ual_gltf}")

    new_actions = {act.name: act for act in (set(bpy.data.actions) - before_actions)}
    print(f"[ual] Loaded {len(new_actions)} actions from library.")

    src_hips = src_arm.matrix_world @ src_arm.data.bones["DEF-hips"].head_local
    tgt_hips = target_arm.matrix_world @ target_arm.data.bones["DEF-hips"].head_local
    hip_scale = float(tgt_hips.z / max(0.01, src_hips.z))

    src_rest = {}
    tgt_rest = {}
    for bn in KEEP_BONES:
        if bn in src_arm.data.bones and bn in target_arm.data.bones:
            src_rest[bn] = (src_arm.matrix_world @ src_arm.data.bones[bn].matrix_local).to_3x3().normalized()
            tgt_rest[bn] = (target_arm.matrix_world @ target_arm.data.bones[bn].matrix_local).to_3x3().normalized()

    target_arm.animation_data_create()
    nla_tracks = target_arm.animation_data.nla_tracks
    rest_foot_z = min(
        (target_arm.matrix_world @ target_arm.data.bones[bn].tail_local).z
        for bn in ("DEF-foot.L", "DEF-toe.L", "DEF-foot.R", "DEF-toe.R")
    )

    def _apply_foot_ik(frame, prev_quat):
        """Lift feet that dip below the rest ground level with analytic two-bone IK."""
        bpy.context.view_layer.update()
        corrected = False
        max_lift = 0.0
        for side in ("L", "R"):
            pb_thigh = target_arm.pose.bones[f"DEF-thigh.{side}"]
            pb_shin = target_arm.pose.bones[f"DEF-shin.{side}"]
            pb_foot = target_arm.pose.bones[f"DEF-foot.{side}"]
            pb_toe = target_arm.pose.bones[f"DEF-toe.{side}"]
            for _pass in range(2):
                bpy.context.view_layer.update()
                foot_min = min(
                    (target_arm.matrix_world @ pb_foot.tail).z,
                    (target_arm.matrix_world @ pb_toe.tail).z,
                )
                lift = rest_foot_z - foot_min
                if lift <= 1e-4:
                    break
                hip_p = tuple(pb_thigh.head)
                knee_p = tuple(pb_shin.head)
                ankle_p = tuple(pb_foot.head)
                target_p = (ankle_p[0], ankle_p[1], ankle_p[2] + lift)
                new_knee, new_ankle = solve_two_bone_ik(hip_p, knee_p, ankle_p, target_p)
                R_hips = pb_thigh.parent.matrix.to_3x3().normalized()
                R_thigh_w = pb_thigh.matrix.to_3x3().normalized()
                R_shin_w = pb_shin.matrix.to_3x3().normalized()
                R_foot_w = pb_foot.matrix.to_3x3().normalized()
                q_th = (Vector(knee_p) - Vector(hip_p)).normalized().rotation_difference(
                    (Vector(new_knee) - Vector(hip_p)).normalized()
                )
                R_thigh_new = (q_th.to_matrix() @ R_thigh_w).normalized()
                q_sh = (Vector(ankle_p) - Vector(knee_p)).normalized().rotation_difference(
                    (Vector(new_ankle) - Vector(new_knee)).normalized()
                )
                R_shin_new = (q_sh.to_matrix() @ R_shin_w).normalized()
                for pb_x, parent_name, R_par, R_new in (
                    (pb_thigh, "DEF-hips", R_hips, R_thigh_new),
                    (pb_shin, f"DEF-thigh.{side}", R_thigh_new, R_shin_new),
                    (pb_foot, f"DEF-shin.{side}", R_shin_new, R_foot_w),
                ):
                    R_rest_rel = tgt_rest[parent_name].inverted() @ tgt_rest[pb_x.name]
                    R_local_ik = R_rest_rel.inverted() @ (R_par.inverted() @ R_new)
                    q_ik = R_local_ik.to_quaternion().normalized()
                    q_vals = quat_compatible(prev_quat.get(pb_x.name), (q_ik.w, q_ik.x, q_ik.y, q_ik.z))
                    prev_quat[pb_x.name] = q_vals
                    pb_x.rotation_mode = "QUATERNION"
                    pb_x.rotation_quaternion = Quaternion(q_vals)
                    pb_x.keyframe_insert(data_path="rotation_quaternion", frame=frame)
                corrected = True
                max_lift = max(max_lift, lift)
        return corrected, max_lift

    baked = []
    anim_stats = {
        "quaternion_continuity": True,
        "arm_twist": True,
        "in_place_clips": sorted(IN_PLACE_CLIPS),
        "foot_ik": {"frames_corrected": 0, "extra_frames": 0, "max_lift_m": 0.0, "clips": {}},
    }
    for clip_name in SELECTED_CLIPS:
        src_act = new_actions.get(clip_name) or new_actions.get(f"{clip_name}_Rig")
        if src_act is None:
            src_act = next((a for k, a in new_actions.items() if k.startswith(clip_name)), None)
        if src_act is None:
            print(f"[ual] SKIP missing clip: {clip_name}")
            continue

        src_arm.animation_data.action = src_act
        f_start = int(round(src_act.frame_range[0]))
        f_end = int(round(src_act.frame_range[1]))
        frames = sorted(set(list(range(f_start, f_end + 1, max(1, sample_step))) + [f_end]))

        tgt_act = bpy.data.actions.new(name=clip_name)
        tgt_act.use_fake_user = True
        target_arm.animation_data.action = tgt_act
        in_place = clip_name in IN_PLACE_CLIPS
        prev_quat = {}
        clip_ik_frames = 0

        for f in frames:
            bpy.context.scene.frame_set(f)
            tgt_pose_world = {}
            for bn in KEEP_BONES:
                sb = src_arm.pose.bones[bn]
                tb = target_arm.pose.bones[bn]
                R_src_world = (src_arm.matrix_world @ sb.matrix).to_3x3().normalized()

                if bn in ARM_AIM_BONES:
                    # Aim the arm bone axis at the source, then transfer the source twist around it.
                    src_dir = (R_src_world @ Vector((0, 1, 0))).normalized()
                    tgt_rest_dir = (tgt_rest[bn] @ Vector((0, 1, 0))).normalized()
                    q_aim = tgt_rest_dir.rotation_difference(src_dir)
                    R_aim = (q_aim.to_matrix() @ tgt_rest[bn]).normalized()
                    twist = twist_angle(
                        tuple(src_dir),
                        tuple(R_aim @ Vector((1, 0, 0))),
                        tuple(R_src_world @ Vector((1, 0, 0))),
                    )
                    if abs(twist) > 1e-6:
                        R_tgt_world = (Matrix.Rotation(twist, 3, src_dir) @ R_aim).normalized()
                    else:
                        R_tgt_world = R_aim
                else:
                    R_delta = R_src_world @ src_rest[bn].inverted()
                    R_tgt_world = (R_delta @ tgt_rest[bn]).normalized()
                tgt_pose_world[bn] = R_tgt_world

                if tb.parent is None:
                    R_local = (target_arm.matrix_world.to_3x3().inverted() @ tgt_rest[bn].inverted() @ R_tgt_world)
                    src_pos = src_arm.matrix_world @ sb.matrix.translation
                    delta_pos = (src_pos - src_hips) * hip_scale
                    if in_place:
                        delta_pos.x = 0.0
                        delta_pos.y = 0.0
                    M_rest_local = target_arm.data.bones[bn].matrix_local.to_3x3().inverted()
                    tb.location = M_rest_local @ delta_pos
                    tb.keyframe_insert(data_path="location", frame=f)
                else:
                    pbn = tb.parent.name
                    R_rest_rel = tgt_rest[pbn].inverted() @ tgt_rest[bn]
                    R_pose_rel = tgt_pose_world[pbn].inverted() @ R_tgt_world
                    R_local = R_rest_rel.inverted() @ R_pose_rel

                tb.rotation_mode = "QUATERNION"
                q_local = R_local.to_quaternion().normalized()
                q_vals = quat_compatible(prev_quat.get(bn), (q_local.w, q_local.x, q_local.y, q_local.z))
                prev_quat[bn] = q_vals
                tb.rotation_quaternion = Quaternion(q_vals)
                tb.keyframe_insert(data_path="rotation_quaternion", frame=f)

            # Foot IK ground contact: lift a foot that dips below the rest ground level.
            # The foot keeps its FK world orientation, so lifting the ankle lifts the sole too.
            corrected, lift = _apply_foot_ik(f, prev_quat)
            if corrected:
                clip_ik_frames += 1
                anim_stats["foot_ik"]["frames_corrected"] += 1
                anim_stats["foot_ik"]["max_lift_m"] = round(
                    max(anim_stats["foot_ik"]["max_lift_m"], lift), 4
                )

        # Extra keys on in-between frames whose interpolated pose still dips below ground.
        frame_set = set(frames)
        for f in range(f_start, f_end + 1):
            if f in frame_set:
                continue
            bpy.context.scene.frame_set(f)
            bpy.context.view_layer.update()
            corrected, lift = _apply_foot_ik(f, prev_quat)
            if corrected:
                clip_ik_frames += 1
                anim_stats["foot_ik"]["extra_frames"] += 1
                anim_stats["foot_ik"]["frames_corrected"] += 1
                anim_stats["foot_ik"]["max_lift_m"] = round(
                    max(anim_stats["foot_ik"]["max_lift_m"], lift), 4
                )

        if clip_ik_frames:
            anim_stats["foot_ik"]["clips"][clip_name] = clip_ik_frames
        tr = nla_tracks.new()
        tr.name = clip_name
        st = tr.strips.new(clip_name, f_start, tgt_act)
        st.name = clip_name
        baked.append(clip_name)
        print(f"[ual] Retargeted '{clip_name}' ({len(frames)} keys, foot IK {clip_ik_frames}, in-place={in_place})")

    target_arm.animation_data.action = None
    for o in list(new_objs):
        bpy.data.objects.remove(o, do_unlink=True)
    return baked, anim_stats


def render_qa_shots(target_arm, qa_dir, height=1.7):
    """Render automatic QA checks on Cycles CPU: front, side, back, hand close-up, walk cycle."""
    os.makedirs(qa_dir, exist_ok=True)
    scene = bpy.context.scene
    scene.render.engine = "CYCLES"
    scene.cycles.device = "CPU"
    scene.cycles.samples = 12
    if hasattr(scene.cycles, "use_denoising"):
        scene.cycles.use_denoising = False
    scene.render.resolution_x = 320
    scene.render.resolution_y = 400
    scene.render.image_settings.file_format = "PNG"
    scene.render.film_transparent = False
    world = bpy.data.worlds.new("QAWorld")
    world.use_nodes = True
    background = world.node_tree.nodes.get("Background")
    if background is not None:
        background.inputs[0].default_value = (0.95, 0.93, 0.89, 1.0)
        background.inputs[1].default_value = 1.0
    scene.world = world
    sun_data = bpy.data.lights.new("QASun", "SUN")
    sun_data.energy = 3.0
    sun = bpy.data.objects.new("QASun", sun_data)
    sun.rotation_euler = (0.9, 0.2, 0.5)
    scene.collection.objects.link(sun)

    cam_data = bpy.data.cameras.new("QACam")
    cam = bpy.data.objects.new("QACam", cam_data)
    scene.collection.objects.link(cam)
    scene.camera = cam

    s = float(height) / 1.7
    center_z = 0.52 * float(height)
    dist = 2.25 * float(height)

    def aim_cam(loc, target):
        cam.location = Vector(loc)
        cam.rotation_euler = (Vector(target) - cam.location).to_track_quat("-Z", "Y").to_euler()

    def pose_at(act_name, frac):
        act = bpy.data.actions.get(act_name)
        if not act:
            return None
        target_arm.animation_data.action = act
        for tr in target_arm.animation_data.nla_tracks:
            tr.mute = True
        f0, f1 = act.frame_range[0], act.frame_range[1]
        scene.frame_set(int(round(f0 + frac * (f1 - f0))))
        bpy.context.view_layer.update()
        return act

    def render_shot(act_name, frac, cam_loc, target, out_name, lens=50):
        if pose_at(act_name, frac) is None:
            return False
        cam_data.lens = lens
        aim_cam(cam_loc, target)
        scene.render.filepath = os.path.join(qa_dir, out_name)
        bpy.ops.render.render(write_still=True)
        return True

    # A-pose orthogonal checks: front, side, back.
    render_shot("Idle_Loop", 0.0, (0.0, -dist, 0.55 * height), (0.0, 0.0, center_z), "front.png")
    render_shot("Idle_Loop", 0.0, (dist, 0.0, 0.55 * height), (0.0, 0.0, center_z), "side.png")
    render_shot("Idle_Loop", 0.0, (0.0, dist, 0.55 * height), (0.0, 0.0, center_z), "back.png")

    # Hand close-up: camera follows the left hand bone in the idle pose.
    if pose_at("Idle_Loop", 0.0) is not None:
        hand = target_arm.matrix_world @ target_arm.pose.bones["DEF-hand.L"].head
        cam_data.lens = 70
        aim_cam((hand.x + 0.45 * s, hand.y - 0.80 * s, hand.z + 0.12 * s), hand)
        scene.render.filepath = os.path.join(qa_dir, "hand_closeup.png")
        bpy.ops.render.render(write_still=True)

    # Walk cycle: four side frames plus one front frame.
    for frac, tag in ((0.00, "00"), (0.25, "25"), (0.50, "50"), (0.75, "75")):
        render_shot("Walk_Loop", frac, (dist, 0.0, 0.55 * height), (0.0, 0.0, center_z), f"walk_side_{tag}.png")
    render_shot("Walk_Loop", 0.25, (0.0, -dist, 0.55 * height), (0.0, 0.0, center_z), "walk_front_25.png")

    # Expression & pose checks (three-quarter views).
    render_shot("Dance_Loop", 0.25, (0.65 * dist, -1.25 * dist, 0.6 * height), (0.0, 0.0, center_z), "act_dance.png")
    render_shot(
        "Sitting_Idle_Loop", 0.5, (0.60 * dist, -1.15 * dist, 0.48 * height), (0.0, 0.0, 0.40 * height), "act_sit.png"
    )

    for tr in target_arm.animation_data.nla_tracks:
        tr.mute = False
    target_arm.animation_data.action = None
    bpy.data.objects.remove(cam, do_unlink=True)
    bpy.data.objects.remove(sun, do_unlink=True)


def main():
    args = parse_args()
    body_type = (args.body_type or "humanoid").strip().lower()
    if body_type not in ("humanoid", "quadruped"):
        raise SystemExit(
            f"[rig] Unknown --body-type '{args.body_type}' (expected humanoid or quadruped)."
        )
    if body_type == "quadruped":
        raise SystemExit(
            "[rig] Refusing humanoid 22-bone rig for quadruped character "
            f"'{args.character_id or args.src}' (--body-type quadruped). "
            "Use the dedicated quadruped rig (rig_quadruped.py, D3D-PET-01)."
        )
    os.makedirs(os.path.dirname(os.path.abspath(args.out)), exist_ok=True)
    clear_scene()
    char = import_and_clean_character(args.src, args.target_tris, args.target_height, args.yaw_deg)

    if args.fbx_out:
        bpy.ops.object.select_all(action="DESELECT")
        char.select_set(True)
        bpy.context.view_layer.objects.active = char
        bpy.ops.export_scene.fbx(
            filepath=args.fbx_out,
            use_selection=True,
            path_mode="COPY",
            embed_textures=True,
            axis_forward="-Z",
            axis_up="Y",
        )
        print(f"[export] Wrote Mixamo-ready FBX: {args.fbx_out} ({os.path.getsize(args.fbx_out):,} bytes)")

    pose = None
    pose_summary = None
    if args.cutout:
        pose = measure_cutout_pose(args.cutout)
        pose_summary = {k: round(float(v), 4) for k, v in pose.items()}
        print(f"[pose] 2D cutout pose: {pose_summary}")
    lm = measure_character_landmarks(char, pose)
    arm_angle = math.atan2(
        float(lm["sh_L"].z) - float(lm["el_L"].z), float(lm["el_L"].x) - float(lm["sh_L"].x)
    )
    arm_obj = create_apose_armature(lm)
    transferred = None
    transfer_stats = None
    if args.weights in ("auto", "transfer"):
        transferred, transfer_stats = transfer_ual_reference_weights(
            char, args.ual, args.target_height, arm_angle
        )
    region = weight_regions(lm) if pose is not None else None
    weights_report = {}
    assign_clean_plane_separated_weights(
        char,
        arm_obj,
        lm["scale"],
        landmarks=lm,
        region=region,
        transferred=transferred,
        character_id=args.character_id,
        report=weights_report,
    )
    weights_report["transfer"] = transfer_stats

    baked, anim_stats = retarget_ual_animations(arm_obj, args.ual, args.sample_step)
    print(f"[ual] Baked {len(baked)} animations: {baked}")
    print(f"[ual] Animation polish: {anim_stats}")

    bpy.ops.object.select_all(action="DESELECT")
    arm_obj.select_set(True)
    char.select_set(True)
    bpy.context.view_layer.objects.active = arm_obj
    bpy.ops.export_scene.gltf(
        filepath=args.out,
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
        export_image_format="JPEG",
    )
    print(f"[export] Wrote animated GLB: {args.out} ({os.path.getsize(args.out):,} bytes)")

    if args.qa_dir:
        render_qa_shots(arm_obj, args.qa_dir, height=float(lm["height"]))

    if args.report:
        report_data = {
            "task": "D3D-RIG-01",
            "character_id": args.character_id,
            "body_type": body_type,
            "src": args.src,
            "out": args.out,
            "height_m": round(float(args.target_height), 4),
            "target_tris": int(args.target_tris),
            "cutout": args.cutout,
            "pose_2d": pose_summary,
            "weights": weights_report,
            "animation": anim_stats,
            "clips": list(baked),
            "qa_dir": args.qa_dir,
            "output_bytes": os.path.getsize(args.out) if os.path.isfile(args.out) else 0,
        }
        report_dir = os.path.dirname(os.path.abspath(args.report))
        if report_dir:
            os.makedirs(report_dir, exist_ok=True)
        with open(args.report, "w", encoding="utf-8") as handle:
            json.dump(report_data, handle, indent=2, ensure_ascii=False)
        print(f"[report] Wrote {args.report}")


if __name__ == "__main__":
    main()
