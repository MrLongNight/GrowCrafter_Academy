#!/usr/bin/env python3
"""Build a review-safe audio manifest from AUDIO_NEEDS_MATRIX.md."""

from __future__ import annotations
import argparse
import json
import re
import sys
from pathlib import Path

ROW = re.compile(r"^\| `([^`]+)` \| (sfx|loop|ambience|ui|music|voice|media) \|.*?\| (P[0-2]-(?:MVP|Polish|Nice)) \| ([^|]+) \|", re.MULTILINE)

def read_cues(matrix: Path) -> list[dict[str, str]]:
    text = matrix.read_text(encoding="utf-8")
    cues = [{"id": m.group(1), "type": m.group(2), "priority": m.group(3), "inventory": m.group(4).strip()} for m in ROW.finditer(text)]
    if not cues: raise ValueError(f"{matrix}: no audio cue rows found")
    ids = [cue["id"] for cue in cues]
    if len(ids) != len(set(ids)): raise ValueError(f"{matrix}: duplicate sound_id")
    return cues

def build_manifest(matrix: Path, runtime_dir: Path, budget_bytes: int) -> dict[str, object]:
    if budget_bytes <= 0: raise ValueError("budget_bytes must be greater than zero")
    cues = read_cues(matrix)
    runtime_files = sorted(p for p in runtime_dir.rglob("*") if p.is_file() and p.name not in {".gitkeep", "audio_manifest.json"})
    invalid = [p for p in runtime_files if p.suffix.lower() != ".ogg"]
    oversized = [p for p in runtime_files if p.suffix.lower() == ".ogg" and p.stat().st_size > budget_bytes]
    if invalid: raise ValueError("runtime audio contains non-OGG files: " + ", ".join(map(str, invalid)))
    if oversized: raise ValueError("runtime OGG exceeds budget: " + ", ".join(map(str, oversized)))
    by_stem = {p.stem: p for p in runtime_files}
    entries = []
    for cue in cues:
        asset = by_stem.get(cue["id"].replace(".", "_"))
        entries.append({**cue, "file": asset.relative_to(runtime_dir).as_posix() if asset else None,
                        "bytes": asset.stat().st_size if asset else None, "status": "pending_approval"})
    return {"schemaVersion": 1, "budgetBytesPerFile": budget_bytes,
            "runtimeDirectory": runtime_dir.as_posix(), "cues": entries}

def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--matrix", type=Path, default=Path("docs/assets/AUDIO_NEEDS_MATRIX.md"))
    parser.add_argument("--runtime-dir", type=Path, default=Path("game_assets/runtime/audio"))
    parser.add_argument("--budget-bytes", type=int, required=True, help="maximum permitted size per runtime OGG; supply the project budget")
    parser.add_argument("--output", type=Path, default=Path("game_assets/runtime/audio/audio_manifest.json"))
    args = parser.parse_args()
    try: manifest = build_manifest(args.matrix, args.runtime_dir, args.budget_bytes)
    except (OSError, ValueError) as error:
        print(error, file=sys.stderr); return 2
    args.output.parent.mkdir(parents=True, exist_ok=True)
    args.output.write_text(json.dumps(manifest, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
    print(f"Built {len(manifest['cues'])} cues; all remain pending_approval.")
    return 0

if __name__ == "__main__": raise SystemExit(main())
