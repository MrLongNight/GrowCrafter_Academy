#!/usr/bin/env python3
"""Import and validate per-scene JSON/Markdown transfer document pairs."""
from __future__ import annotations
import argparse, json, re, shutil
from pathlib import Path, PurePosixPath
from typing import Any


def _safe_scene(value: Any) -> str:
    if not isinstance(value, str) or not re.fullmatch(r"[a-z0-9][a-z0-9_-]*", value):
        raise ValueError(f"Invalid scene identifier: {value!r}")
    return value


def _target(item: dict[str, Any], scene: str) -> str:
    value = item.get("repo_target_path") or item.get("repo_path") or item.get("target_path")
    if not isinstance(value, str) or not value:
        raise ValueError(f"Scene {scene}: asset entry has no repo target path: {item.get('id', item.get('index', '?'))}")
    path = PurePosixPath(value.replace("\\", "/"))
    if path.is_absolute() or any(p in {"", ".", ".."} for p in path.parts):
        raise ValueError(f"Unsafe asset target path: {value}")
    if len(path.parts) < 4 or path.parts[:2] != ("game_assets", "scenes") or path.parts[2] != scene:
        raise ValueError(f"Asset target must remain inside game_assets/scenes/{scene}/: {value}")
    return path.as_posix()


def import_scene_documents(source_dir: str | Path, root: str | Path) -> dict[str, Any]:
    source_dir, root = Path(source_dir), Path(root)
    manifests = sorted(p for p in source_dir.rglob("*.json") if "manifest" in p.name.lower())
    imported, errors = [], []
    seen_scenes = set()
    for manifest_path in manifests:
        try:
            data = json.loads(manifest_path.read_text(encoding="utf-8"))
            if not isinstance(data, dict):
                raise ValueError("Manifest root must be a JSON object")
            scene = _safe_scene(data.get("scene"))
            if scene in seen_scenes:
                raise ValueError(f"Multiple manifests found for scene {scene}")
            seen_scenes.add(scene)
            entries = data.get("assets")
            if not isinstance(entries, list) or not entries:
                raise ValueError(f"Scene {scene}: manifest must contain a non-empty assets array")
            if any(not isinstance(item, dict) for item in entries):
                raise ValueError(f"Scene {scene}: every assets entry must be an object")
            targets = [_target(item, scene) for item in entries]
            if len(set(targets)) != len(targets):
                raise ValueError(f"Scene {scene}: duplicate asset target paths")
            candidates = [p for p in source_dir.rglob("*.md") if scene in p.name.lower()]
            if len(candidates) != 1:
                raise ValueError(f"Scene {scene}: expected exactly one paired Markdown guide, found {len(candidates)}")
            guide_path = candidates[0]
            guide = guide_path.read_text(encoding="utf-8")
            if not guide.strip():
                raise ValueError(f"Scene {scene}: Markdown guide is empty")
            scene_dir = root / "scenes" / scene
            scene_dir.mkdir(parents=True, exist_ok=True)
            # Preserve both source documents byte-for-byte; the index exposes their metadata to tooling.
            shutil.copy2(manifest_path, scene_dir / "ASSET_MANIFEST.json")
            shutil.copy2(guide_path, scene_dir / "INTEGRATION_GUIDE.md")
            index = {
                "schema_version": 1, "scene": scene,
                "source_manifest": manifest_path.name, "source_guide": guide_path.name,
                "asset_count": len(entries),
                "assets": [
                    {"target_path": target, "layer": item.get("layer"), "mode": item.get("mode"),
                     "size_class": item.get("size_class"), "columns": item.get("columns"),
                     "rows": item.get("rows"), "frame_count": item.get("frame_count"),
                     "background": item.get("background"), "blend_mode": item.get("blend_mode"),
                     "anchor": item.get("anchor"), "change_type": item.get("change_type"),
                     "replaces_or_extends": item.get("replaces_or_extends"),
                     "description": item.get("description"),
                     "cells_or_frames": item.get("cells_or_frames")}
                    for target, item in zip(targets, entries)
                ],
                "scene_metadata": {k: v for k, v in data.items() if k != "assets"},
                "guide": "INTEGRATION_GUIDE.md",
            }
            (scene_dir / "ASSET_IMPORT_INDEX.json").write_text(
                json.dumps(index, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
            imported.append({"scene": scene, "assets": len(entries),
                             "manifest": manifest_path.name, "guide": guide_path.name})
        except Exception as exc:
            errors.append(f"{manifest_path}: {type(exc).__name__}: {exc}")
    if not manifests:
        raise RuntimeError(f"No scene manifests found in {source_dir}")
    if errors:
        raise RuntimeError("Scene document import failed:\n" + "\n".join(errors))
    return {"scenes": imported, "scene_count": len(imported),
            "asset_entries": sum(x["assets"] for x in imported)}


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--source-dir", default="build/drive-transfer")
    parser.add_argument("--root", default="game_assets")
    args = parser.parse_args()
    result = import_scene_documents(args.source_dir, args.root)
    for scene in result["scenes"]:
        print(f"Imported scene documents: {scene['scene']} ({scene['assets']} asset entries)")
    print(f"Scene document import complete: {result['scene_count']} scenes, {result['asset_entries']} asset entries")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
