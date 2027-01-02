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
import math
import os
import sys
import numpy as np
import bpy
from mathutils import Vector

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from head_preserving_decimate import decimate_preserving_head  # noqa: E402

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


def measure_character_landmarks(char):
    """Measure symmetric landmarks directly from Blender Z-up mesh vertices."""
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


def assign_clean_plane_separated_weights(char, arm_obj, scale):
    """
    Hard anatomical region masks BEFORE edge smoothing eliminate rubber-band bleed
    between arms/hands, torso/jacket/hips, and shoes.
    """
    mesh = char.data
    n_verts = len(mesh.vertices)
    pts = np.array([v.co[:] for v in mesh.vertices], dtype=np.float64)
    b_idx = {n: i for i, n in enumerate(KEEP_BONES)}
    n_bones = len(KEEP_BONES)

    segs = {}
    for bn in KEEP_BONES:
        b = arm_obj.data.bones[bn]
        segs[bn] = (
            np.array(b.head_local[:], dtype=np.float64),
            np.array(b.tail_local[:], dtype=np.float64),
        )

    xs = pts[:, 0] / scale
    zs = pts[:, 2] / scale
    abs_x = np.abs(xs)

    is_arm_L = (xs > 0.235) & (zs > 0.65) & (zs < 1.44)
    is_arm_R = (xs < -0.235) & (zs > 0.65) & (zs < 1.44)
    is_sh_blend_L = (xs > 0.16) & (xs <= 0.27) & (zs >= 1.24) & (zs <= 1.47)
    is_sh_blend_R = (xs < -0.16) & (xs >= -0.27) & (zs >= 1.24) & (zs <= 1.47)
    is_head = zs >= 1.54
    is_leg_L = (zs < 0.86) & (xs >= 0.0) & (~is_arm_L)
    is_leg_R = (zs < 0.86) & (xs < 0.0) & (~is_arm_R)
    is_torso = (~is_arm_L) & (~is_arm_R) & (~is_head) & (~is_leg_L) & (~is_leg_R)

    W = np.zeros((n_verts, n_bones), dtype=np.float64)

    def add_group(mask, allowed_bones, power=4.5, eps=0.015):
        if not np.any(mask):
            return
        sub = pts[mask]
        dists = np.stack([point_to_segment_dist(sub, *segs[bn]) for bn in allowed_bones], axis=1)
        inv = 1.0 / ((dists + eps * scale) ** power)
        inv /= inv.sum(axis=1, keepdims=True)
        for j, bn in enumerate(allowed_bones):
            W[mask, b_idx[bn]] += inv[:, j]

    add_group(is_head, ["DEF-neck", "DEF-head"], power=5.0)
    W[zs >= 1.60, :] = 0.0
    W[zs >= 1.60, b_idx["DEF-head"]] = 1.0

    add_group(is_arm_L, ["DEF-upper_arm.L", "DEF-forearm.L", "DEF-hand.L"], power=5.0)
    add_group(is_arm_R, ["DEF-upper_arm.R", "DEF-forearm.R", "DEF-hand.R"], power=5.0)

    add_group(is_leg_L, ["DEF-hips", "DEF-thigh.L", "DEF-shin.L", "DEF-foot.L", "DEF-toe.L"], power=5.0)
    add_group(is_leg_R, ["DEF-hips", "DEF-thigh.R", "DEF-shin.R", "DEF-foot.R", "DEF-toe.R"], power=5.0)
    foot_L = is_leg_L & (zs < 0.09)
    foot_R = is_leg_R & (zs < 0.09)
    W[foot_L, :] = 0.0
    add_group(foot_L, ["DEF-foot.L", "DEF-toe.L"], power=6.0)
    W[foot_R, :] = 0.0
    add_group(foot_R, ["DEF-foot.R", "DEF-toe.R"], power=6.0)

    add_group(
        is_torso,
        ["DEF-hips", "DEF-spine.001", "DEF-spine.002", "DEF-spine.003", "DEF-neck", "DEF-shoulder.L", "DEF-shoulder.R"],
        power=4.5,
    )
    if np.any(is_sh_blend_L):
        W[is_sh_blend_L, :] = 0.0
        add_group(is_sh_blend_L, ["DEF-spine.003", "DEF-shoulder.L", "DEF-upper_arm.L"], power=4.0)
    if np.any(is_sh_blend_R):
        W[is_sh_blend_R, :] = 0.0
        add_group(is_sh_blend_R, ["DEF-spine.003", "DEF-shoulder.R", "DEF-upper_arm.R"], power=4.0)

    rs = W.sum(axis=1, keepdims=True)
    rs[rs < 1e-10] = 1.0
    W /= rs

    edges = np.array([e.vertices[:] for e in mesh.edges], dtype=np.int32)
    adj_count = np.zeros(n_verts, dtype=np.float64)
    np.add.at(adj_count, edges[:, 0], 1.0)
    np.add.at(adj_count, edges[:, 1], 1.0)
    adj_count[adj_count < 1.0] = 1.0

    strict_arm_L = (xs > 0.255) & (zs > 0.65) & (zs < 1.26)
    strict_arm_R = (xs < -0.255) & (zs > 0.65) & (zs < 1.26)
    strict_torso = (abs_x < 0.225) & (zs < 1.26)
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

    vgs = {bn: char.vertex_groups.new(name=bn) for bn in KEEP_BONES}
    for j, bn in enumerate(KEEP_BONES):
        nz = np.where(W[:, j] > 0.004)[0]
        vg = vgs[bn]
        for v_i in nz:
            vg.add([int(v_i)], float(W[v_i, j]), "REPLACE")

    char.parent = arm_obj
    mod = char.modifiers.new("Armature", "ARMATURE")
    mod.object = arm_obj
    print(f"[rig] Assigned clean plane-separated weights to {n_verts} verts across {n_bones} bones.")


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

    baked = []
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

        for f in frames:
            bpy.context.scene.frame_set(f)
            tgt_pose_world = {}
            for bn in KEEP_BONES:
                sb = src_arm.pose.bones[bn]
                tb = target_arm.pose.bones[bn]
                R_src_world = (src_arm.matrix_world @ sb.matrix).to_3x3().normalized()

                if bn in ARM_AIM_BONES:
                    # Direct aim-axis alignment prevents A-pose/T-pose double-rotation
                    src_dir = (R_src_world @ Vector((0, 1, 0))).normalized()
                    tgt_rest_dir = (tgt_rest[bn] @ Vector((0, 1, 0))).normalized()
                    q_aim = tgt_rest_dir.rotation_difference(src_dir)
                    R_tgt_world = (q_aim.to_matrix() @ tgt_rest[bn]).normalized()
                else:
                    R_delta = R_src_world @ src_rest[bn].inverted()
                    R_tgt_world = (R_delta @ tgt_rest[bn]).normalized()
                tgt_pose_world[bn] = R_tgt_world

                if tb.parent is None:
                    R_local = (target_arm.matrix_world.to_3x3().inverted() @ tgt_rest[bn].inverted() @ R_tgt_world)
                    src_pos = src_arm.matrix_world @ sb.matrix.translation
                    delta_pos = (src_pos - src_hips) * hip_scale
                    M_rest_local = target_arm.data.bones[bn].matrix_local.to_3x3().inverted()
                    tb.location = M_rest_local @ delta_pos
                    tb.keyframe_insert(data_path="location", frame=f)
                else:
                    pbn = tb.parent.name
                    R_rest_rel = tgt_rest[pbn].inverted() @ tgt_rest[bn]
                    R_pose_rel = tgt_pose_world[pbn].inverted() @ R_tgt_world
                    R_local = R_rest_rel.inverted() @ R_pose_rel

                tb.rotation_mode = "QUATERNION"
                tb.rotation_quaternion = R_local.to_quaternion().normalized()
                tb.keyframe_insert(data_path="rotation_quaternion", frame=f)

        tr = nla_tracks.new()
        tr.name = clip_name
        st = tr.strips.new(clip_name, f_start, tgt_act)
        st.name = clip_name
        baked.append(clip_name)
        print(f"[ual] Retargeted '{clip_name}' ({len(frames)} keys)")

    target_arm.animation_data.action = None
    for o in list(new_objs):
        bpy.data.objects.remove(o, do_unlink=True)
    return baked


def render_qa_shots(target_arm, qa_dir):
    os.makedirs(qa_dir, exist_ok=True)
    scene = bpy.context.scene
    scene.render.engine = "BLENDER_WORKBENCH"
    scene.display.shading.light = "FLAT"
    scene.display.shading.color_type = "TEXTURE"
    scene.render.resolution_x = 360
    scene.render.resolution_y = 430
    scene.render.image_settings.file_format = "PNG"
    scene.world = bpy.data.worlds.new("QAWorld")
    scene.world.color = (0.95, 0.93, 0.89)

    cam_data = bpy.data.cameras.new("QACam")
    cam_data.lens = 50
    cam = bpy.data.objects.new("QACam", cam_data)
    scene.collection.objects.link(cam)
    scene.camera = cam

    def aim_cam(loc, target):
        cam.location = Vector(loc)
        cam.rotation_euler = (Vector(target) - cam.location).to_track_quat("-Z", "Y").to_euler()

    def render_shot(act_name, frac, cam_loc, out_name):
        act = bpy.data.actions.get(act_name)
        if not act:
            return
        target_arm.animation_data.action = act
        for tr in target_arm.animation_data.nla_tracks:
            tr.mute = True
        f0, f1 = act.frame_range[0], act.frame_range[1]
        scene.frame_set(int(round(f0 + frac * (f1 - f0))))
        aim_cam(cam_loc, (0.0, 0.0, 0.98))
        scene.render.filepath = os.path.join(qa_dir, out_name)
        bpy.ops.render.render(write_still=True)

    # Walk cycle: side & back perspectives
    render_shot("Walk_Loop", 0.00, (3.8, 0.0, 1.08), "walk_side_00.png")
    render_shot("Walk_Loop", 0.25, (3.8, 0.0, 1.08), "walk_side_25.png")
    render_shot("Walk_Loop", 0.50, (3.8, 0.0, 1.08), "walk_side_50.png")
    render_shot("Walk_Loop", 0.75, (3.8, 0.0, 1.08), "walk_side_75.png")
    render_shot("Walk_Loop", 0.20, (0.0, 3.8, 1.08), "walk_back_20.png")
    render_shot("Walk_Loop", 0.70, (0.0, 3.8, 1.08), "walk_back_70.png")

    # Fun & interaction clips
    render_shot("Dance_Loop", 0.20, (1.6, -3.5, 1.10), "act_dance_a.png")
    render_shot("Dance_Loop", 0.65, (1.6, -3.5, 1.10), "act_dance_b.png")
    render_shot("Jump_Loop", 0.40, (2.2, -3.2, 1.25), "act_jump.png")
    render_shot("PickUp_Table", 0.50, (2.4, -2.8, 1.05), "act_pickup.png")
    render_shot("Fixing_Kneeling", 0.40, (2.4, -2.8, 0.85), "act_kneel_fix.png")
    render_shot("Sitting_Talking_Loop", 0.35, (1.8, -3.4, 0.90), "act_sit_talk.png")

    for tr in target_arm.animation_data.nla_tracks:
        tr.mute = False
    target_arm.animation_data.action = None
    bpy.data.objects.remove(cam, do_unlink=True)


def main():
    args = parse_args()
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

    lm = measure_character_landmarks(char)
    arm_obj = create_apose_armature(lm)
    assign_clean_plane_separated_weights(char, arm_obj, lm["scale"])

    baked = retarget_ual_animations(arm_obj, args.ual, args.sample_step)
    print(f"[ual] Baked {len(baked)} animations: {baked}")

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
        render_qa_shots(arm_obj, args.qa_dir)


if __name__ == "__main__":
    main()
