#!/usr/bin/env python3
"""Read-only report of review frontmatter across docs/content_review."""
from __future__ import annotations

import argparse
from collections import Counter, defaultdict
from pathlib import Path

DEFAULT_ROOT = Path("docs/content_review")
REQUIRED_FIELDS = ("id", "title", "updatedAt", "reviewStatus", "learningGoals", "sources")
REVIEW_STATES = ("needsReview", "approved")


def inspect_file(path: Path) -> tuple[str | None, list[str]]:
    try:
        text = path.read_text(encoding="utf-8")
    except (OSError, UnicodeDecodeError):
        return None, ["unreadable UTF-8 content"]
    lines = text.splitlines()
    if not lines or lines[0].strip() != "---":
        return None, ["missing opening frontmatter delimiter"]
    try:
        end = next(i for i in range(1, len(lines)) if lines[i].strip() == "---")
    except StopIteration:
        return None, ["missing closing frontmatter delimiter"]
    fields: dict[str, str] = {}
    errors: list[str] = []
    for number, line in enumerate(lines[1:end], start=2):
        if not line.strip() or line.lstrip().startswith("#") or line[:1].isspace():
            continue
        if ":" not in line:
            errors.append(f"line {number}: malformed frontmatter field")
            continue
        key, value = line.split(":", 1)
        key = key.strip()
        if key in fields:
            errors.append(f"line {number}: duplicate field {key}")
        fields[key] = value.strip()
    for field in REQUIRED_FIELDS:
        if field not in fields:
            errors.append(f"missing field {field}")
    status = fields.get("reviewStatus")
    if status not in REVIEW_STATES:
        if status is None:
            errors.append("missing reviewStatus")
        else:
            errors.append(f"unrecognized reviewStatus {status}")
    return status, errors


def build_report(root: Path = DEFAULT_ROOT) -> dict[str, object]:
    counts: dict[str, Counter[str]] = defaultdict(Counter)
    issues: list[str] = []
    if not root.is_dir():
        return {"counts": {}, "issues": [f"{root}: review root does not exist"]}
    for path in sorted(root.rglob("*.md")):
        status, errors = inspect_file(path)
        track = path.parent.name
        counts[track][status or "missing"] += 1
        counts[track]["total"] += 1
        issues.extend(f"{path}: {error}" for error in errors)
    return {
        "counts": {track: dict(counter) for track, counter in sorted(counts.items())},
        "issues": issues,
    }


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--root", type=Path, default=DEFAULT_ROOT)
    report = build_report(parser.parse_args().root)
    for track, counts in report["counts"].items():
        print(f"{track}: " + ", ".join(f"{key}={value}" for key, value in counts.items()))
    if report["issues"]:
        print("\n".join(report["issues"]))
        return 1
    print("Review frontmatter report completed.")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
