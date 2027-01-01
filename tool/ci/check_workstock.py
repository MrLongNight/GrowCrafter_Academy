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
STATUSES = ("OPEN", "IN_PROGRESS", "REWORK", "READY_FOR_QM", "REVIEW", "BLOCKED", "DONE")
_HEADER = re.compile(
    r"^## `(?P<task_id>[^\x60]+)` · `(?P<priority>P[0-2])` · "
    r"`(?P<status>[^\x60]+)` — .+\s*$"
)


def inspect_workstock(root: Path, min_open: int | None = None) -> dict[str, Any]:
    """Validate lane headings and task IDs; never modify the inspected files."""
    tasks_dir = root.resolve() / "docs" / "implementation" / "tasks"
    counts = {lane: Counter({status: 0 for status in STATUSES}) for lane in LANES}
    errors: list[str] = []
    seen: dict[str, str] = {}

    for lane in LANES:
        path = tasks_dir / f"{lane}.md"
        if not path.is_file():
            errors.append(f"{lane}.md: required lane file is missing")
            continue
        try:
            lines = path.read_text(encoding="utf-8").splitlines()
        except (OSError, UnicodeError) as error:
            errors.append(f"{lane}.md: cannot read lane file ({error})")
            continue

        for line_number, line in enumerate(lines, start=1):
            if not line.startswith("## "):
                continue
            match = _HEADER.fullmatch(line)
            if match is None:
                errors.append(f"{lane}.md:{line_number}: malformed task heading")
                continue
            task_id = match.group("task_id").strip()
            status = match.group("status").strip()
            if not task_id:
                errors.append(f"{lane}.md:{line_number}: task ID is empty")
                continue
            if status not in STATUSES:
                errors.append(f"{lane}.md:{line_number}: unknown status {status!r}")
                continue
            previous_lane = seen.get(task_id)
            if previous_lane is not None:
                errors.append(
                    f"{lane}.md:{line_number}: duplicate task ID {task_id!r} "
                    f"(also in {previous_lane}.md)"
                )
            else:
                seen[task_id] = lane
            counts[lane][status] += 1

    total_open = sum(counts[lane]["OPEN"] for lane in LANES)
    if min_open is not None and total_open < min_open:
        errors.append(f"OPEN task count {total_open} is below required minimum {min_open}")

    return {
        "status": "failed" if errors else "passed",
        "lanes": {
            lane: {status: counts[lane][status] for status in STATUSES}
            for lane in LANES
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
    for error in report["errors"]:
        print(f"ERROR: {error}")
    print(f"Workstock check {report['status']} (OPEN={report['totalOpen']}).")
    return 1 if report["errors"] else 0


if __name__ == "__main__":
    sys.exit(main())
