#!/usr/bin/env python3
"""Validate the eBook, Weedify and WeedTube JSON produced by the course exporter."""
from __future__ import annotations

import argparse
import json
import sys
from pathlib import Path
from typing import Any

FORMATS = ("ebook", "weedify", "weedtube")
REQUIRED_METADATA = ("id", "title", "reviewStatus", "learningGoals", "sources")


def validate_exports(exports: dict[str, Any]) -> list[str]:
    errors: list[str] = []
    if set(exports) != set(FORMATS):
        errors.append("exports must contain exactly ebook, weedify and weedtube")
        return errors

    metadata_by_format: list[dict[str, Any]] = []
    sections: list[dict[str, Any]] | None = None
    for name in FORMATS:
        document = exports[name]
        if not isinstance(document, dict):
            errors.append(f"{name}: document must be an object")
            continue
        expected_format = {"ebook": "ebook", "weedify": "podcast", "weedtube": "video"}[name]
        if document.get("format") != expected_format:
            errors.append(f"{name}: invalid format discriminator")
        metadata = document.get("metadata")
        if not isinstance(metadata, dict):
            errors.append(f"{name}: metadata must be an object")
            continue
        missing = [key for key in REQUIRED_METADATA if key not in metadata]
        if missing:
            errors.append(f"{name}: missing metadata fields: {', '.join(missing)}")
            continue
        if not str(metadata["id"]).strip() or not str(metadata["title"]).strip():
            errors.append(f"{name}: metadata id and title must be non-empty")
        if metadata["reviewStatus"] == "approved":
            errors.append(f"{name}: reviewStatus must never be set to approved automatically")
        if not isinstance(metadata["learningGoals"], list) or not isinstance(metadata["sources"], list) or not metadata["sources"]:
            errors.append(f"{name}: learningGoals and non-empty sources must be arrays")
        metadata_by_format.append(metadata)

        if name == "ebook":
            value = document.get("sections")
            if not isinstance(value, list) or not value:
                errors.append("ebook: sections must be a non-empty array")
            else:
                sections = value
                for index, section in enumerate(value):
                    if not isinstance(section, dict) or not isinstance(section.get("title"), str) or not isinstance(section.get("content"), str):
                        errors.append(f"ebook: section {index} requires string title and content")
        elif name == "weedify":
            chapters = document.get("chapters")
            script = document.get("script")
            if not isinstance(chapters, list) or not isinstance(script, list):
                errors.append("weedify: chapters and script must be arrays")
            elif sections is not None:
                if [item.get("marker") for item in chapters if isinstance(item, dict)] != list(range(len(sections))):
                    errors.append("weedify: chapter markers must be contiguous and follow ebook section order")
                if [item.get("title") for item in chapters if isinstance(item, dict)] != [item["title"] for item in sections]:
                    errors.append("weedify: chapter titles must follow ebook section order")
        else:
            scenes = document.get("scenes")
            if not isinstance(scenes, list):
                errors.append("weedtube: scenes must be an array")
            elif sections is not None:
                if [item.get("scene") for item in scenes if isinstance(item, dict)] != list(range(1, len(sections) + 1)):
                    errors.append("weedtube: scene numbers must be contiguous and follow ebook section order")
                if [item.get("heading") for item in scenes if isinstance(item, dict)] != [item["title"] for item in sections]:
                    errors.append("weedtube: scene headings must follow ebook section order")

    if len(metadata_by_format) == 3:
        reference = metadata_by_format[0]
        for metadata in metadata_by_format[1:]:
            for key in REQUIRED_METADATA:
                if metadata.get(key) != reference.get(key):
                    errors.append(f"metadata field {key} differs between formats")
                    break
    return errors


def validate_directory(directory: Path, stem: str) -> list[str]:
    documents: dict[str, Any] = {}
    for name in FORMATS:
        path = directory / f"{stem}_{name}.json"
        try:
            documents[name] = json.loads(path.read_text(encoding="utf-8"))
        except (OSError, UnicodeError, json.JSONDecodeError) as error:
            return [f"{path}: cannot read valid UTF-8 JSON: {error}"]
    return validate_exports(documents)


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("directory", type=Path, help="Directory containing exported JSON files")
    parser.add_argument("stem", help="Canonical course filename stem")
    args = parser.parse_args()
    errors = validate_directory(args.directory, args.stem)
    if errors:
        print("\n".join(errors), file=sys.stderr)
        return 1
    print("Export schema validation passed (ebook, weedify, weedtube).")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
