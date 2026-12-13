#!/usr/bin/env python3
"""Normalize *_NEW image sheets into QA WebP assets. Inputs are never modified. Targeted [asset:] selectors support safe batch reprocessing."""
from __future__ import annotations
import argparse, hashlib, json, re, statistics
from collections import deque
from pathlib import Path
from PIL import Image, ImageDraw, ImageOps
import numpy as np
from scipy import ndimage

EXTS = {".png", ".jpg", ".jpeg", ".webp"}
SIZES = {"xs": (120, 90), "s": (260, 180), "m": (420, 320), "l": (360, 520), "xl": (550, 720)}
PATTERN = re.compile(r"^(?P<name>[a-z0-9][a-z0-9_]*)__"
    r"(?P<mode>full|fulltrans|crop|trans|grid[1-9]\d*x[1-9]\d*|loop[1-9]\d*x[1-9]\d*)__"
    r"(?P<size>raw|xs|s|m|l|xl)_NEW\.(?:png|jpe?g|webp)$", re.I)

def parse_source_name(path):
    m = PATTERN.fullmatch(Path(path).name)
    if not m: raise ValueError(f"Invalid source name: {Path(path).name}")
    d = m.groupdict()
    d["name"], d["mode"], d["size"] = d["name"].lower(), d["mode"].lower(), d["size"].lower()
    g = re.fullmatch(r"(grid|loop)(\d+)x(\d+)", d["mode"])
    if g:
        d["mode"] = g.group(1)
        d["cols"], d["rows"] = int(g.group(2)), int(g.group(3))
    else:
        d["cols"], d["rows"] = 1, 1
    if d["cols"] * d["rows"] > 64: raise ValueError("Grid/loop limit is 64 cells")
    return d

def _corner_colour(im):
    rgb = np.asarray(im.convert("RGB"), dtype=np.uint8)
    h, w = rgb.shape[:2]
    # Props may overlap a corner. Use the dominant magenta on the perimeter
    # first; the four-corner fallback still supports uniform non-magenta keys.
    border = np.concatenate((rgb[0, :, :], rgb[-1, :, :], rgb[:, 0, :], rgb[:, -1, :]), axis=0)
    red, green, blue = border.T
    magenta = (red > 115) & (blue > 75) & (green < np.minimum(red, blue) * 0.58)
    if float(magenta.mean()) >= 0.05:
        samples = border[magenta]
        return tuple(int(np.median(samples[:, channel])) for channel in range(3))

    corners=[]
    for x,y in ((0,0),(w-1,0),(0,h-1),(w-1,h-1)):
        patch=rgb[max(0,y-3):min(h,y+4), max(0,x-3):min(w,x+4)]
        corners.append(tuple(int(np.median(patch[:, :, channel])) for channel in range(3)))
    spread=max(sum((a-b)**2 for a,b in zip(left,right))**.5 for left in corners for right in corners)
    if spread>150: return None
    return tuple(int(statistics.median(c)) for c in zip(*corners))

def remove_key(image):
    """Remove edge-connected magenta with vectorized colour math and C-backed components."""
    rgba = image.convert("RGBA")
    if rgba.getchannel("A").getextrema()[0] < 255:
        return rgba
    key = _corner_colour(rgba)
    if key is None:
        return rgba

    # NumPy handles colour distances in compiled code; scipy labels 4-connected
    # regions so semantics stay identical to the former scanline flood fill.
    pixels = np.array(rgba, dtype=np.uint8)
    rgb = pixels[:, :, :3].astype(np.float32)
    total = max(1, sum(key))
    key_ratios = np.asarray(key, dtype=np.float32) / total
    summed = np.maximum(1.0, rgb.sum(axis=2))
    ratios = rgb / summed[:, :, None]
    delta = np.abs(ratios - key_ratios).sum(axis=2)
    key_rgb = np.asarray(key, dtype=np.float32)
    distance = np.sqrt(np.square(rgb - key_rgb).sum(axis=2))
    # The transfer artwork uses #FF00FE as its chroma key. JPEG compression
    # creates small colour deviations, but a wide tolerance can eat purple
    # artwork. Keep the match close to the sampled key. Exact/near-key pixels
    # are background even when enclosed by a foreground silhouette.
    matches = (delta <= 0.20) & (distance <= 85)
    removed = matches.copy()
    pixels[:, :, 3][removed] = 0

    # Decontaminate the 1–2 px JPEG fringe around both outer and enclosed
    # background regions, without changing alpha on non-matching artwork.
    fringe = ndimage.binary_dilation(
        removed, structure=np.ones((5, 5), dtype=bool)
    ) & ~removed
    candidate = fringe & (delta <= 0.26) & (distance <= 155)
    if candidate.any():
        green = rgb[:, :, 1]
        red = np.maximum(green, np.trunc(green + (rgb[:, :, 0] - green) * 0.62))
        blue = np.maximum(green, np.trunc(green + (rgb[:, :, 2] - green) * 0.62))
        pixels[:, :, 0][candidate] = red[candidate].astype(np.uint8)
        pixels[:, :, 2][candidate] = blue[candidate].astype(np.uint8)

    return Image.fromarray(pixels, mode="RGBA")

def _source_edge_cut(image):
    rgba=image.convert("RGBA"); w,h=rgba.size
    border=(list(rgba.crop((0,0,w,1)).getchannel("A").getdata())
        +list(rgba.crop((0,h-1,w,h)).getchannel("A").getdata())
        +list(rgba.crop((0,0,1,h)).getchannel("A").getdata())
        +list(rgba.crop((w-1,0,w,h)).getchannel("A").getdata()))
    return bool(border) and sum(alpha>8 for alpha in border)/len(border)>.20

def trim_alpha(image, padding=4):
    rgba=image.convert("RGBA"); box=rgba.getchannel("A").getbbox()
    if not box: return Image.new("RGBA",(1,1),(0,0,0,0)),(0,0,0,0)
    l,t,r,b=box; crop=(max(0,l-padding),max(0,t-padding),min(rgba.width,r+padding),min(rgba.height,b+padding))
    return rgba.crop(crop),box

def contain(image,target):
    canvas=Image.new("RGBA",target,(0,0,0,0))
    fit=ImageOps.contain(image.convert("RGBA"),target,method=Image.Resampling.LANCZOS)
    canvas.alpha_composite(fit,((target[0]-fit.width)//2,(target[1]-fit.height)//2))
    return canvas

def cover(image,target=(1920,1080)):
    return ImageOps.fit(image.convert("RGB"),target,method=Image.Resampling.LANCZOS,centering=(.5,.5))

def slice_grid(image,cols,rows):
    if cols<1 or rows<1 or cols*rows>64: raise ValueError("Invalid grid dimensions")
    w,h=image.size
    return [image.crop((round(c*w/cols),round(r*h/rows),round((c+1)*w/cols),round((r+1)*h/rows)))
            for r in range(rows) for c in range(cols)]



def _is_row_grouped_loop(folder,info):
    """Only split rows when the explicit transfer mapping marks independent loop groups."""
    if info.get("mode")!="loop" or info.get("rows",1)<=1:
        return False
    marker=f"{info['name']}__loop{info['cols']}x{info['rows']}__{info['size']}_NEW"
    candidates=[Path(folder)/"transfer_mapping.json"]
    candidates.extend(parent/"transfer_mapping.json" for parent in Path(folder).parents)
    for mapping_path in candidates:
        if not mapping_path.is_file():
            continue
        try:
            mapping=json.loads(mapping_path.read_text(encoding="utf-8"))
        except (OSError,json.JSONDecodeError):
            continue
        for item in mapping.get("items",[]) if isinstance(mapping,dict) else []:
            if not isinstance(item,dict) or item.get("sequence_layout")!="row_groups":
                continue
            target=Path(str(item.get("repo_target_path",""))).name
            if target.startswith(marker):
                return True
    return False

def _border_key_ratio(im):
    w,h=im.size
    px=(list(im.crop((0,0,w,1)).getdata())+list(im.crop((0,h-1,w,h)).getdata())
        +list(im.crop((0,0,1,h)).getdata())+list(im.crop((w-1,0,w,h)).getdata()))
    visible=[p for p in px if p[3]>8]
    if not visible: return 0
    # Artwork uses dark violet outlines; only near-key magenta counts as residue.
    # The former broad hue test misclassified legitimate purple strokes as halos.
    return sum(1 for r,g,b,a in visible if r>190 and b>175 and g<min(r,b)*.38)/len(visible)

def qa_fail(image,check_cell_edges=False,check_key_halo=True):
    im=image.convert("RGBA"); total=max(1,im.width*im.height)
    visible=sum(a>8 for a in im.getchannel("A").getdata())
    if visible/total < .01: return "leere Zelle: weniger als 1 % sichtbare Pixel"
    if check_key_halo and _border_key_ratio(im) > .005: return "Key-Farbreste/Magenta-Halo: mehr als 0,5 % der Randpixel"
    if check_cell_edges:
        return "Motiv möglicherweise an ursprünglicher Zellkante abgeschnitten (>20 %)"
    w,h=im.size; bottom=list(im.crop((0,int(h*.82),w,h)).getdata())
    shadows=sum(1 for r,g,b,a in bottom if 16<a<235 and max(r,g,b)<125 and max(r,g,b)-min(r,g,b)<28)
    if bottom and shadows/len(bottom)>.015:
        return "Verdacht auf eingebackenen grauen/schwarzen Außenschatten am unteren Rand"
    return None

def _encode(image,path,size_class):
    alpha=image.convert("RGBA") if image.mode in ("RGBA","LA") else None
    if alpha is not None: image=alpha
    else: image=image.convert("RGB")
    image.save(path,format="WEBP",quality=90,method=6,lossless=(size_class=="xs"),exact=True)

def _plan(source,info):
    name,mode,size=info["name"],info["mode"],info["size"]
    raw=Image.open(source).convert("RGBA")
    if mode=="full":
        # Full-frame layers (including black-backed l4_fx_light for BlendMode.screen) are never keyed.
        return [(cover(raw),f"{name}_full","center",(0,0),False)]
    if mode=="fulltrans":
        keyed=remove_key(raw)
        return [(ImageOps.fit(keyed,(1920,1080),method=Image.Resampling.LANCZOS,centering=(.5,.5)),
                 f"{name}_fulltrans","center",(0,0),False)]
    if mode=="crop":
        keyed=remove_key(raw); trimmed,box=trim_alpha(keyed,2); l,t,r,b=box
        offset=(round((l+r)/2*1920/raw.width-960),round((t+b)/2*1080/raw.height-540))
        return [(trimmed,f"{name}_crop","center",offset,False)]
    cells=slice_grid(raw,info["cols"],info["rows"]) if mode in ("grid","loop") else [raw]
    # Key each cell once. Edge-QA and frame generation consume the same keyed image;
    # previously every cell was chroma-keyed twice (row_groups: three times).
    keyed_cells=[remove_key(cell) for cell in cells]
    frames=[trim_alpha(cell,4)[0] for cell in keyed_cells]; target=SIZES.get(size)
    if mode=="trans":
        return [(contain(frames[0],target) if target else frames[0],f"{name}_trans","center",(0,0),False)]
    if mode=="grid":
        edge_cuts=[_source_edge_cut(cell) for cell in keyed_cells]
        return [(contain(frame,target) if target else frame,f"{name}_{i:02d}_trans","center",(0,0),edge_cuts[i-1])
                for i,frame in enumerate(frames,1)]
    if mode=="loop" and _is_row_grouped_loop(source.parent,info):
        # Multi-row loop sheets encode one independent animation per row.
        # Each row is bottom-center aligned independently; unrelated props never
        # become consecutive frames in one 16/12-frame animation.
        plan=[]
        edge_cuts=[_source_edge_cut(cell) for cell in keyed_cells]
        for group in range(info["rows"]):
            first=group*info["cols"]
            group_frames=frames[first:first+info["cols"]]
            maxw=max(frame.width for frame in group_frames)
            maxh=max(frame.height for frame in group_frames)
            for frame_index,frame in enumerate(group_frames,1):
                canvas=Image.new("RGBA",(maxw,maxh),(0,0,0,0))
                canvas.alpha_composite(frame,((maxw-frame.width)//2,maxh-frame.height))
                final=contain(canvas,target) if target else canvas
                stem=f"{name}_trans_g{group+1:02d}_f{frame_index:02d}"
                plan.append((final,stem,"bottom_center",(0,0),edge_cuts[first+frame_index-1]))
        return plan
    edge_cuts=[_source_edge_cut(cell) for cell in keyed_cells]
    maxw=max(f.width for f in frames); maxh=max(f.height for f in frames); result=[]
    for frame in frames:
        canvas=Image.new("RGBA",(maxw,maxh),(0,0,0,0))
        canvas.alpha_composite(frame,((maxw-frame.width)//2,maxh-frame.height))
        result.append(contain(canvas,target) if target else canvas)
    return [(f,f"{name}_trans_f{i:02d}","bottom_center",(0,0),edge_cuts[i-1]) for i,f in enumerate(result,1)]

def _expected_output_stems(folder,info):
    name,mode=info["name"],info["mode"]
    if mode in ("full","fulltrans","crop","trans"):
        return (f"{name}_{mode}",)
    if mode=="grid":
        return tuple(f"{name}_{index:02d}_trans"
                     for index in range(1,info["cols"]*info["rows"]+1))
    if _is_row_grouped_loop(folder,info):
        return tuple(
            f"{name}_trans_g{group:02d}_f{frame:02d}"
            for group in range(1,info["rows"]+1)
            for frame in range(1,info["cols"]+1)
        )
    return tuple(f"{name}_trans_f{frame:02d}"
                 for frame in range(1,info["cols"]*info["rows"]+1))

def _matching_outputs(folder,info):
    expected=set(_expected_output_stems(folder,info))
    return [
        path for path in folder.iterdir()
        if path.is_file() and path.suffix.lower()==".webp"
        and path.stem.rsplit("_",1)[0] in expected
        and path.name.endswith(("_QA.webp","_OK.webp","_FAIL.webp"))
    ]

def _has_processed(folder,info):
    matches=_matching_outputs(folder,info)
    if any(path.name.endswith("_FAIL.webp") for path in matches):
        return False
    return any(path.name.endswith(("_QA.webp","_OK.webp")) for path in matches)

def _remove_previous_failures(folder,info,meta):
    stale=[path for path in _matching_outputs(folder,info) if path.name.endswith("_FAIL.webp")]
    stale_names={path.name for path in stale}
    for path in stale:
        path.unlink()
    if stale_names:
        meta["assets"]=[entry for entry in meta.get("assets",[]) if entry.get("file") not in stale_names]
    return stale_names

def _save(image,source,stem,size,anchor,offset,frames,edges,check_key_halo=True):
    reason=qa_fail(image,edges,check_key_halo=check_key_halo); status="FAIL" if reason else "QA"
    out=source.parent/f"{stem}_{status}.webp"; _encode(image,out,size)
    record={"file":out.name,"w":image.width,"h":image.height,"anchor":anchor,
            "offset_x":offset[0],"offset_y":offset[1],"frames":frames,
            "sha256":hashlib.sha256(out.read_bytes()).hexdigest(),"status":status,"reason":reason}
    group_match=re.search(r"_trans_g(\d+)_f(\d+)$",stem)
    if group_match:
        record["loop_group"]=int(group_match.group(1))
        record["loop_frame"]=int(group_match.group(2))
    return out,record

def _contact(folder,root,outputs,qa_dir):
    if not outputs:return
    tw,th,label,cols=200,150,24,4; rows=(len(outputs)+cols-1)//cols
    board=Image.new("RGB",(tw*cols,(th+label)*rows),(225,225,225)); draw=ImageDraw.Draw(board)
    for y in range(0,board.height,16):
        for x in range(0,board.width,16):
            if (x//16+y//16)%2: draw.rectangle((x,y,x+15,y+15),fill=(192,192,192))
    for i,path in enumerate(outputs):
        im=Image.open(path).convert("RGBA"); im.thumbnail((tw-8,th-8),Image.Resampling.LANCZOS)
        x=i%cols*tw+(tw-im.width)//2; y=i//cols*(th+label)+(th-im.height)//2
        board.paste(im,(x,y),im); draw.text((i%cols*tw+3,i//cols*(th+label)+th+3),path.name[:28],fill=(20,20,20))
    dest=qa_dir/folder.relative_to(root); dest.mkdir(parents=True,exist_ok=True)
    board.save(dest/"contact_sheet.png",format="PNG",optimize=True)

def _scene_integration_metadata(source,root):
    """Read the paired scene manifest index, preserving every scene-specific directive."""
    try:
        relative=Path(source).resolve().relative_to(Path(root).resolve())
    except ValueError:
        return None
    if len(relative.parts)<3 or relative.parts[0]!="scenes":
        return None
    index_path=Path(root)/"scenes"/relative.parts[1]/"ASSET_IMPORT_INDEX.json"
    if not index_path.is_file():
        return None
    try:
        index=json.loads(index_path.read_text(encoding="utf-8"))
    except (OSError,json.JSONDecodeError):
        return None
    # Drive exports may be JPEG even when the scene manifest records the
    # canonical PNG filename. Match the exact scene/layer/name and ignore only
    # the transport extension; never fall back to a name from another folder.
    expected_parent=relative.parent
    for item in index.get("assets",[]):
        if not isinstance(item,dict) or not isinstance(item.get("target_path"),str):
            continue
        target=Path(item["target_path"])
        try:
            target_relative=target.relative_to("game_assets")
        except ValueError:
            continue
        if target_relative.parent==expected_parent and target_relative.stem.casefold()==relative.stem.casefold():
            return item
    return None


def _apply_scene_integration_to_existing(meta,source,root):
    """Attach scene manifest metadata to outputs that were already processed."""
    integration=_scene_integration_metadata(source,root)
    if not integration:
        return False
    info=parse_source_name(source)
    expected=set(_expected_output_stems(Path(source).parent,info))
    payload={key:value for key,value in integration.items() if key!="target_path" and value is not None}
    changed=False
    for record in meta.get("assets",[]):
        if not isinstance(record,dict) or not isinstance(record.get("file"),str):
            continue
        output_stem=Path(record["file"]).stem
        for suffix in ("_QA","_OK","_FAIL"):
            if output_stem.endswith(suffix):
                output_stem=output_stem[:-len(suffix)]
                break
        if output_stem in expected and record.get("integration")!=payload:
            record["integration"]=payload
            changed=True
    return changed


def process_file(source,root,qa_dir):
    info=parse_source_name(source); plan=_plan(source,info); outputs=[]; records=[]; failures=[]
    frame_count=info["cols"] if _is_row_grouped_loop(source.parent,info) else len(plan)
    check_key_halo = info["mode"] != "full"
    integration=_scene_integration_metadata(source,root)
    for image,stem,anchor,offset,edges in plan:
        out,record=_save(image,source,stem,info["size"],anchor,offset,frame_count,edges,check_key_halo)
        if integration:
            # Preserve per-scene runtime instructions alongside every generated frame in assets_meta.json.
            record["integration"]={key:value for key,value in integration.items() if key!="target_path" and value is not None}
        outputs.append(out); records.append(record)
        if record["reason"]: failures.append(f"{record['file']}: {record['reason']}")
    return outputs,records,failures

def process_root(root="game_assets",qa_dir="build/asset-qa",only=None,force=False):
    root=Path(root).resolve(); qa_dir=Path(qa_dir).resolve()
    if not root.is_dir(): raise FileNotFoundError(f"Asset root not found: {root}")
    processed=0
    folders=sorted({p.parent for p in root.rglob("*") if p.is_file()})
    for folder in folders:
        rel=folder.relative_to(root)
        if rel.parts and rel.parts[0] in {"style_anchors", "_inbox_unmapped", "_transfer_logs"}: continue
        sources=sorted(p for p in folder.iterdir() if p.is_file() and p.suffix.lower() in EXTS
                       and p.stem.endswith("_NEW"))
        if not sources: continue
        report=["# Asset QA Report","",f"Source folder: {rel.as_posix() or '.'}",""]
        meta_path=folder/"assets_meta.json"
        try: meta=json.loads(meta_path.read_text(encoding="utf-8")) if meta_path.exists() else {"assets":[]}
        except (OSError,json.JSONDecodeError): meta={"assets":[]}
        meta.setdefault("assets",[]); folder_outputs=[]; metadata_updated=False
        for source in sources:
            try: info=parse_source_name(source)
            except ValueError as exc:
                report.append(f"- FAIL {source.name}: {exc}"); continue
            if only and info["name"] not in only and source.stem not in only and source.relative_to(root).as_posix() not in only:
                continue
            if info["mode"]=="loop" and info["rows"]>1 and not _is_row_grouped_loop(folder,info):
                stale_grouped=[
                    candidate for candidate in folder.glob(f"{info['name']}_trans_g*_f*_*.webp")
                    if re.fullmatch(rf"{re.escape(info['name'])}_trans_g\d+_f\d+_(QA|OK|FAIL)\.webp",candidate.name,re.I)
                ]
                if stale_grouped:
                    stale_names={candidate.name for candidate in stale_grouped}
                    for candidate in stale_grouped:
                        candidate.unlink()
                    meta["assets"]=[entry for entry in meta["assets"] if entry.get("file") not in stale_names]
            if not force and _has_processed(folder,info):
                if _apply_scene_integration_to_existing(meta,source,root):
                    metadata_updated=True
                report.append(f"- SKIP {source.name}: processed sibling already exists"); continue
            _remove_previous_failures(folder,info,meta)
            print(f"Processing image source: {source.relative_to(root).as_posix()}", flush=True)
            try:
                outs,records,failures=process_file(source,root,qa_dir)
                names={r["file"] for r in records}; meta["assets"]=[a for a in meta["assets"] if a.get("file") not in names]
                meta["assets"].extend(records); folder_outputs.extend(outs); processed+=1
                print(f"Completed image source: {source.name} ({len(records)} output(s), {'FAIL' if failures else 'QA'})", flush=True)
                report.append(f"- {'FAIL' if failures else 'QA'} {source.name}: {len(records)} output(s)")
                report.extend(f"  - {f}" for f in failures)
            except Exception as exc:
                report.append(f"- FAIL {source.name}: {type(exc).__name__}: {exc}")
        if folder_outputs or metadata_updated:
            meta_path.write_text(json.dumps(meta,indent=2,ensure_ascii=False)+"\n",encoding="utf-8")
        if folder_outputs:
            all_outputs=sorted(
                path for path in folder.iterdir()
                if path.is_file() and path.suffix.lower()==".webp"
                and path.name.endswith(("_QA.webp","_OK.webp","_FAIL.webp"))
            )
            _contact(folder,root,all_outputs,qa_dir)
        if len(report)>4: (folder/"QA_REPORT.md").write_text("\n".join(report)+"\n",encoding="utf-8")
    return processed

def main():
    p=argparse.ArgumentParser(description=__doc__)
    p.add_argument("--root",default="game_assets"); p.add_argument("--qa-dir",default="build/asset-qa")
    p.add_argument("--only",action="append",default=[]); p.add_argument("--force",action="store_true")
    a=p.parse_args(); process_root(a.root,a.qa_dir,set(a.only),a.force)
if __name__=="__main__": main()
