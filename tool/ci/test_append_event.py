#!/usr/bin/env python3
"""Unit tests for tool/ci/append_event.py."""

from __future__ import annotations

import json
import sys
import tempfile
import unittest
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
from append_event import append_event, build_event, read_tail  # noqa: E402


class TestAppendEvent(unittest.TestCase):
    def test_append_single_line_and_tail(self) -> None:
        with tempfile.TemporaryDirectory() as tmp:
            p = Path(tmp) / "ops" / "events.ndjson"
            e1 = build_event(agent="antigravity", lane="WORLD", task="CHAR-15F", event="REVIEW", run_id="53216855790")
            e2 = build_event(agent="ci-fix", lane="CI", event="CI_FIX", sha="abc1234", note="line1\nline2")
            append_event(p, e1)
            append_event(p, e2)
            lines = read_tail(p, 5)
            self.assertEqual(len(lines), 2)
            self.assertEqual(json.loads(lines[0])["task"], "CHAR-15F")
            self.assertEqual(json.loads(lines[1])["note"], "line1 line2")
            self.assertEqual(len(read_tail(p, 1)), 1)

    def test_invalid_lane_raises(self) -> None:
        e_d3d = build_event(agent="gca_fb_3d", lane="D3D", task="D3D-RIG-01", event="READY_FOR_QM")
        self.assertEqual(e_d3d["lane"], "D3D")
        with self.assertRaises(ValueError):
            build_event(agent="x", lane="UNKNOWN", event="TEST")


if __name__ == "__main__":
    unittest.main()
