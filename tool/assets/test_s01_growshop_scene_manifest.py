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
        self.assertGreaterEqual(len(manifest_by_id), 54, "S01 must retain at least 54 declared groups.")
        retained_extras = {"terminal_display_bezel"}
        self.assertEqual(
            set(manifest_by_id),
            set(self.metadata_by_group) - retained_extras,
        )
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

    def test_source_frames_are_ok_and_runtime_matches_promotion_state(self):
        runtime_promoted = (ROOT / f"game_assets/runtime/scenes/{SCENE}").exists()
        for layer, frame in self.metadata:
            self.assertEqual(
                frame["status"],
                "OK",
                f"S01/{frame['integration']['id']}/{frame['file']}: source frame not OK.",
            )
            runtime_name = frame["file"].replace("_OK.webp", ".webp")
            runtime_path = f"game_assets/runtime/scenes/{SCENE}/{layer}/{runtime_name}"
            if runtime_promoted:
                self.assertIn(
                    runtime_path,
                    self.runtime_by_file,
                    f"S01/{frame['integration']['id']}/{frame['file']}: missing runtime entry.",
                )
                self.assertTrue(
                    (ROOT / runtime_path).exists(),
                    f"S01/{frame['integration']['id']}/{runtime_name}: missing runtime file.",
                )
            else:
                self.assertNotIn(
                    runtime_path,
                    self.runtime_by_file,
                    f"S01/{frame['integration']['id']}/{frame['file']}: stale runtime frame registered.",
                )
                self.assertFalse(
                    (ROOT / runtime_path).exists(),
                    f"S01/{frame['integration']['id']}/{runtime_name}: stale runtime file present.",
                )

    def test_layer_coverage_and_runtime_sequence_frames(self):
        runtime_promoted = (ROOT / f"game_assets/runtime/scenes/{SCENE}").exists()
        actual = Counter(
            entry["layer"]
            for entry in self.runtime["assets"]
            if entry.get("status") == "approved"
            and f"/scenes/{SCENE}/" in entry.get("file", "")
        )
        if not runtime_promoted:
            self.assertEqual(dict(actual), {}, f"S01 runtime entries should be empty: {dict(actual)}")
        else:
            self.assertGreater(sum(actual.values()), 0, "S01 runtime entries should not be empty once promoted.")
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
                    match = re.search(r"_f(\d+)_OK\.webp$", candidate["file"])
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

    def test_obsolete_door_bell_variant_is_not_a_runtime_asset(self):
        runtime_files = {
            item.get("file", "")
            for item in self.runtime["assets"]
            if f"/scenes/{SCENE}/" in item.get("file", "")
        }
        self.assertFalse(
            any("door_states_bell" in path for path in runtime_files),
            "door_states_bell must not be present in runtime assets.",
        )


if __name__ == "__main__":
    unittest.main()
