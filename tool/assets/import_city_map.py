#!/usr/bin/env python3
"""Import and technically validate the global GrowCrafter city-map asset package."""
from __future__ import annotations

import argparse
import hashlib
import json
import shutil
import tempfile
from pathlib import Path
from typing import Any

from PIL import Image

DEFAULT_FOLDER_ID = "1I9XhoTxVGTqNCPG_-XgGsBpBolG0VXOH"
ASSET_SPECS = {
    "city_master": {"stem": "city_master_original", "kind": "master", "runtime": "city_master.webp"},
    "city_nw": {"stem": "city_nw_original", "kind": "quadrant", "runtime": "city_nw.webp"},
    "city_ne": {"stem": "city_ne_original", "kind": "quadrant", "runtime": "city_ne.webp"},
    "city_sw": {"stem": "city_sw_original", "kind": "quadrant", "runtime": "city_sw.webp"},
    "city_se": {"stem": "city_se_original", "kind": "quadrant", "runtime": "city_se.webp"},
    "l2_traffic": {"stem": "l2_traffic_original", "kind": "keyed_sheet", "runtime": "l2_traffic.webp", "grid": (4, 2)},
    "l2_special_vehicles": {"stem": "l2_special_vehicles_original", "kind": "keyed_sheet", "runtime": "l2_special_vehicles.webp", "grid": (3, 2)},
    "l2_event_props": {"stem": "l2_event_props_original", "kind": "keyed_sheet", "runtime": "l2_event_props.webp", "grid": (4, 2)},
    "l3_occlusion": {"stem": "l3_occlusion_original", "kind": "occlusion", "runtime": "l3_occlusion.png"},
    "l4_fx_night": {"stem": "l4_fx_night_original", "kind": "screen_fx", "runtime": "l4_fx_night.webp"},
    "l4_fx_rain": {"stem": "l4_fx_rain_original", "kind": "screen_fx", "runtime": "l4_fx_rain.webp"},
}
IMAGE_EXTENSIONS = {".png", ".jpg", ".jpeg", ".webp"}


def sha256(path: Path) -> str:
    digest = hashlib.sha256()
    with path.open("rb") as stream:
        for chunk in iter(lambda: stream.read(1024 * 1024), b""):
            digest.update(chunk)
    return digest.hexdigest()


def locate_assets(source: Path) -> dict[str, Path]:
    files = [p for p in source.rglob("*") if p.is_file() and p.suffix.lower() in IMAGE_EXTENSIONS]
    result: dict[str, Path] = {}
    for asset_id, spec in ASSET_SPECS.items():
        matches = [p for p in files if p.stem.casefold() == spec["stem"].casefold()]
        if len(matches) != 1:
            raise ValueError(f"{asset_id}: expected exactly one file named {spec['stem']}.*; found {len(matches)}")
        result[asset_id] = matches[0]
    recognized = {p.resolve() for p in result.values()}
    extras = [p for p in files if p.resolve() not in recognized]
    if extras:
        raise ValueError("Unknown image files in city-map package: " + ", ".join(p.name for p in extras))
    return result


def _key_magenta(image: Image.Image) -> Image.Image:
    rgba = image.convert("RGBA")
    pixels = rgba.load()
    for y in range(rgba.height):
        for x in range(rgba.width):
            r, g, b, a = pixels[x, y]
            if r >= 220 and g <= 80 and b >= 220:
                pixels[x, y] = (r, g, b, 0)
    return rgba


def validate_and_import(source: Path, assets_root: Path, *, dry_run: bool = False) -> dict[str, Any]:
    source = source.resolve()
    assets_root = assets_root.resolve()
    mapping = locate_assets(source)
    master_size: tuple[int, int] | None = None
    records = []
    runtime_root = assets_root / "world" / "city_map" / "runtime"
    source_root = assets_root / "world" / "city_map" / "source"

    for asset_id in ASSET_SPECS:
        path, spec = mapping[asset_id], ASSET_SPECS[asset_id]
        try:
            with Image.open(path) as opened:
                opened.verify()
            with Image.open(path) as opened:
                image = opened.copy()
                width, height = image.size
                image.load()
        except Exception as exc:
            raise ValueError(f"Cannot decode {asset_id} ({path.name}): {exc}") from exc
        if width <= 0 or height <= 0:
            raise ValueError(f"Invalid dimensions for {asset_id}: {width}x{height}")
        if spec["kind"] == "master":
            if width * 9 != height * 16:
                raise ValueError(f"city_master must be 16:9, got {width}x{height}")
            master_size = (width, height)
        elif spec["kind"] in {"occlusion", "screen_fx"} and master_size and (width, height) != master_size:
            raise ValueError(f"{asset_id} must match master dimensions {master_size}, got {(width, height)}")
        if spec["kind"] == "keyed_sheet":
            cols, rows = spec["grid"]
            if width % cols or height % rows:
                raise ValueError(f"{asset_id} dimensions {width}x{height} are not divisible by {cols}x{rows} grid")
        records.append({
            "asset_id": asset_id,
            "source_filename": path.name,
            "source_format": path.suffix.lower().lstrip("."),
            "source_file_size_bytes": path.stat().st_size,
            "source_sha256": sha256(path),
            "source_width": width,
            "source_height": height,
            "runtime_path": f"game_assets/world/city_map/runtime/{spec['runtime']}",
            "runtime_format": Path(spec["runtime"]).suffix.lstrip("."),
            "runtime_sha256": None,
            "alpha_mode": "preserved" if image.mode in ("RGBA", "LA") else "opaque_or_keyed",
            "role": spec["kind"],
            "status": "validated",
        })

    if dry_run:
        return {"status": "dry_run_validated", "assets": records, "asset_count": len(records), "dry_run": True}

    source_root.mkdir(parents=True, exist_ok=True)
    runtime_root.mkdir(parents=True, exist_ok=True)
    for asset_id, path in mapping.items():
        spec = ASSET_SPECS[asset_id]
        source_target = source_root / path.name
        runtime_target = runtime_root / spec["runtime"]
        if source_target.exists() and sha256(source_target) != sha256(path):
            raise ValueError(f"Refusing to overwrite changed source file: {source_target}")
        if not source_target.exists():
            shutil.copy2(path, source_target)
        with Image.open(source_target) as opened:
            image = opened.copy()
        if spec["kind"] in {"keyed_sheet", "occlusion"}:
            image = _key_magenta(image)
        if spec["kind"] == "occlusion":
            image.save(runtime_target, format="PNG", optimize=False)
        elif spec["kind"] in {"keyed_sheet", "screen_fx"}:
            image.save(runtime_target, format="WEBP", lossless=True, method=6)
        else:
            image.convert("RGB").save(runtime_target, format="WEBP", quality=92, method=6)
        record = next(item for item in records if item["asset_id"] == asset_id)
        record["runtime_sha256"] = sha256(runtime_target)

    manifest_path = assets_root / "world" / "city_map" / "city_map_manifest.json"
    manifest = json.loads(manifest_path.read_text(encoding="utf-8")) if manifest_path.is_file() else {
        "schema_version": "1.0.0", "package_id": "growcrafter_city_map"
    }
    manifest.update({
        "status": "technically_validated_pending_visual_review",
        "source_order": list(ASSET_SPECS),
        "coordinate_space": {"master_reference_width": records[0]["source_width"],
                             "master_reference_height": records[0]["source_height"],
                             "aspect_ratio": "16:9", "dimensions_verified": True},
        "assets": records,
        "approvals": {"source_received": True, "imported": True, "technically_validated": True,
                      "visual_review": False, "runtime_approved": False},
    })
    manifest_path.write_text(json.dumps(manifest, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
    return {"status": manifest["status"], "assets": records, "asset_count": len(records),
            "manifest": str(manifest_path), "dry_run": False}


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--source", default="build/city-map-drive-transfer")
    parser.add_argument("--root", default="game_assets")
    parser.add_argument("--report", default="build/city-map-import-report.json")
    parser.add_argument("--dry-run", action="store_true")
    args = parser.parse_args()
    source = Path(args.source)
    if not source.is_dir():
        if args.dry_run:
            raise SystemExit(f"Source folder does not exist: {source}")
        source.mkdir(parents=True, exist_ok=True)
    result = validate_and_import(source, Path(args.root), dry_run=args.dry_run)
    report = Path(args.report)
    report.parent.mkdir(parents=True, exist_ok=True)
    report.write_text(json.dumps(result, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
    print(json.dumps(result, ensure_ascii=False, indent=2))
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
