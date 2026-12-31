#!/usr/bin/env python3
"""Validate SVG review assets for safe, accessible, deterministic source files."""
from __future__ import annotations

import argparse
import re
import sys
import xml.etree.ElementTree as ET
from pathlib import Path

SVG_DIR = Path("docs/content_review/svg")
SVG_NS = "{http://www.w3.org/2000/svg}"
VIEWBOX_NUMBER = re.compile(r"^[+-]?(?:\d+(?:\.\d*)?|\.\d+)(?:[eE][+-]?\d+)?$")
EXTERNAL_URL = re.compile(r"^(?:https?:|//|data:|javascript:)", re.IGNORECASE)


def validate_svg(path: Path) -> list[str]:
    errors: list[str] = []
    try:
        raw = path.read_bytes()
    except OSError as error:
        return [f"{path}: {error}"]

    try:
        text = raw.decode("utf-8")
    except UnicodeDecodeError as error:
        return [f"{path}: not valid UTF-8: {error}"]

    if b"\r" in raw:
        errors.append(f"{path}: line endings must be LF (CR found)")
    if raw and not raw.endswith(b"\n"):
        errors.append(f"{path}: missing final LF newline")

    try:
        root = ET.fromstring(text)
    except ET.ParseError as error:
        errors.append(f"{path}: malformed XML: {error}")
        return errors

    if root.tag != f"{SVG_NS}svg":
        errors.append(f"{path}: root element must be SVG")
        return errors

    view_box = root.get("viewBox", "")
    parts = view_box.replace(",", " ").split()
    if len(parts) != 4 or not all(VIEWBOX_NUMBER.fullmatch(part) for part in parts):
        errors.append(f"{path}: viewBox must contain four numbers")
    elif float(parts[2]) <= 0 or float(parts[3]) <= 0:
        errors.append(f"{path}: viewBox width and height must be positive")

    title = root.find(f"{SVG_NS}title")
    desc = root.find(f"{SVG_NS}desc")
    if title is None or not (title.text or "").strip():
        errors.append(f"{path}: missing non-empty SVG title")
    if desc is None or not (desc.text or "").strip():
        errors.append(f"{path}: missing non-empty SVG desc")

    for element in root.iter():
        if element.tag == f"{SVG_NS}script":
            errors.append(f"{path}: script elements are forbidden")
        for name, value in element.attrib.items():
            local_name = name.rsplit("}", 1)[-1].lower()
            if local_name == "href" and EXTERNAL_URL.match(value.strip()):
                errors.append(f"{path}: external URL in {name}")
            if "url(" in value.lower() and re.search(
                r"url\(\s*['\"]?(?:https?:|//|data:|javascript:)",
                value,
                re.IGNORECASE,
            ):
                errors.append(f"{path}: external URL reference in {name}")
        if element.text and re.search(r"<\s*script\b", element.text, re.IGNORECASE):
            errors.append(f"{path}: embedded script markup is forbidden")
    return errors


def validate_directory(directory: Path = SVG_DIR) -> list[str]:
    if not directory.is_dir():
        return [f"{directory}: SVG directory does not exist"]
    files = sorted(directory.glob("*.svg"))
    if not files:
        return [f"{directory}: no SVG files found"]
    return [error for path in files for error in validate_svg(path)]


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--directory", type=Path, default=SVG_DIR)
    args = parser.parse_args()
    errors = validate_directory(args.directory)
    if errors:
        print("\n".join(errors), file=sys.stderr)
        return 1
    print(f"SVG validation passed ({len(list(args.directory.glob('*.svg')))} files).")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
