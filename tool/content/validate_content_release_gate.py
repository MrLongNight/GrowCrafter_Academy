#!/usr/bin/env python3
"""Read-only, fail-closed validator for GrowCrafter runtime learning content."""
from __future__ import annotations
import argparse
import json
import re
import sys
import urllib.error
import urllib.request
from pathlib import Path

UNIT_POOL_SIZE = 20
EXAM_POOL_SIZE = 35
URL_RE = re.compile(r"^https://[^\s]+$", re.I)
FRONTMATTER_RE = re.compile(r"\A---\s*\n(.*?)\n---\s*(?:\n|\Z)", re.S)


class GateError(ValueError):
    pass


def parse_frontmatter(markdown: str) -> dict:
    match = FRONTMATTER_RE.match(markdown)
    if not match:
        raise GateError("missing YAML frontmatter")
    result, list_key = {}, None
    for line in match.group(1).splitlines():
        if not line.strip() or line.lstrip().startswith("#"):
            continue
        if line.startswith("  - ") and list_key:
            result[list_key].append(line[4:].strip().strip('"\''))
            continue
        if ":" not in line:
            raise GateError(f"unsupported frontmatter line: {line}")
        key, value = (part.strip() for part in line.split(":", 1))
        list_key = None
        result[key] = value.strip('"\'') if value else []
        if not value:
            list_key = key
    return result


def _label(path: Path, root: Path) -> str:
    try:
        return str(path.relative_to(root))
    except ValueError:
        return str(path)


def validate_urls(values, check_urls: bool) -> list[str]:
    if not isinstance(values, list):
        return ["sources must be a list"]
    errors = []
    for url in values:
        if not isinstance(url, str) or not URL_RE.fullmatch(url):
            errors.append(f"invalid HTTPS source URL: {url!r}")
            continue
        if check_urls:
            request = urllib.request.Request(
                url, method="HEAD",
                headers={"User-Agent": "GrowCrafter-Content-Gate/1.0"})
            try:
                with urllib.request.urlopen(request, timeout=10) as response:
                    if response.status >= 400:
                        errors.append(f"source returned HTTP {response.status}: {url}")
            except (urllib.error.URLError, TimeoutError, ValueError) as exc:
                errors.append(f"source unreachable: {url} ({exc})")
    return errors


def count_distinct_sources(values) -> int:
    """Count distinct non-empty source URL strings without changing review data."""
    if not isinstance(values, list):
        return 0
    return len({value.strip() for value in values
                if isinstance(value, str) and value.strip()})


def validate_question(item, expected_part, check_urls: bool) -> list[str]:
    if not isinstance(item, dict):
        return ["question must be an object"]
    errors = []
    required = ("id", "partId", "sectionRef", "text", "answers", "correctIndex",
                "explanation", "difficulty", "sources", "reviewStatus")
    errors.extend(f"question missing {key}" for key in required if key not in item)
    for key in ("id", "partId", "sectionRef", "text", "explanation"):
        if not isinstance(item.get(key), str) or not item[key].strip():
            errors.append(f"{key} must be a non-empty string")
    if expected_part is not None and item.get("partId") != expected_part:
        errors.append(f"partId must be {expected_part}")
    answers = item.get("answers")
    if (not isinstance(answers, list) or len(answers) != 4 or
        any(not isinstance(a, str) or not a.strip() for a in answers) or
        len(set(answers)) != 4):
        errors.append("answers must contain four non-empty unique strings")
    index = item.get("correctIndex")
    if not isinstance(index, int) or isinstance(index, bool) or not 0 <= index < 4:
        errors.append("correctIndex must be an integer from 0 to 3")
    if item.get("difficulty") not in ("easy", "medium", "hard"):
        errors.append("difficulty must be easy, medium or hard")
    sources = item.get("sources")
    if count_distinct_sources(sources) < 2:
        errors.append("at least two distinct sources are required")
    errors.extend(validate_urls(sources, check_urls))
    status = item.get("reviewStatus")
    if status != "needsReview":
        errors.append(f"question {item.get('id', '<unknown>')} must remain needsReview")
    return errors


def validate_pool(path: Path, root: Path, count: int, expected_part,
                  check_urls: bool) -> list[str]:
    name = _label(path, root)
    try:
        data = json.loads(path.read_text(encoding="utf-8"))
    except (OSError, UnicodeError, json.JSONDecodeError) as exc:
        return [f"{name}: invalid or unreadable JSON ({exc})"]
    if not isinstance(data, dict) or not isinstance(data.get("id"), str) or not data["id"].strip():
        return [f"{name}: pool id must be a non-empty string"]
    questions = data.get("questions")
    if not isinstance(questions, list) or len(questions) != count:
        actual = len(questions) if isinstance(questions, list) else "not a list"
        return [f"{name}: expected exactly {count} questions, got {actual}"]
    errors, ids = [], set()
    for number, item in enumerate(questions, 1):
        errors.extend(f"{name} question {number}: {error}"
                      for error in validate_question(item, expected_part, check_urls))
        if isinstance(item, dict) and isinstance(item.get("id"), str):
            if item["id"] in ids:
                errors.append(f"{name}: duplicate question id {item['id']}")
            ids.add(item["id"])
    return errors


def validate_markdown(path: Path, root: Path, part_id: str,
                      check_urls: bool) -> list[str]:
    name = _label(path, root)
    try:
        markdown = path.read_text(encoding="utf-8")
        meta = parse_frontmatter(markdown)
    except (OSError, UnicodeError, GateError) as exc:
        return [f"{name}: {exc}"]
    errors = []
    for key in ("id", "title", "updatedAt"):
        if not isinstance(meta.get(key), str) or not meta[key].strip():
            errors.append(f"{name}: frontmatter {key} is required")
    if meta.get("id") != part_id:
        errors.append(f"{name}: frontmatter id must be {part_id}")
    status = meta.get("reviewStatus")
    if status != "needsReview":
        errors.append(f"{name}: reviewStatus must remain needsReview")
    goals = meta.get("learningGoals")
    if not isinstance(goals, list) or not goals or any(
        not isinstance(goal, str) or not goal.strip() for goal in goals):
        errors.append(f"{name}: learningGoals must be a non-empty list")
    sources = meta.get("sources")
    if count_distinct_sources(sources) < 3:
        errors.append(f"{name}: at least three independent sources are required")
    errors.extend(f"{name}: {error}" for error in validate_urls(sources, check_urls))
    if not re.search(r"^#{1,6}\s+\S", markdown, re.M):
        errors.append(f"{name}: markdown has no headings")
    return errors


def run_gate(root: Path | None = None, check_urls: bool = False) -> list[str]:
    root = (root or Path(__file__).resolve().parents[2]).resolve()
    content_root = root / "game_assets/runtime/content"
    try:
        tree = json.loads((root / "game_assets/runtime/data/skill_tree.json").read_text(
            encoding="utf-8"))
    except (OSError, UnicodeError, json.JSONDecodeError) as exc:
        return [f"cannot load skill tree: {exc}"]
    tracks = tree.get("tracks") if isinstance(tree, dict) else None
    if not isinstance(tracks, list) or not tracks:
        return ["skill tree has no tracks"]
    errors = []
    for track in tracks:
        if not isinstance(track, dict) or not isinstance(track.get("track_id"), str):
            errors.append("invalid track entry")
            continue
        stages = track.get("stages")
        if not isinstance(stages, list) or not stages:
            errors.append(f"{track['track_id']}: stages missing")
            continue
        for stage in stages:
            if not isinstance(stage, dict):
                errors.append(f"{track['track_id']}: invalid stage")
                continue
            course_id = stage.get("stage_id")
            units = stage.get("units")
            if not isinstance(course_id, str) or not course_id:
                errors.append(f"{track['track_id']}: stage_id missing")
                continue
            if not isinstance(units, list) or not units:
                errors.append(f"{course_id}: units missing")
                continue
            for language in ("de", "en"):
                folder = content_root / language / course_id
                exam = folder / f"{course_id}_exam_pool.json"
                if not exam.is_file():
                    errors.append(f"{_label(exam, root)}: required stage exam missing")
                else:
                    errors.extend(validate_pool(exam, root, EXAM_POOL_SIZE, None, check_urls))
                for unit in units:
                    part_id = unit.get("unit_id") if isinstance(unit, dict) else None
                    if not isinstance(part_id, str) or not part_id:
                        errors.append(f"{course_id}: invalid unit entry")
                        continue
                    md, pool = folder / f"{part_id}.md", folder / f"{part_id}_pool.json"
                    if not md.is_file():
                        errors.append(f"{_label(md, root)}: required unit missing")
                    else:
                        errors.extend(validate_markdown(md, root, part_id, check_urls))
                    if not pool.is_file():
                        errors.append(f"{_label(pool, root)}: required unit pool missing")
                    else:
                        errors.extend(validate_pool(pool, root, UNIT_POOL_SIZE, part_id, check_urls))
    return errors


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--check-urls", action="store_true",
                        help="check HTTPS sources with HEAD and a 10-second timeout")
    args = parser.parse_args()
    errors = run_gate(check_urls=args.check_urls)
    if errors:
        print(f"CONTENT RELEASE GATE: FAIL ({len(errors)} issue(s))")
        print("\n".join(f"- {error}" for error in errors))
        return 1
    print("CONTENT RELEASE GATE: PASS")
    return 0


if __name__ == "__main__":
    sys.exit(main())
