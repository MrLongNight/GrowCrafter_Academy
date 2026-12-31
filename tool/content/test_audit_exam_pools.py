from __future__ import annotations

import json
import tempfile
import unittest
from pathlib import Path

from audit_exam_pools import audit_exam_pools


QUESTION = {
    "id": "q1",
    "partId": "part1",
    "sectionRef": "section1",
    "text": "Question?",
    "answers": ["A", "B", "C", "D"],
    "correctIndex": 0,
    "explanation": "Because.",
    "difficulty": "easy",
    "sources": [
        "https://example.org/a",
        "https://research.example.edu/b",
        "https://university.example.net/c",
    ],
    "reviewStatus": "needsReview",
}


class ExamPoolAuditTest(unittest.TestCase):
    def make_root(self, pools: list[dict] | None = None) -> Path:
        temporary = tempfile.TemporaryDirectory()
        self.addCleanup(temporary.cleanup)
        root = Path(temporary.name)
        payloads = pools if pools is not None else [
            {"id": "pool1", "questions": [QUESTION]}
        ]
        for index, payload in enumerate(payloads):
            (root / f"pool{index}_pool.json").write_text(
                json.dumps(payload), encoding="utf-8"
            )
        return root

    def test_accepts_valid_needs_review_pool(self) -> None:
        self.assertEqual(audit_exam_pools(self.make_root()), [])

    def test_reports_missing_required_question_fields(self) -> None:
        question = dict(QUESTION)
        del question["explanation"]
        errors = audit_exam_pools(
            self.make_root([{"id": "pool1", "questions": [question]}])
        )
        self.assertTrue(any("missing question field explanation" in e for e in errors))

    def test_rejects_duplicate_question_ids_across_pools(self) -> None:
        errors = audit_exam_pools(self.make_root([
            {"id": "pool1", "questions": [QUESTION]},
            {"id": "pool2", "questions": [QUESTION]},
        ]))
        self.assertTrue(any("duplicate question id q1" in e for e in errors))

    def test_requires_three_independent_source_hosts(self) -> None:
        question = dict(QUESTION)
        question["sources"] = [
            "https://example.org/a",
            "https://www.example.org/b",
            "https://example.org/c",
        ]
        errors = audit_exam_pools(
            self.make_root([{"id": "pool1", "questions": [question]}])
        )
        self.assertTrue(any("three independent source hosts" in e for e in errors))

    def test_rejects_approved_and_duplicate_answers(self) -> None:
        question = dict(QUESTION)
        question["reviewStatus"] = "approved"
        question["answers"] = ["A", "A", "C", "D"]
        errors = audit_exam_pools(
            self.make_root([{"id": "pool1", "questions": [question]}])
        )
        self.assertTrue(any("must remain needsReview" in e for e in errors))
        self.assertTrue(any("four non-empty unique strings" in e for e in errors))


if __name__ == "__main__":
    unittest.main()
