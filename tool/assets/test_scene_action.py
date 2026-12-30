import json
import tempfile
import unittest
from pathlib import Path

from scene_action import l2_dynamic_overlap_warnings, resolve_scene


class SceneActionTests(unittest.TestCase):
    def setUp(self):
        self.temp = tempfile.TemporaryDirectory()
        self.base = Path(self.temp.name)
        self.root = self.base / "game_assets"
        self.docs = self.base / "drive-transfer"
        self.docs.mkdir()
        self.scene = "S06_stadtstrasse_02"
        self.asset = self.root / "scenes" / self.scene / "l1_base" / "street__full__raw_NEW.png"
        self.asset.parent.mkdir(parents=True)
        self.asset.write_bytes(b"source-image-placeholder")
        self.manifest_path = self.docs / f"{self.scene}_manifest.json"
        self.summary_path = self.docs / f"{self.scene}_summary.md"
        self.write_pair([{"repo_target_path": f"game_assets/scenes/{self.scene}/l1_base/street__full__raw_NEW.png"}])

    def tearDown(self):
        self.temp.cleanup()

    def write_pair(self, assets):
        self.manifest_path.write_text(json.dumps({"scene_id": self.scene, "assets": assets}), encoding="utf-8")
        self.summary_path.write_text("# Scene summary\nVisual context", encoding="utf-8")

    def test_rejects_unknown_scene_id_before_looking_for_documents(self):
        with self.assertRaisesRegex(ValueError, "not registered"):
            resolve_scene(self.root, "stadt_strasse_03", self.docs)

    def test_selects_only_assets_declared_in_exact_scene_manifest(self):
        extra = self.root / "scenes" / self.scene / "l1_base" / "extra__full__raw_NEW.png"
        extra.write_bytes(b"not-declared")
        result = resolve_scene(self.root, self.scene, self.docs)
        self.assertEqual(result["selectors"], [f"scenes/{self.scene}/l1_base/street__full__raw_NEW.png"])
        self.assertEqual(result["warnings"], [])

    def test_rejects_legacy_scene_slug_and_legacy_target_paths(self):
        scene = "S01_growshop"
        legacy_folder = self.root / "scenes" / "growshop" / "l2_dynamic"
        legacy_folder.mkdir(parents=True)
        canonical_asset = (
            self.root / "scenes" / scene / "l2_dynamic" / "shopkeeper__full__raw_NEW.png"
        )
        canonical_asset.parent.mkdir(parents=True)
        canonical_asset.write_bytes(b"source")
        self.manifest_path = self.docs / f"{scene}_manifest.json"
        self.summary_path = self.docs / f"{scene}_summary.md"
        self.manifest_path.write_text(json.dumps({
            "scene_id": scene,
            "scene": "growshop",
            "assets": [{
                "repo_path": (
                    "game_assets/scenes/growshop/l2_dynamic/"
                    "shopkeeper__full__raw_NEW.png"
                )
            }],
        }), encoding="utf-8")
        self.summary_path.write_text("# Growshop", encoding="utf-8")

        with self.assertRaisesRegex(ValueError, "must be a .*_NEW image inside"):
            resolve_scene(self.root, scene, self.docs)

    def test_requires_scene_id_even_when_legacy_scene_field_matches(self):
        self.manifest_path.write_text(json.dumps({"scene": self.scene, "assets": []}), encoding="utf-8")
        with self.assertRaises((ValueError, TypeError)):
            resolve_scene(self.root, self.scene, self.docs)

    def test_rejects_target_from_another_scene(self):
        self.write_pair([{"repo_target_path": "game_assets/scenes/S03_wohnzimmer/l1_base/chair__full__raw_NEW.png"}])
        with self.assertRaisesRegex(ValueError, r"must be a \*_NEW image inside"):
            resolve_scene(self.root, self.scene, self.docs)

    def test_rejects_missing_declared_source(self):
        self.write_pair([{"repo_target_path": f"game_assets/scenes/{self.scene}/l1_base/missing__full__raw_NEW.png"}])
        with self.assertRaisesRegex(ValueError, "source is missing"):
            resolve_scene(self.root, self.scene, self.docs)

    def test_documents_only_dry_run_resolves_manifest_without_local_images(self):
        self.asset.unlink()
        result = resolve_scene(
            self.root, self.scene, self.docs, allow_missing_sources=True
        )
        self.assertEqual(
            result["selectors"],
            [f"scenes/{self.scene}/l1_base/street__full__raw_NEW.png"],
        )
        self.assertFalse(result["sources"][0]["available_locally"])
        self.assertEqual(result["warnings"], [])

    def test_documents_only_dry_run_still_rejects_ambiguous_local_sources(self):
        self.asset.unlink()
        self.asset.with_suffix(".jpg").write_bytes(b"a")
        self.asset.with_suffix(".webp").write_bytes(b"b")
        with self.assertRaisesRegex(ValueError, "Ambiguous source"):
            resolve_scene(
                self.root, self.scene, self.docs, allow_missing_sources=True
            )

    def test_requires_exact_summary_pair(self):
        self.summary_path.unlink()
        with self.assertRaisesRegex(ValueError, "_summary.md"):
            resolve_scene(self.root, self.scene, self.docs)

    def test_png_declaration_resolves_to_transferred_jpg_source(self):
        # Regression: manifests declare *.png while the Drive transfer is stored as *.jpg.
        self.asset.unlink()
        jpg = self.asset.with_suffix(".jpg")
        jpg.write_bytes(b"jpeg-source")
        result = resolve_scene(self.root, self.scene, self.docs)
        self.assertEqual(result["selectors"], [f"scenes/{self.scene}/l1_base/street__full__raw_NEW.jpg"])
        self.assertTrue(result["sources"][0]["extension_mismatch"])
        self.assertEqual(len(result["warnings"]), 1)

    def test_exact_extension_is_preferred_when_alternatives_exist(self):
        self.asset.with_suffix(".jpg").write_bytes(b"other")
        result = resolve_scene(self.root, self.scene, self.docs)
        self.assertEqual(result["selectors"], [f"scenes/{self.scene}/l1_base/street__full__raw_NEW.png"])
        self.assertEqual(result["warnings"], [])

    def test_rejects_ambiguous_alternative_sources(self):
        self.asset.unlink()
        self.asset.with_suffix(".jpg").write_bytes(b"a")
        self.asset.with_suffix(".webp").write_bytes(b"b")
        with self.assertRaisesRegex(ValueError, "Ambiguous source"):
            resolve_scene(self.root, self.scene, self.docs)

    def test_rejects_declarations_that_differ_only_by_extension(self):
        base = f"game_assets/scenes/{self.scene}/l1_base/street__full__raw_NEW"
        self.write_pair([{"repo_target_path": base + ".png"}, {"repo_target_path": base + ".jpg"}])
        with self.assertRaisesRegex(ValueError, "Duplicate scene asset target"):
            resolve_scene(self.root, self.scene, self.docs)


    def test_loads_and_validates_scene_layout_json(self):
        layout = {
            "scene_id": self.scene,
            "canvas": {"width": 1920, "height": 1080},
            "full_layers": {"base": ["street"]},
            "clips": {},
            "moving_tracks": [],
            "slots": [{
                "slot_id": "poster",
                "pool": ["cell:street:r0_c0"],
            }],
        }
        manifest = {
            "scene_id": self.scene,
            "assets": [{
                "id": "street",
                "repo_target_path": f"game_assets/scenes/{self.scene}/l1_base/street__full__raw_NEW.png",
                "columns": 1,
                "rows": 1,
            }],
        }
        self.manifest_path.write_text(json.dumps(manifest), encoding="utf-8")
        (self.docs / f"{self.scene}_layout.json").write_text(json.dumps(layout), encoding="utf-8")

        result = resolve_scene(self.root, self.scene, self.docs)

        self.assertEqual(result["layout"]["scene_id"], self.scene)
        self.assertEqual(result["layout"]["slot_count"], 1)
        self.assertEqual(
            result["layout"]["atlas_columns_source"],
            "inferred_and_verified_against_manifest",
        )
        self.assertEqual(result["layout"]["reference_validation"], "passed")

    def test_rejects_scene_layout_with_unknown_asset_reference(self):
        self.write_pair([{
            "id": "street",
            "repo_target_path": f"game_assets/scenes/{self.scene}/l1_base/street__full__raw_NEW.png",
        }])
        layout = {
            "scene_id": self.scene,
            "canvas": {"width": 1920, "height": 1080},
            "full_layers": {"base": ["missing_asset"]},
            "clips": {},
            "moving_tracks": [],
            "slots": [],
        }
        (self.docs / f"{self.scene}_layout.json").write_text(json.dumps(layout), encoding="utf-8")

        with self.assertRaisesRegex(ValueError, "unknown manifest asset"):
            resolve_scene(self.root, self.scene, self.docs)

    def test_rejects_scene_layout_cell_outside_manifest_grid(self):
        layout = {
            "scene_id": self.scene,
            "canvas": {"width": 1920, "height": 1080},
            "full_layers": {"base": ["street"]},
            "clips": {},
            "moving_tracks": [],
            "slots": [{
                "slot_id": "poster",
                "pool": ["cell:street:r1_c0"],
            }],
        }
        manifest = {
            "scene_id": self.scene,
            "assets": [{
                "id": "street",
                "repo_target_path": f"game_assets/scenes/{self.scene}/l1_base/street__full__raw_NEW.png",
                "columns": 1,
                "rows": 1,
            }],
        }
        self.manifest_path.write_text(json.dumps(manifest), encoding="utf-8")
        (self.docs / f"{self.scene}_layout.json").write_text(json.dumps(layout), encoding="utf-8")

        with self.assertRaisesRegex(ValueError, "exceeds asset grid"):
            resolve_scene(self.root, self.scene, self.docs)


    def test_converts_trans_asset_cell_references_to_asset_references(self):
        layout = {
            "scene_id": self.scene,
            "canvas": {"width": 1920, "height": 1080},
            "full_layers": {"base": ["street"]},
            "clips": {},
            "moving_tracks": [],
            "slots": [{
                "slot_id": "overlay",
                "pool": ["cell:street:r0_c0"],
                "state_chain": ["cell:street:r0_c0"],
                "fx_coupling": {"cell:street:r0_c0": []},
            }],
        }
        manifest = {
            "scene_id": self.scene,
            "assets": [{
                "id": "street",
                "mode": "trans",
                "repo_target_path": f"game_assets/scenes/{self.scene}/l1_base/street__full__raw_NEW.png",
                "columns": 1,
                "rows": 1,
            }],
        }
        self.manifest_path.write_text(json.dumps(manifest), encoding="utf-8")
        (self.docs / f"{self.scene}_layout.json").write_text(json.dumps(layout), encoding="utf-8")

        result = resolve_scene(self.root, self.scene, self.docs)

        self.assertEqual(result["layout"]["trans_asset_references_converted"], 3)



    def test_warns_when_l2_dynamic_slot_bounds_overlap(self):
        layout = {
            "scene_id": self.scene,
            "canvas": {"width": 1920, "height": 1080},
            "full_layers": {"base": ["base"]},
            "clips": {},
            "moving_tracks": [],
            "slots": [
                {
                    "slot_id": "left_prop",
                    "layer": "l2_dynamic",
                    "x": 400, "y": 500, "scale": 1,
                    "anchor": "bottom_center",
                    "pool": ["cell:left_asset:r0_c0"],
                },
                {
                    "slot_id": "right_prop",
                    "layer": "l2_dynamic",
                    "x": 550, "y": 500, "scale": 1,
                    "anchor": "bottom_center",
                    "pool": ["cell:right_asset:r0_c0"],
                },
                {
                    "slot_id": "base_decoration",
                    "layer": "l1_base",
                    "x": 450, "y": 500, "scale": 1,
                    "pool": ["cell:left_asset:r0_c0"],
                },
            ],
        }
        manifest = {
            "scene_id": self.scene,
            "assets": [
                {
                    "id": "left_asset",
                    "anchor": "bottom_center",
                    "visible_dimensions_px": {"width_px": 200, "height_px": 100},
                },
                {
                    "id": "right_asset",
                    "anchor": "bottom_center",
                    "visible_dimensions_px": {"width_px": 200, "height_px": 100},
                },
            ],
        }

        warnings = l2_dynamic_overlap_warnings(layout, manifest)

        self.assertEqual(len(warnings), 1)
        self.assertIn("left_prop", warnings[0])
        self.assertIn("right_prop", warnings[0])
        self.assertIn("50.0", warnings[0])

    def test_overlap_analysis_skips_slots_without_explicit_dimensions(self):
        layout = {
            "scene_id": self.scene,
            "slots": [{
                "slot_id": "legacy_slot", "layer": "l2_dynamic",
                "x": 10, "y": 10, "scale": 1, "pool": ["cell:legacy:r0_c0"],
            }],
        }
        warnings = l2_dynamic_overlap_warnings(layout, {
            "scene_id": self.scene, "assets": [{"id": "legacy"}],
        })
        self.assertEqual(len(warnings), 1)
        self.assertIn("skipped 1 l2_dynamic slot", warnings[0])

    def test_validates_moving_track_pool_clip_references(self):
        layout = {
            "scene_id": self.scene,
            "canvas": {"width": 1920, "height": 1080},
            "full_layers": {"base": ["street"]},
            "clips": {
                "street_loop": {
                    "asset_id": "street", "row": 0, "start_col": 0,
                    "frame_count": 1, "fps": 4, "loop": True,
                }
            },
            "moving_tracks": [{
                "track_id": "street_traffic",
                "pool": ["clip:street_loop"],
            }],
            "slots": [],
        }
        manifest = {
            "scene_id": self.scene,
            "assets": [{
                "id": "street",
                "repo_target_path": f"game_assets/scenes/{self.scene}/l1_base/street__full__raw_NEW.png",
                "columns": 1, "rows": 1,
            }],
        }
        self.manifest_path.write_text(json.dumps(manifest), encoding="utf-8")
        (self.docs / f"{self.scene}_layout.json").write_text(json.dumps(layout), encoding="utf-8")

        result = resolve_scene(self.root, self.scene, self.docs)

        self.assertEqual(result["layout"]["moving_track_count"], 1)
        self.assertEqual(result["layout"]["reference_validation"], "passed")

if __name__ == "__main__":
    unittest.main()
