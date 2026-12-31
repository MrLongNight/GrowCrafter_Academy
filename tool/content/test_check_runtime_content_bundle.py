from __future__ import annotations

import tempfile
import unittest
from pathlib import Path

from check_runtime_content_bundle import validate_bundle


FRONTMATTER = """---
id: lesson
title: Lesson
updatedAt: 2026-12-10
reviewStatus: needsReview
learningGoals:
  - Goal
sources:
  - https://example.org/source
---

# Lesson
"""


class RuntimeContentBundleTest(unittest.TestCase):
    def make_root(self, de: str = FRONTMATTER, en: str | None = FRONTMATTER) -> Path:
        temp = tempfile.TemporaryDirectory()
        self.addCleanup(temp.cleanup)
        root = Path(temp.name)
        (root / "de").mkdir()
        (root / "en").mkdir()
        (root / "de" / "lesson.md").write_text(de, encoding="utf-8", newline="")
        if en is not None:
            (root / "en" / "lesson.md").write_text(en, encoding="utf-8", newline="")
        return root

    def test_valid_mirrored_bundle(self) -> None:
        self.assertEqual(validate_bundle(self.make_root()), [])

    def test_reports_missing_english_mirror(self) -> None:
        errors = validate_bundle(self.make_root(en=None))
        self.assertTrue(any("missing EN mirror: lesson.md" in error for error in errors))

    def test_rejects_approved_content(self) -> None:
        errors = validate_bundle(self.make_root(de=FRONTMATTER.replace("needsReview", "approved")))
        self.assertTrue(any("approved is forbidden" in error for error in errors))

    def test_reports_missing_required_frontmatter(self) -> None:
        broken = FRONTMATTER.replace("title: Lesson\\n", "")
        errors = validate_bundle(self.make_root(de=broken))
        self.assertTrue(any("missing frontmatter field title" in error for error in errors))

    def test_rejects_crlf_and_missing_final_lf(self) -> None:
        broken = FRONTMATTER.replace("\\n", "\\r\\n").rstrip("\\r\\n")
        errors = validate_bundle(self.make_root(de=broken))
        self.assertTrue(any("line endings must be LF" in error for error in errors))
        self.assertTrue(any("missing final LF" in error for error in errors))


if __name__ == "__main__":
    unittest.main()
