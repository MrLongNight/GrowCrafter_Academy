#!/usr/bin/env python3
"""C01 calibrated sprite-sheet slicer.

Uses reviewed source-space boxes for body/head/hand sprites. Face sheets are
segmented only at measured projection gutters; no W/cols or H/rows slicing.
Source images are never modified.
"""
from __future__ import annotations

import argparse
import json
from pathlib import Path
from typing import Any

import numpy as np
from PIL import Image, ImageDraw, ImageFont

ROOT = Path(__file__).resolve().parents[2]
CONFIG = ROOT / "game_assets/runtime/characters/C01_character-male/C01_character-male_rig_calibrated.json"
SOURCE_DIR = ROOT / "game_assets/sprites/characters/C01_character-male"
OUTPUT_DIR = ROOT / "game_assets/runtime/sprites/characters/C01_character-male-calibrated"
KEY = np.array([255.0, 0.0, 255.0], dtype=np.float32)


def load_rgb(path: Path) -> tuple[Image.Image, np.ndarray]:
    image = Image.open(path).convert("RGB")
    rgb = np.asarray(image, dtype=np.uint8)
    if image.size != (2720, 1530):
        raise ValueError(f"{path.name}: expected 2720x1530, got {image.width}x{image.height}")
    return image, rgb


def magenta_mask(rgb: np.ndarray) -> np.ndarray:
    p = rgb.astype(np.int16)
    r, g, b = p[..., 0], p[..., 1], p[..., 2]
    # JPEG-robust chroma test; dark brown outline (#3B2A20) is far outside it.
    return (r > 145) & (b > 145) & (g < 135) & ((r - g) > 65) & ((b - g) > 65)


def key_and_despill(rgb: np.ndarray) -> Image.Image:
    pixels = rgb.astype(np.float32)
    distance = np.linalg.norm(pixels - KEY, axis=2)
    # A soft 2 px-equivalent color transition retains antialiased contour edges.
    alpha = np.clip((distance - 18.0) / 42.0, 0.0, 1.0)
    # Closed magenta islands are removed too: keying is global, not edge flood-fill.
    alpha[magenta_mask(rgb)] = 0.0
    edge = (alpha > 0.0) & (alpha < 1.0)
    if np.any(edge):
        a = np.maximum(alpha[edge, None], 0.12)
        unmix = (pixels[edge] - (1.0 - a) * KEY) / a
        pixels[edge] = np.clip(unmix, 0, 255)
    rgba = np.dstack((np.clip(pixels, 0, 255).astype(np.uint8),
                      np.round(alpha * 255).astype(np.uint8)))
    return Image.fromarray(rgba, "RGBA")


def crop_bbox(image: Image.Image, box: dict[str, int], padding: int) -> Image.Image:
    x, y = box["x"], box["y"]
    w, h = box["width"], box["height"]
    bounds = (max(0, x-padding), max(0, y-padding),
              min(image.width, x+w+padding), min(image.height, y+h+padding))
    return image.crop(bounds)


def projection_cuts(mask: np.ndarray, axis: int, divisions: int = 4,
                    minimum_gap: int = 4) -> list[int]:
    projection = mask.sum(axis=0 if axis == 1 else 1).astype(np.float64)
    # Smooth one-dimensional projection to ignore isolated JPEG noise.
    kernel = np.ones( nine := 9, dtype=np.float64) / nine
    smooth = np.convolve(projection, kernel, mode="same")
    length = len(smooth)
    occupied = np.where(projection > 0)[0]
    span_start = int(occupied[0]) if len(occupied) else 0
    span_end = int(occupied[-1]) + 1 if len(occupied) else length
    span_length = max(1, span_end - span_start)
    cuts = [0]
    for part in range(1, divisions):
        expected = span_start + span_length * part / divisions
        radius = max(24, int(span_length * 0.12))
        lo = max(cuts[-1] + minimum_gap, span_start + minimum_gap, int(expected - radius))
        hi = min(
            length - (divisions - part) * minimum_gap,
            span_end - minimum_gap,
            int(expected + radius),
        )
        if hi <= lo:
            raise ValueError("Projection gutters are too close to split safely")
        window = smooth[lo:hi]
        valley = int(np.argmin(window)) + lo
        # Prefer the center of the contiguous low-occupancy gutter around the valley.
        threshold = max(0.5, float(smooth.max()) * 0.002)
        left = valley
        right = valley + 1
        while left > lo and smooth[left-1] <= threshold:
            left -= 1
        while right < hi and smooth[right] <= threshold:
            right += 1
        cut = (left + right) // 2 if right-left >= minimum_gap else valley
        if cut - cuts[-1] < minimum_gap:
            raise ValueError("Ambiguous face-sheet row/column projection; refusing equal-grid fallback")
        cuts.append(cut)
    cuts.append(length)
    return cuts


def face_cells(image: Image.Image, rgba: Image.Image, padding: int) -> list[Image.Image]:
    rgb = np.asarray(image.convert("RGB"), dtype=np.uint8)
    mask = ~magenta_mask(rgb)
    xcuts = projection_cuts(mask, axis=1)
    ycuts = projection_cuts(mask, axis=0)
    alpha = np.asarray(rgba.getchannel("A"))
    cells: list[Image.Image] = []
    for row in range(4):
        for col in range(4):
            x0, x1 = xcuts[col], xcuts[col+1]
            y0, y1 = ycuts[row], ycuts[row+1]
            local = alpha[y0:y1, x0:x1] > 8
            ys, xs = np.where(local)
            if len(xs) == 0:
                raise ValueError(f"Empty face cell row={row}, col={col}; inspect source gutters")
            l = max(0, x0 + int(xs.min()) - padding)
            t = max(0, y0 + int(ys.min()) - padding)
            r = min(image.width, x0 + int(xs.max()) + 1 + padding)
            b = min(image.height, y0 + int(ys.max()) + 1 + padding)
            cells.append(rgba.crop((l, t, r, b)))
    return cells


def contain_height(image: Image.Image, height: int) -> Image.Image:
    scale = height / image.height
    size = (max(1, round(image.width*scale)), max(1, round(image.height*scale)))
    return image.resize(size, Image.Resampling.LANCZOS)


def contain_max(image: Image.Image, maximum: int) -> Image.Image:
    scale = maximum / max(image.size)
    size = (max(1, round(image.width*scale)), max(1, round(image.height*scale)))
    return image.resize(size, Image.Resampling.LANCZOS)


def scale_face(image: Image.Image, scale: float) -> Image.Image:
    size = (max(1, round(image.width*scale)), max(1, round(image.height*scale)))
    return image.resize(size, Image.Resampling.LANCZOS)


def save_preview(items: list[tuple[str, Image.Image]], path: Path) -> None:
    cols, cell_w, cell_h, label_h = 9, 180, 150, 24
    rows = (len(items) + cols - 1) // cols
    sheet = Image.new("RGB", (cols*cell_w, rows*(cell_h+label_h)), "#e7e2dc")
    draw = ImageDraw.Draw(sheet)
    for i, (name, sprite) in enumerate(items):
        x, y = (i % cols)*cell_w, (i // cols)*(cell_h+label_h)
        preview = sprite.copy()
        preview.thumbnail((cell_w-12, cell_h-12), Image.Resampling.LANCZOS)
        checker = Image.new("RGBA", (cell_w-12, cell_h-12), "#f4f1ed")
        checker.alpha_composite(preview, ((checker.width-preview.width)//2,
                                          (checker.height-preview.height)//2))
        sheet.paste(checker.convert("RGB"), (x+6, y+6))
        draw.text((x+6, y+cell_h), name[:26], fill="#211c19")
    sheet.save(path)


def main() -> None:
    parser = argparse.ArgumentParser()
    parser.add_argument("--config", type=Path, default=CONFIG)
    parser.add_argument("--source-dir", type=Path, default=SOURCE_DIR)
    parser.add_argument("--output-dir", type=Path, default=OUTPUT_DIR)
    args = parser.parse_args()
    cfg: dict[str, Any] = json.loads(args.config.read_text(encoding="utf-8"))
    args.output_dir.mkdir(parents=True, exist_ok=True)

    source_images: dict[str, Image.Image] = {}
    keyed: dict[str, Image.Image] = {}
    for key, meta in cfg["sourceSheets"].items():
        source, rgb = load_rgb(args.source_dir / meta["file"])
        source_images[key] = source
        keyed[key] = key_and_despill(rgb)

    outputs: list[tuple[str, Image.Image]] = []
    for spec in cfg["bodyAndHeads"]:
        sprite = crop_bbox(keyed[spec["sheet"]], spec["bbox"], cfg["cropPaddingPx"])
        sprite = contain_height(sprite, spec["targetSizePx"]["height"])
        outputs.append((spec["id"], sprite))

    for spec in cfg["hands"]:
        sprite = crop_bbox(keyed[spec["sheet"]], spec["bbox"], cfg["cropPaddingPx"])
        sprite = contain_max(sprite, spec["targetMaxDimensionPx"])
        outputs.append((spec["id"], sprite))

    face_specs = {x["sheet"]: [] for x in cfg["faceParts"]}
    for spec in cfg["faceParts"]:
        face_specs[spec["sheet"]].append(spec)
    for sheet_name, specs in face_specs.items():
        cells = face_cells(source_images[sheet_name], keyed[sheet_name], cfg["cropPaddingPx"])
        view = sheet_name.removeprefix("face_parts_")
        head_width = cfg["faceScale"]["headWidthsPx"][sheet_name]
        neutral_eyes_width = cfg["faceScale"][sheet_name]["neutralEyesRawWidth"]
        head_factor = cfg["faceScale"][sheet_name]["headWidthFactor"]
        face_scale = (head_width * head_factor) / neutral_eyes_width
        for spec in specs:
            cell = spec["projectionCell"]
            index = cell["row"] * 4 + cell["column"]
            # One scale per perspective: eyes and mouths retain their raw aspect ratio.
            scaled = scale_face(cells[index], face_scale)
            outputs.append((spec["id"], scaled))

    expected = cfg["output"]["spriteCount"]
    if len(outputs) != expected or len({name for name, _ in outputs}) != expected:
        raise RuntimeError(f"Expected {expected} unique sprites, got {len(outputs)}")
    for name, sprite in outputs:
        sprite.save(args.output_dir / f"{name}.webp", "WEBP", lossless=True, method=6)
    save_preview(outputs, args.output_dir / "qa_rig_sprite_inventory.png")
    print(f"Generated {len(outputs)}/{expected} sprites in {args.output_dir}")
    print("Face crops use measured projection gutters; ambiguous sheets fail closed.")


if __name__ == "__main__":
    main()
