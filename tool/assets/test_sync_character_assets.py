"""Tests for the isolated character Drive importer."""
import json
import shutil
import tempfile
import unittest
from pathlib import Path

from sync_character_assets import (CHARACTER_DRIVE_UPLOAD_ORDER, CHARACTER_FOLDERS, import_character_tree, map_character_sheets, process_character_assets, validate_character_root)


class CharacterImportTests(unittest.TestCase):
    def test_canonical_source_folder_ids_use_hyphen_before_gender(self):
        self.assertEqual(CHARACTER_FOLDERS, tuple(
            [f"C{i:02d}_character-male" for i in range(1, 6)]
            + [f"C{i:02d}_character-female" for i in range(1, 6)]
        ))

    def make_source(self, root: Path) -> Path:
        root.mkdir(parents=True)
        for folder in CHARACTER_FOLDERS:
            directory = root / folder
            directory.mkdir()
            (directory / "body.png").write_bytes(folder.encode("utf-8"))
        return root

    def test_imports_ten_folders_only_to_central_character_directory(self):
        with tempfile.TemporaryDirectory() as temp:
            base = Path(temp)
            source = self.make_source(base / "download")
            assets = base / "game_assets"
            scene = assets / "scenes" / "S01_growshop"
            scene.mkdir(parents=True)
            sentinel = scene / "keep.txt"
            sentinel.write_text("unchanged", encoding="utf-8")
            result = import_character_tree(source, assets)
            self.assertEqual(result["copied"], 10)
            for folder in CHARACTER_FOLDERS:
                self.assertEqual(
                    (assets / "sprites" / "characters" / folder / "body.png").read_bytes(),
                    folder.encode("utf-8"),
                )
            self.assertEqual(sentinel.read_text(encoding="utf-8"), "unchanged")

    def test_imports_only_selected_character(self):
        with tempfile.TemporaryDirectory() as temp:
            base = Path(temp)
            source = self.make_source(base / "download")
            assets = base / "game_assets"
            selected = CHARACTER_FOLDERS[0]
            result = import_character_tree(source, assets, character_id=selected)
            self.assertEqual(result["copied"], 1)
            self.assertTrue((assets / "sprites" / "characters" / selected / "body.png").is_file())
            self.assertFalse((assets / "sprites" / "characters" / CHARACTER_FOLDERS[1]).exists())

    def test_imports_selected_character_from_direct_drive_folder_contents(self):
        with tempfile.TemporaryDirectory() as temp:
            base = Path(temp)
            source = base / "download"
            source.mkdir()
            (source / "body.png").write_bytes(b"selected-character")
            assets = base / "game_assets"
            selected = CHARACTER_FOLDERS[0]
            result = import_character_tree(source, assets, character_id=selected)
            target = assets / "sprites" / "characters" / selected / "body.png"
            self.assertEqual(result["copied"], 1)
            self.assertEqual(target.read_bytes(), b"selected-character")


    def test_maps_timestamp_drive_images_to_manifest_ids_in_verified_order(self):
        with tempfile.TemporaryDirectory() as temp:
            root = Path(temp)
            for index in range(7):
                (root / f"179745465{index:04d}.jpg").write_bytes(b"image")
            manifest = {
                "assets": [{"id": asset_id} for asset_id in (
                    "body", "head_hands", "face_parts_3q", "face_parts_front",
                    "face_parts_side", "hands_extra", "hands_device"
                )]
            }
            mapped = map_character_sheets(root, manifest)
            self.assertEqual(set(mapped), set(CHARACTER_DRIVE_UPLOAD_ORDER))
            self.assertEqual(mapped["body"].name, "1797454650000.jpg")
            self.assertEqual(mapped["head_hands"].name, "1797454650001.jpg")

    def test_processes_manifest_sheets_and_exports_webp_frames(self):
        from PIL import Image, ImageDraw
        with tempfile.TemporaryDirectory() as temp:
            base = Path(temp)
            source = base / "source"
            source.mkdir()
            character_id = CHARACTER_FOLDERS[0]
            ids = ["body", "head_hands", "face_parts_3q", "face_parts_front",
                   "face_parts_side", "hands_extra", "hands_device"]
            modes = ["grid3x3", "grid4x2", "grid4x4", "grid4x4",
                     "grid4x4", "grid4x2", "grid4x2"]
            counts = [9, 8, 16, 16, 16, 8, 8]
            assets = []
            for index, asset_id in enumerate(CHARACTER_DRIVE_UPLOAD_ORDER):
                mode = modes[ids.index(asset_id)]
                filename = f"{character_id}_{asset_id}__{mode}__raw_NEW.png"
                image = Image.new("RGB", (480, 270), (255, 0, 255))
                draw = ImageDraw.Draw(image)
                cols, rows = map(int, mode.replace("grid", "").split("x"))
                for cell in range(cols * rows):
                    col, row = cell % cols, cell // cols
                    x0, y0 = col * (480 // cols), row * (270 // rows)
                    draw.rectangle((x0 + 8, y0 + 8, x0 + 480 // cols - 8,
                                    y0 + 270 // rows - 8), fill=(40 + index * 10, 120, 60))
                image.save(source / f"179745465{index:04d}.jpg", format="JPEG")
                assets.append({
                    "id": asset_id, "filename": filename, "mode": mode,
                    "columns": cols, "rows": rows, "frame_count": counts[ids.index(asset_id)],
                    "background": "magenta_#FF00FF"
                })
            manifest = {
                "character_id": character_id, "assets": assets,
                "total_assets": 7, "total_cells": 81,
                "source_format": "png", "target_runtime_format": "webp"
            }
            (source / f"{character_id}_manifest.json").write_text(
                json.dumps(manifest), encoding="utf-8"
            )
            result = process_character_assets(
                source, base / "game_assets", character_id,
                qa_dir=base / "qa", diagnostics_dir=base / "qa" / "diagnostics"
            )
            self.assertEqual(result["sheets_processed"], 7)
            self.assertEqual(result["frames_exported"], 81)
            self.assertEqual(result["qa_failed"], 0)
            self.assertEqual(len(list((base / "game_assets" / "sprites" / "characters" /
                                      character_id).glob("*_QA.webp"))), 81)

    def test_character_edge_antialiasing_is_not_misclassified_as_outer_shadow(self):
        from PIL import Image, ImageDraw
        from process_game_assets import qa_fail

        image = Image.new("RGBA", (100, 100), (0, 0, 0, 0))
        draw = ImageDraw.Draw(image)
        draw.ellipse((18, 38, 82, 90), outline=(70, 70, 70, 100), width=5)
        draw.ellipse((23, 43, 77, 85), fill=(35, 35, 35, 255))
        self.assertIsNone(qa_fail(image, check_key_halo=False))

    def test_rejects_detached_outer_shadow_at_bottom(self):
        from PIL import Image, ImageDraw
        from process_game_assets import qa_fail

        image = Image.new("RGBA", (100, 100), (0, 0, 0, 0))
        draw = ImageDraw.Draw(image)
        draw.rectangle((30, 45, 70, 68), fill=(35, 35, 35, 255))
        draw.ellipse((20, 88, 80, 98), fill=(75, 75, 75, 110))
        self.assertIn("Außenschatten", qa_fail(image, check_key_halo=False))

    def test_ignores_thin_detached_facial_accent_at_bottom(self):
        from PIL import Image, ImageDraw
        from process_game_assets import qa_fail

        image = Image.new("RGBA", (100, 100), (0, 0, 0, 0))
        draw = ImageDraw.Draw(image)
        draw.ellipse((25, 30, 75, 70), fill=(35, 35, 35, 255))
        draw.line((38, 91, 62, 91), fill=(70, 70, 70, 110), width=2)
        self.assertIsNone(qa_fail(image, check_key_halo=False))

    def test_rejects_unknown_character_id(self):
        with tempfile.TemporaryDirectory() as temp:
            source = self.make_source(Path(temp) / "download")
            with self.assertRaisesRegex(ValueError, "Unknown character ID"):
                import_character_tree(source, Path(temp) / "game_assets", character_id="C99_character-male")

    def test_rejects_missing_canonical_character_folder(self):
        with tempfile.TemporaryDirectory() as temp:
            source = self.make_source(Path(temp) / "download")
            shutil.rmtree(source / CHARACTER_FOLDERS[-1])
            with self.assertRaisesRegex(ValueError, "Missing required character folder"):
                validate_character_root(source)

    def test_refuses_to_overwrite_different_existing_asset(self):
        with tempfile.TemporaryDirectory() as temp:
            base = Path(temp)
            source = self.make_source(base / "download")
            target = base / "game_assets" / "sprites" / "characters" / CHARACTER_FOLDERS[0]
            target.mkdir(parents=True)
            (target / "body.png").write_bytes(b"different")
            with self.assertRaisesRegex(ValueError, "Refusing to overwrite"):
                import_character_tree(source, base / "game_assets")

    def test_dry_run_does_not_create_destination_files(self):
        with tempfile.TemporaryDirectory() as temp:
            base = Path(temp)
            source = self.make_source(base / "download")
            result = import_character_tree(source, base / "game_assets", dry_run=True)
            self.assertEqual(result["copied"], 10)
            self.assertFalse((base / "game_assets" / "sprites" / "characters").exists())


if __name__ == "__main__":
    unittest.main()
