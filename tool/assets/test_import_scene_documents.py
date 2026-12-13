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
                    "blend_mode": "normal", "anchor": "top_left", "description": "Clean plate",
                    "row_scale_factors": {"row_1": 1.0, "row_2": 0.5},
                    "custom_animation": {"fps": 4, "loop": "ping_pong"}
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
            self.assertEqual(index["assets"][0]["row_scale_factors"], {"row_1": 1.0, "row_2": 0.5})
            self.assertEqual(index["assets"][0]["custom_animation"], {"fps": 4, "loop": "ping_pong"})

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


    def test_jpeg_transfer_source_matches_png_manifest_target_and_backfills_existing_outputs(self):
        from process_game_assets import _scene_integration_metadata, _apply_scene_integration_to_existing
        with tempfile.TemporaryDirectory() as temp:
            root = Path(temp) / "game_assets"
            folder = root / "scenes" / "wohnzimmer" / "l2_dynamic"
            folder.mkdir(parents=True)
            source = folder / "houseplants_set__grid3x2__m_NEW.jpg"
            index = {
                "scene": "wohnzimmer",
                "assets": [{
                    "target_path": "game_assets/scenes/wohnzimmer/l2_dynamic/houseplants_set__grid3x2__m_NEW.png",
                    "blend_mode": "normal", "anchor": "bottom_center", "frame_count": 6
                }]
            }
            (root / "scenes" / "wohnzimmer" / "ASSET_IMPORT_INDEX.json").write_text(
                json.dumps(index), encoding="utf-8")
            metadata = _scene_integration_metadata(source, root)
            self.assertEqual(metadata["frame_count"], 6)
            existing = {"assets": [
                {"file": "houseplants_set_01_trans_QA.webp"},
                {"file": "unrelated_01_trans_QA.webp"}
            ]}
            changed = _apply_scene_integration_to_existing(existing, source, root)
            self.assertTrue(changed)
            self.assertEqual(existing["assets"][0]["integration"]["anchor"], "bottom_center")
            self.assertNotIn("integration", existing["assets"][1])

    def test_processed_source_can_resolve_its_scene_runtime_metadata(self):
        from process_game_assets import _scene_integration_metadata
        with tempfile.TemporaryDirectory() as temp:
            root = Path(temp) / "game_assets"
            folder = root / "scenes" / "wohnzimmer" / "l2_dynamic"
            folder.mkdir(parents=True)
            source = folder / "houseplants_set__grid3x2__m_NEW.png"
            index = {
                "scene": "wohnzimmer",
                "assets": [{
                    "target_path": "game_assets/scenes/wohnzimmer/l2_dynamic/houseplants_set__grid3x2__m_NEW.png",
                    "blend_mode": "normal", "anchor": "bottom_center", "frame_count": 6
                }]
            }
            (root / "scenes" / "wohnzimmer" / "ASSET_IMPORT_INDEX.json").write_text(
                json.dumps(index), encoding="utf-8")
            metadata = _scene_integration_metadata(source, root)
            self.assertEqual(metadata["blend_mode"], "normal")
            self.assertEqual(metadata["anchor"], "bottom_center")
            self.assertEqual(metadata["frame_count"], 6)


    def test_no_manifest_is_a_success_and_keeps_existing_indexes_unchanged(self):
        with tempfile.TemporaryDirectory() as temp:
            base = Path(temp)
            source = base / "transfer"
            source.mkdir()
            root = base / "game_assets"
            scene = root / "scenes" / "growshop"
            scene.mkdir(parents=True)
            index_path = scene / "ASSET_IMPORT_INDEX.json"
            original = '{"schema_version": 1, "scene": "growshop", "assets": []}\n'
            index_path.write_text(original, encoding="utf-8")

            result = import_scene_documents(source, root)

            self.assertEqual(result, {"scenes": [], "scene_count": 0, "asset_entries": 0})
            self.assertEqual(index_path.read_text(encoding="utf-8"), original)


if __name__ == "__main__":
    unittest.main()
