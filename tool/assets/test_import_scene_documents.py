import json
import tempfile
import unittest
from pathlib import Path
from import_scene_documents import import_scene_documents


class SceneDocumentImportTests(unittest.TestCase):
    def test_imports_manifest_and_markdown_pair_and_preserves_metadata(self):
        with tempfile.TemporaryDirectory() as temp:
            base = Path(temp)
            source = base / "transfer"
            source.mkdir()
            root = base / "game_assets"
            manifest = {
                "scene": "wohnzimmer", "aspect_ratio": "16:9", "palette": {"wall": "sage"},
                "assets": [{
                    "drive_filename": "scenes--wohnzimmer--l1_base--cleanplate__full__raw_NEW.png",
                    "repo_target_path": "game_assets/scenes/wohnzimmer/l1_base/cleanplate__full__raw_NEW.png",
                    "layer": "l1_base", "mode": "full", "size_class": "raw", "columns": 1,
                    "rows": 1, "frame_count": 1, "background": "opaque_no_magenta",
                    "blend_mode": "normal", "anchor": "top_left", "description": "Clean plate"
                }]
            }
            (source / "wohnzimmer_batch_manifest.json").write_text(json.dumps(manifest), encoding="utf-8")
            guide = "# Wohnzimmer\n\nUse BlendMode.screen for FX."
            (source / "wohnzimmer_batch_summary.md").write_text(guide, encoding="utf-8")
            result = import_scene_documents(source, root)
            scene = root / "scenes" / "wohnzimmer"
            self.assertEqual(result["asset_entries"], 1)
            self.assertEqual(json.loads((scene / "ASSET_MANIFEST.json").read_text()), manifest)
            self.assertEqual((scene / "INTEGRATION_GUIDE.md").read_text(), guide)
            index = json.loads((scene / "ASSET_IMPORT_INDEX.json").read_text())
            self.assertEqual(index["assets"][0]["blend_mode"], "normal")
            self.assertEqual(index["scene_metadata"]["palette"], {"wall": "sage"})

    def test_rejects_path_escape(self):
        with tempfile.TemporaryDirectory() as temp:
            base = Path(temp)
            source = base / "transfer"
            source.mkdir()
            data = {"scene": "growshop", "assets": [
                {"repo_path": "game_assets/scenes/other/../../evil.png"}]}
            (source / "growshop_manifest.json").write_text(json.dumps(data), encoding="utf-8")
            (source / "growshop_guide.md").write_text("# Guide", encoding="utf-8")
            with self.assertRaises(RuntimeError):
                import_scene_documents(source, base / "game_assets")

    def test_requires_exactly_one_scene_guide(self):
        with tempfile.TemporaryDirectory() as temp:
            base = Path(temp)
            source = base / "transfer"
            source.mkdir()
            data = {"scene": "growshop", "assets": [
                {"repo_path": "game_assets/scenes/growshop/l2_dynamic/item__full__raw_NEW.png"}]}
            (source / "growshop_manifest.json").write_text(json.dumps(data), encoding="utf-8")
            (source / "growshop_one.md").write_text("# One", encoding="utf-8")
            (source / "growshop_two.md").write_text("# Two", encoding="utf-8")
            with self.assertRaises(RuntimeError):
                import_scene_documents(source, base / "game_assets")


if __name__ == "__main__":
    unittest.main()
