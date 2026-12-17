#!/usr/bin/env python3
"""Import the dedicated Google Drive character collection into game_assets/sprites/characters."""
from __future__ import annotations

import argparse
import json
import shutil
from pathlib import Path
from typing import Any

CHARACTER_FOLDER_ID = "1iUgH2i9TgAEozKHTK5uWMHa5-fWDTb7E"
CHARACTER_FOLDERS = tuple(
    [f"C{i:02d}_character-male" for i in range(1, 6)]
    + [f"C{i:02d}_character-female" for i in range(1, 6)]
)


def validate_character_root(source_root: str | Path, character_id: str | None = None) -> dict[str, int]:
    """Validate all ten canonical folders and return their regular-file counts."""
    source = Path(source_root).resolve()
    if not source.is_dir():
        raise ValueError(f"Character source directory does not exist: {source_root}")
    if character_id is not None and character_id not in CHARACTER_FOLDERS:
        raise ValueError(f"Unknown character ID: {character_id}")
    counts: dict[str, int] = {}
    selected_folders = (character_id,) if character_id else CHARACTER_FOLDERS
    for folder in selected_folders:
        directory = source / folder if (source / folder).is_dir() else source if character_id else source / folder
        if not directory.is_dir():
            raise ValueError(f"Missing required character folder: {folder}")
        paths = list(directory.rglob("*"))
        if any(path.is_symlink() for path in paths):
            raise ValueError(f"Symlinks are not allowed in character folder: {folder}")
        files = [path for path in paths if path.is_file()]
        if not files:
            raise ValueError(f"Character folder is empty: {folder}")
        counts[folder] = len(files)
    return counts


def import_character_tree(source_root: str | Path, game_assets_root: str | Path,
                          *, dry_run: bool = False, character_id: str | None = None) -> dict[str, Any]:
    """Copy the ten character folders without touching scenes or other asset categories."""
    source = Path(source_root).resolve()
    counts = validate_character_root(source, character_id)
    selected_folders = (character_id,) if character_id else CHARACTER_FOLDERS
    target_root = Path(game_assets_root).resolve() / "sprites" / "characters"
    copied = unchanged = 0
    for folder in selected_folders:
        src_dir = source / folder if (source / folder).is_dir() else source if character_id else source / folder
        for src in sorted(src_dir.rglob("*")):
            if not src.is_file():
                continue
            dst = target_root / folder / src.relative_to(src_dir)
            if dst.exists():
                if not dst.is_file() or src.read_bytes() != dst.read_bytes():
                    raise ValueError(f"Refusing to overwrite different character asset: {dst}")
                unchanged += 1
                continue
            copied += 1
            if not dry_run:
                dst.parent.mkdir(parents=True, exist_ok=True)
                shutil.copy2(src, dst)
    return {
        "source": str(source),
        "destination": str(target_root),
        "characters": counts,
        "copied": copied,
        "unchanged": unchanged,
        "dry_run": dry_run,
    }


def locate_character_root(download_dir: str | Path, character_id: str | None = None) -> Path:
    """Find the downloaded collection root, allowing the selected folder to be nested."""
    root = Path(download_dir).resolve()
    required = (character_id,) if character_id else CHARACTER_FOLDERS
    directories = [root, *[p for p in root.rglob("*") if p.is_dir()]]
    candidates = [
        candidate for candidate in directories
        if all((candidate / folder).is_dir() for folder in required)
    ]
    if len(candidates) == 1:
        return candidates[0]
    if character_id:
        selected = [
            directory for directory in directories
            if directory.name == character_id
            and any(path.is_file() for path in directory.rglob("*"))
        ]
        if len(selected) == 1:
            return selected[0].parent
        # Some Drive folders contain the selected character's files directly,
        # without a wrapping Cxx_character-* directory.
        if any(path.is_file() for path in root.rglob("*")):
            return root
    observed = [str(path.relative_to(root)) or '.' for path in directories]
    raise ValueError(
        f"Could not locate character folder(s) {", ".join(required)} in the Drive download. "
        f"Found directories: {", ".join(observed[:80]) or "(none)"}."
    )

def sync_character_assets(folder_id: str, game_assets_root: str | Path,
                          workdir: str | Path, report_path: str | Path,
                          *, dry_run: bool = False, character_id: str | None = None) -> dict[str, Any]:
    """Download only the supplied Drive folder, validate it, and import the character tree."""
    if not folder_id or not folder_id.strip():
        raise ValueError("A Google Drive character folder ID is required.")
    work = Path(workdir).resolve()
    if work.exists():
        shutil.rmtree(work)
    work.mkdir(parents=True, exist_ok=True)
    import gdown
    downloaded = gdown.download_folder(
        url=f"https://drive.google.com/drive/folders/{folder_id}",
        output=str(work),
        quiet=False,
        use_cookies=True,
        retries=3,
    )
    if downloaded is None:
        raise RuntimeError("Google Drive character folder download returned no files.")
    source_root = locate_character_root(work, character_id)
    result = import_character_tree(source_root, game_assets_root, dry_run=dry_run, character_id=character_id)
    result["drive_folder_id"] = folder_id
    result["downloaded_items"] = len(downloaded)
    report = Path(report_path)
    report.parent.mkdir(parents=True, exist_ok=True)
    report.write_text(json.dumps(result, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
    return result


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--folder-id", default=CHARACTER_FOLDER_ID)
    parser.add_argument("--root", default="game_assets")
    parser.add_argument("--workdir", default="build/character-drive-transfer")
    parser.add_argument("--report", default="build/character-import-report.json")
    parser.add_argument("--character-id", choices=CHARACTER_FOLDERS, help="Import only this character folder.")
    parser.add_argument("--dry-run", action="store_true")
    args = parser.parse_args()
    result = sync_character_assets(args.folder_id, args.root, args.workdir, args.report, dry_run=args.dry_run, character_id=args.character_id)
    print(json.dumps(result, ensure_ascii=False, indent=2))
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
