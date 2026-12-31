#!/usr/bin/env python3
"""Validate the structure and naming rules of AUDIO_NEEDS_MATRIX.md."""
from __future__ import annotations

import argparse
import re
import sys
from pathlib import Path

EXPECTED_COLUMNS = 6
VALID_TYPES = {"sfx", "loop", "ambience", "ui", "music", "voice", "media"}
VALID_PRIORITIES = {"P0-MVP", "P1-Polish", "P2-Nice"}
ROW_START = re.compile(r"^\|\s*")
OGG_TOKEN = re.compile(r"`([^\`]*\.ogg)`|([^\s|()<>]*\.ogg)", re.IGNORECASE)


def _cells(line: str) -> list[str]:
    return [cell.strip() for cell in line.strip().strip("|").split("|")]


def validate_matrix(path: Path) -> list[str]:
    errors: list[str] = []
    try:
        text = path.read_text(encoding="utf-8")
    except (OSError, UnicodeError) as error:
        return [f"{path}: cannot read UTF-8 matrix: {error}"]

    lines = text.splitlines()
    header_index = next(
        (i for i, line in enumerate(lines) if line.startswith("|") and "sound_id" in line),
        None,
    )
    if header_index is None:
        return [f"{path}: cue table header not found"]

    header = _cells(lines[header_index])
    if len(header) != EXPECTED_COLUMNS:
        errors.append(
            f"{path}:{header_index + 1}: header has {len(header)} columns; expected {EXPECTED_COLUMNS}"
        )

    separator_index = header_index + 1
    if separator_index >= len(lines) or not re.fullmatch(
        r"\|?\s*:?-{3,}:?\s*(\|\s*:?-{3,}:?\s*)+\|?", lines[separator_index]
    ):
        errors.append(f"{path}:{separator_index + 1}: missing six-column table separator")

    seen_ids: set[str] = set()
    for number, line in enumerate(lines[separator_index + 1:], separator_index + 2):
        if not line.startswith("|"):
            if seen_ids and line.strip() and not line.lstrip().startswith("|"):
                break
            continue
        cells = _cells(line)
        if len(cells) != EXPECTED_COLUMNS:
            errors.append(
                f"{path}:{number}: row has {len(cells)} columns; expected {EXPECTED_COLUMNS}"
            )
            continue
        cue_id = cells[0].strip("`").strip()
        if not cue_id:
            errors.append(f"{path}:{number}: sound_id is empty")
        elif cue_id in seen_ids:
            errors.append(f"{path}:{number}: duplicate sound_id {cue_id}")
        else:
            seen_ids.add(cue_id)
        if cells[1] not in VALID_TYPES:
            errors.append(f"{path}:{number}: invalid cue type {cells[1]!r}")
        if cells[3] not in VALID_PRIORITIES:
            errors.append(f"{path}:{number}: invalid priority {cells[3]!r}")

    for number, line in enumerate(lines, 1):
        for match in OGG_TOKEN.finditer(line):
            filename = match.group(1) or match.group(2) or ""
            if any(char.isspace() for char in filename):
                errors.append(f"{path}:{number}: OGG filename contains whitespace: {filename!r}")
    if not seen_ids:
        errors.append(f"{path}: no cue rows found")
    return errors


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument(
        "matrix", nargs="?", type=Path,
        default=Path("docs/assets/AUDIO_NEEDS_MATRIX.md"),
    )
    errors = validate_matrix(parser.parse_args().matrix)
    if errors:
        print("\n".join(errors), file=sys.stderr)
        return 1
    print("Audio needs matrix validation passed.")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
