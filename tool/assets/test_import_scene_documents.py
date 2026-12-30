import json
import tempfile
import unittest
from pathlib import Path
from import_scene_documents import import_scene_documents, main, _apply_replacement_links, _mapping_audit


class SceneDocumentImportTests(unittest.TestCase):
    def test_imports_manifest_and_markdown_pair_and_preserves_metadata(self):
        with tempfile.TemporaryDirectory() as temp:
            base = Path(temp)
            source = base / "transfer"
            source.mkdir()
            root = base / "game_assets"
            manifest = {
                "scene_id": "S03_wohnzimmer", "aspect_ratio": "16:9", "palette": {"wall": "sage"},
                "assets": [{
                    "drive_filename": "scenes--S03_wohnzimmer--l1_base--cleanplate__full__raw_NEW.png",
                    "repo_target_path": "game_assets/scenes/S03_wohnzimmer/l1_base/cleanplate__full__raw_NEW.png",
                    "layer": "l1_base", "mode": "full", "size_class": "raw", "columns": 1,
                    "rows": 1, "frame_count": 1, "background": "opaque_no_magenta",
                    "blend_mode": "normal", "anchor": "top_left", "description": "Clean plate",
                    "row_scale_factors": {"row_1": 1.0, "row_2": 0.5},
                    "custom_animation": {"fps": 4, "loop": "ping_pong"}
                }]
            }
            (source / "S03_wohnzimmer_manifest.json").write_text(json.dumps(manifest), encoding="utf-8")
            guide = "# Wohnzimmer\n\nUse BlendMode.screen for FX."
            (source / "S03_wohnzimmer_summary.md").write_text(guide, encoding="utf-8")
            result = import_scene_documents(source, root)
            scene = root / "scenes" / "S03_wohnzimmer"
            self.assertEqual(result["asset_entries"], 1)
            self.assertEqual(json.loads((scene / "ASSET_MANIFEST.json").read_text()), manifest)
            self.assertEqual((scene / "INTEGRATION_GUIDE.md").read_text(), guide)
            index = json.loads((scene / "ASSET_IMPORT_INDEX.json").read_text())
            self.assertEqual(index["assets"][0]["blend_mode"], "normal")
            self.assertEqual(index["scene_metadata"]["palette"], {"wall": "sage"})
            self.assertEqual(index["assets"][0]["row_scale_factors"], {"row_1": 1.0, "row_2": 0.5})
            self.assertEqual(index["assets"][0]["custom_animation"], {"fps": 4, "loop": "ping_pong"})

    def test_imports_canonical_scene_id_without_legacy_scene_field(self):
        with tempfile.TemporaryDirectory() as temp:
            base = Path(temp)
            source = base / "transfer"
            source.mkdir()
            root = base / "game_assets"
            manifest = {
                "scene_id": "S01_growshop",
                "batch_name": "growshop-corrections",
                "assets": [{
                    "id": "shopkeeper_idle",
                    "repo_path": "game_assets/scenes/S01_growshop/l2_dynamic/shopkeeper__loop4x1__l_NEW.png",
                    "layer": "l2_dynamic",
                    "mode": "loop4x1",
                    "size_class": "l",
                    "columns": 4,
                    "rows": 1,
                    "frame_count": 4,
                    "background": "magenta_#FF00FF",
                    "blend_mode": "normal",
                    "anchor": "bottom_center",
                    "description": "Shopkeeper idle loop",
                }],
            }
            (source / "S01_growshop_manifest.json").write_text(
                json.dumps(manifest), encoding="utf-8"
            )
            guide = (
                "# S01_growshop\n\n"
                "Assets are stored in game_assets/scenes/S01_growshop/."
            )
            (source / "S01_growshop_summary.md").write_text(guide, encoding="utf-8")

            result = import_scene_documents(
                source, root, scene_id="S01_growshop"
            )

            scene = root / "scenes" / "S01_growshop"
            imported_manifest = json.loads(
                (scene / "ASSET_MANIFEST.json").read_text(encoding="utf-8")
            )
            imported_guide = (scene / "INTEGRATION_GUIDE.md").read_text(encoding="utf-8")
            index = json.loads(
                (scene / "ASSET_IMPORT_INDEX.json").read_text(encoding="utf-8")
            )
            canonical_target = (
                "game_assets/scenes/S01_growshop/l2_dynamic/"
                "shopkeeper__loop4x1__l_NEW.png"
            )
            self.assertEqual(imported_manifest["scene_id"], "S01_growshop")
            self.assertNotIn("scene", imported_manifest)
            self.assertEqual(imported_manifest["assets"][0]["repo_path"], canonical_target)
            self.assertIn("game_assets/scenes/S01_growshop/", imported_guide)
            self.assertNotIn("game_assets/scenes/growshop/", imported_guide)
            self.assertEqual(index["assets"][0]["target_path"], canonical_target)

    def test_infers_loop_layouts_from_explicit_manifest_row_descriptions(self):
        with tempfile.TemporaryDirectory() as temp:
            base = Path(temp)
            source = base / "transfer"
            source.mkdir()
            root = base / "game_assets"
            common = {
                "layer": "l2_dynamic",
                "size_class": "s",
                "columns": 4,
                "frame_count": 8,
                "background": "magenta_#FF00FF",
                "blend_mode": "normal",
                "anchor": "bottom_center",
            }
            manifest = {
                "scene_id": "S01_growshop",
                "scene": "S01_growshop",
                "assets": [
                    {
                        **common,
                        "id": "shopkeeper_upper_idle",
                        "repo_path": "game_assets/scenes/S01_growshop/l2_dynamic/upper__loop4x2__s_NEW.png",
                        "mode": "loop4x2",
                        "rows": 2,
                        "cells_or_frames": {
                            "fps": 4,
                            "frames": [
                                "Row 1 [f01-f04]: idle and blink",
                                "Row 2 [f05-f08]: look and return to idle",
                            ],
                        },
                    },
                    {
                        **common,
                        "id": "animated_props",
                        "repo_path": "game_assets/scenes/S01_growshop/l2_dynamic/props__loop4x4__s_NEW.png",
                        "mode": "loop4x4",
                        "rows": 4,
                        "frame_count": 16,
                        "cells_or_frames": {
                            "fps": 6,
                            "rows": [
                                "Row 1 [f01-f04]: DWC bucket",
                                "Row 2 [f05-f08]: fan",
                                "Row 3 [f09-f12]: controller",
                                "Row 4 [f13-f16]: humidifier",
                            ],
                        },
                    },
                ],
            }
            (source / "S01_growshop_manifest.json").write_text(
                json.dumps(manifest), encoding="utf-8"
            )
            (source / "S01_growshop_summary.md").write_text(
                "# S01_growshop", encoding="utf-8"
            )

            result = import_scene_documents(source, root, scene_id="S01_growshop")

            imported = json.loads(
                (root / "scenes/S01_growshop/ASSET_MANIFEST.json").read_text(
                    encoding="utf-8"
                )
            )
            layouts = {
                asset["id"]: asset["layout"]
                for asset in imported["assets"]
            }
            self.assertEqual(layouts["shopkeeper_upper_idle"], "single_sequence")
            self.assertEqual(layouts["animated_props"], "row_groups")
            self.assertEqual(len(result["warnings"]), 2)

    def test_mapping_audit_does_not_flag_existing_baseline_scene_assets(self):
        with tempfile.TemporaryDirectory() as temp:
            root = Path(temp)
            existing = root / "scenes/S01_growshop/l2_dynamic/base_asset.jpg"
            existing.parent.mkdir(parents=True)
            existing.write_bytes(b"existing")
            mapping = {
                "items": [
                    {
                        "source_filename": "base_asset.jpg",
                        "repo_path": "game_assets/scenes/S01_growshop/l2_dynamic/base_asset.jpg",
                    },
                    {
                        "source_filename": "new_unmapped.jpg",
                        "repo_path": "game_assets/scenes/S01_growshop/l2_dynamic/new_unmapped.jpg",
                    },
                ]
            }

            unused, orphaned = _mapping_audit("S01_growshop", [], mapping, root)

            self.assertEqual(unused, [])
            self.assertEqual(
                [item["source"] for item in orphaned],
                ["new_unmapped.jpg"],
            )

    def test_rejects_path_escape(self):
        with tempfile.TemporaryDirectory() as temp:
            base = Path(temp)
            source = base / "transfer"
            source.mkdir()
            data = {"scene": "S01_growshop", "assets": [
                {"repo_path": "game_assets/scenes/other/../../evil.png"}]}
            (source / "S01_growshop_manifest.json").write_text(json.dumps(data), encoding="utf-8")
            (source / "S01_growshop_summary.md").write_text("# Guide", encoding="utf-8")
            with self.assertRaises(RuntimeError):
                import_scene_documents(source, base / "game_assets")

    def test_requires_exactly_one_scene_guide(self):
        with tempfile.TemporaryDirectory() as temp:
            base = Path(temp)
            source = base / "transfer"
            source.mkdir()
            data = {"scene": "S01_growshop", "assets": [
                {"repo_path": "game_assets/scenes/S01_growshop/l2_dynamic/item__full__raw_NEW.png"}]}
            (source / "S01_growshop_manifest.json").write_text(json.dumps(data), encoding="utf-8")
            (source / "S01_growshop_one.md").write_text("# One", encoding="utf-8")
            (source / "S01_growshop_two.md").write_text("# Two", encoding="utf-8")
            with self.assertRaises(RuntimeError):
                import_scene_documents(source, base / "game_assets")


    def test_jpeg_transfer_source_matches_png_manifest_target_and_backfills_existing_outputs(self):
        from process_game_assets import _scene_integration_metadata, _apply_scene_integration_to_existing
        with tempfile.TemporaryDirectory() as temp:
            root = Path(temp) / "game_assets"
            folder = root / "scenes" / "S03_wohnzimmer" / "l2_dynamic"
            folder.mkdir(parents=True)
            source = folder / "houseplants_set__grid3x2__m_NEW.jpg"
            index = {
                "scene": "S03_wohnzimmer",
                "assets": [{
                    "target_path": "game_assets/scenes/S03_wohnzimmer/l2_dynamic/houseplants_set__grid3x2__m_NEW.png",
                    "blend_mode": "normal", "anchor": "bottom_center", "frame_count": 6
                }]
            }
            (root / "scenes" / "S03_wohnzimmer" / "ASSET_IMPORT_INDEX.json").write_text(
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
            folder = root / "scenes" / "S03_wohnzimmer" / "l2_dynamic"
            folder.mkdir(parents=True)
            source = folder / "houseplants_set__grid3x2__m_NEW.png"
            index = {
                "scene": "S03_wohnzimmer",
                "assets": [{
                    "target_path": "game_assets/scenes/S03_wohnzimmer/l2_dynamic/houseplants_set__grid3x2__m_NEW.png",
                    "blend_mode": "normal", "anchor": "bottom_center", "frame_count": 6
                }]
            }
            (root / "scenes" / "S03_wohnzimmer" / "ASSET_IMPORT_INDEX.json").write_text(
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
            scene = root / "scenes" / "S01_growshop"
            scene.mkdir(parents=True)
            index_path = scene / "ASSET_IMPORT_INDEX.json"
            original = '{"schema_version": 1, "scene": "S01_growshop", "assets": []}\n'
            index_path.write_text(original, encoding="utf-8")

            result = import_scene_documents(source, root, report_path=None)

            self.assertEqual(result, {"scenes": [], "scene_count": 0, "asset_entries": 0})
            self.assertEqual(index_path.read_text(encoding="utf-8"), original)

    def test_no_manifest_writes_empty_import_report(self):
        with tempfile.TemporaryDirectory() as temp:
            base = Path(temp)
            source = base / "transfer"
            source.mkdir()
            root = base / "game_assets"
            report = base / "build" / "import_report.json"
            report.parent.mkdir()
            report.write_text(json.dumps({"errors": ["stale error"]}), encoding="utf-8")

            result = import_scene_documents(source, root, report_path=report)

            self.assertEqual(result["scene_count"], 0)
            self.assertEqual(json.loads(report.read_text(encoding="utf-8"))["errors"], [])

    def test_cli_persists_import_errors_and_returns_failure(self):
        import sys
        from unittest.mock import patch
        with tempfile.TemporaryDirectory() as temp:
            base = Path(temp)
            source = base / "transfer"
            source.mkdir()
            (source / "S01_growshop_manifest.json").write_text("{ invalid json", encoding="utf-8")
            report = base / "build" / "import_report.json"
            with patch.object(sys, "argv", [
                "import_scene_documents.py",
                "--source-dir", str(source),
                "--root", str(base / "game_assets"),
                "--report", str(report),
            ]):
                exit_code = main()
            self.assertEqual(exit_code, 1)
            saved = json.loads(report.read_text(encoding="utf-8"))
            self.assertTrue(saved["errors"])
            self.assertIn("S01_growshop_manifest.json", saved["errors"][0])

    def test_second_batch_merges_index_and_archives_both_manifest_versions(self):
        with tempfile.TemporaryDirectory() as temp:
            base = Path(temp)
            root = base / "game_assets"
            first = base / "batch-one"
            second = base / "batch-two"
            first.mkdir()
            second.mkdir()

            first_manifest = {
                "scene_id": "S01_growshop", "batch_name": "batch-001",
                "assets": [{
                    "id": "shopkeeper", "repo_path": "game_assets/scenes/S01_growshop/l2/shopkeeper__loop4x1__l_NEW.png",
                    "rows": 1, "columns": 4, "frame_count": 4, "background": None,
                    "custom_directive": {"keep": True}
                }]
            }
            second_manifest = {
                "scene_id": "S01_growshop", "batch_name": "batch-002",
                "assets": [{
                    "id": "fan", "repo_path": "game_assets/scenes/S01_growshop/l2/fan__loop4x1__s_NEW.png",
                    "mode": "loop4x1", "rows": 1, "columns": 4, "frame_count": 4
                }]
            }
            (first / "S01_growshop_manifest.json").write_text(json.dumps(first_manifest), encoding="utf-8")
            (first / "S01_growshop_summary.md").write_text("# First guide", encoding="utf-8")
            (second / "S01_growshop_manifest.json").write_text(json.dumps(second_manifest), encoding="utf-8")
            (second / "S01_growshop_summary.md").write_text("# Second guide", encoding="utf-8")

            import_scene_documents(first, root)
            result = import_scene_documents(second, root)

            scene = root / "scenes" / "S01_growshop"
            index = json.loads((scene / "ASSET_IMPORT_INDEX.json").read_text(encoding="utf-8"))
            self.assertEqual(index["schema_version"], 2)
            self.assertEqual({item["id"] for item in index["assets"]}, {"shopkeeper", "fan"})
            shopkeeper_record = next(item for item in index["assets"] if item["id"] == "shopkeeper")
            self.assertTrue(shopkeeper_record["custom_directive"]["keep"])
            self.assertTrue((scene / "_batches" / "batch-001" / "ASSET_MANIFEST.json").is_file())
            self.assertTrue((scene / "_batches" / "batch-002" / "ASSET_MANIFEST.json").is_file())
            self.assertEqual(json.loads((scene / "ASSET_MANIFEST.json").read_text())["batch_name"], "batch-002")
            self.assertEqual(result["asset_entries"], 1)

    def test_mapping_audit_reports_unmapped_manifest_targets_and_orphan_scene_mappings(self):
        manifest_assets = [
            {"id": "mapped", "repo_path": "game_assets/scenes/S01_growshop/l2/mapped__full__raw_NEW.png"},
            {"id": "unmapped", "repo_path": "game_assets/scenes/S01_growshop/l2/unmapped__full__raw_NEW.png"},
        ]
        mapping = {"items": [
            {"source_filename": "mapped.jpg", "repo_target_path": "game_assets/scenes/S01_growshop/l2/mapped__full__raw_NEW.jpg"},
            {"source_filename": "orphan.jpg", "repo_target_path": "game_assets/scenes/S01_growshop/l2/orphan__full__raw_NEW.png"},
            {"source_filename": "other.jpg", "repo_target_path": "game_assets/scenes/S03_wohnzimmer/l2/other__full__raw_NEW.png"},
        ]}

        unused, orphaned = _mapping_audit("S01_growshop", manifest_assets, mapping)

        self.assertEqual([item["asset"] for item in unused], ["unmapped"])
        self.assertEqual([item["source"] for item in orphaned], ["orphan.jpg"])

    def test_replaces_reference_marks_the_superseded_index_record(self):
        records = [
            {"id": "old_idle", "index": 15, "target_path": "game_assets/scenes/S01_growshop/l2/old__loop4x1__l_NEW.png"},
            {"id": "new_idle", "index": 40, "replaces_or_extends": "replaces_15",
             "target_path": "game_assets/scenes/S01_growshop/l2/new__loop4x1__l_NEW.png"},
        ]

        unresolved = _apply_replacement_links(records)

        self.assertEqual(unresolved, [])
        self.assertEqual(records[0]["superseded_by"], "new_idle")
        self.assertEqual(records[1]["supersedes"], "old_idle")

    def test_unresolved_replacement_reference_is_reported_without_guessing(self):
        records = [{
            "id": "new_idle", "replaces_or_extends": "replaces_999",
            "target_path": "game_assets/scenes/S01_growshop/l2/new__loop4x1__l_NEW.png",
        }]

        unresolved = _apply_replacement_links(records)

        self.assertEqual(unresolved, [{
            "asset": "new_idle", "reference": "replaces_999"
        }])
        self.assertNotIn("superseded_by", records[0])
        self.assertEqual(records[0]["replacement_reference"], "replaces_999")

    def test_legacy_index_target_key_is_accepted_when_merging_second_batch(self):
        with tempfile.TemporaryDirectory() as temp:
            base = Path(temp)
            source = base / "transfer"
            source.mkdir()
            root = base / "game_assets"
            scene = root / "scenes" / "S01_growshop"
            scene.mkdir(parents=True)
            index_path = scene / "ASSET_IMPORT_INDEX.json"
            index_path.write_text(json.dumps({
                "schema_version": 1,
                "scene": "S01_growshop",
                "assets": [{
                    "target": "game_assets/scenes/S01_growshop/l2/legacy__loop4x1__l_NEW.png",
                    "legacy_field": "keep"
                }]
            }), encoding="utf-8")
            manifest = {
                "scene_id": "S01_growshop",
                "assets": [{
                    "id": "new", "repo_path": "game_assets/scenes/S01_growshop/l2/new__loop4x1__s_NEW.png",
                    "mode": "loop4x1", "columns": 4, "rows": 1, "frame_count": 4
                }]
            }
            (source / "S01_growshop_manifest.json").write_text(json.dumps(manifest), encoding="utf-8")
            (source / "S01_growshop_summary.md").write_text("# Guide", encoding="utf-8")

            import_scene_documents(source, root)

            index = json.loads(index_path.read_text(encoding="utf-8"))
            legacy = next(item for item in index["assets"] if "legacy__loop4x1" in item["target_path"])
            self.assertEqual(legacy["legacy_field"], "keep")


    def test_import_accepts_opaque_background_and_single_frame_description_across_rows(self):
        with tempfile.TemporaryDirectory() as temp:
            base = Path(temp)
            source = base / "transfer"
            source.mkdir()
            root = base / "game_assets"
            manifest = {
                "scene_id": "S01_growshop",
                "assets": [
                    {
                        "id": "cleanplate",
                        "repo_path": "game_assets/scenes/S01_growshop/l1_base/cleanplate__full__raw_NEW.jpg",
                        "mode": "full", "columns": 1, "rows": 1, "frame_count": 1,
                        "background": "opaque",
                    },
                    {
                        "id": "vehicle_car_mint",
                        "repo_path": "game_assets/scenes/S01_growshop/l0_behind/car__loop2x2__m_NEW.jpg",
                        "mode": "loop2x2", "columns": 2, "rows": 2, "frame_count": 4,
                        "background": "magenta_#FF00FF",
                        "cells_or_frames": {
                            "fps": 8,
                            "frames": ["f01-f04: one continuous four-frame driving cycle"]
                        },
                    },
                ],
            }
            (source / "S01_growshop_manifest.json").write_text(
                json.dumps(manifest), encoding="utf-8"
            )
            (source / "S01_growshop_summary.md").write_text(
                "# S01_growshop", encoding="utf-8"
            )

            result = import_scene_documents(source, root, scene_id="S01_growshop")

            index = json.loads(
                (root / "scenes/S01_growshop/ASSET_IMPORT_INDEX.json").read_text(
                    encoding="utf-8"
                )
            )
            records = {asset["id"]: asset for asset in index["assets"]}
            self.assertEqual(records["cleanplate"]["integration_resolved"]["background"], "opaque")
            self.assertEqual(records["vehicle_car_mint"]["layout"], "single_sequence")
            self.assertEqual(len(result["warnings"]), 1)

    def test_reimporting_updated_unnamed_scene_manifest_versions_archive_without_collision(self):
        with tempfile.TemporaryDirectory() as temp:
            base = Path(temp)
            source = base / "transfer"
            source.mkdir()
            root = base / "game_assets"
            manifest_v1 = {
                "scene_id": "S01_growshop",
                "assets": [{
                    "id": "cleanplate",
                    "repo_path": "game_assets/scenes/S01_growshop/l1_base/cleanplate__full__raw_NEW.jpg",
                    "mode": "full", "columns": 1, "rows": 1, "frame_count": 1,
                    "background": "opaque",
                }],
            }
            (source / "S01_growshop_manifest.json").write_text(json.dumps(manifest_v1), encoding="utf-8")
            (source / "S01_growshop_summary.md").write_text("# v1", encoding="utf-8")
            import_scene_documents(source, root, scene_id="S01_growshop")

            (source / "S01_growshop_summary.md").write_text("# v2 updated", encoding="utf-8")
            result = import_scene_documents(source, root, scene_id="S01_growshop")

            batches_dir = root / "scenes" / "S01_growshop" / "_batches"
            archived = sorted(p.name for p in batches_dir.iterdir() if p.is_dir())
            self.assertEqual(len(archived), 2)
            self.assertIn("S01_growshop", archived)
            self.assertTrue(result["scenes"][0]["batch"].startswith("S01_growshop_"))

    def test_infers_loop_layouts_from_grid_or_frames_when_rows_omitted(self):
        with tempfile.TemporaryDirectory() as temp:
            base = Path(temp)
            source = base / "transfer"
            source.mkdir()
            root = base / "game_assets"
            manifest = {
                "scene_id": "S02_seedshop",
                "assets": [
                    {
                        "id": "11",
                        "repo_target_path": "game_assets/scenes/S02_seedshop/l2_dynamic/cutting_clone__loop2x2__m_NEW.jpg",
                        "layer": "l2_dynamic",
                        "mode": "loop2x2",
                        "grid_or_frames": "2x2 (1 sequence x 4 frames)",
                        "blend_mode": "normal",
                        "anchor": "center",
                    },
                    {
                        "id": "13",
                        "repo_target_path": "game_assets/scenes/S02_seedshop/l2_dynamic/clip_fan__loop3x2__s_NEW.jpg",
                        "layer": "l2_dynamic",
                        "mode": "loop3x2",
                        "grid_or_frames": "3x2 (1 loop x 6 frames)",
                        "blend_mode": "normal",
                        "anchor": "bottom_center",
                    },
                    {
                        "id": "14",
                        "repo_target_path": "game_assets/scenes/S02_seedshop/l2_dynamic/micro_loops__loop4x3__s_NEW.jpg",
                        "layer": "l2_dynamic",
                        "mode": "loop4x3",
                        "grid_or_frames": "4x3 (3 loops x 4 frames)",
                        "blend_mode": "normal",
                        "anchor": "bottom_center",
                    },
                    {
                        "id": "16",
                        "repo_target_path": "game_assets/scenes/S02_seedshop/l2_dynamic/cat_seq__loop4x2__s_NEW.jpg",
                        "layer": "l2_dynamic",
                        "mode": "loop4x2",
                        "grid_or_frames": "4x2 (2 loops x 4 frames)",
                        "blend_mode": "normal",
                        "anchor": "bottom_center",
                    },
                ],
            }
            (source / "S02_seedshop_manifest.json").write_text(
                json.dumps(manifest), encoding="utf-8"
            )
            (source / "S02_seedshop_summary.md").write_text(
                "# S02_seedshop", encoding="utf-8"
            )

            import_scene_documents(source, root, scene_id="S02_seedshop")

            index = json.loads(
                (root / "scenes/S02_seedshop/ASSET_IMPORT_INDEX.json").read_text(encoding="utf-8")
            )
            layouts = {asset["id"]: asset["layout"] for asset in index["assets"]}
            self.assertEqual(layouts["11"], "single_sequence")
            self.assertEqual(layouts["13"], "single_sequence")
            self.assertEqual(layouts["14"], "row_groups")
            self.assertEqual(layouts["16"], "row_groups")

    def test_infers_loop_layouts_from_s03_grid_or_frames_variants(self):
        with tempfile.TemporaryDirectory() as temp:
            base = Path(temp)
            source = base / "transfer"
            source.mkdir()
            root = base / "game_assets"
            manifest = {
                "scene_id": "S03_wohnzimmer",
                "assets": [
                    {
                        "index": 13,
                        "repo_target_path": "game_assets/scenes/S03_wohnzimmer/l2_dynamic/anim_fan_ceiling__loop4x2__m_NEW.jpg",
                        "layer": "l2_dynamic",
                        "mode": "loop4x2",
                        "columns": 4,
                        "rows": 2,
                        "frame_count": 8,
                        "grid_or_frames": "4x2 (2x 4-frame loops)",
                        "blend_mode": "normal",
                        "anchor": "center",
                    },
                    {
                        "index": 32,
                        "repo_target_path": "game_assets/scenes/S03_wohnzimmer/l2_dynamic/tv_boot_langdumm__loop4x3__m_NEW.jpg",
                        "layer": "l2_dynamic",
                        "mode": "loop4x3",
                        "columns": 4,
                        "rows": 3,
                        "frame_count": 12,
                        "grid_or_frames": "4x3 (12 frames, 16:9 cells)",
                        "blend_mode": "normal",
                        "anchor": "center",
                    },
                ],
            }
            (source / "S03_wohnzimmer_manifest.json").write_text(
                json.dumps(manifest), encoding="utf-8"
            )
            (source / "S03_wohnzimmer_summary.md").write_text(
                "# S03_wohnzimmer", encoding="utf-8"
            )

            import_scene_documents(source, root, scene_id="S03_wohnzimmer")

            index = json.loads(
                (root / "scenes/S03_wohnzimmer/ASSET_IMPORT_INDEX.json").read_text(encoding="utf-8")
            )
            layouts = {asset["id"]: asset["layout"] for asset in index["assets"]}
            self.assertEqual(layouts["anim_fan_ceiling"], "row_groups")
            self.assertEqual(layouts["tv_boot_langdumm"], "single_sequence")



    def test_infers_loop_layouts_from_paired_markdown_frame_table(self):
        with tempfile.TemporaryDirectory() as temp:
            base = Path(temp)
            source = base / "transfer"
            source.mkdir()
            root = base / "game_assets"
            common = {
                "layer": "l2_dynamic",
                "size_class": "l",
                "background": "magenta_#FF00FF",
                "blend_mode": "normal",
                "anchor": "bottom_center",
            }
            manifest = {
                "scene_id": "S08_stadtpark",
                "assets": [
                    {
                        **common,
                        "id": "buddy_alex_idle_handover",
                        "repo_target_path": "game_assets/scenes/S08_stadtpark/l2_dynamic/buddy_alex_idle_handover__loop4x2__l_NEW.png",
                        "mode": "loop4x2",
                        "grid_or_frames": "4x2",
                        "frame_count": 8,
                    },
                    {
                        **common,
                        "id": "patrol_officer_walk",
                        "repo_target_path": "game_assets/scenes/S08_stadtpark/l2_dynamic/patrol_officer_walk__loop3x2__l_NEW.png",
                        "mode": "loop3x2",
                        "grid_or_frames": "3x2",
                        "frame_count": 6,
                    },
                ],
            }
            guide = (
                "| Nr. | Layer | Ziel-Dateiname | Raster / Frames | Größe |\n"
                "|---:|---|---|---|---|\n"
                "| 05 | `l2_dynamic` | `buddy_alex_idle_handover__loop4x2__l_NEW.png` | `4x2` (2×4f) | `l` |\n"
                "| 09 | `l2_dynamic` | `patrol_officer_walk__loop3x2__l_NEW.png` | `3x2` (6f) | `l` |\n"
            )
            (source / "S08_stadtpark_manifest.json").write_text(
                json.dumps(manifest), encoding="utf-8"
            )
            (source / "S08_stadtpark_summary.md").write_text(
                guide, encoding="utf-8"
            )

            import_scene_documents(source, root, scene_id="S08_stadtpark")

            imported = json.loads(
                (root / "scenes/S08_stadtpark/ASSET_MANIFEST.json").read_text(
                    encoding="utf-8"
                )
            )
            layouts = {asset["id"]: asset["layout"] for asset in imported["assets"]}
            self.assertEqual(layouts["buddy_alex_idle_handover"], "row_groups")
            self.assertEqual(layouts["patrol_officer_walk"], "single_sequence")

    def test_import_report_warns_about_overlapping_l2_dynamic_slots(self):
        with tempfile.TemporaryDirectory() as temp:
            base = Path(temp)
            source = base / "transfer"
            source.mkdir()
            root = base / "game_assets"
            scene = "S01_growshop"
            manifest = {
                "scene_id": scene,
                "assets": [
                    {
                        "id": "left_asset",
                        "repo_target_path": f"game_assets/scenes/{scene}/l2_dynamic/left__full__raw_NEW.png",
                        "layer": "l2_dynamic", "mode": "full", "columns": 1, "rows": 1,
                        "frame_count": 1, "anchor": "bottom_center",
                        "visible_dimensions_px": {"width_px": 200, "height_px": 100},
                    },
                    {
                        "id": "right_asset",
                        "repo_target_path": f"game_assets/scenes/{scene}/l2_dynamic/right__full__raw_NEW.png",
                        "layer": "l2_dynamic", "mode": "full", "columns": 1, "rows": 1,
                        "frame_count": 1, "anchor": "bottom_center",
                        "visible_dimensions_px": {"width_px": 200, "height_px": 100},
                    },
                ],
            }
            layout = {
                "scene_id": scene,
                "canvas": {"width": 1920, "height": 1080},
                "full_layers": {"base": []},
                "clips": {},
                "moving_tracks": [],
                "slots": [
                    {
                        "slot_id": "left_prop", "layer": "l2_dynamic",
                        "x": 400, "y": 500, "scale": 1, "anchor": "bottom_center",
                        "pool": ["cell:left_asset:r0_c0"],
                    },
                    {
                        "slot_id": "right_prop", "layer": "l2_dynamic",
                        "x": 550, "y": 500, "scale": 1, "anchor": "bottom_center",
                        "pool": ["cell:right_asset:r0_c0"],
                    },
                ],
            }
            (source / f"{scene}_manifest.json").write_text(json.dumps(manifest), encoding="utf-8")
            (source / f"{scene}_summary.md").write_text("# Scene", encoding="utf-8")
            (source / f"{scene}_layout.json").write_text(json.dumps(layout), encoding="utf-8")

            result = import_scene_documents(source, root, scene_id=scene, report_path=None)

            self.assertTrue(any("left_prop" in warning and "right_prop" in warning
                                for warning in result["warnings"]))

    def test_imports_and_archives_scene_layout_json(self):
        with tempfile.TemporaryDirectory() as temp:
            base = Path(temp)
            source = base / "transfer"
            source.mkdir()
            root = base / "game_assets"
            scene = "S01_growshop"
            manifest = {
                "scene_id": scene,
                "assets": [{
                    "id": "cleanplate",
                    "repo_target_path": f"game_assets/scenes/{scene}/l1_base/cleanplate__full__raw_NEW.png",
                    "layer": "l1_base", "mode": "full", "size_class": "raw",
                    "columns": 1, "rows": 1, "frame_count": 1,
                    "background": "opaque", "blend_mode": "normal", "anchor": "top_left",
                }],
            }
            layout = {
                "scene_id": scene,
                "canvas": {"width": 1920, "height": 1080},
                "full_layers": {"base": ["cleanplate"]},
                "clips": {},
                "moving_tracks": [],
                "slots": [],
            }
            (source / f"{scene}_manifest.json").write_text(json.dumps(manifest), encoding="utf-8")
            (source / f"{scene}_summary.md").write_text("# Growshop", encoding="utf-8")
            (source / f"{scene}_layout.json").write_text(json.dumps(layout), encoding="utf-8")

            result = import_scene_documents(source, root, scene_id=scene)

            scene_dir = root / "scenes" / scene
            archive_dir = scene_dir / "_batches" / scene
            self.assertEqual(result["scenes"][0]["layout"], f"{scene}_layout.json")
            self.assertEqual(
                json.loads((scene_dir / f"{scene}_layout.json").read_text(encoding="utf-8")),
                layout,
            )
            self.assertEqual(
                json.loads((archive_dir / f"{scene}_layout.json").read_text(encoding="utf-8")),
                layout,
            )
            index = json.loads((scene_dir / "ASSET_IMPORT_INDEX.json").read_text(encoding="utf-8"))
            self.assertEqual(index["layout_file"], f"{scene}_layout.json")


    def test_s01_layout_import_uses_drive_layout_without_runtime_overrides(self):
        with tempfile.TemporaryDirectory() as temp:
            base = Path(temp)
            source = base / "transfer"
            source.mkdir()
            root = base / "game_assets"
            scene = "S01_growshop"
            scene_dir = root / "scenes" / scene
            scene_dir.mkdir(parents=True)
            scale = {
                "virtual_pixels_per_game_meter": 120,
                "game_meters_per_virtual_pixel": 0.0083333333,
            }
            existing_layout = {
                "scene_id": scene,
                "schema_version": "2.0",
                "global_scale": scale,
                "atlas_columns": {"shelf_atlas": 3},
                "canvas": {"width": 1920, "height": 1080},
                "full_layers": {"base": ["cleanplate"]},
                "moving_tracks": [{"track_id": "street_vehicles", "scale": 0.62}],
                "slots": [{"slot_id": "retained_slot", "x": 2}],
                "clips": {},
            }
            (scene_dir / f"{scene}_layout.json").write_text(
                json.dumps(existing_layout), encoding="utf-8"
            )
            manifest = {
                "scene_id": scene,
                "reference_resolution": {"width": 1920, "height": 1080},
                "global_scale": scale,
                "assets": [{
                    "id": "cleanplate",
                    "repo_target_path": f"game_assets/scenes/{scene}/l1_base/cleanplate__full__raw_NEW.png",
                    "layer": "l1_base", "mode": "full", "size_class": "raw",
                    "columns": 1, "rows": 1, "frame_count": 1,
                    "background": "opaque", "blend_mode": "normal", "anchor": "top_left",
                }],
            }
            incoming_layout = {
                "scene_id": scene,
                "schema_version": "2.0",
                "global_scale": scale,
                "canvas": {"width": 1920, "height": 1080},
                "full_layers": {
                    "base": ["cleanplate"],
                    "fx_presets": {"presets": {"tent_open_glow": {"opacity": 0.8}}},
                },
                "moving_tracks": [{"track_id": "street_vehicles", "scale": 0.78}],
                "slots": [
                    {"slot_id": "existing_slot", "x": 3},
                    {"slot_id": "new_slot", "x": 4},
                ],
                "clips": {},
            }
            (source / f"{scene}_manifest.json").write_text(json.dumps(manifest), encoding="utf-8")
            (source / f"{scene}_summary.md").write_text("# Growshop", encoding="utf-8")
            (source / f"{scene}_layout.json").write_text(json.dumps(incoming_layout), encoding="utf-8")

            result = import_scene_documents(source, root, scene_id=scene)

            active = json.loads((scene_dir / f"{scene}_layout.json").read_text(encoding="utf-8"))
            archived = json.loads(
                (scene_dir / "_batches" / scene / f"{scene}_layout.json").read_text(encoding="utf-8")
            )
            self.assertEqual(active, incoming_layout)
            self.assertEqual(archived, incoming_layout)
            self.assertEqual(active["moving_tracks"][0]["scale"], 0.78)
            self.assertEqual(active["full_layers"]["fx_presets"]["presets"]["tent_open_glow"]["opacity"], 0.8)
            self.assertEqual(
                {slot["slot_id"] for slot in active["slots"]},
                {"existing_slot", "new_slot"},
            )
            self.assertNotIn("atlas_columns", active)
            self.assertEqual(result["scenes"][0]["layout"], f"{scene}_layout.json")

if __name__ == "__main__":
    unittest.main()
