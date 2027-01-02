#!/usr/bin/env python3
"""Read-only inventory and structural validation for the three implementation lanes."""

from __future__ import annotations

import argparse
import re
import sys
from collections import Counter
from pathlib import Path
from typing import Any

LANES = ("ENGINE", "WORLD", "CONTENT")
OPTIONAL_LANES: tuple[tuple[str, str], ...] = (("D3D", "3D_DESIGNER"),)
STATUSES = ("OPEN", "IN_PROGRESS", "REWORK", "READY_FOR_QM", "REVIEW", "BLOCKED", "DONE")
_HEADER = re.compile(
    r"^## `(?P<task_id>[^\x60]+)` · `(?P<priority>P[0-2])` · "
    r"`(?P<status>[^\x60]+)` — .+\s*$"
)


def _scan_lane_file(
    path: Path,
    lane_label: str,
    seen: dict[str, str],
    errors: list[str],
) -> Counter[str]:
    counts: Counter[str] = Counter({status: 0 for status in STATUSES})
    try:
        lines = path.read_text(encoding="utf-8").splitlines()
    except (OSError, UnicodeError) as error:
        errors.append(f"{path.name}: cannot read lane file ({error})")
        return counts

    for line_number, line in enumerate(lines, start=1):
        if not line.startswith("## "):
            continue
        match = _HEADER.fullmatch(line)
        if match is None:
            errors.append(f"{path.name}:{line_number}: malformed task heading")
            continue
        task_id = match.group("task_id").strip()
        status = match.group("status").strip()
        if not task_id:
            errors.append(f"{path.name}:{line_number}: task ID is empty")
            continue
        if status not in STATUSES:
            errors.append(f"{path.name}:{line_number}: unknown status {status!r}")
            continue
        previous_lane = seen.get(task_id)
        if previous_lane is not None:
            errors.append(
                f"{path.name}:{line_number}: duplicate task ID {task_id!r} "
                f"(also in {previous_lane}.md)"
            )
        else:
            seen[task_id] = lane_label
        counts[status] += 1
    return counts


def inspect_workstock(root: Path, min_open: int | None = None) -> dict[str, Any]:
    """Validate lane headings and task IDs; never modify the inspected files."""
    tasks_dir = root.resolve() / "docs" / "implementation" / "tasks"
    counts: dict[str, Counter[str]] = {}
    optional_counts: dict[str, Counter[str]] = {}
    errors: list[str] = []
    seen: dict[str, str] = {}

    for lane in LANES:
        path = tasks_dir / f"{lane}.md"
        if not path.is_file():
            errors.append(f"{lane}.md: required lane file is missing")
            counts[lane] = Counter({status: 0 for status in STATUSES})
            continue
        counts[lane] = _scan_lane_file(path, lane, seen, errors)

    for alias, filename in OPTIONAL_LANES:
        path = tasks_dir / f"{filename}.md"
        if not path.is_file():
            continue
        optional_counts[alias] = _scan_lane_file(path, filename, seen, errors)

    total_open = sum(counts[lane]["OPEN"] for lane in LANES)
    if min_open is not None and total_open < min_open:
        errors.append(f"OPEN task count {total_open} is below required minimum {min_open}")

    return {
        "status": "failed" if errors else "passed",
        "lanes": {
            lane: {status: counts[lane][status] for status in STATUSES}
            for lane in LANES
        },
        "optionalLanes": {
            alias: {status: optional_counts[alias][status] for status in STATUSES}
            for alias in optional_counts
        },
        "totalOpen": total_open,
        "errors": errors,
    }


def main(argv: list[str] | None = None) -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--root", type=Path, default=Path(__file__).resolve().parents[2])
    parser.add_argument("--min-open", type=int, default=None)
    args = parser.parse_args(argv)
    if args.min_open is not None and args.min_open < 0:
        parser.error("--min-open must be zero or greater")

    report = inspect_workstock(args.root, args.min_open)
    for lane, counts in report["lanes"].items():
        summary = " ".join(f"{status}={counts[status]}" for status in STATUSES)
        print(f"{lane}: {summary}")
    for alias, counts in report.get("optionalLanes", {}).items():
        summary = " ".join(f"{status}={counts[status]}" for status in STATUSES)
        print(f"{alias}: {summary}")
    for error in report["errors"]:
        print(f"ERROR: {error}")
    print(f"Workstock check {report['status']} (OPEN={report['totalOpen']}).")
    return 1 if report["errors"] else 0


if __name__ == "__main__":
    sys.exit(main())
