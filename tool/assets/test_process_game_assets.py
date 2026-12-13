import tempfile
import unittest
from pathlib import Path

from PIL import Image, ImageDraw

from process_game_assets import (
    contain, parse_source_name, process_file, qa_fail, remove_key,
    slice_grid, trim_alpha, _has_processed,
)
from process_audio import parse_audio_source_name, _peak_correction_db
from sync_ok_to_runtime import _runtime_rel
from sync_drive_transfer import transfer_target_path


class GameAssetPipelineTests(unittest.TestCase):
    def test_parse_grid_and_loop_schema(self):
        grid = parse_source_name("shelf_set_a__grid4x2__s_NEW.png")
        loop = parse_source_name("shop_cat__loop6x1__s_NEW.webp")
        self.assertEqual((grid["mode"], grid["cols"], grid["rows"]), ("grid", 4, 2))
        self.assertEqual((loop["mode"], loop["cols"], loop["rows"]), ("loop", 6, 1))

    def test_rejects_noncanonical_source_name(self):
        with self.assertRaises(ValueError):
            parse_source_name("bad image name.png")

    def test_edge_connected_key_removed_but_enclosed_key_preserved(self):
        image = Image.new("RGB", (40, 40), (255, 0, 255))
        draw = ImageDraw.Draw(image)
        draw.rectangle((7, 7, 32, 32), fill=(20, 140, 45))
        draw.rectangle((15, 15, 24, 24), fill=(255, 0, 255))
        result = remove_key(image)
        self.assertEqual(result.getpixel((0, 0))[3], 0)
        self.assertEqual(result.getpixel((19, 19))[3], 255)
        self.assertEqual(result.getpixel((10, 10))[3], 255)

    def test_existing_alpha_is_preserved(self):
        image = Image.new("RGBA", (12, 12), (255, 0, 255, 255))
        image.putpixel((4, 4), (30, 50, 70, 64))
        result = remove_key(image)
        self.assertEqual(result.getpixel((4, 4))[3], 64)
        self.assertEqual(result.getpixel((0, 0))[3], 255)

    def test_trim_adds_padding_and_reports_original_bounds(self):
        image = Image.new("RGBA", (20, 20), (0, 0, 0, 0))
        image.putpixel((10, 10), (255, 255, 255, 255))
        trimmed, bounds = trim_alpha(image, 2)
        self.assertEqual(bounds, (10, 10, 11, 11))
        self.assertEqual(trimmed.size, (5, 5))

    def test_contain_preserves_aspect_ratio_and_target_canvas(self):
        image = Image.new("RGBA", (100, 50), (20, 30, 40, 255))
        fitted = contain(image, (120, 90))
        self.assertEqual(fitted.size, (120, 90))
        self.assertEqual(fitted.getchannel("A").getbbox(), (0, 15, 120, 75))

    def test_grid_is_row_major_and_covers_all_pixels(self):
        image = Image.new("RGB", (21, 10), "red")
        ImageDraw.Draw(image).rectangle((11, 0, 20, 9), fill="blue")
        cells = slice_grid(image, 2, 1)
        self.assertEqual(len(cells), 2)
        self.assertEqual(cells[0].size, (10, 10))
        self.assertEqual(cells[1].size, (11, 10))
        self.assertEqual(cells[1].getpixel((2, 2)), (0, 0, 255))

    def test_empty_alpha_fails_qa(self):
        self.assertIn("leere Zelle", qa_fail(Image.new("RGBA", (32, 32), (0, 0, 0, 0))))

    def test_original_grid_cut_edge_is_reported(self):
        image = Image.new("RGBA", (32, 32), (40, 70, 80, 255))
        self.assertIn("Zellkante", qa_fail(image, check_cell_edges=True))

    def test_trans_processing_keeps_input_and_writes_webp_qa(self):
        with tempfile.TemporaryDirectory() as temp:
            folder = Path(temp)
            source = folder / "leaf__trans__xs_NEW.png"
            image = Image.new("RGB", (40, 40), (255, 0, 255))
            ImageDraw.Draw(image).ellipse((10, 5, 29, 34), fill=(45, 130, 35))
            image.save(source)
            original = source.read_bytes()
            outputs, records, failures = process_file(source, folder, folder / "qa")
            self.assertEqual(source.read_bytes(), original)
            self.assertEqual(len(outputs), 1)
            self.assertTrue(outputs[0].name.endswith("_trans_QA.webp"))
            self.assertEqual(records[0]["status"], "QA")
            self.assertFalse(failures)
            with Image.open(outputs[0]) as actual:
                self.assertEqual(actual.size, (120, 90))

    def test_loop_outputs_share_canvas_and_bottom_center_anchor(self):
        with tempfile.TemporaryDirectory() as temp:
            folder = Path(temp)
            source = folder / "fan__loop2x1__xs_NEW.png"
            sheet = Image.new("RGB", (80, 40), (255, 0, 255))
            ImageDraw.Draw(sheet).rectangle((5, 5, 20, 32), fill=(20, 90, 160))
            ImageDraw.Draw(sheet).rectangle((48, 10, 70, 32), fill=(20, 90, 160))
            sheet.save(source)
            outputs, records, _ = process_file(source, folder, folder / "qa")
            self.assertEqual(len(outputs), 2)
            self.assertTrue(outputs[0].name.endswith("_trans_f01_QA.webp"))
            with Image.open(outputs[0]) as first, Image.open(outputs[1]) as second:
                self.assertEqual(first.size, second.size)
            self.assertTrue(all(r["anchor"] == "bottom_center" for r in records))

    def test_processed_sibling_is_matched_to_the_same_mode(self):
        with tempfile.TemporaryDirectory() as temp:
            folder = Path(temp)
            (folder / "plant_full_QA.webp").write_bytes(b"placeholder")
            full = parse_source_name("plant__full__raw_NEW.png")
            trans = parse_source_name("plant__trans__s_NEW.png")
            self.assertTrue(_has_processed(folder, full))
            self.assertFalse(_has_processed(folder, trans))

    def test_grid_processed_sibling_matches_any_frame(self):
        with tempfile.TemporaryDirectory() as temp:
            folder = Path(temp)
            (folder / "shelf_02_trans_OK.webp").write_bytes(b"placeholder")
            grid = parse_source_name("shelf__grid4x2__s_NEW.png")
            self.assertTrue(_has_processed(folder, grid))

    def test_audio_peak_correction_only_attenuates_to_headroom(self):
        self.assertAlmostEqual(_peak_correction_db(0.0), -3.3)
        self.assertAlmostEqual(_peak_correction_db(-1.0), -2.3)
        self.assertAlmostEqual(_peak_correction_db(-3.0), -0.3)
        self.assertEqual(_peak_correction_db(-4.0), 0.0)

    def test_audio_schema_accepts_flac_and_rejects_bad_names(self):
        parsed = parse_audio_source_name("clip_fan_low__loop_NEW.flac")
        self.assertEqual((parsed["name"], parsed["kind"], parsed["ext"]),
                         ("clip_fan_low", "loop", "flac"))
        with self.assertRaises(ValueError):
            parse_audio_source_name("clip fan loop.mp3")

    def test_drive_transfer_double_dash_path_mapping(self):
        target = transfer_target_path(
            "scenes--growshop--l2_dynamic--shelf_set_a__grid4x2__s_NEW.png",
            "game_assets",
        )
        self.assertEqual(
            target.as_posix(),
            "game_assets/scenes/growshop/l2_dynamic/shelf_set_a__grid4x2__s_NEW.png",
        )

    def test_drive_transfer_prefixed_game_assets_path_is_preserved(self):
        target = transfer_target_path(
            "game_assets/scenes/growshop/l2_dynamic/cat__loop6x1__s_NEW.png",
            "game_assets",
        )
        self.assertEqual(
            target.as_posix(),
            "game_assets/scenes/growshop/l2_dynamic/cat__loop6x1__s_NEW.png",
        )

    def test_drive_transfer_documents_go_to_timestamped_log_folder(self):
        target = transfer_target_path(
            "batch_manifest.json",
            "game_assets",
            batch_name="growshop_batch_01",
            timestamp="20261213T055700Z",
        )
        self.assertEqual(
            target.as_posix(),
            "game_assets/_transfer_logs/20261213T055700Z_growshop_batch_01/batch_manifest.json",
        )

    def test_workflow_enforces_required_processing_order(self):
        workflow = (
            Path(__file__).resolve().parents[2]
            / ".github"
            / "workflows"
            / "process-game-assets.yml"
        ).read_text(encoding="utf-8")
        ordered_steps = [
            "Run asset pipeline unit tests",
            "Sync transfer files from Google Drive folder into game_assets/",
            "Process images (Keying, Slicing, Size-Class Scaling, Loop Alignment, Pre-QA & Contact Sheets)",
            "Process audio (OGG Vorbis 44.1 kHz, Trim/Normalize & Pre-QA)",
            "Upload QA contact sheets, reports & transfer log artifact",
            "Commit imported sources, processed assets, metadata & QA reports to main",
        ]
        positions = [workflow.index(f"- name: {name}") for name in ordered_steps]
        self.assertEqual(positions, sorted(positions))

    def test_runtime_mirror_maps_only_approved_webp_and_ogg(self):
        self.assertEqual(
            _runtime_rel("audio/sfx/water_pour_oneshot_OK.ogg").as_posix(),
            "audio/sfx/water_pour_oneshot.ogg",
        )
        self.assertIsNone(_runtime_rel("audio/sfx/water_pour_oneshot_QA.ogg"))
        self.assertIsNone(_runtime_rel("audio/sfx/source.wav"))


if __name__ == "__main__":
    unittest.main()
