#!/usr/bin/env python3
"""Resolve one scene's Drive manifest/summary pair into explicit image selectors."""
from __future__ import annotations

import argparse
import json
import re
from pathlib import Path, PurePosixPath
from typing import Any

IMAGE_EXTENSIONS = {".png", ".jpg", ".jpeg", ".webp"}


def _scene_id(value: Any) -> str:
    if not isinstance(value, str) or not re.fullmatch(r"[a-z0-9][a-z0-9_-]*", value):
        raise ValueError(f"Invalid scene_id {value!r}; use the exact lowercase scene identifier.")
    return value


def _one_file(directory: Path, filename: str) -> Path:
    matches = sorted(path for path in directory.rglob(filename) if path.is_file())
    if len(matches) != 1:
        raise ValueError(f"Expected exactly one {filename} in {directory}, found {len(matches)}")
    return matches[0]


def resolve_scene(root: str | Path, scene_id: str, docs_dir: str | Path | None = None) -> dict[str, Any]:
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
    declared_scene = _scene_id(manifest.get("scene_id") or manifest.get("scene"))
    if declared_scene != scene:
        raise ValueError(f"Requested scene {scene}, but manifest declares {declared_scene}")
    summary = summary_path.read_text(encoding="utf-8")
    if not summary.strip():
        raise ValueError(f"Scene summary is empty: {summary_path}")
    assets = manifest.get("assets")
    if not isinstance(assets, list) or not assets:
        raise ValueError(f"Scene {scene}: manifest must contain a non-empty assets array")
    selectors: list[str] = []
    seen: set[str] = set()
    for index, asset in enumerate(assets):
        if not isinstance(asset, dict):
            raise ValueError(f"Scene {scene}: assets[{index}] must be an object")
        target = asset.get("repo_target_path") or asset.get("repo_path") or asset.get("target_path")
        if not isinstance(target, str) or not target.strip():
            raise ValueError(f"Scene {scene}: assets[{index}] has no repo_target_path")
        normalized = target.replace("\\\\", "/")
        relative = PurePosixPath(normalized)
        if relative.is_absolute() or any(part in {"", ".", ".."} for part in relative.parts):
            raise ValueError(f"Unsafe asset target path: {target}")
        if (len(relative.parts) != 5 or relative.parts[:3] != ("game_assets", "scenes", scene)
                or relative.suffix.lower() not in IMAGE_EXTENSIONS or not relative.stem.endswith("_NEW")):
            raise ValueError(f"Asset target must be a *_NEW image inside game_assets/scenes/{scene}/<layer>/: {target}")
        source = (root_path / Path(*relative.parts[2:])).resolve()
        if not source.is_relative_to(root_path):
            raise ValueError(f"Asset target escapes root: {target}")
        if not source.is_file():
            raise ValueError(f"Declared scene source is missing after Drive sync: {source.relative_to(root_path)}")
        selector = source.relative_to(root_path).as_posix()
        if selector in seen:
            raise ValueError(f"Duplicate scene asset target: {target}")
        seen.add(selector)
        selectors.append(selector)
    return {
        "schema_version": 1,
        "scene_id": scene,
        "manifest": str(manifest_path),
        "summary": str(summary_path),
        "selectors": selectors,
    }


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--root", default="game_assets")
    parser.add_argument("--docs-dir", default=None)
    parser.add_argument("--scene-id", required=True)
    parser.add_argument("--output", default="build/scene_selection.json")
    args = parser.parse_args()
    result = resolve_scene(args.root, args.scene_id, args.docs_dir)
    output = Path(args.output)
    output.parent.mkdir(parents=True, exist_ok=True)
    output.write_text(json.dumps(result, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
    print(json.dumps(result, ensure_ascii=False, indent=2))
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
