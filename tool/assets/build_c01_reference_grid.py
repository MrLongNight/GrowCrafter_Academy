#!/usr/bin/env python3
"""Create a pixel-coordinate reference plate for manual C01 anatomical review.

The approved source sprite is trimmed to its visible bounds (88x257), while the
rig blueprint defines a 1000x1000 logical canvas. Fit the sprite proportionally
inside that canvas and anchor its bottom to the configured ground line. This is
a review aid only: it never infers, writes, or approves joints or pivots.
"""
from __future__ import annotations

import argparse
import json
from pathlib import Path

from PIL import Image, ImageDraw

ROOT = Path(__file__).resolve().parents[2]
MANIFEST_PATH = ROOT / "game_assets/runtime/manifest.json"
BLUEPRINT_PATH = ROOT / "game_assets/runtime/characters/C01_character-male/rig_blueprint.json"
REFERENCE_ID = "character_c01_full_front_reference"


def build_reference_plate(output: Path) -> tuple[int, int]:
    manifest = json.loads(MANIFEST_PATH.read_text(encoding="utf-8"))
    blueprint = json.loads(BLUEPRINT_PATH.read_text(encoding="utf-8"))
    matches = [item for item in manifest.get("assets", []) if item.get("id") == REFERENCE_ID]
    if len(matches) != 1:
        raise ValueError(f"Expected exactly one approved C01 reference, found {len(matches)}")
    reference = matches[0]
    if reference.get("status") != "approved":
        raise ValueError("C01 full-body reference is not approved in the runtime manifest")
    source = ROOT / reference["file"]
    if not source.is_file():
        raise FileNotFoundError(source)

    canvas = blueprint.get("canvas", {})
    width, height = canvas.get("width"), canvas.get("height")
    if not isinstance(width, int) or not isinstance(height, int) or width <= 0 or height <= 0:
        raise ValueError(f"Invalid blueprint canvas dimensions: {canvas}")
    ground_y = int(height * canvas.get("groundLineY", 0.985))
    if not 0 <= ground_y < height:
        raise ValueError(f"Ground line falls outside blueprint canvas: {ground_y}")

    with Image.open(source) as image:
        sprite = image.convert("RGBA")
    source_width, source_height = sprite.size
    scale = min(width / source_width, ground_y / source_height)
    fitted_size = (max(1, round(source_width * scale)), max(1, round(source_height * scale)))
    sprite = sprite.resize(fitted_size, Image.Resampling.LANCZOS)

    # The reference file is tightly cropped; place it on the logical canvas,
    # centered horizontally and grounded at the blueprint's configured line.
    plate = Image.new("RGBA", (width, height), (255, 255, 255, 255))
    x = (width - fitted_size[0]) // 2
    y = ground_y - fitted_size[1]
    plate.alpha_composite(sprite, (x, y))

    overlay = Image.new("RGBA", (width, height), (0, 0, 0, 0))
    draw = ImageDraw.Draw(overlay)
    step = max(50, width // 10)
    for gx in range(0, width, step):
        draw.line((gx, 0, gx, height - 1), fill=(0, 110, 255, 115), width=1)
        draw.text((gx + 3, 3), str(gx), fill=(0, 70, 180, 230), stroke_width=1, stroke_fill=(255, 255, 255, 190))
    for gy in range(0, height, step):
        draw.line((0, gy, width - 1, gy), fill=(0, 110, 255, 115), width=1)
        draw.text((3, gy + 3), str(gy), fill=(0, 70, 180, 230), stroke_width=1, stroke_fill=(255, 255, 255, 190))
    draw.line((width // 2, 0, width // 2, height - 1), fill=(255, 0, 160, 170), width=2)
    draw.line((0, ground_y, width - 1, ground_y), fill=(255, 0, 160, 170), width=2)

    output.parent.mkdir(parents=True, exist_ok=True)
    Image.alpha_composite(plate, overlay).convert("RGB").save(output, quality=95)
    print(
        f"Reference source {source_width}x{source_height}; fitted {fitted_size[0]}x{fitted_size[1]} "
        f"at ({x},{y}) on {width}x{height} canvas."
    )
    return width, height


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--output", type=Path, default=ROOT / "build/c01-candidates/calibration/c01_reference_coordinate_plate.png")
    args = parser.parse_args()
    width, height = build_reference_plate(args.output)
    print(f"PASS: created C01 reference coordinate plate ({width}x{height}); no pivots inferred.")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
