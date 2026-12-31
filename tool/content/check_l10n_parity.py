#!/usr/bin/env python3
"""Check German/English ARB parity and CONTENT lane wording compliance."""
from __future__ import annotations

import argparse
import json
import re
import sys
from collections import Counter
from pathlib import Path

FORBIDDEN_PATTERNS = (
    r"\bsell\w*", r"\bvend\w*", r"\bdeal\w*", r"\bdealer\b",
    r"\btrade\b", r"\btraffic\w*", r"\bprice\s+per\s+gram\b",
    r"\bdispensary\b", r"\border\s+weed\b", r"\bdelivery\b",
    r"\bsmoke\b", r"\bhigh\b", r"\bstoner\b", r"\b420\b",
    r"\bblunt\b", r"\bbong\b", r"\bgras\s+kaufen\b",
)
FORBIDDEN = tuple(re.compile(pattern, re.IGNORECASE) for pattern in FORBIDDEN_PATTERNS)


def load_arb(path: Path) -> dict[str, object]:
    try:
        data = json.loads(path.read_text(encoding="utf-8"))
    except (OSError, json.JSONDecodeError) as error:
        raise ValueError(f"{path}: {error}") from error
    if not isinstance(data, dict):
        raise ValueError(f"{path}: ARB root must be an object")
    return {key: value for key, value in data.items() if not key.startswith("@")}


def placeholders(value: str) -> Counter[str]:
    found: Counter[str] = Counter()
    depth = 0
    start = 0
    for index, char in enumerate(value):
        if char == "{":
            if depth == 0:
                start = index + 1
            depth += 1
        elif char == "}" and depth:
            depth -= 1
        if depth == 1 and char == ",":
            name = value[start:index].strip()
            if re.fullmatch(r"[A-Za-z_][A-Za-z0-9_]*", name):
                found[name] += 1
        elif depth == 0 and char == "}":
            name = value[start:index].strip()
            if re.fullmatch(r"[A-Za-z_][A-Za-z0-9_]*", name):
                found[name] += 1
    return found


def check_parity(de: dict[str, object], en: dict[str, object]) -> list[str]:
    errors: list[str] = []
    for key in sorted(de.keys() - en.keys()):
        errors.append(f"missing in EN: {key}")
    for key in sorted(en.keys() - de.keys()):
        errors.append(f"missing in DE: {key}")
    for key in sorted(de.keys() & en.keys()):
        left, right = de[key], en[key]
        if not isinstance(left, str) or not isinstance(right, str):
            errors.append(f"{key}: localized values must be strings")
            continue
        if not left.strip() or not right.strip():
            errors.append(f"{key}: localized text must not be empty")
        if placeholders(left) != placeholders(right):
            errors.append(f"{key}: ICU placeholders differ (DE={dict(placeholders(left))}, EN={dict(placeholders(right))})")
    return errors


def check_compliance(locales: dict[str, dict[str, object]]) -> list[str]:
    errors: list[str] = []
    for locale, entries in locales.items():
        for key, value in entries.items():
            # ARB keys are code identifiers; values are user-visible wording.
            # Both are covered by COMPLIANCE.md §5.
            candidates = (("key", key), ("value", value))
            for field, candidate in candidates:
                if not isinstance(candidate, str):
                    continue
                for pattern in FORBIDDEN:
                    match = pattern.search(candidate)
                    if match:
                        errors.append(
                            f"{locale}:{key} ({field}): forbidden wording {match.group(0)!r}"
                        )
                        break
    return errors


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--de", type=Path, default=Path("lib/l10n/app_de.arb"))
    parser.add_argument("--en", type=Path, default=Path("lib/l10n/app_en.arb"))
    args = parser.parse_args()
    try:
        de, en = load_arb(args.de), load_arb(args.en)
    except ValueError as error:
        print(error, file=sys.stderr)
        return 2
    errors = check_parity(de, en) + check_compliance({"DE": de, "EN": en})
    if errors:
        print("\n".join(errors), file=sys.stderr)
        return 1
    print(f"ARB parity and wording checks passed ({len(de)} DE / {len(en)} EN keys).")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
