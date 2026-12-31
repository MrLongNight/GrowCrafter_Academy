#!/usr/bin/env python3
"""Read-only Android, KCanG and localization compliance checks."""

from __future__ import annotations

import argparse
import json
import re
import sys
import xml.etree.ElementTree as ET
from pathlib import Path
from typing import Any

ANDROID_NS = "{http://schemas.android.com/apk/res/android}"
_FORBIDDEN_PERMISSIONS = {
    "android.permission.ACCESS_FINE_LOCATION",
    "android.permission.ACCESS_COARSE_LOCATION",
    "android.permission.ACCESS_BACKGROUND_LOCATION",
    "android.permission.ACCESS_MEDIA_LOCATION",
    "com.google.android.gms.permission.AD_ID",
    "android.permission.READ_PHONE_STATE",
}
_REQUIRED_LIMITS = {
    "maximumPublicPossessionGrams": 25,
    "maximumResidencePossessionGrams": 50,
    "criminalResidencePossessionThresholdGrams": 60,
    "maximumLivingPlants": 3,
}
_LIMIT_PATTERN = re.compile(
    r"const\s+(?:double|int)\s+(\w+)\s*=\s*(\d+(?:\.\d+)?)\s*;"
)
_FORBIDDEN_TERMS = re.compile(
    r"\b(?:sell\w*|vend\w*|deal\w*|dealer|trade|traffic\w*|"
    r"dispensary|delivery|smoke|stoner|blunt|bong)\b|"
    r"\bprice\s+per\s+gram\b|\border\s+weed\b|\b420\b|"
    r"gras\s+kaufen|\bverkauf\w*|\bhändler\w*|\bhandel\w*|"
    r"\bliefer\w*",
    re.IGNORECASE,
)


def _finding(path: str, rule: str, detail: str) -> dict[str, str]:
    return {"path": path, "rule": rule, "detail": detail}


def inspect_compliance(root: Path) -> dict[str, Any]:
    """Check store-facing compliance constraints without modifying files."""
    root = root.resolve()
    findings: list[dict[str, str]] = []

    manifest_path = root / "android/app/src/main/AndroidManifest.xml"
    try:
        manifest = ET.parse(manifest_path).getroot()
        for element in manifest:
            if element.tag not in {"uses-permission", "uses-permission-sdk-23"}:
                continue
            permission = element.get(f"{ANDROID_NS}name", "")
            if permission in _FORBIDDEN_PERMISSIONS:
                findings.append(_finding(
                    manifest_path.relative_to(root).as_posix(),
                    "prohibited_permission",
                    f"prohibited tracking/location permission declared: {permission}",
                ))
    except (OSError, ET.ParseError) as error:
        findings.append(_finding(
            manifest_path.relative_to(root).as_posix(),
            "manifest_read_error",
            f"cannot parse Android manifest ({error})",
        ))

    rules_path = root / "lib/core/legal/cang_rules.dart"
    try:
        source = rules_path.read_text(encoding="utf-8")
        declared = {
            name: float(value) if "." in value else int(value)
            for name, value in _LIMIT_PATTERN.findall(source)
        }
        for name, expected in _REQUIRED_LIMITS.items():
            actual = declared.get(name)
            if actual != expected:
                findings.append(_finding(
                    rules_path.relative_to(root).as_posix(),
                    "k cang_limit_mismatch".replace(" ", ""),
                    f"{name} must be {expected}; found {actual!r}",
                ))
    except (OSError, UnicodeError) as error:
        findings.append(_finding(
            rules_path.relative_to(root).as_posix(),
            "rules_read_error",
            f"cannot read KCanG rules ({error})",
        ))

    localization_dir = root / "lib/l10n"
    arb_files = sorted(localization_dir.glob("*.arb")) if localization_dir.is_dir() else []
    if not arb_files:
        findings.append(_finding(
            "lib/l10n",
            "localization_directory_missing",
            "no localization ARB files found",
        ))
    for path in arb_files:
        relative = path.relative_to(root).as_posix()
        try:
            document = json.loads(path.read_text(encoding="utf-8"))
            if not isinstance(document, dict):
                raise ValueError("ARB root must be a JSON object")
        except (OSError, UnicodeError, json.JSONDecodeError, ValueError) as error:
            findings.append(_finding(
                relative, "arb_read_error", f"cannot parse ARB file ({error})"
            ))
            continue
        for key, value in document.items():
            if key.startswith("@") or not isinstance(value, str):
                continue
            if _FORBIDDEN_TERMS.search(value):
                findings.append(_finding(
                    relative,
                    "prohibited_store_wording",
                    f"prohibited sales/merchant wording in localization value {key!r}",
                ))

    findings.sort(key=lambda item: (item["path"], item["rule"], item["detail"]))
    return {
        "schemaVersion": 1,
        "status": "failed" if findings else "passed",
        "manifestChecked": True,
        "kCanGLimitsChecked": len(_REQUIRED_LIMITS),
        "arbFilesScanned": len(arb_files),
        "findings": findings,
    }


def main(argv: list[str] | None = None) -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--root", type=Path, default=Path(__file__).resolve().parents[2])
    parser.add_argument("--json", action="store_true", help="print a JSON report")
    args = parser.parse_args(argv)
    report = inspect_compliance(args.root)
    if args.json:
        print(json.dumps(report, ensure_ascii=False, indent=2, sort_keys=True))
    elif report["status"] == "passed":
        print(
            "Store compliance check passed "
            f"({report['kCanGLimitsChecked']} KCanG limits, "
            f"{report['arbFilesScanned']} ARB files)."
        )
    else:
        for item in report["findings"]:
            print(f"{item['path']}: {item['rule']}: {item['detail']}")
    return 1 if report["findings"] else 0


if __name__ == "__main__":
    sys.exit(main())
