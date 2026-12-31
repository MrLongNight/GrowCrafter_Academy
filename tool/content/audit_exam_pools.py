#!/usr/bin/env python3
"""Read-only audit for runtime exam-pool JSON assets."""
from __future__ import annotations

import argparse
import json
import sys
from pathlib import Path
from urllib.parse import urlparse

DEFAULT_ROOT = Path("game_assets/runtime/content")
REQUIRED_POOL_FIELDS = ("id", "questions")
REQUIRED_QUESTION_FIELDS = (
    "id", "partId", "sectionRef", "text", "answers", "correctIndex",
    "explanation", "difficulty", "sources", "reviewStatus",
)
DIFFICULTIES = {"easy", "medium", "hard"}


def _independent_source_count(sources: list[object]) -> int:
    hosts: set[str] = set()
    for source in sources:
        if not isinstance(source, str):
            continue
        parsed = urlparse(source.strip())
        host = (parsed.hostname or "").lower()
        if host:
            hosts.add(host.removeprefix("www."))
    return len(hosts)


def audit_exam_pools(root: Path = DEFAULT_ROOT) -> list[str]:
    errors: list[str] = []
    if not root.is_dir():
        return [f"{root}: exam-pool root does not exist"]

    pool_ids: set[str] = set()
    question_ids: set[str] = set()
    files = sorted(root.rglob("*_pool.json"))
    if not files:
        return [f"{root}: no *_pool.json assets found"]

    for path in files:
        try:
            raw = path.read_bytes()
            text = raw.decode("utf-8")
        except (OSError, UnicodeDecodeError) as error:
            errors.append(f"{path}: unreadable UTF-8 JSON: {error}")
            continue
        try:
            payload = json.loads(text)
        except json.JSONDecodeError as error:
            errors.append(f"{path}:{error.lineno}: invalid JSON: {error.msg}")
            continue
        if not isinstance(payload, dict):
            errors.append(f"{path}: pool root must be an object")
            continue
        for field in REQUIRED_POOL_FIELDS:
            if field not in payload:
                errors.append(f"{path}: missing pool field {field}")
        pool_id = payload.get("id")
        if not isinstance(pool_id, str) or not pool_id.strip():
            errors.append(f"{path}: pool id must be a non-empty string")
        elif pool_id in pool_ids:
            errors.append(f"{path}: duplicate pool id {pool_id}")
        else:
            pool_ids.add(pool_id)

        questions = payload.get("questions")
        if not isinstance(questions, list):
            errors.append(f"{path}: questions must be a list")
            continue
        for index, question in enumerate(questions):
            label = f"{path}:questions[{index}]"
            if not isinstance(question, dict):
                errors.append(f"{label}: question must be an object")
                continue
            for field in REQUIRED_QUESTION_FIELDS:
                if field not in question:
                    errors.append(f"{label}: missing question field {field}")
            question_id = question.get("id")
            if not isinstance(question_id, str) or not question_id.strip():
                errors.append(f"{label}: id must be a non-empty string")
            elif question_id in question_ids:
                errors.append(f"{label}: duplicate question id {question_id}")
            else:
                question_ids.add(question_id)

            for field in ("partId", "sectionRef", "text", "explanation"):
                value = question.get(field)
                if not isinstance(value, str) or not value.strip():
                    errors.append(f"{label}: {field} must be a non-empty string")

            answers = question.get("answers")
            if (not isinstance(answers, list) or len(answers) != 4
                    or any(not isinstance(item, str) or not item.strip() for item in answers)
                    or len(set(answers)) != 4):
                errors.append(f"{label}: answers must contain four non-empty unique strings")
            correct_index = question.get("correctIndex")
            if (isinstance(correct_index, bool) or not isinstance(correct_index, int)
                    or correct_index < 0 or correct_index > 3):
                errors.append(f"{label}: correctIndex must be an integer from 0 to 3")
            if question.get("difficulty") not in DIFFICULTIES:
                errors.append(f"{label}: difficulty must be easy, medium or hard")

            sources = question.get("sources")
            if not isinstance(sources, list) or any(
                not isinstance(item, str) or not item.strip() for item in sources
            ):
                errors.append(f"{label}: sources must be a list of non-empty URLs")
            elif _independent_source_count(sources) < 3:
                errors.append(f"{label}: requires at least three independent source hosts")

            if question.get("reviewStatus") != "needsReview":
                errors.append(f"{label}: reviewStatus must remain needsReview")
    return errors


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--root", type=Path, default=DEFAULT_ROOT)
    errors = audit_exam_pools(parser.parse_args().root)
    if errors:
        print("\n".join(errors), file=sys.stderr)
        return 1
    print("Exam-pool audit passed.")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
