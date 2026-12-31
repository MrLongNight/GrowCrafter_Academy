"""Unit tests for the store compliance checker."""

from __future__ import annotations

import json
import tempfile
import unittest
from pathlib import Path
from unittest.mock import patch

from check_store_compliance import inspect_compliance, main


def _project(
    root: Path,
    *,
    manifest: str | None = None,
    rules: str | None = None,
    arb: dict[str, object] | None = None,
) -> None:
    manifest_path = root / "android/app/src/main/AndroidManifest.xml"
    manifest_path.parent.mkdir(parents=True, exist_ok=True)
    manifest_path.write_text(
        manifest
        or '<manifest xmlns:android="http://schemas.android.com/apk/res/android">'
        '<uses-permission android:name="android.permission.POST_NOTIFICATIONS"/>'
        '</manifest>',
        encoding="utf-8",
    )
    rules_path = root / "lib/core/legal/cang_rules.dart"
    rules_path.parent.mkdir(parents=True, exist_ok=True)
    rules_path.write_text(
        rules
        or "const double maximumPublicPossessionGrams = 25;\n"
        "const double maximumResidencePossessionGrams = 50;\n"
        "const double criminalResidencePossessionThresholdGrams = 60;\n"
        "const int maximumLivingPlants = 3;\n",
        encoding="utf-8",
    )
    localization = root / "lib/l10n/app_de.arb"
    localization.parent.mkdir(parents=True, exist_ok=True)
    localization.write_text(
        json.dumps(arb or {"@@locale": "de", "home_title": "Start"}),
        encoding="utf-8",
    )


class CheckStoreComplianceTest(unittest.TestCase):
    def test_compliant_project_passes(self) -> None:
        with tempfile.TemporaryDirectory() as temporary:
            root = Path(temporary)
            _project(root)
            report = inspect_compliance(root)
        self.assertEqual(report["status"], "passed")
        self.assertEqual(report["kCanGLimitsChecked"], 4)
        self.assertEqual(report["arbFilesScanned"], 1)

    def test_location_and_advertising_id_permissions_are_rejected(self) -> None:
        with tempfile.TemporaryDirectory() as temporary:
            root = Path(temporary)
            manifest = (
                '<manifest xmlns:android="http://schemas.android.com/apk/res/android">'
                '<uses-permission android:name="android.permission.ACCESS_FINE_LOCATION"/>'
                '<uses-permission android:name="com.google.android.gms.permission.AD_ID"/>'
                '</manifest>'
            )
            _project(root, manifest=manifest)
            report = inspect_compliance(root)
        violations = [item for item in report["findings"] if item["rule"] == "prohibited_permission"]
        self.assertEqual(len(violations), 2)

    def test_kcang_limit_drift_is_reported(self) -> None:
        with tempfile.TemporaryDirectory() as temporary:
            root = Path(temporary)
            _project(root, rules="const double maximumPublicPossessionGrams = 30;")
            report = inspect_compliance(root)
        mismatches = [item for item in report["findings"] if item["rule"] == "kcang_limit_mismatch"]
        self.assertEqual(len(mismatches), 4)
        self.assertTrue(any("maximumPublicPossessionGrams" in item["detail"] for item in mismatches))

    def test_prohibited_sales_wording_in_arb_is_rejected(self) -> None:
        with tempfile.TemporaryDirectory() as temporary:
            root = Path(temporary)
            _project(root, arb={"@@locale": "de", "shop_text": "Order weed for delivery"})
            report = inspect_compliance(root)
        self.assertTrue(any(item["rule"] == "prohibited_store_wording" for item in report["findings"]))

    def test_metadata_is_not_scanned_as_user_facing_copy(self) -> None:
        with tempfile.TemporaryDirectory() as temporary:
            root = Path(temporary)
            _project(root, arb={
                "@shop_text": {"description": "Avoid the word dealer in this explanation."},
                "shop_text": "Virtuelle Lerninhalte",
            })
            report = inspect_compliance(root)
        self.assertEqual(report["status"], "passed")

    def test_invalid_arb_and_manifest_are_reported(self) -> None:
        with tempfile.TemporaryDirectory() as temporary:
            root = Path(temporary)
            _project(root)
            (root / "android/app/src/main/AndroidManifest.xml").write_text("<manifest>", encoding="utf-8")
            (root / "lib/l10n/app_de.arb").write_text("{broken", encoding="utf-8")
            report = inspect_compliance(root)
        rules = {item["rule"] for item in report["findings"]}
        self.assertIn("manifest_read_error", rules)
        self.assertIn("arb_read_error", rules)

    def test_cli_json_report_and_exit_code(self) -> None:
        with tempfile.TemporaryDirectory() as temporary:
            root = Path(temporary)
            _project(root, arb={"@@locale": "de", "shop_text": "Dealer delivery"})
            with patch("sys.stdout") as stdout:
                result = main(["--root", str(root), "--json"])
                output = "".join(call.args[0] for call in stdout.write.call_args_list)
        report = json.loads(output)
        self.assertEqual(result, 1)
        self.assertEqual(report["status"], "failed")
        self.assertTrue(report["findings"])

if __name__ == "__main__":
    unittest.main()
