from __future__ import annotations

import json
import sys
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(ROOT / "tool" / "assets"))

from build_c01_rig_blueprint import build_asset_slots, validate_blueprint  # noqa: E402
from measure_c01_alpha_bounds import build_report  # noqa: E402


class C01RigBlueprintTest(unittest.TestCase):
    @classmethod
    def setUpClass(cls) -> None:
        cls.manifest = json.loads(
            (ROOT / "game_assets/runtime/manifest.json").read_text(encoding="utf-8")
        )
        cls.blueprint = json.loads(
            (ROOT / "game_assets/runtime/characters/C01_character-male/rig_blueprint.json")
            .read_text(encoding="utf-8")
        )

    def test_all_81_modular_assets_are_classified_once(self) -> None:
        slots = build_asset_slots(self.manifest)
        self.assertEqual(len(slots), 81)
        self.assertEqual(len({item["assetId"] for item in slots}), 81)
        self.assertNotIn("unclassified", {item["slot"] for item in slots})

    def test_perspective_mapping_does_not_claim_missing_body_views(self) -> None:
        perspectives = self.blueprint["perspectives"]
        self.assertEqual(perspectives["front"]["status"], "partial")
        self.assertEqual(perspectives["three_quarter"]["status"], "head_and_face_only")
        self.assertEqual(perspectives["side"]["status"], "head_and_face_only")
        self.assertEqual(perspectives["back"]["status"], "partial")

    def test_joint_coordinates_are_normalized_and_unique(self) -> None:
        joints = self.blueprint["joints"]
        self.assertGreaterEqual(len(joints), 15)
        self.assertEqual(len({joint["id"] for joint in joints}), len(joints))
        for joint in joints:
            self.assertGreaterEqual(joint["x"], 0)
            self.assertLessEqual(joint["x"], 1)
            self.assertGreaterEqual(joint["y"], 0)
            self.assertLessEqual(joint["y"], 1)

    def test_blueprint_matches_runtime_manifest_and_is_not_falsely_render_ready(self) -> None:
        self.assertFalse(self.blueprint["calibration"]["renderReady"])
        self.assertEqual(validate_blueprint(self.blueprint, self.manifest), [])

    def test_alpha_report_measures_all_assets_without_guessing_pivots(self) -> None:
        report = build_report(self.manifest)
        self.assertEqual(report['assetCount'], 81)
        self.assertEqual(len(report['assets']), 81)
        self.assertTrue(all(item['measurement'] == 'pillow_alpha_channel_nonzero_bbox' for item in report['assets']))
        self.assertTrue(all(item['pivotStatus'] == 'not_inferred_requires_anatomical_review' for item in report['assets']))
        self.assertTrue(all(item['alphaBounds']['rightExclusive'] > item['alphaBounds']['left'] for item in report['assets']))

    def test_uncalibrated_anchors_block_render_ready(self) -> None:
        broken = json.loads(json.dumps(self.blueprint))
        broken["calibration"]["renderReady"] = True
        self.assertTrue(validate_blueprint(broken, self.manifest))


if __name__ == "__main__":
    unittest.main()
