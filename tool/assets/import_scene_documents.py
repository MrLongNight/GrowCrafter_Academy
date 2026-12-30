#!/usr/bin/env python3
"""Import, compile, validate and archive per-scene JSON/Markdown transfer document pairs."""
from __future__ import annotations

import argparse
import datetime as dt
import json
import re
import shutil
from pathlib import Path, PurePosixPath
from typing import Any

from scene_spec import compile_scene_spec
from scene_registry import validate_scene_id
from s01_pipeline_gates import validate_l3_references, validate_manifest_counts
from scene_action import l2_dynamic_overlap_warnings


def _safe_scene(value: Any) -> str:
    return validate_scene_id(value)


def _safe_batch(value: Any, fallback: str) -> str:
    candidate = str(value or fallback)
    if not re.fullmatch(r"[A-Za-z0-9][A-Za-z0-9._-]*", candidate):
        raise ValueError(f"Invalid batch identifier: {candidate!r}")
    return candidate


def _markdown_sequence_layouts(data: dict[str, Any], guide: str) -> dict[str, str]:
    """Read explicit frame-count notation from the paired asset table, keyed by target filename."""
    layouts: dict[str, set[str]] = {}
    for line in guide.splitlines():
        if not line.lstrip().startswith("|"):
            continue
        cells = [cell.strip().strip("`") for cell in line.strip().strip("|").split("|")]
        if len(cells) < 4:
            continue
        target_cell, frame_cell = cells[2], cells[3]
        if not re.search(r"__loop\d+x\d+__", target_cell, re.IGNORECASE):
            continue
        filename = PurePosixPath(target_cell.replace("\\", "/")).name.casefold()
        grid_match = re.search(
            r"\(\s*(\d+)\s*[x×]\s*(\d+)\s*f\s*\)",
            frame_cell,
            re.IGNORECASE,
        )
        layout = None
        if grid_match:
            sequence_count, frames_per_sequence = map(int, grid_match.groups())
            mode_match = re.search(r"__loop(\d+)x(\d+)__", filename, re.IGNORECASE)
            if mode_match:
                columns, rows = map(int, mode_match.groups())
                if sequence_count == 1 and frames_per_sequence == columns * rows:
                    layout = "single_sequence"
                elif sequence_count == rows and frames_per_sequence == columns:
                    layout = "row_groups"
        if layout is None:
            total_match = re.search(r"\(\s*(\d+)\s*f\s*\)", frame_cell, re.IGNORECASE)
            mode_match = re.search(r"__loop(\d+)x(\d+)__", filename, re.IGNORECASE)
            if total_match and mode_match:
                columns, rows = map(int, mode_match.groups())
                if int(total_match.group(1)) == columns * rows:
                    layout = "single_sequence"
        if layout:
            layouts.setdefault(filename, set()).add(layout)
    return {
        filename: next(iter(candidates))
        for filename, candidates in layouts.items()
        if len(candidates) == 1
    }


def _infer_explicit_sequence_layouts(
    data: dict[str, Any], guide: str = ""
) -> list[tuple[str, str]]:
    """Infer missing loop layouts from explicit manifest structure or its paired Markdown frame table."""
    inferred: list[tuple[str, str]] = []
    markdown_layouts = _markdown_sequence_layouts(data, guide) if guide else {}
    entries = data.get("assets")
    if not isinstance(entries, list):
        return inferred
    for index, asset in enumerate(entries):
        if not isinstance(asset, dict):
            continue
        mode = str(asset.get("mode") or "").casefold()
        if not mode.startswith("loop"):
            continue
        mode_match = re.fullmatch(r"loop(\d+)x(\d+)", mode)
        cols = asset.get("columns")
        if not isinstance(cols, int) or isinstance(cols, bool):
            cols = int(mode_match.group(1)) if mode_match else None
        rows = asset.get("rows")
        if not isinstance(rows, int) or isinstance(rows, bool):
            rows = int(mode_match.group(2)) if mode_match else None
        if not isinstance(rows, int) or rows <= 1:
            continue
        if asset.get("layout") is not None:
            continue
        if asset.get("sequence_layout") is not None:
            asset["layout"] = asset["sequence_layout"]
            continue
        layout: str | None = None
        details = asset.get("cells_or_frames")
        if isinstance(details, dict):
            row_descriptions = details.get("rows")
            frame_descriptions = details.get("frames")
            if isinstance(row_descriptions, list) and len(row_descriptions) == rows:
                layout = "row_groups"
            elif isinstance(frame_descriptions, list) and (
                len(frame_descriptions) == rows or len(frame_descriptions) == 1
            ):
                layout = "single_sequence"
        if layout is None and isinstance(asset.get("grid_or_frames"), str):
            grid_text = asset["grid_or_frames"]
            grid_match = re.search(
                r"\(\s*(\d+)\s+(?:loops?|sequences?)\b",
                grid_text,
                re.IGNORECASE,
            )
            if grid_match:
                sequence_count = int(grid_match.group(1))
                if sequence_count == 1:
                    layout = "single_sequence"
                elif sequence_count == rows:
                    layout = "row_groups"
            if layout is None:
                mult_match = re.search(
                    r"\(\s*(\d+)\s*[x×]\s*(\d+)\s*-?\s*frames?\s+(?:loops?|sequences?)\b",
                    grid_text,
                    re.IGNORECASE,
                )
                if mult_match:
                    sequence_count = int(mult_match.group(1))
                    frames_per_seq = int(mult_match.group(2))
                    if sequence_count == 1 and (cols is None or frames_per_seq == cols * rows):
                        layout = "single_sequence"
                    elif sequence_count == rows and (cols is None or frames_per_seq == cols):
                        layout = "row_groups"
            if layout is None and isinstance(cols, int) and cols > 0:
                total_match = re.search(
                    r"\(\s*(\d+)\s+frames?\b",
                    grid_text,
                    re.IGNORECASE,
                )
                if total_match and int(total_match.group(1)) == cols * rows:
                    layout = "single_sequence"
        if layout is None:
            target = asset.get("repo_target_path") or asset.get("repo_path") or asset.get("target_path")
            if isinstance(target, str):
                layout = markdown_layouts.get(PurePosixPath(target.replace("\\", "/")).name.casefold())
        if layout is None:
            continue
        asset["layout"] = layout
        inferred.append((str(asset.get("id") or index), layout))
    return inferred

def _target(item: dict[str, Any], scene: str) -> str:
    value = item.get("repo_target_path") or item.get("repo_path") or item.get("target_path")
    if not isinstance(value, str) or not value:
        raise ValueError(
            f"Scene {scene}: asset entry has no repo target path: {item.get('id', item.get('index', '?'))}"
        )
    normalized = value.replace("\\", "/")
    path = PurePosixPath(normalized)
    if path.is_absolute() or any(part in {"", ".", ".."} for part in path.parts):
        raise ValueError(f"Unsafe asset target path: {value}")
    if len(path.parts) < 4 or path.parts[:2] != ("game_assets", "scenes") or path.parts[2] != scene:
        raise ValueError(f"Asset target must remain inside game_assets/scenes/{scene}/: {value}")
    return path.as_posix()


def _record_key(record: dict[str, Any]) -> str:
    value = record.get("target_path") or record.get("target") or record.get("repo_target_path") or record.get("repo_path")
    if not isinstance(value, str):
        raise ValueError(f"Indexed scene record has no target path: {record.get('id', '?')}")
    path = PurePosixPath(value.replace("\\", "/"))
    return path.with_suffix("").as_posix().casefold()


def _load_optional_json(path: Path, default: Any) -> Any:
    if not path.is_file():
        return default
    try:
        return json.loads(path.read_text(encoding="utf-8"))
    except (OSError, UnicodeError, json.JSONDecodeError) as exc:
        raise ValueError(f"Cannot read {path}: {exc}") from exc


def _write_report(path: Path, report: dict[str, Any]) -> None:
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_text(json.dumps(report, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")


def _apply_replacement_links(records: list[dict[str, Any]]) -> list[dict[str, str]]:
    """Resolve explicit replaces_N references against prior indexed manifest records."""
    unresolved: list[dict[str, str]] = []
    for current in records:
        reference = current.get("replaces_or_extends")
        match = re.fullmatch(r"replaces_(\d+)", str(reference or ""))
        current["replacement_reference"] = str(reference)
        if not match:
            continue
        source_index = int(match.group(1))
        candidates = [
            previous for previous in records
            if previous is not current
            and any(previous.get(key) == source_index for key in ("index", "source_index", "original_index"))
        ]
        if len(candidates) != 1:
            unresolved.append({
                "asset": str(current.get("id") or current.get("target_path") or "?"),
                "reference": str(reference),
            })
            continue
        previous = candidates[0]
        replacement_id = current.get("id") or current.get("target_path")
        previous_id = previous.get("id") or previous.get("target_path")
        if previous.get("superseded_by") not in (None, replacement_id):
            unresolved.append({
                "asset": str(current.get("id") or current.get("target_path") or "?"),
                "reference": str(reference),
            })
            continue
        previous["superseded_by"] = replacement_id
        current["supersedes"] = previous_id
    return unresolved


def _mapping_audit(
    scene: str,
    manifest_assets: list[dict[str, Any]],
    mapping: dict[str, Any],
    root: Path | None = None,
) -> tuple[list[dict[str, str]], list[dict[str, str]]]:
    """Report manifest targets without transfer mappings and scene mappings without manifests."""
    entries = mapping.get("items", []) if isinstance(mapping, dict) else []
    if not isinstance(entries, list):
        return [], []
    manifest_targets: dict[str, dict[str, Any]] = {}
    for asset in manifest_assets:
        target = asset.get("repo_target_path") or asset.get("repo_path") or asset.get("target_path")
        if isinstance(target, str):
            stem = PurePosixPath(target.replace("\\", "/")).with_suffix("").as_posix().casefold()
            manifest_targets[stem] = asset

    mapped_targets: dict[str, dict[str, Any]] = {}
    for entry in entries:
        if not isinstance(entry, dict):
            continue
        target = entry.get("repo_target_path") or entry.get("target_path") or entry.get("repo_path")
        if not isinstance(target, str):
            continue
        normalized = PurePosixPath(target.replace("\\", "/"))
        if len(normalized.parts) < 3 or normalized.parts[:3] != ("game_assets", "scenes", scene):
            continue
        mapped_targets[normalized.with_suffix("").as_posix().casefold()] = entry

    unused = [
        {
            "scene": scene,
            "asset": str(asset.get("id") or stem),
            "target": str(asset.get("repo_target_path") or asset.get("repo_path") or asset.get("target_path")),
        }
        for stem, asset in manifest_targets.items() if stem not in mapped_targets
    ]
    orphaned = []
    for stem, entry in mapped_targets.items():
        if stem in manifest_targets:
            continue
        target = str(entry.get("repo_target_path") or entry.get("target_path") or entry.get("repo_path"))
        if root is not None:
            parts = PurePosixPath(target.replace("\\", "/")).parts
            if len(parts) >= 4 and parts[:3] == ("game_assets", "scenes", scene):
                existing_target = root.joinpath(*parts[1:])
                if existing_target.is_file():
                    # Existing scene assets outside a correction-only manifest are baseline,
                    # not orphaned downloads.
                    continue
        orphaned.append({
            "scene": scene,
            "source": str(entry.get("source_filename") or "?"),
            "target": target,
        })
    return unused, orphaned



def import_scene_documents(
    source_dir: str | Path,
    root: str | Path,
    mapping_path: str | Path | None = None,
    waivers_path: str | Path | None = None,
    report_path: str | Path | None = "build/import_report.json",
    scene_id: str | None = None,
) -> dict[str, Any]:
    source_dir, root = Path(source_dir), Path(root)
    requested_scene = _safe_scene(scene_id) if scene_id else None
    manifests = sorted(
        path for path in source_dir.rglob("*.json")
        if "manifest" in path.name.casefold() and path.is_file()
        and (requested_scene is None or path.name == f"{requested_scene}_manifest.json")
    )
    if requested_scene and len(manifests) != 1:
        raise ValueError(
            f"Scene {requested_scene}: expected exactly one {requested_scene}_manifest.json in {source_dir}, found {len(manifests)}"
        )
    if not manifests:
        print(f"No scene manifests found in {source_dir}; existing scene indexes were left unchanged.")
        empty_report = {
            "schema_version": 1,
            "scenes": [],
            "errors": [],
            "warnings": [],
            "conflicts": [],
            "unused_manifest_entries": [],
            "orphan_sources": [],
            "unresolved_replacements": [],
            "asset_entries": 0,
        }
        if report_path:
            _write_report(Path(report_path), empty_report)
        return {"scenes": [], "scene_count": 0, "asset_entries": 0}

    mapping_file = Path(mapping_path) if mapping_path else root / "transfer_mapping.json"
    waiver_file = Path(waivers_path) if waivers_path else root / "import_waivers.json"
    mapping_available = mapping_file.is_file()
    mapping = _load_optional_json(mapping_file, {"items": []})
    waivers = _load_optional_json(waiver_file, {"waivers": []})
    if not isinstance(mapping, dict):
        raise ValueError(f"{mapping_file}: root must be an object")
    if not isinstance(waivers, (dict, list)):
        raise ValueError(f"{waiver_file}: root must be an object or array")

    imported: list[dict[str, Any]] = []
    errors: list[str] = []
    warnings: list[str] = []
    conflicts: list[dict[str, Any]] = []
    prepared: list[dict[str, Any]] = []
    unused_manifest_entries: list[dict[str, str]] = []
    orphan_sources: list[dict[str, str]] = []
    unresolved_replacements: list[dict[str, str]] = []
    seen_scenes: set[str] = set()

    for manifest_path in manifests:
        try:
            raw_bytes = manifest_path.read_bytes()
            data = json.loads(raw_bytes.decode("utf-8-sig"))
            if not isinstance(data, dict):
                raise ValueError("Manifest root must be a JSON object")
            scene = _safe_scene(data.get("scene_id"))
            if requested_scene and scene != requested_scene:
                raise ValueError(f"Requested scene {requested_scene}, but manifest declares {scene}")
            data["scene_id"] = scene
            data.pop("scene", None)
            if scene in seen_scenes:
                raise ValueError(f"Multiple manifests found for scene {scene}")
            seen_scenes.add(scene)

            entries = data.get("assets")
            if not isinstance(entries, list) or not entries:
                raise ValueError(f"Scene {scene}: manifest must contain a non-empty assets array")
            if any(not isinstance(item, dict) for item in entries):
                raise ValueError(f"Scene {scene}: every assets entry must be an object")

            validate_manifest_counts(data, entries)
            validate_l3_references(data, entries)

            targets = [_target(item, scene) for item in entries]
            target_keys = [PurePosixPath(target).with_suffix("").as_posix().casefold() for target in targets]
            if len(set(target_keys)) != len(target_keys):
                raise ValueError(f"Scene {scene}: duplicate normalized asset target stems")

            candidates = [
                path for path in source_dir.rglob("*.md")
                if path.is_file() and (
                    path.name.casefold() == f"{scene}_summary.md".casefold()
                    if requested_scene else scene.casefold() in path.name.casefold()
                )
            ]
            if len(candidates) != 1:
                raise ValueError(
                    f"Scene {scene}: expected exactly one paired Markdown guide, found {len(candidates)}"
                )
            guide_path = candidates[0]
            guide_bytes = guide_path.read_bytes()
            guide = guide_bytes.decode("utf-8-sig")
            if not guide.strip():
                raise ValueError(f"Scene {scene}: Markdown guide is empty")

            layout_candidates = sorted(
                path for path in source_dir.rglob(f"{scene}_layout.json") if path.is_file()
            )
            if len(layout_candidates) > 1:
                raise ValueError(
                    f"Scene {scene}: expected at most one {scene}_layout.json, found {len(layout_candidates)}"
                )
            layout_path = layout_candidates[0] if layout_candidates else None
            layout_bytes = layout_path.read_bytes() if layout_path else None
            if layout_path is not None:
                try:
                    layout_data = json.loads(layout_bytes.decode("utf-8-sig"))
                except (UnicodeError, json.JSONDecodeError) as exc:
                    raise ValueError(f"Scene {scene}: invalid layout JSON {layout_path.name}: {exc}") from exc
                if not isinstance(layout_data, dict):
                    raise ValueError(f"Scene {scene}: layout root must be a JSON object.")
                warnings.extend(l2_dynamic_overlap_warnings(layout_data, data))
                if layout_data.get("scene_id") != scene:
                    raise ValueError(
                        f"Scene {scene}: layout scene_id {layout_data.get('scene_id')!r} does not match."
                    )
                canvas = layout_data.get("canvas")
                if not isinstance(canvas, dict) or not all(
                    isinstance(canvas.get(key), int) and not isinstance(canvas.get(key), bool)
                    and canvas.get(key) > 0 for key in ("width", "height")
                ):
                    raise ValueError(f"Scene {scene}: layout canvas requires positive integer width and height.")
                reference_resolution = data.get("reference_resolution")
                if isinstance(reference_resolution, dict) and (
                    canvas.get("width") != reference_resolution.get("width")
                    or canvas.get("height") != reference_resolution.get("height")
                ):
                    raise ValueError(
                        f"Scene {scene}: layout canvas differs from manifest reference_resolution."
                    )
                manifest_scale = data.get("global_scale")
                if manifest_scale is not None and layout_data.get("global_scale") != manifest_scale:
                    raise ValueError(
                        f"Scene {scene}: layout global_scale differs from manifest global_scale."
                    )

            inferred_layouts = _infer_explicit_sequence_layouts(data, guide)
            for asset_id, layout in inferred_layouts:
                warnings.append(
                    f"{scene}: inferred layout={layout!r} for {asset_id} "
                    "from explicit manifest or paired Markdown frame-table structure."
                )

            if inferred_layouts:
                raw_bytes = (json.dumps(data, ensure_ascii=False, indent=2) + "\n").encode("utf-8")
            compile_data = {**data, "scene": scene}
            compiled = compile_scene_spec(
                compile_data, guide, mapping=mapping, waivers=waivers,
                source_manifest=manifest_path.name,
            )
            if mapping_available:
                unused, orphaned = _mapping_audit(scene, entries, mapping, root)
                unused_manifest_entries.extend(unused)
                orphan_sources.extend(orphaned)
            if compiled["errors"]:
                errors.extend(f"{scene}: {error}" for error in compiled["errors"])
            warnings.extend(f"{scene}: {warning}" for warning in compiled["warnings"])
            conflicts.extend(compiled["conflicts"])

            explicit_batch = data.get("batch_name") or data.get("batch")
            batch = _safe_batch(
                explicit_batch,
                manifest_path.stem.removesuffix("_manifest"),
            )
            scene_dir = root / "scenes" / scene
            archive_dir = scene_dir / "_batches" / batch
            archive_payloads = [
                ("ASSET_MANIFEST.json", raw_bytes),
                ("INTEGRATION_GUIDE.md", guide_bytes),
            ]
            if layout_path is not None and layout_bytes is not None:
                archive_payloads.append((layout_path.name, layout_bytes))
            collision = any(
                (archive_dir / archived_name).exists()
                and (archive_dir / archived_name).read_bytes() != payload
                for archived_name, payload in archive_payloads
            )
            if collision:
                if explicit_batch:
                    raise ValueError(
                        f"Batch archive collision: {archive_dir} already contains different source bytes."
                    )
                import hashlib
                revision = hashlib.sha256(raw_bytes + b"\0" + guide_bytes).hexdigest()[:8]
                batch = f"{batch}_{revision}"
                archive_dir = scene_dir / "_batches" / batch
            prepared.append({
                "scene": scene,
                "manifest_path": manifest_path,
                "guide_path": guide_path,
                "layout_path": layout_path,
                "manifest_bytes": raw_bytes,
                "guide_bytes": guide_bytes,
                "layout_bytes": layout_bytes,
                "data": data,
                "compiled": compiled,
                "batch": batch,
                "scene_dir": scene_dir,
                "archive_dir": archive_dir,
            })
        except Exception as exc:
            errors.append(f"{manifest_path}: {type(exc).__name__}: {exc}")

    report = {
        "schema_version": 1,
        "scenes": [item["scene"] for item in prepared],
        "errors": errors,
        "warnings": list(dict.fromkeys(warnings)),
        "conflicts": conflicts,
        "unused_manifest_entries": [],
        "orphan_sources": [],
    }
    if report_path:
        _write_report(Path(report_path), report)
    if errors:
        raise RuntimeError("Scene document import failed:\n" + "\n".join(errors))

    today = dt.date.today().isoformat()
    for item in prepared:
        scene = item["scene"]
        scene_dir = item["scene_dir"]
        archive_dir = item["archive_dir"]
        scene_dir.mkdir(parents=True, exist_ok=True)
        archive_dir.mkdir(parents=True, exist_ok=True)

        (archive_dir / "ASSET_MANIFEST.json").write_bytes(item["manifest_bytes"])
        (archive_dir / "INTEGRATION_GUIDE.md").write_bytes(item["guide_bytes"])
        (scene_dir / "ASSET_MANIFEST.json").write_bytes(item["manifest_bytes"])
        (scene_dir / "INTEGRATION_GUIDE.md").write_bytes(item["guide_bytes"])
        (scene_dir / f"{scene}_manifest.json").write_bytes(item["manifest_bytes"])
        (scene_dir / f"{scene}_summary.md").write_bytes(item["guide_bytes"])
        if item["layout_path"] is not None and item["layout_bytes"] is not None:
            (archive_dir / item["layout_path"].name).write_bytes(item["layout_bytes"])
            (scene_dir / item["layout_path"].name).write_bytes(item["layout_bytes"])

        index_path = scene_dir / "ASSET_IMPORT_INDEX.json"
        previous = _load_optional_json(index_path, {})
        if not isinstance(previous, dict):
            raise ValueError(f"{index_path}: root must be an object")
        previous_assets = previous.get("assets", [])
        if not isinstance(previous_assets, list):
            raise ValueError(f"{index_path}: assets must be an array")

        records: dict[str, dict[str, Any]] = {}
        order: list[str] = []
        for record in previous_assets:
            if not isinstance(record, dict):
                raise ValueError(f"{index_path}: existing asset record must be an object")
            key = _record_key(record)
            if key in records:
                raise ValueError(f"{index_path}: duplicate normalized target stem {key}")
            normalized_record = dict(record)
            if not isinstance(normalized_record.get("target_path"), str):
                for alias in ("target", "repo_target_path", "repo_path"):
                    if isinstance(normalized_record.get(alias), str):
                        normalized_record["target_path"] = normalized_record[alias]
                        break
            records[key] = normalized_record
            order.append(key)

        for record in item["compiled"]["assets"]:
            key = _record_key(record)
            old = records.get(key, {})
            merged = {**old, **record}
            # Normalize legacy target aliases so downstream readers can rely on
            # target_path while retaining all original legacy fields.
            if not isinstance(merged.get("target_path"), str):
                for alias in ("target", "repo_target_path", "repo_path"):
                    if isinstance(merged.get(alias), str):
                        merged["target_path"] = merged[alias]
                        break
            merged["batch"] = item["batch"]
            merged["first_seen"] = old.get("first_seen") or today
            merged["last_seen"] = today
            merged["source_manifest"] = item["manifest_path"].name
            records[key] = merged
            if key not in order:
                order.append(key)

        merged_assets = sorted(
            (records[key] for key in order),
            key=lambda record: _record_key(record),
        )
        unresolved_replacements.extend(_apply_replacement_links(merged_assets))
        previous_metadata = previous.get("scene_metadata", {})
        if not isinstance(previous_metadata, dict):
            raise ValueError(f"{index_path}: scene_metadata must be an object")
        scene_metadata = dict(previous_metadata)
        scene_metadata.update({key: value for key, value in item["data"].items() if key != "assets"})
        index = dict(previous)
        index.update({
            "schema_version": 2,
            "scene": scene,
            "batch": item["batch"],
            "source_manifest": item["manifest_path"].name,
            "source_guide": item["guide_path"].name,
            "layout_file": item["layout_path"].name if item["layout_path"] is not None else previous.get("layout_file"),
            "asset_count": len(merged_assets),
            "assets": merged_assets,
            "scene_metadata": scene_metadata,
            "guide": "INTEGRATION_GUIDE.md",
            "import_warnings": list(dict.fromkeys(
                (previous.get("import_warnings", []) if isinstance(previous.get("import_warnings", []), list) else [])
                + item["compiled"]["warnings"]
            )),
        })
        index_path.write_text(json.dumps(index, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
        imported.append({
            "scene": scene,
            "assets": len(item["compiled"]["assets"]),
            "total_index_assets": len(merged_assets),
            "manifest": item["manifest_path"].name,
            "guide": item["guide_path"].name,
            "layout": item["layout_path"].name if item["layout_path"] is not None else None,
            "batch": item["batch"],
        })

    report["scenes"] = imported
    report["asset_entries"] = sum(item["assets"] for item in imported)
    report["conflicts"] = conflicts
    report["warnings"] = list(dict.fromkeys(warnings))
    report["unused_manifest_entries"] = unused_manifest_entries
    report["orphan_sources"] = orphan_sources
    report["unresolved_replacements"] = unresolved_replacements
    for unresolved in unresolved_replacements:
        report["warnings"].append(
            f"{unresolved['asset']}: replacement reference {unresolved['reference']} "
            "could not be resolved uniquely against indexed source records."
        )
    if report_path:
        _write_report(Path(report_path), report)
    return {
        "scenes": imported,
        "scene_count": len(imported),
        "asset_entries": report["asset_entries"],
        "warnings": report["warnings"],
        "conflicts": conflicts,
        "report": report,
    }


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--source-dir", default="build/drive-transfer")
    parser.add_argument("--root", default="game_assets")
    parser.add_argument("--mapping", default=None)
    parser.add_argument("--waivers", default=None)
    parser.add_argument("--report", default="build/import_report.json")
    parser.add_argument("--scene-id", default=None, help="Import only this exact scene document pair.")
    args = parser.parse_args()
    try:
        result = import_scene_documents(
            args.source_dir, args.root, args.mapping, args.waivers, args.report, args.scene_id
        )
    except Exception as exc:
        report_path = Path(args.report)
        report = {}
        if report_path.is_file():
            try:
                loaded = json.loads(report_path.read_text(encoding="utf-8"))
                if isinstance(loaded, dict):
                    report = loaded
            except (OSError, UnicodeError, json.JSONDecodeError):
                report = {}
        errors = report.get("errors", [])
        if not isinstance(errors, list):
            errors = []
        message = f"{type(exc).__name__}: {exc}"
        if message not in errors:
            errors.append(message)
        report.update({
            "schema_version": report.get("schema_version", 1),
            "errors": errors,
            "warnings": report.get("warnings", []) if isinstance(report.get("warnings", []), list) else [],
            "conflicts": report.get("conflicts", []) if isinstance(report.get("conflicts", []), list) else [],
        })
        _write_report(report_path, report)
        print(f"::error::Scene document import failed: {message}")
        return 1
    for scene in result["scenes"]:
        print(
            f"Imported scene documents: {scene['scene']} "
            f"({scene['assets']} asset entries, batch {scene['batch']})"
        )
    for warning in result.get("warnings", []):
        print(f"::warning::{warning}")
    for conflict in result.get("conflicts", []):
        if conflict.get("waived"):
            print(f"::notice::Waived scene integration conflict: {conflict}")
    print(
        f"Scene document import complete: {result['scene_count']} scenes, "
        f"{result['asset_entries']} asset entries"
    )
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
