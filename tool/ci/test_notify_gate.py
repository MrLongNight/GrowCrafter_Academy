#!/usr/bin/env python3
"""Unit tests for tool/ci/notify_gate.py (no network required)."""

from __future__ import annotations

import os
import sys
import tempfile
import unittest
from datetime import datetime, timedelta, timezone
from pathlib import Path
from unittest import mock

sys.path.insert(0, str(Path(__file__).resolve().parent))
import notify_gate  # noqa: E402


class TestNotifyGate(unittest.TestCase):
    def setUp(self) -> None:
        self.now = datetime(2027, 1, 2, 12, 0, 0, tzinfo=timezone.utc)

    def test_dedupe_one_shot_and_cooldown(self) -> None:
        state = {"schemaVersion": 1, "sent": {}}
        state["sent"]["char-done:123"] = (self.now - timedelta(days=2)).strftime("%Y-%m-%dT%H:%M:%SZ")
        self.assertFalse(notify_gate.should_send(state, "char-done:123", self.now, one_shot=True, cooldown_minutes=0))

        state["sent"]["stalled:WORLD"] = (self.now - timedelta(hours=2)).strftime("%Y-%m-%dT%H:%M:%SZ")
        self.assertFalse(notify_gate.should_send(state, "stalled:WORLD", self.now, one_shot=False, cooldown_minutes=240))

        state["sent"]["stalled:ENGINE"] = (self.now - timedelta(hours=5)).strftime("%Y-%m-%dT%H:%M:%SZ")
        self.assertTrue(notify_gate.should_send(state, "stalled:ENGINE", self.now, one_shot=False, cooldown_minutes=240))

    def test_evaluate_alerts_rules(self) -> None:
        alerts_recent_red = notify_gate.evaluate_alerts(
            now_utc=self.now,
            slug="MrLongNight/GrowCrafter_Academy",
            open_counts={"ENGINE": 0, "WORLD": 6, "CONTENT": 0},
            ready_counts={"ENGINE": 0, "WORLD": 0, "CONTENT": 6},
            lane_idle_minutes={"ENGINE": 120.0, "WORLD": 50.0, "CONTENT": 180.0},
            backlog_counts={"ENGINE": 4, "WORLD": 32, "CONTENT": 20},
            latest_dev_run={
                "databaseId": 10,
                "status": "completed",
                "conclusion": "failure",
                "headSha": "abcdef1234567",
                "updatedAt": (self.now - timedelta(minutes=15)).strftime("%Y-%m-%dT%H:%M:%SZ"),
                "url": "https://example.com/run/10",
            },
            latest_char_run={
                "databaseId": 20,
                "status": "completed",
                "conclusion": "success",
                "updatedAt": (self.now - timedelta(minutes=5)).strftime("%Y-%m-%dT%H:%M:%SZ"),
                "url": "https://example.com/run/20",
            },
            apk_sha="deadbeef",
        )
        keys = {a["key"] for a in alerts_recent_red}
        self.assertNotIn("stalled:ENGINE", keys)  # OPEN == 0
        self.assertIn("lane-starved:CONTENT", keys)  # OPEN == 0 & READY_FOR_QM == 6
        self.assertIn("stalled:WORLD", keys)
        self.assertNotIn("ci-red:abcdef1", keys)  # < 30 min
        self.assertIn("char-done:20", keys)
        self.assertIn("apk-ready:deadbeef", keys)
        self.assertIn("backlog-low:ENGINE", keys)
        self.assertNotIn("backlog-low:WORLD", keys)

        # Now make red CI older than 30 minutes
        alerts_old_red = notify_gate.evaluate_alerts(
            now_utc=self.now,
            slug="MrLongNight/GrowCrafter_Academy",
            open_counts={"ENGINE": 6, "WORLD": 6, "CONTENT": 6},
            lane_idle_minutes={"ENGINE": 0, "WORLD": 0, "CONTENT": 0},
            backlog_counts={"ENGINE": 10, "WORLD": 10, "CONTENT": 10},
            latest_dev_run={
                "databaseId": 11,
                "status": "completed",
                "conclusion": "failure",
                "headSha": "abcdef1234567",
                "updatedAt": (self.now - timedelta(minutes=45)).strftime("%Y-%m-%dT%H:%M:%SZ"),
                "url": "https://example.com/run/11",
            },
            latest_char_run=None,
            apk_sha=None,
        )
        self.assertEqual([a["key"] for a in alerts_old_red], ["ci-red:abcdef1"])

    def test_missing_ntfy_topic_exits_zero(self) -> None:
        with tempfile.TemporaryDirectory() as tmp:
            state_path = Path(tmp) / "state.json"
            fake_live = {
                "slug": "MrLongNight/GrowCrafter_Academy",
                "open_counts": {"ENGINE": 6, "WORLD": 6, "CONTENT": 6},
                "lane_idle_minutes": {"ENGINE": 10.0, "WORLD": 10.0, "CONTENT": 10.0},
                "backlog_counts": {"ENGINE": 20, "WORLD": 20, "CONTENT": 20},
                "latest_dev_run": None,
                "latest_char_run": None,
                "apk_sha": "abc1234",
            }
            with mock.patch.dict(os.environ, {"NTFY_TOPIC": ""}, clear=False), \
                 mock.patch.object(notify_gate, "gather_live_inputs", return_value=fake_live), \
                 mock.patch.object(sys, "argv", ["notify_gate.py", "--state-file", str(state_path)]):
                rc = notify_gate.main()
            self.assertEqual(rc, 0)

    def test_d3d_alerts(self) -> None:
        alerts = notify_gate.evaluate_alerts(
            now_utc=self.now,
            slug="MrLongNight/GrowCrafter_Academy",
            open_counts={"ENGINE": 6, "WORLD": 6, "CONTENT": 6},
            lane_idle_minutes={"ENGINE": 0, "WORLD": 0, "CONTENT": 0},
            backlog_counts={"ENGINE": 10, "WORLD": 10, "CONTENT": 10},
            latest_dev_run=None,
            latest_char_run=None,
            apk_sha=None,
            d3d_counts={"READY_FOR_QM": 1, "REVIEW": 2},
            d3d_backlog=2,
        )
        keys = {a["key"] for a in alerts}
        self.assertEqual(keys, {"d3d-ready", "d3d-review", "backlog-low:D3D"})

    def test_build_fcm_payload_and_dispatch(self) -> None:
        alert = {
            "key": "apk-ready:abc1234",
            "title": "GCA: Neue Dev-APK",
            "message": "Bereit",
            "priority": "high",
            "click": "https://example.com/apk",
        }
        payload = notify_gate.build_fcm_payload("dev-tok", alert)
        self.assertEqual(payload["message"]["token"], "dev-tok")
        self.assertEqual(payload["message"]["data"]["title"], "GCA: Neue Dev-APK")
        self.assertEqual(payload["message"]["webpush"]["fcm_options"]["link"], "https://example.com/apk")

        with tempfile.TemporaryDirectory() as tmp:
            state_path = Path(tmp) / "state.json"
            fake_live = {
                "slug": "MrLongNight/GrowCrafter_Academy",
                "open_counts": {"ENGINE": 6, "WORLD": 6, "CONTENT": 6},
                "lane_idle_minutes": {"ENGINE": 10.0, "WORLD": 10.0, "CONTENT": 10.0},
                "backlog_counts": {"ENGINE": 20, "WORLD": 20, "CONTENT": 20},
                "latest_dev_run": None,
                "latest_char_run": None,
                "apk_sha": "abc1234",
            }
            fake_sa = '{"project_id":"demo","client_email":"a@b","private_key":"k"}'
            with mock.patch.dict(
                os.environ,
                {"NTFY_TOPIC": "", "FCM_SERVICE_ACCOUNT_JSON": fake_sa, "FCM_DEVICE_TOKEN": "dev-tok"},
                clear=False,
            ), mock.patch.object(
                notify_gate, "gather_live_inputs", return_value=fake_live
            ), mock.patch.object(
                notify_gate, "fetch_fcm_access_token", return_value="tok"
            ), mock.patch.object(
                notify_gate, "send_fcm"
            ) as send_fcm_mock, mock.patch.object(
                sys, "argv", ["notify_gate.py", "--state-file", str(state_path)]
            ):
                rc = notify_gate.main()
            self.assertEqual(rc, 0)
            send_fcm_mock.assert_called_once()


if __name__ == "__main__":
    unittest.main()
