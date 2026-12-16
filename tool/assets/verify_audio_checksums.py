#!/usr/bin/env python3
"""Verify SHA-256 checksums and CC0 license presence for audio assets."""
from __future__ import annotations

import argparse
import hashlib
import json
import sys
from pathlib import Path

AUDIO_SUBDIRS = ("sfx", "music", "equipment")


def _resolve_license_file(root: Path, explicit: Path | None) -> Path:
    if explicit is not None:
        return explicit
    local_license = root / "sfx" / "PIXELARTVFX-CC0-LICENSE.txt"
    if local_license.is_file():
        return local_license
    legacy_license = Path("old_assets/audio/sfx/PIXELARTVFX-CC0-LICENSE.txt")
    if root == Path("game_assets/audio") and legacy_license.is_file():
        return legacy_license
    return local_license


def verify_audio_tree(
    root: Path = Path("game_assets/audio"),
    license_file: Path | None = None,
) -> list[str]:
    """Return a list of human-readable verification errors (empty means OK)."""
    errors: list[str] = []
    if not root.is_dir():
        return [f"Missing audio root directory: {root}"]

    resolved_license = _resolve_license_file(root, license_file)
    if not resolved_license.is_file() or resolved_license.stat().st_size == 0:
        errors.append(f"Missing or empty CC0 license file: {resolved_license}")

    found_records = 0
    for sub in AUDIO_SUBDIRS:
        sub_dir = root / sub
        meta_path = sub_dir / "assets_meta.json"
        if not meta_path.is_file():
            continue
        try:
            payload = json.loads(meta_path.read_text(encoding="utf-8"))
        except (OSError, UnicodeError, json.JSONDecodeError) as exc:
            errors.append(f"Invalid JSON in {meta_path}: {exc}")
            continue
        records = payload.get("audio")
        if not isinstance(records, list):
            errors.append(f"{meta_path}: 'audio' must be a list")
            continue
        for entry in records:
            found_records += 1
            if not isinstance(entry, dict):
                errors.append(f"{meta_path}: non-object entry in 'audio'")
                continue
            name = entry.get("file")
            expected = entry.get("sha256")
            if not isinstance(name, str) or not name:
                errors.append(f"{meta_path}: entry missing 'file'")
                continue
            if not isinstance(expected, str) or len(expected) != 64:
                errors.append(f"{meta_path} ({name}): missing/invalid 'sha256'")
                continue
            target = sub_dir / name
            if not target.is_file():
                errors.append(f"Missing audio file: {target}")
                continue
            actual = hashlib.sha256(target.read_bytes()).hexdigest()
            if actual != expected.lower():
                errors.append(
                    f"SHA-256 mismatch for {target}: expected {expected}, got {actual}"
                )

    if found_records == 0:
        errors.append(f"No audio metadata records found under {root}")
    return errors


def main(argv: list[str] | None = None) -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument(
        "--root",
        type=Path,
        default=Path("game_assets/audio"),
        help="Path to game_assets/audio directory",
    )
    args = parser.parse_args(argv)
    errors = verify_audio_tree(args.root)
    if errors:
        for err in errors:
            print(f"ERROR: {err}", file=sys.stderr)
        return 1
    sfx_count = (
        len(
            json.loads((args.root / "sfx" / "assets_meta.json").read_text()).get(
                "audio", []
            )
        )
        if (args.root / "sfx" / "assets_meta.json").is_file()
        else 0
    )
    music_count = (
        len(
            json.loads(
                (args.root / "music" / "assets_meta.json").read_text()
            ).get("audio", [])
        )
        if (args.root / "music" / "assets_meta.json").is_file()
        else 0
    )
    print(f"Audio SHA-256 check passed ({sfx_count} SFX + {music_count} music).")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
