#!/usr/bin/env python3
"""Shared selector parsing for workflow queue downloads and image processing."""
from __future__ import annotations

import argparse
import json
import os
import re
from pathlib import Path
from typing import Any, Iterable


def parse_asset_selectors(only_ids: str | None = None,
                          commit_message: str | None = None) -> list[str]:
    """Combine manual selectors with all [asset:...] selectors in a commit message."""
    values: list[str] = []
    for value in (only_ids or "").split(","):
        value = value.strip()
        if value:
            values.append(value)
    for match in re.finditer(r"\[asset:([^\]]+)\]", commit_message or "", flags=re.IGNORECASE):
        for value in match.group(1).split(","):
            value = value.strip()
            if value:
                values.append(value)
    return list(dict.fromkeys(values))


def _identity(source: Path, root: Path) -> tuple[str | None, str, str]:
    try:
        relative = source.resolve().relative_to(root.resolve())
    except ValueError:
        relative = source
    parts = relative.parts
    scene = parts[1] if len(parts) > 2 and parts[0] == "scenes" else None
    source_stem = source.stem
    asset_name = source_stem.split("__", 1)[0]
    return scene, asset_name.casefold(), relative.as_posix().casefold()


def resolve_asset_selection(selectors: Iterable[str],
                            sources: Iterable[Path],
                            root: str | Path) -> list[Path]:
    """Resolve paths and scene/asset selectors; reject ambiguous bare names."""
    root_path = Path(root).resolve()
    candidates = sorted({Path(source) for source in sources}, key=lambda item: item.as_posix().casefold())
    tokens = [str(value).strip().replace("\\", "/").strip("/") for value in selectors if str(value).strip()]
    if not tokens:
        return candidates

    identities = {source: _identity(source, root_path) for source in candidates}
    selected: set[Path] = set()
    for token in tokens:
        normalized = token.casefold()
        token_path = normalized.removeprefix("game_assets/").removeprefix("./")
        parts = token_path.split("/")
        matches: list[Path] = []
        explicit_scene = False

        for source in candidates:
            scene, asset_name, relative = identities[source]
            basename = source.name.casefold()
            stem = source.stem.casefold()
            if token_path == relative or token_path == f"game_assets/{relative}":
                matches.append(source)
                explicit_scene = True
                continue
            if len(parts) == 2 and scene and parts[0] == scene.casefold():
                explicit_scene = True
                if parts[1] in {asset_name, stem, basename}:
                    matches.append(source)
                continue
            if len(parts) >= 3 and parts[0] == "scenes" and scene and parts[1] == scene.casefold():
                explicit_scene = True
                if token_path == relative or parts[-1] in {stem, basename}:
                    matches.append(source)
                continue
            if "/" not in token_path and normalized in {asset_name, stem, basename}:
                matches.append(source)

        matches = sorted(set(matches), key=lambda item: item.as_posix().casefold())
        if not matches:
            raise ValueError(f"Unknown asset selector: {token}")
        scenes = {identities[source][0] for source in matches if identities[source][0]}
        if not explicit_scene and len(scenes) > 1:
            raise ValueError(
                f"Asset selector {token!r} is ambiguous across scenes "
                f"({', '.join(sorted(scenes))}); use scene/asset."
            )
        selected.update(matches)
    return sorted(selected, key=lambda item: item.as_posix().casefold())


def select_queue_entries(queue: dict[str, Any], selectors: list[str]) -> tuple[list[str], list[str]]:
    """Return matching queue IDs and concrete target paths; reject ambiguous bare names."""
    items = queue.get("items", []) if isinstance(queue, dict) else []
    if not isinstance(items, list):
        raise ValueError("import_queue.json must contain an items array")
    if not selectors:
        return [], []
    selected_ids: list[str] = []
    source_selectors: list[str] = []
    for selector in selectors:
        token = selector.casefold().replace("\\", "/").strip("/")
        token_parts = token.split("/")
        valid_items = [item for item in items if isinstance(item, dict)]
        exact_ids = [
            item for item in valid_items
            if str(item.get("id", "")).casefold() == token
        ]
        matched_items = exact_ids
        if not matched_items:
            for item in valid_items:
                target = str(item.get("target_path", "")).replace("\\", "/")
                target_name = Path(target).name.casefold()
                target_stem = Path(target).stem.split("__", 1)[0].casefold()
                target_path = target.casefold()
                target_parts = target.casefold().split("/")
                scene_match = (
                    len(target_parts) > 3 and target_parts[1] == "scenes"
                    and len(token_parts) == 2 and token_parts[0] == target_parts[2]
                    and token_parts[1] in {target_stem, Path(target).stem.casefold()}
                )
                if (
                    token in {target_path, target_name, target_stem, Path(target).stem.casefold()}
                    or scene_match
                ):
                    matched_items.append(item)

        if not matched_items:
            source_selectors.append(selector)
            continue

        scenes = {
            str(item.get("target_path", "")).replace("\\", "/").split("/")[2].casefold()
            for item in matched_items
            if len(str(item.get("target_path", "")).replace("\\", "/").split("/")) > 3
            and str(item.get("target_path", "")).replace("\\", "/").split("/")[1].casefold() == "scenes"
        }
        if "/" not in token and len(scenes) > 1:
            raise ValueError(
                f"Asset selector {selector!r} is ambiguous across scenes "
                f"({', '.join(sorted(scenes))}); use scene/asset."
            )
        for item in matched_items:
            item_id = str(item.get("id", ""))
            target = str(item.get("target_path", ""))
            if item_id and item_id not in selected_ids:
                selected_ids.append(item_id)
            if target and target not in source_selectors:
                source_selectors.append(target)
    return selected_ids, source_selectors


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--only-ids", default=os.environ.get("ONLY_IDS", ""))
    parser.add_argument("--commit-message", default=os.environ.get("COMMIT_MESSAGE", ""))
    parser.add_argument("--queue-file", default="game_assets/import_queue.json")
    parser.add_argument("--output", default="build/asset_selection.json")
    args = parser.parse_args()
    selectors = parse_asset_selectors(args.only_ids, args.commit_message)
    queue = {}
    queue_path = Path(args.queue_file)
    if queue_path.is_file():
        queue = json.loads(queue_path.read_text(encoding="utf-8"))
    selected_ids, source_selectors = select_queue_entries(queue, selectors)
    payload = {"selectors": selectors, "selected_ids": selected_ids, "source_selectors": source_selectors}
    output_path = Path(args.output)
    output_path.parent.mkdir(parents=True, exist_ok=True)
    output_path.write_text(json.dumps(payload, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
    output = os.environ.get("GITHUB_OUTPUT")
    if output:
        with open(output, "a", encoding="utf-8") as handle:
            handle.write(f"selected_ids={','.join(selected_ids)}\n")
            handle.write(f"source_selectors={','.join(source_selectors)}\n")
            handle.write(f"has_selection={'true' if selectors else 'false'}\n")
    print(json.dumps(payload, ensure_ascii=False))
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
