#!/usr/bin/env python3
"""Compare stage XP labels in review SVGs with the runtime skill tree."""
from __future__ import annotations

import argparse
import json
import re
import sys
import xml.etree.ElementTree as ET
from pathlib import Path

SVG_NS = "{http://www.w3.org/2000/svg}"
DEFAULT_SKILL_TREE = Path("game_assets/runtime/data/skill_tree.json")
DEFAULT_SVGS = (
    Path("docs/content_review/svg/t8_seed_track_overview.svg"),
    Path("docs/content_review/svg/t9_harvest_curing_overview.svg"),
)
STAGE_ID = re.compile(r"^(T[0-9]+_S[0-9]+)\s")
XP_VALUE = re.compile(r"\+(\d+)\s*XP\b")


def svg_stage_xp(path: Path) -> dict[str, int]:
    root = ET.parse(path).getroot()
    texts = list(root.iter(f"{SVG_NS}text"))
    result: dict[str, int] = {}
    for index, element in enumerate(texts[:-1]):
        match = STAGE_ID.match("".join(element.itertext()).strip())
        if not match:
            continue
        metadata = "".join(texts[index + 1].itertext()).strip()
        xp = XP_VALUE.search(metadata)
        if xp is None:
            raise ValueError(f"{path}: {match.group(1)} has no XP value in following metadata")
        stage_id = match.group(1)
        if stage_id in result:
            raise ValueError(f"{path}: duplicate stage {stage_id}")
        result[stage_id] = int(xp.group(1))
    if not result:
        raise ValueError(f"{path}: no stage XP labels found")
    return result


def skill_tree_stage_xp(path: Path) -> dict[str, int]:
    data = json.loads(path.read_text(encoding="utf-8"))
    return {
        stage["stage_id"]: int(stage["exam"]["xp_reward"])
        for track in data.get("tracks", [])
        for stage in track.get("stages", [])
        if stage.get("stage_id", "").startswith(("T8_", "T9_"))
    }


def compare_xp(svg_paths: tuple[Path, ...], skill_tree_path: Path) -> list[str]:
    expected = skill_tree_stage_xp(skill_tree_path)
    actual: dict[str, int] = {}
    errors: list[str] = []
    for path in svg_paths:
        try:
            for stage_id, xp in svg_stage_xp(path).items():
                if stage_id in actual:
                    errors.append(f"{stage_id}: duplicate stage across SVGs")
                else:
                    actual[stage_id] = xp
        except (OSError, ET.ParseError, ValueError) as error:
            errors.append(str(error))
    for stage_id in sorted(set(expected) | set(actual)):
        if stage_id not in expected:
            errors.append(f"{stage_id}: missing from skill_tree.json")
        elif stage_id not in actual:
            errors.append(f"{stage_id}: missing from SVGs")
        elif actual[stage_id] != expected[stage_id]:
            errors.append(f"{stage_id}: SVG has {actual[stage_id]} XP; skill_tree.json has {expected[stage_id]} XP")
    return errors


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--skill-tree", type=Path, default=DEFAULT_SKILL_TREE)
    parser.add_argument("--svg", type=Path, action="append", dest="svgs")
    args = parser.parse_args()
    errors = compare_xp(tuple(args.svgs or DEFAULT_SVGS), args.skill_tree)
    if errors:
        print("\n".join(errors), file=sys.stderr)
        return 1
    print("SVG XP values match skill_tree.json.")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
