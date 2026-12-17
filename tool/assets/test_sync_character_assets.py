"""Tests for the isolated character Drive importer."""
import shutil
import tempfile
import unittest
from pathlib import Path

from sync_character_assets import CHARACTER_FOLDERS, import_character_tree, validate_character_root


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
