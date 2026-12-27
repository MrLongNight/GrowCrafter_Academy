#!/usr/bin/env python3
"""Compile scene manifests and explicit Markdown directives into validated schema-v2 records."""
from __future__ import annotations

import datetime as dt
import json
import re
from pathlib import PurePosixPath
from typing import Any

LAYOUTS = {"single_sequence", "row_groups"}
PLAYBACKS = {"loop", "ping_pong", "once", "once_reverse"}
MODE_GRID = re.compile(r"^(?:loop|grid)(?P<cols>\d+)x(?P<rows>\d+)$", re.I)
LEGACY_FPS = re.compile(r"(?<!\d)(\d+(?:[–-]\d+)?)[ \t]*FPS\b", re.I)
LEGACY_LOOPS = re.compile(
    r"\b(?:Zwei|Drei|Vier|Fünf|2|3|4|5)\b[^\n.]*?\b\d+[ -]Frame[^\n.]*?\bLoops?\b", re.I
)
LEGACY_PING_PONG = re.compile(r"Ping[ -]?Pong", re.I)
LEGACY_TRIGGER = re.compile(r"Einmal[- ]?Trigger", re.I)
INLINE_CODE = re.compile(chr(96) + r"([^" + chr(96) + r"]+)" + chr(96))


def parse_markdown_directives(markdown: str, scene: str) -> dict[str, Any]:
    """Parse only explicitly tagged JSON blocks; prose remains non-authoritative."""
    lines = markdown.splitlines()
    fence = chr(96) * 3
    directives: list[dict[str, Any]] = []
    errors: list[str] = []
    block_count = 0
    index = 0

    while index < len(lines):
        if lines[index].strip().casefold() != (fence + "growcrafter-directives").casefold():
            index += 1
            continue
        block_count += 1
        content_start = index + 1
        end = content_start
        while end < len(lines) and lines[end].strip() != fence:
            end += 1
        if end >= len(lines):
            errors.append(f"Markdown line {index + 1}: unterminated growcrafter-directives code block.")
            break

        source = "\n".join(lines[content_start:end])
        try:
            data = json.loads(source)
        except json.JSONDecodeError as exc:
            line_number = content_start + exc.lineno
            errors.append(
                f"Markdown line {line_number}: invalid growcrafter-directives JSON "
                f"(column {exc.colno}): {exc.msg}."
            )
            index = end + 1
            continue

        if not isinstance(data, dict):
            errors.append(f"Markdown line {content_start + 1}: directive block root must be an object.")
            index = end + 1
            continue
        if data.get("scene") != scene:
            errors.append(
                f"Markdown line {content_start + 1}: directive scene {data.get('scene')!r} "
                f"does not match manifest scene {scene!r}."
            )
            index = end + 1
            continue

        entries = data.get("directives", [])
        if not isinstance(entries, list):
            errors.append(f"Markdown line {content_start + 1}: directives must be an array.")
            index = end + 1
            continue
        for entry in entries:
            if not isinstance(entry, dict):
                errors.append(f"Markdown line {content_start + 1}: every directive must be an object.")
                continue
            asset = entry.get("asset")
            if not isinstance(asset, str) or not asset.strip():
                errors.append(f"Markdown line {content_start + 1}: every directive needs an asset identifier.")
                continue
            line = content_start + 1
            for local_index, source_line in enumerate(lines[content_start:end], 1):
                if asset in source_line:
                    line = content_start + local_index
                    break
            copied = dict(entry)
            copied["source_line"] = line
            directives.append(copied)
        index = end + 1

    seen: set[str] = set()
    for directive in directives:
        key = directive["asset"].casefold()
        if key in seen:
            errors.append(
                f"Markdown line {directive['source_line']}: duplicate directive for asset {directive['asset']}."
            )
        seen.add(key)

    warnings: list[str] = []
    if block_count == 0:
        for line_number, line in enumerate(lines, 1):
            checks = (
                (LEGACY_FPS, "legacy FPS notation"),
                (LEGACY_PING_PONG, "legacy Ping-Pong notation"),
                (LEGACY_TRIGGER, "legacy Einmal-Trigger notation"),
                (LEGACY_LOOPS, "legacy independent-loop notation"),
            )
            for pattern, label in checks:
                if pattern.search(line):
                    warnings.append(
                        f"Markdown line {line_number}: {label} found; used for validation only, not record values."
                    )
        for token in INLINE_CODE.findall(markdown):
            if re.search(r"_NEW\.(?:png|jpe?g|webp)$", token, re.I):
                warnings.append(
                    f"Markdown: legacy filename reference {token!r} found; used for validation only."
                )

    return {
        "directives": directives,
        "errors": errors,
        "warnings": list(dict.fromkeys(warnings)),
        "block_count": block_count,
    }


def _normal_path(value: str) -> str:
    return PurePosixPath(value.replace("\\", "/")).as_posix()


def _asset_identity(asset: dict[str, Any]) -> set[str]:
    values: set[str] = set()
    for key in ("id", "asset", "name"):
        value = asset.get(key)
        if isinstance(value, str) and value.strip():
            values.add(value.casefold())
    target = asset.get("repo_target_path") or asset.get("repo_path") or asset.get("target_path")
    if isinstance(target, str):
        path = PurePosixPath(_normal_path(target))
        values.add(path.stem.casefold())
        if "__" in path.stem:
            values.add(path.stem.split("__", 1)[0].casefold())
        values.add(path.name.casefold())
    return values


def _dimensions(asset: dict[str, Any]) -> tuple[int, int]:
    mode = str(asset.get("mode") or "")
    mode_match = MODE_GRID.fullmatch(mode)
    columns = asset.get("columns", asset.get("cols"))
    rows = asset.get("rows")
    if columns is None and mode_match:
        columns = int(mode_match.group("cols"))
    if rows is None and mode_match:
        rows = int(mode_match.group("rows"))
    if columns is None:
        columns = 1
    if rows is None:
        rows = 1
    if not isinstance(columns, int) or isinstance(columns, bool) or columns < 1:
        raise ValueError(f"columns must be a positive integer, got {columns!r}")
    if not isinstance(rows, int) or isinstance(rows, bool) or rows < 1:
        raise ValueError(f"rows must be a positive integer, got {rows!r}")
    return columns, rows


def _valid_waiver(waiver: Any) -> bool:
    if not (
        isinstance(waiver, dict)
        and isinstance(waiver.get("asset"), str)
        and bool(waiver["asset"].strip())
        and isinstance(waiver.get("field"), str)
        and bool(waiver["field"].strip())
        and isinstance(waiver.get("reason"), str)
        and bool(waiver["reason"].strip())
        and isinstance(waiver.get("date"), str)
    ):
        return False
    try:
        dt.date.fromisoformat(waiver["date"])
    except ValueError:
        return False
    return True


def _waiver_validation_errors(waivers: Any) -> list[str]:
    if waivers is None:
        return []
    entries = waivers.get("waivers", []) if isinstance(waivers, dict) else waivers
    if not isinstance(entries, list):
        return ["Import waivers must be an array or an object containing a waivers array."]
    errors = []
    for index, waiver in enumerate(entries):
        if not _valid_waiver(waiver):
            errors.append(
                f"Invalid import waiver {index}: requires non-empty asset, field, reason "
                "and a valid ISO calendar date."
            )
    return errors


def _waiver_matches(
    waivers: Any, asset: str, field: str, json_value: Any, md_value: Any
) -> bool:
    entries = waivers.get("waivers", []) if isinstance(waivers, dict) else waivers
    if not isinstance(entries, list):
        return False
    for waiver in entries:
        if not _valid_waiver(waiver):
            continue
        if waiver["asset"].casefold() not in {asset.casefold(), "*"}:
            continue
        if waiver["field"].casefold() not in {field.casefold(), "*"}:
            continue
        if "json" in waiver and waiver["json"] != json_value:
            continue
        if "md" in waiver and waiver["md"] != md_value:
            continue
        return True
    return False


def _directive_for(asset: dict[str, Any], directives: list[dict[str, Any]]) -> dict[str, Any] | None:
    identities = _asset_identity(asset)
    for directive in directives:
        if str(directive.get("asset", "")).casefold() in identities:
            return directive
    return None


def _mapping_for_target(mapping: dict[str, Any] | None, target: str) -> dict[str, Any]:
    if not isinstance(mapping, dict):
        return {}
    items = mapping.get("items", [])
    if not isinstance(items, list):
        return {}
    target_stem = PurePosixPath(_normal_path(target)).with_suffix("").as_posix().casefold()
    matches = []
    for item in items:
        if not isinstance(item, dict):
            continue
        candidate = item.get("repo_target_path") or item.get("target_path") or item.get("repo_path")
        if isinstance(candidate, str):
            candidate_stem = PurePosixPath(_normal_path(candidate)).with_suffix("").as_posix().casefold()
            if candidate_stem == target_stem:
                matches.append(item)
    layouts = {
        item.get("sequence_layout", item.get("layout"))
        for item in matches
        if item.get("sequence_layout", item.get("layout")) is not None
    }
    if len(layouts) > 1:
        raise ValueError(
            f"Conflicting transfer mapping layouts for {target}: {sorted(str(value) for value in layouts)}."
        )
    return matches[0] if matches else {}


def _add_conflict(
    conflicts: list[dict[str, Any]],
    errors: list[str],
    waivers: Any,
    asset_id: str,
    field: str,
    json_value: Any,
    md_value: Any,
    source_manifest: str,
    md_line: int | None,
) -> None:
    conflict = {
        "asset": asset_id,
        "field": field,
        "json": json_value,
        "md": md_value,
        "source_lines": {"manifest": source_manifest, "markdown": md_line},
    }
    conflict["waived"] = _waiver_matches(waivers, asset_id, field, json_value, md_value)
    conflicts.append(conflict)
    if not conflict["waived"]:
        errors.append(
            f"{asset_id}: explicit {field} conflict JSON={json_value!r} vs Markdown={md_value!r} "
            f"(Markdown line {md_line or 'unknown'})."
        )


def compile_scene_spec(
    manifest: dict[str, Any],
    markdown: str,
    mapping: dict[str, Any] | None = None,
    waivers: Any = None,
    source_manifest: str = "ASSET_MANIFEST.json",
) -> dict[str, Any]:
    """Resolve manifest, explicit MD directives and documented legacy fallback into records."""
    scene = manifest.get("scene") if isinstance(manifest, dict) else None
    if not isinstance(scene, str) or not scene:
        return {
            "schema_version": 2, "scene": scene, "assets": [],
            "errors": ["Manifest needs a scene identifier."], "warnings": [], "conflicts": [],
        }

    parsed = parse_markdown_directives(markdown, scene)
    errors = list(parsed["errors"]) + _waiver_validation_errors(waivers)
    warnings = list(parsed["warnings"])
    conflicts: list[dict[str, Any]] = []
    raw_assets = manifest.get("assets", [])
    if not isinstance(raw_assets, list):
        return {
            "schema_version": 2, "scene": scene, "assets": [],
            "errors": errors + ["Manifest assets must be an array."],
            "warnings": warnings, "conflicts": conflicts,
        }

    normalized_assets: list[dict[str, Any]] = []
    matched_directives: set[str] = set()
    for index, original in enumerate(raw_assets):
        if not isinstance(original, dict):
            errors.append(f"Manifest asset {index} must be an object.")
            continue
        asset = dict(original)
        target = asset.get("repo_target_path") or asset.get("repo_path") or asset.get("target_path")
        if not isinstance(target, str) or not target.strip():
            errors.append(f"Manifest asset {index} has no target path.")
            continue
        normalized_target = _normal_path(target)
        path = PurePosixPath(normalized_target)
        asset_id = str(asset.get("id") or path.stem.split("__", 1)[0])
        directive = _directive_for(asset, parsed["directives"])
        if directive is not None:
            matched_directives.add(str(directive.get("asset", "")).casefold())
        try:
            mapping_item = _mapping_for_target(mapping, normalized_target)
        except ValueError as exc:
            errors.append(f"{asset_id}: {exc}")
            mapping_item = {}

        try:
            columns, rows = _dimensions(asset)
        except ValueError as exc:
            errors.append(f"{asset_id}: {exc}")
            columns, rows = 1, 1

        mode = str(asset.get("mode") or "").casefold()
        is_loop = mode.startswith("loop") or mode == "loop"
        frame_count = asset.get("frame_count", columns * rows)
        if not isinstance(frame_count, int) or isinstance(frame_count, bool) or frame_count != columns * rows:
            errors.append(
                f"{asset_id}: frame_count {frame_count!r} must equal columns*rows ({columns * rows})."
            )

        manifest_layout = asset.get("layout")
        md_layout = directive.get("layout") if directive else None
        mapping_layout = mapping_item.get("sequence_layout") or mapping_item.get("layout")
        if manifest_layout is not None and md_layout is not None and manifest_layout != md_layout:
            _add_conflict(
                conflicts, errors, waivers, asset_id, "layout", manifest_layout, md_layout,
                source_manifest, directive.get("source_line") if directive else None,
            )
        layout = manifest_layout if manifest_layout is not None else md_layout
        if layout is None and mapping_layout:
            layout = mapping_layout
            warnings.append(
                f"{asset_id}: deprecated transfer_mapping sequence_layout fallback used; move it into the manifest."
            )
        if layout is None and rows == 1 and is_loop:
            layout = "single_sequence"
        if layout is not None and layout not in LAYOUTS:
            errors.append(f"{asset_id}: invalid layout {layout!r}; expected one of {sorted(LAYOUTS)}.")
        if is_loop and rows > 1 and layout is None:
            errors.append(
                f"{asset_id}: loop sheet has rows={rows} but no layout; specify single_sequence or row_groups."
            )

        details = asset.get("cells_or_frames")
        details = details if isinstance(details, dict) else {}
        # Explicit nulls mean missing values and must not mask top-level fallbacks.
        manifest_fps = details.get("fps")
        if manifest_fps is None:
            manifest_fps = asset.get("fps")
        manifest_playback = details.get("playback")
        if manifest_playback is None:
            manifest_playback = asset.get("playback")
        markdown_fps = directive.get("fps") if directive else None
        markdown_playback = directive.get("playback") if directive else None
        resolved_fps = manifest_fps if manifest_fps is not None else markdown_fps
        resolved_playback = manifest_playback if manifest_playback is not None else markdown_playback
        for field, json_value, md_value in (
            ("fps", manifest_fps, directive.get("fps") if directive else None),
            ("playback", manifest_playback, directive.get("playback") if directive else None),
            ("anchor", asset.get("anchor"), directive.get("anchor") if directive else None),
            ("blend_mode", asset.get("blend_mode"), directive.get("blend_mode") if directive else None),
            ("background", asset.get("background"), directive.get("background") if directive else None),
            ("layer", asset.get("layer"), directive.get("layer") if directive else None),
        ):
            if json_value is not None and md_value is not None and json_value != md_value:
                _add_conflict(
                    conflicts, errors, waivers, asset_id, field, json_value, md_value,
                    source_manifest, directive.get("source_line") if directive else None,
                )

        effective_background = asset.get("background")
        if effective_background is None and directive is not None:
            effective_background = directive.get("background")
        # Normalize legacy source vocabulary at the import boundary. Keep the
        # original manifest value intact; integration_resolved stores the canonical value.
        if isinstance(effective_background, str):
            legacy_backgrounds = {
                "chroma_magenta_#FF00FF": "magenta_#FF00FF",
                "pure_black_#000000": "black_#000000",
            }
            normalized_background = legacy_backgrounds.get(
                effective_background.strip().casefold(),
                effective_background.strip(),
            )
            if normalized_background != effective_background:
                warnings.append(
                    f"{asset_id}: normalized legacy background {effective_background!r} "
                    f"to {normalized_background!r}."
                )
            effective_background = normalized_background

        if effective_background is not None:
            valid_background = (
                isinstance(effective_background, str)
                and (
                    re.fullmatch(r"magenta_#[0-9A-Fa-f]{6}", effective_background)
                    or re.fullmatch(r"black_#[0-9A-Fa-f]{6}", effective_background)
                    or effective_background == "opaque"
                    or (
                        effective_background.startswith("opaque_")
                        and len(effective_background) > len("opaque_")
                    )
                )
            )
            if not valid_background:
                errors.append(
                    f"{asset_id}: invalid background {effective_background!r}; "
                    "expected magenta_#RRGGBB, black_#RRGGBB or opaque_*."
                )

        effective_blend = asset.get("blend_mode")
        if effective_blend is None and directive is not None:
            effective_blend = directive.get("blend_mode")
        if effective_blend is not None and effective_blend not in {"normal", "screen", "plus"}:
            errors.append(
                f"{asset_id}: invalid blend_mode {effective_blend!r}; expected normal, screen or plus."
            )
        if effective_blend in {"screen", "plus"}:
            # Some legacy scene manifests label a full-canvas overlay as "trans"
            # even though its transfer filename explicitly declares __full__raw.
            target_is_full_canvas = bool(
                re.search(r"__full__raw(?:_NEW)?\.[^.]+$", path.name, re.IGNORECASE)
            )
            if mode != "full" and not target_is_full_canvas:
                errors.append(
                    f"{asset_id}: screen/plus blend requires mode full and an explicit black_*/opaque_* background."
                )
            elif mode != "full":
                warnings.append(
                    f"{asset_id}: inferred full-canvas mode from __full__raw transfer filename."
                )
            if effective_background is None:
                effective_background = "black_#000000"
                warnings.append(
                    f"{asset_id}: screen/plus blend omitted background; "
                    "defaulted integration_resolved.background to 'black_#000000'."
                )
            else:
                bg_lower = effective_background.strip().casefold() if isinstance(effective_background, str) else ""
                if not (
                    bg_lower in {"black", "opaque"} or bg_lower.startswith(("black_", "opaque_"))
                ):
                    errors.append(
                        f"{asset_id}: screen/plus blend requires mode full and an explicit black_*/opaque_* background."
                    )

        manifest_sequences = asset.get("sequences")
        md_sequences = directive.get("sequences") if directive else None
        if manifest_sequences is not None and not isinstance(manifest_sequences, list):
            errors.append(f"{asset_id}: manifest sequences must be an array.")
            manifest_sequences = []
        if md_sequences is not None and not isinstance(md_sequences, list):
            errors.append(f"{asset_id}: Markdown sequences must be an array.")
            md_sequences = []

        sequences: list[dict[str, Any]] = []
        if manifest_sequences:
            sequences = [dict(value) for value in manifest_sequences if isinstance(value, dict)]
            if len(sequences) != len(manifest_sequences):
                errors.append(f"{asset_id}: every manifest sequence must be an object.")
            if md_sequences:
                by_row = {entry.get("row"): entry for entry in sequences if isinstance(entry, dict)}
                for md_entry in md_sequences:
                    if not isinstance(md_entry, dict):
                        continue
                    json_entry = by_row.get(md_entry.get("row"))
                    if json_entry is None:
                        continue
                    for field in ("fps", "playback", "order", "trigger", "reverse_playback", "reverse_trigger"):
                        sequence_json_value = json_entry.get(field)
                        manifest_value = (
                            manifest_fps if field == "fps"
                            else manifest_playback if field == "playback"
                            else None
                        )
                        md_value = md_entry.get(field)
                        # Explicit per-row manifest values are authoritative.
                        # Asset-level values are defaults and may be refined by
                        # a row-specific Markdown directive.
                        authoritative_manifest_value = (
                            sequence_json_value
                            if sequence_json_value is not None
                            else manifest_value
                        )
                        if (
                            authoritative_manifest_value is not None
                            and md_value is not None
                            and authoritative_manifest_value != md_value
                        ):
                            _add_conflict(
                                conflicts, errors, waivers, asset_id, field,
                                authoritative_manifest_value, md_value, source_manifest,
                                directive.get("source_line") if directive else None,
                            )
                        if sequence_json_value is None:
                            if manifest_value is not None:
                                json_entry[field] = manifest_value
                            elif md_value is not None:
                                json_entry[field] = md_value
                            elif field == "fps" and markdown_fps is not None:
                                json_entry[field] = markdown_fps
                            elif field == "playback" and markdown_playback is not None:
                                json_entry[field] = markdown_playback
        elif md_sequences:
            sequences = [dict(value) for value in md_sequences if isinstance(value, dict)]
            if len(sequences) != len(md_sequences):
                errors.append(f"{asset_id}: every Markdown sequence must be an object.")
            # Manifest-level FPS/playback is authoritative over Markdown row values.
            for sequence in sequences:
                for field, manifest_value, markdown_value in (
                    ("fps", manifest_fps, markdown_fps),
                    ("playback", manifest_playback, markdown_playback),
                ):
                    row_value = sequence.get(field)
                    if manifest_value is not None:
                        if row_value is not None and row_value != manifest_value:
                            _add_conflict(
                                conflicts, errors, waivers, asset_id, field, manifest_value, row_value,
                                source_manifest, directive.get("source_line") if directive else None,
                            )
                        sequence[field] = manifest_value
                    elif row_value is None and markdown_value is not None:
                        sequence[field] = markdown_value
        elif layout == "row_groups":
            for row in range(1, rows + 1):
                sequences.append({
                    "id": f"{asset_id}_row_{row:02d}",
                    "row": row,
                    "fps": resolved_fps,
                    "playback": resolved_playback or "loop",
                    "order": list(range(1, columns + 1)),
                })
            if manifest_fps is None:
                warnings.append(
                    f"{asset_id}: FPS is not declared per row; the runtime default remains unresolved."
                )
        elif is_loop:
            sequences = [{
                "id": asset_id,
                "row": 1,
                "fps": resolved_fps,
                "playback": resolved_playback or "loop",
                "order": list(range(1, frame_count + 1)),
            }]
            if manifest_fps is None:
                warnings.append(f"{asset_id}: FPS is not declared; the runtime default remains unresolved.")

        if layout == "single_sequence" and len(sequences) != 1:
            errors.append(
                f"{asset_id}: single_sequence requires exactly one sequence, found {len(sequences)}."
            )

        if layout == "row_groups":
            if len(sequences) != rows:
                errors.append(
                    f"{asset_id}: row_groups requires exactly {rows} sequences, found {len(sequences)}."
                )
            seen_rows: set[int] = set()
            for sequence in sequences:
                row = sequence.get("row")
                if not isinstance(row, int) or isinstance(row, bool) or row < 1 or row > rows or row in seen_rows:
                    errors.append(
                        f"{asset_id}: sequence rows must uniquely cover 1..{rows}; invalid row {row!r}."
                    )
                else:
                    seen_rows.add(row)

        max_order = columns if layout == "row_groups" else frame_count
        for sequence in sequences:
            playback = sequence.get("playback", "loop")
            if playback not in PLAYBACKS:
                errors.append(
                    f"{asset_id}: invalid playback {playback!r}; expected one of {sorted(PLAYBACKS)}."
                )
            fps = sequence.get("fps")
            if fps is not None and (
                not isinstance(fps, (int, float)) or isinstance(fps, bool) or fps <= 0
            ):
                errors.append(f"{asset_id}: FPS must be positive or null, got {fps!r}.")
            order = sequence.get("order")
            if order is not None and (
                not isinstance(order, list) or not order
                or any(not isinstance(frame, int) or isinstance(frame, bool) or frame < 1 or frame > max_order
                       for frame in order)
            ):
                errors.append(
                    f"{asset_id}: sequence order must contain 1-based frame indexes within 1..{max_order}."
                )

        def resolved_value(field: str) -> Any:
            manifest_value = asset.get(field)
            if manifest_value is not None:
                return manifest_value
            if directive is not None and directive.get(field) is not None:
                return directive[field]
            return manifest_value

        record = dict(asset)  # Keep unknown extension fields and explicit nulls intact.
        record.update({
            "id": asset_id,
            "target_path": normalized_target,
            "schema_version": 2,
            "layout": layout,
            "columns": columns,
            "rows": rows,
            "frame_count": frame_count,
            "frames_per_sequence": columns if layout == "row_groups" else frame_count,
            "sequences": sequences,
            "anchor_source": resolved_value("anchor"),
            "source_manifest": source_manifest,
        })
        record["integration_resolved"] = {
            "layout": layout,
            "sequences": sequences,
            "background": effective_background,
            "blend_mode": effective_blend,
            "anchor_source": record["anchor_source"],
            "layer": resolved_value("layer"),
        }
        normalized_assets.append(record)

    for directive in parsed["directives"]:
        directive_asset = str(directive.get("asset", "")).casefold()
        if directive_asset not in matched_directives:
            warnings.append(
                f"Markdown line {directive.get('source_line', '?')}: directive asset "
                f"{directive.get('asset')!r} has no manifest asset and was not applied."
            )

    return {
        "schema_version": 2,
        "scene": scene,
        "assets": normalized_assets,
        "errors": list(dict.fromkeys(errors)),
        "warnings": list(dict.fromkeys(warnings)),
        "conflicts": conflicts,
    }
