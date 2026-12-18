#!/usr/bin/env python3
"""Import and technically validate the 15-asset GrowCrafter city-map package."""
from __future__ import annotations

import argparse
import hashlib
import json
import shutil
from pathlib import Path
from typing import Any

from PIL import Image

DEFAULT_FOLDER_ID = "1I9XhoTxVGTqNCPG_-XgGsBpBolG0VXOH"
CITY_MAP_REL = Path("scenes/city_map")
ASSET_SPECS: dict[str, dict[str, Any]] = {
    "city_master": {"source_filename":"city_master_original.jpeg","kind":"opaque","runtime":"l1_base/city_master.webp","grid":(1,1)},
    "city_nw": {"source_filename":"city_nw_original.jpeg","kind":"opaque","runtime":"l1_base/city_nw.webp","grid":(1,1)},
    "city_ne": {"source_filename":"city_ne_original.jpeg","kind":"opaque","runtime":"l1_base/city_ne.webp","grid":(1,1)},
    "city_sw": {"source_filename":"city_sw_original.jpeg","kind":"opaque","runtime":"l1_base/city_sw.webp","grid":(1,1)},
    "city_se": {"source_filename":"city_se_original.jpeg","kind":"opaque","runtime":"l1_base/city_se.webp","grid":(1,1)},
    "l2_traffic": {"source_filename":"l2_traffic_original.jpeg","kind":"keyed_sheet","runtime":"l2_dynamic/l2_traffic.webp","grid":(4,2)},
    "l2_special_vehicles": {"source_filename":"l2_special_vehicles_original.jpeg","kind":"keyed_sheet","runtime":"l2_dynamic/l2_special_vehicles.webp","grid":(3,2)},
    "l2_event_props": {"source_filename":"l2_event_props_original.jpeg","kind":"keyed_sheet","runtime":"l2_dynamic/l2_event_props.webp","grid":(4,2)},
    "l3_occlusion": {"source_filename":"l3_occlusion_original.jpeg","kind":"keyed_sheet","runtime":"l3_occlusion/l3_occlusion.webp","grid":(1,1)},
    "l4_fx_night": {"source_filename":"l4_fx_night_original.jpeg","kind":"screen_fx","runtime":"l4_fx_light/l4_fx_night.webp","grid":(1,1)},
    "l4_fx_rain": {"source_filename":"l4_fx_rain_original.jpeg","kind":"screen_fx","runtime":"l4_fx_light/l4_fx_rain.webp","grid":(1,1)},
    "city_pedestrians_walk": {"source_filename":"city_pedestrians_walk_original.png","kind":"rgba_sheet","runtime":"l2_dynamic/city_pedestrians_walk.webp","grid":(4,2),"fps":9},
    "city_cyclist_ride": {"source_filename":"city_cyclist_ride_original.png","kind":"rgba_sheet","runtime":"l2_dynamic/city_cyclist_ride.webp","grid":(4,2),"fps":11},
    "city_fountain_loop": {"source_filename":"city_fountain_loop_original.png","kind":"rgba_sheet","runtime":"l2_dynamic/city_fountain_loop.webp","grid":(3,2),"fps":8},
    "city_rooftop_steam": {"source_filename":"city_rooftop_steam_original.png","kind":"rgba_sheet","runtime":"l2_dynamic/city_rooftop_steam.webp","grid":(3,2),"fps":7},
}
IMAGE_EXTENSIONS = {".png", ".jpg", ".jpeg", ".webp"}

# Google Drive currently exports these 15 source assets with timestamp filenames.
# The mapping was verified against the downloaded workflow artifact (run 50203675756).
DRIVE_FILENAME_ALIASES = {
    "city_master": "1797552683892.jpg",
    "city_nw": "1797552686491.jpg",
    "city_ne": "1797552689366.jpg",
    "city_sw": "1797552692631.jpg",
    "city_se": "1797552697362.jpg",
    "l2_traffic": "1797552701430.jpg",
    "l2_special_vehicles": "1797552704777.jpg",
    "l2_event_props": "1797552708185.jpg",
    "l3_occlusion": "1797552712468.jpg",
    "l4_fx_night": "1797552715335.jpg",
    "l4_fx_rain": "1797552718416.jpg",
    "city_pedestrians_walk": "1797556923832.png",
    "city_cyclist_ride": "1797556926393.png",
    "city_fountain_loop": "1797556932221.png",
    "city_rooftop_steam": "1797556933912.png",
}
IGNORED_DRIVE_FILES = {"1797556934381.jpg"}  # contact-sheet/reference preview, not a runtime asset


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
        expected = spec["source_filename"]
        accepted_names = {expected.casefold()}
        alias = DRIVE_FILENAME_ALIASES.get(asset_id)
        if alias:
            accepted_names.add(alias.casefold())
        matches = [p for p in files if p.name.casefold() in accepted_names]
        if len(matches) != 1:
            raise ValueError(
                f"{asset_id}: expected exactly one source named {expected} "
                f"(or verified Drive alias {alias}); found {len(matches)}"
            )
        result[asset_id] = matches[0]
    recognized = {p.resolve() for p in result.values()}
    ignored = {name.casefold() for name in IGNORED_DRIVE_FILES}
    extras = [p for p in files if p.resolve() not in recognized and p.name.casefold() not in ignored]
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
    source, assets_root = source.resolve(), assets_root.resolve()
    mapping = locate_assets(source)
    master_size: tuple[int, int] | None = None
    records: list[dict[str, Any]] = []

    for asset_id, spec in ASSET_SPECS.items():
        path = mapping[asset_id]
        try:
            with Image.open(path) as opened:
                opened.verify()
            with Image.open(path) as opened:
                image = opened.copy()
                image.load()
                width, height = image.size
                mode = image.mode
        except Exception as exc:
            raise ValueError(f"Cannot decode {asset_id} ({path.name}): {exc}") from exc
        if width <= 0 or height <= 0:
            raise ValueError(f"Invalid dimensions for {asset_id}: {width}x{height}")
        if asset_id == "city_master":
            if width * 9 != height * 16:
                raise ValueError(f"city_master must be 16:9, got {width}x{height}")
            master_size = (width, height)
        # Magenta-keyed world-object sheets are packed atlases on the full
        # 16:9 canvas, not uniformly tiled sprite sheets. Only RGBA animation
        # sheets use fixed-size frame cells and therefore require divisibility.
        if spec["kind"] == "rgba_sheet":
            cols, rows = spec["grid"]
            if width % cols or height % rows:
                raise ValueError(f"{asset_id} dimensions {width}x{height} are not divisible by {cols}x{rows} animation grid")
        if asset_id in {"l3_occlusion", "l4_fx_night", "l4_fx_rain"} and master_size and (width, height) != master_size:
            raise ValueError(f"{asset_id} must match master dimensions {master_size}, got {(width, height)}")
        if spec["kind"] == "rgba_sheet" and mode not in {"RGBA", "LA"}:
            raise ValueError(f"{asset_id} must contain true alpha; source mode is {mode}")
        if spec["kind"] == "screen_fx":
            # Screen-FX artwork may touch the canvas edges (rain streaks/glows),
            # so corner-only checks reject valid assets. Require a predominantly
            # near-black canvas instead; JPEG compression can lift black to 1–7.
            import numpy as np
            rgb = image.convert("RGB")
            pixels = np.asarray(rgb, dtype=np.uint8)
            near_black_ratio = float((pixels.max(axis=2) <= 8).mean())
            if near_black_ratio < 0.50:
                raise ValueError(
                    f"{asset_id} must have a predominantly black background for Screen blending "
                    f"(near-black pixels: {near_black_ratio:.1%}; required: 50.0%)"
                )
        cols, rows = spec["grid"]
        records.append({
            "asset_id": asset_id,
            "source_filename": path.name,
            "source_format": path.suffix.lower().lstrip("."),
            "source_file_size_bytes": path.stat().st_size,
            "source_sha256": sha256(path),
            "source_width": width,
            "source_height": height,
            "frame_width": width // cols if spec["kind"] == "rgba_sheet" else None,
            "frame_height": height // rows if spec["kind"] == "rgba_sheet" else None,
            "runtime_path": (Path("game_assets") / CITY_MAP_REL / spec["runtime"]).as_posix(),
            "runtime_format": "webp",
            "runtime_sha256": None,
            "alpha_mode": "rgba_preserved" if spec["kind"] == "rgba_sheet" else ("magenta_keyed" if spec["kind"] == "keyed_sheet" else ("screen_black" if spec["kind"] == "screen_fx" else "opaque")),
            "grid": {
                "columns": cols,
                "rows": rows,
                "frame_count": cols * rows,
                "layout": "uniform_frames" if spec["kind"] == "rgba_sheet" else ("full_canvas" if asset_id == "l3_occlusion" else ("packed_atlas" if spec["kind"] == "keyed_sheet" else "single_image")),
            },
            "fps": spec.get("fps"),
            "status": {"technical_validation": "passed", "visual_review": "pending", "runtime_approval": "pending"},
        })

    if dry_run:
        return {"status": "dry_run_validated", "asset_count": len(records), "assets": records, "dry_run": True,
                "destination": (Path("game_assets") / CITY_MAP_REL).as_posix()}

    package_root = assets_root / CITY_MAP_REL
    source_root = package_root / "source"
    source_root.mkdir(parents=True, exist_ok=True)
    for asset_id, path in mapping.items():
        spec = ASSET_SPECS[asset_id]
        source_target = source_root / path.name
        if source_target.exists() and sha256(source_target) != sha256(path):
            raise ValueError(f"Refusing to overwrite changed source file: {source_target}")
        if not source_target.exists():
            shutil.copy2(path, source_target)
        with Image.open(source_target) as opened:
            image = opened.copy()
        if spec["kind"] in {"keyed_sheet"}:
            image = _key_magenta(image)
        elif spec["kind"] == "rgba_sheet":
            image = image.convert("RGBA")
        elif spec["kind"] == "opaque":
            image = image.convert("RGB")
        runtime_target = package_root / spec["runtime"]
        runtime_target.parent.mkdir(parents=True, exist_ok=True)
        image.save(runtime_target, format="WEBP", lossless=True, method=6)
        next(item for item in records if item["asset_id"] == asset_id)["runtime_sha256"] = sha256(runtime_target)

    manifest_path = package_root / "city_map_manifest.json"
    manifest = json.loads(manifest_path.read_text(encoding="utf-8")) if manifest_path.is_file() else {}
    existing_assets = manifest.get("assets", [])
    existing_by_id = {item.get("id", item.get("asset_id")): item for item in existing_assets if isinstance(item, dict)}
    merged_assets = []
    for record in records:
        asset_id = record["asset_id"]
        merged = dict(existing_by_id.get(asset_id, {}))
        merged.update(record)
        merged["id"] = asset_id
        merged["actual_pixel_dimensions"] = {"width": record["source_width"], "height": record["source_height"]}
        merged["file_size_bytes"] = record["source_file_size_bytes"]
        merged["sha256"] = record["source_sha256"]
        merged["runtime_sha256"] = record["runtime_sha256"]
        merged_assets.append(merged)
    manifest.update({
        "schema_version": "1.0.0",
        "package_id": "growcrafter_city_map",
        "project": "GrowCrafter Academy",
        "reference_resolution": "2560x1440",
        "aspect_ratio": "16:9",
        "target_runtime_format": "webp",
        "package_status": {"technical_validation":"passed","visual_review":"pending","runtime_approval":"pending","repository_import_completed":True},
        "drive_folder_id": DEFAULT_FOLDER_ID,
        "total_assets": len(records),
        "assets": merged_assets,
    })
    manifest_path.write_text(json.dumps(manifest, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
    return {"status":"technically_validated_pending_visual_review","asset_count":len(records),"assets":records,
            "manifest":str(manifest_path),"destination":str(package_root),"dry_run":False}


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--source", default="build/city-map-drive-transfer")
    parser.add_argument("--root", default="game_assets")
    parser.add_argument("--report", default="build/city-map-import-report.json")
    parser.add_argument("--dry-run", action="store_true")
    args = parser.parse_args()
    source = Path(args.source)
    if not source.is_dir():
        raise SystemExit(f"Source folder does not exist: {source}")
    result = validate_and_import(source, Path(args.root), dry_run=args.dry_run)
    report = Path(args.report)
    report.parent.mkdir(parents=True, exist_ok=True)
    report.write_text(json.dumps(result, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
    print(json.dumps(result, ensure_ascii=False, indent=2))
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
