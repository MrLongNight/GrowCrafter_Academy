import json
import tempfile
import unittest
from pathlib import Path

import numpy as np
from PIL import Image

from process_game_assets import process_file
from two_pass_keyer import PROFILE_CONFIGS, remove_key_two_pass


class TwoPassKeyerTests(unittest.TestCase):
    def _sample(self, size=(48, 48)):
        image = Image.new("RGB", size, (255, 0, 255))
        pixels = np.asarray(image).copy()
        pixels[6:42, 6:42] = (32, 180, 72)
        pixels[19:24, 19:24] = (255, 0, 255)
        pixels[9:13, 9:13] = (255, 0, 255)
        return Image.fromarray(pixels, "RGB")

    def test_pass_a_removes_border_background_and_pass_b_removes_enclosed_regions(self):
        image = self._sample()
        result, diagnostics = remove_key_two_pass(
            image, background="magenta_#FF00FF", tolerance=10
        )
        pass_a = np.asarray(diagnostics["pass_a_mask"])
        pass_b = np.asarray(diagnostics["pass_b_mask"])
        final_alpha = np.asarray(result.getchannel("A"))

        self.assertEqual(int(pass_a[0, 0]), 0)
        self.assertEqual(int(pass_a[20, 20]), 255)
        self.assertEqual(int(pass_b[20, 20]), 0)
        self.assertEqual(int(final_alpha[20, 20]), 0)
        self.assertEqual(diagnostics["stage_b_enclosed_pixels"], 41)

    def test_manifest_keep_region_protects_real_magenta_object_detail(self):
        image = self._sample()
        result, diagnostics = remove_key_two_pass(
            image,
            background="magenta_#FF00FF",
            tolerance=10,
            keep_magenta_regions=[{"x": 8, "y": 8, "width": 6, "height": 6}],
        )
        alpha = np.asarray(result.getchannel("A"))
        self.assertEqual(int(alpha[10, 10]), 255)
        self.assertEqual(int(alpha[20, 20]), 0)
        self.assertEqual(diagnostics["stage_b_enclosed_pixels"], 25)

    def test_low_contrast_object_is_not_flood_removed_with_border_key(self):
        image = Image.new("RGB", (40, 40), (255, 0, 255))
        pixels = np.asarray(image).copy()
        pixels[8:32, 8:32] = (255, 38, 255)
        result, diagnostics = remove_key_two_pass(
            Image.fromarray(pixels), background="magenta_#FF00FF", tolerance=12
        )
        alpha = np.asarray(result.getchannel("A"))
        self.assertGreater(int(alpha[20, 20]), 240)
        self.assertEqual(diagnostics["profile"], "low_contrast")

    def test_profile_can_be_overridden_explicitly(self):
        _, diagnostics = remove_key_two_pass(
            self._sample(), background="magenta_#FF00FF", profile="fine_detail"
        )
        self.assertEqual(diagnostics["profile"], "fine_detail")
        self.assertIn("contrast_group", diagnostics["metrics"])

    def test_profile_catalog_targets_edge_detail_and_contrast_characteristics(self):
        self.assertEqual(
            set(PROFILE_CONFIGS),
            {"hard_edge", "soft_edge", "fine_detail", "low_contrast"},
        )

    def test_non_magenta_and_existing_alpha_sources_are_preserved(self):
        non_magenta = Image.new("RGBA", (16, 16), (0, 255, 0, 255))
        unchanged, skipped = remove_key_two_pass(non_magenta)
        self.assertEqual(unchanged.tobytes(), non_magenta.tobytes())
        self.assertEqual(skipped["profile"], "skipped")

        transparent_source = Image.new("RGBA", (16, 16), (255, 0, 255, 100))
        unchanged, _ = remove_key_two_pass(transparent_source)
        self.assertEqual(unchanged.tobytes(), transparent_source.tobytes())

    def test_declared_missing_key_fails_closed(self):
        source = Image.new("RGB", (16, 16), (20, 120, 45))
        with self.assertRaisesRegex(ValueError, "no visible source pixels matched"):
            remove_key_two_pass(source, background="magenta_#FF00FF")

    def test_bad_keep_region_is_rejected(self):
        with self.assertRaisesRegex(ValueError, "outside image size"):
            remove_key_two_pass(
                self._sample(),
                background="magenta_#FF00FF",
                keep_magenta_regions=[{"x": 90, "y": 0, "width": 2, "height": 2}],
            )

    def test_new_pipeline_integrates_alpha_diagnostics_into_normal_processing(self):
        with tempfile.TemporaryDirectory() as temporary:
            base = Path(temporary)
            root = base / "game_assets"
            folder = root / "scenes" / "S01_growshop" / "l2_dynamic"
            folder.mkdir(parents=True)
            source = folder / "test_sprite__trans__raw_NEW.png"
            self._sample((48, 48)).save(source)
            index_path = root / "scenes" / "S01_growshop" / "ASSET_IMPORT_INDEX.json"
            index_path.write_text(json.dumps({
                "schema_version": 2,
                "scene": "S01_growshop",
                "assets": [{
                    "id": "test_sprite",
                    "target_path": "game_assets/scenes/S01_growshop/l2_dynamic/test_sprite__trans__raw_NEW.png",
                    "background": "magenta_#FF00FF",
                    "key_tolerance": 10,
                }],
            }), encoding="utf-8")
            qa_dir = base / "qa"
            diagnostics_dir = qa_dir / "key-diagnostics"

            outputs, records, failures = process_file(
                source,
                root,
                qa_dir,
                keying_pipeline="two-pass",
                diagnostics_dir=diagnostics_dir,
            )

            self.assertEqual(len(outputs), 1)
            self.assertFalse(failures)
            self.assertEqual(records[0]["keying_pipeline"], "two_pass_v1")
            self.assertIn(records[0]["key_profile"], PROFILE_CONFIGS)
            self.assertTrue(Path(records[0]["key_diagnostics_image"]).is_file())
            self.assertTrue(Path(records[0]["key_diagnostics_metadata"]).is_file())
            metadata = json.loads(Path(records[0]["key_diagnostics_metadata"]).read_text())
            self.assertEqual(metadata["pipeline"], "two_pass_v1")
            self.assertEqual(len(metadata["frames"]), 1)


if __name__ == "__main__":
    unittest.main()
