#!/usr/bin/env python3
"""Resolve a single scene's manifest/summary pair into a fail-closed image selector list."""
from __future__ import annotations
import argparse, json, re
from pathlib import Path, PurePosixPath

def resolve_scene(root: str | Path, scene_id: str, docs_dir: str | Path | None = None) -> dict:
    if not re.fullmatch(r"[a-z0-9][a-z0-9_-]*", scene_id or ""):
        raise ValueError(f"Invalid scene_id: {scene_id!r}")
    root = Path(root).resolve()
    bases = [Path(docs_dir).resolve()] if docs_dir else [root]
    def unique(name: str) -> Path:
        found = sorted(p for base in bases for p in base.rglob(name)
                       if p.is_file() and "_transfer_logs" not in p.parts and "_batches" not in p.parts)
        if len(found) != 1:
            raise ValueError(f"Expected exactly one {name}; found {len(found)}")
        return found[0]
    manifest_path = unique(f"{scene_id}_manifest.json")
    summary_path = unique(f"{scene_id}_summary.md")
    try:
        manifest = json.loads(manifest_path.read_text(encoding="utf-8"))
    except (OSError, UnicodeError, json.JSONDecodeError) as exc:
        raise ValueError(f"Cannot read scene manifest {manifest_path}: {exc}") from exc
    if not isinstance(manifest, dict) or manifest.get("scene_id") != scene_id:
        raise ValueError(f"Manifest scene_id must equal requested scene_id {scene_id!r}")
    if not summary_path.read_text(encoding="utf-8").strip():
        raise ValueError(f"Scene summary is empty: {summary_path}")
    assets = manifest.get("assets")
    if not isinstance(assets, list) or not assets:
        raise ValueError(f"Scene {scene_id}: manifest assets must be a non-empty array")
    selectors, seen = [], set()
    for item in assets:
        if not isinstance(item, dict):
            raise ValueError(f"Scene {scene_id}: every asset must be an object")
        target = item.get("repo_target_path")
        if not isinstance(target, str) or not target:
            raise ValueError(f"Scene {scene_id}: asset is missing repo_target_path")
        rel = PurePosixPath(target.replace("\\", "/"))
        if rel.is_absolute() or any(p in {"", ".", ".."} for p in rel.parts):
            raise ValueError(f"Unsafe manifest target: {target}")
        if len(rel.parts) != 5 or rel.parts[:3] != ("game_assets", "scenes", scene_id):
            raise ValueError(f"Asset target escapes scene {scene_id}: {target}")
        if not rel.name.endswith(("_NEW.png", "_NEW.jpg", "_NEW.jpeg", "_NEW.webp")):
            raise ValueError(f"Manifest target is not an image *_NEW source: {target}")
        key = rel.as_posix().casefold()
        if key in seen:
            raise ValueError(f"Duplicate manifest target: {target}")
        seen.add(key)
        if not (root.parent / rel).is_file():
            raise ValueError(f"Manifest source is missing: {target}")
        selectors.append(rel.relative_to(PurePosixPath("game_assets")).as_posix())
    return {"scene_id": scene_id, "manifest": str(manifest_path), "summary": str(summary_path),
            "asset_count": len(selectors), "selectors": selectors}

def main() -> int:
    p = argparse.ArgumentParser()
    p.add_argument("--root", default="game_assets")
    p.add_argument("--scene-id", required=True)
    p.add_argument("--docs-dir")
    p.add_argument("--output", default="build/scene_selection.json")
    a = p.parse_args()
    result = resolve_scene(a.root, a.scene_id, a.docs_dir)
    out = Path(a.output); out.parent.mkdir(parents=True, exist_ok=True)
    out.write_text(json.dumps(result, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
    print(f"Scene {a.scene_id}: {result['asset_count']} declared image sources selected.")
    return 0
if __name__ == "__main__":
    raise SystemExit(main())
