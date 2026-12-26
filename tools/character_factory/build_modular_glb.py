#!/usr/bin/env python3
"""Build a cozy-comic modular humanoid GLB with Blender 4.x from Quaternius CC0 sources."""
import json
import math
from pathlib import Path

import bpy
from mathutils import Euler, Matrix, Vector

ROOT = Path(__file__).resolve().parents[2]
SPEC_PATH = ROOT / "tools/character_factory/wardrobe_spec.json"
CC0_DIR = ROOT / "tools/character_factory/cc0_sources"
GLB_PATH = ROOT / "game_assets/runtime/characters/modular_humanoid_v1.glb"
CATALOG_PATH = ROOT / "game_assets/runtime/data/character_wardrobe_catalog.json"

# Canonical bone group mapping from Quaternius's 49/51-bone humanoid rig to our
# clean 18-bone GrowCrafter humanoid rig (superset of all 16 REQUIRED_BONES).
QUATERNIUS_TO_CANONICAL_BONE = {
    "Root": "Hips",
    "Hips": "Hips",
    "Abdomen": "Spine",
    "Torso": "Spine",
    "Chest": "Chest",
    "Neck": "Neck",
    "Head": "Head",
    "Shoulder.L": "LeftShoulder",
    "UpperArm.L": "LeftArm",
    "LowerArm.L": "LeftForearm",
    "Hand.L": "LeftForearm",
    "Shoulder.R": "RightShoulder",
    "UpperArm.R": "RightArm",
    "LowerArm.R": "RightForearm",
    "Hand.R": "RightForearm",
    "UpperLeg.L": "LeftLeg",
    "LowerLeg.L": "LeftShin",
    "Foot.L": "LeftFoot",
    "UpperLeg.R": "RightLeg",
    "LowerLeg.R": "RightShin",
    "Foot.R": "RightFoot",
}

CANONICAL_BONE_DEFS = {
    "Root": ((0.0, -0.05, 0.0), (0.0, -0.05, 0.12), None),
    "Hips": ((0.0, -0.060, 0.894), (0.0, -0.045, 1.05), "Root"),
    "Spine": ((0.0, -0.045, 1.05), (0.0, -0.041, 1.24), "Hips"),
    "Chest": ((0.0, -0.041, 1.24), (0.0, -0.043, 1.50), "Spine"),
    "Neck": ((0.0, -0.043, 1.50), (0.0, -0.043, 1.587), "Chest"),
    "Head": ((0.0, -0.043, 1.587), (0.0, -0.043, 1.86), "Neck"),
    # Native T-pose arm joints matching both Quaternius Modular packs and UAL.
    "LeftShoulder": ((0.098, -0.064, 1.395), (0.153, -0.060, 1.432), "Chest"),
    "LeftArm": ((0.153, -0.060, 1.432), (0.334, -0.056, 1.432), "LeftShoulder"),
    "LeftForearm": ((0.334, -0.056, 1.432), (0.568, -0.086, 1.432), "LeftArm"),
    "RightShoulder": ((-0.098, -0.064, 1.395), (-0.153, -0.060, 1.432), "Chest"),
    "RightArm": ((-0.153, -0.060, 1.432), (-0.334, -0.056, 1.432), "RightShoulder"),
    "RightForearm": ((-0.334, -0.056, 1.432), (-0.568, -0.086, 1.432), "RightArm"),
    "LeftLeg": ((0.098, -0.045, 0.964), (0.098, -0.087, 0.533), "Hips"),
    "LeftShin": ((0.098, -0.087, 0.533), (0.098, -0.062, 0.080), "LeftLeg"),
    "LeftFoot": ((0.098, -0.062, 0.080), (0.098, -0.220, 0.020), "LeftShin"),
    "RightLeg": ((-0.098, -0.045, 0.964), (-0.098, -0.087, 0.533), "Hips"),
    "RightShin": ((-0.098, -0.087, 0.533), (-0.098, -0.062, 0.080), "RightLeg"),
    "RightFoot": ((-0.098, -0.062, 0.080), (-0.098, -0.220, 0.020), "RightShin"),
}

UAL_GLTF_PATH = CC0_DIR / "ual" / "AnimationLibrary_Godot_Standard.gltf"

# Parent-to-child retargeting order from Quaternius Universal Animation Library
# (Rigify DEF-* skeleton) onto GrowCrafter_Humanoid_Rig.
UAL_RETARGET_ORDER = (
    ("DEF-hips", "Hips"),
    ("DEF-spine.001", "Spine"),
    ("DEF-spine.003", "Chest"),
    ("DEF-neck", "Neck"),
    ("DEF-head", "Head"),
    ("DEF-shoulder.L", "LeftShoulder"),
    ("DEF-upper_arm.L", "LeftArm"),
    ("DEF-forearm.L", "LeftForearm"),
    ("DEF-shoulder.R", "RightShoulder"),
    ("DEF-upper_arm.R", "RightArm"),
    ("DEF-forearm.R", "RightForearm"),
    ("DEF-thigh.L", "LeftLeg"),
    ("DEF-shin.L", "LeftShin"),
    ("DEF-foot.L", "LeftFoot"),
    ("DEF-thigh.R", "RightLeg"),
    ("DEF-shin.R", "RightShin"),
    ("DEF-foot.R", "RightFoot"),
)

# Maps each exported GrowCrafter clip ID to its source Quaternius UAL clip name.
UAL_CLIP_MAP = {
    # 8 core gameplay action aliases
    "idle": "Idle_Loop",
    "walk": "Walk_Loop",
    "run": "Sprint_Loop",
    "inspect": "Interact",
    "wave": "Idle_Talking_Loop",
    "water_plant": "PickUp_Table",
    "harvest": "Fixing_Kneeling",
    "celebrate": "Dance_Loop",
    # Extended everyday / social / locomotion UAL clips
    "idle_talking": "Idle_Talking_Loop",
    "idle_torch": "Idle_Torch_Loop",
    "walk_formal": "Walk_Formal_Loop",
    "jog": "Jog_Fwd_Loop",
    "crouch_idle": "Crouch_Idle_Loop",
    "crouch_walk": "Crouch_Fwd_Loop",
    "sit_enter": "Sitting_Enter",
    "sit_idle": "Sitting_Idle_Loop",
    "sit_talking": "Sitting_Talking_Loop",
    "sit_exit": "Sitting_Exit",
    "interact": "Interact",
    "pickup_table": "PickUp_Table",
    "fixing_kneeling": "Fixing_Kneeling",
    "push": "Push_Loop",
    "dance": "Dance_Loop",
    "jump_start": "Jump_Start",
    "jump_loop": "Jump_Loop",
    "jump_land": "Jump_Land",
    "roll": "Roll",
    "driving": "Driving_Loop",
    "swim_idle": "Swim_Idle_Loop",
    "swim_fwd": "Swim_Fwd_Loop",
}

# Material role helpers: Quaternius materials get mapped to semantic material names
# read by Modular3DCharacterSprite:
#   - Skin_Default  -> appearance.skinTone
#   - Face_Ink      -> dark comic ink (#2C221E) for eyes/eyebrows
#   - Ink_<id>      -> dark comic ink (#2C221E) for glasses/straps/buttons
#   - Trim_<id>     -> light/contrast accent (shoe soles, undershirts, trim)
#   - Wardrobe_<id> -> primary slot color (hairColor/topColor/bottomColor/shoeColor/accentColor)
_MAT_CACHE = {}


def clear_scene():
    bpy.ops.object.select_all(action="SELECT")
    bpy.ops.object.delete(use_global=False)
    for datablocks in (
        bpy.data.meshes,
        bpy.data.curves,
        bpy.data.materials,
        bpy.data.actions,
        bpy.data.armatures,
    ):
        for block in list(datablocks):
            if block.users == 0:
                datablocks.remove(block)
    _MAT_CACHE.clear()


def get_material(name, color):
    if name in _MAT_CACHE:
        return _MAT_CACHE[name]
    mat = bpy.data.materials.new(name)
    mat.diffuse_color = (*color, 1.0)
    mat.use_nodes = True
    bs = mat.node_tree.nodes.get("Principled BSDF")
    if bs:
        bs.inputs["Base Color"].default_value = (*color, 1.0)
        bs.inputs["Roughness"].default_value = 1.0
        bs.inputs["Metallic"].default_value = 0.0
    _MAT_CACHE[name] = mat
    return mat


def make_rig():
    data = bpy.data.armatures.new("GrowCrafter_Humanoid_Rig")
    rig = bpy.data.objects.new("GrowCrafter_Humanoid_Rig", data)
    bpy.context.collection.objects.link(rig)
    bpy.context.view_layer.objects.active = rig
    rig.select_set(True)
    bpy.ops.object.mode_set(mode="EDIT")
    for name, (head, tail, parent) in CANONICAL_BONE_DEFS.items():
        bone = data.edit_bones.new(name)
        bone.head = Vector(head)
        bone.tail = Vector(tail)
        if parent:
            bone.parent = data.edit_bones[parent]
    bpy.ops.object.mode_set(mode="OBJECT")
    rig.select_set(False)
    return rig


def _map_quaternius_group(name):
    if name in QUATERNIUS_TO_CANONICAL_BONE:
        return QUATERNIUS_TO_CANONICAL_BONE[name]
    for prefix in ("Index", "Middle", "Ring", "Pinky", "Thumb"):
        if name.startswith(prefix):
            return "LeftForearm" if name.endswith(".L") else "RightForearm"
    return "Chest"


def _base_mat_name(mat_name):
    return mat_name.split(".")[0] if mat_name else ""


def _import_quaternius_parts(glb_file):
    """Import a Quaternius GLB, normalize to canonical pose/coords, return dict of mesh objects."""
    path = CC0_DIR / glb_file
    if not path.is_file():
        return {}
    before = set(bpy.context.scene.objects)
    bpy.ops.import_scene.gltf(filepath=str(path))
    imported = [o for o in bpy.context.scene.objects if o not in before]
    arm = next((o for o in imported if o.type == "ARMATURE"), None)
    meshes = [
        o
        for o in imported
        if o.type == "MESH"
        and not o.name.startswith("Icosphere")
        and len(o.data.polygons) > 0
        and len(o.data.materials) > 0
    ]

    # Determine facing flip from armature before baking pose.
    rot_z = 0.0
    if arm is not None:
        head_bone = arm.data.bones.get("Head")
        l_arm_bone = arm.data.bones.get("UpperArm.L")
        if head_bone and l_arm_bone:
            head_world = arm.matrix_world @ head_bone.head_local
            l_arm_world = arm.matrix_world @ l_arm_bone.head_local
            rot_z = math.pi if (l_arm_world.x - head_world.x) < 0 else 0.0

        if not UAL_GLTF_PATH.is_file():
            # Fallback only when UAL is absent: bake a relaxed standing pose.
            bpy.ops.object.select_all(action="DESELECT")
            arm.select_set(True)
            bpy.context.view_layer.objects.active = arm
            bpy.ops.object.mode_set(mode="POSE")
            for bname, angles in (
                ("UpperArm.L", (math.radians(-82), 0.0, math.radians(4))),
                ("UpperArm.R", (math.radians(-82), 0.0, math.radians(-4))),
                ("LowerArm.L", (math.radians(-8), 0.0, math.radians(-6))),
                ("LowerArm.R", (math.radians(-8), 0.0, math.radians(6))),
            ):
                pb = arm.pose.bones.get(bname)
                if pb:
                    pb.rotation_mode = "XYZ"
                    pb.rotation_euler = Euler(angles, "XYZ")
            bpy.context.view_layer.update()
            bpy.ops.object.mode_set(mode="OBJECT")

    rot_mat = Matrix.Rotation(rot_z, 4, "Z")
    result = {}
    for obj in meshes:
        # Bake posed armature deformation directly into mesh vertices.
        bpy.ops.object.select_all(action="DESELECT")
        obj.select_set(True)
        bpy.context.view_layer.objects.active = obj
        for mod in list(obj.modifiers):
            if mod.type == "ARMATURE":
                bpy.ops.object.modifier_apply(modifier=mod.name)
        # Bake world transform + facing rotation into mesh coordinates.
        bake_mat = rot_mat @ obj.matrix_world.copy()
        obj.parent = None
        obj.matrix_world = Matrix.Identity(4)
        obj.data.transform(bake_mat)
        obj.data.update()

        # Remap Quaternius vertex groups cleanly onto canonical 18-bone names.
        accum = {}
        group_names = {g.index: _map_quaternius_group(g.name) for g in obj.vertex_groups}
        for v in obj.data.vertices:
            weights = {}
            for g in v.groups:
                cname = group_names.get(g.group, "Chest")
                weights[cname] = weights.get(cname, 0.0) + g.weight
            accum[v.index] = weights
        obj.vertex_groups.clear()
        created = {}
        for vidx, weights in accum.items():
            total = sum(weights.values())
            if total <= 1e-8:
                continue
            top4 = sorted(weights.items(), key=lambda kv: kv[1], reverse=True)[:4]
            top_total = sum(w for _, w in top4)
            for cname, w in top4:
                if cname not in created:
                    created[cname] = obj.vertex_groups.new(name=cname)
                created[cname].add([vidx], w / top_total, "REPLACE")

        # Identify part key by mesh name suffix (Head, Body, Legs, Pants, Feet, Backpack).
        low = obj.name.lower()
        if "backpack" in low:
            key = "backpack"
        elif "head" in low:
            key = "head"
        elif "body" in low:
            key = "body"
        elif "legs" in low or "pants" in low:
            key = "legs"
        elif "feet" in low:
            key = "feet"
        else:
            key = low
        result[key] = obj

    # Ensure every imported pack faces forward (-Y, Left* on +X, Right* on -X)
    # even when source armature bone names differ (e.g. Adventurer pack).
    body_parts = [result[k] for k in ("feet", "legs", "body", "head") if k in result]
    if body_parts:
        left_xs = []
        right_xs = []
        for ob in body_parts:
            g_map = {g.index: g.name for g in ob.vertex_groups}
            for v in ob.data.vertices:
                for g in v.groups:
                    if g.weight < 0.5:
                        continue
                    gname = g_map.get(g.group, "")
                    if gname in ("LeftArm", "LeftForearm", "LeftLeg"):
                        left_xs.append(v.co.x)
                    elif gname in ("RightArm", "RightForearm", "RightLeg"):
                        right_xs.append(v.co.x)
        if left_xs and right_xs and (sum(left_xs) / len(left_xs)) < (sum(right_xs) / len(right_xs)):
            flip_z = Matrix.Rotation(math.pi, 4, "Z")
            for ob in body_parts:
                ob.data.transform(flip_z)
                ob.data.update()

        all_coords = [v.co for ob in body_parts for v in ob.data.vertices]
        min_z = min(p.z for p in all_coords)
        cx = (min(p.x for p in all_coords) + max(p.x for p in all_coords)) * 0.5
        if "head" in result and len(result["head"].data.vertices) > 0:
            head_ys = [v.co.y for v in result["head"].data.vertices]
            cy = (min(head_ys) + max(head_ys)) * 0.5
        else:
            cy = (min(p.y for p in all_coords) + max(p.y for p in all_coords)) * 0.5
        shift = Matrix.Translation(Vector((-cx, -0.056 - cy, -min_z)))
        for ob in body_parts:
            ob.data.transform(shift)
            ob.data.update()

    # Straighten Quaternius's slight outward rest leg splay so legs & shoes
    # stand straight and hip-width parallel instead of an A-frame stance.
    for part_key in ("legs", "feet"):
        if part_key not in result:
            continue
        leg_ob = result[part_key]
        for v in leg_ob.data.vertices:
            if v.co.z < 0.90 and abs(v.co.x) > 0.025:
                sign = 1.0 if v.co.x >= 0.0 else -1.0
                t = max(0.0, min(1.0, (0.90 - v.co.z) / 0.85))
                inward = 0.023 * t
                new_ax = max(0.020, abs(v.co.x) - inward)
                v.co.x = sign * new_ax
        leg_ob.data.update()

    # Keep natural full arm length while eliminating Quaternius's bulky "Popeye"
    # forearm swell (making forearms clearly slimmer than upper arms & body on
    # both bare skin and long sleeves) and attaching slender sculpted comic hands.
    if "body" in result:
        body_ob = result["body"]
        # 1. Sample smooth local arm centerline (cy, cz) along X in 8 bins per side.
        arm_bins = (0.24, 0.29, 0.34, 0.39, 0.44, 0.49, 0.54, 0.582)
        arm_profiles = {}
        wrist_centers = {}
        for side in (-1, 1):
            prof = []
            fallback_y, fallback_z = -0.095, 1.438
            for bx in arm_bins:
                b_pts = [
                    v.co
                    for v in body_ob.data.vertices
                    if bx - 0.026 <= side * v.co.x <= bx + 0.026 and 1.26 <= v.co.z <= 1.58
                ]
                if len(b_pts) >= 4:
                    cy = 0.5 * (min(p.y for p in b_pts) + max(p.y for p in b_pts))
                    cz = 0.5 * (min(p.z for p in b_pts) + max(p.z for p in b_pts))
                    fallback_y, fallback_z = cy, cz
                else:
                    cy, cz = fallback_y, fallback_z
                prof.append((bx, cy, cz))
            arm_profiles[side] = prof
            wrist_centers[side] = (prof[-1][1], prof[-1][2])

        def _arm_center(side, ax):
            prof = arm_profiles[side]
            if ax <= prof[0][0]:
                return prof[0][1], prof[0][2]
            if ax >= prof[-1][0]:
                return prof[-1][1], prof[-1][2]
            for i in range(len(prof) - 1):
                x0, y0, z0 = prof[i]
                x1, y1, z1 = prof[i + 1]
                if x0 <= ax <= x1:
                    f = (ax - x0) / max(1e-5, x1 - x0)
                    return y0 + (y1 - y0) * f, z0 + (z1 - z0) * f
            return prof[-1][1], prof[-1][2]

        # 2. Identify bare-skin vertices vs cloth/shared sleeve vertices.
        skin_mat_idx = next(
            (i for i, m in enumerate(body_ob.data.materials) if m and _base_mat_name(m.name) == "Skin"),
            None,
        )
        skin_mat = body_ob.data.materials[skin_mat_idx] if skin_mat_idx is not None else None
        skin_only_verts = set()
        if skin_mat_idx is not None:
            non_skin_verts = set()
            for poly in body_ob.data.polygons:
                if poly.material_index == skin_mat_idx:
                    skin_only_verts.update(poly.vertices)
                else:
                    non_skin_verts.update(poly.vertices)
            skin_only_verts -= non_skin_verts

        # 3. Reshape forearms monotonically thinner than upper arms (watertight,
        #    full natural X length preserved) and tuck old spiky fingers inside palm.
        for v in body_ob.data.vertices:
            ax = abs(v.co.x)
            if ax > 0.23 and 1.24 <= v.co.z <= 1.58:
                sign = 1 if v.co.x >= 0.0 else -1
                wy, wz = wrist_centers[sign]
                if ax > 0.590 and v.index in skin_only_verts:
                    # Tuck old spiky Quaternius fingers cleanly inside the comic palm.
                    palm_c = Vector((sign * 0.608, wy, wz - 0.002))
                    v.co = palm_c + (v.co - palm_c) * 0.12
                    continue

                cy, cz = _arm_center(sign, ax)
                dy = v.co.y - cy
                dz = v.co.z - cz
                r = math.hypot(dy, dz)
                if r < 1e-5:
                    continue

                if v.index in skin_only_verts and ax >= 0.275:
                    # Bare upper-arm -> elbow -> forearm -> wrist: sleek tapered comic tube.
                    t = max(0.0, min(1.0, (ax - 0.275) / (0.585 - 0.275)))
                    u = t ** 0.72
                    ry_t = 0.0290 * (1.0 - u) + 0.0155 * u
                    rz_t = 0.0270 * (1.0 - u) + 0.0142 * u
                    theta = math.atan2(dz, dy)
                    ey = math.cos(theta) * ry_t
                    ez = math.sin(theta) * rz_t
                    # Blend 85% smooth comic ellipse + 15% scaled original, capped to target.
                    ny = ey * 0.85 + dy * 0.50 * 0.15
                    nz = ez * 0.85 + dz * 0.50 * 0.15
                    ell = math.hypot(ny / ry_t, nz / rz_t)
                    if ell > 1.0:
                        ny /= ell
                        nz /= ell
                    v.co.y = cy + ny
                    v.co.z = cz + nz
                else:
                    # Clothed sleeves & cuffs: taper cleanly from upper sleeve to slim cuff.
                    t_c = max(0.0, min(1.0, (ax - 0.23) / (0.585 - 0.23)))
                    u_c = t_c ** 0.78
                    ry_c = 0.0440 * (1.0 - u_c) + 0.0225 * u_c
                    rz_c = 0.0430 * (1.0 - u_c) + 0.0215 * u_c
                    slim = 1.0 - 0.20 * u_c
                    ny = dy * slim
                    nz = dz * slim
                    ell = math.hypot(ny / ry_c, nz / rz_c)
                    if ell > 1.0:
                        ny /= ell
                        nz /= ell
                    v.co.y = cy + ny
                    v.co.z = cz + nz
        body_ob.data.update()

        # 4. Sculpt slender, natural-reach comic hands at the true wrist (X=0.585..0.748)
        #    with 40° natural pronation so both thumb and curved fingers read clearly
        #    in Frontal, 3/4, and Profile views.
        if skin_mat is not None:
            hand_objs = []
            for side in (-1, 1):
                wy, wz = wrist_centers[side]
                bone_name = "LeftForearm" if side > 0 else "RightForearm"
                hparts = []
                # Slender palm bridging smoothly from the slimmed wrist.
                _add_uv_sphere(
                    hparts,
                    (side * 0.622, wy + 0.002, wz - 0.002),
                    (0.042, 0.021, 0.0135),
                    skin_mat,
                    segs=10,
                    rings=7,
                    rot=(0.0, side * math.radians(5), 0.0),
                )
                # Unified softly-curved comic mid-fingers.
                _add_uv_sphere(
                    hparts,
                    (side * 0.677, wy + 0.005, wz - 0.010),
                    (0.038, 0.0185, 0.0110),
                    skin_mat,
                    segs=10,
                    rings=7,
                    rot=(0.0, side * math.radians(14), 0.0),
                )
                # Tapered rounded comic fingertips curving gently toward the thigh.
                _add_uv_sphere(
                    hparts,
                    (side * 0.722, wy + 0.006, wz - 0.022),
                    (0.028, 0.0145, 0.0088),
                    skin_mat,
                    segs=8,
                    rings=6,
                    rot=(0.0, side * math.radians(25), 0.0),
                )
                # Distinct slender comic thumb angled 40° inward-and-forward.
                _add_uv_sphere(
                    hparts,
                    (side * 0.622, wy - 0.017, wz - 0.014),
                    (0.025, 0.0095, 0.0090),
                    skin_mat,
                    segs=8,
                    rings=6,
                    rot=(math.radians(18), side * math.radians(24), side * math.radians(-24)),
                )
                _add_uv_sphere(
                    hparts,
                    (side * 0.654, wy - 0.026, wz - 0.024),
                    (0.022, 0.0080, 0.0078),
                    skin_mat,
                    segs=8,
                    rings=5,
                    rot=(math.radians(10), side * math.radians(28), side * math.radians(-14)),
                )
                for hp in hparts:
                    vg = hp.vertex_groups.new(name=bone_name)
                    vg.add([v.index for v in hp.data.vertices], 1.0, "REPLACE")
                hand_objs.extend(hparts)

            bpy.ops.object.select_all(action="DESELECT")
            body_ob.select_set(True)
            for hp in hand_objs:
                hp.select_set(True)
            bpy.context.view_layer.objects.active = body_ob
            bpy.ops.object.join()
            body_ob.data.update()

    # Clean up unused imported objects (armature, empties, Icosphere bone shapes).
    keep = set(result.values())
    for o in imported:
        if o not in keep:
            bpy.data.objects.remove(o, do_unlink=True)
    return result


def _assign_comic_uvs(obj, slot, item_id=None):
    """Assign deterministic garment UVs aligned with the Dart Comic Ink Atlas.

    Blender's glTF exporter flips V (`v_gltf = 1.0 - v_blender`), so storing
    `(u, 1.0 - v_top)` produces top-down `(u, v_top)` coordinates in GLB.
    """
    mesh = obj.data
    if not mesh.polygons:
        return
    if not mesh.uv_layers:
        mesh.uv_layers.new(name="UVMap")
    uv_layer = mesh.uv_layers.active.data
    verts = mesh.vertices

    def clamp01(val, lo=0.02, hi=0.98):
        return max(lo, min(hi, val))

    for poly in mesh.polygons:
        loop_indices = poly.loop_indices
        pts = [verts[mesh.loops[li].vertex_index].co for li in loop_indices]
        cx = sum(p.x for p in pts) / len(pts)
        cy = sum(p.y for p in pts) / len(pts)

        for li, p in zip(loop_indices, pts):
            if slot == "top":
                if abs(cx) > 0.22:
                    arm_t = clamp01((abs(p.x) - 0.22) / 0.36, 0.0, 1.0)
                    u = 0.54 + 0.42 * arm_t
                    v_top = 0.82 + 0.14 * clamp01((1.50 - p.z) / 0.14, 0.0, 1.0)
                elif cy <= -0.02:
                    u = 0.04 + 0.42 * clamp01((p.x + 0.21) / 0.42, 0.0, 1.0)
                    v_top = clamp01((1.56 - p.z) / 0.56)
                else:
                    u = 0.54 + 0.42 * clamp01((p.x + 0.21) / 0.42, 0.0, 1.0)
                    v_top = clamp01((1.56 - p.z) / 0.56, 0.02, 0.78)
            elif slot == "bottom":
                if cy <= -0.03:
                    u = 0.04 + 0.42 * clamp01((p.x + 0.19) / 0.38, 0.0, 1.0)
                else:
                    u = 0.54 + 0.42 * clamp01((p.x + 0.19) / 0.38, 0.0, 1.0)
                v_top = clamp01((1.04 - p.z) / 0.90)
            elif slot == "shoes":
                foot_cx = 0.10 if cx >= 0.0 else -0.10
                u = clamp01(0.50 + (p.x - foot_cx) / 0.16, 0.04, 0.96)
                v_top = clamp01((0.02 - p.y) / 0.30, 0.04, 0.96)
            elif item_id == "hat_beanie":
                angle = math.atan2(p.x, -(p.y + 0.044))
                u = clamp01(abs(angle) / math.pi, 0.01, 0.99)
                v_top = clamp01((1.90 - p.z) / 0.19)
            else:
                u = 0.5
                v_top = 0.5
            uv_layer[li].uv = (u, 1.0 - v_top)


def _clone_filtered_mesh(
    src_obj,
    name,
    material_map,
    rig,
    default=False,
    slot=None,
    item_id=None,
    decimate_ratio=None,
    transform_fn=None,
    fallback_bone="Chest",
):
    """Clone src_obj keeping only polygons whose base material is in material_map."""
    mesh_copy = src_obj.data.copy()
    obj = bpy.data.objects.new(name, mesh_copy)
    bpy.context.collection.objects.link(obj)

    # Copy vertex groups and weights from src_obj.
    src_names = {g.index: g.name for g in src_obj.vertex_groups}
    dst_groups = {}
    for g in src_obj.vertex_groups:
        dst_groups[g.name] = obj.vertex_groups.new(name=g.name)
    for v in src_obj.data.vertices:
        for g in v.groups:
            gname = src_names.get(g.group)
            if gname in dst_groups and g.weight > 0:
                dst_groups[gname].add([v.index], g.weight, "REPLACE")

    # Determine which source material indices to keep and what semantic material they map to.
    keep_mat_indices = {}
    for idx, mat in enumerate(obj.data.materials):
        bname = _base_mat_name(mat.name if mat else "")
        if bname in material_map:
            keep_mat_indices[idx] = material_map[bname]

    bpy.ops.object.select_all(action="DESELECT")
    obj.select_set(True)
    bpy.context.view_layer.objects.active = obj

    # Delete polygons not in keep_mat_indices.
    bpy.ops.object.mode_set(mode="EDIT")
    bpy.ops.mesh.select_all(action="DESELECT")
    bpy.ops.object.mode_set(mode="OBJECT")
    for poly in obj.data.polygons:
        if poly.material_index not in keep_mat_indices:
            poly.select = True
    bpy.ops.object.mode_set(mode="EDIT")
    bpy.ops.mesh.delete(type="FACE")
    bpy.ops.mesh.select_all(action="SELECT")
    bpy.ops.mesh.delete_loose(use_verts=True, use_edges=True, use_faces=False)
    bpy.ops.object.mode_set(mode="OBJECT")

    # Remap materials cleanly to semantic materials.
    new_mats = []
    new_mat_index_by_name = {}
    old_to_new_idx = {}
    for old_idx, (mname, mcolor) in keep_mat_indices.items():
        if mname not in new_mat_index_by_name:
            new_mat_index_by_name[mname] = len(new_mats)
            new_mats.append(get_material(mname, mcolor))
        old_to_new_idx[old_idx] = new_mat_index_by_name[mname]

    poly_new_indices = [old_to_new_idx.get(p.material_index, 0) for p in obj.data.polygons]
    obj.data.materials.clear()
    for m in new_mats:
        obj.data.materials.append(m)
    for poly, nidx in zip(obj.data.polygons, poly_new_indices):
        poly.material_index = nidx

    if transform_fn is not None:
        for v in obj.data.vertices:
            v.co = transform_fn(v.co)
        obj.data.update()

    # Weld vertices and optionally gently decimate to keep mobile Flutter rendering fast.
    bpy.ops.object.mode_set(mode="EDIT")
    bpy.ops.mesh.select_all(action="SELECT")
    bpy.ops.mesh.remove_doubles(threshold=1e-4)
    bpy.ops.mesh.dissolve_degenerate(threshold=1e-6)
    bpy.ops.mesh.normals_make_consistent(inside=False)
    bpy.ops.object.mode_set(mode="OBJECT")

    if decimate_ratio is not None and 0.15 < decimate_ratio < 0.99 and len(obj.data.polygons) > 120:
        mod = obj.modifiers.new("Decimate", "DECIMATE")
        mod.ratio = decimate_ratio
        mod.use_collapse_triangulate = True
        mod.delimit = {"MATERIAL"}
        bpy.ops.object.modifier_apply(modifier=mod.name)
        bpy.ops.object.mode_set(mode="EDIT")
        bpy.ops.mesh.select_all(action="SELECT")
        bpy.ops.mesh.remove_doubles(threshold=1e-4)
        bpy.ops.mesh.dissolve_degenerate(threshold=1e-6)
        bpy.ops.mesh.normals_make_consistent(inside=False)
        bpy.ops.object.mode_set(mode="OBJECT")

    # Ensure every vertex has non-zero canonical bone weights.
    if not obj.vertex_groups:
        g = obj.vertex_groups.new(name=fallback_bone)
        g.add([v.index for v in obj.data.vertices], 1.0, "REPLACE")
    else:
        fb = obj.vertex_groups.get(fallback_bone) or obj.vertex_groups.new(name=fallback_bone)
        for v in obj.data.vertices:
            if not v.groups or sum(gr.weight for gr in v.groups) <= 1e-6:
                fb.add([v.index], 1.0, "REPLACE")

    _assign_comic_uvs(obj, slot, item_id)
    obj.data.validate(verbose=False, clean_customdata=True)
    obj.name = name
    obj.data.name = name
    mod = obj.modifiers.new("Humanoid skin weights", "ARMATURE")
    mod.object = rig
    obj.parent = rig
    obj["default"] = bool(default)
    if slot:
        obj["wardrobeSlot"] = slot
    if item_id:
        obj["wardrobeItemId"] = item_id
    return obj


def _make_primitive_mesh(parts_fn, name, rig, bone_name, default=False, slot=None, item_id=None):
    """Build a small accessory/hat/badge mesh cleanly rigged to bone_name."""
    parts = parts_fn()
    obj = parts[0]
    if len(parts) > 1:
        bpy.ops.object.select_all(action="DESELECT")
        for p in parts:
            p.select_set(True)
        bpy.context.view_layer.objects.active = obj
        bpy.ops.object.join()
    bpy.ops.object.select_all(action="DESELECT")
    obj.select_set(True)
    bpy.context.view_layer.objects.active = obj
    bpy.ops.object.mode_set(mode="EDIT")
    bpy.ops.mesh.select_all(action="SELECT")
    bpy.ops.mesh.remove_doubles(threshold=1e-5)
    bpy.ops.mesh.dissolve_degenerate(threshold=1e-6)
    bpy.ops.mesh.normals_make_consistent(inside=False)
    bpy.ops.object.mode_set(mode="OBJECT")
    _assign_comic_uvs(obj, slot, item_id)
    obj.data.validate(verbose=False, clean_customdata=True)
    g = obj.vertex_groups.new(name=bone_name)
    g.add([v.index for v in obj.data.vertices], 1.0, "REPLACE")
    obj.name = name
    obj.data.name = name
    mod = obj.modifiers.new("Humanoid skin weights", "ARMATURE")
    mod.object = rig
    obj.parent = rig
    obj["default"] = bool(default)
    if slot:
        obj["wardrobeSlot"] = slot
    if item_id:
        obj["wardrobeItemId"] = item_id
    return obj


def _add_uv_sphere(parts, loc, scale, mat, segs=14, rings=10, rot=(0, 0, 0)):
    bpy.ops.mesh.primitive_uv_sphere_add(
        segments=segs,
        ring_count=rings,
        radius=1.0,
        location=loc,
        rotation=rot,
    )
    ob = bpy.context.object
    ob.scale = scale
    bpy.ops.object.transform_apply(location=False, rotation=True, scale=True)
    ob.data.materials.append(mat)
    parts.append(ob)


def _add_torus(
    parts,
    loc,
    major_radius,
    minor_radius,
    scale,
    mat,
    rot=(0, 0, 0),
    major_segs=18,
    minor_segs=10,
):
    bpy.ops.mesh.primitive_torus_add(
        major_segments=major_segs,
        minor_segments=minor_segs,
        major_radius=major_radius,
        minor_radius=minor_radius,
        location=loc,
        rotation=rot,
    )
    ob = bpy.context.object
    ob.scale = scale
    bpy.ops.object.transform_apply(location=False, rotation=True, scale=True)
    ob.data.materials.append(mat)
    parts.append(ob)


def _add_box(parts, loc, dims, mat, rot=(0, 0, 0)):
    bpy.ops.mesh.primitive_cube_add(size=1.0, location=loc, rotation=rot)
    ob = bpy.context.object
    ob.dimensions = dims
    bpy.ops.object.transform_apply(location=False, rotation=False, scale=True)
    ob.data.materials.append(mat)
    parts.append(ob)


def _add_cyl(parts, loc, radius, depth, mat, rot=(0, 0, 0), verts=14):
    bpy.ops.mesh.primitive_cylinder_add(vertices=verts, radius=radius, depth=depth, location=loc, rotation=rot)
    ob = bpy.context.object
    ob.data.materials.append(mat)
    parts.append(ob)


def _find_ual_action(actions, target_name):
    for action in actions:
        if action.name == target_name:
            return action
    for action in actions:
        tail = action.name.split("|")[-1].split(".")[0]
        if tail == target_name or tail == f"{target_name}_Rig":
            return action
    return None


def retarget_ual_animations(rig, names):
    """Retarget Quaternius CC0 Universal Animation Library clips onto rig."""
    before_objs = set(bpy.context.scene.objects)
    before_actions = set(bpy.data.actions)
    bpy.ops.import_scene.gltf(filepath=str(UAL_GLTF_PATH))
    imported_objs = [o for o in bpy.context.scene.objects if o not in before_objs]
    imported_actions = [a for a in bpy.data.actions if a not in before_actions]
    ual_arm = next((o for o in imported_objs if o.type == "ARMATURE"), None)
    if ual_arm is None or not imported_actions:
        raise RuntimeError(f"Failed to import armature/actions from {UAL_GLTF_PATH}")

    # Align UAL facing to match GrowCrafter_Humanoid_Rig (-Y forward, +X left).
    ual_rot_z = 0.0
    head_bone = ual_arm.data.bones.get("DEF-head")
    l_arm_bone = ual_arm.data.bones.get("DEF-upper_arm.L")
    if head_bone and l_arm_bone:
        head_w = ual_arm.matrix_world @ head_bone.head_local
        l_arm_w = ual_arm.matrix_world @ l_arm_bone.head_local
        if (l_arm_w.x - head_w.x) < 0:
            ual_rot_z = math.pi
    ual_rot_mat = Matrix.Rotation(ual_rot_z, 3, "Z")
    ual_world_rot = ual_rot_mat @ ual_arm.matrix_world.to_3x3().normalized()

    src_rest = {}
    for src_name, _ in UAL_RETARGET_ORDER:
        sb = ual_arm.data.bones.get(src_name)
        if sb is not None:
            src_rest[src_name] = (ual_world_rot @ sb.matrix_local.to_3x3()).normalized()

    dst_rest = {}
    for _, dst_name in UAL_RETARGET_ORDER:
        db = rig.data.bones.get(dst_name)
        if db is not None:
            dst_rest[dst_name] = db.matrix_local.to_3x3().normalized()

    hips_src_bone = ual_arm.data.bones.get("DEF-hips")
    hips_src_rest_z = (
        (ual_arm.matrix_world @ hips_src_bone.head_local).z
        if hips_src_bone is not None
        else 0.917
    )

    ual_arm.animation_data_create()
    rig.animation_data_create()

    bpy.ops.object.select_all(action="DESELECT")
    rig.select_set(True)
    bpy.context.view_layer.objects.active = rig
    bpy.ops.object.mode_set(mode="POSE")
    for pb in rig.pose.bones:
        pb.rotation_mode = "QUATERNION"
        pb.rotation_quaternion = (1.0, 0.0, 0.0, 0.0)
        pb.location = (0.0, 0.0, 0.0)
    bpy.ops.object.mode_set(mode="OBJECT")

    def _relaxed_idle_world_delta(dst_name, phase):
        """Cozy, natural standing pose matching the 2D comic turnaround:
        straight hip-width parallel legs, relaxed arms beside thighs, soft breath."""
        breath = math.sin(phase * math.tau)
        if dst_name == "Spine":
            return Matrix.Rotation(math.radians(0.8 * breath), 3, "X")
        if dst_name == "Chest":
            return Matrix.Rotation(math.radians(1.2 * breath), 3, "X")
        if dst_name == "Head":
            return (
                Matrix.Rotation(math.radians(1.4 * breath), 3, "Z")
                @ Matrix.Rotation(math.radians(-0.8 * breath), 3, "X")
            )
        if dst_name == "LeftShoulder":
            return Matrix.Rotation(math.radians(3.5), 3, "Y")
        if dst_name == "RightShoulder":
            return Matrix.Rotation(math.radians(-3.5), 3, "Y")
        if dst_name == "LeftArm":
            return (
                Matrix.Rotation(math.radians(-3.0), 3, "X")
                @ Matrix.Rotation(math.radians(80.5 + 1.0 * breath), 3, "Y")
            )
        if dst_name == "RightArm":
            return (
                Matrix.Rotation(math.radians(-3.0), 3, "X")
                @ Matrix.Rotation(math.radians(-80.5 - 1.0 * breath), 3, "Y")
            )
        if dst_name == "LeftForearm":
            return (
                Matrix.Rotation(math.radians(-10.0), 3, "X")
                @ Matrix.Rotation(math.radians(86.0 + 0.8 * breath), 3, "Y")
            )
        if dst_name == "RightForearm":
            return (
                Matrix.Rotation(math.radians(-10.0), 3, "X")
                @ Matrix.Rotation(math.radians(-86.0 - 0.8 * breath), 3, "Y")
            )
        if dst_name == "LeftFoot":
            return Matrix.Rotation(math.radians(5.0), 3, "Z")
        if dst_name == "RightFoot":
            return Matrix.Rotation(math.radians(-5.0), 3, "Z")
        return Matrix.Identity(3)

    retargeted_count = 0
    for out_name in names:
        if out_name == "idle":
            dst_action = bpy.data.actions.new(out_name)
            rig.animation_data.action = dst_action
            prev_quats = {}
            num_samples = 16
            for i in range(num_samples):
                phase = i / (num_samples - 1)
                dst_frame = 1.0 + i * 2.0
                dst_world_rot = {}
                for _, dst_name in UAL_RETARGET_ORDER:
                    dst_pb = rig.pose.bones.get(dst_name)
                    if dst_pb is None or dst_name not in dst_rest:
                        continue
                    r_delta = _relaxed_idle_world_delta(dst_name, phase)
                    t_target_world = (r_delta @ dst_rest[dst_name]).normalized()
                    dst_world_rot[dst_name] = t_target_world

                    parent_bone = rig.data.bones[dst_name].parent
                    if parent_bone is not None and parent_bone.name in dst_world_rot:
                        p_pose_world = dst_world_rot[parent_bone.name]
                        p_rest_world = dst_rest[parent_bone.name]
                    else:
                        p_pose_world = Matrix.Identity(3)
                        p_rest_world = Matrix.Identity(3)

                    rest_rel = p_rest_world.inverted() @ dst_rest[dst_name]
                    pose_local_rot = (p_pose_world @ rest_rel).inverted() @ t_target_world
                    q = pose_local_rot.to_quaternion().normalized()
                    prev = prev_quats.get(dst_name)
                    if prev is not None and q.dot(prev) < 0.0:
                        q = -q
                    prev_quats[dst_name] = q.copy()
                    dst_pb.rotation_mode = "QUATERNION"
                    dst_pb.rotation_quaternion = q
                    dst_pb.keyframe_insert(
                        data_path="rotation_quaternion",
                        frame=dst_frame,
                        group=dst_name,
                    )
            for fcurve in dst_action.fcurves:
                for kp in fcurve.keyframe_points:
                    kp.interpolation = "LINEAR"
            dst_action.use_fake_user = True
            rig.animation_data.action = None
            track = rig.animation_data.nla_tracks.new()
            track.name = out_name
            strip = track.strips.new(out_name, 1, dst_action)
            strip.name = out_name
            retargeted_count += 1
            continue

        ual_name = UAL_CLIP_MAP.get(out_name)
        if not ual_name:
            raise ValueError("No UAL clip mapping for animation: " + out_name)
        src_action = _find_ual_action(imported_actions, ual_name)
        if src_action is None:
            available = sorted(a.name for a in imported_actions)
            raise ValueError(
                f"UAL clip '{ual_name}' for '{out_name}' not found. Available: {available[:12]}"
            )

        ual_arm.animation_data.action = src_action
        f_start, f_end = src_action.frame_range
        span = max(1.0, float(f_end - f_start))
        # Sample up to 24 evenly spaced frames to keep curves smooth and GLB lean.
        num_samples = max(6, min(24, int(round(span)) + 1))
        sample_frames = [
            f_start + span * (i / (num_samples - 1)) for i in range(num_samples)
        ]

        dst_action = bpy.data.actions.new(out_name)
        rig.animation_data.action = dst_action
        prev_quats = {}

        for idx, src_f in enumerate(sample_frames):
            base_f = int(math.floor(src_f))
            bpy.context.scene.frame_set(base_f, subframe=src_f - base_f)
            bpy.context.view_layer.update()
            dst_frame = 1.0 + (src_f - f_start)
            dst_world_rot = {}

            for src_name, dst_name in UAL_RETARGET_ORDER:
                src_pb = ual_arm.pose.bones.get(src_name)
                dst_pb = rig.pose.bones.get(dst_name)
                if (
                    src_pb is None
                    or dst_pb is None
                    or src_name not in src_rest
                    or dst_name not in dst_rest
                ):
                    continue
                s_pose = (ual_world_rot @ src_pb.matrix.to_3x3()).normalized()
                r_delta = s_pose @ src_rest[src_name].inverted()
                t_target_world = (r_delta @ dst_rest[dst_name]).normalized()
                dst_world_rot[dst_name] = t_target_world

                parent_bone = rig.data.bones[dst_name].parent
                if parent_bone is not None and parent_bone.name in dst_world_rot:
                    p_pose_world = dst_world_rot[parent_bone.name]
                    p_rest_world = dst_rest[parent_bone.name]
                else:
                    p_pose_world = Matrix.Identity(3)
                    p_rest_world = Matrix.Identity(3)

                rest_rel = p_rest_world.inverted() @ dst_rest[dst_name]
                pose_local_rot = (p_pose_world @ rest_rel).inverted() @ t_target_world
                q = pose_local_rot.to_quaternion().normalized()
                prev = prev_quats.get(dst_name)
                if prev is not None and q.dot(prev) < 0.0:
                    q = -q
                prev_quats[dst_name] = q.copy()
                dst_pb.rotation_mode = "QUATERNION"
                dst_pb.rotation_quaternion = q
                dst_pb.keyframe_insert(
                    data_path="rotation_quaternion",
                    frame=dst_frame,
                    group=dst_name,
                )

                if dst_name == "Hips":
                    hips_pose_world = ual_arm.matrix_world @ src_pb.matrix.translation
                    dz = hips_pose_world.z - hips_src_rest_z
                    local_t = dst_rest["Hips"].inverted() @ Vector((0.0, 0.0, dz))
                    dst_pb.location = local_t
                    dst_pb.keyframe_insert(
                        data_path="location",
                        frame=dst_frame,
                        group=dst_name,
                    )

        for fcurve in dst_action.fcurves:
            for kp in fcurve.keyframe_points:
                kp.interpolation = "LINEAR"
        dst_action.use_fake_user = True
        rig.animation_data.action = None
        track = rig.animation_data.nla_tracks.new()
        track.name = out_name
        strip = track.strips.new(out_name, 1, dst_action)
        strip.name = out_name
        retargeted_count += 1

    # Remove imported UAL staging armature, meshes, and source actions.
    ual_arm.animation_data.action = None
    for ob in imported_objs:
        if ob.name in bpy.data.objects:
            bpy.data.objects.remove(ob, do_unlink=True)
    for act in imported_actions:
        if act.name in bpy.data.actions:
            bpy.data.actions.remove(act, do_unlink=True)
    print(f"Retargeted {retargeted_count} animations from Quaternius CC0 UAL.")


def make_animations(rig, names):
    """Bake 8 natural humanoid animations starting from the relaxed standing rest pose."""
    # In Blender edit-bone space for our vertical/slightly-angled bones:
    # - Local X rotation swings legs/arms forward (+) and backward (-).
    # - Local Z rotation twists spine/chest/shoulders.
    # - Local Y rotation rolls/abducts limbs outward/upward.
    poses = {
        "idle": {
            "Spine": (0.012, 0.0, 0.008),
            "Chest": (0.016, 0.0, -0.010),
            "Head": (0.018, 0.0, 0.025),
            "LeftArm": (0.022, 0.0, 0.015),
            "RightArm": (-0.022, 0.0, -0.015),
        },
        "walk": {
            "LeftLeg": (0.42, 0.0, 0.02),
            "LeftShin": (-0.28, 0.0, 0.0),
            "RightLeg": (-0.42, 0.0, -0.02),
            "RightShin": (0.28, 0.0, 0.0),
            "LeftArm": (-0.34, 0.0, 0.03),
            "LeftForearm": (-0.18, 0.0, 0.0),
            "RightArm": (0.34, 0.0, -0.03),
            "RightForearm": (0.18, 0.0, 0.0),
            "Spine": (0.03, 0.0, 0.045),
            "Chest": (0.02, 0.0, -0.045),
            "Head": (0.015, 0.0, -0.02),
        },
        "run": {
            "LeftLeg": (0.68, 0.0, 0.04),
            "LeftShin": (-0.52, 0.0, 0.0),
            "RightLeg": (-0.68, 0.0, -0.04),
            "RightShin": (0.52, 0.0, 0.0),
            "LeftArm": (-0.58, 0.0, 0.06),
            "LeftForearm": (-0.42, 0.0, 0.0),
            "RightArm": (0.58, 0.0, -0.06),
            "RightForearm": (0.42, 0.0, 0.0),
            "Spine": (0.08, 0.0, 0.07),
            "Chest": (0.05, 0.0, -0.07),
        },
        "inspect": {
            "RightArm": (-0.62, 0.14, 0.12),
            "RightForearm": (-0.48, 0.0, 0.08),
            "Spine": (0.05, 0.0, 0.03),
            "Neck": (0.08, 0.0, 0.02),
            "Head": (0.10, 0.0, 0.03),
        },
        "wave": {
            "RightShoulder": (0.0, 0.0, -0.18),
            "RightArm": (-0.35, 0.0, -1.75),
            "RightForearm": (-0.15, 0.0, -0.55),
            "Spine": (0.02, 0.0, -0.03),
            "Head": (-0.03, 0.0, 0.06),
        },
        "water_plant": {
            "RightArm": (-0.72, 0.12, 0.08),
            "RightForearm": (-0.45, 0.18, 0.12),
            "Spine": (0.14, 0.0, 0.04),
            "Chest": (0.06, 0.0, -0.02),
            "LeftArm": (-0.18, 0.0, -0.05),
        },
        "harvest": {
            "RightArm": (-0.76, 0.14, 0.14),
            "RightForearm": (-0.48, 0.0, 0.12),
            "LeftArm": (-0.68, -0.14, -0.14),
            "LeftForearm": (-0.42, 0.0, -0.10),
            "Spine": (0.16, 0.0, 0.03),
        },
        "celebrate": {
            "RightArm": (-0.35, 0.0, -1.95),
            "LeftArm": (-0.35, 0.0, 1.95),
            "RightForearm": (-0.20, 0.0, -0.35),
            "LeftForearm": (-0.20, 0.0, 0.35),
            "Spine": (-0.06, 0.0, 0.02),
            "Chest": (0.05, 0.0, -0.02),
        },
    }
    for name in names:
        if name not in poses:
            raise ValueError("No animation definition for: " + name)
        bpy.ops.object.select_all(action="DESELECT")
        rig.select_set(True)
        bpy.context.view_layer.objects.active = rig
        bpy.ops.object.mode_set(mode="POSE")
        for pb in rig.pose.bones:
            pb.rotation_mode = "XYZ"
            pb.rotation_euler = (0.0, 0.0, 0.0)
            pb.location = (0.0, 0.0, 0.0)
        bpy.context.scene.frame_start = 1
        bpy.context.scene.frame_end = 32
        rig.animation_data_create()
        action = bpy.data.actions.new(name)
        rig.animation_data.action = action
        for frame in (1, 9, 17, 25, 32):
            phase = (frame - 1) / 31.0 * math.tau
            for bone_name, amplitudes in poses[name].items():
                pb = rig.pose.bones.get(bone_name)
                if pb is None:
                    continue
                for axis, amp in enumerate(amplitudes):
                    if name in ("wave", "celebrate", "inspect", "water_plant", "harvest"):
                        # Hold raised/forward pose while oscillating expressively.
                        wave_mod = 0.80 + 0.20 * math.sin(phase + axis * 0.45)
                        val = amp * wave_mod
                    elif bone_name in ("LeftShin", "RightShin"):
                        # Knee only bends backward during leg swing.
                        val = abs(amp) * max(0.0, math.sin(phase + (math.pi if bone_name.startswith("Right") else 0.0)))
                    else:
                        val = amp * math.sin(phase + axis * 0.35)
                    pb.rotation_euler[axis] = val
                pb.keyframe_insert(data_path="rotation_euler", frame=frame, group=bone_name)
            if name in ("idle", "walk", "run"):
                hips = rig.pose.bones.get("Hips")
                if hips:
                    amp_z = 0.008 if name == "idle" else (0.024 if name == "walk" else 0.042)
                    hips.location.z = amp_z * abs(math.sin(phase))
                    hips.keyframe_insert(data_path="location", frame=frame, group="Hips")
        for fcurve in action.fcurves:
            for kp in fcurve.keyframe_points:
                kp.interpolation = "BEZIER"
        action.use_fake_user = True
        rig.animation_data.action = None
        track = rig.animation_data.nla_tracks.new()
        track.name = name
        strip = track.strips.new(name, 1, action)
        strip.name = name
        bpy.ops.object.mode_set(mode="OBJECT")


def build_catalog(spec):
    catalog = {
        "schemaVersion": 1,
        "style": spec["style"],
        "bodyTypes": spec["bodyTypes"],
        "skinTones": spec["skinTones"],
        "palette": spec["palette"],
        "slots": ["hair", "top", "bottom", "shoes", "accessory", "chestBadge", "shirtPrint"],
        "bones": spec["rig"]["bones"],
        "mounts": {
            "chestBadge": "chest_badge_mount",
            "shirtPrint": "shirt_print_mount",
            "bone": "Chest",
        },
        "animations": spec["animations"],
        "items": spec["items"],
        "packs": spec["packs"],
    }
    CATALOG_PATH.parent.mkdir(parents=True, exist_ok=True)
    CATALOG_PATH.write_text(json.dumps(catalog, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")


def main():
    spec = json.loads(SPEC_PATH.read_text(encoding="utf-8"))
    GLB_PATH.parent.mkdir(parents=True, exist_ok=True)
    clear_scene()
    rig = make_rig()

    SKIN = ("Skin_Default", (0.76, 0.55, 0.40))
    FACE_INK = ("Face_Ink", (0.12, 0.085, 0.07))
    PRIMARY = (0.48, 0.57, 0.45)
    TRIM = (0.93, 0.91, 0.87)
    INK = (0.16, 0.12, 0.10)

    # Import all verified CC0 Quaternius source characters once into temporary staging objects.
    sources = {
        "m_casual": _import_quaternius_parts("quaternius_male_casual.glb"),
        "m_casual2": _import_quaternius_parts("quaternius_male_casual2.glb"),
        "m_farmer": _import_quaternius_parts("quaternius_male_farmer.glb"),
        "m_beach": _import_quaternius_parts("quaternius_male_beach.glb"),
        "m_worker": _import_quaternius_parts("quaternius_male_worker.glb"),
        "m_punk": _import_quaternius_parts("quaternius_male_punk.glb"),
        "m_suit": _import_quaternius_parts("quaternius_male_suit.glb"),
        "m_adv": _import_quaternius_parts("quaternius_male_adventurer.glb"),
        "f_casual": _import_quaternius_parts("quaternius_female_casual.glb"),
        "f_suit": _import_quaternius_parts("quaternius_female_suit.glb"),
    }

    if not sources["m_casual"] or not sources["f_casual"]:
        raise RuntimeError(f"Missing required Quaternius CC0 sources in {CC0_DIR}")

    exported = []

    # 1. Body heads (male & female) with real face geometry, eyes, and eyebrows.
    exported.append(
        _clone_filtered_mesh(
            sources["m_casual"]["head"],
            "body_male",
            {"Skin": SKIN, "Eyebrows": FACE_INK, "Eye": FACE_INK},
            rig,
            default=True,
            item_id="body_male",
            fallback_bone="Head",
        )
    )
    exported.append(
        _clone_filtered_mesh(
            sources["f_casual"]["head"],
            "body_female",
            {"Skin": SKIN, "Hair_Brown": FACE_INK, "Brown": FACE_INK},
            rig,
            default=True,
            item_id="body_female",
            fallback_bone="Head",
        )
    )

    # 2. Build every item defined in wardrobe_spec.json from real Quaternius CC0 meshes.
    items_by_id = {item["id"]: item for item in spec["items"]}

    def build_from_source(item_id, src_key, part_key, mat_map, decimate=0.50, transform_fn=None, fb="Chest"):
        item = items_by_id[item_id]
        obj = _clone_filtered_mesh(
            sources[src_key][part_key],
            item["meshName"],
            mat_map,
            rig,
            default=bool(item.get("default", False)),
            slot=item["slot"],
            item_id=item_id,
            decimate_ratio=decimate,
            transform_fn=transform_fn,
            fallback_bone=fb,
        )
        exported.append(obj)

    # --- HAIR & HEADWEAR ---
    build_from_source(
        "hair_short_messy",
        "m_casual",
        "head",
        {"Hair": ("Wardrobe_hair_short_messy", PRIMARY)},
        decimate=0.45,
        fb="Head",
    )
    build_from_source(
        "hair_bob",
        "f_casual",
        "head",
        {"Hair_Blond": ("Wardrobe_hair_bob", PRIMARY)},
        decimate=0.38,
        fb="Head",
    )
    build_from_source(
        "hair_bun",
        "f_suit",
        "head",
        {"Hair_Blond": ("Wardrobe_hair_bun", PRIMARY)},
        decimate=0.45,
        fb="Head",
    )
    build_from_source(
        "hair_curls",
        "m_beach",
        "head",
        {"Hair": ("Wardrobe_hair_curls", PRIMARY)},
        decimate=0.42,
        fb="Head",
    )
    def _add_under_hat_hair(parts, hair_mat):
        """Sculpt tousled bangs, temple locks, and nape hair peeking under hats."""
        # Full nape & back hair framing the lower skull.
        _add_uv_sphere(
            parts,
            (0.0, -0.016, 1.696),
            (0.104, 0.100, 0.072),
            hair_mat,
            segs=14,
            rings=10,
        )
        # Left & right temple / ear-framing locks.
        for side in (-1, 1):
            _add_uv_sphere(
                parts,
                (side * 0.095, -0.076, 1.716),
                (0.030, 0.044, 0.040),
                hair_mat,
                segs=10,
                rings=8,
                rot=(0.0, side * math.radians(14), 0.0),
            )
            _add_uv_sphere(
                parts,
                (side * 0.090, -0.042, 1.678),
                (0.028, 0.042, 0.044),
                hair_mat,
                segs=10,
                rings=8,
            )
        # Soft comic front hair locks peeking just below the cuff/rim (well above brows).
        _add_uv_sphere(
            parts,
            (-0.052, -0.140, 1.742),
            (0.036, 0.022, 0.017),
            hair_mat,
            segs=10,
            rings=6,
            rot=(0.0, math.radians(-12), math.radians(16)),
        )
        _add_uv_sphere(
            parts,
            (0.014, -0.146, 1.745),
            (0.044, 0.022, 0.016),
            hair_mat,
            segs=10,
            rings=6,
            rot=(0.0, math.radians(8), math.radians(-8)),
        )
        _add_uv_sphere(
            parts,
            (0.064, -0.136, 1.739),
            (0.032, 0.022, 0.017),
            hair_mat,
            segs=10,
            rings=6,
            rot=(0.0, math.radians(14), math.radians(-18)),
        )

    # Sculpt a cozy ribbed knit beanie with folded cuff and hair peeking out.
    def build_beanie():
        body_mat = get_material("Wardrobe_hat_beanie", PRIMARY)
        cuff_mat = get_material("Trim_hat_beanie", TRIM)
        hair_mat = get_material("Hair_Under_hat_beanie", INK)
        parts = []
        _add_uv_sphere(
            parts,
            (0.0, -0.036, 1.794),
            (0.114, 0.124, 0.106),
            body_mat,
            segs=18,
            rings=12,
            rot=(math.radians(-10), 0.0, 0.0),
        )
        _add_torus(
            parts,
            (0.0, -0.044, 1.756),
            0.106,
            0.024,
            (1.02, 1.12, 1.24),
            cuff_mat,
            rot=(math.radians(-10), 0.0, 0.0),
            major_segs=18,
            minor_segs=10,
        )
        _add_uv_sphere(
            parts,
            (0.0, -0.016, 1.890),
            (0.028, 0.028, 0.018),
            body_mat,
            segs=12,
            rings=8,
        )
        _add_under_hat_hair(parts, hair_mat)
        return parts

    beanie_item = items_by_id["hat_beanie"]
    exported.append(
        _make_primitive_mesh(
            build_beanie,
            beanie_item["meshName"],
            rig,
            "Head",
            default=bool(beanie_item.get("default", False)),
            slot=beanie_item["slot"],
            item_id="hat_beanie",
        )
    )

    # Sculpt a sleek comic baseball cap with curved front visor and hair peeking out.
    def build_cap():
        crown_mat = get_material("Wardrobe_hat_cap", PRIMARY)
        visor_mat = get_material("Trim_hat_cap", TRIM)
        hair_mat = get_material("Hair_Under_hat_cap", INK)
        parts = []
        _add_uv_sphere(
            parts,
            (0.0, -0.046, 1.772),
            (0.110, 0.120, 0.090),
            crown_mat,
            segs=18,
            rings=12,
        )
        _add_uv_sphere(
            parts,
            (0.0, -0.148, 1.750),
            (0.096, 0.072, 0.014),
            visor_mat,
            segs=16,
            rings=8,
            rot=(math.radians(-10), 0.0, 0.0),
        )
        _add_uv_sphere(
            parts,
            (0.0, -0.046, 1.862),
            (0.016, 0.016, 0.010),
            visor_mat,
            segs=10,
            rings=6,
        )
        _add_under_hat_hair(parts, hair_mat)
        return parts

    cap_item = items_by_id["hat_cap"]
    exported.append(
        _make_primitive_mesh(
            build_cap,
            cap_item["meshName"],
            rig,
            "Head",
            default=bool(cap_item.get("default", False)),
            slot=cap_item["slot"],
            item_id="hat_cap",
        )
    )

    # --- TOPS (full Quaternius Body: shirt/jacket/apron + real human arms & hands) ---
    build_from_source(
        "top_tshirt",
        "m_casual2",
        "body",
        {"LightBrown": ("Wardrobe_top_tshirt", PRIMARY), "Skin": SKIN},
        decimate=0.42,
    )
    build_from_source(
        "top_hoodie",
        "m_casual",
        "body",
        {"Purple": ("Wardrobe_top_hoodie", PRIMARY), "Skin": SKIN},
        decimate=0.42,
    )
    build_from_source(
        "top_open_jacket",
        "m_suit",
        "body",
        {
            "Suit": ("Wardrobe_top_open_jacket", PRIMARY),
            "White": ("Trim_top_open_jacket", TRIM),
            # Blend tie polygons into the cream undershirt for a casual comic jacket.
            "Tie": ("Trim_top_open_jacket", TRIM),
            "Skin": SKIN,
        },
        decimate=0.42,
    )
    build_from_source(
        "top_flannel",
        "m_adv",
        "body",
        {
            "Green": ("Wardrobe_top_flannel", PRIMARY),
            "LightGreen": ("Trim_top_flannel", TRIM),
            "Skin": SKIN,
        },
        decimate=0.42,
    )

    def _flatten_hood_to_crewneck(co):
        """Flatten the back hoodie bump so top_longsleeve reads as a crewneck."""
        if co.y > 0.035 and co.z > 1.38 and abs(co.x) < 0.16:
            return Vector((
                co.x * 0.94,
                0.035 + (co.y - 0.035) * 0.22,
                min(co.z, 1.485),
            ))
        return co

    build_from_source(
        "top_longsleeve",
        "m_casual",
        "body",
        {"Purple": ("Wardrobe_top_longsleeve", PRIMARY), "Skin": SKIN},
        decimate=0.42,
        transform_fn=_flatten_hood_to_crewneck,
    )
    build_from_source(
        "top_botanist_apron",
        "m_farmer",
        "body",
        {
            "LightBlue": ("Wardrobe_top_botanist_apron", PRIMARY),
            "Brown": ("Trim_top_botanist_apron", TRIM),
            "Beige": ("Ink_top_botanist_apron", INK),
            "Skin": SKIN,
        },
        decimate=0.42,
    )
    build_from_source(
        "top_master_grower_hoodie",
        "m_casual",
        "body",
        {"Purple": ("Wardrobe_top_master_grower_hoodie", PRIMARY), "Skin": SKIN},
        decimate=0.42,
    )
    build_from_source(
        "top_hydro_shirt",
        "m_worker",
        "body",
        {
            "Worker_Vest": ("Wardrobe_top_hydro_shirt", PRIMARY),
            "Worker_Yellow": ("Trim_top_hydro_shirt", TRIM),
            "LightBrown": ("Ink_top_hydro_shirt", INK),
            "Skin": SKIN,
        },
        decimate=0.42,
    )
    build_from_source(
        "top_urban_lab",
        "m_punk",
        "body",
        {
            "Black": ("Wardrobe_top_urban_lab", PRIMARY),
            "White": ("Trim_top_urban_lab", TRIM),
            "Skin": SKIN,
        },
        decimate=0.42,
    )
    build_from_source(
        "top_artisan_gardener",
        "m_farmer",
        "body",
        {
            "LightBlue": ("Wardrobe_top_artisan_gardener", PRIMARY),
            "Brown": ("Trim_top_artisan_gardener", TRIM),
            "Beige": ("Ink_top_artisan_gardener", INK),
            "Skin": SKIN,
        },
        decimate=0.42,
    )

    # --- BOTTOMS ---
    build_from_source(
        "bottom_jeans",
        "m_casual2",
        "legs",
        {"LightBlue": ("Wardrobe_bottom_jeans", PRIMARY)},
        decimate=0.65,
        fb="LeftLeg",
    )
    build_from_source(
        "bottom_cargo",
        "m_worker",
        "legs",
        {"Brown": ("Wardrobe_bottom_cargo", PRIMARY), "Brown2": ("Trim_bottom_cargo", TRIM)},
        decimate=0.65,
        fb="LeftLeg",
    )
    build_from_source(
        "bottom_shorts",
        "m_beach",
        "legs",
        {"Red_Dark": ("Wardrobe_bottom_shorts", PRIMARY), "White": ("Trim_bottom_shorts", TRIM), "Skin": SKIN},
        decimate=0.65,
        fb="LeftLeg",
    )
    build_from_source(
        "bottom_joggers",
        "m_punk",
        "legs",
        {"LightBlue": ("Wardrobe_bottom_joggers", PRIMARY), "Skin": SKIN},
        decimate=0.65,
        fb="LeftLeg",
    )
    build_from_source(
        "bottom_urban_cargo",
        "m_adv",
        "legs",
        {"Brown": ("Wardrobe_bottom_urban_cargo", PRIMARY), "Brown2": ("Trim_bottom_urban_cargo", TRIM)},
        decimate=0.65,
        fb="LeftLeg",
    )
    build_from_source(
        "bottom_artisan_canvas",
        "m_farmer",
        "legs",
        {"LightBlue": ("Wardrobe_bottom_artisan_canvas", PRIMARY)},
        decimate=0.65,
        fb="LeftLeg",
    )

    # --- SHOES ---
    build_from_source(
        "shoes_sneakers",
        "m_casual",
        "feet",
        {"Purple": ("Wardrobe_shoes_sneakers", PRIMARY), "White": ("Trim_shoes_sneakers", TRIM)},
        decimate=0.75,
        fb="LeftFoot",
    )
    build_from_source(
        "shoes_boots",
        "m_farmer",
        "feet",
        {"Brown": ("Wardrobe_shoes_boots", PRIMARY), "Brown2": ("Trim_shoes_boots", TRIM)},
        decimate=0.75,
        fb="LeftFoot",
    )
    build_from_source(
        "shoes_canvas",
        "m_casual2",
        "feet",
        {"Red_Dark": ("Wardrobe_shoes_canvas", PRIMARY), "White": ("Trim_shoes_canvas", TRIM)},
        decimate=0.75,
        fb="LeftFoot",
    )
    build_from_source(
        "shoes_urban_sneakers",
        "m_punk",
        "feet",
        {"Black": ("Wardrobe_shoes_urban_sneakers", PRIMARY), "Skin": SKIN},
        decimate=0.75,
        fb="LeftFoot",
    )
    build_from_source(
        "shoes_artisan_boots",
        "m_worker",
        "feet",
        {"Black": ("Wardrobe_shoes_artisan_boots", PRIMARY), "Grey": ("Trim_shoes_artisan_boots", TRIM)},
        decimate=0.75,
        fb="LeftFoot",
    )

    # --- ACCESSORIES ---
    if "backpack" in sources["m_adv"]:
        bp_src = sources["m_adv"]["backpack"]
        bp_pts = [v.co for v in bp_src.data.vertices]
        bp_min_x, bp_max_x = min(p.x for p in bp_pts), max(p.x for p in bp_pts)
        bp_min_y, bp_max_y = min(p.y for p in bp_pts), max(p.y for p in bp_pts)
        bp_min_z, bp_max_z = min(p.z for p in bp_pts), max(p.z for p in bp_pts)
        bp_cx = (bp_min_x + bp_max_x) * 0.5
        bp_cy = (bp_min_y + bp_max_y) * 0.5
        bp_cz = (bp_min_z + bp_max_z) * 0.5
        bp_h = max(1e-4, bp_max_z - bp_min_z)
        bp_scale = 0.38 / bp_h

        def fit_backpack(co, sx=1.0, sy=1.0, sz=1.0, dx=0.0, dy=0.14, dz=1.32):
            return Vector((
                (co.x - bp_cx) * bp_scale * sx + dx,
                (co.y - bp_cy) * bp_scale * sy + dy,
                (co.z - bp_cz) * bp_scale * sz + dz,
            ))

        for aid in ("acc_backpack", "accessory_urban_pack"):
            build_from_source(
                aid,
                "m_adv",
                "backpack",
                {
                    "Green": ("Wardrobe_" + aid, PRIMARY),
                    "LightGreen": ("Trim_" + aid, TRIM),
                    "Brown": ("Ink_" + aid, INK),
                    "Gold": ("Trim_" + aid, TRIM),
                },
                decimate=0.35,
                transform_fn=fit_backpack,
                fb="Chest",
            )

    # Sculpt a cozy crossbody messenger satchel hanging cleanly at the right hip.
    def build_satchel():
        body_mat = get_material("Wardrobe_accessory_artisan_satchel", PRIMARY)
        flap_mat = get_material("Trim_accessory_artisan_satchel", TRIM)
        strap_mat = get_material("Ink_accessory_artisan_satchel", INK)
        parts = []
        # Satchel body & front flap at right hip.
        _add_box(parts, (-0.215, -0.015, 0.945), (0.085, 0.210, 0.205), body_mat, rot=(0.0, math.radians(-6), 0.0))
        _add_box(parts, (-0.252, -0.015, 0.985), (0.024, 0.214, 0.115), flap_mat, rot=(0.0, math.radians(-6), 0.0))
        _add_box(parts, (-0.264, -0.015, 0.935), (0.016, 0.044, 0.028), strap_mat)
        # Front crossbody strap rising from hip to left shoulder.
        _add_box(
            parts,
            (-0.025, -0.142, 1.255),
            (0.032, 0.016, 0.56),
            strap_mat,
            rot=(math.radians(-6), math.radians(-30), 0.0),
        )
        # Back crossbody strap completing the loop.
        _add_box(
            parts,
            (-0.025, 0.095, 1.255),
            (0.032, 0.016, 0.56),
            strap_mat,
            rot=(math.radians(6), math.radians(-30), 0.0),
        )
        return parts

    satchel_item = items_by_id["accessory_artisan_satchel"]
    exported.append(
        _make_primitive_mesh(
            build_satchel,
            satchel_item["meshName"],
            rig,
            "Chest",
            default=bool(satchel_item.get("default", False)),
            slot=satchel_item["slot"],
            item_id="accessory_artisan_satchel",
        )
    )

    # Glasses positioned accurately on Quaternius face eyes (X: ±0.042, Y: -0.165, Z: 1.696).
    def build_glasses():
        m = get_material("Ink_acc_glasses", INK)
        parts = []
        for side in (-1, 1):
            _add_box(parts, (side * 0.040, -0.168, 1.696), (0.056, 0.012, 0.032), m)
        _add_box(parts, (0.0, -0.168, 1.700), (0.026, 0.010, 0.008), m)
        return parts

    g_item = items_by_id["acc_glasses"]
    exported.append(
        _make_primitive_mesh(
            build_glasses,
            g_item["meshName"],
            rig,
            "Head",
            default=False,
            slot="accessory",
            item_id="acc_glasses",
        )
    )

    # Chest badge & shirt print mounts on Quaternius front chest (Y ≈ -0.145, Z ≈ 1.36).
    for mid, loc, radius in (
        ("chest_badge_mount", (0.068, -0.150, 1.38), 0.032),
        ("badge_indoor_basics", (0.068, -0.150, 1.38), 0.034),
        ("badge_hydro_mastery", (0.068, -0.150, 1.38), 0.034),
        ("shirt_print_mount", (0.0, -0.152, 1.31), 0.055),
        ("print_leaf", (0.0, -0.152, 1.31), 0.058),
    ):
        item = items_by_id[mid]
        mat = get_material("Wardrobe_" + mid, PRIMARY)
        exported.append(
            _make_primitive_mesh(
                lambda loc=loc, radius=radius, mat=mat: (
                    (parts := []),
                    _add_cyl(parts, loc, radius, 0.010, mat, rot=(math.pi / 2, 0, 0), verts=10),
                )[0],
                item["meshName"],
                rig,
                "Chest",
                default=False,
                slot=item["slot"],
                item_id=mid,
            )
        )

    # Remove all temporary staging Quaternius source meshes before export.
    exported_set = set(exported)
    for src_parts in sources.values():
        for ob in src_parts.values():
            if ob not in exported_set and ob.name in bpy.data.objects:
                bpy.data.objects.remove(ob, do_unlink=True)

    if UAL_GLTF_PATH.is_file():
        retarget_ual_animations(rig, spec["animations"])
    else:
        make_animations(rig, spec["animations"])

    bpy.ops.object.select_all(action="DESELECT")
    rig.select_set(True)
    for ob in exported:
        ob.select_set(True)
    bpy.context.view_layer.objects.active = rig
    bpy.ops.export_scene.gltf(
        filepath=str(GLB_PATH),
        export_format="GLB",
        use_selection=True,
        export_animations=True,
        export_skins=True,
        export_morph=False,
        export_materials="EXPORT",
        export_extras=True,
        export_apply=True,
        export_yup=True,
        export_nla_strips=True,
        export_nla_strips_merged_animation_name="GrowCrafter",
    )
    build_catalog(spec)
    print("Built", GLB_PATH, "and", CATALOG_PATH, f"({len(exported)} meshes)")


if __name__ == "__main__":
    main()
