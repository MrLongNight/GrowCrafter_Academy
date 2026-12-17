#!/usr/bin/env python3
"""Promote one QA-passed character set into the approved Flutter runtime bundle."""
from __future__ import annotations

import argparse
import json
import re
import subprocess
from datetime import datetime, timezone
from pathlib import Path

QA_FILE = re.compile(r"^(.+)_trans_QA\.webp$", re.I)


def promote(root: Path, character_id: str) -> int:
    folder = root / "sprites" / "characters" / character_id
    manifest_path = folder / f"{character_id}_manifest.json"
    if not manifest_path.is_file():
        raise FileNotFoundError(f"Character manifest missing: {manifest_path}")
    manifest = json.loads(manifest_path.read_text(encoding="utf-8-sig"))
    expected = int(manifest.get("total_cells", 0))
    qa_files = sorted(folder.glob("*_trans_QA.webp"))
    if expected <= 0 or len(qa_files) != expected:
        raise RuntimeError(f"Expected {expected} QA frames, found {len(qa_files)}.")
    renamed = []
    for source in qa_files:
        target = source.with_name(QA_FILE.sub(r"\1_trans_OK.webp", source.name))
        if target.exists():
            raise FileExistsError(f"Refusing to overwrite approved asset: {target.name}")
        renamed.append((source, target))
    for source, target in renamed:
        source.rename(target)

    approved_at = datetime.now(timezone.utc).isoformat(timespec="seconds")
    metadata = {
        "assets": [
            {
                "file": target.name,
                "status": "OK",
                "approval": "approved",
                "approved_at": approved_at,
                "role": "character_sprite",
                "character_id": character_id,
            }
            for _, target in renamed
        ],
        "audio": [],
    }
    (folder / "assets_meta.json").write_text(
        json.dumps(metadata, ensure_ascii=False, indent=2) + "\n", encoding="utf-8"
    )
    return len(renamed)


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--character-id", required=True)
    parser.add_argument("--root", default="game_assets")
    args = parser.parse_args()
    root = Path(args.root).resolve()
    count = promote(root, args.character_id)
    subprocess.run(
        ["python", "tool/assets/sync_ok_to_runtime.py", "--root", str(root),
         "--runtime", str(root / "runtime"), "--pubspec", "pubspec.yaml", "--skip-dart-check", "--strict"],
        check=True,
    )
    print(f"Approved and synchronized {count} character sprites for {args.character_id}.")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
