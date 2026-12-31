import json
import tempfile
import unittest
from pathlib import Path

from validate_content_release_gate import (
    EXAM_POOL_SIZE, UNIT_POOL_SIZE, GateError, parse_frontmatter,
    run_gate, validate_markdown, validate_pool, validate_question,
)


def question(part="T1_E01", status="needsReview"):
    return {
        "id": "q1", "partId": part, "sectionRef": "einstieg",
        "text": "Question?", "answers": ["A", "B", "C", "D"],
        "correctIndex": 0, "explanation": "Because.", "difficulty": "easy",
        "sources": ["https://example.org/a", "https://example.org/b"],
        "reviewStatus": status,
    }


def pool(count, part="T1_E01"):
    return {"id": "pool", "questions": [
        {**question(part), "id": f"q{i}"} for i in range(count)
    ]}


class ReleaseGateTests(unittest.TestCase):
    def test_question_fixture_defaults_to_needs_review(self):
        self.assertEqual(question()["reviewStatus"], "needsReview")

    def test_frontmatter_scalars_and_lists(self):
        meta = parse_frontmatter(
            "---\nid: T1_E01\ntitle: Intro\nupdatedAt: 2026-12-30\n"
            "reviewStatus: needsReview\nlearningGoals:\n  - Goal one\n"
            "sources:\n  - https://example.org/a\n---\n# Intro\n")
        self.assertEqual(meta["learningGoals"], ["Goal one"])
        self.assertEqual(meta["reviewStatus"], "needsReview")

    def test_frontmatter_required(self):
        with self.assertRaises(GateError):
            parse_frontmatter("# missing")

    def test_question_schema_and_review_gate(self):
        item = question("T1_E01", "needsReview")
        item["answers"] = ["A", "A", "", "D"]
        errors = validate_question(item, "T1_E01", False)
        self.assertTrue(any("four non-empty unique" in e for e in errors))
        self.assertFalse(any("must remain needsReview" in e for e in errors))
        self.assertEqual(item["reviewStatus"], "needsReview")

    def test_approved_question_is_rejected_without_mutating_status(self):
        item = question("T1_E01", "approved")
        errors = validate_question(item, "T1_E01", False)
        self.assertTrue(any("must remain needsReview" in e for e in errors))
        self.assertEqual(item["reviewStatus"], "approved")


    def test_markdown_requires_three_independent_sources(self):
        with tempfile.TemporaryDirectory() as tmp:
            root = Path(tmp)
            path = root / "T1_E01.md"
            base = ("---\nid: T1_E01\ntitle: Intro\nupdatedAt: 2026-12-30\n"
                    "reviewStatus: needsReview\nlearningGoals:\n  - Goal one\n"
                    "sources:\n  - https://example.org/a\n"
                    "  - https://example.org/b\n")
            path.write_text(base + "---\n# Intro\nBody\n", encoding="utf-8")
            errors = validate_markdown(path, root, "T1_E01", False)
            self.assertTrue(any("at least three independent sources" in e for e in errors))
            path.write_text(base + "  - https://example.org/c\n---\n# Intro\nBody\n",
                            encoding="utf-8")
            errors = validate_markdown(path, root, "T1_E01", False)
            self.assertFalse(any("at least three independent sources" in e for e in errors))

    def test_markdown_rejects_duplicate_sources(self):
        with tempfile.TemporaryDirectory() as tmp:
            root = Path(tmp)
            path = root / "T1_E01.md"
            path.write_text(
                "---\nid: T1_E01\ntitle: Intro\nupdatedAt: 2026-12-30\n"
                "reviewStatus: needsReview\nlearningGoals:\n  - Goal one\n"
                "sources:\n  - https://example.org/a\n"
                "  - https://example.org/a\n"
                "  - https://example.org/b\n---\n# Intro\nBody\n",
                encoding="utf-8")
            errors = validate_markdown(path, root, "T1_E01", False)
            self.assertTrue(any("at least three independent sources" in e for e in errors))

    def test_question_rejects_duplicate_sources(self):
        item = question()
        item["sources"] = ["https://example.org/a", "https://example.org/a"]
        errors = validate_question(item, "T1_E01", False)
        self.assertTrue(any("at least two distinct sources" in e for e in errors))

    def test_unit_pool_exactly_twenty(self):
        with tempfile.TemporaryDirectory() as tmp:
            root = Path(tmp)
            path = root / "pool.json"
            path.write_text(json.dumps(pool(19)), encoding="utf-8")
            self.assertTrue(any("expected exactly 20" in e for e in
                validate_pool(path, root, UNIT_POOL_SIZE, "T1_E01", False)))

    def test_stage_exam_exactly_thirty_five(self):
        with tempfile.TemporaryDirectory() as tmp:
            root = Path(tmp)
            path = root / "exam.json"
            path.write_text(json.dumps(pool(34)), encoding="utf-8")
            self.assertTrue(any("expected exactly 35" in e for e in
                validate_pool(path, root, EXAM_POOL_SIZE, None, False)))

    def test_missing_de_en_units_and_exam_fail_closed(self):
        with tempfile.TemporaryDirectory() as tmp:
            root = Path(tmp)
            data = root / "game_assets/runtime/data"
            data.mkdir(parents=True)
            tree = {"tracks": [{"track_id": "T1", "stages": [{
                "stage_id": "T1_S1", "units": [{"unit_id": "T1_E01"}]
            }]}]}
            (data / "skill_tree.json").write_text(json.dumps(tree), encoding="utf-8")
            errors = run_gate(root)
            self.assertTrue(any("content/de/T1_S1/T1_E01.md" in e for e in errors))
            self.assertTrue(any("content/en/T1_S1/T1_E01.md" in e for e in errors))
            self.assertTrue(any("T1_S1_exam_pool.json: required stage exam missing" in e
                                for e in errors))


if __name__ == "__main__":
    unittest.main()
