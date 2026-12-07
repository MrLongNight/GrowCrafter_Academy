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

def remove_chroma_background(image: Image.Image, key_color=(255, 0, 255), edge_threshold=150):
    """Remove key-color regions connected to the canvas edge; clean AA fringes."""
    if not 1 <= int(edge_threshold) <= 255:
        raise ValueError("edge_threshold must be between 1 and 255")
    rgba = np.asarray(image.convert("RGBA"), dtype=np.uint8).copy()
    rgb = rgba[:, :, :3].astype(np.int16)
    key = np.asarray(key_color, dtype=np.int16).reshape((1, 1, 3))
    delta = np.max(np.abs(rgb - key), axis=2).astype(np.float32)
    near = (delta <= int(edge_threshold)).astype(np.uint8)
    count, labels = cv2.connectedComponents(near, connectivity=8)
    if count <= 1:
        return Image.fromarray(rgba)
    border_ids = np.unique(np.concatenate((labels[0], labels[-1], labels[:, 0], labels[:, -1])))
    border_ids = border_ids[border_ids != 0]
    if not border_ids.size:
        return Image.fromarray(rgba)
    bg = np.isin(labels, border_ids)
    alpha_est = np.clip(delta / 255.0, 0.0, 1.0)
    original_alpha = rgba[:, :, 3].astype(np.float32) / 255.0
    final_alpha = original_alpha.copy()
    final_alpha[bg] *= alpha_est[bg]
    partial = bg & (alpha_est > 0) & (alpha_est < 1)
    if np.any(partial):
        a = alpha_est[partial, None]
        cleaned = (rgb[partial].astype(np.float32) - (1 - a) * key) / np.maximum(a, 1e-6)
        rgba[partial, :3] = np.clip(np.rint(cleaned), 0, 255).astype(np.uint8)
    rgba[:, :, 3] = np.clip(np.rint(final_alpha * 255), 0, 255).astype(np.uint8)
    return Image.fromarray(rgba)

def split_grid(image: Image.Image, rows: int, columns: int):
    """Split evenly-sized cells in row-major order."""
    if rows < 1 or columns < 1:
        raise ValueError("rows and columns must be positive")
    w, h = image.size
    if w % columns or h % rows:
        raise ValueError(f"Sheet {w}x{h} is not divisible by grid {columns}x{rows}")
    cw, ch = w // columns, h // rows
    return [image.crop((c*cw, r*ch, (c+1)*cw, (r+1)*ch))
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
        color = tuple(spec.get("key_color", config.get("key_color", [255,0,255])))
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
            for name, cell in zip(names, cells):
                sprite = normalize_sprite(remove_chroma_background(cell, color, threshold), size, padding, trim)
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
