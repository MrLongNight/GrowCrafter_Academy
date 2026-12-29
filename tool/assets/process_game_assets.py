#!/usr/bin/env python3
"""Normalize *_NEW image sheets into QA WebP assets. Inputs are never modified. Targeted [asset:] selectors support safe batch reprocessing."""
from __future__ import annotations
import argparse, datetime as dt, hashlib, json, re, statistics, os
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path
from PIL import Image, ImageDraw, ImageOps
import numpy as np
from scipy import ndimage
from typing import Any
from asset_selection import resolve_asset_selection
from s01_pipeline_gates import trim_white_frame_from_magenta_sheet
from two_pass_keyer import (
    _border_connected,
    _connected_to_seeds,
    key_chroma_excess,
    remove_key_two_pass,
)

EXTS = {".png", ".jpg", ".jpeg", ".webp"}
KEY_OUTER_TOLERANCE = 64.0
EDGE_BLEED_RADIUS = 2.0
WEBP_METHOD = 5
_STRUCT_8 = np.ones((3, 3), dtype=bool)
_MAX_WORKERS = max(1, min(4, os.cpu_count() or 2))
SIZES = {"xs": (120, 90), "s": (260, 180), "m": (420, 320), "l": (360, 520), "xl": (550, 720)}
PATTERN = re.compile(r"^(?P<name>[A-Za-z0-9][A-Za-z0-9_-]*)__"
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
    if lowered in {"black","opaque"} or lowered.startswith(("black_","opaque_")):
        return "skip", None
    match=re.fullmatch(r"magenta_#?([0-9a-fA-F]{6})",value,re.I)
    if not match:
        raise ValueError(
            f"Unsupported background directive {background!r}; expected magenta_#RRGGBB, black_*, opaque or opaque_*."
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
    mex=key_chroma_excess(rgb,key_rgb)
    key_mex=max(1.0,float(key_chroma_excess(key_rgb,key_rgb)))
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
    hard_key=(distance<=inner)&visible&~keep
    outside_core=_border_connected(hard_key)
    jpeg_ring=(distance<=max(inner,26.0))&(mex>=215.0)&visible&~keep
    if outside_core.any():
        outside_core=_border_connected(outside_core|jpeg_ring)
    near_outside_1=ndimage.binary_dilation(outside_core,iterations=1) if outside_core.any() else np.zeros(rgb.shape[:2],dtype=bool)
    enclosed_core=(
        hard_key
        |((distance<=max(inner,26.0))&(mex>=190.0)&visible&~keep&~near_outside_1)
    )&~outside_core
    bg_core=outside_core|enclosed_core

    near_bg_1=ndimage.binary_dilation(bg_core,iterations=1)
    near_bg_4=ndimage.binary_dilation(bg_core,iterations=4)
    narrow_cand=(
        (mex>=90.0)&(rgb[:,:,1]<=42.0)&(np.abs(rgb[:,:,0]-rgb[:,:,2])<=36.0)
        &(rgb[:,:,0]>=115.0)&(rgb[:,:,2]>=105.0)&visible&~bg_core&~keep
    )
    narrow_soft=np.zeros(rgb.shape[:2],dtype=bool)
    if narrow_cand.any():
        nl,nc=ndimage.label(narrow_cand,structure=_STRUCT_8)
        ncounts=np.bincount(nl.ravel(),minlength=nc+1)
        eroded_n=ndimage.binary_erosion(narrow_cand,structure=_STRUCT_8,border_value=0)
        interior_n=np.bincount(nl.ravel(),weights=eroded_n.ravel().astype(np.float64),minlength=nc+1)
        nvalid=np.zeros(nc+1,dtype=bool)
        nvalid[1:]=(ncounts[1:]>=3)&((interior_n[1:]/np.maximum(ncounts[1:],1))<0.65)
        narrow_soft=nvalid[nl]

    strict_clean_fg=visible&~bg_core&~narrow_soft&~keep&(~near_bg_1)&(mex<=8.0)
    if strict_clean_fg.any():
        clean_fg=strict_clean_fg
    else:
        clean_fg=(distance>=outer)&visible&~bg_core&~keep
        if not clean_fg.any():
            clean_fg=visible&~bg_core&~keep

    translucent_cand=(
        (mex>50.0)|((mex>10.0)&(rgb[:,:,0]>145.0)&((rgb[:,:,1]>20.0)|(rgb[:,:,2]>110.0)))
    )&visible&~keep
    connected_wisp=_connected_to_seeds(translucent_cand,bg_core) if bg_core.any() else np.zeros(rgb.shape[:2],dtype=bool)
    narrow_band=(
        ndimage.binary_dilation(narrow_soft,iterations=1)&(mex>50.0)&visible&~bg_core&~keep
    ) if narrow_soft.any() else np.zeros(rgb.shape[:2],dtype=bool)

    soft_band=(
        ((distance>inner)&detected&~bg_core&~keep)
        |(near_bg_4&~bg_core&visible&~keep&(mex>50.0))
        |connected_wisp
        |narrow_band
    )

    key_alpha=np.ones(rgb.shape[:2],dtype=np.float32)
    key_alpha[bg_core]=0.0
    fg_distances=None
    fg_nearest=None
    reliable_map=np.zeros(rgb.shape[:2],dtype=bool)
    if clean_fg.any():
        fg_distances,fg_nearest=ndimage.distance_transform_edt(
            ~clean_fg,return_distances=True,return_indices=True
        )
    if soft_band.any():
        if fg_nearest is not None:
            obs=rgb[soft_band]
            foreground_rgb=rgb[fg_nearest[0][soft_band],fg_nearest[1][soft_band]]
            foreground_vector=foreground_rgb-key_rgb[None,:]
            observed_vector=obs-key_rgb[None,:]
            denominator=np.sum(foreground_vector*foreground_vector,axis=1)
            numerator=np.sum(observed_vector*foreground_vector,axis=1)
            fallback=np.clip((distance[soft_band]-inner)/(outer-inner),0.0,1.0)
            proj=np.clip(
                np.divide(numerator,denominator,out=fallback.copy(),where=denominator>1.0),
                0.0,1.0,
            )
            residual=np.linalg.norm(observed_vector-proj[:,None]*foreground_vector,axis=1)
            fg_len=np.linalg.norm(foreground_vector,axis=1)
            near_solid=fg_distances[soft_band]<=4.5
            use_proj=(denominator>1.0)&(residual<=np.maximum(22.0,fg_len*0.18))&near_solid
            mex_soft=mex[soft_band]
            fg_mex=np.maximum(0.0,key_chroma_excess(foreground_rgb,key_rgb))
            cd_alpha=np.clip(
                (key_mex-mex_soft)/np.maximum(1.0,key_mex-np.where(use_proj,fg_mex,0.0)),
                0.0,1.0,
            )
            alpha=np.where(use_proj,np.minimum(proj,np.where(mex_soft>75.0,cd_alpha+0.04,1.0)),cd_alpha)
            alpha=np.where(alpha<0.05,0.0,alpha)
            key_alpha[soft_band]=alpha
            reliable_map[soft_band]=use_proj
        else:
            # A key-only or very low-contrast sheet has no reliable foreground
            # sample. Retain a bounded matte estimate; QA will reject empty cells.
            key_alpha[soft_band]=np.clip((distance[soft_band]-inner)/(outer-inner),0.0,1.0)
    key_alpha[keep]=1.0

    removed=(key_alpha<0.999)&~keep&visible
    if large_region_threshold>0 and removed.any() and warning_sink is not None:
        labels,count=ndimage.label(removed,structure=_STRUCT_8)
        if count>0:
            boundary_labels=set(np.unique(np.concatenate((
                labels[0,:],labels[-1,:],labels[:,0],labels[:,-1]
            ))).tolist())
            sizes=np.bincount(labels.ravel(),minlength=count+1)
            for component in range(1,count+1):
                size=int(sizes[component])
                if size>=large_region_threshold and component not in boundary_labels:
                    warning_sink.append(
                        f"Removed enclosed magenta region of {size} pixels inside the motif; review whether it should be listed in keep_magenta_regions."
                    )

    soft=(key_alpha>0.0)&(key_alpha<0.999)&~keep&visible
    if soft.any():
        a_col=key_alpha[soft,None]
        recovered=np.clip((rgb[soft]-(1.0-a_col)*key_rgb[None,:])/np.maximum(a_col,1.0/255.0),0.0,255.0)
        if fg_nearest is not None:
            fg_soft=rgb[fg_nearest[0][soft],fg_nearest[1][soft]]
            blend_w=np.where(reliable_map[soft,None],np.clip(a_col/0.40,0.0,1.0),1.0)
            recovered=blend_w*recovered+(1.0-blend_w)*fg_soft
        pixels[:,:,:3][soft]=np.clip(np.rint(recovered),0,255).astype(np.uint8)

    output_alpha=np.clip(alpha_original*key_alpha,0.0,1.0)
    output_alpha[keep]=alpha_original[keep]

    semi_or_trans=output_alpha<0.98
    if semi_or_trans.any() and fg_nearest is not None:
        despill_band=ndimage.binary_dilation(semi_or_trans,iterations=5)&(output_alpha>0.03)&visible&~keep
        if despill_band.any():
            px=pixels[:,:,:3][despill_band].astype(np.float32)
            fg_d=rgb[fg_nearest[0][despill_band],fg_nearest[1][despill_band]]
            allowed=np.maximum(0.0,key_chroma_excess(fg_d,key_rgb))
            allowed=np.where(allowed<=8.0,0.0,allowed)
            spill=np.maximum(0.0,key_chroma_excess(px,key_rgb)-allowed)
            hs=spill>0.5
            if hs.any():
                sp=spill[hs]
                px_s=px[hs].copy()
                bright=px_s[:,1]>90.0
                px_s[:,0]=np.clip(px_s[:,0]-np.where(bright,sp*0.72,sp),0,255)
                px_s[:,2]=np.clip(px_s[:,2]-np.where(bright,sp*0.72,sp),0,255)
                px_s[:,1]=np.clip(px_s[:,1]+np.where(bright,sp*0.28,0.0),0,255)
                px[hs]=px_s
                pixels[:,:,:3][despill_band]=np.rint(px).astype(np.uint8)

    pixels[:,:,3]=np.rint(output_alpha*255.0).astype(np.uint8)

    # Extend foreground RGB a few pixels underneath zero-alpha areas and zero distant
    # transparent pixels to prevent GPU edge fringes while speeding up WebP encoding.
    transparent=output_alpha<=0.03
    visible_foreground=(output_alpha>0.20)&visible
    if not visible_foreground.any():
        visible_foreground=(output_alpha>0.03)&visible
    if transparent.any() and visible_foreground.any():
        distances,nearest=ndimage.distance_transform_edt(
            ~visible_foreground,return_distances=True,return_indices=True
        )
        bleed=transparent&(distances<=EDGE_BLEED_RADIUS+0.5)
        pixels[:,:,:3][bleed]=pixels[nearest[0][bleed],nearest[1][bleed],:3]
        far_trans=(pixels[:,:,3]==0)&(distances>EDGE_BLEED_RADIUS+0.5)
        pixels[:,:,:3][far_trans]=0

    return Image.fromarray(pixels,mode="RGBA")



def _source_edge_cut(image,*,check_top=True,check_bottom=True,check_left=True,check_right=True):
    alpha=np.asarray(image.convert("RGBA").getchannel("A"),dtype=np.uint8)
    if alpha.size==0:
        return False
    sides=[]
    if check_top: sides.append(alpha[0,:])
    if check_bottom: sides.append(alpha[-1,:])
    if check_left: sides.append(alpha[:,0])
    if check_right: sides.append(alpha[:,-1])
    if not sides:
        return False
    border=np.concatenate(sides)
    return bool(border.size) and float((border>8).mean())>.20


def _cell_edge_cuts(keyed_cells,cols,rows,warning_sink=None):
    """Check interior grid-cut edges for clipped motifs; warn on outer sheet edge touches."""
    cuts=[]
    for index,cell in enumerate(keyed_cells):
        r,c=divmod(index,cols)
        interior_cut=_source_edge_cut(
            cell,
            check_top=r>0,
            check_bottom=r<rows-1,
            check_left=c>0,
            check_right=c<cols-1,
        )
        if not interior_cut and warning_sink is not None:
            outer_touch=_source_edge_cut(
                cell,
                check_top=r==0,
                check_bottom=r==rows-1,
                check_left=c==0,
                check_right=c==cols-1,
            )
            if outer_touch:
                warning_sink.append(
                    f"Cell ({r+1},{c+1}) touches the outer sheet edge (>20 % opaque); review framing during QA."
                )
        cuts.append(interior_cut)
    return cuts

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

_ANCHOR_ALIGNMENT = {
    "top_left": ("left", "top"),
    "top_center": ("center", "top"),
    "center": ("center", "center"),
    "center_left": ("left", "center"),
    "center_right": ("right", "center"),
    "bottom_center": ("center", "bottom"),
}


def _asset_anchor(integration, default="bottom_center"):
    """Read an asset's declared pivot alignment; never silently replace it."""
    resolved = integration.get("integration_resolved", {}) if isinstance(integration, dict) else {}
    if not isinstance(resolved, dict):
        resolved = {}
    anchor = None
    if isinstance(integration, dict):
        anchor = integration.get("anchor")
        if anchor is None:
            anchor = integration.get("anchor_source")
    if anchor is None:
        anchor = resolved.get("anchor_source", resolved.get("anchor"))
    anchor = anchor or default
    if anchor not in _ANCHOR_ALIGNMENT:
        raise ValueError(
            f"Unsupported sprite anchor {anchor!r}; "
            f"expected one of {sorted(_ANCHOR_ALIGNMENT)}."
        )
    return anchor


def _anchor_position(target, content, anchor):
    """Return a top-left offset that puts the selected content anchor on its canvas pivot."""
    if anchor not in _ANCHOR_ALIGNMENT:
        raise ValueError(f"Unsupported sprite anchor {anchor!r}.")
    horizontal, vertical = _ANCHOR_ALIGNMENT[anchor]
    target_width, target_height = target
    content_width, content_height = content
    x = {
        "left": 0,
        "center": (target_width - content_width) // 2,
        "right": target_width - content_width,
    }[horizontal]
    y = {
        "top": 0,
        "center": (target_height - content_height) // 2,
        "bottom": target_height - content_height,
    }[vertical]
    return x, y


def _fit_shared_anchor(images, target=None, anchor="bottom_center"):
    """Place a sequence on one canvas with a shared downscale-only factor and declared anchor."""
    if not images:
        return []
    if anchor not in _ANCHOR_ALIGNMENT:
        raise ValueError(f"Unsupported sprite anchor {anchor!r}.")
    max_width = max(image.width for image in images)
    max_height = max(image.height for image in images)
    if max_width < 1 or max_height < 1:
        raise ValueError("Cannot normalize an empty sprite sheet.")
    if target is None:
        width, height = max_width, max_height
        scale = 1.0
    else:
        width, height = target
        if width < 1 or height < 1:
            raise ValueError(f"Invalid target size: {target!r}")
        # Never enlarge native sprite pixels. Only downscale on true canvas overflow.
        scale = min(1.0, width / max_width, height / max_height)
    fitted_images = []
    for image in images:
        fitted_width = max(1, round(image.width * scale))
        fitted_height = max(1, round(image.height * scale))
        fitted = image.convert("RGBA")
        if fitted.size != (fitted_width, fitted_height):
            fitted = fitted.resize(
                (fitted_width, fitted_height),
                Image.Resampling.LANCZOS,
            )
        canvas = Image.new("RGBA", (width, height), (0, 0, 0, 0))
        # Align the visible sprite bounds to the declared pivot. The trimmed
        # source deliberately retains transparent QA padding; anchoring the
        # padded canvas itself would leave a visible gap at bottom/edge pivots.
        visible_box = fitted.getchannel("A").getbbox()
        if visible_box is None:
            position = _anchor_position((width, height), fitted.size, anchor)
        else:
            left, top, right, bottom = visible_box
            visible_size = (right - left, bottom - top)
            visible_position = _anchor_position((width, height), visible_size, anchor)
            position = (visible_position[0] - left, visible_position[1] - top)
        canvas.alpha_composite(fitted, position)
        canvas.info["applied_scale"] = round(scale, 9)
        canvas.info["native_size"] = [image.width, image.height]
        fitted_images.append(canvas)
    return fitted_images


def _fit_shared_bottom_center(images, target=None):
    """Backward-compatible helper for call sites that explicitly request bottom_center."""
    return _fit_shared_anchor(images, target, "bottom_center")



def cover(image,target=(1920,1080)):
    return ImageOps.fit(image.convert("RGB"),target,method=Image.Resampling.LANCZOS,centering=(.5,.5))

def slice_grid(image,cols,rows):
    if cols<1 or rows<1 or cols*rows>64: raise ValueError("Invalid grid dimensions")
    w,h=image.size
    return [image.crop((round(c*w/cols),round(r*h/rows),round((c+1)*w/cols),round((r+1)*h/rows)))
            for r in range(rows) for c in range(cols)]


def _find_gutter_cuts_1d(density: np.ndarray, count: int) -> list[int]:
    """Find `count - 1` clean background gutter cuts along a 1D foreground density profile."""
    n=len(density)
    uniform=[round(i*n/count) for i in range(count+1)]
    if count<=1 or n<count*4:
        return uniform
    if all(
        float(density[max(0, pos - 3):min(n, pos + 4)].max()) <= 0.002
        for pos in uniform[1:-1]
    ):
        return uniform

    fg=density>0.002
    bands: list[tuple[int,int]]=[]
    in_band=False
    start=0
    for idx,val in enumerate(fg):
        if val and not in_band:
            start=idx; in_band=True
        elif not val and in_band:
            if idx-start>=5:
                bands.append((start,idx-1))
            in_band=False
    if in_band and n-start>=5:
        bands.append((start,n-1))
    if len(bands)==count:
        return [0]+[(bands[i][1]+bands[i+1][0])//2 for i in range(count-1)]+[n]

    gutters: list[tuple[int,int,int,int]]=[]
    in_g=False
    start=0
    for idx,val in enumerate(~fg):
        if val and not in_g:
            start=idx; in_g=True
        elif not val and in_g:
            if start>0 and idx<n:
                gutters.append((start,idx-1,(start+idx-1)//2,idx-start))
            in_g=False
    if len(gutters)>=count-1:
        m=len(gutters)
        cell_size=n/count
        inf=1e18
        dp=np.full((count-1,m),inf,dtype=np.float64)
        parent=np.full((count-1,m),-1,dtype=np.int64)
        for j,(_gs,_ge,gm,gw) in enumerate(gutters):
            if cell_size*0.25<=gm<=n-cell_size*(count-1)*0.25:
                dp[0,j]=((gm-uniform[1])/cell_size)**2-min(gw,40)*0.002
        for k in range(1,count-1):
            for j,(_gs,_ge,gm,gw) in enumerate(gutters):
                for prev in range(j):
                    if dp[k-1,prev]>=inf:
                        continue
                    prev_m=gutters[prev][2]
                    if gm-prev_m<cell_size*0.25 or not fg[prev_m:gm].any():
                        continue
                    cost=dp[k-1,prev]+((gm-uniform[k+1])/cell_size)**2-min(gw,40)*0.002
                    if cost<dp[k,j]:
                        dp[k,j]=cost
                        parent[k,j]=prev
        best_j=int(np.argmin(dp[count-2]))
        if dp[count-2,best_j]<inf:
            chosen=[]
            cur=best_j
            for k in range(count-2,-1,-1):
                chosen.append(gutters[cur][2])
                cur=int(parent[k,cur])
            chosen.reverse()
            if fg[:chosen[0]].any() and fg[chosen[-1]:].any():
                return [0]+chosen+[n]
    return uniform


def slice_sheet(image,cols,rows,background=None,warning_sink=None):
    """Slice a grid/loop sheet, snapping drifted cuts to clean background gutters when needed."""
    if cols<1 or rows<1 or cols*rows>64: raise ValueError("Invalid grid dimensions")
    if cols==1 and rows==1:
        return [image]
    declared_kind,declared_key=_parse_key_background(background)
    if declared_kind=="skip":
        return slice_grid(image,cols,rows)

    rgba=image.convert("RGBA")
    pixels=np.asarray(rgba,dtype=np.uint8)
    alpha=pixels[:,:,3]
    if int(alpha.min())<255 and declared_kind is None:
        is_bg=alpha<=8
    else:
        key=declared_key if declared_kind=="key" else _corner_colour(rgba)
        if key is None:
            return slice_grid(image,cols,rows)
        if not (key[0]>115 and key[2]>75 and key[1]<min(key[0],key[2])*0.58):
            return slice_grid(image,cols,rows)
        rgb=pixels[:,:,:3].astype(np.int16)
        key_arr=np.asarray(key,dtype=np.int16)
        dist=np.max(np.abs(rgb-key_arr[None,None,:]),axis=2)
        mex=np.minimum(rgb[:,:,0],rgb[:,:,2])-rgb[:,:,1]
        is_bg=(dist<=64)|(mex>=130)

    fg=~is_bg
    w,h=rgba.size
    unif_x=[round(i*w/cols) for i in range(cols+1)]
    unif_y=[round(i*h/rows) for i in range(rows+1)]
    xcuts=_find_gutter_cuts_1d(fg.mean(axis=0),cols)
    ycuts=_find_gutter_cuts_1d(fg.mean(axis=1),rows)
    if (xcuts!=unif_x or ycuts!=unif_y) and warning_sink is not None:
        warning_sink.append(
            f"Adjusted drifted grid cuts to clean background gutters (x={xcuts}, y={ycuts})."
        )
    return [image.crop((xcuts[c],ycuts[r],xcuts[c+1],ycuts[r+1]))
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
                    f"LEGACY COMPATIBILITY: deprecated transfer_mapping.sequence_layout fallback used for {target}; "
                    "move layout and sequences into the scene manifest."
                )
                return True
    return False

def _border_key_ratio(im):
    pixels=np.asarray(im.convert("RGBA"),dtype=np.uint8)
    alpha=pixels[:,:,3]
    transparent=alpha<=8
    alpha_ring=ndimage.binary_dilation(
        transparent,structure=_STRUCT_8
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
    pixels=np.asarray(image.convert("RGBA"),dtype=np.uint8)
    alpha=pixels[:,:,3]
    total=max(1,alpha.size)
    visible=int((alpha>8).sum())
    if visible/total < .01: return "leere Zelle: weniger als 1 % sichtbare Pixel"
    if require_transparency and int(alpha.min())>=255:
        return "Hintergrund nicht freigestellt: Sprite-Modus erwartet transparente Pixel"
    if check_key_halo:
        halo_ratio=_border_key_ratio(image)
        if halo_ratio > .005:
            return f"Magenta-Halo im Alpha-Randring: {halo_ratio:.3%} (Grenzwert 0.5 %)"
    if check_cell_edges:
        return "Motiv möglicherweise an ursprünglicher Zellkante abgeschnitten (>20 %)"
    h=pixels.shape[0]
    bottom_start=int(h*.82)
    bottom=pixels[bottom_start:,:,:]
    if bottom.size:
        b_alpha=bottom[:,:,3]
        b_rgb=bottom[:,:,:3]
        max_c=b_rgb.max(axis=2)
        min_c=b_rgb.min(axis=2)
        semi_dark=(b_alpha>16)&(b_alpha<225)&(max_c<125)&((max_c-min_c)<28)
        # JPEG 4:2:0 transport plus the two-pass soft matte can leave a several-pixel
        # semitransparent fringe around legitimate dark outlines. Exclude that local
        # antialias/keying fringe; a detached or broad shadow beyond it still fails QA.
        opaque_near=ndimage.binary_dilation(alpha>=235,structure=_STRUCT_8,iterations=6)[bottom_start:,:]
        outer_shadows=semi_dark&~opaque_near
        # Treat a detached region as a baked shadow only when it has meaningful
        # area and vertical thickness. Thin facial accents (lashes, creases,
        # expression strokes) can legitimately sit below the main opaque feature.
        labels,component_count=ndimage.label(outer_shadows,structure=_STRUCT_8)
        min_area=max(32,int(total*.003))
        min_height=max(4,int(h*.04))
        for component_id in range(1,component_count+1):
            ys,xs=np.where(labels==component_id)
            if len(xs)<min_area:
                continue
            if int(ys.max()-ys.min()+1)<min_height:
                continue
            return "Verdacht auf eingebackenen grauen/schwarzen Außenschatten am unteren Rand"
    return None


def _encode(image,path,size_class):
    alpha=image.convert("RGBA") if image.mode in ("RGBA","LA") else None
    if alpha is not None: image=alpha
    else: image=image.convert("RGB")
    image.save(path,format="WEBP",quality=90,method=WEBP_METHOD,lossless=(size_class=="xs"),exact=True)

# [GPT] S08: keep this crop exception scoped to the single irregular park foreground sheet.
def _s08_park_cover_regions(source,root,raw):
    """One-source exception: split the irregular S08 park foreground sheet by its actual artwork bounds."""
    if root is None:
        return None
    try:
        relative=Path(source).resolve().relative_to(Path(root).resolve())
    except ValueError:
        return None
    if (
        relative.parent.as_posix() != "scenes/S08_stadtpark/l3_occlusion"
        or relative.stem.casefold() != "park_cover_foreground__grid3x1__xl_new"
    ):
        return None
    if raw.size != (2688,1512):
        raise ValueError(
            "S08 park_cover_foreground exception expects the visually verified 2688x1512 source; "
            f"received {raw.width}x{raw.height}."
        )
    # The source contains three free-standing motifs, not three equal-width cells.
    # Each crop retains magenta clearance around its motif; tree and bush overlap
    # only in their empty bounding-box area, not in visible artwork.
    regions=((130,45,550,1460),(570,35,1660,1460),(1430,875,2660,1485))
    return [raw.crop(region) for region in regions]


def _plan(source,info,root=None,warning_sink=None,keying_pipeline="legacy",key_diagnostics=None,integration_override=None):
    name,mode,size=info["name"],info["mode"],info["size"]
    warning_sink=warning_sink if warning_sink is not None else []
    raw=Image.open(source).convert("RGBA")
    if mode in {"grid", "loop", "trans", "fulltrans"}:
        raw, trimmed_white_frame = trim_white_frame_from_magenta_sheet(raw)
        if trimmed_white_frame:
            warning_sink.append(
                "Automatically removed a narrow white export frame around the magenta sheet before keying."
            )
    integration=integration_override if integration_override is not None else (_scene_integration_metadata(source,root) if root is not None else None)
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

    def key_cell(frame, metadata=None):
        settings = metadata if isinstance(metadata, dict) else integration
        settings = settings if isinstance(settings, dict) else {}
        settings_resolved = settings.get("integration_resolved", {})
        if not isinstance(settings_resolved, dict):
            settings_resolved = {}
        local_background = settings.get("background")
        if local_background is None:
            local_background = settings_resolved.get("background")
        local_tolerance = settings.get("key_tolerance")
        if local_tolerance is None:
            local_tolerance = settings_resolved.get("key_tolerance", 12)
        local_keep_regions = settings.get("keep_magenta_regions")
        if local_keep_regions is None:
            local_keep_regions = settings_resolved.get("keep_magenta_regions")
        local_key_profile = settings.get("key_profile")
        if local_key_profile is None:
            local_key_profile = settings_resolved.get("key_profile", "auto")
        local_warnings=[]
        if keying_pipeline=="two-pass":
            keyed,diagnostics=remove_key_two_pass(
                frame,background=local_background,tolerance=local_tolerance,
                keep_magenta_regions=local_keep_regions,profile=local_key_profile or "auto",
                warning_sink=local_warnings
            )
            return keyed,diagnostics,local_warnings
        keyed=remove_key(
            frame,background=local_background,tolerance=local_tolerance,
            keep_magenta_regions=local_keep_regions,warning_sink=local_warnings
        )
        return keyed,None,local_warnings

    def key_image(frame):
        keyed,diagnostics,local_warnings=key_cell(frame)
        warning_sink.extend(local_warnings)
        if key_diagnostics is not None and diagnostics is not None:
            key_diagnostics.append(diagnostics)
        return keyed

    if mode=="full":
        original_ratio=raw.width/max(1,raw.height)
        if abs(original_ratio-(1920/1080))>0.01:
            warning_sink.append(
                f"cover() crop applied: source aspect ratio {original_ratio:.4f} differs from 16:9."
            )
        anchor = _asset_anchor(integration, default="top_left")
        return [(cover(raw),f"{name}_full",anchor,(0,0),False)]
    if mode=="fulltrans":
        keyed=key_image(raw)
        anchor = _asset_anchor(integration, default="top_left")
        return [(ImageOps.fit(keyed,(1920,1080),method=Image.Resampling.LANCZOS,centering=(.5,.5)),
                 f"{name}_fulltrans",anchor,(0,0),False)]
    if mode=="crop":
        keyed=key_image(raw); trimmed,box=trim_alpha(keyed,2); l,t,r,b=box
        offset=(round((l+r)/2*1920/raw.width-960),round((t+b)/2*1080/raw.height-540))
        return [(trimmed,f"{name}_crop","center",offset,False)]
    if mode=="grid":
        family_paths = _grid_animation_group_paths(source, info, root)
        if family_paths:
            family_keyed_cells = []
            family_bounds = []
            common_cell_sizes = [None] * (info["cols"] * info["rows"])
            current_index = None
            source_path = Path(source).resolve()

            # Determine grid boundaries once from the first manifest frame. Reusing
            # those exact coordinates prevents small animation movements from making
            # the gutter finder choose different cuts in different frames.
            canonical_path = family_paths[0]
            canonical_raw = Image.open(canonical_path).convert("RGBA")
            canonical_raw, _ = trim_white_frame_from_magenta_sheet(canonical_raw)
            canonical_integration = (
                integration
                if canonical_path.resolve() == source_path
                else _scene_integration_metadata(canonical_path, root)
            )
            canonical_resolved = (
                canonical_integration.get("integration_resolved", {})
                if isinstance(canonical_integration, dict) else {}
            )
            if not isinstance(canonical_resolved, dict):
                canonical_resolved = {}
            canonical_background = (
                canonical_integration.get("background")
                if isinstance(canonical_integration, dict) else None
            )
            if canonical_background is None:
                canonical_background = canonical_resolved.get("background")
            canonical_warnings = []
            canonical_cells = slice_sheet(
                canonical_raw,
                info["cols"],
                info["rows"],
                background=canonical_background,
                warning_sink=canonical_warnings,
            )
            if len(canonical_cells) != info["cols"] * info["rows"]:
                raise ValueError(
                    "The first manifest frame did not produce the declared "
                    "number of grid cells."
                )
            x_cuts = [0]
            for column in range(info["cols"]):
                x_cuts.append(x_cuts[-1] + canonical_cells[column].width)
            y_cuts = [0]
            for row in range(info["rows"]):
                y_cuts.append(
                    y_cuts[-1] + canonical_cells[row * info["cols"]].height
                )
            if x_cuts[-1] != canonical_raw.width or y_cuts[-1] != canonical_raw.height:
                raise ValueError(
                    "The first manifest frame produced inconsistent shared grid "
                    f"bounds {x_cuts[-1]}x{y_cuts[-1]} for "
                    f"{canonical_raw.width}x{canonical_raw.height}."
                )
            warning_sink.extend(canonical_warnings)

            for family_index, family_path in enumerate(family_paths):
                family_raw = Image.open(family_path).convert("RGBA")
                family_raw, _ = trim_white_frame_from_magenta_sheet(family_raw)
                if family_raw.size != raw.size:
                    raise ValueError(
                        "Declared animation group sheets must have identical "
                        f"trimmed dimensions; {family_path.name} is {family_raw.size}, "
                        f"expected {raw.size}."
                    )
                family_integration = (
                    integration
                    if family_path.resolve() == source_path
                    else _scene_integration_metadata(family_path, root)
                )
                family_resolved = (
                    family_integration.get("integration_resolved", {})
                    if isinstance(family_integration, dict) else {}
                )
                if not isinstance(family_resolved, dict):
                    family_resolved = {}
                family_background = (
                    family_integration.get("background")
                    if isinstance(family_integration, dict) else None
                )
                if family_background is None:
                    family_background = family_resolved.get("background")
                if family_background != canonical_background:
                    raise ValueError(
                        "Declared animation group sheets must use one shared "
                        f"key background; {family_path.name} declares "
                        f"{family_background!r}, expected {canonical_background!r}."
                    )
                family_cells = [
                    family_raw.crop((
                        x_cuts[column],
                        y_cuts[row],
                        x_cuts[column + 1],
                        y_cuts[row + 1],
                    ))
                    for row in range(info["rows"])
                    for column in range(info["cols"])
                ]
                if family_path.resolve() == source_path:
                    current_index = family_index

                keyed_cells = []
                bounds = []
                for cell_index, cell in enumerate(family_cells):
                    keyed, diagnostics, local_warnings = key_cell(
                        cell, family_integration
                    )
                    if family_path.resolve() == source_path:
                        warning_sink.extend(local_warnings)
                        if key_diagnostics is not None and diagnostics is not None:
                            key_diagnostics.append(diagnostics)
                    if common_cell_sizes[cell_index] is None:
                        common_cell_sizes[cell_index] = keyed.size
                    canvas_width, canvas_height = common_cell_sizes[cell_index]
                    if keyed.width > canvas_width or keyed.height > canvas_height:
                        canvas_width = max(canvas_width, keyed.width)
                        canvas_height = max(canvas_height, keyed.height)
                        common_cell_sizes[cell_index] = (
                            canvas_width, canvas_height
                        )
                    aligned = Image.new("RGBA", (canvas_width, canvas_height), (0, 0, 0, 0))
                    aligned.alpha_composite(keyed, (0, 0))
                    bbox = aligned.getchannel("A").getbbox()
                    if bbox is None:
                        raise ValueError(
                            f"Declared animation group {family_path.name} "
                            f"contains an empty cell at index {cell_index + 1}."
                        )
                    keyed_cells.append(aligned)
                    bounds.append(bbox)
                family_keyed_cells.append(keyed_cells)
                family_bounds.append(bounds)

            if current_index is None:
                raise ValueError(
                    "The source asset is not present in its declared animation group."
                )

            shared_crop_boxes = []
            for cell_index in range(info["cols"] * info["rows"]):
                cell_bounds = [
                    bounds[cell_index] for bounds in family_bounds
                ]
                left = max(0, min(box[0] for box in cell_bounds) - 4)
                top = max(0, min(box[1] for box in cell_bounds) - 4)
                cell_width, cell_height = common_cell_sizes[cell_index]
                right = min(
                    cell_width,
                    max(box[2] for box in cell_bounds) + 4,
                )
                bottom = min(
                    cell_height,
                    max(box[3] for box in cell_bounds) + 4,
                )
                shared_crop_boxes.append((left, top, right, bottom))

            family_crops = [
                [
                    cell.crop(shared_crop_boxes[cell_index])
                    for cell_index, cell in enumerate(sheet_cells)
                ]
                for sheet_cells in family_keyed_cells
            ]
            max_crop_width = max(
                crop.width for sheet_crops in family_crops for crop in sheet_crops
            )
            max_crop_height = max(
                crop.height for sheet_crops in family_crops for crop in sheet_crops
            )
            target = SIZES.get(size)
            anchor = _asset_anchor(integration)
            for family_path in family_paths:
                family_integration = (
                    integration
                    if family_path.resolve() == source_path
                    else _scene_integration_metadata(family_path, root)
                )
                if _asset_anchor(family_integration) != anchor:
                    raise ValueError(
                        "Declared animation group sheets must use one shared anchor; "
                        f"{family_path.name} does not declare {anchor!r}."
                    )
            if target:
                shared_scale = min(
                    1.0,
                    target[0] / max_crop_width,
                    target[1] / max_crop_height,
                )
            else:
                shared_scale = 1.0

            edge_cuts_by_sheet = []
            for sheet_cells in family_keyed_cells:
                sheet_warnings = []
                edge_cuts_by_sheet.append(
                    _cell_edge_cuts(
                        sheet_cells,
                        info["cols"],
                        info["rows"],
                        sheet_warnings,
                    )
                )
                if sheet_warnings:
                    warning_sink.extend(sheet_warnings)
            edge_cuts = [
                any(sheet_cuts[cell_index] for sheet_cuts in edge_cuts_by_sheet)
                for cell_index in range(info["cols"] * info["rows"])
            ]
            current_crops = family_crops[current_index]
            plan = []
            for cell_index, crop in enumerate(current_crops, 1):
                if target:
                    fitted_width = max(1, round(crop.width * shared_scale))
                    fitted_height = max(1, round(crop.height * shared_scale))
                    fitted = crop.convert("RGBA")
                    if fitted.size != (fitted_width, fitted_height):
                        fitted = fitted.resize(
                            (fitted_width, fitted_height),
                            Image.Resampling.LANCZOS,
                        )
                    final = Image.new("RGBA", target, (0, 0, 0, 0))
                    final.alpha_composite(
                        fitted,
                        _anchor_position(target, fitted.size, anchor),
                    )
                else:
                    final = crop.convert("RGBA")
                final.info["applied_scale"] = round(shared_scale, 9)
                final.info["native_size"] = [crop.width, crop.height]
                plan.append((
                    final,
                    f"{name}_{cell_index:02d}_trans",
                    anchor,
                    (0, 0),
                    edge_cuts[cell_index - 1],
                ))
            return plan
    custom_cells=_s08_park_cover_regions(source,root,raw) if mode=="grid" else None
    cells=custom_cells if custom_cells is not None else (slice_sheet(raw,info["cols"],info["rows"],background=background,warning_sink=warning_sink) if mode in ("grid","loop") else [raw])
    if len(cells)>1 and _MAX_WORKERS>1:
        with ThreadPoolExecutor(max_workers=min(_MAX_WORKERS,len(cells))) as pool:
            cell_results=list(pool.map(key_cell,cells))
    else:
        cell_results=[key_cell(cell) for cell in cells]
    keyed_cells=[]
    for keyed,diagnostics,local_warnings in cell_results:
        keyed_cells.append(keyed)
        warning_sink.extend(local_warnings)
        if key_diagnostics is not None and diagnostics is not None:
            key_diagnostics.append(diagnostics)
    frames=[trim_alpha(cell,4)[0] for cell in keyed_cells]; target=SIZES.get(size)
    if mode=="trans":
        anchor = _asset_anchor(integration, default="center")
        normalized = _fit_shared_anchor(frames, target, anchor)
        return [(normalized[0],f"{name}_trans",anchor,(0,0),False)]
    if custom_cells is not None:
        edge_cuts=[_source_edge_cut(cell) for cell in keyed_cells]
        if any(edge_cuts):
            raise ValueError("S08 park_cover_foreground custom crop touches a motif boundary; review the source-region coordinates.")
    else:
        edge_cuts=_cell_edge_cuts(keyed_cells,info["cols"],info["rows"],warning_sink)
    if mode=="grid":
        anchor = _asset_anchor(integration)
        normalized_frames = _fit_shared_anchor(frames, target, anchor)
        return [
            (frame, f"{name}_{index:02d}_trans", anchor, (0, 0), edge_cuts[index - 1])
            for index, frame in enumerate(normalized_frames, 1)
        ]
    if mode=="loop" and _is_row_grouped_loop(source.parent,info,source,root):
        anchor = _asset_anchor(integration)
        plan=[]
        for group in range(info["rows"]):
            first=group*info["cols"]
            group_frames=frames[first:first+info["cols"]]
            normalized_group = _fit_shared_anchor(group_frames, target, anchor)
            for frame_index,frame in enumerate(normalized_group,1):
                stem=f"{name}_trans_g{group+1:02d}_f{frame_index:02d}"
                plan.append((frame,stem,anchor,(0,0),edge_cuts[first+frame_index-1]))
        return plan
    anchor = _asset_anchor(integration)
    normalized_frames = _fit_shared_anchor(frames, target, anchor)
    return [
        (frame,f"{name}_trans_f{index:02d}",anchor,(0,0),edge_cuts[index-1])
        for index,frame in enumerate(normalized_frames,1)
    ]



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

def _visible_geometry_metadata(image):
    """Describe the non-fringe visible alpha bounds for scale/anchor calibration."""
    alpha = np.asarray(image.convert("RGBA").getchannel("A"), dtype=np.uint8)
    visible_y, visible_x = np.nonzero(alpha > 16)
    if visible_x.size == 0:
        return {
            "visible_bounds": None,
            "visible_width_px": 0,
            "visible_height_px": 0,
            "visible_width_ratio": 0.0,
            "visible_height_ratio": 0.0,
            "visible_bottom_gap_px": image.height,
            "visible_center_offset_x_px": None,
        }
    left = int(visible_x.min())
    top = int(visible_y.min())
    right = int(visible_x.max()) + 1
    bottom = int(visible_y.max()) + 1
    visible_width = right - left
    visible_height = bottom - top
    return {
        "visible_bounds": [left, top, right, bottom],
        "visible_width_px": visible_width,
        "visible_height_px": visible_height,
        "visible_width_ratio": round(visible_width / max(1, image.width), 6),
        "visible_height_ratio": round(visible_height / max(1, image.height), 6),
        "visible_bottom_gap_px": image.height - bottom,
        "visible_center_offset_x_px": round((left + right) / 2 - image.width / 2, 3),
    }


def _save(image,source,stem,size,anchor,offset,frames,edges,check_key_halo=True,approved_stale=False,require_transparency=False,forced_failure=None):
    approved=source.parent/f"{stem}_OK.webp"
    visible_geometry = _visible_geometry_metadata(image)
    applied_scale = float(image.info.get("applied_scale", 1.0))
    native_size = image.info.get("native_size", [image.width, image.height])
    if approved.is_file() and not approved_stale:
        record={"file":approved.name,"w":image.width,"h":image.height,"anchor":anchor,
                "offset_x":offset[0],"offset_y":offset[1],"frames":frames,
                "sha256":hashlib.sha256(approved.read_bytes()).hexdigest(),
                "status":"OK","reason":None,"approval":"approved",
                "applied_scale": applied_scale, "native_size": native_size,
                **visible_geometry}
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
            "sha256":hashlib.sha256(out.read_bytes()).hexdigest(),"status":status,"reason":reason,
            "applied_scale": applied_scale, "native_size": native_size,
            **visible_geometry}
    if approved.is_file():
        record["approval"]="stale"
        record["supersedes_ok"]=True
    group_match=re.search(r"_trans_g(\d+)_f(\d+)$",stem)
    if group_match:
        record["loop_group"]=int(group_match.group(1))
        record["loop_frame"]=int(group_match.group(2))
    return out,record


def _checkerboard(width: int, height: int, tile: int = 16, light: int = 225, dark: int = 192, mode: str = "RGB") -> Image.Image:
    y = (np.arange(height, dtype=np.int32) // tile)[:, None]
    x = (np.arange(width, dtype=np.int32) // tile)[None, :]
    gray = np.where(((x + y) & 1) == 1, dark, light).astype(np.uint8)
    if mode == "RGBA":
        arr = np.empty((height, width, 4), dtype=np.uint8)
        arr[:, :, :3] = gray[:, :, None]
        arr[:, :, 3] = 255
        return Image.fromarray(arr, mode="RGBA")
    arr = np.repeat(gray[:, :, None], 3, axis=2)
    return Image.fromarray(arr, mode="RGB")


def _contact(folder,root,outputs,qa_dir):
    if not outputs:return
    tw,th,label,cols=200,150,24,4; rows=(len(outputs)+cols-1)//cols
    board=_checkerboard(tw*cols,(th+label)*rows,tile=16,light=225,dark=192,mode="RGB")
    draw=ImageDraw.Draw(board)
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

def _grid_animation_group_paths(source, info, root):
    """Resolve an explicitly declared multi-sheet grid group without guessing filenames."""
    if info.get("mode") != "grid" or root is None:
        return []
    try:
        relative = Path(source).resolve().relative_to(Path(root).resolve())
    except ValueError:
        return []
    if len(relative.parts) < 3 or relative.parts[0] != "scenes":
        return []

    scene_folder = Path(root) / "scenes" / relative.parts[1]
    manifest_path = scene_folder / "ASSET_MANIFEST.json"
    index_path = scene_folder / "ASSET_IMPORT_INDEX.json"
    if not manifest_path.is_file() or not index_path.is_file():
        return []
    try:
        manifest = json.loads(manifest_path.read_text(encoding="utf-8"))
        index = json.loads(index_path.read_text(encoding="utf-8"))
    except (OSError, json.JSONDecodeError) as exc:
        raise ValueError(
            f"Cannot read declared animation group metadata for {relative.parts[1]}: {exc}"
        ) from exc

    source_id = info.get("name")
    matching_groups = []
    groups = manifest.get("wind_animation_groups", {})
    if not isinstance(groups, dict):
        raise ValueError(
            f"wind_animation_groups must be an object in {manifest_path}."
        )
    for group_name, group in groups.items():
        if not isinstance(group, dict):
            continue
        ordered_ids = group.get("ordered_asset_ids")
        if isinstance(ordered_ids, list) and source_id in ordered_ids:
            matching_groups.append((str(group_name), ordered_ids))
    if not matching_groups:
        return []
    if len(matching_groups) != 1:
        raise ValueError(
            f"{source_id} belongs to multiple declared wind animation groups."
        )

    group_name, ordered_ids = matching_groups[0]
    if len(ordered_ids) < 2 or len(set(ordered_ids)) != len(ordered_ids):
        raise ValueError(
            f"Animation group {group_name!r} must contain at least two unique assets."
        )
    index_assets = index.get("assets", [])
    if not isinstance(index_assets, list):
        raise ValueError(f"Asset index has no valid assets array: {index_path}.")
    by_id = {
        item.get("id"): item
        for item in index_assets
        if isinstance(item, dict) and isinstance(item.get("id"), str)
    }

    paths = []
    for asset_id in ordered_ids:
        record = by_id.get(asset_id)
        if not isinstance(record, dict):
            raise ValueError(
                f"Animation group {group_name!r} references {asset_id!r}, "
                "but ASSET_IMPORT_INDEX.json has no matching record."
            )
        target_value = (
            record.get("repo_target_path")
            or record.get("target_path")
            or record.get("repo_path")
        )
        if not isinstance(target_value, str) or not target_value:
            raise ValueError(
                f"Animation group asset {asset_id!r} has no repository target path."
            )
        target = Path(target_value)
        if target.is_absolute():
            raise ValueError(
                f"Animation group target for {asset_id!r} must be repository-relative."
            )
        if target.parts and target.parts[0] == Path(root).name:
            target = Path(*target.parts[1:])
        if not target.parts or target.parts[0] != "scenes":
            raise ValueError(
                f"Animation group target for {asset_id!r} is outside game_assets/scenes."
            )
        asset_path = (Path(root) / target).resolve()
        if asset_path.parent != Path(source).resolve().parent:
            raise ValueError(
                f"Animation group {group_name!r} spans multiple asset folders."
            )
        if not asset_path.is_file():
            raise ValueError(
                f"Animation group {group_name!r} is incomplete; missing {asset_path}."
            )
        member_info = parse_source_name(asset_path)
        if (
            member_info["mode"] != "grid"
            or member_info["cols"] != info["cols"]
            or member_info["rows"] != info["rows"]
            or member_info["size"] != info["size"]
        ):
            raise ValueError(
                f"Animation group asset {asset_id!r} must use the same grid "
                "dimensions and size class as its siblings."
            )
        paths.append(asset_path)

    if Path(source).resolve() not in paths:
        raise ValueError(
            f"Source {source} is missing from its declared animation group."
        )
    return paths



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
        final=item["result"].convert("RGBA").copy()
        final.thumbnail((panel_width-8,panel_height-8),Image.Resampling.LANCZOS)
        checker=_checkerboard(final.width,final.height,tile=8,light=220,dark=180,mode="RGBA")
        checker.alpha_composite(final)
        panels=(source_image,pass_a,pass_b,checker.convert("RGB"))
        y_offset=(index-1)*(panel_height+label_height)
        for panel_index,(label,panel) in enumerate(zip(panel_labels,panels)):
            x_offset=panel_index*panel_width
            draw.text((x_offset+5,y_offset+4),label,fill=(20,20,20))
            if panel_index<3:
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


def process_file(source,root,qa_dir,approved_stale=False,keying_pipeline="legacy",diagnostics_dir=None,integration_override=None):
    info=parse_source_name(source)
    integration=integration_override if integration_override is not None else _scene_integration_metadata(source,root)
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
    plan=_plan(source,info,root,keyer_warnings,keying_pipeline,key_diagnostics,integration_override=integration)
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
    frame_count_value=frames_per_sequence if row_grouped else len(plan)
    is_stale=approved_stale or keying_pipeline=="two-pass"

    def save_entry(item):
        image,stem,anchor,offset,edges=item
        return _save(
            image,source,stem,info["size"],anchor,offset,
            frame_count_value,edges,check_key_halo,is_stale,require_transparency,forced_failure
        )

    if len(plan)>1 and _MAX_WORKERS>1:
        with ThreadPoolExecutor(max_workers=min(_MAX_WORKERS,len(plan))) as pool:
            saved_items=list(pool.map(save_entry,plan))
    else:
        saved_items=[save_entry(item) for item in plan]

    deduped_warnings=list(dict.fromkeys(keyer_warnings)) if keyer_warnings else None
    for out,record in saved_items:
        if integration:
            _apply_scene_integration_to_record(record,integration)
        if deduped_warnings:
            record["processing_warnings"]=list(deduped_warnings)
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
        print("Invalid CLI arguments: forced image processing requires explicit --only selectors and cannot be combined with --plan.")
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
