#!/usr/bin/env python3
"""Read-only validator for runtime lesson bundles and DE/EN parity."""
from __future__ import annotations

import argparse
import re
import sys
from pathlib import Path

DEFAULT_ROOT = Path("game_assets/runtime/content")
REQUIRED_FIELDS = ("id", "title", "updatedAt", "reviewStatus", "learningGoals", "sources")
SCALAR = re.compile(r"^[A-Za-z][A-Za-z0-9_-]*:\s*(.*)$")


def _frontmatter(text: str, path: Path, errors: list[str]) -> tuple[dict[str, str], bool]:
    lines = text.splitlines()
    if not lines or lines[0].strip() != "---":
        errors.append(f"{path}: missing opening YAML frontmatter delimiter")
        return {}, False
    try:
        end = next(i for i in range(1, len(lines)) if lines[i].strip() == "---")
    except StopIteration:
        errors.append(f"{path}: missing closing YAML frontmatter delimiter")
        return {}, False

    fields: dict[str, str] = {}
    for number, line in enumerate(lines[1:end], start=2):
        if not line.strip() or line.lstrip().startswith("#") or line[:1].isspace():
            continue
        match = SCALAR.match(line)
        if not match:
            errors.append(f"{path}:{number}: malformed frontmatter field")
            continue
        key, value = line.split(":", 1)
        if key in fields:
            errors.append(f"{path}:{number}: duplicate frontmatter field {key}")
        fields[key] = value.strip()
    for key in REQUIRED_FIELDS:
        if key not in fields:
            errors.append(f"{path}: missing frontmatter field {key}")
    for key in ("learningGoals", "sources"):
        if key in fields and not re.search(
            rf"(?m)^{re.escape(key)}:\\s*\\n\\s+-\\s+\\S", text
        ):
            errors.append(f"{path}: frontmatter field {key} must contain a non-empty list")
    if fields.get("reviewStatus") == "approved":
        errors.append(f"{path}: reviewStatus approved is forbidden in runtime bundle")
    if fields.get("reviewStatus") not in ("needsReview", "pending_approval"):
        errors.append(f"{path}: reviewStatus must remain needsReview or pending_approval")
    return fields, True


def validate_bundle(root: Path = DEFAULT_ROOT) -> list[str]:
    errors: list[str] = []
    if not root.is_dir():
        return [f"{root}: runtime content root does not exist"]
    documents: dict[str, set[str]] = {"de": set(), "en": set()}
    for language in ("de", "en"):
        directory = root / language
        if not directory.is_dir():
            errors.append(f"{directory}: language directory missing")
            continue
        for path in sorted(directory.rglob("*.md")):
            relative = path.relative_to(directory).as_posix()
            try:
                raw = path.read_bytes()
                text = raw.decode("utf-8")
            except (OSError, UnicodeDecodeError) as error:
                errors.append(f"{path}: unreadable UTF-8 content: {error}")
                continue
            if b"\r" in raw:
                errors.append(f"{path}: line endings must be LF")
            if raw and not raw.endswith(b"\n"):
                errors.append(f"{path}: missing final LF newline")
            fields, valid_frontmatter = _frontmatter(text, path, errors)
            if valid_frontmatter:
                documents[language].add(relative)
                if fields.get("id") and Path(relative).stem != fields["id"]:
                    errors.append(f"{path}: frontmatter id must match filename stem")
    for relative in sorted(documents["de"] - documents["en"]):
        errors.append(f"missing EN mirror: {relative}")
    return errors


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--root", type=Path, default=DEFAULT_ROOT)
    errors = validate_bundle(parser.parse_args().root)
    if errors:
        print("\n".join(errors), file=sys.stderr)
        return 1
    print("Runtime content bundle validation passed.")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
