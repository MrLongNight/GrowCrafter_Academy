from __future__ import annotations

import tempfile
import unittest
from pathlib import Path

from report_review_status import build_report, inspect_file


VALID = """---
id: lesson
title: Lesson
updatedAt: 2026-12-31
reviewStatus: needsReview
learningGoals:
  - Goal
sources:
  - https://example.org
---

# Lesson
"""


class ReviewStatusReportTest(unittest.TestCase):
    def test_counts_statuses_per_track(self) -> None:
        with tempfile.TemporaryDirectory() as temp:
            root = Path(temp)
            (root / "t1").mkdir()
            (root / "t2").mkdir()
            (root / "t1" / "one.md").write_text(VALID, encoding="utf-8")
            (root / "t1" / "two.md").write_text(VALID.replace("needsReview", "approved"), encoding="utf-8")
            (root / "t2" / "three.md").write_text(VALID.replace("reviewStatus: needsReview\n", ""), encoding="utf-8")
            report = build_report(root)
        self.assertEqual(report["counts"]["t1"]["needsReview"], 1)
        self.assertEqual(report["counts"]["t1"]["approved"], 1)
        self.assertEqual(report["counts"]["t2"]["missing"], 1)

    def test_reports_missing_required_fields(self) -> None:
        with tempfile.TemporaryDirectory() as temp:
            path = Path(temp) / "broken.md"
            path.write_text(VALID.replace("title: Lesson\n", ""), encoding="utf-8")
            status, errors = inspect_file(path)
        self.assertEqual(status, "needsReview")
        self.assertIn("missing field title", errors)

    def test_reports_invalid_frontmatter_delimiters(self) -> None:
        with tempfile.TemporaryDirectory() as temp:
            path = Path(temp) / "broken.md"
            path.write_text("# no frontmatter\n", encoding="utf-8")
            status, errors = inspect_file(path)
        self.assertIsNone(status)
        self.assertIn("missing opening frontmatter delimiter", errors)


if __name__ == "__main__":
    unittest.main()
