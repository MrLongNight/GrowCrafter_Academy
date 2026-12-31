#!/usr/bin/env python3
"""Deterministic course Markdown exporter for eBook, Weedify and WeedTube JSON."""
from __future__ import annotations

import argparse
import json
import re
from pathlib import Path
from typing import Any


def _scalar(value: str) -> Any:
    value = value.strip()
    if value in ("true", "false"):
        return value == "true"
    if value.startswith('"') and value.endswith('"'):
        return value[1:-1].replace('\\"', '"').replace("\\\\", "\\")
    if value.startswith("'") and value.endswith("'"):
        return value[1:-1].replace("''", "'")
    return value


def parse_frontmatter(text: str) -> tuple[dict[str, Any], str]:
    lines = text.splitlines()
    if not lines or lines[0].strip() != "---":
        raise ValueError("Markdown must start with YAML frontmatter")
    try:
        end = next(i for i in range(1, len(lines)) if lines[i].strip() == "---")
    except StopIteration as exc:
        raise ValueError("Frontmatter closing delimiter is missing") from exc
    metadata: dict[str, Any] = {}
    active_list: str | None = None
    for line in lines[1:end]:
        if not line.strip() or line.lstrip().startswith("#"):
            continue
        if line.startswith("  - ") and active_list:
            metadata[active_list].append(_scalar(line[4:]))
            continue
        match = re.match(r"^([A-Za-z][A-Za-z0-9_-]*):(?:\s*(.*))?$", line)
        if not match:
            raise ValueError(f"Unsupported frontmatter syntax: {line}")
        key, raw = match.group(1), match.group(2) or ""
        if raw == "":
            metadata[key] = []
            active_list = key
        else:
            metadata[key] = _scalar(raw)
            active_list = None
    body = "\n".join(lines[end + 1:]).strip()
    if not metadata.get("id") or not metadata.get("title"):
        raise ValueError("Frontmatter requires non-empty id and title")
    sources = metadata.get("sources")
    if not isinstance(sources, list) or not sources or any(not str(s).strip() for s in sources):
        raise ValueError("Frontmatter requires a non-empty sources list")
    return metadata, body


def split_sections(body: str) -> list[dict[str, str]]:
    sections: list[dict[str, str]] = []
    current_title = "Einleitung"
    current: list[str] = []
    for line in body.splitlines():
        heading = re.match(r"^(#{1,6})\s+(.+?)\s*$", line)
        if heading:
            if current or current_title != "Einleitung":
                sections.append({"title": current_title, "content": "\n".join(current).strip()})
            current_title = heading.group(2)
            current = []
        else:
            current.append(line)
    if current or not sections:
        sections.append({"title": current_title, "content": "\n".join(current).strip()})
    return [s for s in sections if s["title"] or s["content"]]


def export_course(text: str) -> dict[str, Any]:
    metadata, body = parse_frontmatter(text)
    sections = split_sections(body)
    title = str(metadata["title"])
    course_id = str(metadata["id"])
    common = {
        "id": course_id,
        "title": title,
        "updatedAt": metadata.get("updatedAt"),
        "reviewStatus": metadata.get("reviewStatus", "needsReview"),
        "learningGoals": metadata.get("learningGoals", []),
        "sources": metadata["sources"],
    }
    return {
        "ebook": {"format": "ebook", "metadata": common, "sections": sections},
        "weedify": {
            "format": "podcast",
            "metadata": common,
            "script": [
                {"speaker": "Host", "text": section["content"]}
                for section in sections if section["content"]
            ],
            "chapters": [
                {"title": section["title"], "marker": index}
                for index, section in enumerate(sections)
            ],
        },
        "weedtube": {
            "format": "video",
            "metadata": common,
            "scenes": [
                {"scene": index + 1, "heading": section["title"], "narration": section["content"]}
                for index, section in enumerate(sections)
            ],
        },
    }


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("input", type=Path, help="Canonical course Markdown file")
    parser.add_argument("-o", "--output", type=Path, help="Output directory (default: alongside input)")
    args = parser.parse_args()
    result = export_course(args.input.read_text(encoding="utf-8"))
    output = args.output or args.input.parent
    output.mkdir(parents=True, exist_ok=True)
    for key, value in result.items():
        (output / f"{args.input.stem}_{key}.json").write_text(
            json.dumps(value, ensure_ascii=False, indent=2, sort_keys=True) + "\n",
            encoding="utf-8",
        )
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
