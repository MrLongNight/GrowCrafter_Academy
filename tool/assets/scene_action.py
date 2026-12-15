#!/usr/bin/env python3
"""Resolve one scene's Drive manifest/summary pair into explicit image selectors."""
from __future__ import annotations

import argparse
import json
import re
from pathlib import Path, PurePosixPath
from typing import Any

from scene_registry import validate_scene_id

IMAGE_EXTENSIONS = {".png", ".jpg", ".jpeg", ".webp"}


def _scene_id(value: Any) -> str:
    return validate_scene_id(value)


def _canonicalize_legacy_target(target: str, scene: str, legacy_slug: str | None) -> tuple[str, bool]:
    """Rewrite a declared legacy scene folder only when scene_id is authoritative."""
    if not legacy_slug or legacy_slug == scene:
        return target, False
    if not re.fullmatch(r"[a-z0-9][a-z0-9_-]*", legacy_slug):
        raise ValueError(f"Invalid legacy scene slug: {legacy_slug!r}")
    normalized = target.replace("\\", "/")
    legacy_prefix = f"game_assets/scenes/{legacy_slug}/"
    canonical_prefix = f"game_assets/scenes/{scene}/"
    if normalized.startswith(legacy_prefix):
        return canonical_prefix + normalized[len(legacy_prefix):], True
    return normalized, False


def _one_file(directory: Path, filename: str) -> Path:
    matches = sorted(path for path in directory.rglob(filename) if path.is_file())
    if len(matches) != 1:
        raise ValueError(f"Expected exactly one {filename} in {directory}, found {len(matches)}")
    return matches[0]


def _resolve_source(root_path: Path, relative: PurePosixPath, target: str) -> tuple[Path, str | None]:
    """Find the declared source; tolerate a different image extension with the same stem.

    Manifests may declare ``*.png`` while the transfer mapping stores the Drive JPEG as
    ``*.jpg``. The rest of the pipeline already matches sources by stem, so the scene
    action must not reject the manifest for that alone. Exactly one alternative is
    accepted; several alternatives are ambiguous and rejected.
    """
    exact = (root_path / Path(*relative.parts[1:])).resolve()
    if not exact.is_relative_to(root_path):
        raise ValueError(f"Asset target escapes root: {target}")
    if exact.is_file():
        return exact, None
    alternatives: list[Path] = []
    if exact.parent.is_dir():
        wanted = exact.stem.casefold()
        alternatives = sorted(
            path for path in exact.parent.iterdir()
            if path.is_file()
            and path.stem.casefold() == wanted
            and path.suffix.lower() in IMAGE_EXTENSIONS
        )
    if len(alternatives) == 1:
        found = alternatives[0]
        return found.resolve(), (
            f"Manifest declares {relative.name} but the transferred source is {found.name}; "
            "using the existing source with the same stem."
        )
    if len(alternatives) > 1:
        names = ", ".join(path.name for path in alternatives)
        raise ValueError(f"Ambiguous source for declared target {target}: {names}")
    raise ValueError(f"Declared scene source is missing after Drive sync: {exact.relative_to(root_path)}")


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
    legacy_slug = manifest.get("scene") if isinstance(manifest.get("scene_id"), str) else None
    summary = summary_path.read_text(encoding="utf-8")
    if not summary.strip():
        raise ValueError(f"Scene summary is empty: {summary_path}")
    assets = manifest.get("assets")
    if not isinstance(assets, list) or not assets:
        raise ValueError(f"Scene {scene}: manifest must contain a non-empty assets array")
    selectors: list[str] = []
    sources: list[dict[str, Any]] = []
    warnings: list[str] = []
    seen: set[str] = set()
    seen_stems: set[str] = set()
    for index, asset in enumerate(assets):
        if not isinstance(asset, dict):
            raise ValueError(f"Scene {scene}: assets[{index}] must be an object")
        target = asset.get("repo_target_path") or asset.get("repo_path") or asset.get("target_path")
        if not isinstance(target, str) or not target.strip():
            raise ValueError(f"Scene {scene}: assets[{index}] has no repo_target_path")
        normalized, legacy_path = _canonicalize_legacy_target(target, scene, legacy_slug)
        if legacy_path and not any("normalized legacy scene path prefix" in warning for warning in warnings):
            warnings.append(
                f"{scene}: normalized legacy scene path prefix from "
                f"game_assets/scenes/{legacy_slug}/ to game_assets/scenes/{scene}/."
            )
        relative = PurePosixPath(normalized)
        if relative.is_absolute() or any(part in {"", ".", ".."} for part in relative.parts):
            raise ValueError(f"Unsafe asset target path: {target}")
        if (len(relative.parts) != 5 or relative.parts[:3] != ("game_assets", "scenes", scene)
                or relative.suffix.lower() not in IMAGE_EXTENSIONS or not relative.stem.endswith("_NEW")):
            raise ValueError(f"Asset target must be a *_NEW image inside game_assets/scenes/{scene}/<layer>/: {target}")
        stem_key = relative.with_suffix("").as_posix().casefold()
        if stem_key in seen_stems:
            raise ValueError(f"Duplicate scene asset target: {target}")
        seen_stems.add(stem_key)
        source, warning = _resolve_source(root_path, relative, target)
        selector = source.relative_to(root_path).as_posix()
        if selector in seen:
            raise ValueError(f"Duplicate scene asset target: {target}")
        seen.add(selector)
        selectors.append(selector)
        sources.append({
            "id": asset.get("id"),
            "declared": relative.as_posix(),
            "resolved": f"game_assets/{selector}",
            "extension_mismatch": warning is not None,
        })
        if warning:
            warnings.append(f"{asset.get('id') or relative.name}: {warning}")
    return {
        "schema_version": 2,
        "scene_id": scene,
        "manifest": str(manifest_path),
        "summary": str(summary_path),
        "selectors": selectors,
        "sources": sources,
        "warnings": warnings,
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
    for warning in result["warnings"]:
        print(f"::warning::{warning}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
