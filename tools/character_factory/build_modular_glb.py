#!/usr/bin/env python3
"""Build a self-contained, cozy-comic modular humanoid GLB with Blender 4.x."""
import json, math, os, sys
from pathlib import Path
import bpy
from mathutils import Vector

ROOT = Path(__file__).resolve().parents[2]
SPEC_PATH = ROOT / "tools/character_factory/wardrobe_spec.json"
GLB_PATH = ROOT / "game_assets/runtime/characters/modular_humanoid_v1.glb"
CATALOG_PATH = ROOT / "game_assets/runtime/data/character_wardrobe_catalog.json"

def clear_scene():
    bpy.ops.object.select_all(action="SELECT")
    bpy.ops.object.delete(use_global=False)
    for datablocks in (bpy.data.meshes, bpy.data.curves, bpy.data.materials, bpy.data.actions, bpy.data.armatures):
        for block in list(datablocks):
            if block.users == 0:
                datablocks.remove(block)

def material(name, color):
    mat = bpy.data.materials.new(name)
    mat.diffuse_color = (*color, 1.0)
    mat.use_nodes = True
    bs = mat.node_tree.nodes.get("Principled BSDF")
    bs.inputs["Base Color"].default_value = (*color, 1.0)
    bs.inputs["Roughness"].default_value = 1.0
    bs.inputs["Metallic"].default_value = 0.0
    return mat

def make_rig(spec):
    data = bpy.data.armatures.new("GrowCrafter_Humanoid_Rig")
    rig = bpy.data.objects.new("GrowCrafter_Humanoid_Rig", data)
    bpy.context.collection.objects.link(rig)
    bpy.context.view_layer.objects.active = rig
    rig.select_set(True)
    bpy.ops.object.mode_set(mode="EDIT")
    bones = {}
    definitions = {
      "Root":((0,0,0),(0,0,.12),None),
      "Hips":((0,0,.88),(0,0,1.08),"Root"),
      "Spine":((0,0,1.08),(0,0,1.34),"Hips"),
      "Chest":((0,0,1.34),(0,0,1.58),"Spine"),
      "Neck":((0,0,1.58),(0,0,1.68),"Chest"),
      "Head":((0,0,1.68),(0,0,2.02),"Neck"),
      "LeftShoulder":((-.18,0,1.53),(-.32,0,1.48),"Chest"),
      "LeftArm":((-.32,0,1.48),(-.40,0,1.22),"LeftShoulder"),
      "LeftForearm":((-.40,0,1.22),(-.43,0,.99),"LeftArm"),
      "RightShoulder":((.18,0,1.53),(.32,0,1.48),"Chest"),
      "RightArm":((.32,0,1.48),(.40,0,1.22),"RightShoulder"),
      "RightForearm":((.40,0,1.22),(.43,0,.99),"RightArm"),
      "LeftLeg":((-.12,0,.91),(-.14,0,.38),"Hips"),
      "LeftFoot":((-.14,0,.38),(-.14,-.20,.12),"LeftLeg"),
      "RightLeg":((.12,0,.91),(.14,0,.38),"Hips"),
      "RightFoot":((.14,0,.38),(.14,-.20,.12),"RightLeg")
    }
    for name,(head,tail,parent) in definitions.items():
        bone=data.edit_bones.new(name); bone.head=head; bone.tail=tail
        if parent: bone.parent=data.edit_bones[parent]
        bones[name]=bone
    bpy.ops.object.mode_set(mode="OBJECT")
    rig.select_set(False)
    return rig

def add_sphere(parts, loc, scale, mat, segments=16, rings=12):
    bpy.ops.mesh.primitive_ico_sphere_add(subdivisions=2, radius=1, location=loc)
    ob=bpy.context.object; ob.name="part"; ob.scale=scale
    bpy.ops.object.transform_apply(location=False, rotation=False, scale=True)
    ob.data.materials.append(mat); parts.append(ob)

def add_cube(parts, loc, scale, mat, bevel=.07):
    bpy.ops.mesh.primitive_cube_add(size=1, location=loc)
    ob=bpy.context.object; ob.name="part"; ob.dimensions=scale
    bpy.ops.object.transform_apply(location=False, rotation=False, scale=True)
    if bevel:
        safe_bevel=min(bevel,min(scale)*0.20)
        mod=ob.modifiers.new("Soft rounded comic edges","BEVEL"); mod.width=safe_bevel; mod.segments=3
        ob.modifiers.new("Weighted corner normals","WEIGHTED_NORMAL")
        bpy.context.view_layer.objects.active=ob; bpy.ops.object.modifier_apply(modifier=mod.name)
        bpy.ops.object.mode_set(mode="EDIT")
        bpy.ops.mesh.select_all(action="SELECT")
        bpy.ops.mesh.dissolve_degenerate(threshold=1e-7)
        bpy.ops.object.mode_set(mode="OBJECT")
        ob.data.validate(verbose=True,clean_customdata=True)
    ob.data.materials.append(mat); parts.append(ob)

def add_cylinder(parts, loc, radius, depth, mat, rotation=(0,0,0)):
    bpy.ops.mesh.primitive_cylinder_add(vertices=16, radius=radius, depth=depth, location=loc, rotation=rotation)
    ob=bpy.context.object; ob.name="part"; ob.data.materials.append(mat); parts.append(ob)

def join_parts(parts, name, rig, bone_name, default=False, slot=None, item_id=None):
    if not parts: return None
    ob=parts[0]
    if len(parts)>1:
        bpy.ops.object.select_all(action="DESELECT")
        for part in parts: part.select_set(True)
        bpy.context.view_layer.objects.active=ob
        bpy.ops.object.join()
    ob.name=name; ob.data.name=name
    # Weld coincident vertices after joining component meshes.
    bpy.context.view_layer.objects.active=ob
    ob.select_set(True)
    bpy.ops.object.mode_set(mode="EDIT")
    bpy.ops.mesh.select_all(action="SELECT")
    bpy.ops.mesh.remove_doubles(threshold=1e-5)
    bpy.ops.mesh.normals_make_consistent(inside=False)
    bpy.ops.object.mode_set(mode="OBJECT")
    ob.data.validate(verbose=True,clean_customdata=True)
    # Smoothly blend each vertex across the nearest deform-bone segments.
    # This avoids hard Z-band assignments and keeps joints from shearing.
    deform_bones=[b for b in rig.data.bones if b.use_deform and b.name!="Root"]
    groups={b.name:ob.vertex_groups.new(name=b.name) for b in deform_bones}
    sigma=.30
    for vertex in ob.data.vertices:
        point=ob.matrix_world @ vertex.co
        influences=[]
        for bone in deform_bones:
            start=bone.head_local
            end=bone.tail_local
            segment=end-start
            length_squared=segment.length_squared
            if length_squared>1e-12:
                factor=max(0.0,min(1.0,(point-start).dot(segment)/length_squared))
                nearest=start+segment*factor
            else:
                nearest=start
            distance=(point-nearest).length
            weight=math.exp(-(distance*distance)/(2.0*sigma*sigma))
            influences.append((weight,bone.name))
        influences.sort(reverse=True)
        strongest=influences[:4]
        total=sum(weight for weight,_ in strongest)
        if total<=1e-12:
            continue
        for weight,group_name in strongest:
            normalized=weight/total
            if normalized>=.015:
                groups[group_name].add([vertex.index],normalized,"REPLACE")
    mod=ob.modifiers.new("Humanoid skin weights","ARMATURE"); mod.object=rig
    ob.parent=rig
    ob["default"]=bool(default)
    if slot: ob["wardrobeSlot"]=slot
    if item_id: ob["wardrobeItemId"]=item_id
    return ob

def create_body(rig, body_id, skin):
    parts=[]
    female=body_id=="body_female"
    torso_width=.29 if female else .32
    hip_width=.32 if female else .27
    add_sphere(parts,(0,0,1.43),(torso_width,.19,.38),skin)
    add_sphere(parts,(0,0,.94),(hip_width,.18,.18),skin)
    # Slightly oversized head and readable comic silhouette at game-camera scale.
    add_sphere(parts,(0,0,1.79),(.235,.205,.265),skin)
    add_cylinder(parts,(0,0,1.60),.105,.18,skin)
    # Softly shaped arms and legs, separate geometry but one replaceable body mesh.
    for side in (-1,1):
        add_sphere(parts,(side*.37,0,1.43),(.115,.13,.25),skin)
        add_sphere(parts,(side*.41,-.005,1.16),(.09,.105,.23),skin)
        add_sphere(parts,(side*.135,0,.72),(.125,.15,.37),skin)
        add_sphere(parts,(side*.14,-.035,.25),(.13,.22,.12),skin)
    # Face details are integrated into body mesh; eye/brow material remains comic-dark.
    dark=material("Face_Ink",(0.12,0.085,0.07))
    for side in (-1,1):
        add_sphere(parts,(side*.078,-.181,1.81),(.025,.018,.035),dark,12,8)
        add_cube(parts,(side*.078,-.179,1.865),(.075,.018,.018),dark,.008)
    join_parts(parts,body_id,rig,"Chest",True, None, body_id)

def create_item(rig, item):
    name=item["meshName"]; iid=item["id"]; slot=item["slot"]
    skin_mat=material("Wardrobe_"+iid,(.48,.57,.45))
    ink=material("Ink_"+iid,(.16,.12,.10))
    parts=[]
    bone="Chest"
    if slot=="hair":
        bone="Head"
        if iid in ("hair_short_messy","hair_bob","hair_curls"):
            add_sphere(parts,(0,0,1.965),(.225,.205,.15),skin_mat)
            if iid=="hair_curls":
                for i in range(9):
                    a=i*math.tau/9; add_sphere(parts,(math.cos(a)*.19,math.sin(a)*.14,1.91),(.085,.085,.09),skin_mat)
            if iid=="hair_bob":
                for x in (-.18,.18): add_sphere(parts,(x,0,1.80),(.07,.17,.19),skin_mat)
        elif iid=="hair_bun":
            add_sphere(parts,(0,0,1.97),(.22,.20,.13),skin_mat); add_sphere(parts,(0,.11,2.10),(.10,.10,.10),skin_mat)
        else:
            add_sphere(parts,(0,0,2.00),(.235,.21,.10),skin_mat)
            if "beanie" in iid: add_cylinder(parts,(0,0,2.04),.19,.16,skin_mat)
            else: add_cube(parts,(0,-.17,1.98),(.32,.23,.035),skin_mat,.06)
    elif slot=="top":
        add_sphere(parts,(0,0,1.43),(.335,.205,.38),skin_mat)
        for side in (-1,1): add_sphere(parts,(side*.34,0,1.43),(.13,.15,.23),skin_mat)
        if "hoodie" in iid:
            add_sphere(parts,(0,.12,1.68),(.19,.12,.20),skin_mat)
        if "jacket" in iid or "flannel" in iid:
            add_cube(parts,(0,-.205,1.43),(.035,.025,.40),ink,.01)
        if "apron" in iid:
            add_cube(parts,(0,-.22,1.30),(.30,.035,.43),skin_mat,.035)
        if "hydro" in iid or "lab" in iid:
            add_cube(parts,(0,-.22,1.45),(.16,.025,.16),ink,.015)
    elif slot=="bottom":
        for side in (-1,1):
            height=.28 if "shorts" in iid else .70
            add_sphere(parts,(side*.14,0,.80-height*.28),(.145,.17,height*.62),skin_mat)
    elif slot=="shoes":
        for side in (-1,1):
            add_sphere(parts,(side*.14,-.08,.16),(.15,.26,.12),skin_mat)
            if "boots" in iid: add_cylinder(parts,(side*.14,0,.28),.105,.22,skin_mat)
    elif slot=="accessory":
        bone="Chest" if "backpack" in iid or "pack" in iid or "satchel" in iid else "Head"
        if "glasses" in iid:
            for side in (-1,1): add_cube(parts,(side*.075,-.204,1.81),(.13,.025,.075),ink,.025)
        else:
            add_cube(parts,(0,.22,1.34),(.30,.14,.40),skin_mat,.08)
            add_sphere(parts,(.21,.04,1.12),(.08,.08,.20),skin_mat)
    elif slot=="chestBadge":
        add_cylinder(parts,(.22,-.23,1.51),.065,.025,skin_mat,(math.pi/2,0,0))
    elif slot=="shirtPrint":
        add_sphere(parts,(0,-.215,1.43),(.09,.025,.13),skin_mat)
    return join_parts(parts,name,rig,bone,bool(item.get("default",False)),slot,iid)

def import_optional_cc0_sources(rig):
    """Import, scale-normalize, material-normalize and rig optional CC0 GLBs."""
    source_dir = ROOT / "tools/character_factory/cc0_sources"
    if not source_dir.is_dir():
        print("No optional CC0 source directory; using procedural cozy-comic assets.")
        return
    for source in sorted(source_dir.glob("*.glb")):
        before = set(bpy.context.scene.objects)
        try:
            bpy.ops.import_scene.gltf(filepath=str(source))
            imported = [obj for obj in bpy.context.scene.objects if obj not in before]
            meshes = [obj for obj in imported if obj.type == "MESH"]
            if not meshes:
                raise RuntimeError("GLB contains no mesh objects")
            world_matrices = {obj: obj.matrix_world.copy() for obj in meshes}
            world_points = [
                world_matrices[obj] @ vertex.co
                for obj in meshes for vertex in obj.data.vertices
            ]
            min_x=min(point.x for point in world_points)
            max_x=max(point.x for point in world_points)
            min_y=min(point.y for point in world_points)
            max_y=max(point.y for point in world_points)
            min_z=min(point.z for point in world_points)
            max_z=max(point.z for point in world_points)
            height=max_z-min_z
            if height <= 1e-5:
                raise RuntimeError("source mesh has zero height")
            scale_factor=1.95/height
            center_x=(min_x+max_x)/2
            center_y=(min_y+max_y)/2
            for obj in meshes:
                matrix=world_matrices[obj]
                for vertex in obj.data.vertices:
                    world=matrix @ vertex.co
                    vertex.co=Vector(((world.x-center_x)*scale_factor,
                                      (world.y-center_y)*scale_factor,
                                      (world.z-min_z)*scale_factor))
                obj.parent=None
                obj.location=(0,0,0)
                obj.rotation_euler=(0,0,0)
                obj.scale=(1,1,1)
                obj.name="cc0_"+source.stem+"_"+obj.name
                obj.data.name=obj.name
                for mat in obj.data.materials:
                    if mat and mat.use_nodes:
                        shader=mat.node_tree.nodes.get("Principled BSDF")
                        if shader:
                            shader.inputs["Roughness"].default_value=1.0
                            shader.inputs["Metallic"].default_value=0.0
                lower=obj.name.lower()
                bone=("Head" if any(token in lower for token in ("head","hair","face"))
                      else "LeftArm" if "left_arm" in lower or "arm_l" in lower
                      else "RightArm" if "right_arm" in lower or "arm_r" in lower
                      else "LeftLeg" if "left_leg" in lower or "leg_l" in lower
                      else "RightLeg" if "right_leg" in lower or "leg_r" in lower
                      else "Chest")
                group=obj.vertex_groups.new(name=bone)
                if len(obj.data.vertices):
                    group.add([v.index for v in obj.data.vertices],1.0,"REPLACE")
                modifier=obj.modifiers.new("GrowCrafter CC0 rig binding","ARMATURE")
                modifier.object=rig
                obj.parent=rig
            for obj in imported:
                if obj.type=="ARMATURE":
                    bpy.data.objects.remove(obj,do_unlink=True)
            print("Imported and normalized optional CC0 source:",source.name)
        except Exception as exc:
            print("WARNING: optional CC0 source skipped:",source.name,exc)
            for obj in [item for item in bpy.context.scene.objects if item not in before]:
                bpy.data.objects.remove(obj,do_unlink=True)

def make_animations(rig, names):
    # Explicit XYZ poses give the clips readable multi-axis joint motion.
    poses={
      "idle":{"Spine":(.012,0,.008),"Chest":(.018,0,-.012),"LeftArm":(.015,0,.018),"RightArm":(-.015,0,-.018)},
      "walk":{"LeftLeg":(.08,.34,.025),"RightLeg":(-.08,-.34,-.025),"LeftArm":(-.10,-.22,.04),"RightArm":(.10,.22,-.04),"Spine":(.025,0,.015),"Chest":(.02,0,-.015)},
      "run":{"LeftLeg":(.14,.62,.06),"RightLeg":(-.14,-.62,-.06),"LeftArm":(-.18,-.42,.09),"RightArm":(.18,.42,-.09),"Spine":(.06,0,.035),"Chest":(.04,0,-.025)},
      "inspect":{"RightArm":(.10,-.48,.16),"RightForearm":(-.20,-.38,.08),"Spine":(.04,0,.035),"Neck":(.08,0,.02),"Head":(.04,0,.02)},
      "wave":{"RightArm":(.08,-1.05,.20),"RightForearm":(-.12,-.72,.12),"RightShoulder":(.04,0,.10),"Spine":(.025,0,-.02)},
      "water_plant":{"RightArm":(.20,.58,.12),"RightForearm":(-.35,.42,.16),"Spine":(.12,0,.045),"Chest":(.05,0,-.025),"LeftArm":(-.08,-.22,-.04)},
      "harvest":{"RightArm":(.24,.72,.18),"RightForearm":(-.42,.38,.12),"LeftArm":(-.12,-.32,-.08),"Spine":(.14,0,.05)},
      "celebrate":{"RightArm":(.12,-1.02,.18),"LeftArm":(-.12,1.02,-.18),"RightForearm":(-.16,-.52,.12),"LeftForearm":(.16,.52,-.12),"Spine":(-.08,0,.025),"Chest":(.05,0,-.025)}
    }
    for name in names:
        if name not in poses:
            raise ValueError("No multi-axis animation definition for: "+name)
        bpy.ops.object.select_all(action="DESELECT")
        rig.select_set(True)
        bpy.context.view_layer.objects.active=rig
        bpy.ops.object.mode_set(mode="POSE")
        for pose_bone in rig.pose.bones:
            pose_bone.rotation_mode="XYZ"
            pose_bone.rotation_euler=(0,0,0)
        bpy.context.scene.frame_start=1
        bpy.context.scene.frame_end=32
        rig.animation_data_create()
        action=bpy.data.actions.new(name)
        rig.animation_data.action=action
        for frame in (1,9,17,25,32):
            phase=(frame-1)/31*math.tau
            for bone_name,amplitudes in poses[name].items():
                pose_bone=rig.pose.bones.get(bone_name)
                if pose_bone is None:
                    continue
                axis_phase=(phase,phase+.55,phase+1.10)
                for axis,amplitude in enumerate(amplitudes):
                    if name=="idle":
                        value=amplitude*math.sin(axis_phase[axis])
                    elif name in ("wave","celebrate"):
                        value=amplitude*(.78+.22*math.sin(axis_phase[axis]))
                    else:
                        value=amplitude*math.sin(axis_phase[axis])
                    pose_bone.rotation_euler[axis]=value
                pose_bone.keyframe_insert(data_path="rotation_euler",frame=frame,group=bone_name)
            if name=="idle":
                chest=rig.pose.bones.get("Chest")
                chest.location.z=.012*math.sin(phase)
                chest.keyframe_insert(data_path="location",frame=frame,group="Chest")
        for fcurve in action.fcurves:
            for key in fcurve.keyframe_points:
                key.interpolation="BEZIER"
        action.use_fake_user=True
        rig.animation_data.action=None
        track=rig.animation_data.nla_tracks.new()
        track.name=name
        strip=track.strips.new(name,1,action)
        strip.name=name
        bpy.ops.object.mode_set(mode="OBJECT")

def build_catalog(spec):
    catalog={
      "schemaVersion":1,"style":spec["style"],"bodyTypes":spec["bodyTypes"],
      "skinTones":spec["skinTones"],"palette":spec["palette"],
      "slots":["hair","top","bottom","shoes","accessory","chestBadge","shirtPrint"],
      "bones":spec["rig"]["bones"],"mounts":{"chestBadge":"chest_badge_mount","shirtPrint":"shirt_print_mount","bone":"Chest"},
      "animations":spec["animations"],
      "items":spec["items"],"packs":spec["packs"]
    }
    CATALOG_PATH.parent.mkdir(parents=True,exist_ok=True)
    CATALOG_PATH.write_text(json.dumps(catalog,ensure_ascii=False,indent=2)+"\n",encoding="utf-8")

def main():
    spec=json.loads(SPEC_PATH.read_text(encoding="utf-8"))
    GLB_PATH.parent.mkdir(parents=True,exist_ok=True)
    clear_scene()
    rig=make_rig(spec)
    skin=material("Skin_Default",(0.76,0.55,0.40))
    create_body(rig,"body_male",skin)
    create_body(rig,"body_female",skin)
    # One shared default base plus selectable wardrobe layers. The renderer
    # chooses the body variant from the profile and filters named item meshes.
    for item in spec["items"]: create_item(rig,item)
    import_optional_cc0_sources(rig)
    make_animations(rig,spec["animations"])
    bpy.ops.object.select_all(action="DESELECT")
    rig.select_set(True)
    for ob in bpy.context.scene.objects:
        if ob.type=="MESH": ob.select_set(True)
    bpy.context.view_layer.objects.active=rig
    bpy.ops.export_scene.gltf(
      filepath=str(GLB_PATH),export_format="GLB",export_animations=True,
      export_skins=True,export_morph=False,export_materials="EXPORT",
      export_apply=True,export_yup=True,export_nla_strips=True,
      export_nla_strips_merged_animation_name="GrowCrafter"
    )
    build_catalog(spec)
    print("Built",GLB_PATH,"and",CATALOG_PATH)

if __name__=="__main__":
    main()
