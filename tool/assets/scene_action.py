#!/usr/bin/env python3
"""Resolve one scene's Drive manifest/summary pair into explicit image selectors."""
from __future__ import annotations

import argparse
import json
import re
from pathlib import Path, PurePosixPath
from typing import Any

from scene_registry import validate_scene_id

IMAGE_EXTENSIONS = {".png", ".jpg", ".jpeg", ".webp"}


def _scene_id(value: Any) -> str:
    return validate_scene_id(value)


def _one_file(directory: Path, filename: str) -> Path:
    matches = sorted(path for path in directory.rglob(filename) if path.is_file())
    if len(matches) != 1:
        raise ValueError(f"Expected exactly one {filename} in {directory}, found {len(matches)}")
    return matches[0]


def _resolve_source(root_path: Path, relative: PurePosixPath, target: str) -> tuple[Path, str | None]:
    """Find the declared source; tolerate a different image extension with the same stem.

    Manifests may declare ``*.png`` while the transfer mapping stores the Drive JPEG as
    ``*.jpg``. The rest of the pipeline already matches sources by stem, so the scene
    action must not reject the manifest for that alone. Exactly one alternative is
    accepted; several alternatives are ambiguous and rejected.
    """
    exact = (root_path / Path(*relative.parts[1:])).resolve()
    if not exact.is_relative_to(root_path):
        raise ValueError(f"Asset target escapes root: {target}")
    if exact.is_file():
        return exact, None
    alternatives: list[Path] = []
    if exact.parent.is_dir():
        wanted = exact.stem.casefold()
        alternatives = sorted(
            path for path in exact.parent.iterdir()
            if path.is_file()
            and path.stem.casefold() == wanted
            and path.suffix.lower() in IMAGE_EXTENSIONS
        )
    if len(alternatives) == 1:
        found = alternatives[0]
        return found.resolve(), (
            f"Manifest declares {relative.name} but the transferred source is {found.name}; "
            "using the existing source with the same stem."
        )
    if len(alternatives) > 1:
        names = ", ".join(path.name for path in alternatives)
        raise ValueError(f"Ambiguous source for declared target {target}: {names}")
    raise ValueError(f"Declared scene source is missing after Drive sync: {exact.relative_to(root_path)}")




def _asset_visible_dimensions(
    asset: dict[str, Any], global_scale: dict[str, Any]
) -> tuple[float, float] | None:
    """Return dimensions in scene reference pixels when the manifest defines them."""
    visible = asset.get("visible_dimensions_px")
    if isinstance(visible, dict):
        width, height = visible.get("width_px"), visible.get("height_px")
        if (
            isinstance(width, (int, float)) and not isinstance(width, bool) and width > 0
            and isinstance(height, (int, float)) and not isinstance(height, bool) and height > 0
        ):
            return float(width), float(height)

    width, height = asset.get("display_width_px"), asset.get("display_height_px")
    if (
        isinstance(width, (int, float)) and not isinstance(width, bool) and width > 0
        and isinstance(height, (int, float)) and not isinstance(height, bool) and height > 0
    ):
        return float(width), float(height)

    physical = asset.get("physical_dimensions_m")
    pixels_per_meter = global_scale.get("virtual_pixels_per_game_meter")
    if isinstance(physical, dict) and (
        isinstance(pixels_per_meter, (int, float))
        and not isinstance(pixels_per_meter, bool) and pixels_per_meter > 0
    ):
        width_m, height_m = physical.get("width_m"), physical.get("height_m")
        if (
            isinstance(width_m, (int, float)) and not isinstance(width_m, bool) and width_m > 0
            and isinstance(height_m, (int, float)) and not isinstance(height_m, bool) and height_m > 0
        ):
            return float(width_m) * float(pixels_per_meter), float(height_m) * float(pixels_per_meter)
    return None


def l2_dynamic_overlap_warnings(
    layout: dict[str, Any], manifest: dict[str, Any]
) -> list[str]:
    """Report intersecting l2_dynamic slot bounds using explicit manifest geometry only."""
    raw_assets = manifest.get("assets", [])
    if not isinstance(raw_assets, list):
        return []
    assets = {
        asset["id"]: asset
        for asset in raw_assets
        if isinstance(asset, dict) and isinstance(asset.get("id"), str)
    }
    clips = layout.get("clips", {})
    if not isinstance(clips, dict):
        clips = {}
    global_scale = manifest.get("global_scale", {})
    if not isinstance(global_scale, dict):
        global_scale = {}

    positioned: list[tuple[str, float, float, float, float]] = []
    unmeasured = 0
    for slot in layout.get("slots", []):
        if not isinstance(slot, dict) or slot.get("layer") != "l2_dynamic":
            continue
        x, y, scale = slot.get("x"), slot.get("y"), slot.get("scale", 1)
        if any(
            not isinstance(value, (int, float)) or isinstance(value, bool)
            for value in (x, y, scale)
        ) or scale <= 0:
            continue

        references = slot.get("pool", [])
        if not isinstance(references, list):
            continue
        bounds: list[tuple[float, float, float, float]] = []
        for reference in references:
            asset_id = None
            match = re.fullmatch(r"cell:([^:]+):r\d+_c\d+", str(reference))
            if match:
                asset_id = match.group(1)
            else:
                match = re.fullmatch(r"asset:([^:]+)", str(reference))
                if match:
                    asset_id = match.group(1)
                elif str(reference).startswith("clip:"):
                    clip = clips.get(str(reference)[5:])
                    if isinstance(clip, dict):
                        asset_id = clip.get("asset_id")
            asset = assets.get(asset_id) if isinstance(asset_id, str) else None
            if not isinstance(asset, dict):
                continue
            dimensions = _asset_visible_dimensions(asset, global_scale)
            if dimensions is None:
                continue
            width, height = dimensions
            width *= float(scale)
            height *= float(scale)
            anchor = asset.get("anchor") or slot.get("anchor") or "bottom_center"
            if anchor == "top_left":
                left, top = float(x), float(y)
            elif anchor == "top_center":
                left, top = float(x) - width / 2, float(y)
            elif anchor == "center":
                left, top = float(x) - width / 2, float(y) - height / 2
            elif anchor == "center_left":
                left, top = float(x), float(y) - height / 2
            elif anchor == "center_right":
                left, top = float(x) - width, float(y) - height / 2
            else:
                # Match AssetManifestEntry.placementAlignment's bottom-center fallback.
                left, top = float(x) - width / 2, float(y) - height
            bounds.append((left, top, left + width, top + height))

        if not bounds:
            unmeasured += 1
            continue
        positioned.append((
            str(slot.get("slot_id") or "?"),
            min(rect[0] for rect in bounds),
            min(rect[1] for rect in bounds),
            max(rect[2] for rect in bounds),
            max(rect[3] for rect in bounds),
        ))

    warnings: list[str] = []
    scene = str(layout.get("scene_id") or manifest.get("scene_id") or "scene")
    for index, first in enumerate(positioned):
        for second in positioned[index + 1:]:
            overlap_width = min(first[3], second[3]) - max(first[1], second[1])
            overlap_height = min(first[4], second[4]) - max(first[2], second[2])
            if overlap_width > 0 and overlap_height > 0:
                warnings.append(
                    f"{scene}: l2_dynamic slots {first[0]!r} and {second[0]!r} "
                    f"overlap by {overlap_width:.1f}×{overlap_height:.1f} reference pixels."
                )
    if unmeasured:
        warnings.append(
            f"{scene}: overlap analysis skipped {unmeasured} l2_dynamic slot(s) "
            "because their pool assets have no explicit visible/display dimensions."
        )
    return warnings

def _validate_scene_layout(layout: dict[str, Any], scene: str, manifest: dict[str, Any]) -> dict[str, Any]:
    """Validate the runtime layout against the exact scene manifest before image processing."""
    if layout.get("scene_id") != scene:
        raise ValueError(
            f"Layout scene_id {layout.get('scene_id')!r} does not match requested scene {scene!r}."
        )
    canvas = layout.get("canvas")
    if not isinstance(canvas, dict):
        raise ValueError("Scene layout requires a canvas object.")
    width, height = canvas.get("width"), canvas.get("height")
    if not isinstance(width, int) or isinstance(width, bool) or width <= 0:
        raise ValueError("Scene layout canvas.width must be a positive integer.")
    if not isinstance(height, int) or isinstance(height, bool) or height <= 0:
        raise ValueError("Scene layout canvas.height must be a positive integer.")

    manifest_assets = manifest.get("assets", [])
    assets: dict[str, dict[str, Any]] = {}
    for item in manifest_assets:
        if isinstance(item, dict) and isinstance(item.get("id"), str):
            assets[item["id"]] = item
    if not assets:
        raise ValueError("Scene manifest contains no identifiable assets.")

    def require_asset(asset_id: Any, source: str) -> dict[str, Any]:
        if not isinstance(asset_id, str) or asset_id not in assets:
            raise ValueError(f"{source}: unknown manifest asset ID {asset_id!r}.")
        return assets[asset_id]

    full_layers = layout.get("full_layers")
    if not isinstance(full_layers, dict):
        raise ValueError("Scene layout requires full_layers.")
    base_ids = full_layers.get("base", [])
    if not isinstance(base_ids, list):
        raise ValueError("full_layers.base must be an array.")
    for asset_id in base_ids:
        require_asset(asset_id, "full_layers.base")

    weather = full_layers.get("time_weather_variants", {})
    if weather:
        if not isinstance(weather, dict) or not isinstance(weather.get("variants", {}), dict):
            raise ValueError("full_layers.time_weather_variants.variants must be an object.")
        for variant, asset_id in weather.get("variants", {}).items():
            require_asset(asset_id, f"time/weather variant {variant}")

    fx_section = full_layers.get("fx_presets", {})
    if fx_section:
        if not isinstance(fx_section, dict) or not isinstance(fx_section.get("presets", {}), dict):
            raise ValueError("full_layers.fx_presets.presets must be an object.")
        for preset_id, preset in fx_section.get("presets", {}).items():
            if not isinstance(preset, dict) or not isinstance(preset.get("frames", []), list):
                raise ValueError(f"FX preset {preset_id}: frames must be an array.")
            for asset_id in preset.get("frames", []):
                require_asset(asset_id, f"FX preset {preset_id}")
            opacity = preset.get("opacity", 1)
            if not isinstance(opacity, (int, float)) or isinstance(opacity, bool) or not 0 <= opacity <= 1:
                raise ValueError(f"FX preset {preset_id}: opacity must be between 0 and 1.")

    clips = layout.get("clips", {})
    if not isinstance(clips, dict):
        raise ValueError("Scene layout clips must be an object.")
    for clip_id, clip in clips.items():
        if not isinstance(clip, dict):
            raise ValueError(f"Clip {clip_id} must be an object.")
        asset = require_asset(clip.get("asset_id"), f"clip {clip_id}")
        row = clip.get("row", 0)
        start_col = clip.get("start_col", 0)
        frame_count = clip.get("frame_count", 1)
        fps = clip.get("fps", 0)
        rows = asset.get("rows", 1)
        columns = asset.get("columns", 1)
        for field, value in (("row", row), ("start_col", start_col), ("frame_count", frame_count), ("fps", fps)):
            if not isinstance(value, int) or isinstance(value, bool) or value < 0:
                raise ValueError(f"Clip {clip_id}: {field} must be a non-negative integer.")
        if frame_count < 1:
            raise ValueError(f"Clip {clip_id}: frame_count must be positive.")
        if row >= rows or start_col >= columns:
            raise ValueError(
                f"Clip {clip_id}: row/start_col ({row}, {start_col}) exceeds "
                f"asset {clip.get('asset_id')} grid ({rows} rows, {columns} columns)."
            )
        if not isinstance(clip.get("loop", True), bool):
            raise ValueError(f"Clip {clip_id}: loop must be boolean.")

    converted_trans_references = 0

    def normalize_reference(reference: Any, source: str, *, clips_only: bool = False) -> str:
        nonlocal converted_trans_references
        if not isinstance(reference, str):
            raise ValueError(f"{source}: reference must be a string.")
        if reference.startswith("clip:"):
            clip_id = reference[5:]
            if clip_id not in clips:
                raise ValueError(f"{source}: unknown clip reference {reference!r}.")
            return reference
        if clips_only:
            raise ValueError(f"{source}: moving-track pools accept clip references only, got {reference!r}.")
        asset_match = re.fullmatch(r"asset:([^:]+)", reference)
        if asset_match:
            require_asset(asset_match.group(1), source)
            return reference
        match = re.fullmatch(r"cell:([^:]+):r(\d+)_c(\d+)", reference)
        if not match:
            raise ValueError(f"{source}: unsupported layout reference {reference!r}.")
        asset_id, row_text, col_text = match.groups()
        asset = require_asset(asset_id, source)
        if str(asset.get("mode") or "").casefold() == "trans":
            converted_trans_references += 1
            return f"asset:{asset_id}"
        row, col = int(row_text), int(col_text)
        rows, columns = asset.get("rows", 1), asset.get("columns", 1)
        if row >= rows or col >= columns:
            raise ValueError(
                f"{source}: {reference!r} exceeds asset grid ({rows} rows, {columns} columns)."
            )
        return reference

    tracks = layout.get("moving_tracks", [])
    if not isinstance(tracks, list):
        raise ValueError("moving_tracks must be an array.")
    track_ids: set[str] = set()
    for index, track in enumerate(tracks):
        if not isinstance(track, dict):
            raise ValueError(f"moving_tracks[{index}] must be an object.")
        track_id = track.get("track_id")
        if not isinstance(track_id, str) or not track_id or track_id in track_ids:
            raise ValueError(f"moving_tracks[{index}] has a missing or duplicate track_id.")
        track_ids.add(track_id)
        pool = track.get("pool", [])
        if not isinstance(pool, list) or not pool:
            raise ValueError(f"Moving track {track_id} requires a non-empty pool.")
        for reference in pool:
            normalize_reference(reference, f"moving track {track_id}", clips_only=True)

    slots = layout.get("slots", [])
    if not isinstance(slots, list):
        raise ValueError("slots must be an array.")
    slot_ids: set[str] = set()
    for index, slot in enumerate(slots):
        if not isinstance(slot, dict):
            raise ValueError(f"slots[{index}] must be an object.")
        slot_id = slot.get("slot_id")
        if not isinstance(slot_id, str) or not slot_id or slot_id in slot_ids:
            raise ValueError(f"slots[{index}] has a missing or duplicate slot_id.")
        slot_ids.add(slot_id)
        pool = slot.get("pool", [])
        if not isinstance(pool, list):
            raise ValueError(f"Slot {slot_id}: pool must be an array.")
        slot["pool"] = [
            normalize_reference(reference, f"slot {slot_id}") for reference in pool
        ]
        state_chain = slot.get("state_chain", [])
        if not isinstance(state_chain, list):
            raise ValueError(f"Slot {slot_id}: state_chain must be an array.")
        slot["state_chain"] = [
            normalize_reference(reference, f"slot {slot_id} state_chain")
            for reference in state_chain
        ]
        coupling = slot.get("fx_coupling", {})
        if not isinstance(coupling, dict):
            raise ValueError(f"Slot {slot_id}: fx_coupling must be an object.")
        normalized_coupling = {}
        for reference, preset_ids in coupling.items():
            normalized_reference = normalize_reference(reference, f"slot {slot_id} fx_coupling")
            if normalized_reference not in slot["pool"]:
                raise ValueError(f"Slot {slot_id}: fx_coupling reference {reference!r} is not in its pool.")
            if not isinstance(preset_ids, list):
                raise ValueError(f"Slot {slot_id}: FX coupling for {reference} must be an array.")
            for preset_id in preset_ids:
                if preset_id not in fx_section.get("presets", {}):
                    raise ValueError(f"Slot {slot_id}: unknown FX preset {preset_id!r}.")
            normalized_coupling[normalized_reference] = preset_ids
        slot["fx_coupling"] = normalized_coupling

    atlas_columns = layout.get("atlas_columns")
    if atlas_columns is not None and not isinstance(atlas_columns, dict):
        raise ValueError("atlas_columns must be an object when declared.")
    inferred_columns: dict[str, int] = {}
    for slot in slots:
        for reference in slot.get("pool", []):
            if isinstance(reference, str):
                match = re.fullmatch(r"cell:([^:]+):r(\d+)_c(\d+)", reference)
                if match:
                    atlas_id, _row, col = match.groups()
                    inferred_columns[atlas_id] = max(inferred_columns.get(atlas_id, 0), int(col) + 1)
    for atlas_id, inferred_count in inferred_columns.items():
        declared_count = assets[atlas_id].get("columns", 1)
        if inferred_count != declared_count:
            raise ValueError(
                f"Slot references infer {inferred_count} columns for {atlas_id} "
                f"while the manifest declares {declared_count}; runtime cell indexing would be ambiguous."
            )
    for atlas_id, count in (atlas_columns or {}).items():
        if atlas_id not in assets:
            raise ValueError(f"atlas_columns references unknown manifest asset {atlas_id!r}.")
        if not isinstance(count, int) or isinstance(count, bool) or count <= 0:
            raise ValueError(f"atlas_columns[{atlas_id!r}] must be a positive integer.")
        declared_count = assets[atlas_id].get("columns", 1)
        if count != declared_count:
            raise ValueError(
                f"atlas_columns[{atlas_id!r}]={count} differs from manifest columns={declared_count}."
            )

    manifest_resolution = manifest.get("reference_resolution")
    if isinstance(manifest_resolution, dict):
        if manifest_resolution.get("width") != width or manifest_resolution.get("height") != height:
            raise ValueError(
                f"Layout canvas {width}x{height} differs from manifest reference_resolution "
                f"{manifest_resolution.get('width')}x{manifest_resolution.get('height')}."
            )

    declared_scale = manifest.get("global_scale")
    layout_scale = layout.get("global_scale")
    if declared_scale is not None and layout_scale is not None:
        if declared_scale != layout_scale:
            raise ValueError(
                f"Scene layout global_scale {layout_scale!r} differs from manifest {declared_scale!r}."
            )

    crop = layout.get("counter_occlusion_crop")
    if crop is not None:
        if not isinstance(crop, dict):
            raise ValueError("counter_occlusion_crop must be an object.")
        x, y = crop.get("x"), crop.get("y")
        crop_width, crop_height = crop.get("width"), crop.get("height")
        values = (x, y, crop_width, crop_height)
        if any(not isinstance(value, (int, float)) or isinstance(value, bool) for value in values):
            raise ValueError("counter_occlusion_crop requires numeric x, y, width and height.")
        if x < 0 or y < 0 or crop_width <= 0 or crop_height <= 0 or x + crop_width > width or y + crop_height > height:
            raise ValueError("counter_occlusion_crop lies outside the declared scene canvas.")

    return {
        "scene_id": scene,
        "canvas": {"width": width, "height": height},
        "clip_count": len(clips),
        "moving_track_count": len(tracks),
        "slot_count": len(slots),
        "fx_preset_count": len(fx_section.get("presets", {})),
        "atlas_columns_source": "explicit" if atlas_columns else "inferred_and_verified_against_manifest",
        "reference_validation": "passed",
        "trans_asset_references_converted": converted_trans_references,
        "warnings": l2_dynamic_overlap_warnings(layout, manifest),
    }

def resolve_scene(root: str | Path, scene_id: str, docs_dir: str | Path | None = None, *, allow_missing_sources: bool = False) -> dict[str, Any]:
    root_path = Path(root).resolve()
    scene = _scene_id(scene_id)
    documents = Path(docs_dir).resolve() if docs_dir else root_path
    manifest_path = _one_file(documents, f"{scene}_manifest.json")
    summary_path = _one_file(documents, f"{scene}_summary.md")
    try:
        manifest = json.loads(manifest_path.read_text(encoding="utf-8"))
    except (OSError, UnicodeError, json.JSONDecodeError) as exc:
        raise ValueError(f"Cannot read scene manifest {manifest_path}: {exc}") from exc
    if not isinstance(manifest, dict):
        raise ValueError("Scene manifest root must be a JSON object")
    declared_scene = _scene_id(manifest.get("scene_id"))
    if declared_scene != scene:
        raise ValueError(f"Requested scene {scene}, but manifest declares {declared_scene}")
    summary = summary_path.read_text(encoding="utf-8")
    if not summary.strip():
        raise ValueError(f"Scene summary is empty: {summary_path}")
    layout_matches = sorted(path for path in documents.rglob(f"{scene}_layout.json") if path.is_file())
    if len(layout_matches) > 1:
        raise ValueError(f"Expected at most one {scene}_layout.json in {documents}, found {len(layout_matches)}")
    runtime_layout_path = root_path / "scenes" / scene / f"{scene}_layout.json"
    layout_path = (
        runtime_layout_path if runtime_layout_path.is_file()
        else layout_matches[0] if layout_matches
        else runtime_layout_path
    )
    layout_summary = None
    if layout_path.is_file():
        try:
            layout_data = json.loads(layout_path.read_text(encoding="utf-8"))
        except (OSError, UnicodeError, json.JSONDecodeError) as exc:
            raise ValueError(f"Cannot read scene layout {layout_path}: {exc}") from exc
        if not isinstance(layout_data, dict):
            raise ValueError("Scene layout root must be a JSON object.")
        layout_summary = _validate_scene_layout(layout_data, scene, manifest)
    assets = manifest.get("assets")
    if not isinstance(assets, list) or not assets:
        raise ValueError(f"Scene {scene}: manifest must contain a non-empty assets array")
    selectors: list[str] = []
    sources: list[dict[str, Any]] = []
    warnings: list[str] = []
    if layout_summary is not None:
        warnings.extend(layout_summary.get("warnings", []))
    seen: set[str] = set()
    seen_stems: set[str] = set()
    for index, asset in enumerate(assets):
        if not isinstance(asset, dict):
            raise ValueError(f"Scene {scene}: assets[{index}] must be an object")
        target = asset.get("repo_target_path") or asset.get("repo_path") or asset.get("target_path")
        if not isinstance(target, str) or not target.strip():
            raise ValueError(f"Scene {scene}: assets[{index}] has no repo_target_path")
        relative = PurePosixPath(target.replace("\\", "/"))
        if relative.is_absolute() or any(part in {"", ".", ".."} for part in relative.parts):
            raise ValueError(f"Unsafe asset target path: {target}")
        if (len(relative.parts) != 5 or relative.parts[:3] != ("game_assets", "scenes", scene)
                or relative.suffix.lower() not in IMAGE_EXTENSIONS or not relative.stem.endswith("_NEW")):
            raise ValueError(f"Asset target must be a *_NEW image inside game_assets/scenes/{scene}/<layer>/: {target}")
        stem_key = relative.with_suffix("").as_posix().casefold()
        if stem_key in seen_stems:
            raise ValueError(f"Duplicate scene asset target: {target}")
        seen_stems.add(stem_key)
        source = None
        warning = None
        try:
            source, warning = _resolve_source(root_path, relative, target)
        except ValueError as exc:
            if not (allow_missing_sources and "source is missing after Drive sync" in str(exc)):
                raise
        # A documents-only dry run uses the canonical manifest target as its selector.
        # It must not pretend that a local image exists or try to hash/render one.
        selector = (
            source.relative_to(root_path).as_posix()
            if source is not None
            else PurePosixPath(*relative.parts[1:]).as_posix()
        )
        if selector in seen:
            raise ValueError(f"Duplicate scene asset target: {target}")
        seen.add(selector)
        selectors.append(selector)
        sources.append({
            "id": asset.get("id"),
            "declared": relative.as_posix(),
            "resolved": f"game_assets/{selector}",
            "available_locally": source is not None,
            "extension_mismatch": warning is not None,
        })
        if warning:
            warnings.append(f"{asset.get('id') or relative.name}: {warning}")
    return {
        "schema_version": 2,
        "scene_id": scene,
        "manifest": str(manifest_path),
        "summary": str(summary_path),
        "layout": (
            {"path": str(layout_path), **layout_summary}
            if layout_summary is not None else None
        ),
        "selectors": selectors,
        "sources": sources,
        "warnings": warnings,
    }


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--root", default="game_assets")
    parser.add_argument("--docs-dir", default=None)
    parser.add_argument("--scene-id", required=True)
    parser.add_argument("--output", default="build/scene_selection.json")
    parser.add_argument(
        "--allow-missing-sources", action="store_true",
        help="Resolve manifest selectors without requiring local image downloads (documents-only dry run).",
    )
    args = parser.parse_args()
    result = resolve_scene(
        args.root, args.scene_id, args.docs_dir,
        allow_missing_sources=args.allow_missing_sources,
    )
    output = Path(args.output)
    output.parent.mkdir(parents=True, exist_ok=True)
    output.write_text(json.dumps(result, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
    print(json.dumps(result, ensure_ascii=False, indent=2))
    for warning in result["warnings"]:
        print(f"::warning::{warning}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
