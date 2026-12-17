#!/usr/bin/env python3
"""Build and validate the C01 modular character rig blueprint.

The generator derives the asset inventory and perspective tags from the
approved runtime manifest. Anatomical landmarks are deliberately maintained
as reviewed blueprint data; this tool never guesses per-image pivots.
"""
from __future__ import annotations

import argparse
import json
import re
from pathlib import Path
from typing import Any

ROOT = Path(__file__).resolve().parents[2]
MANIFEST_PATH = ROOT / "game_assets/runtime/manifest.json"
BLUEPRINT_PATH = ROOT / "game_assets/runtime/characters/C01_character-male/rig_blueprint.json"


def classify_asset(asset: dict[str, Any]) -> dict[str, Any] | None:
    file_name = Path(asset["file"]).name
    slot = "unclassified"
    perspective = "shared"
    z_index = 0
    kind = "sprite"

    match = re.fullmatch(r"c01_character-male_body_(\d+)_trans\.webp", file_name)
    if match:
        number = int(match.group(1))
        mapping = {
            1: ("torso_front", "front", 40),
            2: ("pelvis_front", "front", 30),
            3: ("torso_back", "back", 40),
            4: ("arm_upper_generic", "front", 50),
            5: ("arm_forearm_generic", "front", 60),
            6: ("leg_upper_front", "front", 20),
            7: ("leg_lower_front", "front", 15),
            8: ("shoe_three_quarter", "three_quarter", 10),
            9: ("pelvis_back", "back", 30),
        }
        if number not in mapping:
            raise ValueError(f"Unknown C01 body asset: {file_name}")
        slot, perspective, z_index = mapping[number]
        kind = "body_part"
    else:
        match = re.fullmatch(r"c01_character-male_head_hands_(\d+)_trans\.webp", file_name)
        if match:
            number = int(match.group(1))
            if number <= 4:
                slot = ("head_three_quarter", "head_front", "head_side", "head_back")[number - 1]
                perspective = ("three_quarter", "front", "side", "back")[number - 1]
                z_index, kind = 80, "head"
            elif number <= 8:
                slot = f"hand_pose_{number - 4:02d}"
                perspective, z_index, kind = "shared_hand_pose", 70, "hand_pose"
            else:
                raise ValueError(f"Unknown C01 head/hands asset: {file_name}")
        else:
            match = re.fullmatch(
                r"c01_character-male_face_parts_(3q|front|side)_(\d+)_trans\.webp",
                file_name,
            )
            if match:
                view, variant = match.groups()
                slot = f"face_{view}_variant_{variant}"
                perspective = "three_quarter" if view == "3q" else view
                z_index, kind = 90, "face_overlay"
            else:
                match = re.fullmatch(
                    r"c01_character-male_hands_(device|extra)_(\d+)_trans\.webp",
                    file_name,
                )
                if not match:
                    raise ValueError(f"Unmapped C01 asset: {file_name}")
                hand_type, variant = match.groups()
                slot = f"hand_{hand_type}_pose_{variant}"
                perspective, z_index, kind = "interaction_pose", 70, "hand_pose"

    return {
        "assetId": asset["id"],
        "file": asset["file"],
        "slot": slot,
        "kind": kind,
        "perspective": perspective,
        "side": "unassigned",
        "zIndex": z_index,
        "anchor": {
            "x": None,
            "y": None,
            "unit": "normalized_asset_bounds",
            "status": "needs_alpha_bbox_calibration",
        },
        "mirrorAllowed": False,
        "enabled": False,
    }


def build_asset_slots(manifest: dict[str, Any]) -> list[dict[str, Any]]:
    assets = [
        asset for asset in manifest.get("assets", [])
        if asset.get("file", "").startswith("game_assets/runtime/sprites/characters/C01_character-male/")
        and asset.get("id") != "character_c01_full_front_reference"
    ]
    slots = [classify_asset(asset) for asset in assets]
    if len(slots) != 81:
        raise ValueError(f"Expected 81 modular C01 assets, found {len(slots)}")
    if len({slot["assetId"] for slot in slots}) != len(slots):
        raise ValueError("Duplicate C01 asset IDs in runtime manifest")
    return sorted(slots, key=lambda item: item["assetId"])


def validate_blueprint(blueprint: dict[str, Any], manifest: dict[str, Any]) -> list[str]:
    errors: list[str] = []
    expected = build_asset_slots(manifest)
    actual = blueprint.get("assetSlots", [])
    expected_by_id = {item["assetId"]: item for item in expected}
    actual_by_id = {item.get("assetId"): item for item in actual}

    if set(expected_by_id) != set(actual_by_id):
        errors.append("Blueprint asset IDs do not match the approved runtime manifest.")
    for asset_id, expected_item in expected_by_id.items():
        actual_item = actual_by_id.get(asset_id)
        if actual_item is None:
            continue
        for field in ("file", "slot", "kind", "perspective", "zIndex"):
            if actual_item.get(field) != expected_item[field]:
                errors.append(f"{asset_id}: incorrect {field}.")
        anchor = actual_item.get("anchor", {})
        if anchor.get("status") == "calibrated" and (
            not isinstance(anchor.get("x"), (int, float))
            or not isinstance(anchor.get("y"), (int, float))
            or not 0 <= anchor["x"] <= 1
            or not 0 <= anchor["y"] <= 1
        ):
            errors.append(f"{asset_id}: calibrated anchor must be normalized 0..1.")

    for joint in blueprint.get("joints", []):
        for axis in ("x", "y"):
            value = joint.get(axis)
            if not isinstance(value, (int, float)) or not 0 <= value <= 1:
                errors.append(f"Joint {joint.get('id')}: {axis} must be normalized 0..1.")
    if len({joint.get("id") for joint in blueprint.get("joints", [])}) != len(blueprint.get("joints", [])):
        errors.append("Joint IDs must be unique.")
    if blueprint.get("calibration", {}).get("renderReady") is True and any(
        item.get("anchor", {}).get("status") != "calibrated" for item in actual
    ):
        errors.append("Rig cannot be render-ready while asset anchors are uncalibrated.")
    return errors


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--write", action="store_true", help="Regenerate assetSlots from the runtime manifest.")
    args = parser.parse_args()
    manifest = json.loads(MANIFEST_PATH.read_text(encoding="utf-8"))
    blueprint = json.loads(BLUEPRINT_PATH.read_text(encoding="utf-8"))
    if args.write:
        blueprint["assetSlots"] = build_asset_slots(manifest)
        BLUEPRINT_PATH.write_text(json.dumps(blueprint, indent=2) + "\n", encoding="utf-8")
    errors = validate_blueprint(blueprint, manifest)
    if errors:
        print("\n".join(errors))
        return 1
    print(f"C01 rig blueprint valid: {len(blueprint['assetSlots'])} modular assets, {len(blueprint['joints'])} joints.")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
