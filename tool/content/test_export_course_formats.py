import unittest

from export_course_formats import export_course, parse_frontmatter


SAMPLE = """---
id: demo_course
title: "Demo-Kurs"
updatedAt: 2026-12-31
reviewStatus: needsReview
learningGoals:
  - "Ziel eins"
  - "Ziel zwei"
sources:
  - https://example.org/a
  - https://example.edu/b
  - https://example.net/c
---

# Basiswissen

## Einstieg

Ein kurzer Einstieg.

## Merke

Ein Merksatz.
"""


class ExportCourseFormatsTest(unittest.TestCase):
    def test_exports_all_three_formats_deterministically(self):
        first = export_course(SAMPLE)
        second = export_course(SAMPLE)
        self.assertEqual(first, second)
        self.assertEqual(set(first), {"ebook", "weedify", "weedtube"})
        self.assertEqual(first["ebook"]["metadata"]["id"], "demo_course")
        self.assertEqual(len(first["ebook"]["sections"]), 3)
        self.assertEqual(first["weedify"]["chapters"][1]["title"], "Einstieg")
        self.assertEqual(first["weedtube"]["scenes"][2]["heading"], "Merke")

    def test_preserves_review_status_without_approving(self):
        result = export_course(SAMPLE)
        self.assertEqual(result["ebook"]["metadata"]["reviewStatus"], "needsReview")
        self.assertEqual(result["weedify"]["metadata"]["reviewStatus"], "needsReview")
        self.assertEqual(result["weedtube"]["metadata"]["reviewStatus"], "needsReview")

    def test_rejects_missing_sources(self):
        invalid = SAMPLE.replace("  - https://example.org/a\n  - https://example.edu/b\n  - https://example.net/c\n", "")
        with self.assertRaisesRegex(ValueError, "sources"):
            export_course(invalid)

    def test_rejects_missing_frontmatter(self):
        with self.assertRaisesRegex(ValueError, "frontmatter"):
            parse_frontmatter("# No metadata")


if __name__ == "__main__":
    unittest.main()
