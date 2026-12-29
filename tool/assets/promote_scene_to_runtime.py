#!/usr/bin/env python3
"""Promote a processed scene's QA WebP outputs to OK, attach Schema-2.0 display
sizes from <scene>_manifest.json, register runtime layers in pubspec.yaml, and
sync into game_assets/runtime/.
"""
from __future__ import annotations

import argparse
import datetime as dt
import hashlib
import json
import re
from pathlib import Path
from typing import Any

from PIL import Image

import sync_ok_to_runtime

QA_FILE = re.compile(r"^(?P<stem>.+)_QA\.webp$", re.I)
LAYERS = ("l0_behind", "l1_base", "l2_dynamic", "l3_occlusion", "l4_fx_light")
INTERIOR_ZOOM_LAYERS = {"l2_dynamic", "l3_occlusion"}


def _measure_visible_bounds(path: Path) -> tuple[int, int, int, int] | None:
    """Return (canvas_w, canvas_h, visible_w, visible_h) for an image file."""
    try:
        with Image.open(path) as img:
            rgba = img.convert("RGBA")
            cw, ch = rgba.size
            alpha = rgba.getchannel("A")
            # Mask out near-zero alpha fringe (<= 16) for tight visible bounds.
            mask = alpha.point(lambda a: 255 if a > 16 else 0)
            bbox = mask.getbbox()
            if bbox is None:
                return cw, ch, cw, ch
            return cw, ch, bbox[2] - bbox[0], bbox[3] - bbox[1]
    except OSError:
        return None


def _sha(path: Path) -> str:
    digest = hashlib.sha256()
    with path.open("rb") as handle:
        for chunk in iter(lambda: handle.read(1024 * 1024), b""):
            digest.update(chunk)
    return digest.hexdigest()


def _load_display_sizes(scene_dir: Path, scene_id: str) -> dict[str, tuple[float, float]]:
    """Read optional Schema-2.0 visible_dimensions_px scaled for interior zoom."""
    manifest: dict[str, Any] | None = None
    for candidate in (
        scene_dir / "ASSET_MANIFEST.json",
        scene_dir / f"{scene_id}_manifest.json",
    ):
        if not candidate.is_file():
            continue
        try:
            loaded = json.loads(candidate.read_text(encoding="utf-8"))
        except (OSError, UnicodeError, json.JSONDecodeError):
            continue
        if isinstance(loaded, dict):
            if manifest is None or loaded.get("schema_version") == "2.0":
                manifest = loaded
                if loaded.get("schema_version") == "2.0":
                    break
    if not isinstance(manifest, dict):
        return {}
    perspective = manifest.get("perspective_presentation")
    zoom = 1.0
    if isinstance(perspective, dict):
        raw_zoom = perspective.get("interior_camera_zoom_factor")
        if isinstance(raw_zoom, (int, float)) and raw_zoom > 0:
            zoom = float(raw_zoom)
    result: dict[str, tuple[float, float]] = {}
    for asset in manifest.get("assets", []):
        if not isinstance(asset, dict):
            continue
        asset_id = asset.get("id")
        vis = asset.get("visible_dimensions_px")
        if not isinstance(asset_id, str) or not isinstance(vis, dict):
            continue
        w = vis.get("width_px")
        h = vis.get("height_px")
        if not isinstance(w, (int, float)) or not isinstance(h, (int, float)):
            continue
        layer = str(asset.get("layer") or "")
        factor = zoom if layer in INTERIOR_ZOOM_LAYERS else 1.0
        result[asset_id] = (round(float(w) * factor, 2), round(float(h) * factor, 2))
    return result


def _promote_layer_dir(
    layer_dir: Path,
    display_sizes: dict[str, tuple[float, float]],
    timestamp: str,
) -> int:
    meta_path = layer_dir / "assets_meta.json"
    if not meta_path.is_file():
        return 0
    meta = json.loads(meta_path.read_text(encoding="utf-8"))
    if not isinstance(meta, dict) or not isinstance(meta.get("assets"), list):
        return 0

    renamed_map: dict[str, str] = {}
    for qa_path in sorted(layer_dir.glob("*_QA.webp")):
        match = QA_FILE.fullmatch(qa_path.name)
        if not match:
            continue
        ok_path = layer_dir / f"{match.group('stem')}_OK.webp"
        if ok_path.exists():
            ok_path.unlink()
        qa_path.rename(ok_path)
        renamed_map[qa_path.name] = ok_path.name

    updated_assets: list[Any] = []
    seen_files: set[str] = set()
    # Iterate in reverse so newly renamed/appended entries win over stale duplicates.
    for raw in reversed(meta["assets"]):
        if not isinstance(raw, dict):
            updated_assets.append(raw)
            continue
        item = dict(raw)
        filename = str(item.get("file") or "")
        if filename in renamed_map:
            new_name = renamed_map[filename]
            new_path = layer_dir / new_name
            item["file"] = new_name
            item["status"] = "OK"
            item["approval"] = "approved"
            item["approved_at"] = timestamp
            if new_path.is_file():
                item["sha256"] = _sha(new_path)
            item.pop("supersedes_ok", None)
            filename = new_name
        if filename and filename in seen_files:
            continue
        if filename:
            seen_files.add(filename)
            file_path = layer_dir / filename
            if file_path.is_file():
                bounds = _measure_visible_bounds(file_path)
                if bounds is not None:
                    cw, ch, vw, vh = bounds
                    item["w"] = cw
                    item["h"] = ch
                    item["visible_width_px"] = vw
                    item["visible_height_px"] = vh
        integration = item.get("integration")
        if isinstance(integration, dict):
            asset_id = integration.get("id")
            if isinstance(asset_id, str) and asset_id in display_sizes:
                dw, dh = display_sizes[asset_id]
                item["display_width_px"] = dw
                item["display_height_px"] = dh
        updated_assets.append(item)

    updated_assets.reverse()
    meta["assets"] = updated_assets
    meta_path.write_text(json.dumps(meta, indent=2, ensure_ascii=False) + "\n", encoding="utf-8")
    return len(renamed_map)


def _ensure_pubspec_layers(pubspec: Path, scene_id: str, layers_with_ok: list[str]) -> list[str]:
    text = pubspec.read_text(encoding="utf-8")
    missing = []
    for layer in layers_with_ok:
        entry = f"game_assets/runtime/scenes/{scene_id}/{layer}/"
        if entry not in text:
            missing.append(f"    - {entry}")
    if not missing:
        return []
    anchor = "    - game_assets/runtime/scenes/\n"
    if anchor in text:
        text = text.replace(anchor, anchor + "\n".join(missing) + "\n", 1)
    else:
        raise RuntimeError("Could not find '    - game_assets/runtime/scenes/' anchor in pubspec.yaml")
    pubspec.write_text(text, encoding="utf-8")
    return missing


def promote_scene(
    root: str | Path = "game_assets",
    runtime: str | Path = "game_assets/runtime",
    pubspec: str | Path = "pubspec.yaml",
    scene_id: str = "S01_growshop",
    run_check: bool = False,
) -> dict[str, Any]:
    root = Path(root).resolve()
    runtime = Path(runtime).resolve()
    pubspec = Path(pubspec).resolve()
    scene_dir = root / "scenes" / scene_id
    if not scene_dir.is_dir():
        raise FileNotFoundError(f"Scene directory not found: {scene_dir}")

    timestamp = dt.datetime.now(dt.timezone.utc).replace(microsecond=0).isoformat()
    display_sizes = _load_display_sizes(scene_dir, scene_id)
    promoted = 0
    layers_with_ok: list[str] = []
    for layer in LAYERS:
        layer_dir = scene_dir / layer
        if not layer_dir.is_dir():
            continue
        promoted += _promote_layer_dir(layer_dir, display_sizes, timestamp)
        if any(layer_dir.glob("*_OK.webp")):
            layers_with_ok.append(layer)

    added_pubspec = _ensure_pubspec_layers(pubspec, scene_id, layers_with_ok)
    synced = sync_ok_to_runtime.sync(
        root=root,
        runtime=runtime,
        pubspec=pubspec,
        run_check=run_check,
        strict=True,
        scene_ids=[scene_id],
    )
    return {
        "scene_id": scene_id,
        "promoted_qa_frames": promoted,
        "display_sizes_loaded": len(display_sizes),
        "pubspec_entries_added": len(added_pubspec),
        "synced_runtime_assets": synced,
    }


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--root", default="game_assets")
    parser.add_argument("--runtime", default="game_assets/runtime")
    parser.add_argument("--pubspec", default="pubspec.yaml")
    parser.add_argument("--scene-id", required=True)
    args = parser.parse_args()
    summary = promote_scene(args.root, args.runtime, args.pubspec, args.scene_id)
    print(json.dumps(summary, ensure_ascii=False))
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
