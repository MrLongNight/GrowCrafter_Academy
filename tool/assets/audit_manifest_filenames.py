#!/usr/bin/env python3
"""Read-only filename and manifest audit for uploaded asset folders."""
from __future__ import annotations

import argparse
import json
import re
from pathlib import Path
from typing import Any

TIMESTAMP_FILENAME = re.compile(r"^\d+\.(?:jpg|png)$", re.IGNORECASE)
IMAGE_SUFFIXES = {".jpg", ".jpeg", ".png"}


def _manifest_assets(data: Any) -> list[dict[str, Any]]:
    if isinstance(data, list):
        assets = data
    elif isinstance(data, dict):
        assets = data.get("assets")
    else:
        assets = None
    if not isinstance(assets, list):
        raise ValueError("manifest must contain an 'assets' array")
    if any(not isinstance(item, dict) for item in assets):
        raise ValueError("every manifest asset must be an object")
    return assets


def _expected_filename(asset: dict[str, Any]) -> str | None:
    keys = (
        "filename",
        "source_filename",
        "drive_filename",
        "repo_target_path",
        "repo_path",
    )
    for key in keys:
        value = asset.get(key)
        if isinstance(value, str) and value.strip():
            return Path(value.replace("\\", "/")).name
    return None


def audit_folder(asset_dir: Path, manifest_path: Path) -> dict[str, Any]:
    """Compare direct image files with manifest filenames without mutations."""
    data = json.loads(manifest_path.read_text(encoding="utf-8"))
    assets = _manifest_assets(data)
    expected: set[str] = set()
    missing_names: list[str] = []
    for index, asset in enumerate(assets):
        name = _expected_filename(asset)
        if name is None:
            missing_names.append(str(asset.get("id", index)))
        else:
            expected.add(name)

    actual = {
        path.name
        for path in asset_dir.iterdir()
        if path.is_file() and path.suffix.lower() in IMAGE_SUFFIXES
    }
    timestamp_files = sorted(
        name for name in actual if TIMESTAMP_FILENAME.fullmatch(name)
    )
    missing = sorted(expected - actual, key=str.casefold)
    unexpected = sorted(actual - expected, key=str.casefold)
    return {
        "asset_dir": str(asset_dir),
        "manifest": str(manifest_path),
        "expected_count": len(expected),
        "actual_count": len(actual),
        "missing_files": missing,
        "unexpected_files": unexpected,
        "timestamp_filenames": timestamp_files,
        "manifest_entries_without_filename": missing_names,
        "ok": not (
            missing or unexpected or timestamp_files or missing_names
        ),
    }


def main() -> int:
    parser = argparse.ArgumentParser(
        description="Read-only manifest and timestamp-filename audit."
    )
    parser.add_argument(
        "--asset-dir",
        type=Path,
        required=True,
        help="Folder containing the uploaded image files.",
    )
    parser.add_argument(
        "--manifest",
        type=Path,
        default=None,
        help="Manifest JSON (default: ASSET_DIR/manifest.json).",
    )
    args = parser.parse_args()
    asset_dir = args.asset_dir.resolve()
    manifest = (args.manifest or asset_dir / "manifest.json").resolve()
    if not asset_dir.is_dir():
        parser.error(f"asset directory does not exist: {asset_dir}")
    if not manifest.is_file():
        parser.error(f"manifest does not exist: {manifest}")
    try:
        result = audit_folder(asset_dir, manifest)
    except (OSError, json.JSONDecodeError, ValueError) as exc:
        print(f"Manifest audit failed: {exc}")
        return 2

    print(json.dumps(result, indent=2, ensure_ascii=False))
    return 0 if result["ok"] else 1


if __name__ == "__main__":
    raise SystemExit(main())
