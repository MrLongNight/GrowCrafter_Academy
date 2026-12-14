#!/usr/bin/env python3
"""Validate the repository's asset import state before image processing."""
from __future__ import annotations

import argparse
import json
import re
from pathlib import Path, PurePosixPath
from typing import Any

SOURCE_EXTENSIONS = {".png", ".jpg", ".jpeg", ".webp", ".wav", ".mp3", ".ogg", ".m4a", ".flac"}
SOURCE_NAME = re.compile(
    r"^(?P<name>[a-z0-9][a-z0-9_]*)__"
    r"(?P<mode>full|fulltrans|crop|trans|grid[1-9]\d*x[1-9]\d*|loop[1-9]\d*x[1-9]\d*)__"
    r"(?P<size>raw|xs|s|m|l|xl)_NEW\.(?:png|jpe?g|webp)$", re.I
)


def _safe_target(value: Any, root: Path) -> Path:
    if not isinstance(value, str) or not value:
        raise ValueError(f"invalid target path: {value!r}")
    normalized = value.replace("\\", "/")
    path = PurePosixPath(normalized)
    if path.is_absolute() or any(part in {"", ".", ".."} for part in path.parts):
        raise ValueError(f"unsafe target path: {value}")
    if not path.parts or path.parts[0] != root.name:
        raise ValueError(f"target must start with {root.name}/: {value}")
    target = root.parent.joinpath(*path.parts)
    try:
        target.resolve().relative_to(root.resolve())
    except ValueError as exc:
        raise ValueError(f"target escapes asset root through a symlink: {value}") from exc
    return target


def _json_file(path: Path, errors: list[str]) -> dict[str, Any]:
    try:
        value = json.loads(path.read_text(encoding="utf-8"))
        if not isinstance(value, dict):
            raise ValueError("root must be a JSON object")
        return value
    except (OSError, UnicodeError, json.JSONDecodeError, ValueError) as exc:
        errors.append(f"{path}: {type(exc).__name__}: {exc}")
        return {}


def validate_pipeline_state(root: str | Path = "game_assets") -> dict[str, Any]:
    root = Path(root).resolve()
    errors: list[str] = []
    warnings: list[str] = []
    if not root.is_dir():
        return {"errors": [f"Asset root not found: {root}"], "warnings": [], "sources": [], "manifest_targets": []}

    sources = sorted(
        path for path in root.rglob("*")
        if path.is_file() and path.suffix.lower() in SOURCE_EXTENSIONS and path.stem.endswith("_NEW")
        and not any(part in {"_inbox_unmapped", "_transfer_logs", "style_anchors"} for part in path.relative_to(root).parts)
    )
    source_by_relative = {
        f"{root.name}/{path.relative_to(root).as_posix()}".casefold(): path
        for path in sources
    }
    source_by_name: dict[str, list[Path]] = {}
    for source in sources:
        source_by_name.setdefault(source.name.casefold(), []).append(source)

    inbox = root / "_inbox_unmapped"
    if inbox.is_dir():
        unmapped = sorted(path for path in inbox.rglob("*") if path.is_file() and path.name != "UNMAPPED_REPORT.md")
        if unmapped:
            errors.append("_inbox_unmapped is not empty: " + ", ".join(path.relative_to(root).as_posix() for path in unmapped))

    mapping_path = root / "transfer_mapping.json"
    mapping = _json_file(mapping_path, errors) if mapping_path.exists() else {"items": []}
    mapping_targets: set[str] = set()
    mapped_sources: set[str] = set()
    items = mapping.get("items", [])
    if not isinstance(items, list):
        errors.append(f"{mapping_path}: items must be an array")
        items = []
    for index, item in enumerate(items):
        if not isinstance(item, dict):
            errors.append(f"{mapping_path}: item {index} is not an object")
            continue
        source_name = item.get("source_filename")
        target_value = item.get("repo_target_path") or item.get("target_path") or item.get("repo_path") or item.get("path")
        try:
            target_path = _safe_target(target_value, root)
        except ValueError as exc:
            errors.append(f"{mapping_path}: item {index}: {exc}")
            continue
        target_key = target_path.relative_to(root.parent).as_posix()
        mapping_targets.add(target_key)
        if not target_path.is_file():
            errors.append(f"Mapping target does not exist: {target_key}")
        if isinstance(source_name, str):
            source_token = source_name.replace("\\", "/").strip("/")
            basename = Path(source_token).name.casefold()
            matching_sources = source_by_name.get(basename, [])
            if len(matching_sources) > 1:
                errors.append(
                    f"Ambiguous mapping source_filename {source_name!r}: "
                    + ", ".join(path.relative_to(root).as_posix() for path in matching_sources)
                )
            elif len(matching_sources) == 1:
                mapped_sources.add(
                    f"{root.name}/{matching_sources[0].relative_to(root).as_posix()}".casefold()
                )
            elif "/" in source_token:
                normalized_source = source_token.casefold()
                if not normalized_source.startswith(f"{root.name.casefold()}/"):
                    normalized_source = f"{root.name.casefold()}/{normalized_source}"
                if normalized_source in source_by_relative:
                    mapped_sources.add(normalized_source)
        if target_path.is_file() and target_path.suffix.lower() in SOURCE_EXTENSIONS and target_path.stem.endswith("_NEW"):
            mapped_sources.add(target_key.casefold())

    manifest_targets: set[str] = set()
    for index_path in sorted(root.glob("scenes/*/ASSET_IMPORT_INDEX.json")):
        data = _json_file(index_path, errors)
        entries = data.get("assets", [])
        if not isinstance(entries, list):
            errors.append(f"{index_path}: assets must be an array")
            continue
        for item in entries:
            if not isinstance(item, dict):
                continue
            target_value = item.get("target_path") or item.get("repo_target_path") or item.get("repo_path")
            if not target_value:
                continue
            try:
                target_path = _safe_target(target_value, root)
            except ValueError as exc:
                errors.append(f"{index_path}: {exc}")
                continue
            key = target_path.relative_to(root.parent).as_posix()
            manifest_targets.add(key)
            if not target_path.is_file():
                warnings.append(f"Manifest target has no local source yet: {key}")

    queue_path = root / "import_queue.json"
    if queue_path.is_file():
        queue = _json_file(queue_path, errors)
        queue_items = queue.get("items", [])
        if isinstance(queue_items, list):
            for item in queue_items:
                if isinstance(item, dict) and isinstance(item.get("target_path"), str):
                    try:
                        queue_target = _safe_target(item["target_path"], root)
                        if queue_target.is_file():
                            mapped_sources.add(queue_target.relative_to(root.parent).as_posix().casefold())
                    except ValueError as exc:
                        errors.append(f"{queue_path}: {exc}")

    manifest_stem_keys = {
        PurePosixPath(target).with_suffix("").as_posix().casefold()
        for target in manifest_targets
    }
    source_stem_keys = {
        f"{root.name}/{source.relative_to(root).with_suffix('').as_posix()}".casefold()
        for source in sources
    }
    for source in sources:
        rel_key = f"{root.name}/{source.relative_to(root).as_posix()}"
        stem_key = f"{root.name}/{source.relative_to(root).with_suffix('').as_posix()}".casefold()
        if rel_key.casefold() not in mapped_sources and stem_key not in manifest_stem_keys:
            errors.append(f"*_NEW source has no mapping or manifest entry: {rel_key}")

    for target in sorted(manifest_targets):
        stem_key = PurePosixPath(target).with_suffix("").as_posix().casefold()
        if stem_key not in source_stem_keys:
            warnings.append(f"Manifest target is waiting for its *_NEW source: {target}")

    specs: dict[tuple[str, str], tuple[str, str]] = {}
    for source in sources:
        match = SOURCE_NAME.fullmatch(source.name)
        if not match:
            continue
        key = (source.parent.as_posix().casefold(), match.group("name").casefold())
        spec = (match.group("mode").casefold(), match.group("size").casefold())
        previous = specs.get(key)
        if previous and previous != spec:
            errors.append(
                f"Conflicting source specifications for {match.group('name')}: "
                f"{previous} vs {spec} ({source.parent})"
            )
        else:
            specs[key] = spec

    return {
        "errors": list(dict.fromkeys(errors)),
        "warnings": list(dict.fromkeys(warnings)),
        "sources": [path.relative_to(root).as_posix() for path in sources],
        "manifest_targets": sorted(manifest_targets),
        "mapping_targets": sorted(mapping_targets),
    }


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--root", default="game_assets")
    parser.add_argument("--report", default="build/import_report.json")
    args = parser.parse_args()
    report_path = Path(args.report)
    report_path.parent.mkdir(parents=True, exist_ok=True)
    existing = {}
    if report_path.is_file():
        try:
            existing = json.loads(report_path.read_text(encoding="utf-8"))
            if not isinstance(existing, dict):
                existing = {}
        except (OSError, UnicodeError, json.JSONDecodeError):
            existing = {}
    state = validate_pipeline_state(args.root)
    sync_error_path = report_path.parent / "sync_error.json"
    if sync_error_path.is_file():
        try:
            sync_error_data = json.loads(sync_error_path.read_text(encoding="utf-8"))
            sync_errors = sync_error_data.get("errors", []) if isinstance(sync_error_data, dict) else []
            if not isinstance(sync_errors, list):
                sync_errors = [f"Invalid Drive sync error report: {sync_errors!r}"]
            state["errors"].extend(str(error) for error in sync_errors)
        except (OSError, UnicodeError, json.JSONDecodeError) as exc:
            state["errors"].append(f"{sync_error_path}: {type(exc).__name__}: {exc}")
    report = dict(existing)
    report["pipeline_state"] = {
        "errors": state["errors"],
        "warnings": state["warnings"],
        "sources": state["sources"],
        "manifest_targets": state["manifest_targets"],
        "mapping_targets": state["mapping_targets"],
    }
    previous_errors = existing.get("errors", [])
    previous_warnings = existing.get("warnings", [])
    if not isinstance(previous_errors, list):
        previous_errors = [f"Invalid import report errors field: {previous_errors!r}"]
    if not isinstance(previous_warnings, list):
        previous_warnings = [f"Invalid import report warnings field: {previous_warnings!r}"]
    report["errors"] = list(dict.fromkeys(previous_errors + state["errors"]))
    report["warnings"] = list(dict.fromkeys(previous_warnings + state["warnings"]))
    report_path.write_text(json.dumps(report, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
    for warning in state["warnings"]:
        print(f"::warning::{warning}")
    for error in state["errors"]:
        print(f"::error::{error}")
    print(f"Pipeline validation: {len(report['sources'])} source(s), {len(report['warnings'])} warning(s), {len(report['errors'])} error(s)")
    return 1 if report["errors"] else 0


if __name__ == "__main__":
    raise SystemExit(main())
