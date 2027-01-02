"""Offline unit tests for tool/ci/ci_status.py."""

from __future__ import annotations

import io
import tempfile
import unittest
from contextlib import redirect_stdout
from pathlib import Path

from ci_status import (
    collect_backlog_counts,
    determine_action,
    format_report,
    main,
    parse_apk_sha,
)


def _write_minimal_lanes(root: Path) -> None:
    tasks_dir = root / "docs" / "implementation" / "tasks"
    tasks_dir.mkdir(parents=True, exist_ok=True)
    for lane in ("ENGINE", "WORLD", "CONTENT"):
        (tasks_dir / f"{lane}.md").write_text(
            f"# Lane `{lane}`\n\n## `{lane}-01` · `P1` · `OPEN` — Sample\n",
            encoding="utf-8",
        )


class CiStatusTest(unittest.TestCase):
    def test_parse_apk_sha(self) -> None:
        self.assertEqual(parse_apk_sha("Latest DEV APK (b091e03)"), "b091e03")
        self.assertEqual(
            parse_apk_sha("Latest DEV APK (ABCDEF1234)"), "abcdef1234"
        )
        self.assertIsNone(parse_apk_sha("Latest DEV APK"))
        self.assertIsNone(parse_apk_sha("Latest DEV APK (xyz123)"))
        self.assertIsNone(parse_apk_sha("Latest DEV APK (abc12)"))

    def test_determine_action(self) -> None:
        self.assertEqual(determine_action("RED", 99.0, 40), "FIX_CI")
        self.assertEqual(determine_action("RUNNING", 99.0, 40), "WAIT_CI")
        self.assertEqual(determine_action("GREEN", 15.0, 40), "WAIT_NEXT")
        self.assertEqual(determine_action("GREEN", 40.0, 40), "STOP_IDLE")
        self.assertEqual(determine_action("GREEN", 120.0, 0), "WAIT_NEXT")
        self.assertEqual(determine_action("UNKNOWN", None, 40), "WAIT_NEXT")

    def test_collect_backlog_counts(self) -> None:
        with tempfile.TemporaryDirectory() as tmp:
            root = Path(tmp)
            impl = root / "docs" / "implementation"
            impl.mkdir(parents=True, exist_ok=True)
            (impl / "BACKLOG.md").write_text(
                "# Backlog\n\n"
                "## Reserve `ENGINE`\n"
                "## `DEV-28` · `P1` · `OPEN` — One\n"
                "## `DEV-29` · `P2` · `OPEN` — Two\n\n"
                "## Reserve `WORLD`\n"
                "## `WORLD-23` · `P1` · `OPEN` — Three\n\n"
                "## Reserve `CONTENT`\n"
                "## `CONTENT-38` · `P1` · `OPEN` — Four\n"
                "## `CONTENT-39` · `P1` · `OPEN` — Five\n"
                "## `CONTENT-40` · `P1` · `OPEN` — Six\n\n"
                "## Welle 5+ Ausblick\n"
                "## Not a task\n",
                encoding="utf-8",
            )
            counts = collect_backlog_counts(root)
        self.assertEqual(counts, {"ENGINE": 2, "WORLD": 1, "CONTENT": 3})

    def test_format_report_compact_and_optional_errors(self) -> None:
        base = {
            "head": "b091e03",
            "lastSpecialistSha": "d93ce55",
            "idleMinutes": 12.4,
            "ciStatus": "RED",
            "runId": 53191345668,
            "runSha": "b091e03",
            "failed": ["QA: Verify Dart formatting"],
            "apkStatus": "SYNC",
            "apkSha": "b091e03",
            "action": "FIX_CI",
            "lanes": {
                "ENGINE": {"OPEN": 6, "READY_FOR_QM": 0, "REWORK": 0},
                "WORLD": {"OPEN": 6, "READY_FOR_QM": 0, "REWORK": 3},
                "CONTENT": {"OPEN": 6, "READY_FOR_QM": 0, "REWORK": 0},
            },
            "workstockErrors": [],
            "backlog": {"ENGINE": 12, "WORLD": 12, "CONTENT": 18},
            "stalled": ["CONTENT(14.6h)"],
        }
        report_ok = format_report(base).splitlines()
        self.assertEqual(len(report_ok), 6)
        self.assertIn("FAILED: QA: Verify Dart formatting", report_ok[5])

        with_err = dict(base, workstockErrors=["bad heading"])
        report_err = format_report(with_err).splitlines()
        self.assertEqual(len(report_err), 7)
        self.assertEqual(report_err[6], "WORKSTOCK_ERRORS: 1")

    def test_main_skip_gh_offline(self) -> None:
        with tempfile.TemporaryDirectory() as tmp:
            root = Path(tmp)
            _write_minimal_lanes(root)
            buf = io.StringIO()
            with redirect_stdout(buf):
                rc = main(["--repo", str(root), "--skip-gh", "--idle-stop", "40"])
            output = buf.getvalue()
        self.assertEqual(rc, 0)
        lines = output.strip().splitlines()
        self.assertEqual(len(lines), 6)
        self.assertIn("CI: UNKNOWN", lines[0])
        self.assertIn("OPEN E/W/C: 1/1/1", lines[2])
        self.assertIn("BACKLOG E/W/C: 0/0/0", lines[3])

    def test_d3d_backlog_and_report_line(self) -> None:
        with tempfile.TemporaryDirectory() as tmp:
            root = Path(tmp)
            _write_minimal_lanes(root)
            d3d_path = root / "docs" / "implementation" / "tasks" / "3D_DESIGNER.md"
            d3d_path.write_text(
                "## `D3D-RIG-01` · `P0` · `OPEN` — Rig\n"
                "## `D3D-FACE-01` · `P0` · `REVIEW` — Face\n",
                encoding="utf-8",
            )
            (root / "docs" / "implementation" / "BACKLOG.md").write_text(
                "## Reserve `D3D`\n"
                "## `D3D-CHAR-02` · `P1` · `OPEN` — Next\n",
                encoding="utf-8",
            )
            self.assertEqual(collect_backlog_counts(root)["D3D"], 1)
            buf = io.StringIO()
            with redirect_stdout(buf):
                rc = main(["--repo", str(root), "--skip-gh"])
            output = buf.getvalue()
        self.assertEqual(rc, 0)
        self.assertIn("D3D: OPEN=1 | REWORK=0 | READY=0 | REVIEW=1 | BACKLOG=1", output)


if __name__ == "__main__":
    unittest.main()
