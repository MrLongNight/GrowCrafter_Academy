#!/usr/bin/env python3
"""Unit tests for tool/ci/ci_wait.py."""

from __future__ import annotations

import io
import unittest
from contextlib import redirect_stdout
from unittest import mock

import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import ci_wait  # noqa: E402


SAMPLE_WAIT = (
    "HEAD: abc1234 | CI: RUNNING (#1 @ abc1234) | APK: STALE\n"
    "IDLE_MIN: 5.0 (last specialist: abc1234) | ACTION: WAIT_CI\n"
    "OPEN E/W/C: 6/6/6 | READY E/W/C: 0/0/0 | REWORK E/W/C: 0/0/0\n"
)

SAMPLE_RED = (
    "HEAD: abc1234 | CI: RED (#1 @ abc1234) | APK: STALE\n"
    "IDLE_MIN: 2.0 (last specialist: abc1234) | ACTION: FIX_CI\n"
    "OPEN E/W/C: 6/6/6 | READY E/W/C: 0/0/0 | REWORK E/W/C: 0/0/0\n"
)

SAMPLE_IDLE = (
    "HEAD: abc1234 | CI: GREEN (#1 @ abc1234) | APK: OK\n"
    "IDLE_MIN: 45.2 (last specialist: abc1234) | ACTION: STOP_IDLE\n"
    "OPEN E/W/C: 6/6/6 | READY E/W/C: 0/0/0 | REWORK E/W/C: 0/0/0\n"
)

SAMPLE_READY = (
    "HEAD: abc1234 | CI: GREEN (#1 @ abc1234) | APK: OK\n"
    "IDLE_MIN: 5.0 (last specialist: abc1234) | ACTION: WAIT_NEXT\n"
    "OPEN E/W/C: 6/6/6 | READY E/W/C: 1/0/0 | REWORK E/W/C: 0/0/0\n"
)


class CiWaitTests(unittest.TestCase):
    def test_wakes_immediately_on_ci_failed(self) -> None:
        buf = io.StringIO()
        with (
            mock.patch.object(ci_wait, "get_remote_head", return_value="a" * 40),
            mock.patch.object(ci_wait, "run_ci_status", return_value=SAMPLE_RED),
            redirect_stdout(buf),
        ):
            code = ci_wait.main(["--max-seconds", "60", "--poll", "10"])
        self.assertEqual(code, ci_wait.EXIT_WAKE)
        self.assertIn("WAKE: CI_FAILED", buf.getvalue())

    def test_wakes_immediately_on_new_remote_commit(self) -> None:
        buf = io.StringIO()
        fake_time = [0.0, 0.0, 10.0]

        def monotonic() -> float:
            return fake_time.pop(0) if fake_time else 10.0

        with (
            mock.patch.object(
                ci_wait,
                "get_remote_head",
                side_effect=["a" * 40, "b" * 40],
            ),
            mock.patch.object(ci_wait, "run_ci_status", return_value=SAMPLE_WAIT),
            mock.patch.object(ci_wait.time, "sleep", return_value=None),
            mock.patch.object(ci_wait.time, "monotonic", side_effect=monotonic),
            redirect_stdout(buf),
        ):
            code = ci_wait.main(["--max-seconds", "60", "--poll", "10"])
        self.assertEqual(code, ci_wait.EXIT_WAKE)
        self.assertIn("WAIT 010s/60s", buf.getvalue())
        self.assertIn("WAKE: NEW_COMMIT", buf.getvalue())

    def test_idle_stop_exits_20(self) -> None:
        buf = io.StringIO()
        with (
            mock.patch.object(ci_wait, "get_remote_head", return_value="a" * 40),
            mock.patch.object(ci_wait, "run_ci_status", return_value=SAMPLE_IDLE),
            redirect_stdout(buf),
        ):
            code = ci_wait.main(["--max-seconds", "60", "--poll", "10", "--idle-stop", "40"])
        self.assertEqual(code, ci_wait.EXIT_IDLE_STOP)
        self.assertIn("STOP: IDLE", buf.getvalue())

    def test_timeout_prints_heartbeat_and_exits_10(self) -> None:
        buf = io.StringIO()
        fake_time = [0.0, 0.0, 10.0, 10.0]

        def monotonic() -> float:
            return fake_time.pop(0) if fake_time else 20.0

        with (
            mock.patch.object(ci_wait, "get_remote_head", return_value="a" * 40),
            mock.patch.object(ci_wait, "run_ci_status", return_value=SAMPLE_WAIT),
            mock.patch.object(ci_wait.time, "sleep", return_value=None),
            mock.patch.object(ci_wait.time, "monotonic", side_effect=monotonic),
            redirect_stdout(buf),
        ):
            code = ci_wait.main(["--max-seconds", "10", "--poll", "10"])
        self.assertEqual(code, ci_wait.EXIT_TIMEOUT)
        self.assertIn("WAIT 010s/10s", buf.getvalue())
        self.assertIn("TIMEOUT: NO_CHANGE", buf.getvalue())

    def test_check_only_exits_without_sleeping(self) -> None:
        buf = io.StringIO()
        with (
            mock.patch.object(ci_wait, "get_remote_head", return_value="a" * 40),
            mock.patch.object(ci_wait, "run_ci_status", return_value=SAMPLE_READY),
            mock.patch.object(ci_wait.time, "sleep") as sleep_mock,
            redirect_stdout(buf),
        ):
            code = ci_wait.main(["--check-only"])
        sleep_mock.assert_not_called()
        self.assertEqual(code, ci_wait.EXIT_WAKE)
        self.assertIn("WAKE: READY_FOR_QM", buf.getvalue())


if __name__ == "__main__":
    unittest.main()
