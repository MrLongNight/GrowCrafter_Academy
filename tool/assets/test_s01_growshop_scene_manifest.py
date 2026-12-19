import json
import re
import unittest
from collections import Counter, defaultdict
from pathlib import Path


ROOT = Path(__file__).resolve().parents[2]
SCENE = "S01_growshop"
LAYERS = ("l0_behind", "l1_base", "l2_dynamic", "l3_occlusion", "l4_fx_light")


class S01GrowshopSceneManifestTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.manifest = json.loads(
            (ROOT / "game_assets/scenes/S01_growshop/ASSET_MANIFEST.json").read_text(
                encoding="utf-8"
            )
        )
        cls.runtime = json.loads(
            (ROOT / "game_assets/runtime/manifest.json").read_text(encoding="utf-8")
        )
        cls.runtime_by_file = {entry["file"]: entry for entry in cls.runtime["assets"]}
        cls.metadata = []
        cls.metadata_by_group = defaultdict(list)
        for layer in LAYERS:
            layer_meta = json.loads(
                (
                    ROOT
                    / f"game_assets/scenes/{SCENE}/{layer}/assets_meta.json"
                ).read_text(encoding="utf-8")
            )
            for frame in layer_meta["assets"]:
                cls.metadata.append((layer, frame))
                cls.metadata_by_group[frame["integration"]["id"]].append(frame)

    def test_all_55_manifest_groups_have_complete_frame_metadata(self):
        manifest_by_id = {asset["id"]: asset for asset in self.manifest["assets"]}
        self.assertEqual(len(manifest_by_id), 55, "S01 must retain all 55 declared groups.")
        self.assertEqual(set(manifest_by_id), set(self.metadata_by_group))
        for asset_id, asset in manifest_by_id.items():
            frames = self.metadata_by_group[asset_id]
            self.assertEqual(
                len(frames),
                asset["frame_count"],
                f"S01/{asset_id}: expected {asset['frame_count']} frames, found {len(frames)}.",
            )
            for frame in frames:
                self.assertEqual(
                    frame["integration"]["layer"],
                    asset["layer"],
                    f"S01/{asset_id}/{frame['file']}: metadata layer mismatch.",
                )

    def test_every_approved_frame_is_present_in_runtime_bundle(self):
        for layer, frame in self.metadata:
            self.assertEqual(
                frame["status"],
                "OK",
                f"S01/{frame['integration']['id']}/{frame['file']}: source frame not OK.",
            )
            runtime_name = frame["file"].replace("_OK.webp", ".webp")
            runtime_path = f"game_assets/runtime/scenes/{SCENE}/{layer}/{runtime_name}"
            self.assertIn(
                runtime_path,
                self.runtime_by_file,
                f"S01/{frame['integration']['id']}/{frame['file']}: missing runtime frame.",
            )
            self.assertTrue(
                (ROOT / runtime_path).is_file(),
                f"S01/{frame['integration']['id']}/{runtime_name}: runtime file absent.",
            )
            runtime = self.runtime_by_file[runtime_path]
            self.assertEqual(runtime["status"], "approved", f"S01/{frame['file']}: not approved.")
            self.assertEqual(runtime["layer"], layer, f"S01/{frame['file']}: wrong runtime layer.")
            self.assertEqual(
                runtime["anchorSource"],
                frame["anchor_source"],
                f"S01/{frame['file']}: source anchor not propagated.",
            )
            self.assertEqual(
                runtime["anchorApplied"],
                frame["anchor_applied"],
                f"S01/{frame['file']}: processor anchor history changed.",
            )
            self.assertEqual(
                runtime["blendMode"],
                frame["blend_mode"],
                f"S01/{frame['file']}: blend mode mismatch.",
            )

    def test_layer_coverage_and_runtime_sequence_frames(self):
        expected = {
            "l0_behind": 44,
            "l1_base": 1,
            "l2_dynamic": 225,
            "l3_occlusion": 14,
            "l4_fx_light": 14,
        }
        actual = Counter(
            entry["layer"]
            for entry in self.runtime["assets"]
            if entry.get("status") == "approved"
            and f"/scenes/{SCENE}/" in entry.get("file", "")
        )
        self.assertEqual(dict(actual), expected, f"S01 layer coverage mismatch: {dict(actual)}")
        for layer, frame in self.metadata:
            sequence = frame.get("sequence")
            if not sequence:
                continue
            sequence_id = sequence["id"]
            group = [
                candidate
                for candidate_layer, candidate in self.metadata
                if candidate_layer == layer
                and candidate.get("sequence", {}).get("id") == sequence_id
            ]
            self.assertEqual(
                len(group),
                len(sequence["order"]),
                f"S01/{frame['integration']['id']}/{sequence_id}: incomplete sequence.",
            )
            frame_numbers = []
            for candidate in group:
                number = candidate.get("loop_frame")
                if number is None:
                    match = re.search(r"_f(\\d+)_OK\\.webp$", candidate["file"])
                    self.assertIsNotNone(
                        match,
                        f"S01/{frame['integration']['id']}/{sequence_id}: "
                        f"frame number missing for {candidate['file']}.",
                    )
                    number = int(match.group(1))
                frame_numbers.append(number)
            self.assertEqual(
                sorted(frame_numbers),
                sequence["order"],
                f"S01/{frame['integration']['id']}/{sequence_id}: frame order incomplete.",
            )

    def test_source_anchor_is_used_without_rewriting_processor_history(self):
        registry_source = (ROOT / "lib/game/asset_registry.dart").read_text(encoding="utf-8")
        stage_source = (ROOT / "lib/game/growshop_scene_stage.dart").read_text(
            encoding="utf-8"
        )
        self.assertIn("anchorSource: json['anchorSource']", registry_source)
        self.assertIn("anchorApplied: json['anchorApplied']", registry_source)
        self.assertIn("anchorSource ?? anchor", registry_source)
        self.assertIn("entry.placementAlignment", stage_source)
        deviations = [
            frame
            for _, frame in self.metadata
            if frame["anchor_source"] != frame["anchor_applied"]
        ]
        self.assertGreater(
            len(deviations),
            0,
            "S01 processor anchor deviations should remain diagnosable until reprocessed.",
        )

    def test_mismatched_retained_door_variant_is_not_rendered_as_a_doorbell(self):
        asset = next(
            item for item in self.manifest["assets"] if item["id"] == "door_states_bell"
        )
        self.assertEqual(asset["asset_status"], "retained_variant")
        stage_source = (ROOT / "lib/game/growshop_scene_stage.dart").read_text(
            encoding="utf-8"
        )
        self.assertIn("growshopS01ExcludedRetainedAssetIds", stage_source)
        self.assertNotIn("door_states_01_trans.webp", stage_source)
        self.assertNotIn("door_states_02_trans.webp", stage_source)


if __name__ == "__main__":
    unittest.main()
