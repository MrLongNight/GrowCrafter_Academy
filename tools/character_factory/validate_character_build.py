#!/usr/bin/env python3
"""Strict structural QA for the generated character GLB and wardrobe catalog."""
import json, math, os, struct, sys
from pathlib import Path

ROOT=Path(__file__).resolve().parents[2]
GLB=ROOT/"game_assets/runtime/characters/modular_humanoid_v1.glb"
CATALOG=ROOT/"game_assets/runtime/data/character_wardrobe_catalog.json"
REQUIRED_CLIPS={"idle","walk","run","inspect","wave","water_plant","harvest","celebrate"}
REQUIRED_BONES={"Root","Hips","Spine","Chest","Neck","Head","LeftShoulder","LeftArm","LeftForearm","RightShoulder","RightArm","RightForearm","LeftLeg","LeftFoot","RightLeg","RightFoot"}

def fail(errors):
    for error in errors: print("::error::"+error)
    raise SystemExit(1)

def main():
    errors=[]
    if not GLB.is_file(): fail(["GLB fehlt: "+str(GLB)])
    if not CATALOG.is_file(): fail(["Wardrobe-Katalog fehlt: "+str(CATALOG)])
    data=GLB.read_bytes()
    if len(data)<20: fail(["GLB ist zu kurz."])
    magic,version,length=struct.unpack_from("<III",data,0)
    if magic!=0x46546C67 or version!=2 or length!=len(data): errors.append("Ungültiger GLB-2.0-Header oder Dateilänge.")
    offset=12; doc=None; bin_chunk=None
    while offset+8<=len(data):
        chunk_len,chunk_type=struct.unpack_from("<II",data,offset); start=offset+8; end=start+chunk_len
        if end>len(data): errors.append("GLB-Chunk überschreitet Dateigrenze."); break
        if chunk_type==0x4E4F534A:
            try: doc=json.loads(data[start:end].decode("utf-8").rstrip(" \0"))
            except Exception as exc: errors.append("JSON-Chunk ungültig: "+str(exc))
        elif chunk_type==0x004E4942: bin_chunk=data[start:end]
        offset=end
    if doc is None or bin_chunk is None: errors.append("GLB benötigt JSON- und BIN-Chunk.")
    if errors: fail(errors)
    if doc.get("asset",{}).get("version")!="2.0": errors.append("glTF asset.version muss 2.0 sein.")
    catalog=json.loads(CATALOG.read_text(encoding="utf-8"))
    meshes={m.get("name") for m in doc.get("meshes",[])}
    expected={item["meshName"] for item in catalog.get("items",[])}
    expected.update(body["meshName"] for body in catalog.get("bodyTypes",[]))
    missing=sorted(expected-meshes)
    if missing: errors.append("Fehlende Katalog-Meshes: "+", ".join(missing))
    nodes=doc.get("nodes",[]); node_names={n.get("name") for n in nodes}
    missing_bones=sorted(REQUIRED_BONES-node_names)
    if missing_bones: errors.append("Fehlende Rig-Bones: "+", ".join(missing_bones))
    skins=doc.get("skins",[])
    if not skins: errors.append("GLB enthält kein Skin-/Armature-Rig.")
    else:
        joint_names={nodes[i].get("name") for i in skins[0].get("joints",[]) if i<len(nodes)}
        missing_joints=sorted(REQUIRED_BONES-joint_names)
        if missing_joints: errors.append("Skin-Hierarchie unvollständig: "+", ".join(missing_joints))
        parent_by_child={}
        for parent_index,node in enumerate(nodes):
            for child_index in node.get("children",[]):
                parent_by_child[child_index]=parent_index
        root_indices=[i for i,node in enumerate(nodes) if node.get("name")=="Root"]
        reachable=set()
        stack=list(root_indices)
        while stack:
            current=stack.pop()
            if current in reachable or current<0 or current>=len(nodes): continue
            reachable.add(current)
            stack.extend(nodes[current].get("children",[]))
        reachable_names={nodes[i].get("name") for i in reachable}
        missing_hierarchy=sorted(REQUIRED_BONES-reachable_names)
        if missing_hierarchy: errors.append("Rig-Hierarchie nicht vollständig unter Root verbunden: "+", ".join(missing_hierarchy))
    animations=doc.get("animations",[])
    clips={a.get("name") for a in animations}
    missing_clips=sorted(REQUIRED_CLIPS-clips)
    if missing_clips: errors.append("Fehlende Animations-Clips: "+", ".join(missing_clips))
    for animation in animations:
        if not animation.get("channels") or not animation.get("samplers"):
            errors.append("Animations-Clip ohne Keyframe-Kanäle: "+str(animation.get("name")))
        for channel in animation.get("channels",[]):
            sampler_index=channel.get("sampler")
            if not isinstance(sampler_index,int) or sampler_index<0 or sampler_index>=len(animation.get("samplers",[])):
                errors.append("Ungültiger Animations-Sampler in Clip: "+str(animation.get("name")))
    views=doc.get("bufferViews",[]); accessors=doc.get("accessors",[])
    for mesh in doc.get("meshes",[]):
        for primitive in mesh.get("primitives",[]):
            attributes=primitive.get("attributes",{})
            if "JOINTS_0" not in attributes or "WEIGHTS_0" not in attributes:
                errors.append("Mesh-Primitiv ohne JOINTS_0/WEIGHTS_0 Bone-Weights: "+str(mesh.get("name")))
            ai=attributes.get("POSITION")
            if ai is None or ai>=len(accessors): errors.append("Mesh ohne gültigen POSITION-Accessor: "+str(mesh.get("name"))); continue
            accessor=accessors[ai]; vi=accessor.get("bufferView")
            if vi is None or vi>=len(views): errors.append("Ungültiger POSITION-bufferView: "+str(mesh.get("name"))); continue
            view=views[vi]; start=view.get("byteOffset",0)+accessor.get("byteOffset",0)
            count=accessor.get("count",0); stride=view.get("byteStride",12)
            if accessor.get("componentType")!=5126 or accessor.get("type")!="VEC3": errors.append("POSITION muss FLOAT VEC3 sein: "+str(mesh.get("name"))); continue
            positions=[]
            for i in range(count):
                p=struct.unpack_from("<fff",bin_chunk,start+i*stride)
                if not all(math.isfinite(component) for component in p):
                    errors.append("Nicht-endliche POSITION-Koordinate: "+str(mesh.get("name")))
                    break
                positions.append(p)
            if not positions:
                errors.append("Leeres oder ungültiges POSITION-Mesh: "+str(mesh.get("name")))
                continue
            bounds_min=tuple(min(point[axis] for point in positions) for axis in range(3))
            bounds_max=tuple(max(point[axis] for point in positions) for axis in range(3))
            extents=tuple(bounds_max[axis]-bounds_min[axis] for axis in range(3))
            if max(extents)<=1e-5 or sum(extent>1e-5 for extent in extents)<2:
                errors.append("Ungültige Mesh-Bounding-Box: "+str(mesh.get("name")))
            declared_min=accessor.get("min")
            declared_max=accessor.get("max")
            if declared_min is not None and declared_max is not None:
                for axis in range(3):
                    if abs(declared_min[axis]-bounds_min[axis])>1e-4 or abs(declared_max[axis]-bounds_max[axis])>1e-4:
                        errors.append("POSITION-Bounding-Box stimmt nicht mit Vertexdaten überein: "+str(mesh.get("name")))
                        break
            indices=primitive.get("indices")
            if indices is not None and indices<len(accessors):
                ia=accessors[indices]; iv=views[ia["bufferView"]]; off=iv.get("byteOffset",0)+ia.get("byteOffset",0)
                ctype=ia["componentType"]; fmt={5121:"B",5123:"H",5125:"I"}.get(ctype)
                if fmt:
                    step=struct.calcsize("<"+fmt); idx=[struct.unpack_from("<"+fmt,bin_chunk,off+i*step)[0] for i in range(ia["count"])]
                else: idx=[]
            else: idx=list(range(count))
            if len(idx)<3 or len(idx)%3: errors.append("Ungültige Dreiecksindizes: "+str(mesh.get("name"))); continue
            if any(index<0 or index>=len(positions) for index in idx): errors.append("Index außerhalb des Meshes: "+str(mesh.get("name"))); continue
            # Reconstruct geometric edges from rounded positions so split
            # triangle soup cannot pass as a welded mesh.
            edge_uses={}
            def position_key(vertex_index):
                return tuple(round(value,5) for value in positions[vertex_index])
            for triangle in range(0,len(idx),3):
                tri=idx[triangle:triangle+3]
                for left,right in ((tri[0],tri[1]),(tri[1],tri[2]),(tri[2],tri[0])):
                    edge=tuple(sorted((position_key(left),position_key(right))))
                    edge_uses[edge]=edge_uses.get(edge,0)+1
            if not any(uses>=2 for uses in edge_uses.values()):
                errors.append("Mesh besitzt keine geteilten geometrischen Kanten (Vertices offenbar nicht verschweißt): "+str(mesh.get("name")))
            for i in range(0,len(idx),3):
                a,b,c=(positions[idx[i]],positions[idx[i+1]],positions[idx[i+2]])
                ab=[b[k]-a[k] for k in range(3)]; ac=[c[k]-a[k] for k in range(3)]
                cross=(ab[1]*ac[2]-ab[2]*ac[1],ab[2]*ac[0]-ab[0]*ac[2],ab[0]*ac[1]-ab[1]*ac[0])
                area_squared=sum(v*v for v in cross)
                if area_squared<1e-20:
                    errors.append(f"Degeneriertes Dreieck in {mesh.get('name')} (Indices {idx[i:i+3]}, Fläche² {area_squared:.3e})"); break
    if errors: fail(errors)
    rows=[("GLB",f"{len(data):,} bytes","OK"),("Named meshes",str(len(meshes)),"OK"),("Rig bones",str(len(REQUIRED_BONES)),"OK"),("Animations",", ".join(sorted(clips)),"OK"),("Wardrobe items",str(len(catalog.get("items",[]))),"OK"),("Skin presets",str(len(catalog.get("skinTones",[]))),"OK")]
    summary=os.environ.get("GITHUB_STEP_SUMMARY")
    table="| Prüfung | Ergebnis | Status |\n|---|---:|---|\n"+"".join(f"| {a} | {b} | {c} |\n" for a,b,c in rows)
    print(table)
    if summary:
        with open(summary,"a",encoding="utf-8") as f: f.write("## Character factory QA\n\n"+table)
    else: print("GITHUB_STEP_SUMMARY not set; summary printed to stdout.")

if __name__=="__main__": main()
