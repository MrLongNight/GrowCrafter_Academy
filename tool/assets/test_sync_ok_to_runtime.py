import json
import tempfile
import unittest
from pathlib import Path

from sync_ok_to_runtime import sync


class RuntimeManifestMetadataTests(unittest.TestCase):
    def setUp(self):
        self.temp = tempfile.TemporaryDirectory()
        self.base = Path(self.temp.name)
        self.root = self.base / "game_assets"
        self.folder = self.root / "scenes" / "growshop" / "l2_dynamic"
        self.folder.mkdir(parents=True)
        self.source = self.folder / "fan_trans_g01_f01_OK.webp"
        self.source.write_bytes(b"approved-webp")
        self.runtime = self.root / "runtime"
        self.pubspec = self.base / "pubspec.yaml"
        self.pubspec.write_text(
            "assets:\n  - game_assets/runtime/scenes/\n  - game_assets/runtime/sprites/\n"
            "  - game_assets/runtime/audio/\n  - game_assets/runtime/data/\n  - game_assets/runtime/content/\n",
            encoding="utf-8",
        )
        self.meta_path = self.folder / "assets_meta.json"
        self.record = {
            "file": self.source.name, "status": "OK", "approval": "approved",
            "approved_at": "2026-12-13T23:00:00+01:00",
            "integration_resolved": {"layout": "row_groups", "background": "magenta_#FF00FE",
                                     "blend_mode": "normal", "layer": "l2_dynamic",
                                     "anchor_source": "bottom_center"},
            "sequence": {"id": "fan_ceiling", "group": 1, "fps": 6,
                         "playback": "ping_pong", "order": [1, 2, 3, 4, 3, 2],
                         "frames_per_sequence": 4},
            "anchor_source": None, "anchor_applied": "bottom_center",
            "layer": None, "blend_mode": None, "background": None, "frames": None,
        }
        self.write_meta(self.record)

    def tearDown(self):
        self.temp.cleanup()

    def write_meta(self, record):
        self.meta_path.write_text(json.dumps({"assets": [record]}), encoding="utf-8")

    def test_runtime_manifest_carries_sequence_and_integration(self):
        sync(self.root, self.runtime, self.pubspec, run_check=False)
        data = json.loads((self.runtime / "manifest.json").read_text())
        self.assertEqual(data["schemaVersion"], 3)
        asset = data["assets"][0]
        self.assertEqual(asset["sequence"]["id"], "fan_ceiling")
        self.assertEqual(asset["sequence"]["fps"], 6)
        self.assertEqual(asset["integrationResolved"]["layout"], "row_groups")
        self.assertEqual(asset["fps"], 6)
        self.assertEqual(asset["playback"], "ping_pong")
        self.assertEqual(asset["frames"], 4)
        self.assertEqual(asset["framesPerSequence"], 4)
        self.assertEqual(asset["blendMode"], "normal")
        self.assertEqual(asset["layer"], "l2_dynamic")
        self.assertEqual(asset["background"], "magenta_#FF00FE")
        self.assertEqual(asset["anchor"], "bottom_center")
        self.assertEqual(asset["anchorSource"], "bottom_center")
        self.assertEqual(asset["approval"], "approved")
        self.assertEqual(asset["approvedAt"], self.record["approved_at"])

    def test_strict_mode_rejects_missing_metadata_before_copy(self):
        self.meta_path.unlink()
        with self.assertRaisesRegex(RuntimeError, "metadata"):
            sync(self.root, self.runtime, self.pubspec, run_check=False, strict=True)
        self.assertFalse((self.runtime / "manifest.json").exists())

    def test_non_strict_mode_mirrors_stale_approval_as_stale(self):
        stale = dict(self.record)
        stale["approval"] = "stale"
        self.write_meta(stale)

        count = sync(self.root, self.runtime, self.pubspec, run_check=False, strict=False)

        self.assertEqual(count, 1)
        data = json.loads((self.runtime / "manifest.json").read_text())
        self.assertEqual(data["assets"][0]["status"], "stale")
        self.assertEqual(data["assets"][0]["approval"], "stale")

    def test_strict_mode_rejects_stale_approval(self):
        stale = dict(self.record)
        stale["approval"] = "stale"
        self.write_meta(stale)
        with self.assertRaisesRegex(RuntimeError, "stale"):
            sync(self.root, self.runtime, self.pubspec, run_check=False, strict=True)


    def test_scene_scope_ignores_unselected_sources_and_preserves_runtime_entries(self):
        unselected_folder = self.root / "scenes" / "city_map" / "l2_dynamic"
        unselected_folder.mkdir(parents=True)
        unselected_source = unselected_folder / "l2_special_vehicles_OK.webp"
        unselected_source.write_bytes(b"not-yet-approved-city-map")
        existing_runtime = self.runtime / "scenes" / "city_map" / "l2_dynamic" / "l2_special_vehicles.webp"
        existing_runtime.parent.mkdir(parents=True)
        existing_runtime.write_bytes(b"existing-runtime")
        self.runtime.mkdir(parents=True, exist_ok=True)
        manifest = self.runtime / "manifest.json"
        manifest.write_text(json.dumps({
            "schemaVersion": 3,
            "assets": [{
                "id": "existing_city_map_asset",
                "file": "game_assets/runtime/scenes/city_map/l2_dynamic/l2_special_vehicles.webp",
                "status": "approved",
                "managedBy": "game_assets_sync",
                "sourceFile": "scenes/city_map/l2_dynamic/l2_special_vehicles_OK.webp",
                "role": "scene",
                "sha256": "existing",
                "approval": "approved",
            }],
        }), encoding="utf-8")

        count = sync(
            self.root, self.runtime, self.pubspec,
            run_check=False, strict=True, scene_ids=["growshop"],
        )

        self.assertEqual(count, 1)
        data = json.loads(manifest.read_text(encoding="utf-8"))
        self.assertTrue(any(item["id"] == "existing_city_map_asset" for item in data["assets"]))
        self.assertTrue(existing_runtime.is_file())
        self.assertTrue((self.runtime / "scenes" / "growshop" / "l2_dynamic" / "fan_trans_g01_f01.webp").is_file())

    def test_old_manifest_fields_are_preserved(self):
        self.runtime.mkdir(parents=True)
        manifest = self.runtime / "manifest.json"
        manifest.write_text(json.dumps({
            "schemaVersion": 2, "customLegacyField": {"keep": True},
            "assets": [{"id": "external", "file": "game_assets/runtime/scenes/old.png", "managedBy": "external"}],
        }), encoding="utf-8")
        sync(self.root, self.runtime, self.pubspec, run_check=False)
        data = json.loads(manifest.read_text())
        self.assertEqual(data["schemaVersion"], 3)
        self.assertTrue(data["customLegacyField"]["keep"])
        self.assertEqual(data["assets"][0]["id"], "external")


if __name__ == "__main__":
    unittest.main()
