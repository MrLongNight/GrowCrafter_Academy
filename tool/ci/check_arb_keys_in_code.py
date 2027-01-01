#!/usr/bin/env python3
"""Read-only check of Dart localization references against lib/l10n/app_de.arb."""

from __future__ import annotations

import argparse
import json
import re
import sys
from pathlib import Path
from typing import Any

_REFERENCE = re.compile(
    r"\bl10n\s*\.\s*([A-Za-z_]\w*)"
    r"|\bAppLocalizations\s*\.\s*of\s*\(\s*context\s*\)"
    r"\s*!\s*\.\s*([A-Za-z_]\w*)",
    re.MULTILINE,
)


def _mask_comments_and_strings(source: str) -> str:
    """Mask comments and string literals while preserving line positions."""
    chars = list(source)
    i = 0
    while i < len(source):
        start = i
        if source.startswith("//", i):
            end = source.find("\n", i)
            i = len(source) if end < 0 else end
        elif source.startswith("/*", i):
            i += 2
            depth = 1
            while i < len(source) and depth:
                if source.startswith("/*", i):
                    depth += 1
                    i += 2
                elif source.startswith("*/", i):
                    depth -= 1
                    i += 2
                else:
                    i += 1
        else:
            quote_at = i + 1 if source[i] in "rR" and i + 1 < len(source) and source[i + 1] in "'\"" else i
            if source[quote_at] in "'\"":
                quote = source[quote_at]
                delimiter = quote * (3 if source.startswith(quote * 3, quote_at) else 1)
                i = quote_at + len(delimiter)
                while i < len(source):
                    if source.startswith(delimiter, i):
                        i += len(delimiter)
                        break
                    i += 2 if source[i] == "\\" else 1
            else:
                i += 1
                continue
        for pos in range(start, i):
            if chars[pos] not in "\r\n":
                chars[pos] = " "
    return "".join(chars)


def inspect_localizations(root: Path) -> dict[str, Any]:
    """Return missing and unused keys without modifying project files."""
    root = root.resolve()
    lib = root / "lib"
    arb = lib / "l10n" / "app_de.arb"
    errors: list[str] = []
    if not lib.is_dir():
        files: list[Path] = []
        errors.append("lib: source directory is missing")
    else:
        files = sorted(lib.rglob("*.dart"))

    keys: set[str] = set()
    try:
        document = json.loads(arb.read_text(encoding="utf-8"))
        if not isinstance(document, dict):
            errors.append(f"{arb}: ARB root must be a JSON object")
        else:
            keys = {
                key for key, value in document.items()
                if isinstance(key, str) and not key.startswith("@") and isinstance(value, str)
            }
    except (OSError, UnicodeError, json.JSONDecodeError) as error:
        errors.append(f"{arb}: cannot read valid ARB JSON ({error})")

    references: set[str] = set()
    for path in files:
        try:
            code = _mask_comments_and_strings(path.read_text(encoding="utf-8"))
        except (OSError, UnicodeError) as error:
            errors.append(f"{path.relative_to(root).as_posix()}: cannot read Dart file ({error})")
            continue
        for match in _REFERENCE.finditer(code):
            references.add(match.group(1) or match.group(2))

    missing = sorted(references - keys)
    unused = sorted(keys - references)
    return {
        "schemaVersion": 1,
        "status": "failed" if errors or missing or unused else "passed",
        "filesScanned": len(files),
        "arbKeyCount": len(keys),
        "referencedKeyCount": len(references),
        "missingKeys": missing,
        "unusedKeys": unused,
        "errors": errors,
    }


def main(argv: list[str] | None = None) -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--root", type=Path, default=Path(__file__).resolve().parents[2])
    parser.add_argument("--json", action="store_true", help="print a JSON report")
    args = parser.parse_args(argv)
    report = inspect_localizations(args.root)
    if args.json:
        print(json.dumps(report, ensure_ascii=False, indent=2, sort_keys=True))
    elif report["status"] == "passed":
        print(f"Localization reference check passed ({report['referencedKeyCount']} keys).")
    else:
        for error in report["errors"]:
            print(f"ERROR: {error}")
        for key in report["missingKeys"]:
            print(f"Missing in app_de.arb: {key}")
        for key in report["unusedKeys"]:
            print(f"Unused in lib/: {key}")
    if report["errors"]:
        return 2
    return 1 if report["missingKeys"] or report["unusedKeys"] else 0


if __name__ == "__main__":
    sys.exit(main())
