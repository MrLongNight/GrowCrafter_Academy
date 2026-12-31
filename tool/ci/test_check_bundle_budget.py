"""Unit tests for the runtime asset budget checker."""

from __future__ import annotations

import json
import tempfile
import unittest
from pathlib import Path
from unittest.mock import patch

from check_bundle_budget import inspect_runtime, main


class CheckBundleBudgetTest(unittest.TestCase):
    def test_clean_runtime_reports_sizes_without_modifying_files(self) -> None:
        with tempfile.TemporaryDirectory() as temporary:
            root = Path(temporary)
            asset = root / "models" / "plant.glb"
            asset.parent.mkdir()
            asset.write_bytes(b"runtime")
            before = asset.read_bytes()

            report = inspect_runtime(root)

            self.assertEqual(report["status"], "passed")
            self.assertEqual(report["fileCount"], 1)
            self.assertEqual(report["totalBytes"], len(before))
            self.assertEqual(asset.read_bytes(), before)

    def test_total_budget_is_exclusive(self) -> None:
        with tempfile.TemporaryDirectory() as temporary:
            root = Path(temporary)
            (root / "asset.bin").write_bytes(b"12345")
            with patch("check_bundle_budget.TOTAL_BUDGET_BYTES", 5):
                report = inspect_runtime(root)

        self.assertEqual(report["status"], "failed")
        self.assertEqual(report["violations"][0]["rule"], "runtime_total_bytes")

    def test_single_file_limit_is_enforced(self) -> None:
        with tempfile.TemporaryDirectory() as temporary:
            root = Path(temporary)
            (root / "large.glb").write_bytes(b"123456")
            with patch("check_bundle_budget.SINGLE_FILE_LIMIT_BYTES", 5):
                report = inspect_runtime(root)

        self.assertEqual(report["status"], "failed")
        self.assertEqual(report["violations"][0]["rule"], "single_file_limit")
        self.assertEqual(report["violations"][0]["files"][0]["path"], "large.glb")

    def test_forbidden_extensions_are_case_insensitive(self) -> None:
        with tempfile.TemporaryDirectory() as temporary:
            root = Path(temporary)
            (root / "legacy.PNG").write_bytes(b"image")
            (root / "sound.WaV").write_bytes(b"audio")
            report = inspect_runtime(root)

        self.assertEqual(report["status"], "failed")
        violation = next(v for v in report["violations"] if v["rule"] == "forbidden_formats")
        self.assertEqual(violation["files"], ["legacy.PNG", "sound.WaV"])

    def test_missing_runtime_directory_fails_cli_with_json(self) -> None:
        with tempfile.TemporaryDirectory() as temporary:
            missing = Path(temporary) / "missing"
            with patch("sys.stdout") as stdout:
                result = main(["--root", str(missing)])
                output = "".join(call.args[0] for call in stdout.write.call_args_list)

        self.assertEqual(result, 2)
        report = json.loads(output)
        self.assertEqual(report["status"], "failed")
        self.assertEqual(report["violations"][0]["rule"], "runtime_unavailable")

    def test_symlinks_are_reported_as_violations(self) -> None:
        with tempfile.TemporaryDirectory() as temporary:
            root = Path(temporary)
            target = root / "target.bin"
            target.write_bytes(b"data")
            link = root / "link.bin"
            link.symlink_to(target)
            report = inspect_runtime(root)

        self.assertEqual(report["status"], "failed")
        self.assertIn(
            "link.bin",
            next(v for v in report["violations"] if v["rule"] == "symlinks_not_allowed")["files"],
        )


if __name__ == "__main__":
    unittest.main()
