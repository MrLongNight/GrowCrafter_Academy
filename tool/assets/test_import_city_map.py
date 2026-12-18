import tempfile
import unittest
from pathlib import Path

from PIL import Image, ImageDraw

from import_city_map import ASSET_SPECS, validate_and_import


class CityMapImportTests(unittest.TestCase):
    def make_package(self, root: Path) -> Path:
        root.mkdir(parents=True)
        for asset_id, spec in ASSET_SPECS.items():
            if spec["kind"] == "master":
                size = (320, 180)
            elif spec["kind"] in {"occlusion", "screen_fx"}:
                size = (320, 180)
            elif spec["kind"] == "keyed_sheet":
                cols, rows = spec["grid"]
                size = (cols * 40, rows * 30)
            else:
                size = (160, 90)
            image = Image.new("RGB", size, (255, 0, 255) if spec["kind"] in {"keyed_sheet", "occlusion"} else (30, 80, 120))
            draw = ImageDraw.Draw(image)
            if spec["kind"] in {"keyed_sheet", "occlusion"}:
                draw.rectangle((4, 4, min(size[0]-5, 20), min(size[1]-5, 20)), fill=(30, 160, 70))
            image.save(root / f"{spec['stem']}.png")
        return root

    def test_imports_all_assets_and_records_hashes(self):
        with tempfile.TemporaryDirectory() as temp:
            base = Path(temp)
            source = self.make_package(base / "source")
            result = validate_and_import(source, base / "game_assets")
            self.assertEqual(result["asset_count"], 11)
            self.assertEqual(result["status"], "technically_validated_pending_visual_review")
            runtime = base / "game_assets/world/city_map/runtime"
            self.assertTrue((runtime / "city_master.webp").is_file())
            self.assertTrue((runtime / "l3_occlusion.png").is_file())
            self.assertTrue(all(item["runtime_sha256"] for item in result["assets"]))

    def test_dry_run_does_not_write_game_assets(self):
        with tempfile.TemporaryDirectory() as temp:
            base = Path(temp)
            source = self.make_package(base / "source")
            result = validate_and_import(source, base / "game_assets", dry_run=True)
            self.assertEqual(result["status"], "dry_run_validated")
            self.assertFalse((base / "game_assets").exists())

    def test_keyed_sheets_receive_transparent_magenta_background(self):
        with tempfile.TemporaryDirectory() as temp:
            base = Path(temp)
            source = self.make_package(base / "source")
            validate_and_import(source, base / "game_assets")
            with Image.open(base / "game_assets/world/city_map/runtime/l2_traffic.webp") as image:
                self.assertEqual(image.mode, "RGBA")
                self.assertEqual(image.getpixel((0, 0))[3], 0)

    def test_rejects_non_16_9_master(self):
        with tempfile.TemporaryDirectory() as temp:
            base = Path(temp)
            source = self.make_package(base / "source")
            Image.new("RGB", (300, 180)).save(source / "city_master_original.png")
            with self.assertRaisesRegex(ValueError, "must be 16:9"):
                validate_and_import(source, base / "game_assets", dry_run=True)

    def test_rejects_missing_or_ambiguous_source(self):
        with tempfile.TemporaryDirectory() as temp:
            base = Path(temp)
            source = self.make_package(base / "source")
            (source / "city_master_original.png").unlink()
            with self.assertRaisesRegex(ValueError, "expected exactly one"):
                validate_and_import(source, base / "game_assets", dry_run=True)


    def test_rejects_ambiguous_source(self):
        with tempfile.TemporaryDirectory() as temp:
            base = Path(temp)
            source = self.make_package(base / "source")
            Image.new("RGB", (320, 180)).save(source / "city_master_original.webp")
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
