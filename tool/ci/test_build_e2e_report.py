"""Unit tests for the Android E2E feedback report builder."""

from __future__ import annotations

import json
import os
import tempfile
import unittest
from contextlib import redirect_stdout
from io import StringIO
from pathlib import Path
from unittest.mock import patch

from build_e2e_report import main


class BuildE2EReportTest(unittest.TestCase):
    def run_report(self, out_dir: Path, **environment: str) -> dict[str, object]:
        with patch.dict(
            os.environ,
            {"E2E_OUT_DIR": str(out_dir), **environment},
            clear=True,
        ), redirect_stdout(StringIO()):
            self.assertEqual(main(), 0)
        return json.loads((out_dir / "report.json").read_text(encoding="utf-8"))

    def test_empty_input_writes_a_green_empty_report(self) -> None:
        with tempfile.TemporaryDirectory() as temporary:
            report = self.run_report(Path(temporary))

        self.assertEqual(report["status"], "passed")
        self.assertEqual(report["exitCode"], 0)
        self.assertEqual(report["scenarioCount"], 0)
        self.assertEqual(report["scenarios"], [])
        self.assertEqual(report["screenshots"], [])

    def test_malformed_log_records_and_exit_code_are_reported_as_failed(self) -> None:
        with tempfile.TemporaryDirectory() as temporary:
            out_dir = Path(temporary)
            logs = out_dir / "logs"
            logs.mkdir(parents=True)
            (logs / "test_output.log").write_text(
                "E2E_RESULT_JSON:{broken json}\n"
                "E2E_RESULT_JSON:[1, 2]\n"
                "E2E_RESULT_JSON:null\n",
                encoding="utf-8",
            )

            report = self.run_report(out_dir, E2E_EXIT_CODE="not-an-int")

        self.assertEqual(report["status"], "failed")
        self.assertEqual(report["exitCode"], 1)
        self.assertEqual(report["scenarioCount"], 0)
        self.assertEqual(report["scenarios"], [])

    def test_green_input_keeps_scenario_and_discovers_screenshots(self) -> None:
        with tempfile.TemporaryDirectory() as temporary:
            out_dir = Path(temporary)
            logs = out_dir / "logs"
            logs.mkdir(parents=True)
            (logs / "test_output.log").write_text(
                'E2E_RESULT_JSON:{"scenarioId":"03_s02_seedshop",'
                '"passed":true,"durationMs":125,"screenshots":["seedshop.png"]}\n',
                encoding="utf-8",
            )
            screenshot = out_dir / "screenshots" / "seedshop" / "screen.png"
            screenshot.parent.mkdir(parents=True)
            screenshot.write_bytes(b"png")

            report = self.run_report(
                out_dir,
                E2E_EXIT_CODE="0",
                E2E_BACKEND_USED="gh_emulator",
                E2E_SCENARIOS="03_s02_seedshop",
            )

        self.assertEqual(report["status"], "passed")
        self.assertEqual(report["backend"], "gh_emulator")
        self.assertEqual(report["scenariosFilter"], "03_s02_seedshop")
        self.assertEqual(report["scenarioCount"], 1)
        self.assertEqual(report["scenarios"][0]["scenarioId"], "03_s02_seedshop")
        self.assertEqual(report["screenshots"], ["screenshots/seedshop/screen.png"])


if __name__ == "__main__":
    unittest.main()
