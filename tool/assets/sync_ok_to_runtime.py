#!/usr/bin/env python3
"""Mirror approved WebP/OGG assets and all resolved integration metadata into Flutter bundle under game_assets/runtime/."""
from __future__ import annotations

import argparse
import hashlib
import json
import re
import shutil
import subprocess
from pathlib import Path
from typing import Any

APPROVED = re.compile(r"^(?P<stem>.+)_OK\.(?P<ext>webp|ogg)$", re.I)


def _sha(path: str | Path) -> str:
    digest = hashlib.sha256()
    with Path(path).open("rb") as handle:
        for chunk in iter(lambda: handle.read(1024 * 1024), b""):
            digest.update(chunk)
    return digest.hexdigest()


def _runtime_rel(source_rel: str | Path) -> Path | None:
    parts = Path(source_rel).parts
    if not parts or parts[0] not in {"scenes", "sprites", "audio"}:
        return None
    match = APPROVED.fullmatch(Path(source_rel).name)
    if not match:
        return None
    return Path(*parts[:-1]) / (match.group("stem") + "." + match.group("ext").lower())


def _check_pubspec(pubspec: str | Path) -> None:
    text = Path(pubspec).read_text(encoding="utf-8")
    required = ("game_assets/runtime/scenes/", "game_assets/runtime/sprites/", "game_assets/runtime/audio/", "game_assets/runtime/data/", "game_assets/runtime/content/")
    missing = [entry for entry in required if entry not in text]
    if missing:
        raise RuntimeError("pubspec.yaml missing runtime asset declarations: " + ", ".join(missing))
    if "old_assets/" in text:
        raise RuntimeError("old_assets/ must never be bundled by Flutter")


def _metadata_record(source: Path) -> dict[str, Any] | None:
    metadata_path = source.parent / "assets_meta.json"
    if not metadata_path.is_file():
        return None
    try:
        metadata = json.loads(metadata_path.read_text(encoding="utf-8"))
    except (OSError, UnicodeError, json.JSONDecodeError) as exc:
        raise RuntimeError(f"Cannot read {metadata_path}: {exc}") from exc
    if not isinstance(metadata, dict):
        raise RuntimeError(f"Invalid metadata root in {metadata_path}")
    collection = "audio" if source.suffix.lower() == ".ogg" else "assets"
    records = metadata.get(collection, [])
    if not isinstance(records, list):
        raise RuntimeError(f"{metadata_path}: {collection} must be an array")
    return next(
        (record for record in records
         if isinstance(record, dict) and Path(str(record.get("file", ""))).name == source.name),
        None,
    )


def _runtime_metadata(record: dict[str, Any] | None) -> dict[str, Any]:
    if not isinstance(record, dict):
        return {"approval": "unknown"}
    sequence = record.get("sequence") if isinstance(record.get("sequence"), dict) else {}
    resolved = record.get("integration_resolved")
    if not isinstance(resolved, dict):
        resolved = {}
    anchor_source = record.get("anchor_source")
    if anchor_source is None:
        anchor_source = resolved.get("anchor_source")
    anchor_applied = record.get("anchor_applied")
    if anchor_applied is None:
        anchor_applied = record.get("anchor")
    blend_mode = record.get("blend_mode")
    if blend_mode is None:
        blend_mode = resolved.get("blend_mode")
    layer = record.get("layer")
    if layer is None:
        layer = resolved.get("layer")
    background = record.get("background")
    if background is None:
        background = resolved.get("background")
    fps = record.get("fps")
    if fps is None:
        fps = sequence.get("fps")
    playback = record.get("playback")
    if playback is None:
        playback = sequence.get("playback")
    frames = record.get("frames")
    if frames is None:
        frames = sequence.get("frames_per_sequence")
    values = {
        "integrationResolved": record.get("integration_resolved"),
        "sequence": record.get("sequence"),
        "anchor": anchor_applied,
        "anchorSource": anchor_source,
        "anchorApplied": anchor_applied,
        "blendMode": blend_mode,
        "layer": layer,
        "fps": fps,
        "playback": playback,
        "frames": frames,
        "framesPerSequence": sequence.get("frames_per_sequence"),
        "background": background,
        "approval": record.get("approval", "approved" if record.get("status") == "OK" else "unknown"),
        "approvedAt": record.get("approved_at"),
        "supersedesOk": record.get("supersedes_ok"),
    }
    if record.get("display_width_px") is not None:
        values["displayWidthPx"] = record.get("display_width_px")
    if record.get("display_height_px") is not None:
        values["displayHeightPx"] = record.get("display_height_px")
    if record.get("visible_width_px") is not None and record.get("visible_height_px") is not None:
        if record.get("w") is not None:
            values["canvasWidth"] = record.get("w")
        if record.get("h") is not None:
            values["canvasHeight"] = record.get("h")
        values["visibleWidth"] = record.get("visible_width_px")
        values["visibleHeight"] = record.get("visible_height_px")
    # Keep explicit null values: null means "known to be unspecified", not "field absent".
    return values


def sync(
    root="game_assets",
    runtime="game_assets/runtime",
    pubspec="pubspec.yaml",
    manifest=None,
    run_check=True,
    strict=False,
    scene_ids: list[str] | None = None,
):
    root = Path(root).resolve()
    runtime = Path(runtime).resolve()
    if not root.is_dir():
        raise FileNotFoundError(root)
    manifest = Path(manifest).resolve() if manifest else runtime / "manifest.json"
    _check_pubspec(pubspec)

    selected_scenes = set(scene_ids) if scene_ids is not None else None
    if selected_scenes is not None and any(not scene_id or "/" in scene_id or "\\\\" in scene_id for scene_id in selected_scenes):
        raise ValueError("Scene IDs must be non-empty folder names.")

    def in_scope(source_rel: str) -> bool:
        return selected_scenes is None or any(
            source_rel.startswith(f"scenes/{scene_id}/") for scene_id in selected_scenes
        )

    staged = []
    warnings = []
    strict_errors = []
    for category in ("scenes", "sprites", "audio"):
        base = root / category
        if not base.exists():
            continue
        for source in sorted(base.rglob("*")):
            if not source.is_file():
                continue
            source_rel = source.relative_to(root).as_posix()
            if not in_scope(source_rel):
                continue
            dest_rel = _runtime_rel(source_rel)
            if dest_rel is None:
                continue
            metadata_record = _metadata_record(source)
            if metadata_record is None:
                warning = f"approved source has no matching asset metadata record in assets_meta.json: {source_rel}"
                warnings.append(warning)
                if strict:
                    strict_errors.append(warning)
                runtime_metadata = {"approval": "unknown"}
            else:
                approval = metadata_record.get("approval")
                if approval == "stale" or metadata_record.get("status") == "stale":
                    warning = f"stale approval detected for runtime source: {source_rel}"
                    warnings.append(warning)
                    if strict:
                        strict_errors.append(warning)
                runtime_metadata = _runtime_metadata(metadata_record)
            staged.append((source, runtime / dest_rel, source_rel, dest_rel.as_posix(), runtime_metadata))

    if strict_errors:
        raise RuntimeError("Strict runtime manifest validation failed:\n" + "\n".join(strict_errors))

    destinations = {}
    for source, destination, source_rel, dest_rel, metadata in staged:
        digest = _sha(source)
        if dest_rel in destinations and destinations[dest_rel] != digest:
            raise RuntimeError(f"Two approved sources map to {dest_rel}")
        destinations[dest_rel] = digest

    try:
        runtime_relative = runtime.relative_to(root.parent)
    except ValueError:
        runtime_relative = Path(runtime.name)
    runtime_prefix = runtime_relative.as_posix().rstrip("/") + "/"

    if manifest.is_file():
        try:
            data = json.loads(manifest.read_text(encoding="utf-8"))
        except (OSError, UnicodeError, json.JSONDecodeError) as exc:
            raise RuntimeError(f"Cannot read runtime manifest {manifest}: {exc}") from exc
    else:
        data = {"schemaVersion": 3, "project": "GrowCrafter Academy", "assets": []}
    if not isinstance(data, dict):
        raise RuntimeError(f"Runtime manifest root must be an object: {manifest}")
    if not isinstance(data.get("assets", []), list):
        raise RuntimeError(f"Runtime manifest assets must be an array: {manifest}")
    data["schemaVersion"] = 3
    data.setdefault("project", "GrowCrafter Academy")

    previous_managed = [
        item for item in data["assets"]
        if isinstance(item, dict) and item.get("managedBy") == "game_assets_sync"
    ]
    desired_files = {dest_rel for _, _, _, dest_rel, _ in staged}
    for previous in previous_managed:
        relative = previous.get("file", "")
        source_file = previous.get("sourceFile")
        if selected_scenes is not None:
            if isinstance(source_file, str) and source_file:
                if not in_scope(source_file):
                    continue
            elif not (
                isinstance(relative, str) and any(
                    relative.startswith(f"{runtime_prefix}scenes/{scene_id}/")
                    for scene_id in selected_scenes
                )
            ):
                continue
        if isinstance(relative, str) and relative.startswith(runtime_prefix):
            stale = root.parent / relative
            if relative[len(runtime_prefix):] not in desired_files and stale.is_file():
                stale.unlink()

    data["assets"] = [
        item for item in data["assets"]
        if not isinstance(item, dict)
        or item.get("managedBy") != "game_assets_sync"
        or not (
            in_scope(str(item.get("sourceFile", "")))
            if item.get("sourceFile")
            else selected_scenes is None or (
                isinstance(item.get("file"), str) and any(
                    item["file"].startswith(f"{runtime_prefix}scenes/{scene_id}/")
                    for scene_id in selected_scenes
                )
            )
        )
    ]
    for source, destination, source_rel, dest_rel, runtime_metadata in staged:
        destination.parent.mkdir(parents=True, exist_ok=True)
        shutil.copy2(source, destination)
        item_id = re.sub(
            r"[^a-z0-9]+", "_",
            Path(dest_rel).with_suffix("").as_posix().lower()
        ).strip("_")
        category = Path(dest_rel).parts[0]
        role = category[:-1] if category.endswith("s") else category
        manifest_item = {
            "id": item_id,
            "file": (runtime_relative / Path(dest_rel)).as_posix(),
            "status": "stale" if runtime_metadata.get("approval") == "stale" else "approved",
            "managedBy": "game_assets_sync",
            "source": "game_assets",
            "sourceFile": source_rel,
            "role": role,
            "sha256": _sha(destination),
            "licenseVerified": False,
        }
        manifest_item.update(runtime_metadata)
        data["assets"].append(manifest_item)

        if runtime_metadata.get("approval") in {"unknown", "stale"}:
            print(f"::warning::{next((value for value in warnings if source_rel in value), f'Approval metadata incomplete: {source_rel}')}")

    manifest.parent.mkdir(parents=True, exist_ok=True)
    manifest.write_text(json.dumps(data, indent=2, ensure_ascii=False) + "\n", encoding="utf-8")

    if run_check:
        dart = shutil.which("dart")
        if dart:
            subprocess.run([dart, "run", "tool/check.dart"], check=True)
        else:
            print("WARNING: dart not found; pubspec compatibility was checked, tool/check.dart was not executed.")
    for warning in warnings:
        print(f"WARNING: {warning}")
    print(f"Synchronized {len(staged)} approved asset(s) to {runtime}.")
    return len(staged)


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--root", default="game_assets")
    parser.add_argument("--runtime", default="game_assets/runtime")
    parser.add_argument("--pubspec", default="pubspec.yaml")
    parser.add_argument("--manifest")
    parser.add_argument("--skip-dart-check", action="store_true")
    parser.add_argument("--strict", action="store_true", help="Reject missing or stale asset metadata")
    parser.add_argument("--scene-ids", nargs="+", help="Synchronize only these scene folders; preserve all other runtime assets")
    args = parser.parse_args()
    sync(args.root, args.runtime, args.pubspec, args.manifest, not args.skip_dart_check, args.strict, args.scene_ids)
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
