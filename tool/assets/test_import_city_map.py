import tempfile
import unittest
from pathlib import Path

from PIL import Image, ImageDraw

from import_city_map import ASSET_SPECS, validate_and_import


class CityMapImportTests(unittest.TestCase):
    def make_package(self, root: Path) -> Path:
        root.mkdir(parents=True)
        for asset_id, spec in ASSET_SPECS.items():
            cols, rows = spec["grid"]
            if asset_id in {"city_master", "city_nw", "city_ne", "city_sw", "city_se", "l3_occlusion", "l4_fx_night", "l4_fx_rain"}:
                size = (320, 180)
            else:
                size = (cols * 40, rows * 30)
            mode = "RGBA" if spec["kind"] == "rgba_sheet" else "RGB"
            background = (255, 0, 255, 255) if mode == "RGBA" and spec["kind"] != "rgba_sheet" else ((0, 0, 0, 0) if mode == "RGBA" else ((255, 0, 255) if spec["kind"] in {"keyed_sheet", "occlusion"} else ((0, 0, 0) if spec["kind"] == "screen_fx" else (30, 80, 120))))
            image = Image.new(mode, size, background)
            draw = ImageDraw.Draw(image)
            if spec["kind"] in {"keyed_sheet", "occlusion", "rgba_sheet"}:
                draw.rectangle((4, 4, min(size[0]-5, 20), min(size[1]-5, 20)), fill=(30, 160, 70, 255) if mode == "RGBA" else (30, 160, 70))
            image.save(root / spec["source_filename"])
        return root

    def test_resolves_actual_google_drive_timestamp_filenames_and_ignores_preview(self):
        drive_names = {
            "city_master": "1797552683892.jpg",
            "city_nw": "1797552686491.jpg",
            "city_ne": "1797552689366.jpg",
            "city_sw": "1797552692631.jpg",
            "city_se": "1797552697362.jpg",
            "l2_traffic": "1797552701430.jpg",
            "l2_special_vehicles": "1797552704777.jpg",
            "l2_event_props": "1797552708185.jpg",
            "l3_occlusion": "1797552712468.jpg",
            "l4_fx_night": "1797552715335.jpg",
            "l4_fx_rain": "1797552718416.jpg",
            "city_pedestrians_walk": "1797556923832.png",
            "city_cyclist_ride": "1797556926393.png",
            "city_fountain_loop": "1797556932221.png",
            "city_rooftop_steam": "1797556933912.png",
        }
        with tempfile.TemporaryDirectory() as temp:
            base = Path(temp)
            source = base / "source"
            source.mkdir()
            canonical_source = self.make_package(base / "canonical")
            for asset_id, filename in drive_names.items():
                spec = ASSET_SPECS[asset_id]
                (canonical_source / spec["source_filename"]).replace(source / filename)
            Image.new("RGB", (2688, 1512), (255, 255, 255)).save(source / "1797556934381.jpg")
            result = validate_and_import(source, base / "game_assets", dry_run=True)
            self.assertEqual(result["asset_count"], 15)
            self.assertEqual({item["asset_id"] for item in result["assets"]}, set(ASSET_SPECS))

    def test_accepts_jpeg_compression_near_black_screen_fx_background(self):
        with tempfile.TemporaryDirectory() as temp:
            base = Path(temp)
            source = self.make_package(base / "source")
            spec = ASSET_SPECS["l4_fx_night"]
            Image.new("RGB", (320, 180), (1, 1, 1)).save(source / spec["source_filename"], quality=95)
            result = validate_and_import(source, base / "game_assets", dry_run=True)
            self.assertEqual(result["asset_count"], 15)

    def test_accepts_screen_fx_with_edge_streaks_on_predominantly_black_canvas(self):
        with tempfile.TemporaryDirectory() as temp:
            base = Path(temp)
            source = self.make_package(base / "source")
            spec = ASSET_SPECS["l4_fx_rain"]
            image = Image.new("RGB", (320, 180), (0, 0, 0))
            draw = ImageDraw.Draw(image)
            draw.line((319, 0, 300, 179), fill=(90, 90, 90), width=3)
            draw.line((0, 0, 0, 179), fill=(70, 70, 70), width=2)
            image.save(source / spec["source_filename"], quality=95)
            result = validate_and_import(source, base / "game_assets", dry_run=True)
            self.assertEqual(result["asset_count"], 15)

    def test_rejects_non_black_screen_fx_background(self):
        with tempfile.TemporaryDirectory() as temp:
            base = Path(temp)
            source = self.make_package(base / "source")
            spec = ASSET_SPECS["l4_fx_night"]
            Image.new("RGB", (320, 180), (24, 24, 24)).save(source / spec["source_filename"])
            with self.assertRaisesRegex(ValueError, "black background for Screen blending"):
                validate_and_import(source, base / "game_assets", dry_run=True)

    def test_accepts_packed_magenta_atlases_that_are_not_uniform_tiles(self):
        with tempfile.TemporaryDirectory() as temp:
            base = Path(temp)
            source = self.make_package(base / "source")
            for asset_id in ("l2_traffic", "l2_special_vehicles", "l2_event_props"):
                spec = ASSET_SPECS[asset_id]
                Image.new("RGB", (2720, 1530), (255, 0, 255)).save(source / spec["source_filename"])
            result = validate_and_import(source, base / "game_assets", dry_run=True)
            assets = {item["asset_id"]: item for item in result["assets"]}
            for asset_id in ("l2_traffic", "l2_special_vehicles", "l2_event_props"):
                self.assertEqual(assets[asset_id]["grid"]["layout"], "packed_atlas")
                self.assertIsNone(assets[asset_id]["frame_width"])
                self.assertIsNone(assets[asset_id]["frame_height"])

    def test_imports_all_15_assets_to_canonical_scene_path(self):
        with tempfile.TemporaryDirectory() as temp:
            base = Path(temp)
            source = self.make_package(base / "source")
            result = validate_and_import(source, base / "game_assets")
            self.assertEqual(result["asset_count"], 15)
            runtime = base / "game_assets/scenes/city_map"
            self.assertTrue((runtime / "l1_base/city_master.webp").is_file())
            self.assertTrue((runtime / "l2_dynamic/city_pedestrians_walk.webp").is_file())
            self.assertTrue((runtime / "l3_occlusion/l3_occlusion.webp").is_file())
            self.assertTrue(all(item["runtime_sha256"] for item in result["assets"]))
            self.assertFalse((base / "game_assets/world/city_map").exists())

    def test_dry_run_does_not_write_game_assets(self):
        with tempfile.TemporaryDirectory() as temp:
            base = Path(temp)
            source = self.make_package(base / "source")
            result = validate_and_import(source, base / "game_assets", dry_run=True)
            self.assertEqual(result["status"], "dry_run_validated")
            self.assertFalse((base / "game_assets").exists())

    def test_magenta_keying_and_rgba_preservation_are_distinct(self):
        with tempfile.TemporaryDirectory() as temp:
            base = Path(temp)
            source = self.make_package(base / "source")
            validate_and_import(source, base / "game_assets")
            runtime = base / "game_assets/scenes/city_map/l2_dynamic"
            with Image.open(runtime / "l2_traffic.webp") as image:
                self.assertEqual(image.mode, "RGBA")
                self.assertEqual(image.getpixel((0, 0))[3], 0)
            with Image.open(runtime / "city_pedestrians_walk.webp") as image:
                self.assertEqual(image.mode, "RGBA")
                self.assertEqual(image.getpixel((0, 0))[3], 0)

    def test_rejects_non_16_9_master(self):
        with tempfile.TemporaryDirectory() as temp:
            base = Path(temp)
            source = self.make_package(base / "source")
            Image.new("RGB", (300, 180)).save(source / "city_master_original.jpeg")
            with self.assertRaisesRegex(ValueError, "must be 16:9"):
                validate_and_import(source, base / "game_assets", dry_run=True)

    def test_rejects_missing_or_ambiguous_source(self):
        with tempfile.TemporaryDirectory() as temp:
            base = Path(temp)
            source = self.make_package(base / "source")
            (source / "city_master_original.jpeg").unlink()
            with self.assertRaisesRegex(ValueError, "expected exactly one"):
                validate_and_import(source, base / "game_assets", dry_run=True)

    def test_rejects_unknown_image_files(self):
        with tempfile.TemporaryDirectory() as temp:
            base = Path(temp)
            source = self.make_package(base / "source")
            Image.new("RGB", (10, 10)).save(source / "unexpected.png")
            with self.assertRaisesRegex(ValueError, "Unknown image files"):
                validate_and_import(source, base / "game_assets", dry_run=True)


if __name__ == "__main__":
    unittest.main()
