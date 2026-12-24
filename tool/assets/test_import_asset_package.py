import json
import tempfile
import unittest
from pathlib import Path

from PIL import Image

from import_asset_package import (
    PACKAGE_SPECS,
    build_missing_drive_dry_run_report,
    validate_and_import_package,
)


class ImportAssetPackageTests(unittest.TestCase):
    def test_expected_packages_include_missing_assets_and_no_characters(self):
        self.assertEqual(
            set(PACKAGE_SPECS),
            {
                "growshop_equipment",
                "seedshop_products",
                "plant_growth_strains",
                "harvest_vessels_ui",
            },
        )
        self.assertEqual(PACKAGE_SPECS["plant_growth_strains"]["expected_seed_strains"], 19)
        self.assertEqual(PACKAGE_SPECS["plant_growth_strains"]["expected_clone_strains"], 6)
        self.assertEqual(PACKAGE_SPECS["plant_growth_strains"]["expected_count"], 25)

    def test_dry_run_report_without_drive_folder_lists_19_seeds_and_clone_note(self):
        repo_assets = Path(__file__).resolve().parents[2] / "game_assets"
        report = build_missing_drive_dry_run_report("plant_growth_strains", repo_assets)
        self.assertEqual(report["status"], "dry_run_awaiting_drive_upload")
        self.assertEqual(report["expected_seed_strains"], 19)
        self.assertEqual(report["expected_clone_strains"], 6)
        self.assertEqual(len(report["catalog_seed_ids"]), 19)
        self.assertEqual(len(report["catalog_clone_ids"]), 15)
        self.assertTrue(any("15" in w for w in report["warnings"]))

    def test_validate_and_import_package_copies_images_and_docs(self):
        with tempfile.TemporaryDirectory() as tmp:
            base = Path(tmp)
            src = base / "src"
            root = base / "game_assets"
            src.mkdir()
            root.mkdir()
            img_path = src / "plant_seed_t1_01__grid3x2__m.png"
            Image.new("RGBA", (96, 64), (20, 120, 40, 255)).save(img_path)
            manifest = {
                "total_assets": 2,  # deliberate mismatch to verify warning without dropping assets
                "assets": [
                    {
                        "id": "plant_seed_t1_01",
                        "source_filename": img_path.name,
                        "repo_target_path": "game_assets/sprites/pflanzen/plant_seed_t1_01__grid3x2__m.png",
                        "layer": "l2_dynamic",
                    }
                ],
            }
            (src / "plant_growth_strains_manifest.json").write_text(
                json.dumps(manifest), encoding="utf-8"
            )
            (src / "plant_growth_strains_summary.md").write_text("# Summary\n", encoding="utf-8")

            dry = validate_and_import_package("plant_growth_strains", src, root, dry_run=True)
            self.assertEqual(dry["status"], "dry_run_ok")
            self.assertEqual(dry["imported_files"], 0)
            self.assertTrue(any("total=2" in w for w in dry["warnings"]))

            live = validate_and_import_package("plant_growth_strains", src, root, dry_run=False)
            self.assertEqual(live["status"], "imported")
            self.assertEqual(live["imported_files"], 1)
            self.assertTrue((root / "sprites/pflanzen" / img_path.name).is_file())
            self.assertTrue((root / "sprites/pflanzen/plant_growth_strains_manifest.json").is_file())

    def test_harvest_vessels_ui_rejects_escape_path(self):
        with tempfile.TemporaryDirectory() as tmp:
            base = Path(tmp)
            src = base / "src"
            root = base / "game_assets"
            src.mkdir()
            root.mkdir()
            img_path = src / "bad.png"
            Image.new("RGBA", (16, 16), (0, 0, 0, 255)).save(img_path)
            manifest = {
                "total_assets": 1,
                "assets": [
                    {
                        "id": "bad",
                        "source_filename": "bad.png",
                        "repo_target_path": "game_assets/scenes/S01_growshop/bad.png",
                        "layer": "l2_dynamic",
                    }
                ],
            }
            (src / "harvest_vessels_ui_manifest.json").write_text(
                json.dumps(manifest), encoding="utf-8"
            )
            res = validate_and_import_package("harvest_vessels_ui", src, root, dry_run=True)
            self.assertEqual(res["status"], "failed")
            self.assertTrue(res["errors"])

    def test_growshop_items_schema_canonicalizes_target_and_preserves_cell_order(self):
        with tempfile.TemporaryDirectory() as tmp:
            base = Path(tmp)
            src = base / "src"
            root = base / "game_assets"
            src.mkdir()
            (root / "runtime/data").mkdir(parents=True)
            (root / "runtime/data/growshop_catalog.json").write_text(
                json.dumps({"products": [{"id": "tent_t1_01"}, {"id": "sem01_01"}]}),
                encoding="utf-8",
            )
            img = src / "tent_t1_01__grid2x2__xl_NEW.jpg"
            Image.new("RGB", (64, 64), (10, 90, 20)).save(img)
            manifest = {
                "images_count": 2,
                "items": [
                    {
                        "product_id": "tent_t1_01",
                        "file": img.name,
                        "repo_path": f"game_assets/equipment/{img.name}",
                        "z_layer": "l2_dynamic",
                        "mode": "grid2x2",
                        "columns": 2,
                        "rows": 2,
                        "frame_count": 4,
                        "cell_order": ["shop_card", "tent_active", "tent_off", "tent_alt"],
                        "zone": "zone_floor_utility",
                        "anchor": "bottom_center",
                        "mvp": True,
                    },
                    {
                        "product_id": "shared_duct_kit",
                        "file": "shared_duct_kit__grid3x2__s_NEW.jpg",
                        "repo_path": "game_assets/equipment/shared_duct_kit__grid3x2__s_NEW.jpg",
                        "z_layer": "l2_dynamic",
                    },
                ],
            }
            Image.new("RGB", (96, 64), (40, 40, 40)).save(
                src / "shared_duct_kit__grid3x2__s_NEW.jpg"
            )
            (src / "growshop_equipment_manifest.json").write_text(
                json.dumps(manifest), encoding="utf-8"
            )
            (src / "growshop_equipment_summary.md").write_text("# Growshop\n", encoding="utf-8")

            res = validate_and_import_package("growshop_equipment", src, root, dry_run=False)
            self.assertEqual(res["status"], "imported")
            self.assertEqual(res["manifest_schema"], "items")
            self.assertEqual(res["imported_files"], 2)
            self.assertTrue((root / "sprites/equipment" / img.name).is_file())
            self.assertEqual(
                res["records"][0]["cell_order"],
                ["shop_card", "tent_active", "tent_off", "tent_alt"],
            )
            self.assertTrue(any("sem01_01" in w for w in res["warnings"]))
            self.assertTrue(any("shared_duct_kit" in w for w in res["warnings"]))

    def test_seedshop_products_schema_reads_products_logos_and_banners(self):
        with tempfile.TemporaryDirectory() as tmp:
            base = Path(tmp)
            src = base / "src"
            root = base / "game_assets"
            src.mkdir()
            root.mkdir()
            for name in ("seed_t1_01.jpg", "logo_a.jpg", "banner_a.jpg"):
                Image.new("RGB", (32, 32), (80, 120, 40)).save(src / name)
            manifest = {
                "counts": {"total_sheets": 3},
                "products": [{"product_id": "seed_t1_01", "file": "seed_t1_01.jpg"}],
                "breeder_logos": [{"breeder_id": "renis_seeds", "file": "logo_a.jpg"}],
                "promo_banners": [{"sheet_id": "promo_a", "file": "banner_a.jpg"}],
            }
            (src / "S02_seedshop_sprites_manifest.json").write_text(
                json.dumps(manifest), encoding="utf-8"
            )
            res = validate_and_import_package("seedshop_products", src, root, dry_run=True)
            self.assertEqual(res["status"], "dry_run_ok")
            self.assertEqual(res["manifest_schema"], "products")
            self.assertEqual(res["validated_count"], 3)


if __name__ == "__main__":
    unittest.main()
