#!/usr/bin/env python3
"""Create a pixel-coordinate reference plate for manual C01 anatomical review.

The script adds only a coordinate grid to the approved full-body reference. It
never infers, writes, or approves anatomical joints or per-asset pivots.
"""
from __future__ import annotations

import argparse
import json
from pathlib import Path

from PIL import Image, ImageDraw, ImageFont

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

    expected = blueprint.get("canvas", {})
    with Image.open(source) as image:
        plate = image.convert("RGBA")
    width, height = plate.size
    if width != expected.get("width") or height != expected.get("height"):
        raise ValueError(
            f"Reference size {width}x{height} does not match blueprint canvas "
            f"{expected.get('width')}x{expected.get('height')}"
        )

    overlay = Image.new("RGBA", (width, height), (0, 0, 0, 0))
    draw = ImageDraw.Draw(overlay)
    step = max(50, width // 10)
    for x in range(0, width, step):
        draw.line((x, 0, x, height - 1), fill=(0, 110, 255, 115), width=1)
        draw.text((x + 3, 3), str(x), fill=(0, 70, 180, 230), stroke_width=1, stroke_fill=(255, 255, 255, 190))
    for y in range(0, height, step):
        draw.line((0, y, width - 1, y), fill=(0, 110, 255, 115), width=1)
        draw.text((3, y + 3), str(y), fill=(0, 70, 180, 230), stroke_width=1, stroke_fill=(255, 255, 255, 190))
    draw.line((width // 2, 0, width // 2, height - 1), fill=(255, 0, 160, 170), width=2)
    draw.line((0, int(height * blueprint["canvas"].get("groundLineY", 0.985)), width - 1,
               int(height * blueprint["canvas"].get("groundLineY", 0.985))),
              fill=(255, 0, 160, 170), width=2)

    output.parent.mkdir(parents=True, exist_ok=True)
    Image.alpha_composite(plate, overlay).convert("RGB").save(output, quality=95)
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
