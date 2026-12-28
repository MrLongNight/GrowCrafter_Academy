#!/usr/bin/env python3
"""Build a deterministic incremental render/metadata plan for game assets."""
from __future__ import annotations

import argparse
import datetime as dt
import hashlib
import json
from pathlib import Path
from typing import Any

from asset_selection import resolve_asset_selection
from process_game_assets import (
    EXTS,
    KEY_OUTER_TOLERANCE,
    EDGE_BLEED_RADIUS,
    _expected_output_stems,
    _scene_integration_metadata,
    parse_source_name,
)

PROCESSOR_VERSION = "2.12.0"
LEDGER_RELATIVE = Path("_state") / "processed_sources.json"


def _canonical_json(value: Any) -> bytes:
    return json.dumps(value, ensure_ascii=False, sort_keys=True, separators=(",", ":")).encode("utf-8")


def _hash(value: Any) -> str:
    return hashlib.sha256(_canonical_json(value)).hexdigest()


def _sha(path: Path) -> str:
    digest = hashlib.sha256()
    with path.open("rb") as handle:
        for chunk in iter(lambda: handle.read(1024 * 1024), b""):
            digest.update(chunk)
    return digest.hexdigest()


def _load_ledger(root: Path) -> dict[str, Any]:
    path = root / LEDGER_RELATIVE
    if not path.is_file():
        return {"schema_version": 1, "sources": {}}
    try:
        value = json.loads(path.read_text(encoding="utf-8"))
    except (OSError, UnicodeError, json.JSONDecodeError) as exc:
        raise ValueError(f"Cannot read processing ledger {path}: {exc}") from exc
    if not isinstance(value, dict) or not isinstance(value.get("sources", {}), dict):
        raise ValueError(f"Invalid processing ledger structure: {path}")
    value.setdefault("schema_version", 1)
    value.setdefault("sources", {})
    return value


def _record_layout(integration: dict[str, Any] | None) -> str:
    if not isinstance(integration, dict):
        return "single_sequence"
    layout = integration.get("layout")
    if layout:
        return str(layout)
    resolved = integration.get("integration_resolved")
    if isinstance(resolved, dict) and resolved.get("layout"):
        return str(resolved["layout"])
    return "single_sequence"


def _is_skip_background(background: Any) -> bool:
    if not isinstance(background, str):
        return False
    lowered = background.strip().casefold()
    return lowered in {"black", "opaque"} or lowered.startswith(("black_", "opaque_"))


def _render_parameters(
    info: dict[str, Any],
    integration: dict[str, Any] | None,
    *,
    keying_pipeline: str = "legacy",
) -> dict[str, Any]:
    resolved = integration.get("integration_resolved", {}) if isinstance(integration, dict) else {}
    if not isinstance(resolved, dict):
        resolved = {}
    background = (integration or {}).get("background")
    if background is None:
        background = resolved.get("background")
    tolerance = (integration or {}).get("key_tolerance")
    if tolerance is None:
        tolerance = resolved.get("key_tolerance", 12)
    keep_regions = (integration or {}).get("keep_magenta_regions")
    if keep_regions is None:
        keep_regions = resolved.get("keep_magenta_regions", [])
    key_profile = (integration or {}).get("key_profile")
    if key_profile is None:
        key_profile = resolved.get("key_profile", "auto")
    return {
        "mode": info["mode"],
        "columns": info["cols"],
        "rows": info["rows"],
        "size_class": info["size"],
        "layout": _record_layout(integration),
        "gutter_aware_slicing": True,
        "key": {
            "pipeline": keying_pipeline,
            "profile": key_profile or "auto",
            "background": background,
            "tolerance": tolerance,
            "keep_magenta_regions": keep_regions,
            "outer_tolerance": KEY_OUTER_TOLERANCE,
            "edge_bleed_radius": EDGE_BLEED_RADIUS,
            "matte_algorithm": "chroma_excess_projection_v2+despill+rgb_edge_bleed",
        },
        "require_transparency": info["mode"] != "full" and not _is_skip_background(background),
        "processor_contract": "image-render-v2.12",
        "grid_normalization": "shared_sheet_scale_no_upscale_manifest_anchor_v4",
        "declared_animation_group_normalization": "shared_cell_crop_scale_no_upscale_manifest_anchor_v3",
        "visible_geometry_metadata": "alpha_bbox_threshold_16_v1",
    }


def _integration_parameters(integration: dict[str, Any] | None) -> dict[str, Any]:
    if not isinstance(integration, dict):
        return {}
    # Hash every runtime-facing directive, including unknown extension fields.
    # Exclude only import bookkeeping that does not alter runtime behaviour.
    bookkeeping = {"target_path", "source_manifest", "batch", "first_seen", "last_seen"}
    return {
        key: value for key, value in integration.items()
        if key not in bookkeeping
    }


def _full_parameters(render_params: dict[str, Any], integration_params: dict[str, Any]) -> dict[str, Any]:
    return {"render": render_params, "integration": integration_params}


def _output_state(root: Path, folder: Path, stems: tuple[str, ...]) -> tuple[list[str], list[str], list[str]]:
    expected_stems: list[str] = []
    missing: list[str] = []
    failed: list[str] = []
    for stem in stems:
        expected_stems.append((folder.relative_to(root) / stem).as_posix())
        siblings = {
            status: folder / f"{stem}_{status}.webp"
            for status in ("QA", "OK", "FAIL")
        }
        present = [status for status, path in siblings.items() if path.is_file()]
        if not present:
            missing.append(stem)
        elif "FAIL" in present and "OK" not in present:
            failed.append(stem)
    return expected_stems, missing, failed


def build_plan(
    root: str | Path = "game_assets",
    only: list[str] | None = None,
    force: bool = False,
    processor_version: str | None = None,
    keying_pipeline: str = "legacy",
) -> dict[str, Any]:
    """Classify every selected *_NEW source as render, metadata_only or skip."""
    root = Path(root).resolve()
    if not root.is_dir():
        raise FileNotFoundError(f"Asset root not found: {root}")
    if force and not only:
        raise ValueError("Forced reprocessing requires an explicit asset selector; global --force is disabled.")
    version = processor_version or PROCESSOR_VERSION
    ledger = _load_ledger(root)
    previous = ledger["sources"]

    candidates = sorted(
        path for path in root.rglob("*")
        if path.is_file()
        and path.suffix.lower() in EXTS
        and path.stem.endswith("_NEW")
        and not any(part in {"_inbox_unmapped", "_transfer_logs", "style_anchors", "_state"}
                    for part in path.relative_to(root).parts)
    )
    selected = resolve_asset_selection(only or [], candidates, root) if only else candidates

    plan: dict[str, Any] = {
        "schema_version": 1,
        "processor_version": version,
        "keying_pipeline": keying_pipeline,
        "root": root.name,
        "render": [],
        "metadata_only": [],
        "skip": [],
        "errors": [],
    }
    for source in selected:
        relative = source.relative_to(root).as_posix()
        try:
            info = parse_source_name(source)
            source_hash = _sha(source)
            integration = _scene_integration_metadata(source, root)
            render_params = _render_parameters(info, integration, keying_pipeline=keying_pipeline)
            integration_params = _integration_parameters(integration)
            render_hash = _hash(render_params)
            integration_hash = _hash(integration_params)
            params_hash = _hash(_full_parameters(render_params, integration_params))
            stems = _expected_output_stems(source.parent, info, source, root)
            outputs, missing, failed = _output_state(root, source.parent, stems)
            old = previous.get(relative, {})
            old = old if isinstance(old, dict) else {}

            reason = None
            if force:
                reason = "forced"
            elif not old:
                reason = "new_source"
            elif old.get("sha256") != source_hash:
                reason = "source_changed"
            elif old.get("processor_version") != version:
                reason = "processor_version_changed"
            elif old.get("render_params_hash") != render_hash:
                reason = "render_parameters_changed"
            elif missing:
                reason = "outputs_missing"
            elif failed:
                reason = "failed_output"
            elif old.get("params_hash") != params_hash or old.get("integration_hash") != integration_hash:
                reason = "integration_changed"

            item = {
                "source": relative,
                "sha256": source_hash,
                "processor_version": version,
                "params_hash": params_hash,
                "render_params_hash": render_hash,
                "integration_hash": integration_hash,
                "outputs": outputs,
                "layout": _record_layout(integration),
                "missing_outputs": missing,
                "failed_outputs": failed,
                "stale_ok": bool(reason and any(
                    (source.parent / f"{stem}_OK.webp").is_file() for stem in stems
                )),
                "reason": reason or "unchanged",
            }
            if reason == "integration_changed":
                item["reason"] = "integration_changed: runtime metadata only"
                plan["metadata_only"].append(item)
            elif reason:
                plan["render"].append(item)
            else:
                plan["skip"].append(item)
        except Exception as exc:
            plan["errors"].append({
                "source": relative,
                "error": f"{type(exc).__name__}: {exc}",
            })

    plan["counts"] = {
        "render": len(plan["render"]),
        "metadata_only": len(plan["metadata_only"]),
        "skip": len(plan["skip"]),
        "errors": len(plan["errors"]),
    }
    return plan


def write_plan(plan: dict[str, Any], path: str | Path = "build/plan.json") -> Path:
    destination = Path(path)
    destination.parent.mkdir(parents=True, exist_ok=True)
    destination.write_text(json.dumps(plan, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
    return destination


def update_ledger(
    root: str | Path,
    plan: dict[str, Any],
    succeeded_sources: set[str] | list[str],
    processed_at: str | None = None,
) -> dict[str, Any]:
    """Persist only successful render/metadata updates; failed and skipped items stay untouched."""
    root = Path(root).resolve()
    ledger = _load_ledger(root)
    ledger["schema_version"] = 1
    ledger.setdefault("sources", {})
    succeeded = set(succeeded_sources)
    timestamp = processed_at or dt.datetime.now(dt.timezone.utc).replace(microsecond=0).isoformat()
    items = {
        item["source"]: item
        for key in ("render", "metadata_only")
        for item in plan.get(key, [])
        if isinstance(item, dict) and item.get("source") in succeeded
    }
    for source, item in items.items():
        ledger["sources"][source] = {
            "sha256": item["sha256"],
            "processor_version": item["processor_version"],
            "params_hash": item["params_hash"],
            "render_params_hash": item["render_params_hash"],
            "integration_hash": item["integration_hash"],
            "outputs": item.get("outputs", []),
            "processed_at": timestamp,
        }
    path = root / LEDGER_RELATIVE
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_text(json.dumps(ledger, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
    return ledger


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--root", default="game_assets")
    parser.add_argument("--only", action="append", default=[])
    parser.add_argument("--force", action="store_true")
    parser.add_argument("--processor-version", default=None)
    parser.add_argument("--keying-pipeline", choices=("legacy", "two-pass"), default="legacy")
    parser.add_argument("--output", default="build/plan.json")
    args = parser.parse_args()
    plan = build_plan(args.root, args.only, args.force, args.processor_version, args.keying_pipeline)
    path = write_plan(plan, args.output)
    for error in plan["errors"]:
        print(f"::error::{error['source']}: {error['error']}")
    print(
        f"Asset plan: render={plan['counts']['render']}, "
        f"metadata_only={plan['counts']['metadata_only']}, "
        f"skip={plan['counts']['skip']}, errors={plan['counts']['errors']} ({path})"
    )
    return 1 if plan["errors"] else 0


if __name__ == "__main__":
    raise SystemExit(main())
