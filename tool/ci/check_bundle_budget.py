#!/usr/bin/env python3
"""Read-only runtime asset budget and format guard."""

from __future__ import annotations

import argparse
import json
from pathlib import Path

TOTAL_BUDGET_BYTES = 120 * 1024 * 1024
SINGLE_FILE_LIMIT_BYTES = 25 * 1024 * 1024
FORBIDDEN_SUFFIXES = {".png", ".jpg", ".jpeg", ".wav"}
# Keep this explicit and empty until a documented runtime exception is approved.
ALLOWED_FORBIDDEN_PATHS: frozenset[str] = frozenset()


def inspect_runtime(root: Path) -> dict[str, object]:
    """Inspect regular files under root without modifying the filesystem."""
    if not root.is_dir():
        raise FileNotFoundError(f"Runtime asset directory not found: {root}")

    files: list[tuple[str, int]] = []
    symlinks: list[str] = []
    for path in sorted(root.rglob("*")):
        relative = path.relative_to(root).as_posix()
        if path.is_symlink():
            symlinks.append(relative)
        elif path.is_file():
            files.append((relative, path.stat().st_size))

    total_bytes = sum(size for _, size in files)
    oversized = [
        {"path": name, "bytes": size}
        for name, size in files
        if size > SINGLE_FILE_LIMIT_BYTES
    ]
    forbidden = [
        name for name, _ in files
        if Path(name).suffix.lower() in FORBIDDEN_SUFFIXES
        and name not in ALLOWED_FORBIDDEN_PATHS
    ]
    violations: list[dict[str, object]] = []
    if total_bytes >= TOTAL_BUDGET_BYTES:
        violations.append({
            "rule": "runtime_total_bytes",
            "actual": total_bytes,
            "limit_exclusive": TOTAL_BUDGET_BYTES,
        })
    if oversized:
        violations.append({"rule": "single_file_limit", "files": oversized})
    if forbidden:
        violations.append({"rule": "forbidden_formats", "files": forbidden})
    if symlinks:
        violations.append({"rule": "symlinks_not_allowed", "files": symlinks})

    largest = max(files, key=lambda item: item[1], default=("", 0))
    return {
        "schemaVersion": 1,
        "status": "failed" if violations else "passed",
        "root": str(root),
        "fileCount": len(files),
        "totalBytes": total_bytes,
        "totalBudgetBytesExclusive": TOTAL_BUDGET_BYTES,
        "singleFileLimitBytes": SINGLE_FILE_LIMIT_BYTES,
        "largestFile": {"path": largest[0], "bytes": largest[1]},
        "violations": violations,
    }


def main(argv: list[str] | None = None) -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument(
        "--root",
        type=Path,
        default=Path(__file__).resolve().parents[2] / "game_assets" / "runtime",
        help="Runtime asset directory (defaults to game_assets/runtime).",
    )
    args = parser.parse_args(argv)
    try:
        report = inspect_runtime(args.root)
    except OSError as exc:
        print(json.dumps({
            "schemaVersion": 1,
            "status": "failed",
            "violations": [{"rule": "runtime_unavailable", "message": str(exc)}],
        }, indent=2))
        return 2

    print(json.dumps(report, indent=2, sort_keys=True))
    return 0 if report["status"] == "passed" else 1


if __name__ == "__main__":
    raise SystemExit(main())
