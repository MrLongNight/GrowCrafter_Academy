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
