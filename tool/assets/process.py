#!/usr/bin/env python3
"""Chroma-key PNGs, split regular sprite sheets and write QA contact sheets."""
from __future__ import annotations
import argparse, json
from pathlib import Path
from typing import Any
import cv2
import numpy as np
from PIL import Image, ImageDraw, ImageFont

RESAMPLE = Image.Resampling.LANCZOS

def remove_chroma_background(
    image: Image.Image,
    key_color: tuple[int, int, int] | None = (255, 0, 255),
    edge_threshold: int = 150,
) -> Image.Image:
    """Remove large flat backgrounds and decontaminate their edge pixels.

    key_color=None detects the dominant flat colors per image/cell. This is
    required because generated assets can use different pastel backgrounds.
    """
    if not 1 <= int(edge_threshold) <= 255:
        raise ValueError("edge_threshold must be between 1 and 255")
    rgba = np.asarray(image.convert("RGBA"), dtype=np.uint8).copy()
    rgb = rgba[:, :, :3].astype(np.int16)
    alpha = rgba[:, :, 3].astype(np.uint8)
    height, width = alpha.shape
    total = max(1, width * height)

    if key_color is not None:
        candidates = [tuple(int(v) for v in key_color)]
    else:
        visible = rgb[alpha > 0]
        if visible.size == 0:
            return Image.fromarray(rgba, mode="RGBA")
        quantized = (visible // 16) * 16
        colors, counts = np.unique(quantized, axis=0, return_counts=True)
        order = np.argsort(counts)[::-1][:24]
        candidates = [tuple(int(v) for v in colors[index]) for index in order]

    for candidate in candidates:
        visible_mask = alpha > 0
        if not np.any(visible_mask):
            break
        key = np.asarray(candidate, dtype=np.int16).reshape((1, 1, 3))
        delta = np.max(np.abs(rgb - key), axis=2).astype(np.float32)
        core = ((delta <= 24) & visible_mask).astype(np.uint8)
        if not np.any(core):
            continue
        count, labels, stats, _ = cv2.connectedComponentsWithStats(core, connectivity=8)
        if count <= 1:
            continue

        remove = np.zeros((height, width), dtype=bool)
        for label in range(1, count):
            x, y, w, h, area = (int(value) for value in stats[label])
            touches_edge = x == 0 or y == 0 or x + w >= width or y + h >= height
            bbox_area = max(1, w * h)
            rectangularity = area / bbox_area
            is_inset_background_card = (
                key_color is None
                and area >= max(500, int(total * 0.04))
                and w >= max(30, int(width * 0.35))
                and h >= max(30, int(height * 0.08))
                and rectangularity >= 0.90
            )
            if touches_edge and area >= max(4, int(total * 0.0005)):
                remove |= labels == label
            elif is_inset_background_card:
                remove |= labels == label

        if not np.any(remove):
            continue
        expanded = cv2.dilate(remove.astype(np.uint8), np.ones((3, 3), np.uint8)) > 0
        fringe = expanded & visible_mask & (delta <= edge_threshold)
        fringe_only = fringe & ~remove
        alpha_estimate = np.clip(delta / 255.0, 0.0, 1.0)
        partial = fringe_only & (alpha_estimate > 0.0) & (alpha_estimate < 1.0)
        if np.any(partial):
            a = alpha_estimate[partial, None]
            observed = rgb[partial].astype(np.float32)
            cleaned = (observed - (1.0 - a) * key.astype(np.float32)) / np.maximum(a, 1e-6)
            rgba[partial, :3] = np.clip(np.rint(cleaned), 0, 255).astype(np.uint8)
        rgba[remove, 3] = 0
        rgba[fringe_only, 3] = np.clip(
            np.rint(alpha[fringe_only].astype(np.float32) * alpha_estimate[fringe_only]),
            0, 255
        ).astype(np.uint8)
        alpha = rgba[:, :, 3]
    return Image.fromarray(rgba, mode="RGBA")


def normalize_shared_sprites(
    images: list[Image.Image], canvas_size: int, padding: int = 16
) -> list[Image.Image]:
    """Normalize a set with one shared scale, preserving relative object sizes."""
    if not images:
        return []
    if canvas_size < 1 or padding < 0 or padding * 2 >= canvas_size:
        raise ValueError("Invalid canvas_size or padding")
    crops = []
    max_w = max_h = 0
    for image in images:
        rgba = image.convert("RGBA")
        bbox = rgba.getchannel("A").getbbox()
        if bbox is None:
            raise ValueError("Sprite is empty after background removal")
        crop = rgba.crop(bbox)
        crops.append(crop)
        max_w, max_h = max(max_w, crop.width), max(max_h, crop.height)
    available = canvas_size - 2 * padding
    scale = min(available / max_w, available / max_h)
    output = []
    for crop in crops:
        size = (max(1, round(crop.width * scale)), max(1, round(crop.height * scale)))
        resized = crop.resize(size, RESAMPLE)
        canvas = Image.new("RGBA", (canvas_size, canvas_size), (0, 0, 0, 0))
        canvas.alpha_composite(resized, ((canvas_size-size[0])//2, (canvas_size-size[1])//2))
        output.append(canvas)
    return output


def split_grid(image: Image.Image, rows: int, columns: int):
    """Split a regular grid in row-major order, including uneven pixel widths."""
    if rows < 1 or columns < 1:
        raise ValueError("rows and columns must be positive")
    w, h = image.size
    xs = [(i * w) // columns for i in range(columns + 1)]
    ys = [(i * h) // rows for i in range(rows + 1)]
    return [image.crop((xs[c], ys[r], xs[c+1], ys[r+1]))
            for r in range(rows) for c in range(columns)]

def normalize_sprite(image: Image.Image, canvas_size: int, padding: int = 16, trim: bool = True):
    """Center a sprite on a transparent square, optionally trimming cell whitespace."""
    if canvas_size < 1 or padding < 0 or padding * 2 >= canvas_size:
        raise ValueError("Invalid canvas_size or padding")
    rgba = image.convert("RGBA")
    bbox = rgba.getchannel("A").getbbox()
    if bbox is None:
        raise ValueError("Sprite is empty after background removal")
    crop = rgba.crop(bbox) if trim else rgba
    available = canvas_size - 2 * padding
    scale = min(available / crop.width, available / crop.height)
    size = (max(1, round(crop.width * scale)), max(1, round(crop.height * scale)))
    crop = crop.resize(size, RESAMPLE)
    canvas = Image.new("RGBA", (canvas_size, canvas_size), (0, 0, 0, 0))
    canvas.alpha_composite(crop, ((canvas_size-size[0])//2, (canvas_size-size[1])//2))
    return canvas

def make_contact_sheet(entries, output: Path):
    if not entries:
        return
    thumb, label_h = 180, 28
    cols = min(4, len(entries)); rows = (len(entries) + cols - 1) // cols
    sheet = Image.new("RGBA", (cols*thumb, rows*(thumb+label_h)), (238,238,238,255))
    draw = ImageDraw.Draw(sheet)
    try: font = ImageFont.truetype("DejaVuSans.ttf", 12)
    except OSError: font = ImageFont.load_default()
    for i, (name, sprite) in enumerate(entries):
        r, c = divmod(i, cols); x, y = c*thumb, r*(thumb+label_h)
        preview = sprite.copy(); preview.thumbnail((thumb-12, thumb-12), RESAMPLE)
        sheet.alpha_composite(preview, (x+(thumb-preview.width)//2, y+(thumb-preview.height)//2))
        draw.text((x+5, y+thumb+4), name[:26], fill=(30,30,30,255), font=font)
    output.parent.mkdir(parents=True, exist_ok=True)
    sheet.convert("RGB").save(output, "PNG", optimize=True)

def process_config(config_path: Path, manifest_path: Path, qa_dir: Path) -> dict[str, Any]:
    config = json.loads(config_path.read_text(encoding="utf-8"))
    manifest = json.loads(manifest_path.read_text(encoding="utf-8"))
    assets = manifest.setdefault("assets", [])
    by_id = {a["id"]: a for a in assets}
    summary = {"processed": [], "outputs": []}
    for obsolete in config.get("obsolete_files", []):
        Path(obsolete).unlink(missing_ok=True)
    for spec in config["assets"]:
        source = Path(spec["source"])
        if not source.is_file():
            raise FileNotFoundError(f"Missing source image: {source}")
        with Image.open(source) as im:
            master = im.convert("RGBA")
        parent = by_id.get(spec["id"])
        if parent is None:
            raise ValueError(f"Manifest is missing source asset id: {spec['id']}")
        raw_color = spec.get("key_color", config.get("key_color", "auto"))
        color = None if raw_color in (None, "auto") else tuple(raw_color)
        threshold = int(spec.get("edge_threshold", config.get("edge_threshold", 150)))
        size, padding = int(spec.get("canvas_size",256)), int(spec.get("padding",16))
        trim = bool(spec.get("trim", True))
        output_entries = []
        if spec["mode"] == "single":
            sprite = normalize_sprite(remove_chroma_background(master, color, threshold), size, padding, trim)
            out = Path(spec["output"]); out.parent.mkdir(parents=True, exist_ok=True)
            sprite.save(out, "PNG", optimize=True)
            output_entries.append((spec["id"], out.as_posix(), sprite))
            parent["file"], parent["role"] = out.as_posix(), "sprite"
            parent.pop("derivedFiles", None)
        elif spec["mode"] == "grid":
            names = spec["names"]
            cells = split_grid(master, int(spec["rows"]), int(spec["columns"]))
            if len(cells) != len(names):
                raise ValueError(f"{spec['id']}: grid cells={len(cells)}, names={len(names)}")
            derived = []
            keyed_cells = [remove_chroma_background(cell, color, threshold) for cell in cells]
            if spec.get("scale_mode") == "shared":
                sprites = normalize_shared_sprites(keyed_cells, size, padding)
            else:
                sprites = [normalize_sprite(cell, size, padding, trim) for cell in keyed_cells]
            for name, sprite in zip(names, sprites):
                out = Path(spec["output_dir"]) / f"{name}.png"
                out.parent.mkdir(parents=True, exist_ok=True); sprite.save(out, "PNG", optimize=True)
                output_entries.append((name, out.as_posix(), sprite)); derived.append(out.as_posix())
                child = by_id.get(name)
                if child is None:
                    child = {"id":name, "phase":parent.get("phase","MVP"), "status":"draft",
                             "promptId":parent.get("promptId"), "source":parent.get("source","chatgpt"),
                             "date":parent.get("date"), "sourceId":parent["id"],
                             "transferStatus":"in_repo", "file":out.as_posix(),
                             "notes":f"Extracted from master sheet {parent['id']}; pending visual QA."}
                    assets.append(child); by_id[name] = child
                else:
                    child["file"], child["transferStatus"] = out.as_posix(), "in_repo"
            parent["file"], parent["role"], parent["derivedFiles"] = source.as_posix(), "source_sheet", derived
        else:
            raise ValueError(f"Unsupported mode: {spec['mode']}")
        parent["sourceFile"] = source.as_posix()
        parent["status"], parent["transferStatus"], parent["processing"] = "draft", "in_repo", "processed"
        make_contact_sheet([(n,s) for n,_,s in output_entries], qa_dir / f"{spec['id']}_contact.png")
        summary["processed"].append(spec["id"])
        summary["outputs"].extend(p for _,p,_ in output_entries)
    manifest_path.write_text(json.dumps(manifest, indent=2, ensure_ascii=False)+"\n", encoding="utf-8")
    qa_dir.mkdir(parents=True, exist_ok=True)
    (qa_dir/"processing-report.json").write_text(json.dumps(summary, indent=2, ensure_ascii=False)+"\n", encoding="utf-8")
    return summary

def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--config", type=Path, default=Path("assets/processing.json"))
    parser.add_argument("--manifest", type=Path, default=Path("assets/manifest.json"))
    parser.add_argument("--qa-dir", type=Path, default=Path("build/asset-qa"))
    args = parser.parse_args()
    print(json.dumps(process_config(args.config,args.manifest,args.qa_dir), indent=2, ensure_ascii=False))

if __name__ == "__main__":
    main()
