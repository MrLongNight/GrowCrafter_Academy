#!/usr/bin/env python3
"""Unit tests for tool/ci/ceo_inbox.py."""

from __future__ import annotations

import json
import sys
import tempfile
import unittest
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import ceo_inbox as ci  # noqa: E402


def _seed_inbox(root: Path) -> None:
    p = root / "ops" / "ceo_inbox.json"
    p.parent.mkdir(parents=True, exist_ok=True)
    p.write_text(
        json.dumps(
            {
                "schemaVersion": 1,
                "updatedAt": "",
                "decisions": [
                    {
                        "id": "DEC-1",
                        "taskId": "D3D-FACE-01",
                        "lane": "D3D",
                        "status": "OPEN",
                        "title": "Face review",
                        "note": "",
                        "updatedBy": "",
                        "updatedAt": "",
                    }
                ],
                "apkTests": [
                    {
                        "id": "APK-01",
                        "scene": "S04",
                        "title": "Tent test",
                        "whatToCheck": "Check 3D",
                        "status": "PENDING",
                        "testedApkSha": "",
                        "note": "",
                        "updatedBy": "",
                        "updatedAt": "",
                    }
                ],
            }
        ),
        encoding="utf-8",
    )


class TestCeoInbox(unittest.TestCase):
    def test_record_decision_verdict(self) -> None:
        with tempfile.TemporaryDirectory() as tmp:
            root = Path(tmp)
            _seed_inbox(root)
            res = ci.record_verdict(root, item_id="DEC-1", verdict="APPROVED", note="Sieht gut aus", actor="ceo")
            self.assertEqual(res["kind"], "decision")
            self.assertEqual(res["status"], "APPROVED")
            data = ci.load_inbox(root)
            self.assertEqual(data["decisions"][0]["status"], "APPROVED")
            self.assertEqual(data["decisions"][0]["note"], "Sieht gut aus")
            self.assertTrue(data["decisions"][0]["updatedAt"])

    def test_record_apk_test_verdict(self) -> None:
        with tempfile.TemporaryDirectory() as tmp:
            root = Path(tmp)
            _seed_inbox(root)
            res = ci.record_verdict(
                root,
                item_id="APK-01",
                verdict="FAIL",
                note="Pflanze zu klein",
                apk_sha="abc1234",
                actor="ceo",
            )
            self.assertEqual(res["kind"], "apk_test")
            self.assertEqual(res["status"], "FAIL")
            data = ci.load_inbox(root)
            self.assertEqual(data["apkTests"][0]["testedApkSha"], "abc1234")
            self.assertEqual(data["apkTests"][0]["note"], "Pflanze zu klein")

    def test_invalid_id_or_verdict_raises(self) -> None:
        with tempfile.TemporaryDirectory() as tmp:
            root = Path(tmp)
            _seed_inbox(root)
            with self.assertRaises(ValueError):
                ci.record_verdict(root, item_id="UNKNOWN", verdict="APPROVED")
            with self.assertRaises(ValueError):
                ci.record_verdict(root, item_id="DEC-1", verdict="PASS")
            with self.assertRaises(ValueError):
                ci.record_verdict(root, item_id="APK-01", verdict="APPROVED")


if __name__ == "__main__":
    unittest.main()
