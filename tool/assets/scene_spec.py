#!/usr/bin/env python3
"""Compile scene manifests and explicit Markdown directives into validated schema-v2 records."""
from __future__ import annotations

import re
from pathlib import PurePosixPath
from typing import Any


LAYOUTS = {"single_sequence", "row_groups"}
PLAYBACKS = {"loop", "ping_pong", "once", "once_reverse"}
MODE_GRID = re.compile(r"^(?:loop|grid)(?P<cols>\\d+)x(?P<rows>\\d+)$", re.I)
LEGACY_FPS = re.compile(r"(?<!\\d)(\\d+(?:[–-]\\d+)?)[ \\t]*FPS\\b", re.I)
LEGACY_LOOPS = re.compile(r"\\b(Zwei|Drei|Vier|Fünf|2|3|4|5)[ \\w-]*?([0-9]+)[ -]Frame[^.\\n]*?Loops?\\b", re.I)
LEGACY_INLINE = re.compile(chr(96) + r"([^" + chr(96) + r"]+)" + chr(96))
LEGACY_PING_PONG = re.compile(r"Ping[ -]?Pong", re.I)
LEGACY_TRIGGER = re.compile(r"Einmal[- ]?Trigger", re.I)


def _line_of(text: str, needle: str, start_line: int = 1) -> int:
    lines = text.splitlines()
    for index, line in enumerate(lines, 1):
        if needle and needle in line:
            return index
    return start_line


def parse_markdown_directives(markdown: str, scene: str) -> dict[str, Any]:
    """Parse only explicitly tagged JSON blocks; prose remains non-authoritative."""
    lines = markdown.splitlines()
    directives: list[dict[str, Any]] = []
    errors: list[str] = []
    blocks = 0
    index = 0
    while index < len(lines):
        if not re.match(r"^\\s*`{3}growcrafter-directives\\s*$", lines[index], re.I):
            index += 1
            continue
        blocks += 1
        start = index + 1
        end = start
        while end < len(lines) and not re.match(r"^\\s*`{3}\\s*$", lines[end]):
            end += 1
        if end >= len(lines):
            errors.append(f"Markdown line {start}: unterminated growcrafter-directives code block")
            break
        source = "\\n".join(lines[start:end])
        try:
            import json
            data = json.loads(source)
        except Exception as exc:
            line_number = start + getattr(exc, "lineno", 1)
            errors.append(f"Markdown line {line_number}: invalid growcrafter-directives JSON: {exc}")
            index = end + 1
            continue
        if not isinstance(data, dict):
            errors.append(f"Markdown line {start + 1}: directive block root must be an object")
            index = end + 1
            continue
        block_scene = data.get("scene")
        if block_scene != scene:
            errors.append(f"Markdown line {start + 1}: directive scene {block_scene!r} does not match manifest scene {scene!r}")
            index = end + 1
            continue
        entries = data.get("directives", [])
        if not isinstance(entries, list):
            errors.append(f"Markdown line {start + 1}: directives must be an array")
            index = end + 1
            continue
        for entry in entries:
            if not isinstance(entry, dict):
                errors.append(f"Markdown line {start + 1}: each directive must be an object")
                continue
            asset = entry.get("asset")
            if not isinstance(asset, str) or not asset.strip():
                errors.append(f"Markdown line {start + 1}: every directive needs an asset identifier")
                continue
            copied = dict(entry)
            copied["source_line"] = _line_of(source, asset, start + 1) + start
            directives.append(copied)
        index = end + 1

    seen: set[str] = set()
    for directive in directives:
        key = directive["asset"].casefold()
        if key in seen:
            errors.append(f"Markdown line {directive['source_line']}: duplicate directive for asset {directive['asset']}")
        seen.add(key)

    warnings = []
    if blocks == 0:
        inline_tokens = LEGACY_INLINE.findall(markdown)
        for line_number, line in enumerate(lines, 1):
            if LEGACY_FPS.search(line):
                warnings.append(f"Markdown line {line_number}: legacy FPS notation found; ignored for record values.")
            if LEGACY_PING_PONG.search(line):
                warnings.append(f"Markdown line {line_number}: legacy Ping-Pong notation found; ignored for record values.")
            if LEGACY_TRIGGER.search(line):
                warnings.append(f"Markdown line {line_number}: legacy Einmal-Trigger notation found; ignored for record values.")
            if LEGACY_LOOPS.search(line):
                warnings.append(f"Markdown line {line_number}: legacy independent-loop notation found; ignored for record values.")
        for token in inline_tokens:
            if re.search(r"_NEW\\.(?:png|jpe?g|webp)$", token, re.I):
                warnings.append(f"Markdown: legacy filename reference {token!r} found; ignored for record values.")
    return {"directives": directives, "errors": errors, "warnings": list(dict.fromkeys(warnings))}


def _asset_identity(asset: dict[str, Any]) -> set[str]:
    values = set()
    for key in ("id", "asset", "name"):
        value = asset.get(key)
        if isinstance(value, str) and value.strip():
            values.add(value.casefold())
    target = asset.get("repo_path") or asset.get("repo_target_path") or asset.get("target_path")
    if isinstance(target, str):
        path = PurePosixPath(target.replace("\\\\", "/"))
        values.add(path.stem.casefold())
        if "__" in path.stem:
            values.add(path.stem.split("__", 1)[0].casefold())
        values.add(path.name.casefold())
    return values


def _dimensions(asset: dict[str, Any]) -> tuple[int, int]:
    columns = asset.get("columns", asset.get("cols"))
    rows = asset.get("rows", 1)
    if not isinstance(columns, int) or columns < 1:
        mode = asset.get("mode")
        match = MODE_GRID.fullmatch(str(mode or ""))
        if match:
            columns = int(match.group("cols"))
            if "rows" not in asset:
                rows = int(match.group("rows"))
        else:
            columns = 1
    if not isinstance(rows, int) or rows < 1:
        raise ValueError(f"rows must be a positive integer, got {rows!r}")
    if columns < 1:
        raise ValueError(f"columns must be a positive integer, got {columns!r}")
    return columns, rows


def _valid_waiver(waiver: Any) -> bool:
    return (
        isinstance(waiver, dict)
        and isinstance(waiver.get("asset"), str)
        and isinstance(waiver.get("field"), str)
        and isinstance(waiver.get("reason"), str) and bool(waiver["reason"].strip())
        and isinstance(waiver.get("date"), str) and bool(waiver["date"].strip())
    )


def _waiver_matches(waivers: Any, asset: str, field: str, json_value: Any, md_value: Any) -> bool:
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
        if directive.get("asset", "").casefold() in identities:
            return directive
    return None


def _legacy_sequence_defaults(asset: dict[str, Any], rows: int) -> tuple[Any, Any]:
    details = asset.get("cells_or_frames")
    details = details if isinstance(details, dict) else {}
    fps = details.get("fps", asset.get("fps"))
    playback = details.get("playback", asset.get("playback", "loop"))
    return fps, playback


def _source_line_for(directive: dict[str, Any] | None, field: str) -> int | None:
    if not directive:
        return None
    return directive.get("source_line")


def compile_scene_spec(manifest: dict[str, Any], markdown: str,
                       mapping: dict[str, Any] | None = None,
                       waivers: Any = None,
                       source_manifest: str = "ASSET_MANIFEST.json") -> dict[str, Any]:
    """Resolve manifest, explicit MD directives and documented legacy fallback into records."""
    import json

    scene = manifest.get("scene") if isinstance(manifest, dict) else None
    if not isinstance(scene, str) or not scene:
        return {"schema_version": 2, "scene": scene, "assets": [], "errors": ["Manifest needs a scene identifier."], "warnings": [], "conflicts": []}
    parsed = parse_markdown_directives(markdown, scene)
    errors = list(parsed["errors"])
    warnings = list(parsed["warnings"])
    conflicts: list[dict[str, Any]] = []
    directives = parsed["directives"]
    raw_assets = manifest.get("assets", [])
    if not isinstance(raw_assets, list):
        return {"schema_version": 2, "scene": scene, "assets": [], "errors": errors + ["Manifest assets must be an array."], "warnings": warnings, "conflicts": conflicts}

    mapping_items = mapping.get("items", []) if isinstance(mapping, dict) else []
    if not isinstance(mapping_items, list):
        mapping_items = []
    mapping_by_target = {}
    for item in mapping_items:
        if not isinstance(item, dict):
            continue
        target = item.get("repo_target_path") or item.get("target_path") or item.get("repo_path")
        if isinstance(target, str):
            mapping_by_target[PurePosixPath(target.replace("\\\\", "/")).as_posix().casefold()] = item

    normalized_assets = []
    for index, original in enumerate(raw_assets):
        if not isinstance(original, dict):
            errors.append(f"Manifest asset {index} must be an object.")
            continue
        asset = dict(original)
        target = asset.get("repo_target_path") or asset.get("repo_path") or asset.get("target_path")
        if not isinstance(target, str) or not target.strip():
            errors.append(f"Manifest asset {index} has no target path.")
            continue
        path = PurePosixPath(target.replace("\\\\", "/"))
        normalized_target = path.as_posix()
        asset_id = str(asset.get("id") or path.stem.split("__", 1)[0])
        directive = _directive_for(asset, directives)
        mapping_item = mapping_by_target.get(normalized_target.casefold(), {})
        try:
            columns, rows = _dimensions(asset)
        except ValueError as exc:
            errors.append(f"{asset_id}: {exc}")
            columns, rows = 1, 1
        mode = str(asset.get("mode") or "")
        is_loop = mode.startswith("loop") or mode == "loop"
        frame_count = asset.get("frame_count", columns * rows)
        if frame_count != columns * rows:
            errors.append(f"{asset_id}: frame_count {frame_count!r} does not equal columns*rows ({columns * rows}).")

        manifest_layout = asset.get("layout")
        md_layout = directive.get("layout") if directive else None
        mapping_layout = mapping_item.get("sequence_layout") or mapping_item.get("layout")
        layout = manifest_layout or md_layout
        if not layout and mapping_layout:
            layout = mapping_layout
            warnings.append(f"{asset_id}: legacy transfer_mapping layout used as a fallback; move it into the manifest.")
        if not layout:
            layout = "single_sequence" if rows <= 1 else None
        if layout is not None and layout not in LAYOUTS:
            errors.append(f"{asset_id}: invalid layout {layout!r}; expected one of {sorted(LAYOUTS)}.")
        if is_loop and rows > 1 and not layout:
            errors.append(f"{asset_id}: loop sheet has rows={rows} but no layout; specify single_sequence or row_groups.")

        if manifest_layout and md_layout and manifest_layout != md_layout:
            conflict = {
                "asset": asset_id, "field": "layout", "json": manifest_layout, "md": md_layout,
                "source_lines": {"manifest": source_manifest, "markdown": _source_line_for(directive, "layout")},
            }
            conflict["waived"] = _waiver_matches(waivers, asset_id, "layout", manifest_layout, md_layout)
            conflicts.append(conflict)
            if not conflict["waived"]:
                errors.append(f"{asset_id}: layout conflict between manifest and Markdown (line {conflict['source_lines']['markdown']}).")

        manifest_details = asset.get("cells_or_frames")
        manifest_details = manifest_details if isinstance(manifest_details, dict) else {}
        manifest_sequences = asset.get("sequences")
        md_sequences = directive.get("sequences") if directive else None
        if manifest_sequences is not None and not isinstance(manifest_sequences, list):
            errors.append(f"{asset_id}: manifest sequences must be an array.")
            manifest_sequences = []
        if md_sequences is not None and not isinstance(md_sequences, list):
            errors.append(f"{asset_id}: Markdown sequences must be an array.")
            md_sequences = []

        manifest_fps = manifest_details.get("fps", asset.get("fps"))
        manifest_playback = manifest_details.get("playback", asset.get("playback"))
        for field, json_value, md_value in (
            ("fps", manifest_fps, directive.get("fps") if directive else None),
            ("anchor", asset.get("anchor"), directive.get("anchor") if directive else None),
            ("blend_mode", asset.get("blend_mode"), directive.get("blend_mode") if directive else None),
            ("background", asset.get("background"), directive.get("background") if directive else None),
        ):
            if json_value is not None and md_value is not None and json_value != md_value:
                conflict = {
                    "asset": asset_id, "field": field, "json": json_value, "md": md_value,
                    "source_lines": {"manifest": source_manifest, "markdown": _source_line_for(directive, field)},
                }
                conflict["waived"] = _waiver_matches(waivers, asset_id, field, json_value, md_value)
                conflicts.append(conflict)
                if not conflict["waived"]:
                    errors.append(f"{asset_id}: {field} conflict between manifest and Markdown (line {conflict['source_lines']['markdown']}).")

        sequences: list[dict[str, Any]] = []
        if manifest_sequences:
            sequences = [dict(value) for value in manifest_sequences if isinstance(value, dict)]
            if len(sequences) != len(manifest_sequences):
                errors.append(f"{asset_id}: every manifest sequence must be an object.")
        elif md_sequences:
            sequences = [dict(value) for value in md_sequences if isinstance(value, dict)]
            if len(sequences) != len(md_sequences):
                errors.append(f"{asset_id}: every Markdown sequence must be an object.")
        elif layout == "row_groups":
            default_fps, default_playback = _legacy_sequence_defaults(asset, rows)
            for row in range(1, rows + 1):
                sequences.append({
                    "id": f"{asset_id}_row_{row:02d}",
                    "row": row,
                    "fps": default_fps,
                    "playback": default_playback,
                    "order": list(range(1, columns + 1)),
                })
            if default_fps is None:
                warnings.append(f"{asset_id}: row-specific FPS is not declared; runtime default remains unresolved.")
        elif is_loop:
            default_fps, default_playback = _legacy_sequence_defaults(asset, rows)
            sequences = [{
                "id": asset_id, "row": 1, "fps": default_fps,
                "playback": default_playback, "order": list(range(1, columns * rows + 1)),
            }]
            if default_fps is None:
                warnings.append(f"{asset_id}: FPS is not declared; runtime default remains unresolved.")

        if manifest_sequences and md_sequences:
            by_row = {entry.get("row"): entry for entry in sequences if isinstance(entry, dict)}
            for md_entry in md_sequences:
                if not isinstance(md_entry, dict):
                    continue
                json_entry = by_row.get(md_entry.get("row"))
                if not json_entry:
                    continue
                for field in ("fps", "playback", "order"):
                    json_value, md_value = json_entry.get(field), md_entry.get(field)
                    if json_value is not None and md_value is not None and json_value != md_value:
                        conflict = {
                            "asset": asset_id, "field": field, "json": json_value, "md": md_value,
                            "source_lines": {"manifest": source_manifest, "markdown": _source_line_for(directive, field)},
                        }
                        conflict["waived"] = _waiver_matches(waivers, asset_id, field, json_value, md_value)
                        conflicts.append(conflict)
                        if not conflict["waived"]:
                            errors.append(f"{asset_id}: sequence {field} conflict on row {md_entry.get('row')}.")

        if layout == "row_groups":
            if len(sequences) != rows:
                errors.append(f"{asset_id}: row_groups requires exactly {rows} sequences, found {len(sequences)}.")
            seen_rows = set()
            for sequence in sequences:
                row = sequence.get("row")
                if not isinstance(row, int) or row < 1 or row > rows or row in seen_rows:
                    errors.append(f"{asset_id}: sequence rows must uniquely cover 1..{rows}; invalid row {row!r}.")
                else:
                    seen_rows.add(row)
        for sequence in sequences:
            playback = sequence.get("playback", "loop")
            if playback not in PLAYBACKS:
                errors.append(f"{asset_id}: invalid playback {playback!r}; expected one of {sorted(PLAYBACKS)}.")
            fps = sequence.get("fps")
            if fps is not None and (not isinstance(fps, (int, float)) or fps <= 0):
                errors.append(f"{asset_id}: FPS must be positive or null, got {fps!r}.")
            order = sequence.get("order")
            if order is not None and (
                not isinstance(order, list) or not order
                or any(not isinstance(frame, int) or frame < 1 or frame > columns for frame in order)
            ):
                errors.append(f"{asset_id}: sequence order must contain valid 1-based frame indexes within columns.")

        record = dict(asset)
        record["id"] = asset_id
        record["target_path"] = normalized_target
        record["schema_version"] = 2
        record["layout"] = layout
        record["columns"] = columns
        record["rows"] = rows
        record["frame_count"] = frame_count
        record["frames_per_sequence"] = columns if layout == "row_groups" else frame_count
        record["sequences"] = sequences
        if "anchor" in asset:
            record["anchor_source"] = asset.get("anchor")
        else:
            record["anchor_source"] = directive.get("anchor") if directive else None
        record["integration_resolved"] = {
            "layout": layout,
            "sequences": sequences,
            "background": asset.get("background", directive.get("background") if directive else None),
            "blend_mode": asset.get("blend_mode", directive.get("blend_mode") if directive else None),
            "anchor_source": record["anchor_source"],
            "layer": asset.get("layer", directive.get("layer") if directive else None),
        }
        record["source_manifest"] = source_manifest
        normalized_assets.append(record)

    return {
        "schema_version": 2,
        "scene": scene,
        "assets": normalized_assets,
        "errors": list(dict.fromkeys(errors)),
        "warnings": list(dict.fromkeys(warnings)),
        "conflicts": conflicts,
    }
