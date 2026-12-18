#!/usr/bin/env python3
"""Verify audio SHA-256 hashes and require explicit per-file provenance records."""
from __future__ import annotations
import argparse, hashlib, json, sys
from pathlib import Path

AUDIO_SUBDIRS = ("sfx", "music", "equipment", "scene-audio")

def verify_audio_tree(root: Path = Path("game_assets/audio"), license_file: Path | None = None) -> list[str]:
    errors: list[str] = []
    if not root.is_dir():
        return [f"Missing audio root directory: {root}"]
    resolved_license = license_file or root / "sfx" / "ORIGINAL-MVP-SFX-LICENSE.txt"
    if not resolved_license.is_file() or resolved_license.stat().st_size == 0:
        errors.append(f"Missing or empty audio license file: {resolved_license}")
    found_records = 0
    for sub in AUDIO_SUBDIRS:
        sub_dir = root / sub
        meta_path = sub_dir / "assets_meta.json"
        if not meta_path.is_file():
            continue
        try:
            records = json.loads(meta_path.read_text(encoding="utf-8")).get("audio")
        except (OSError, UnicodeError, json.JSONDecodeError) as exc:
            errors.append(f"Invalid JSON in {meta_path}: {exc}")
            continue
        if not isinstance(records, list):
            errors.append(f"{meta_path}: 'audio' must be a list")
            continue
        for entry in records:
            found_records += 1
            if not isinstance(entry, dict):
                errors.append(f"{meta_path}: non-object entry in 'audio'")
                continue
            name, expected = entry.get("file"), entry.get("sha256")
            if not isinstance(name, str) or not name:
                errors.append(f"{meta_path}: entry missing 'file'")
                continue
            provenance = entry.get("provenance") if sub in {"sfx", "equipment", "scene-audio"} else None
            if sub in {"sfx", "equipment", "scene-audio"} and not isinstance(provenance, dict):
                errors.append(f"{meta_path} ({name}): missing per-file provenance")
            elif sub in {"sfx", "equipment", "scene-audio"} and provenance.get("status") == "verified":
                required = ("source", "source_url", "creator", "license", "license_url")
                missing = [key for key in required if not provenance.get(key)]
                if missing:
                    errors.append(f"{meta_path} ({name}): verified provenance missing {', '.join(missing)}")
            elif sub in {"sfx", "equipment", "scene-audio"} and provenance.get("status") == "unresolved":
                if entry.get("status") == "OK" or name.endswith("_OK.ogg"):
                    errors.append(f"{meta_path} ({name}): unresolved provenance cannot be approved")
            elif sub in {"sfx", "equipment", "scene-audio"}:
                errors.append(f"{meta_path} ({name}): provenance status must be verified or unresolved")
            if not isinstance(expected, str) or len(expected) != 64:
                errors.append(f"{meta_path} ({name}): missing/invalid 'sha256'")
                continue
            target = sub_dir / name
            if not target.is_file():
                errors.append(f"Missing audio file: {target}")
                continue
            actual = hashlib.sha256(target.read_bytes()).hexdigest()
            if actual != expected.lower():
                errors.append(f"SHA-256 mismatch for {target}: expected {expected}, got {actual}")
    if found_records == 0:
        errors.append(f"No audio metadata records found under {root}")
    return errors

def main(argv: list[str] | None = None) -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--root", type=Path, default=Path("game_assets/audio"))
    args = parser.parse_args(argv)
    errors = verify_audio_tree(args.root)
    if errors:
        for err in errors:
            print(f"ERROR: {err}", file=sys.stderr)
        return 1
    sfx_count = len(json.loads((args.root / "sfx" / "assets_meta.json").read_text()).get("audio", [])) if (args.root / "sfx" / "assets_meta.json").is_file() else 0
    music_count = len(json.loads((args.root / "music" / "assets_meta.json").read_text()).get("audio", [])) if (args.root / "music" / "assets_meta.json").is_file() else 0
    print(f"Audio SHA-256 and provenance-record structure check passed ({sfx_count} SFX + {music_count} music). Unresolved provenance remains blocked; this check does not grant listening approval.")
    return 0

if __name__ == "__main__":
    raise SystemExit(main())
