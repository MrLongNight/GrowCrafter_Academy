#!/usr/bin/env python3
"""Measure transparent C01 sprite bounds for rig calibration.

Alpha bounds are image measurements, not anatomical joint pivots. The report
is intentionally separate from rig_blueprint.json until a human reviews the
attachment points against the full-body turnaround.
"""
from __future__ import annotations

import argparse
import json
from pathlib import Path
from typing import Any

from PIL import Image

ROOT = Path(__file__).resolve().parents[2]
MANIFEST_PATH = ROOT / "game_assets/runtime/manifest.json"
CHARACTER_PREFIX = "game_assets/runtime/sprites/characters/C01_character-male/"
REFERENCE_ID = "character_c01_full_front_reference"


def measure_asset(asset: dict[str, Any]) -> dict[str, Any]:
    relative_path = asset["file"]
    image_path = ROOT / relative_path
    if not image_path.is_file():
        raise FileNotFoundError(f"Missing C01 runtime asset: {relative_path}")

    with Image.open(image_path) as source:
        image = source.convert("RGBA")
        width, height = image.size
        alpha = image.getchannel("A")
        bbox = alpha.getbbox()
        if bbox is None:
            raise ValueError(f"C01 asset has no visible alpha pixels: {relative_path}")
        left, top, right, bottom = bbox
        visible_pixels = sum(1 for value in alpha.get_flattened_data() if value > 0)
        total_pixels = width * height

    return {
        "assetId": asset["id"],
        "file": relative_path,
        "imageSize": {"width": width, "height": height},
        "alphaBounds": {
            "left": left,
            "top": top,
            "rightExclusive": right,
            "bottomExclusive": bottom,
            "normalized": {
                "left": round(left / width, 6),
                "top": round(top / height, 6),
                "right": round(right / width, 6),
                "bottom": round(bottom / height, 6),
            },
        },
        "visiblePixelRatio": round(visible_pixels / total_pixels, 6),
        "measurement": "pillow_alpha_channel_nonzero_bbox",
        "pivotStatus": "not_inferred_requires_anatomical_review",
    }


def build_report(manifest: dict[str, Any]) -> dict[str, Any]:
    assets = [
        asset for asset in manifest.get("assets", [])
        if asset.get("file", "").startswith(CHARACTER_PREFIX)
        and asset.get("id") != REFERENCE_ID
    ]
    if len(assets) != 81:
        raise ValueError(f"Expected 81 modular C01 assets, found {len(assets)}")
    if any(asset.get("status") != "approved" for asset in assets):
        raise ValueError("All measured C01 assets must be approved in runtime manifest")
    measurements = [measure_asset(asset) for asset in assets]
    return {
        "schemaVersion": 1,
        "characterId": "C01_character-male",
        "sourceOfTruth": "game_assets/runtime/manifest.json",
        "measurementMethod": "Pillow RGBA alpha channel; bbox uses exclusive right/bottom edges",
        "pivotPolicy": "Alpha bounds are not anatomical pivots; do not activate rig from these measurements alone.",
        "assetCount": len(measurements),
        "assets": sorted(measurements, key=lambda item: item["assetId"]),
    }


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--output", type=Path, default=ROOT / "build/c01_alpha_bounds.json")
    args = parser.parse_args()
    manifest = json.loads(MANIFEST_PATH.read_text(encoding="utf-8"))
    report = build_report(manifest)
    args.output.parent.mkdir(parents=True, exist_ok=True)
    args.output.write_text(json.dumps(report, indent=2) + "\n", encoding="utf-8")
    print(f"Measured alpha bounds for {report['assetCount']} C01 assets: {args.output}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
