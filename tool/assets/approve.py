#!/usr/bin/env python3
"""Approve selected QA WebP frames and update their assets_meta.json records."""
from __future__ import annotations

import argparse
import datetime as dt
import hashlib
import json
import re
from pathlib import Path


QA_FILE = re.compile(r"^(?P<stem>.+)_QA\.webp$", re.I)


def _sha(path: Path) -> str:
    digest = hashlib.sha256()
    with path.open("rb") as handle:
        for chunk in iter(lambda: handle.read(1024 * 1024), b""):
            digest.update(chunk)
    return digest.hexdigest()


def _asset_name_from_qa_file(path: Path) -> str:
    stem = re.sub(r"_QA$", "", path.stem, flags=re.IGNORECASE)
    for marker in ("_trans_g", "_trans_f"):
        if marker in stem:
            return stem.split(marker, 1)[0]
    grid = re.fullmatch(r"(.+)_\d+_trans", stem, flags=re.IGNORECASE)
    if grid:
        return grid.group(1)
    for suffix in ("_trans", "_fulltrans", "_full", "_crop"):
        if stem.casefold().endswith(suffix):
            return stem[:-len(suffix)]
    return stem


def _resolve_files(root: Path, files: list[str] | None, scene: str | None,
                   asset: str | None) -> list[Path]:
    if files:
        resolved = []
        for value in files:
            candidate = Path(value)
            if candidate.is_absolute():
                raise ValueError(f"Approval path must be relative to game_assets/: {value}")
            path = (root / candidate).resolve()
            if not path.is_relative_to(root):
                raise ValueError(f"Approval path escapes game_assets/: {value}")
            resolved.append(path)
        return sorted(set(resolved), key=lambda path: path.as_posix().casefold())

    if not asset:
        raise ValueError("Provide --files or --asset.")
    token = asset.casefold()
    candidates = sorted(
        path for path in root.rglob("*_QA.webp")
        if path.is_file()
        and (not scene or (len(path.relative_to(root).parts) > 1
                           and path.relative_to(root).parts[1].casefold() == scene.casefold()))
        and _asset_name_from_qa_file(path).casefold() == token.removesuffix("_qa")
    )
    if not candidates:
        raise FileNotFoundError(f"No QA frame found for asset {asset!r}.")
    # A grouped sequence supersedes its legacy flat preview when both are present.
    # Return the grouped frames as one logical asset selection; multiple grouped
    # sequences remain ambiguous and must be selected explicitly.
    grouped = [
        path for path in candidates
        if re.search(r"_trans_g\\d+_f\\d+_QA$", path.stem, flags=re.IGNORECASE)
    ]
    if grouped:
        candidates = grouped
    if len(candidates) > 1:
        raise ValueError(
            f"Asset selector {asset!r} is ambiguous; use --scene or --files: "
            + ", ".join(path.relative_to(root).as_posix() for path in candidates)
        )
    return candidates


def approve_files(root: str | Path, files: list[str],
                  approved_at: str | None = None) -> dict[str, object]:
    """Rename QA files to OK only after a matching metadata record is found."""
    root = Path(root).resolve()
    timestamp = approved_at or dt.datetime.now().astimezone().replace(microsecond=0).isoformat()
    approved = []
    for source in _resolve_files(root, files, None, None):
        if not source.is_file():
            raise FileNotFoundError(source)
        match = QA_FILE.fullmatch(source.name)
        if not match:
            raise ValueError(f"Only *_QA.webp files can be approved: {source}")
        destination = source.with_name(match.group("stem") + "_OK.webp")
        if destination.exists():
            raise FileExistsError(f"Approved output already exists and will not be overwritten: {destination}")

        meta_path = source.parent / "assets_meta.json"
        try:
            meta = json.loads(meta_path.read_text(encoding="utf-8"))
        except (OSError, UnicodeError, json.JSONDecodeError) as exc:
            raise ValueError(f"Cannot read metadata for {source}: {exc}") from exc
        if not isinstance(meta, dict) or not isinstance(meta.get("assets"), list):
            raise ValueError(f"Invalid assets_meta.json structure: {meta_path}")
        record = next(
            (item for item in meta["assets"] if isinstance(item, dict) and item.get("file") == source.name),
            None,
        )
        if record is None:
            raise ValueError(f"No matching metadata record for {source.name} in {meta_path}")

        # Stage a complete metadata copy before changing the approved filename.
        updated_meta = dict(meta)
        updated_assets = [dict(item) if isinstance(item, dict) else item for item in meta["assets"]]
        index = next(i for i, item in enumerate(updated_assets)
                     if isinstance(item, dict) and item.get("file") == source.name)
        updated_assets[index].update({
            "file": destination.name,
            "status": "OK",
            "approval": "approved",
            "approved_at": timestamp,
            "sha256": _sha(source),
        })
        updated_meta["assets"] = updated_assets
        temp_meta = meta_path.with_name(meta_path.name + ".approve.tmp")
        temp_meta.write_text(json.dumps(updated_meta, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")

        source.rename(destination)
        try:
            temp_meta.replace(meta_path)
        except Exception:
            destination.rename(source)
            temp_meta.unlink(missing_ok=True)
            raise
        approved.append({
            "source": source.relative_to(root).as_posix(),
            "approved": destination.relative_to(root).as_posix(),
            "sha256": _sha(destination),
        })
    return {"approved": len(approved), "files": approved, "approved_at": timestamp}


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--root", default="game_assets")
    parser.add_argument("--files", nargs="+")
    parser.add_argument("--scene")
    parser.add_argument("--asset")
    parser.add_argument("--approved-at")
    args = parser.parse_args()
    root = Path(args.root).resolve()
    files = args.files
    if files is None:
        files = [
            path.relative_to(root).as_posix()
            for path in _resolve_files(root, None, args.scene, args.asset)
        ]
    result = approve_files(root, files, args.approved_at)
    print(f"Approved {result['approved']} asset frame(s).")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
