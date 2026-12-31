"""Unit tests for the read-only store compliance checker."""

from __future__ import annotations

import json
import tempfile
import unittest
from pathlib import Path
from unittest.mock import patch

from check_store_compliance import check_store_compliance, main


_COMPLIANCE = """# Compliance

Stand der Recherche: 2026-12-10

| Regel | Inhalt |
|---|---|
| Besitz unterwegs | bis 25 g getrocknet |
| Besitz am Wohnsitz | bis 50 g getrocknet insgesamt |
| Eigenanbau | bis 3 lebende Pflanzen pro Person |
| Straftat | über 30 g unterwegs; über 60 g gesamt |
"""

_DART_RULES = """const String legalStatusDate = '2026-12-10';
const double maximumPublicPossessionGrams = 25;
const double maximumResidencePossessionGrams = 50;
const double criminalResidencePossessionThresholdGrams = 60;
const int maximumLivingPlants = 3;
"""


def _project(
    root: Path,
    *,
    permissions: tuple[str, ...] = (),
    dart_source: str = _DART_RULES,
    arb: dict[str, object] | None = None,
) -> None:
    compliance = root / "docs/legal/COMPLIANCE.md"
    compliance.parent.mkdir(parents=True)
    compliance.write_text(_COMPLIANCE, encoding="utf-8")

    dart = root / "lib/core/legal/cang_rules.dart"
    dart.parent.mkdir(parents=True)
    dart.write_text(dart_source, encoding="utf-8")

    manifest = root / "android/app/src/main/AndroidManifest.xml"
    manifest.parent.mkdir(parents=True)
    permission_xml = "".join(
        f'<uses-permission android:name="{permission}" />'
        for permission in permissions
    )
    manifest.write_text(
        f'<manifest xmlns:android="http://schemas.android.com/apk/res/android">'
        f"{permission_xml}</manifest>",
        encoding="utf-8",
    )

    localizations = root / "lib/l10n"
    localizations.mkdir(parents=True)
    (localizations / "app_de.arb").write_text(
        json.dumps(arb or {"title": "Lernspiel und Pflanzenpflege"}, ensure_ascii=False),
        encoding="utf-8",
    )


class StoreComplianceTest(unittest.TestCase):
    def test_valid_project_passes_without_modifying_sources(self) -> None:
        with tempfile.TemporaryDirectory() as temporary:
            root = Path(temporary)
            _project(
                root,
                permissions=(
                    "android.permission.POST_NOTIFICATIONS",
                    "android.permission.RECEIVE_BOOT_COMPLETED",
                ),
            )
            manifest = root / "android/app/src/main/AndroidManifest.xml"
            before = manifest.read_bytes()

            violations = check_store_compliance(root)

            self.assertEqual(violations, [])
            self.assertEqual(manifest.read_bytes(), before)

    def test_location_and_tracking_permissions_are_rejected(self) -> None:
        with tempfile.TemporaryDirectory() as temporary:
            root = Path(temporary)
            _project(
                root,
                permissions=(
                    "android.permission.ACCESS_FINE_LOCATION",
                    "com.google.android.gms.permission.AD_ID",
                    "android.permission.READ_PHONE_STATE",
                ),
            )

            violations = check_store_compliance(root)

        self.assertEqual(len(violations), 3)
        self.assertTrue(all("permission" in violation for violation in violations))

    def test_kcang_constants_must_match_the_compliance_reference(self) -> None:
        with tempfile.TemporaryDirectory() as temporary:
            root = Path(temporary)
            wrong_rules = _DART_RULES.replace(
                "maximumResidencePossessionGrams = 50",
                "maximumResidencePossessionGrams = 51",
            )
            _project(root, dart_source=wrong_rules)

            violations = check_store_compliance(root)

        self.assertTrue(
            any("maximumResidencePossessionGrams is 51" in item for item in violations)
        )

    def test_legal_status_date_must_match_reference_date(self) -> None:
        with tempfile.TemporaryDirectory() as temporary:
            root = Path(temporary)
            _project(
                root,
                dart_source=_DART_RULES.replace("2026-12-10", "2026-12-11"),
            )

            violations = check_store_compliance(root)

        self.assertTrue(any("legalStatusDate" in item for item in violations))

    def test_forbidden_sales_terms_are_found_in_localized_values(self) -> None:
        with tempfile.TemporaryDirectory() as temporary:
            root = Path(temporary)
            _project(
                root,
                arb={
                    "storeTitle": "Order weed now",
                    "storeDescription": "Verkauf und Händlerangebote",
                    "@storeTitle": {"description": "Metadata is not user copy"},
                },
            )

            violations = check_store_compliance(root)

        self.assertTrue(any("order weed" in item for item in violations))
        self.assertTrue(any("Verkauf" in item for item in violations))
        self.assertFalse(any("Metadata" in item for item in violations))

    def test_missing_and_invalid_files_are_reported(self) -> None:
        with tempfile.TemporaryDirectory() as temporary:
            root = Path(temporary)
            _project(root)
            arb = root / "lib/l10n/app_de.arb"
            arb.write_text("{broken", encoding="utf-8")

            violations = check_store_compliance(root)

        self.assertTrue(any("invalid JSON/ARB" in item for item in violations))

    def test_cli_emits_json_and_nonzero_exit_for_violations(self) -> None:
        with tempfile.TemporaryDirectory() as temporary:
            root = Path(temporary)
            _project(root, permissions=("android.permission.ACCESS_COARSE_LOCATION",))
            with patch("sys.stdout") as stdout:
                result = main(["--root", str(root), "--json"])
                output = "".join(
                    call.args[0] for call in stdout.write.call_args_list
                )

        report = json.loads(output)
        self.assertEqual(result, 1)
        self.assertEqual(report["status"], "failed")
        self.assertTrue(report["violations"])


if __name__ == "__main__":
    unittest.main()
