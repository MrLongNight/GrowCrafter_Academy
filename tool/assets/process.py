#!/usr/bin/env python3
"""Crop transparent sprite sheets and normalize PNGs without background removal."""
from __future__ import annotations
import argparse, json, statistics
from collections import Counter
from array import array
from pathlib import Path
from typing import Any
from PIL import Image, ImageDraw, ImageFont

RESAMPLE = Image.Resampling.LANCZOS

def _estimate_border_color(image: Image.Image) -> tuple[int, int, int]:
    """Estimate the dominant rendered magenta from the sheet perimeter.

    A per-channel median can synthesize a color that is not actually present
    when the perimeter contains several pink objects or outlines. Quantized
    RGB mode selects the repeated backdrop color instead.
    """
    rgba = image.convert("RGBA")
    pixels = rgba.load()
    width, height = rgba.size
    band = max(3, round(min(width, height) * 0.12))
    candidates: list[tuple[int, int, int]] = []

    for y in range(height):
        for x in range(width):
            if x >= band and x < width - band and y >= band and y < height - band:
                continue
            r, g, b, alpha = pixels[x, y]
            if alpha == 0:
                continue
            if min(r, b) >= 90 and r > g * 1.15 and b > g * 1.10:
                candidates.append((r, g, b))

    if not candidates:
        raise ValueError(
            "Cannot estimate magenta background from the master-sheet perimeter band; "
            "no sufficiently magenta pixels were found"
        )

    # JPEG compression may vary neighboring pixels by a few channel values.
    # Bucket to 8-level RGB bins, then average only the dominant bucket.
    buckets = Counter(tuple(channel // 8 for channel in pixel) for pixel in candidates)
    dominant_bucket, _ = buckets.most_common(1)[0]
    dominant = [
        pixel for pixel in candidates
        if tuple(channel // 8 for channel in pixel) == dominant_bucket
    ]
    return tuple(
        int(statistics.median(pixel[channel] for pixel in dominant))
        for channel in range(3)
    )


def remove_magenta_background(image: Image.Image, options: dict[str, Any] | None = None) -> Image.Image:
    """Remove an edge-connected chroma background and reject incomplete removals."""
    options = options or {}
    rgba = image.convert("RGBA")
    original_alpha_min, _ = rgba.getchannel("A").getextrema()
    auto_color = bool(options.get("auto_color_from_border", False))
    configured_color = options.get("color", [236, 19, 145])
    if isinstance(configured_color, str) and configured_color.lower() == "auto":
        auto_color = True

    if auto_color:
        key = _estimate_border_color(rgba)
    else:
        key = tuple(int(channel) for channel in configured_color)
    if len(key) != 3 or any(channel < 0 or channel > 255 for channel in key):
        raise ValueError("Chroma key color must contain three valid RGB channels")
    black_key = sum(key) == 0

    chroma_tolerance = float(options.get("chroma_tolerance", 0.08))
    if auto_color:
        chroma_tolerance = max(
            chroma_tolerance,
            float(options.get("auto_chroma_tolerance", 0.18)),
        )
    edge_tolerance = float(options.get("edge_tolerance", 0.22))
    min_brightness = int(options.get("min_brightness", 35))
    if chroma_tolerance < 0 or edge_tolerance <= 0:
        raise ValueError("Chroma and edge tolerances must be non-negative, with edge tolerance above zero")

    key_sum = max(1, sum(key))
    key_ratio = tuple(channel / key_sum for channel in key)

    rgb = rgba.convert("RGB")
    width, height = rgb.size
    pixels = list(rgb.getdata())
    total = width * height
    candidate = bytearray(total)

    def chroma_distance(pixel: tuple[int, int, int]) -> float:
        if black_key:
            # Black has no usable chroma ratio. Use normalized RGB distance instead;
            # edge-connected flooding still protects isolated dark comic linework.
            return max(abs(pixel[i] - key[i]) for i in range(3)) / 255.0
        pixel_sum = sum(pixel)
        if pixel_sum <= 0:
            return 1.0
        return max(abs(pixel[i] / pixel_sum - key_ratio[i]) for i in range(3))

    for i, pixel in enumerate(pixels):
        if sum(pixel) >= min_brightness and chroma_distance(pixel) <= chroma_tolerance:
            candidate[i] = 1

    if options.get("remove_interior_key", False):
        background = bytearray(candidate)
    else:
        background = bytearray(total)
        queue = array("I")

        def seed(index: int) -> None:
            if candidate[index] and not background[index]:
                background[index] = 1
                queue.append(index)

        for x in range(width):
            seed(x)
            seed((height - 1) * width + x)
        for y in range(height):
            seed(y * width)
            seed(y * width + width - 1)

        cursor = 0
        while cursor < len(queue):
            index = queue[cursor]
            cursor += 1
            x = index % width
            if x and candidate[index - 1] and not background[index - 1]:
                background[index - 1] = 1
                queue.append(index - 1)
            if x + 1 < width and candidate[index + 1] and not background[index + 1]:
                background[index + 1] = 1
                queue.append(index + 1)
            if index >= width and candidate[index - width] and not background[index - width]:
                background[index - width] = 1
                queue.append(index - width)
            if index + width < total and candidate[index + width] and not background[index + width]:
                background[index + width] = 1
                queue.append(index + width)

    removed_count = sum(background)
    if original_alpha_min == 255 and options.get("require_background_at_border", True):
        removed_fraction = removed_count / total
        minimum_fraction = float(options.get("min_removed_fraction", 0.025))
        if removed_fraction < minimum_fraction:
            raise ValueError(
                "Chroma-key QA failed: removed only "
                f"{removed_fraction:.1%} of opaque source pixels; "
                "the configured key does not match the rendered background"
            )

        residual_tolerance = float(
            options.get("residual_chroma_tolerance", max(chroma_tolerance + 0.08, 0.24))
        )
        max_residual_edge_fraction = float(options.get("max_residual_edge_fraction", 0.025))
        edge_indices = (
            [*range(width)]
            + [((height - 1) * width + x) for x in range(width)]
            + [y * width for y in range(1, max(1, height - 1))]
            + [y * width + width - 1 for y in range(1, max(1, height - 1))]
        )
        residual_edge_count = sum(
            1
            for index in edge_indices
            if not background[index]
            and chroma_distance(pixels[index]) <= residual_tolerance
        )
        residual_edge_fraction = residual_edge_count / max(1, len(edge_indices))
        if residual_edge_fraction > max_residual_edge_fraction:
            raise ValueError(
                "Chroma-key QA failed: "
                f"{residual_edge_fraction:.1%} of the image perimeter still matches "
                "the background color; refusing to publish a magenta-framed sprite"
            )

    out = list(rgba.getdata())
    for i, is_bg in enumerate(background):
        if is_bg:
            r, g, b, _ = out[i]
            out[i] = (r, g, b, 0)

    # Decontaminate antialiased edge pixels using the measured background color.
    for y in range(height):
        for x in range(width):
            index = y * width + x
            if background[index]:
                continue
            if not (
                (x and background[index - 1])
                or (x + 1 < width and background[index + 1])
                or (y and background[index - width])
                or (y + 1 < height and background[index + width])
            ):
                continue
            r, g, b, _ = out[index]
            distance = chroma_distance((r, g, b))
            if distance < edge_tolerance:
                alpha = max(1, min(255, round(distance / edge_tolerance * 255)))
                inverse_alpha = 255 / alpha
                blend = 1 - alpha / 255
                nr = max(0, min(255, round((r - key[0] * blend) * inverse_alpha)))
                ng = max(0, min(255, round((g - key[1] * blend) * inverse_alpha)))
                nb = max(0, min(255, round((b - key[2] * blend) * inverse_alpha)))
                out[index] = (nr, ng, nb, alpha)

    result = Image.new("RGBA", (width, height))
    result.putdata(out)
    if result.getchannel("A").getbbox() is None:
        raise ValueError("Background removal erased the complete image; check key settings")
    return result

def split_grid(
    image: Image.Image,
    rows: int,
    columns: int,
    cell_inset: int = 0,
) -> list[Image.Image]:
    """Split a regular grid in row-major order, optionally trimming cell borders."""
    if rows < 1 or columns < 1:
        raise ValueError("rows and columns must be positive")
    if cell_inset < 0:
        raise ValueError("cell_inset must be non-negative")
    width, height = image.size
    xs = [(i * width) // columns for i in range(columns + 1)]
    ys = [(i * height) // rows for i in range(rows + 1)]
    cells = []
    for row in range(rows):
        for column in range(columns):
            left = xs[column] + cell_inset
            top = ys[row] + cell_inset
            right = xs[column + 1] - cell_inset
            bottom = ys[row + 1] - cell_inset
            if left >= right or top >= bottom:
                raise ValueError("cell_inset leaves an empty grid cell")
            cells.append(image.crop((left, top, right, bottom)))
    return cells

def _trim_alpha(image: Image.Image, trim: bool) -> Image.Image:
    rgba = image.convert("RGBA")
    if not trim:
        return rgba
    bbox = rgba.getchannel("A").getbbox()
    if bbox is None:
        raise ValueError("Sprite is fully transparent")
    return rgba.crop(bbox)

def normalize_sprite(image: Image.Image, canvas_size: int, padding: int = 16, trim: bool = True, content_scale: float = 1.0) -> Image.Image:
    """Center a sprite on a transparent square, optionally reducing its visible size."""
    if canvas_size < 1 or padding < 0 or padding * 2 >= canvas_size:
        raise ValueError("Invalid canvas_size or padding")
    if not 0 < content_scale <= 1:
        raise ValueError("content_scale must be greater than 0 and at most 1")
    crop = _trim_alpha(image, trim)
    available = (canvas_size - 2 * padding) * content_scale
    scale = min(available / crop.width, available / crop.height)
    size = (max(1, round(crop.width * scale)), max(1, round(crop.height * scale)))
    resized = crop.resize(size, RESAMPLE)
    canvas = Image.new("RGBA", (canvas_size, canvas_size), (0,0,0,0))
    canvas.alpha_composite(resized, ((canvas_size-size[0])//2, (canvas_size-size[1])//2))
    return canvas



def remove_configured_backgrounds(image: Image.Image, spec: dict[str, Any]) -> Image.Image:
    """Apply one or more explicitly configured chroma keys in order."""
    layers = spec.get("background_removal_layers")
    if layers is not None:
        if not isinstance(layers, list) or not layers:
            raise ValueError(f"{spec.get('id', 'asset')}: background_removal_layers must be a non-empty list")
        result = image
        for index, options in enumerate(layers, start=1):
            if not isinstance(options, dict):
                raise ValueError(f"{spec.get('id', 'asset')}: background layer {index} must be an object")
            try:
                result = remove_magenta_background(result, options)
            except ValueError as exc:
                raise ValueError(f"{spec.get('id', 'asset')}: background layer {index}: {exc}") from exc
        return result

    options = spec.get("background_removal")
    if options:
        try:
            return remove_magenta_background(image, options)
        except ValueError as exc:
            raise ValueError(f"{spec.get('id', 'asset')}: {exc}") from exc
    return image

def remove_small_alpha_components(image: Image.Image, min_area: int = 2) -> Image.Image:
    """Remove isolated alpha components smaller than min_area pixels."""
    if min_area < 1:
        raise ValueError("min_area must be at least 1")
    rgba = image.convert("RGBA")
    if min_area == 1:
        return rgba
    width, height = rgba.size
    total = width * height
    pixels = list(rgba.getdata())
    foreground = bytearray(1 if pixel[3] > 0 else 0 for pixel in pixels)
    visited = bytearray(total)
    for start in range(total):
        if not foreground[start] or visited[start]:
            continue
        component = array("I", [start])
        visited[start] = 1
        cursor = 0
        while cursor < len(component):
            index = component[cursor]
            cursor += 1
            x = index % width
            neighbors = []
            if x:
                neighbors.append(index - 1)
            if x + 1 < width:
                neighbors.append(index + 1)
            if index >= width:
                neighbors.append(index - width)
            if index + width < total:
                neighbors.append(index + width)
            for neighbor in neighbors:
                if foreground[neighbor] and not visited[neighbor]:
                    visited[neighbor] = 1
                    component.append(neighbor)
        if len(component) < min_area:
            for index in component:
                r, g, b, _ = pixels[index]
                pixels[index] = (r, g, b, 0)
    result = Image.new("RGBA", (width, height))
    result.putdata(pixels)
    if result.getchannel("A").getbbox() is None:
        raise ValueError("Removing small components erased the complete image")
    return result



def remove_chroma_regions(
    image: Image.Image,
    regions: list[list[int]],
    color: list[int],
    tolerance: float = 0.08,
    min_brightness: int = 35,
) -> Image.Image:
    """Remove chroma-key pixels inside explicitly configured enclosed regions."""
    if len(color) != 3 or sum(color) <= 0:
        raise ValueError("color must contain three positive RGB values")
    if tolerance < 0:
        raise ValueError("tolerance must be non-negative")
    key_total = float(sum(color))
    key_ratios = [channel / key_total for channel in color]
    rgba = image.convert("RGBA")
    pixels = rgba.load()
    for region in regions:
        if len(region) != 4:
            raise ValueError("each chroma region must be [left, top, right, bottom]")
        left, top, right, bottom = map(int, region)
        if left < 0 or top < 0 or right > rgba.width or bottom > rgba.height or left >= right or top >= bottom:
            raise ValueError("chroma region must be a non-empty rectangle inside the image")
        for y in range(top, bottom):
            for x in range(left, right):
                r, g, b, alpha = pixels[x, y]
                total = r + g + b
                if alpha == 0 or total < min_brightness:
                    continue
                ratios = (r / total, g / total, b / total)
                if max(abs(ratios[i] - key_ratios[i]) for i in range(3)) <= tolerance:
                    pixels[x, y] = (r, g, b, 0)
    return rgba


def generate_rotor_frames(
    image: Image.Image,
    center: tuple[int, int],
    radius: int,
    frame_count: int = 8,
) -> list[Image.Image]:
    """Rotate only a circular rotor region while keeping the housing fixed."""
    if frame_count < 2:
        raise ValueError("frame_count must be at least 2")
    if radius < 2:
        raise ValueError("radius must be at least 2")
    rgba = image.convert("RGBA")
    cx, cy = int(center[0]), int(center[1])
    left, top, right, bottom = cx - radius, cy - radius, cx + radius, cy + radius
    if left < 0 or top < 0 or right > rgba.width or bottom > rgba.height:
        raise ValueError("Rotor region must fit inside the sprite canvas")
    region = rgba.crop((left, top, right, bottom))
    mask = Image.new("L", (radius * 2, radius * 2), 0)
    ImageDraw.Draw(mask).ellipse((0, 0, radius * 2 - 1, radius * 2 - 1), fill=255)
    frames = []
    for frame_index in range(frame_count):
        angle = frame_index * 360.0 / frame_count
        rotated = region.rotate(
            angle,
            resample=Image.Resampling.BICUBIC,
            center=(radius, radius),
            expand=False,
        )
        frame = rgba.copy()
        frame.paste(rotated, (left, top), mask)
        frames.append(frame)
    return frames

def normalize_shared_sprites(images: list[Image.Image], canvas_size: int, padding: int = 16) -> list[Image.Image]:
    """Normalize a set with one shared scale, preserving relative object sizes."""
    if not images:
        return []
    if canvas_size < 1 or padding < 0 or padding * 2 >= canvas_size:
        raise ValueError("Invalid canvas_size or padding")
    crops = [_trim_alpha(image, True) for image in images]
    max_w, max_h = max(i.width for i in crops), max(i.height for i in crops)
    scale = min((canvas_size-2*padding)/max_w, (canvas_size-2*padding)/max_h)
    output=[]
    for crop in crops:
        size=(max(1,round(crop.width*scale)),max(1,round(crop.height*scale)))
        resized=crop.resize(size,RESAMPLE)
        canvas=Image.new("RGBA",(canvas_size,canvas_size),(0,0,0,0))
        canvas.alpha_composite(resized,((canvas_size-size[0])//2,(canvas_size-size[1])//2))
        output.append(canvas)
    return output

def _validate_sources_have_alpha(specs: list[dict[str, Any]]) -> None:
    """Fail before writing anything if a source has no transparent pixels."""
    for spec in specs:
        source=Path(spec["source"])
        if not source.is_file():
            raise FileNotFoundError(f"Missing source image: {source}")
        with Image.open(source) as image:
            alpha=image.convert("RGBA").getchannel("A")
            minimum,_=alpha.getextrema()
        if minimum == 255 and not spec.get("background_removal") and not spec.get("background_removal_layers"):
            raise ValueError(f"{source}: no transparent pixels; refusing to create sprite outputs")

def make_contact_sheet(entries: list[tuple[str, Image.Image]], output: Path) -> None:
    if not entries: return
    thumb,label_h=180,28; cols=min(4,len(entries)); rows=(len(entries)+cols-1)//cols
    sheet=Image.new("RGBA",(cols*thumb,rows*(thumb+label_h)),(238,238,238,255)); draw=ImageDraw.Draw(sheet)
    try: font=ImageFont.truetype("DejaVuSans.ttf",12)
    except OSError: font=ImageFont.load_default()
    for i,(name,sprite) in enumerate(entries):
        r,c=divmod(i,cols); x,y=c*thumb,r*(thumb+label_h)
        preview=sprite.copy(); preview.thumbnail((thumb-12,thumb-12),RESAMPLE)
        sheet.alpha_composite(preview,(x+(thumb-preview.width)//2,y+(thumb-preview.height)//2))
        draw.text((x+5,y+thumb+4),name[:26],fill=(30,30,30,255),font=font)
    output.parent.mkdir(parents=True,exist_ok=True); sheet.convert("RGB").save(output,"PNG",optimize=True)

def process_config(config_path: Path, manifest_path: Path, qa_dir: Path, only_ids: list[str] | None = None) -> dict[str, Any]:
    config=json.loads(config_path.read_text(encoding="utf-8"))
    specs=config["assets"]
    if only_ids:
        specs=[spec for spec in specs if spec["id"] in only_ids]
        missing=set(only_ids)-{spec["id"] for spec in specs}
        if missing: raise ValueError(f"Unknown asset ids requested: {sorted(missing)}")
    # Validate selected inputs first, so an opaque source cannot leave partial outputs behind.
    _validate_sources_have_alpha(specs)
    manifest=json.loads(manifest_path.read_text(encoding="utf-8"))
    assets=manifest.setdefault("assets",[]); by_id={a["id"]:a for a in assets}
    summary={"processed":[],"outputs":[]}
    for spec in specs:
        source=Path(spec["source"])
        with Image.open(source) as im: master=im.convert("RGBA")
        parent=by_id.get(spec["id"])
        if parent is None: raise ValueError(f"Manifest is missing source asset id: {spec['id']}")
        size,padding=int(spec.get("canvas_size",256)),int(spec.get("padding",16))
        trim=bool(spec.get("trim",True)); output_entries=[]
        if spec["mode"]=="single":
            if "crop_box" in spec:
                box=spec["crop_box"]
                if not isinstance(box,list) or len(box)!=4:
                    raise ValueError(f"{spec['id']}: crop_box must be [left, top, right, bottom]")
                left,top,right,bottom=(int(value) for value in box)
                if left<0 or top<0 or right>master.width or bottom>master.height or right<=left or bottom<=top:
                    raise ValueError(f"{spec['id']}: crop_box {box} is outside the source or empty")
                master=master.crop((left,top,right,bottom))
            if spec.get("background_removal") or spec.get("background_removal_layers"):
                master = remove_configured_backgrounds(master, spec)
            if spec.get("min_component_area"):
                master=remove_small_alpha_components(master, int(spec["min_component_area"]))
            sprite=normalize_sprite(master,size,padding,trim,float(spec.get("content_scale",1.0)))
            if spec.get("remove_chroma_regions"):
                key=spec.get("background_removal",{})
                sprite=remove_chroma_regions(
                    sprite,
                    spec["remove_chroma_regions"],
                    key.get("color",[236,19,145]),
                    float(key.get("chroma_tolerance",0.08)),
                    int(key.get("min_brightness",35)),
                )
            out=Path(spec["output"]); out.parent.mkdir(parents=True,exist_ok=True); sprite.save(out,"PNG",optimize=True)
            output_entries.append((spec["id"],out.as_posix(),sprite))
            animation=spec.get("rotor_animation")
            if animation:
                names=animation["names"]
                frames=generate_rotor_frames(
                    sprite,
                    tuple(animation["center"]),
                    int(animation["radius"]),
                    int(animation.get("frame_count",len(names))),
                )
                if len(names)!=len(frames):
                    raise ValueError(f"{spec['id']}: rotor frames={len(frames)}, names={len(names)}")
                derived=[]
                for name,frame in zip(names,frames):
                    frame_suffix=animation.get("output_suffix", spec.get("output_suffix", ""))
                    frame_path=Path(animation["output_dir"])/f"{name}{frame_suffix}.png"
                    frame_path.parent.mkdir(parents=True,exist_ok=True)
                    frame.save(frame_path,"PNG",optimize=True)
                    output_entries.append((name,frame_path.as_posix(),frame))
                    derived.append(frame_path.as_posix())
                    child=by_id.get(name)
                    if child is None:
                        child={"id":name,"phase":parent.get("phase","MVP"),"status":"draft","promptId":parent.get("promptId"),"source":parent.get("source","chatgpt"),"date":parent.get("date"),"sourceId":parent["id"]}
                        assets.append(child); by_id[name]=child
                    child["file"],child["role"],child["status"]=frame_path.as_posix(),"sprite","draft"
                    child["sourceId"],child["transferStatus"],child["processing"]=parent["id"],"in_repo","rotor_frame_generated"
                    child["notes"]=f"Rotor frame generated from {parent['id']}; housing and mount remain fixed."
                parent["file"],parent["role"],parent["derivedFiles"]=out.as_posix(),"sprite",derived
            else:
                parent["file"],parent["role"]=out.as_posix(),"sprite"; parent.pop("derivedFiles",None)
        elif spec["mode"]=="grid":
            names=spec["names"]
            grid_key_options = None
            sheet_background_removed = False
            if spec.get("background_removal_layers"):
                master = remove_configured_backgrounds(master, spec)
                sheet_background_removed = True
            elif spec.get("background_removal"):
                grid_key_options = dict(spec["background_removal"])
                # Estimate the common sheet key once, from the full master perimeter.
                if grid_key_options.get("auto_color_from_border"):
                    grid_key_options["color"] = list(_estimate_border_color(master))
                    grid_key_options["auto_color_from_border"] = False
                # A tight cell box can contain no background pixels at all. Remove
                # the outer sheet background first, then key any remaining cell-local
                # background with the same master-derived color, without requiring a
                # minimum removal ratio for an individual tight crop.
                if "cell_boxes" in spec:
                    try:
                        master = remove_magenta_background(master, spec["background_removal"])
                    except ValueError as exc:
                        raise ValueError(f"{spec['id']}: {exc}") from exc
                    sheet_background_removed = True
                    grid_key_options["require_background_at_border"] = False
                    grid_key_options["min_removed_fraction"] = 0.0
            if "cell_boxes" in spec:
                boxes=spec["cell_boxes"]
                if len(boxes)!=len(names):
                    raise ValueError(f"{spec['id']}: cell boxes={len(boxes)}, names={len(names)}")
                cells=[]
                for box in boxes:
                    if not isinstance(box,list) or len(box)!=4:
                        raise ValueError(f"{spec['id']}: each cell box must be [left, top, right, bottom]")
                    left,top,right,bottom=(int(value) for value in box)
                    if left<0 or top<0 or right>master.width or bottom>master.height or right<=left or bottom<=top:
                        raise ValueError(f"{spec['id']}: cell box {box} is outside the source or empty")
                    cells.append(master.crop((left,top,right,bottom)))
            else:
                cells=split_grid(
                    master,
                    int(spec["rows"]),
                    int(spec["columns"]),
                    int(spec.get("cell_inset", 0)),
                )
            if len(cells)!=len(names): raise ValueError(f"{spec['id']}: grid cells={len(cells)}, names={len(names)}")
            selected=[(name,cell) for name,cell in zip(names,cells) if name is not None]
            names=[name for name,_ in selected]
            cells=[cell for _,cell in selected]
            if not names:
                raise ValueError(f"{spec['id']}: grid has no named cells to process")
            if grid_key_options:
                keyed_cells = []
                for name, cell in zip(names, cells):
                    try:
                        # Use the same fixed key for every cell; for tight cell boxes
                        # the border QA was relaxed after the full master was keyed.
                        keyed_cells.append(remove_magenta_background(cell, grid_key_options))
                    except ValueError as exc:
                        raise ValueError(f"{spec['id']}/{name}: {exc}") from exc
                cells = keyed_cells
            if spec.get("min_component_area"):
                cells=[remove_small_alpha_components(cell, int(spec["min_component_area"])) for cell in cells]
            sprites=normalize_shared_sprites(cells,size,padding) if spec.get("scale_mode")=="shared" else [normalize_sprite(c,size,padding,trim) for c in cells]
            derived=[]
            for name,sprite in zip(names,sprites):
                out=Path(spec["output_dir"])/f"{name}{spec.get("output_suffix", "")}.png"; out.parent.mkdir(parents=True,exist_ok=True); sprite.save(out,"PNG",optimize=True)
                output_entries.append((name,out.as_posix(),sprite)); derived.append(out.as_posix())
                child=by_id.get(name)
                if child is None:
                    child={"id":name,"phase":parent.get("phase","MVP"),"status":"draft","promptId":parent.get("promptId"),"source":parent.get("source","chatgpt"),"date":parent.get("date"),"sourceId":parent["id"],"transferStatus":"in_repo","file":out.as_posix(),"notes":f"Extracted from master sheet {parent['id']}; pending visual QA."}
                    assets.append(child); by_id[name]=child
                else: child["file"],child["transferStatus"]=out.as_posix(),"in_repo"
            parent["file"],parent["role"],parent["derivedFiles"]=source.as_posix(),"source_sheet",derived
        else: raise ValueError(f"Unsupported mode: {spec['mode']}")
        parent["sourceFile"]=source.as_posix()
        parent["status"],parent["transferStatus"],parent["processing"]="draft","in_repo",("background_removed_then_cropped_and_normalized" if spec.get("background_removal") or spec.get("background_removal_layers") else "cropped_and_normalized")
        make_contact_sheet([(n,s) for n,_,s in output_entries],qa_dir/f"{spec['id']}_contact.png")
        summary["processed"].append(spec["id"]); summary["outputs"].extend(p for _,p,_ in output_entries)
    manifest_path.write_text(json.dumps(manifest,indent=2,ensure_ascii=False)+"\n",encoding="utf-8")
    qa_dir.mkdir(parents=True,exist_ok=True)
    (qa_dir/"processing-report.json").write_text(json.dumps(summary,indent=2,ensure_ascii=False)+"\n",encoding="utf-8")
    return summary

def main() -> None:
    parser=argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--config",type=Path,default=Path("game_assets/runtime/processing.json"))
    parser.add_argument("--manifest",type=Path,default=Path("game_assets/runtime/manifest.json"))
    parser.add_argument("--qa-dir",type=Path,default=Path("build/asset-qa"))
    parser.add_argument("--only",action="append",default=None,help="Process only this asset id; may be repeated")
    args=parser.parse_args()
    print(json.dumps(process_config(args.config,args.manifest,args.qa_dir,args.only),indent=2,ensure_ascii=False))

if __name__=="__main__": main()
