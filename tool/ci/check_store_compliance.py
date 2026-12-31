"""Read-only compliance checks for Android permissions, KCanG limits and ARB copy."""

from __future__ import annotations

import argparse
import datetime as dt
import json
import re
import sys
import xml.etree.ElementTree as ET
from pathlib import Path
from typing import Any

ANDROID_NAMESPACE = "{http://schemas.android.com/apk/res/android}"

_FORBIDDEN_PERMISSIONS = {
    "android.permission.READ_PHONE_STATE",
    "android.permission.READ_PHONE_NUMBERS",
    "android.permission.GET_ACCOUNTS",
    "com.google.android.gms.permission.AD_ID",
}
_LOCATION_SUFFIX = "LOCATION"

_DART_LIMITS = {
    "maximumPublicPossessionGrams": 25,
    "maximumResidencePossessionGrams": 50,
    "criminalResidencePossessionThresholdGrams": 60,
    "maximumLivingPlants": 3,
}
_COMPLIANCE_LIMIT_PATTERNS = {
    "maximumPublicPossessionGrams": re.compile(
        r"\|\s*Besitz unterwegs\s*\|\s*bis\s+25\s*g\b", re.IGNORECASE
    ),
    "maximumResidencePossessionGrams": re.compile(
        r"\|\s*Besitz am Wohnsitz\s*\|\s*bis\s+50\s*g\b", re.IGNORECASE
    ),
    "criminalResidencePossessionThresholdGrams": re.compile(
        r"über\s+60\s*g\s+gesamt", re.IGNORECASE
    ),
    "maximumLivingPlants": re.compile(
        r"\|\s*Eigenanbau\s*\|\s*bis\s+3\s+lebende Pflanzen\b",
        re.IGNORECASE,
    ),
}
_DART_CONSTANT_PATTERN = re.compile(
    r"const\s+(?:double|int)\s+(?P<name>[A-Za-z_]\w*)\s*=\s*"
    r"(?P<value>\d+(?:\.\d+)?)\s*;"
)
_LEGAL_DATE_PATTERN = re.compile(r"Stand der Recherche:\s*(\d{4}-\d{2}-\d{2})")

_FORBIDDEN_COPY_PATTERNS = (
    ("sell*", re.compile(r"\bsell\w*\b", re.IGNORECASE)),
    ("vend*", re.compile(r"\bvend\w*\b", re.IGNORECASE)),
    ("deal*", re.compile(r"\bdeal\w*\b", re.IGNORECASE)),
    ("trade", re.compile(r"\btrade\w*\b", re.IGNORECASE)),
    ("traffic*", re.compile(r"\btraffic\w*\b", re.IGNORECASE)),
    ("price per gram", re.compile(r"\bprice\s+per\s+gram\b", re.IGNORECASE)),
    ("dispensary", re.compile(r"\bdispensar(?:y|ies)\b", re.IGNORECASE)),
    ("order weed", re.compile(r"\border\s+weed\b", re.IGNORECASE)),
    ("delivery", re.compile(r"\bdeliver\w*\b", re.IGNORECASE)),
    ("smoke", re.compile(r"\bsmok\w*\b", re.IGNORECASE)),
    ("high", re.compile(r"\bhigh\b", re.IGNORECASE)),
    ("stoner", re.compile(r"\bstoner\w*\b", re.IGNORECASE)),
    ("420", re.compile(r"\b420\b", re.IGNORECASE)),
    ("blunt", re.compile(r"\bblunt\w*\b", re.IGNORECASE)),
    ("bong", re.compile(r"\bbong\w*\b", re.IGNORECASE)),
    ("Verkauf", re.compile(r"\bverkauf\w*\b", re.IGNORECASE)),
    ("Händler", re.compile(r"\bhändler\w*\b", re.IGNORECASE)),
    ("Bestellung", re.compile(r"\bbestell\w*\b", re.IGNORECASE)),
    ("Lieferung", re.compile(r"\bliefer\w*\b", re.IGNORECASE)),
    ("Gras kaufen", re.compile(r"\bgras\s+kaufen\b", re.IGNORECASE)),
)


def check_store_compliance(root: Path) -> list[str]:
    """Return deterministic violations without modifying repository files."""
    root = root.resolve()
    violations: list[str] = []
    _check_manifest(root, violations)
    _check_legal_limits(root, violations)
    _check_localizations(root, violations)
    return sorted(set(violations))


def _read_text(path: Path, label: str, violations: list[str]) -> str | None:
    if not path.is_file():
        violations.append(f"{label}: required file is missing")
        return None
    try:
        return path.read_text(encoding="utf-8")
    except OSError as error:
        violations.append(f"{label}: cannot read file ({error})")
        return None


def _check_manifest(root: Path, violations: list[str]) -> None:
    label = "android/app/src/main/AndroidManifest.xml"
    path = root / label
    source = _read_text(path, label, violations)
    if source is None:
        return
    try:
        manifest = ET.fromstring(source)
    except ET.ParseError as error:
        violations.append(f"{label}: invalid XML ({error})")
        return

    for element in manifest.iter():
        tag = element.tag.rsplit("}", 1)[-1]
        if not tag.startswith("uses-permission"):
            continue
        permission = element.attrib.get(f"{ANDROID_NAMESPACE}name", "")
        normalized = permission.upper()
        if (
            permission in _FORBIDDEN_PERMISSIONS
            or normalized.endswith(_LOCATION_SUFFIX)
        ):
            violations.append(
                f"{label}: forbidden tracking/location permission {permission!r}"
            )


def _check_legal_limits(root: Path, violations: list[str]) -> None:
    compliance_label = "docs/legal/COMPLIANCE.md"
    dart_label = "lib/core/legal/cang_rules.dart"
    compliance = _read_text(root / compliance_label, compliance_label, violations)
    dart_source = _read_text(root / dart_label, dart_label, violations)
    if compliance is None or dart_source is None:
        return

    date_match = _LEGAL_DATE_PATTERN.search(compliance)
    if date_match is None:
        violations.append(
            f"{compliance_label}: missing 'Stand der Recherche' date"
        )
    else:
        try:
            dt.date.fromisoformat(date_match.group(1))
        except ValueError:
            violations.append(f"{compliance_label}: invalid legal research date")

    if date_match is not None:
        dart_date = re.search(
            r"const\s+String\s+legalStatusDate\s*=\s*'([^']+)'\s*;",
            dart_source,
        )
        if dart_date is None:
            violations.append(f"{dart_label}: legalStatusDate constant is missing")
        elif dart_date.group(1) != date_match.group(1):
            violations.append(
                f"{dart_label}: legalStatusDate {dart_date.group(1)!r} "
                f"does not match {compliance_label} ({date_match.group(1)!r})"
            )

    constants = {
        match.group("name"): float(match.group("value"))
        if "." in match.group("value")
        else int(match.group("value"))
        for match in _DART_CONSTANT_PATTERN.finditer(dart_source)
    }
    for name, expected in _DART_LIMITS.items():
        if name not in constants:
            violations.append(f"{dart_label}: required constant {name!r} is missing")
        elif constants[name] != expected:
            violations.append(
                f"{dart_label}: {name} is {constants[name]!r}; expected {expected!r}"
            )
        if not _COMPLIANCE_LIMIT_PATTERNS[name].search(compliance):
            violations.append(
                f"{compliance_label}: documented limit for {name} "
                f"does not match the required KCanG value {expected!r}"
            )


def _iter_localized_strings(value: Any, prefix: str = ""):
    if isinstance(value, dict):
        for key, child in value.items():
            if key.startswith("@"):
                continue
            child_prefix = f"{prefix}.{key}" if prefix else key
            yield from _iter_localized_strings(child, child_prefix)
    elif isinstance(value, list):
        for index, child in enumerate(value):
            yield from _iter_localized_strings(child, f"{prefix}[{index}]")
    elif isinstance(value, str):
        yield prefix, value


def _check_localizations(root: Path, violations: list[str]) -> None:
    directory = root / "lib/l10n"
    files = sorted(directory.glob("*.arb")) if directory.is_dir() else []
    if not files:
        violations.append("lib/l10n: no ARB localization files found")
        return

    for path in files:
        label = path.relative_to(root).as_posix()
        source = _read_text(path, label, violations)
        if source is None:
            continue
        try:
            document = json.loads(source)
        except json.JSONDecodeError as error:
            violations.append(f"{label}: invalid JSON/ARB ({error})")
            continue
        if not isinstance(document, dict):
            violations.append(f"{label}: ARB root must be a JSON object")
            continue

        for key, value in _iter_localized_strings(document):
            for term, pattern in _FORBIDDEN_COPY_PATTERNS:
                match = pattern.search(value)
                if match is not None:
                    violations.append(
                        f"{label}:{key}: forbidden sales/cannabis term "
                        f"{term!r} ({match.group(0)!r})"
                    )


def main(argv: list[str] | None = None) -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument(
        "--root",
        type=Path,
        default=Path(__file__).resolve().parents[2],
        help="repository root (defaults to the current script's repository)",
    )
    parser.add_argument(
        "--json",
        action="store_true",
        help="print a machine-readable JSON report",
    )
    args = parser.parse_args(argv)
    violations = check_store_compliance(args.root)
    report = {
        "status": "failed" if violations else "passed",
        "violations": violations,
    }
    if args.json:
        print(json.dumps(report, ensure_ascii=False, indent=2))
    elif violations:
        print(f"Store compliance check failed: {len(violations)} violation(s).")
        for violation in violations:
            print(f"- {violation}")
    else:
        print("Store compliance check passed.")
    return 1 if violations else 0


if __name__ == "__main__":
    sys.exit(main())
