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

    def test_bare_opaque_and_black_directives_skip_keying(self):
        source = Image.new("RGB", (24, 24), (40, 80, 120))
        for directive in ("opaque", "black", "opaque_no_magenta", "black_#000000"):
            result, diag = remove_key_two_pass(source, background=directive)
            self.assertEqual(diag["profile"], "skipped", directive)
            self.assertEqual(result.getpixel((0, 0))[3], 255)

    def test_jpeg_dark_outline_has_zero_magenta_halo_and_preserves_solid_outline(self):
        import io
        from PIL import ImageDraw
        from process_game_assets import _border_key_ratio

        image = Image.new("RGB", (96, 96), (255, 0, 255))
        draw = ImageDraw.Draw(image)
        draw.ellipse((18, 18, 78, 78), fill=(45, 140, 55), outline=(35, 25, 20), width=5)
        buf = io.BytesIO()
        image.save(buf, format="JPEG", quality=70, subsampling=2)
        buf.seek(0)
        jpg = Image.open(buf)

        result, diag = remove_key_two_pass(jpg, background="magenta_#FF00FF", tolerance=12)

        self.assertEqual(result.getpixel((2, 2))[3], 0)
        self.assertEqual(result.getpixel((48, 48))[3], 255)
        self.assertLess(_border_key_ratio(result), 0.005)
        self.assertGreater(diag["stage_a_pixels"], 0)

    def test_translucent_white_steam_over_magenta_is_recovered_without_pink_cast(self):
        pixels = np.full((60, 60, 3), (255, 0, 255), dtype=np.uint8)
        # Solid coffee mug base at bottom
        pixels[35:54, 15:45] = (140, 85, 50)
        # Translucent 50% white steam wisp above mug blended onto #FF00FF -> (255, 128, 255)
        pixels[12:35, 25:35] = (255, 128, 255)

        result, _ = remove_key_two_pass(
            Image.fromarray(pixels, "RGB"), background="magenta_#FF00FF", tolerance=12
        )
        steam_px = result.getpixel((30, 22))
        self.assertGreater(steam_px[3], 80)
        self.assertLess(steam_px[3], 180)
        # Recovered steam RGB must be neutral white/light gray, NOT pink!
        self.assertLess(min(steam_px[0], steam_px[2]) - steam_px[1], 15)

    def test_high_contrast_object_with_translucent_glow_tail_is_not_low_contrast(self):
        pixels = np.full((64, 64, 3), (255, 0, 255), dtype=np.uint8)
        # High-contrast dark sensor housing
        pixels[10:28, 12:52] = (45, 45, 50)
        # Soft translucent red glow tail fading down toward magenta
        for y in range(28, 56):
            alpha = max(0.08, 0.55 * (1.0 - (y - 28) / 28.0))
            red = np.array([255.0, 35.0, 25.0])
            key = np.array([255.0, 0.0, 255.0])
            pixels[y, 16:48] = np.rint(alpha * red + (1.0 - alpha) * key).astype(np.uint8)

        result, diag = remove_key_two_pass(
            Image.fromarray(pixels, "RGB"), background="magenta_#FF00FF", tolerance=12
        )
        self.assertNotEqual(diag["profile"], "low_contrast")
        self.assertEqual(result.getpixel((32, 18))[3], 255)
        glow_px = result.getpixel((32, 42))
        self.assertGreater(glow_px[3], 20)
        self.assertLess(glow_px[3], 200)
        self.assertGreater(glow_px[0], glow_px[2] + 40)

    def test_interior_only_magenta_cutout_is_keyed_for_frame_overlay(self):
        pixels = np.full((64, 96, 3), (100, 166, 79), dtype=np.uint8)
        pixels[10:54, 14:82] = (255, 0, 255)
        result, _ = remove_key_two_pass(
            Image.fromarray(pixels, "RGB"), background="magenta_#FF00FF", tolerance=12
        )
        self.assertEqual(result.getpixel((48, 32))[3], 0)
        self.assertEqual(result.getpixel((0, 0))[3], 255)


if __name__ == "__main__":
    unittest.main()
