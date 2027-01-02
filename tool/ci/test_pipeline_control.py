#!/usr/bin/env python3
"""Unit tests for tool/ci/pipeline_control.py."""

from __future__ import annotations

import sys
import tempfile
import unittest
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import pipeline_control as pc  # noqa: E402


class TestPipelineControl(unittest.TestCase):
    def test_missing_file_defaults_to_running(self) -> None:
        with tempfile.TemporaryDirectory() as tmp:
            root = Path(tmp)
            self.assertFalse(pc.is_pipeline_paused(root))
            self.assertTrue(pc.are_watchdog_alerts_enabled(root))

    def test_stop_start_and_alerts_only(self) -> None:
        with tempfile.TemporaryDirectory() as tmp:
            root = Path(tmp)
            pc.update_control(root, action="STOP_ALL", actor="ceo", reason="night")
            self.assertTrue(pc.is_pipeline_paused(root))
            self.assertTrue(pc.is_pipeline_paused(root, "WORLD"))
            self.assertFalse(pc.are_watchdog_alerts_enabled(root))

            pc.update_control(root, action="START_ALL", actor="ceo", reason="morning")
            self.assertFalse(pc.is_pipeline_paused(root))
            self.assertTrue(pc.are_watchdog_alerts_enabled(root))

            pc.update_control(root, action="PAUSE_ALERTS_ONLY", actor="ceo", reason="meeting")
            self.assertFalse(pc.is_pipeline_paused(root))
            self.assertFalse(pc.are_watchdog_alerts_enabled(root))

    def test_per_lane_pause_and_resume(self) -> None:
        with tempfile.TemporaryDirectory() as tmp:
            root = Path(tmp)
            pc.update_control(root, action="PAUSE_LANE:WORLD", actor="ceo")
            self.assertFalse(pc.is_pipeline_paused(root))
            self.assertTrue(pc.is_pipeline_paused(root, "WORLD"))
            self.assertFalse(pc.is_pipeline_paused(root, "ENGINE"))

            pc.update_control(root, action="RESUME_LANE:WORLD", actor="ceo")
            self.assertFalse(pc.is_pipeline_paused(root, "WORLD"))


    def test_sleep_mode_and_wake(self) -> None:
        with tempfile.TemporaryDirectory() as tmp:
            root = Path(tmp)
            ctrl = pc.update_control(root, action="SLEEP", actor="ceo", reason="evening")
            self.assertEqual(pc.get_pipeline_status(root), "SLEEP")
            self.assertEqual(ctrl["sleepMinutes"], 20)
            self.assertTrue(pc.is_pipeline_sleeping(root))
            self.assertTrue(pc.is_pipeline_paused(root))
            self.assertFalse(pc.are_watchdog_alerts_enabled(root))
            self.assertIn("SLEEP (20m)", pc.format_status_line(ctrl))

            ctrl_custom = pc.update_control(root, action="SLEEP", actor="ceo", sleep_minutes=15)
            self.assertEqual(ctrl_custom["sleepMinutes"], 15)
            ctrl_low = pc.update_control(root, action="SLEEP", actor="ceo", sleep_minutes=2)
            self.assertEqual(ctrl_low["sleepMinutes"], 10)
            ctrl_high = pc.update_control(root, action="SLEEP", actor="ceo", sleep_minutes=120)
            self.assertEqual(ctrl_high["sleepMinutes"], 60)

            pc.update_control(root, action="START_ALL", actor="ceo", reason="morning")
            self.assertEqual(pc.get_pipeline_status(root), "RUNNING")
            self.assertFalse(pc.is_pipeline_sleeping(root))
            self.assertFalse(pc.is_pipeline_paused(root))
            self.assertTrue(pc.are_watchdog_alerts_enabled(root))


if __name__ == "__main__":
    unittest.main()
