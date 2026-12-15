#!/usr/bin/env python3
"""Normalize *_NEW image sheets into QA WebP assets. Inputs are never modified. Targeted [asset:] selectors support safe batch reprocessing."""
from __future__ import annotations
import argparse, datetime as dt, hashlib, json, re, statistics, os
from collections import deque
from pathlib import Path
from PIL import Image, ImageDraw, ImageOps
import numpy as np
from scipy import ndimage
from typing import Any
from asset_selection import resolve_asset_selection
from two_pass_keyer import remove_key_two_pass

EXTS = {".png", ".jpg", ".jpeg", ".webp"}
KEY_OUTER_TOLERANCE = 64.0
EDGE_BLEED_RADIUS = 2.0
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

def _parse_key_background(background):
    if background is None:
        return None, None
    if not isinstance(background, str):
        raise ValueError(f"background must be a string or null, got {background!r}")
    value=background.strip()
    lowered=value.casefold()
    if lowered.startswith("black_") or lowered.startswith("opaque_"):
        return "skip", None
    match=re.fullmatch(r"magenta_#?([0-9a-fA-F]{6})",value,re.I)
    if not match:
        raise ValueError(
            f"Unsupported background directive {background!r}; expected magenta_#RRGGBB, black_* or opaque_*."
        )
    hex_value=match.group(1)
    key=tuple(int(hex_value[index:index+2],16) for index in (0,2,4))
    return "key",key


def _keep_region_mask(shape,regions):
    height,width=shape
    keep=np.zeros((height,width),dtype=bool)
    if regions is None:
        return keep
    if not isinstance(regions,list):
        raise ValueError("keep_magenta_regions must be an array of rectangles.")
    for index,region in enumerate(regions):
        if isinstance(region,(list,tuple)) and len(region)==4:
            x,y,w,h=region
        elif isinstance(region,dict):
            x=region.get("x",region.get("left"))
            y=region.get("y",region.get("top"))
            if "width" in region and "height" in region:
                w,h=region["width"],region["height"]
            else:
                right=region.get("right")
                bottom=region.get("bottom")
                if right is None or bottom is None or x is None or y is None:
                    raise ValueError(
                        f"keep_magenta_regions[{index}] needs x,y,width,height or left,top,right,bottom."
                    )
                w,h=right-x,bottom-y
        else:
            raise ValueError(f"keep_magenta_regions[{index}] must be a rectangle object or [x,y,width,height].")
        values=(x,y,w,h)
        if any(not isinstance(value,int) or isinstance(value,bool) for value in values):
            raise ValueError(f"keep_magenta_regions[{index}] coordinates must be integers.")
        if x<0 or y<0 or w<1 or h<1 or x+w>width or y+h>height:
            raise ValueError(
                f"keep_magenta_regions[{index}] rectangle {(x,y,w,h)} is outside image size {(width,height)}."
            )
        keep[y:y+h,x:x+w]=True
    return keep


def remove_key(image,background=None,tolerance=12,keep_magenta_regions=None,
               warning_sink=None,large_region_threshold=128):
    """Apply a soft chroma matte, remove enclosed key islands, and despill edge pixels."""
    rgba=image.convert("RGBA")
    declared_kind,declared_key=_parse_key_background(background)
    if declared_kind=="skip":
        return rgba
    if not isinstance(tolerance,(int,float)) or isinstance(tolerance,bool) or tolerance<0 or tolerance>64:
        raise ValueError(f"key tolerance must be between 0 and 64, got {tolerance!r}")

    pixels=np.array(rgba,dtype=np.uint8)
    rgb=pixels[:,:,:3].astype(np.float32)
    alpha_original=pixels[:,:,3].astype(np.float32)/255.0
    visible=alpha_original>0.03
    if not visible.any():
        if declared_kind == "key":
            raise ValueError(
                f"expected magenta key {background}, but the source has no visible pixels to key"
            )
        if warning_sink is not None:
            warning_sink.append("Source already contains a fully transparent alpha channel; no visible pixels were available for key detection.")
        return rgba

    if declared_kind=="key":
        key=declared_key
        canonical=(255,0,254)
        if any(abs(key[channel]-canonical[channel])>12 for channel in range(3)):
            if warning_sink is not None:
                warning_sink.append(
                    f"Declared key {background} differs from #FF00FE by more than 12 per channel."
                )
        detected_key=_corner_colour(rgba)
        # A uniform but unrelated perimeter colour (for example green) is
        # not evidence of a missing/changed magenta key. Only accept a measured
        # perimeter colour that still has magenta chroma; otherwise retain the
        # declared key so the missing-key guard below fails closed.
        detected_is_magenta = (
            detected_key is not None
            and detected_key[0] > 115
            and detected_key[2] > 75
            and detected_key[1] < min(detected_key[0], detected_key[2]) * 0.58
        )
        if detected_is_magenta:
            if any(
                abs(int(detected_key[channel])-key[channel])>12 for channel in range(3)
            ) and warning_sink is not None:
                warning_sink.append(
                    f"Detected source key RGB{tuple(int(value) for value in detected_key)} "
                    f"differs from declared {background} by more than 12 per channel."
                )
            # Use the measured magenta perimeter colour for the matte. The
            # manifest colour remains the expected reference and deviations stay visible.
            key=detected_key
    else:
        # Existing alpha is already an explicit matte. Never infer a second
        # chroma key from its RGB values unless the manifest declares one.
        if rgba.getchannel("A").getextrema()[0] < 255:
            if warning_sink is not None:
                warning_sink.append(
                    "Source already contains alpha; existing transparency was preserved."
                )
            return rgba
        key=_corner_colour(rgba)
        if key is None:
            if warning_sink is not None:
                warning_sink.append("No magenta chroma key was inferred from the source perimeter; image was left unchanged.")
            return rgba
        detected_is_magenta = (
            key[0] > 115
            and key[2] > 75
            and key[1] < min(key[0], key[2]) * 0.58
        )
        if not detected_is_magenta:
            if warning_sink is not None:
                warning_sink.append(
                    f"Detected perimeter colour RGB{tuple(int(value) for value in key)} is not magenta; "
                    "automatic keying was skipped to protect the artwork."
                )
            return rgba
        canonical=(255,0,254)
        if any(abs(int(key[channel])-canonical[channel])>12 for channel in range(3)):
            if warning_sink is not None:
                warning_sink.append(
                    f"Detected key RGB{tuple(int(value) for value in key)} differs from #FF00FE by more than 12 per channel."
                )

    key_rgb=np.asarray(key,dtype=np.float32)
    distance=np.max(np.abs(rgb-key_rgb[None,None,:]),axis=2)
    inner=float(tolerance)
    outer=max(inner+1.0,KEY_OUTER_TOLERANCE)
    detected=(distance<outer)&visible
    if not detected.any():
        if declared_kind=="key":
            raise ValueError(
                f"expected magenta key {background}, but no visible source pixels matched it within {outer:g} channel levels"
            )
        if warning_sink is not None:
            warning_sink.append("No chroma key pixels were found; image was left unchanged.")
        return rgba

    keep=_keep_region_mask(rgb.shape[:2],keep_magenta_regions)
    key_alpha=np.ones(rgb.shape[:2],dtype=np.float32)
    hard_key=(distance<=inner)&visible
    key_alpha[hard_key]=0.0
    soft=(distance>inner)&detected
    if soft.any():
        # Estimate each contaminated edge pixel against its nearest confident
        # foreground sample. This avoids letting an unrelated bright object
        # elsewhere in the sheet distort every edge's alpha estimate.
        foreground=(distance>=outer)&visible
        if foreground.any():
            _,nearest=ndimage.distance_transform_edt(
                ~foreground,return_distances=True,return_indices=True
            )
            foreground_rgb=rgb[nearest[0][soft],nearest[1][soft]]
            foreground_vector=foreground_rgb-key_rgb[None,:]
            observed_vector=rgb[soft]-key_rgb[None,:]
            denominator=np.sum(foreground_vector*foreground_vector,axis=1)
            numerator=np.sum(observed_vector*foreground_vector,axis=1)
            fallback=np.clip((distance[soft]-inner)/(outer-inner),0.0,1.0)
            alpha=np.divide(
                numerator,denominator,
                out=fallback.copy(),
                where=denominator>1.0,
            )
            key_alpha[soft]=np.clip(alpha,0.0,1.0)
        else:
            # A key-only or very low-contrast sheet has no reliable foreground
            # sample. Retain a bounded matte estimate; QA will reject empty cells.
            key_alpha[soft]=np.clip((distance[soft]-inner)/(outer-inner),0.0,1.0)
    key_alpha[keep]=1.0

    removed=(key_alpha<0.999)&~keep&visible
    if large_region_threshold>0 and removed.any():
        labels,count=ndimage.label(removed,structure=np.ones((3,3),dtype=bool))
        boundary_labels=set(np.unique(np.concatenate((
            labels[0,:],labels[-1,:],labels[:,0],labels[:,-1]
        ))).tolist())
        for component in range(1,count+1):
            component_mask=labels==component
            size=int(component_mask.sum())
            if size>=large_region_threshold and component not in boundary_labels and warning_sink is not None:
                warning_sink.append(
                    f"Removed enclosed magenta region of {size} pixels inside the motif; review whether it should be listed in keep_magenta_regions."
                )

    soft=(key_alpha>0.0)&(key_alpha<1.0)&~keep&visible
    if soft.any():
        denominator=np.maximum(key_alpha[soft,None],1.0/255.0)
        recovered=(rgb[soft]-(1.0-key_alpha[soft,None])*key_rgb[None,:])/denominator
        pixels[:,:,:3][soft]=np.clip(np.rint(recovered),0,255).astype(np.uint8)

    output_alpha=np.clip(alpha_original*key_alpha,0.0,1.0)
    output_alpha[keep]=alpha_original[keep]
    pixels[:,:,3]=np.rint(output_alpha*255.0).astype(np.uint8)

    # Extend foreground RGB a few pixels underneath zero-alpha areas. This
    # colour bleed leaves transparency untouched but prevents magenta fringes
    # when game engines sample straight-alpha textures or resize WebP sprites.
    transparent=output_alpha<=0.03
    visible_foreground=(output_alpha>0.03)&visible
    if transparent.any() and visible_foreground.any():
        distances,nearest=ndimage.distance_transform_edt(
            transparent,return_distances=True,return_indices=True
        )
        bleed=transparent&(distances<=EDGE_BLEED_RADIUS)
        pixels[:,:,:3][bleed]=pixels[nearest[0][bleed],nearest[1][bleed],:3]

    return Image.fromarray(pixels,mode="RGBA")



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



def _is_row_grouped_loop(folder,info,source=None,root=None):
    """Use the normalized scene record first; retain mapping-only v1 as a warned fallback."""
    if info.get("mode")!="loop" or info.get("rows",1)<=1:
        return False
    if source is not None and root is not None:
        integration=_scene_integration_metadata(source,root)
        if isinstance(integration,dict):
            resolved=integration.get("integration_resolved")
            layout=integration.get("layout")
            if not layout and isinstance(resolved,dict):
                layout=resolved.get("layout")
            if layout in {"row_groups","single_sequence"}:
                return layout=="row_groups"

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
                print(
                    f"::warning::Deprecated transfer_mapping.sequence_layout fallback used for {target}; "
                    "move layout and sequences into the scene manifest."
                )
                return True
    return False

def _border_key_ratio(im):
    pixels=np.asarray(im.convert("RGBA"),dtype=np.uint8)
    alpha=pixels[:,:,3]
    transparent=alpha<=8
    alpha_ring=ndimage.binary_dilation(
        transparent,structure=np.ones((3,3),dtype=bool)
    )&(alpha>8)
    ring_count=int(alpha_ring.sum())
    if not ring_count:
        return 0.0
    red=pixels[:,:,0].astype(np.int16)
    green=pixels[:,:,1].astype(np.int16)
    blue=pixels[:,:,2].astype(np.int16)
    pink=(red>190)&(blue>175)&(green<np.minimum(red,blue)*0.38)
    return float((pink&alpha_ring).sum()/ring_count)


def qa_fail(image,check_cell_edges=False,check_key_halo=True,require_transparency=False):
    im=image.convert("RGBA"); total=max(1,im.width*im.height)
    visible=sum(a>8 for a in im.getchannel("A").getdata())
    if visible/total < .01: return "leere Zelle: weniger als 1 % sichtbare Pixel"
    if require_transparency and im.getchannel("A").getextrema()[0]>=255:
        return "Hintergrund nicht freigestellt: Sprite-Modus erwartet transparente Pixel"
    if check_key_halo:
        halo_ratio=_border_key_ratio(im)
        if halo_ratio > .005:
            return f"Magenta-Halo im Alpha-Randring: {halo_ratio:.3%} (Grenzwert 0.5 %)"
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

def _plan(source,info,root=None,warning_sink=None,keying_pipeline="legacy",key_diagnostics=None):
    name,mode,size=info["name"],info["mode"],info["size"]
    warning_sink=warning_sink if warning_sink is not None else []
    raw=Image.open(source).convert("RGBA")
    integration=_scene_integration_metadata(source,root) if root is not None else None
    resolved=integration.get("integration_resolved",{}) if isinstance(integration,dict) else {}
    if not isinstance(resolved,dict):
        resolved={}
    background=integration.get("background") if isinstance(integration,dict) else None
    if background is None:
        background=resolved.get("background")
    tolerance=integration.get("key_tolerance") if isinstance(integration,dict) else None
    if tolerance is None:
        tolerance=resolved.get("key_tolerance",12)
    keep_regions=integration.get("keep_magenta_regions") if isinstance(integration,dict) else None
    if keep_regions is None:
        keep_regions=resolved.get("keep_magenta_regions")
    key_profile=integration.get("key_profile") if isinstance(integration,dict) else None
    if key_profile is None:
        key_profile=resolved.get("key_profile","auto")

    if raw.getchannel("A").getextrema()[0]<255:
        warning_sink.append("Source already contains alpha; existing transparency is preserved while visible key pixels are processed.")
    def key_image(frame):
        if keying_pipeline=="two-pass":
            keyed,diagnostics=remove_key_two_pass(
                frame,background=background,tolerance=tolerance,
                keep_magenta_regions=keep_regions,profile=key_profile or "auto",
                warning_sink=warning_sink
            )
            if key_diagnostics is not None:
                key_diagnostics.append(diagnostics)
            return keyed
        return remove_key(
            frame,background=background,tolerance=tolerance,
            keep_magenta_regions=keep_regions,warning_sink=warning_sink
        )

    if mode=="full":
        original_ratio=raw.width/max(1,raw.height)
        if abs(original_ratio-(1920/1080))>0.01:
            warning_sink.append(
                f"cover() crop applied: source aspect ratio {original_ratio:.4f} differs from 16:9."
            )
        return [(cover(raw),f"{name}_full","center",(0,0),False)]
    if mode=="fulltrans":
        keyed=key_image(raw)
        return [(ImageOps.fit(keyed,(1920,1080),method=Image.Resampling.LANCZOS,centering=(.5,.5)),
                 f"{name}_fulltrans","center",(0,0),False)]
    if mode=="crop":
        keyed=key_image(raw); trimmed,box=trim_alpha(keyed,2); l,t,r,b=box
        offset=(round((l+r)/2*1920/raw.width-960),round((t+b)/2*1080/raw.height-540))
        return [(trimmed,f"{name}_crop","center",offset,False)]
    cells=slice_grid(raw,info["cols"],info["rows"]) if mode in ("grid","loop") else [raw]
    keyed_cells=[key_image(cell) for cell in cells]
    frames=[trim_alpha(cell,4)[0] for cell in keyed_cells]; target=SIZES.get(size)
    if mode=="trans":
        return [(contain(frames[0],target) if target else frames[0],f"{name}_trans","center",(0,0),False)]
    if mode=="grid":
        edge_cuts=[_source_edge_cut(cell) for cell in keyed_cells]
        return [(contain(frame,target) if target else frame,f"{name}_{i:02d}_trans","center",(0,0),edge_cuts[i-1])
                for i,frame in enumerate(frames,1)]
    if mode=="loop" and _is_row_grouped_loop(source.parent,info,source,root):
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



def _expected_output_stems(folder,info,source=None,root=None):
    name,mode=info["name"],info["mode"]
    if mode in ("full","fulltrans","crop","trans"):
        return (f"{name}_{mode}",)
    if mode=="grid":
        return tuple(f"{name}_{index:02d}_trans"
                     for index in range(1,info["cols"]*info["rows"]+1))
    if _is_row_grouped_loop(folder,info,source,root):
        return tuple(
            f"{name}_trans_g{group:02d}_f{frame:02d}"
            for group in range(1,info["rows"]+1)
            for frame in range(1,info["cols"]+1)
        )
    return tuple(f"{name}_trans_f{frame:02d}"
                 for frame in range(1,info["cols"]*info["rows"]+1))

def _matching_outputs(folder,info,source=None,root=None):
    expected=set(_expected_output_stems(folder,info,source,root))
    return [
        path for path in folder.iterdir()
        if path.is_file() and path.suffix.lower()==".webp"
        and path.stem.rsplit("_",1)[0] in expected
        and path.name.endswith(("_QA.webp","_OK.webp","_FAIL.webp"))
    ]

def _has_processed(folder,info,source=None,root=None):
    matches=_matching_outputs(folder,info,source,root)
    if any(path.name.endswith("_FAIL.webp") for path in matches):
        return False
    return any(path.name.endswith(("_QA.webp","_OK.webp")) for path in matches)

def _remove_previous_failures(folder,info,meta,source=None,root=None):
    stale=[path for path in _matching_outputs(folder,info,source,root) if path.name.endswith("_FAIL.webp")]
    stale_names={path.name for path in stale}
    for path in stale:
        path.unlink()
    if stale_names:
        meta["assets"]=[entry for entry in meta.get("assets",[]) if entry.get("file") not in stale_names]
    return stale_names

def _save(image,source,stem,size,anchor,offset,frames,edges,check_key_halo=True,approved_stale=False,require_transparency=False,forced_failure=None):
    approved=source.parent/f"{stem}_OK.webp"
    if approved.is_file() and not approved_stale:
        record={"file":approved.name,"w":image.width,"h":image.height,"anchor":anchor,
                "offset_x":offset[0],"offset_y":offset[1],"frames":frames,
                "sha256":hashlib.sha256(approved.read_bytes()).hexdigest(),
                "status":"OK","reason":None,"approval":"approved"}
        group_match=re.search(r"_trans_g(\d+)_f(\d+)$",stem)
        if group_match:
            record["loop_group"]=int(group_match.group(1))
            record["loop_frame"]=int(group_match.group(2))
        return approved,record

    reason=forced_failure or qa_fail(image,edges,check_key_halo=check_key_halo,require_transparency=require_transparency)
    status="FAIL" if reason else "QA"
    out=source.parent/f"{stem}_{status}.webp"
    _encode(image,out,size)
    record={"file":out.name,"w":image.width,"h":image.height,"anchor":anchor,
            "offset_x":offset[0],"offset_y":offset[1],"frames":frames,
            "sha256":hashlib.sha256(out.read_bytes()).hexdigest(),"status":status,"reason":reason}
    if approved.is_file():
        record["approval"]="stale"
        record["supersedes_ok"]=True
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
        if not isinstance(item,dict):
            continue
        target_value=item.get("target_path") or item.get("target") or item.get("repo_target_path") or item.get("repo_path")
        if not isinstance(target_value,str):
            continue
        target=Path(target_value)
        try:
            target_relative=target.relative_to("game_assets")
        except ValueError:
            continue
        if target_relative.parent==expected_parent and target_relative.stem.casefold()==relative.stem.casefold():
            return item
    return None


def _integration_sequence_for_frame(record_name,integration):
    resolved=integration.get("integration_resolved") if isinstance(integration.get("integration_resolved"),dict) else {}
    sequences=integration.get("sequences") or resolved.get("sequences") or []
    if not isinstance(sequences,list) or not sequences:
        return None,None
    layout=integration.get("layout") or resolved.get("layout")
    match=re.search(r"_trans_g(\d+)_f(\d+)$",record_name)
    if layout=="row_groups":
        if not match:
            return None,None
        group=int(match.group(1))
        sequence=next((item for item in sequences if isinstance(item,dict) and item.get("row")==group),None)
        if sequence is None and 1<=group<=len(sequences):
            sequence=sequences[group-1]
        return sequence,group
    return sequences[0],None


def _apply_scene_integration_to_record(record,integration):
    """Attach additive resolved metadata while retaining all explicit nulls."""
    if not isinstance(record,dict) or not isinstance(integration,dict):
        return False
    changed=False
    payload={key:value for key,value in integration.items() if key!="target_path"}
    if record.get("integration")!=payload:
        record["integration"]=payload
        changed=True
    resolved=integration.get("integration_resolved")
    if not isinstance(resolved,dict):
        resolved={
            "layout":integration.get("layout"),
            "sequences":integration.get("sequences",[]),
            "background":integration.get("background"),
            "blend_mode":integration.get("blend_mode"),
            "anchor_source":integration.get("anchor_source",integration.get("anchor")),
            "layer":integration.get("layer"),
        }
    if record.get("integration_resolved")!=resolved:
        record["integration_resolved"]=resolved
        changed=True

    filename=record.get("file","")
    output_stem=Path(filename).stem
    for suffix in ("_QA","_OK","_FAIL"):
        if output_stem.endswith(suffix):
            output_stem=output_stem[:-len(suffix)]
            break
    sequence,group=_integration_sequence_for_frame(output_stem,integration)
    if sequence is not None:
        sequence_record=dict(sequence)
        sequence_record["group"]=group
        resolved_sequences=resolved.get("sequences")
        if isinstance(resolved_sequences,list):
            resolved_sequence=next((
                item for index,item in enumerate(resolved_sequences,1)
                if isinstance(item,dict) and (
                    item.get("row")==group if group is not None else index==1
                )
            ),None)
            for field in ("fps","playback","order","trigger","reverse_playback","reverse_trigger"):
                sequence_record[field]=(
                    resolved_sequence.get(field) if isinstance(resolved_sequence,dict) else None
                )
        frames_per_sequence=integration.get("frames_per_sequence")
        if frames_per_sequence is None:
            frames_per_sequence=resolved.get("frames_per_sequence")
        sequence_record["frames_per_sequence"]=frames_per_sequence
        if record.get("sequence")!=sequence_record:
            record["sequence"]=sequence_record
            changed=True

    anchor_source=integration.get("anchor_source")
    if anchor_source is None:
        anchor_source=resolved.get("anchor_source",integration.get("anchor"))
    anchor_applied=record.get("anchor")
    for key,value in (("anchor_source",anchor_source),("anchor_applied",anchor_applied)):
        if key not in record or record.get(key)!=value:
            record[key]=value
            changed=True
    if anchor_source and anchor_applied and anchor_source!=anchor_applied:
        warning=f"Manifest anchor {anchor_source!r} differs from processor anchor {anchor_applied!r}."
        if record.get("anchor_warning")!=warning:
            record["anchor_warning"]=warning
            changed=True
    elif "anchor_warning" in record:
        del record["anchor_warning"]
        changed=True
    for key in ("blend_mode","layer","background"):
        value=integration.get(key)
        if value is None:
            value=resolved.get(key)
        if key not in record or record.get(key)!=value:
            record[key]=value
            changed=True
    return changed


def _apply_scene_integration_to_existing(meta,source,root,matched_sink=None):
    """Attach scene manifest metadata to outputs that were already processed."""
    integration=_scene_integration_metadata(source,root)
    if not integration:
        return False
    info=parse_source_name(source)
    expected=set(_expected_output_stems(Path(source).parent,info,source,root))
    changed=False
    for record in meta.get("assets",[]):
        if not isinstance(record,dict) or not isinstance(record.get("file"),str):
            continue
        output_stem=Path(record["file"]).stem
        for suffix in ("_QA","_OK","_FAIL"):
            if output_stem.endswith(suffix):
                output_stem=output_stem[:-len(suffix)]
                break
        if output_stem in expected:
            if matched_sink is not None:
                matched_sink.append(record)
            changed=_apply_scene_integration_to_record(record,integration) or changed
    return changed


def _write_key_diagnostics(diagnostics,source,root,diagnostics_dir):
    """Write side-by-side source, pass-A, pass-B and final-alpha diagnostics."""
    if not diagnostics or diagnostics_dir is None:
        return None, None
    source_path=Path(source)
    try:
        relative=source_path.resolve().relative_to(Path(root).resolve())
    except ValueError:
        relative=Path(source_path.name)
    destination=Path(diagnostics_dir)/relative.parent/(relative.stem+"_key_diagnostics.png")
    destination.parent.mkdir(parents=True,exist_ok=True)
    panel_width,panel_height,label_height=240,180,24
    panel_labels=("Original","Pass A · außen","Pass B · innen/Kante","Finale Freistellung")
    board=Image.new("RGB",(panel_width*4,(panel_height+label_height)*len(diagnostics)),(232,232,232))
    draw=ImageDraw.Draw(board)
    records=[]
    for index,item in enumerate(diagnostics,1):
        source_image=item["source"].convert("RGB")
        pass_a=item["pass_a_mask"].convert("RGB")
        pass_b=item["pass_b_mask"].convert("RGB")
        final=item["result"].convert("RGBA")
        checker=Image.new("RGBA",final.size,(220,220,220,255))
        checker_draw=ImageDraw.Draw(checker)
        for y in range(0,final.height,12):
            for x in range(0,final.width,12):
                if (x//12+y//12)%2:
                    checker_draw.rectangle((x,y,x+11,y+11),fill=(180,180,180,255))
        checker.alpha_composite(final)
        panels=(source_image,pass_a,pass_b,checker.convert("RGB"))
        y_offset=(index-1)*(panel_height+label_height)
        for panel_index,(label,panel) in enumerate(zip(panel_labels,panels)):
            x_offset=panel_index*panel_width
            draw.text((x_offset+5,y_offset+4),label,fill=(20,20,20))
            panel=panel.copy()
            panel.thumbnail((panel_width-8,panel_height-8),Image.Resampling.LANCZOS)
            px=x_offset+(panel_width-panel.width)//2
            py=y_offset+label_height+(panel_height-panel.height)//2
            board.paste(panel,(px,py))
        records.append({
            "frame":index,
            "profile":item.get("profile"),
            "metrics":item.get("metrics",{}),
            "key_rgb":item.get("key_rgb"),
            "stage_a_pixels":item.get("stage_a_pixels",0),
            "stage_b_enclosed_pixels":item.get("stage_b_enclosed_pixels",0),
            "stage_b_edge_pixels":item.get("stage_b_edge_pixels",0),
            "stage_b_unremoved_small_components":item.get("stage_b_unremoved_small_components",0),
        })
    board.save(destination,format="PNG",optimize=True)
    metadata_path=destination.with_suffix(".json")
    metadata_path.write_text(
        json.dumps({"source":relative.as_posix(),"pipeline":"two_pass_v1","frames":records},
                   ensure_ascii=False,indent=2)+"\n",
        encoding="utf-8"
    )
    return destination,metadata_path


def process_file(source,root,qa_dir,approved_stale=False,keying_pipeline="legacy",diagnostics_dir=None):
    info=parse_source_name(source)
    integration=_scene_integration_metadata(source,root)
    resolved=integration.get("integration_resolved",{}) if isinstance(integration,dict) else {}
    if not isinstance(resolved,dict):
        resolved={}
    declared_layer=integration.get("layer") if isinstance(integration,dict) else None
    if declared_layer is None:
        declared_layer=resolved.get("layer")
    if declared_layer:
        try:
            relative_source=Path(source).resolve().relative_to(Path(root).resolve())
        except ValueError:
            relative_source=Path()
        if len(relative_source.parts)>=3 and relative_source.parts[0]=="scenes":
            actual_layer=relative_source.parts[2]
            if str(declared_layer).casefold()!=actual_layer.casefold():
                raise ValueError(
                    f"Manifest layer {declared_layer!r} does not match source layer {actual_layer!r} "
                    f"for {Path(source).name}."
                )
    blend_mode=(integration.get("blend_mode") if isinstance(integration,dict) else None) or resolved.get("blend_mode")
    if blend_mode in {"screen","plus"} and info["mode"]!="full":
        raise ValueError(
            f"blend_mode={blend_mode!r} requires mode=full (no keying); "
            f"{Path(source).name} declares mode={info['mode']!r}."
        )

    keyer_warnings=[]
    key_diagnostics=[]
    plan=_plan(source,info,root,keyer_warnings,keying_pipeline,key_diagnostics)
    outputs=[]; records=[]; failures=[]
    layout=integration.get("layout") if isinstance(integration,dict) else None
    if not layout:
        layout=resolved.get("layout")
    row_grouped=layout=="row_groups" or _is_row_grouped_loop(source.parent,info,source,root)
    frames_per_sequence=integration.get("frames_per_sequence") if isinstance(integration,dict) else None
    if not isinstance(frames_per_sequence,int) or frames_per_sequence<1:
        frames_per_sequence=info["cols"] if row_grouped else len(plan)
    check_key_halo=info["mode"]!="full"
    background=integration.get("background") if isinstance(integration,dict) else None
    if background is None:
        background=resolved.get("background")
    background_kind,_=_parse_key_background(background)
    require_transparency=info["mode"]!="full" and background_kind!="skip"
    keying_was_skipped=any(
        "automatic keying was skipped" in warning.casefold()
        or "no magenta chroma key was inferred" in warning.casefold()
        for warning in keyer_warnings
    )
    forced_failure=(
        "Hintergrund nicht freigestellt: kein Magenta-Key erkannt und keine Quell-Transparenz vorhanden"
        if require_transparency and keying_was_skipped else None
    )
    for image,stem,anchor,offset,edges in plan:
        out,record=_save(
            image,source,stem,info["size"],anchor,offset,
            frames_per_sequence if row_grouped else len(plan),
            edges,check_key_halo,(approved_stale or keying_pipeline=="two-pass"),require_transparency,forced_failure
        )
        if integration:
            _apply_scene_integration_to_record(record,integration)
        if keyer_warnings:
            record["processing_warnings"]=list(dict.fromkeys(keyer_warnings))
        outputs.append(out); records.append(record)
        if record.get("status")=="FAIL" or record.get("reason"):
            failures.append(f"{record.get('file',out.name)}: {record.get('reason') or 'QA failure'}")

    if keying_pipeline=="two-pass" and key_diagnostics:
        diagnostic_image,diagnostic_json=_write_key_diagnostics(
            key_diagnostics,source,root,diagnostics_dir
        )
        for index,record in enumerate(records):
            if index>=len(key_diagnostics):
                break
            item=key_diagnostics[index]
            record["keying_pipeline"]="two_pass_v1"
            record["key_profile"]=item.get("profile")
            record["key_metrics"]=item.get("metrics",{})
            record["key_stage_a_pixels"]=item.get("stage_a_pixels",0)
            record["key_stage_b_enclosed_pixels"]=item.get("stage_b_enclosed_pixels",0)
            record["key_stage_b_edge_pixels"]=item.get("stage_b_edge_pixels",0)
            if diagnostic_image is not None:
                record["key_diagnostics_image"]=diagnostic_image.as_posix()
                record["key_diagnostics_metadata"]=diagnostic_json.as_posix()
    return outputs,records,failures



def _mark_approved_records_stale(meta,records):
    by_file={record.get("file"):record for record in records if isinstance(record,dict)}
    changed=False
    for record in meta.get("assets",[]):
        if not isinstance(record,dict) or not str(record.get("file","")).endswith("_OK.webp"):
            continue
        replacement=record["file"][:-len("_OK.webp")]+"_QA.webp"
        if replacement in by_file:
            for key,value in (("approval","stale"),("superseded_by",replacement)):
                if record.get(key)!=value:
                    record[key]=value
                    changed=True
    return changed


def evaluate_qa_gate(result: dict[str, Any], waiver_data: Any) -> list[dict[str, Any]]:
    """Return FAIL frames not explicitly acknowledged by a dated file/asset waiver."""
    if isinstance(waiver_data, list):
        waivers = waiver_data
    elif isinstance(waiver_data, dict):
        waivers = waiver_data.get("waivers", [])
    else:
        waivers = []
    if not isinstance(waivers, list):
        result.setdefault("failed_sources", []).append({
            "source": "qa_waivers.json",
            "error": "waivers must be an array",
        })
        waivers = []

    valid: list[dict[str, Any]] = []
    for index, waiver in enumerate(waivers):
        if not isinstance(waiver, dict):
            result.setdefault("failed_sources", []).append({
                "source": "qa_waivers.json",
                "error": f"waiver {index} must be an object",
            })
            continue
        target = waiver.get("file") or waiver.get("asset")
        reason = waiver.get("reason")
        date_value = waiver.get("date")
        try:
            if not isinstance(target, str) or not target.strip():
                raise ValueError("requires a non-empty file or asset")
            if not isinstance(reason, str) or not reason.strip():
                raise ValueError("requires a non-empty reason")
            if not isinstance(date_value, str):
                raise ValueError("requires an ISO date")
            dt.date.fromisoformat(date_value)
        except ValueError as exc:
            result.setdefault("failed_sources", []).append({
                "source": "qa_waivers.json",
                "error": f"waiver {index}: {exc}",
            })
            continue
        valid.append(waiver)

    unwaived = []
    for frame in result.get("fail_frames", []):
        if not isinstance(frame, dict):
            unwaived.append({"file": "<unknown>", "reason": "Malformed FAIL frame record"})
            continue
        file_name = str(frame.get("file", ""))
        asset_name = str(frame.get("asset", ""))
        acknowledged = any(
            (waiver.get("file") and waiver["file"] == file_name)
            or (waiver.get("asset") and waiver["asset"] == asset_name)
            for waiver in valid
        )
        if not acknowledged:
            unwaived.append(frame)
    return unwaived


def _write_process_summary(
    result: dict[str, Any],
    result_path: Path,
    unwaived: list[dict[str, Any]],
) -> None:
    """Persist machine-readable results and append a concise GitHub Actions summary."""
    result_path = Path(result_path)
    result_path.parent.mkdir(parents=True, exist_ok=True)
    payload = dict(result)
    payload["unwaived_fail_frames"] = list(unwaived)
    result_path.write_text(
        json.dumps(payload, ensure_ascii=False, indent=2) + "\n",
        encoding="utf-8",
    )

    summary_path = os.environ.get("GITHUB_STEP_SUMMARY")
    if not summary_path:
        return
    failed = result.get("failed_sources", [])
    fail_frames = result.get("fail_frames", [])
    lines = [
        "## Asset-Processing – QA-Zusammenfassung",
        "",
        "| Ergebnis | Anzahl |",
        "|---|---:|",
        f"| Verarbeitet | {int(result.get('processed', 0))} |",
        f"| Übersprungen | {int(result.get('skipped', 0))} |",
        f"| Metadaten aktualisiert | {len(result.get('metadata_updated', []))} |",
        f"| Fehlerhafte Quellen | {len(failed)} |",
        f"| QA-FAIL-Frames | {len(fail_frames)} |",
        f"| Nicht quittierte FAIL-Frames | {len(unwaived)} |",
        "",
    ]
    if failed:
        lines.extend(["### Fehlerhafte Quellen", ""])
        lines.extend(
            f"- {item.get('source', '?')}: {item.get('error', 'unknown error')}"
            for item in failed if isinstance(item, dict)
        )
        lines.append("")
    if unwaived:
        lines.extend(["### Nicht quittierte QA-FAILs", ""])
        lines.extend(
            f"- {item.get('file', '?')} ({item.get('asset', '?')}): {item.get('reason', 'QA failure')}"
            for item in unwaived if isinstance(item, dict)
        )
        lines.append("")
    with open(summary_path, "a", encoding="utf-8") as handle:
        handle.write("\n".join(lines) + "\n")


def process_root(root="game_assets",qa_dir="build/asset-qa",only=None,force=False,plan=None,keying_pipeline="legacy",diagnostics_dir=None):
    root=Path(root).resolve(); qa_dir=Path(qa_dir).resolve()
    if not root.is_dir(): raise FileNotFoundError(f"Asset root not found: {root}")
    result={"processed":0,"skipped":0,"metadata_updated":[],"failed_sources":[],"fail_frames":[]}
    plan_render={}
    plan_metadata={}
    if plan is not None:
        if plan.get("errors"):
            raise ValueError(f"Asset plan contains errors: {plan['errors']}")
        plan_render={item["source"]:item for item in plan.get("render",[]) if isinstance(item,dict) and isinstance(item.get("source"),str)}
        plan_metadata={item["source"]:item for item in plan.get("metadata_only",[]) if isinstance(item,dict) and isinstance(item.get("source"),str)}
        planned=set(plan_render)|set(plan_metadata)
    folders=sorted({p.parent for p in root.rglob("*") if p.is_file()})
    candidates=sorted(
        p for folder in folders
        if not (folder.relative_to(root).parts and folder.relative_to(root).parts[0] in {"style_anchors","_inbox_unmapped","_transfer_logs","_state"})
        for p in folder.iterdir()
        if p.is_file() and p.suffix.lower() in EXTS and p.stem.endswith("_NEW")
    )
    if plan is not None:
        selected=[source for source in candidates if source.relative_to(root).as_posix() in planned]
    else:
        selected=resolve_asset_selection(only or [],candidates,root) if only else candidates
    selected_set=set(selected)
    ledger_success=set()

    for folder in folders:
        rel=folder.relative_to(root)
        if rel.parts and rel.parts[0] in {"style_anchors","_inbox_unmapped","_transfer_logs","_state"}:
            continue
        sources=sorted(p for p in folder.iterdir() if p in selected_set)
        if not sources:
            continue
        report=["# Asset QA Report","",f"Source folder: {rel.as_posix() or '.'}",""]
        meta_path=folder/"assets_meta.json"
        try:
            meta=json.loads(meta_path.read_text(encoding="utf-8")) if meta_path.exists() else {"assets":[]}
            if not isinstance(meta,dict): raise ValueError("assets_meta.json root must be an object")
        except Exception as exc:
            result["failed_sources"].append({"source":meta_path.relative_to(root).as_posix(),"error":f"Invalid metadata: {exc}"})
            meta={"assets":[]}
        if not isinstance(meta.get("assets"),list):
            result["failed_sources"].append({"source":meta_path.relative_to(root).as_posix(),"error":"assets_meta.json assets must be an array"})
            meta["assets"]=[]
        folder_outputs=[]; metadata_changed=False
        for source in sources:
            relative_source=source.relative_to(root).as_posix()
            try:
                info=parse_source_name(source)
            except ValueError as exc:
                result["failed_sources"].append({"source":relative_source,"error":str(exc)})
                report.append(f"- FAIL {source.name}: {exc}")
                continue

            if plan is not None and relative_source in plan_metadata:
                matched_records=[]
                changed=_apply_scene_integration_to_existing(meta,source,root,matched_records)
                if matched_records:
                    metadata_changed=changed or metadata_changed
                    ledger_success.add(relative_source)
                    if changed:
                        result["metadata_updated"].append(relative_source)
                        report.append(f"- META {source.name}: integration metadata updated without image rendering")
                    else:
                        report.append(f"- META-SKIP {source.name}: existing frame metadata already matches the scene record")
                else:
                    result["failed_sources"].append({
                        "source":relative_source,
                        "error":"Metadata-only plan found no matching existing QA/OK/FAIL frame records to update.",
                    })
                    report.append(f"- FAIL {source.name}: no matching output metadata records for metadata-only update")
                continue

            plan_item=plan_render.get(relative_source) if plan is not None else None
            if plan is not None and plan_item is None:
                continue
            if plan is None and not force and _has_processed(folder,info,source,root):
                result["skipped"]+=1
                if _apply_scene_integration_to_existing(meta,source,root):
                    metadata_changed=True
                report.append(f"- SKIP {source.name}: processed sibling already exists")
                continue

            if info["mode"]=="loop" and info["rows"]>1 and not _is_row_grouped_loop(folder,info,source,root):
                stale_grouped=[
                    candidate for candidate in folder.glob(f"{info['name']}_trans_g*_f*_*.webp")
                    if re.fullmatch(rf"{re.escape(info['name'])}_trans_g\d+_f\d+_(QA|OK|FAIL)\.webp",candidate.name,re.I)
                ]
                if stale_grouped:
                    stale_names={candidate.name for candidate in stale_grouped}
                    for candidate in stale_grouped:
                        candidate.unlink()
                    meta["assets"]=[entry for entry in meta["assets"] if entry.get("file") not in stale_names]
            _remove_previous_failures(folder,info,meta,source,root)
            print(f"Processing image source: {relative_source}",flush=True)
            try:
                stale_ok=bool(plan_item and plan_item.get("stale_ok"))
                outs,records,failures=process_file(source,root,qa_dir,approved_stale=stale_ok,keying_pipeline=keying_pipeline,diagnostics_dir=diagnostics_dir)
                if stale_ok:
                    metadata_changed=_mark_approved_records_stale(meta,records) or metadata_changed
                names={record["file"] for record in records}
                meta["assets"]=[entry for entry in meta["assets"] if entry.get("file") not in names]
                meta["assets"].extend(records)
                folder_outputs.extend(path for path in outs if path.name.endswith(("_QA.webp","_FAIL.webp")))
                result["processed"]+=1
                ledger_success.add(relative_source)
                for record in records:
                    if record.get("status")=="FAIL" or record.get("reason"):
                        result["fail_frames"].append({
                            "source":relative_source,"file":record.get("file",""),
                            "asset":info["name"],"reason":record.get("reason") or "QA failure"
                        })
                report.append(f"- {'FAIL' if failures else 'QA'} {source.name}: {len(records)} output(s)")
                report.extend(f"  - {failure}" for failure in failures)
            except Exception as exc:
                result["failed_sources"].append({
                    "source":relative_source,"error":f"{type(exc).__name__}: {exc}"
                })
                report.append(f"- FAIL {source.name}: {type(exc).__name__}: {exc}")

        if folder_outputs or metadata_changed:
            meta["assets"]=sorted(meta["assets"],key=lambda entry:str(entry.get("file","")).casefold())
            meta_path.write_text(json.dumps(meta,indent=2,ensure_ascii=False)+"\n",encoding="utf-8")
        if folder_outputs:
            all_outputs=sorted(
                path for path in folder.iterdir()
                if path.is_file() and path.suffix.lower()==".webp"
                and path.name.endswith(("_QA.webp","_OK.webp","_FAIL.webp"))
            )
            _contact(folder,root,all_outputs,qa_dir)
        if len(report)>4:
            (folder/"QA_REPORT.md").write_text("\n".join(report)+"\n",encoding="utf-8")

    if plan is not None and ledger_success:
        from plan_game_assets import update_ledger
        update_ledger(root,plan,ledger_success)
    return result



def main():
    p=argparse.ArgumentParser(description=__doc__)
    p.add_argument("--root",default="game_assets"); p.add_argument("--qa-dir",default="build/asset-qa")
    p.add_argument("--only",action="append",default=[]); p.add_argument("--force",action="store_true")
    p.add_argument("--plan",help="Process only render/metadata_only items from build/plan.json")
    p.add_argument("--gate-result",help="Evaluate a previously written process result without rerendering assets.")
    p.add_argument("--result-file",default="build/asset-qa/process_result.json")
    p.add_argument("--keying-pipeline",choices=("legacy","two-pass"),default="legacy",help="Select legacy keying or the separate two-pass magenta pipeline.")
    p.add_argument("--diagnostics-dir",default=None,help="Write integrated alpha-mask/keying comparison panels for the two-pass pipeline.")
    a=p.parse_args()
    root=Path(a.root)
    if a.force and (a.plan or not a.only):
        print("::error::Forced image processing requires explicit --only selectors and cannot be combined with --plan.")
        return 1
    if a.gate_result:
        try:
            result=json.loads(Path(a.gate_result).read_text(encoding="utf-8"))
        except (OSError, json.JSONDecodeError) as exc:
            print(f"::error::Cannot read processing result: {exc}")
            return 1
    else:
        try:
            plan_data=json.loads(Path(a.plan).read_text(encoding="utf-8")) if a.plan else None
            result=process_root(a.root,a.qa_dir,a.only,a.force,plan_data,a.keying_pipeline,a.diagnostics_dir)
        except Exception as exc:
            result={"processed":0,"skipped":0,"failed_sources":[{"source":"<pipeline>","error":f"{type(exc).__name__}: {exc}"}],"fail_frames":[]}
    waiver_path=root/"qa_waivers.json"
    try:
        waiver_data=json.loads(waiver_path.read_text(encoding="utf-8")) if waiver_path.is_file() else {"waivers":[]}
    except (OSError, json.JSONDecodeError) as exc:
        result.setdefault("failed_sources",[]).append({"source":"qa_waivers.json","error":f"Invalid waiver file: {exc}"})
        waiver_data={"waivers":[]}
    unwaived=evaluate_qa_gate(result,waiver_data)
    if not a.gate_result:
        _write_process_summary(result,Path(a.result_file),unwaived)
    for source in result.get("failed_sources",[]):
        print(f"::error::Processing failed for {source.get('source','?')}: {source.get('error','?')}")
    for frame in unwaived:
        print(f"::error::Unwaived QA FAIL: {frame.get('file','?')}: {frame.get('reason','?')}")
    return 1 if result.get("failed_sources") or unwaived else 0

if __name__=="__main__": raise SystemExit(main())
