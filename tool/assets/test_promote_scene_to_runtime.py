import json
import tempfile
import unittest
from pathlib import Path

from PIL import Image

import promote_scene_to_runtime


class PromoteSceneToRuntimeTest(unittest.TestCase):
    def test_promotes_qa_attaches_display_sizes_updates_pubspec_and_syncs(self):
        with tempfile.TemporaryDirectory() as tmp:
            base = Path(tmp)
            root = base / "game_assets"
            runtime = root / "runtime"
            pubspec = base / "pubspec.yaml"
            scene_id = "S01_growshop"
            scene_dir = root / "scenes" / scene_id
            l2 = scene_dir / "l2_dynamic"
            l2.mkdir(parents=True)
            runtime.mkdir(parents=True)

            pubspec.write_text(
                "flutter:\n"
                "  assets:\n"
                "    - game_assets/runtime/data/\n"
                "    - game_assets/runtime/content/\n"
                "    - game_assets/runtime/scenes/\n"
                "    - game_assets/runtime/sprites/\n"
                "    - game_assets/runtime/audio/\n",
                encoding="utf-8",
            )
            (scene_dir / f"{scene_id}_manifest.json").write_text(
                json.dumps(
                    {
                        "perspective_presentation": {"interior_camera_zoom_factor": 2.0},
                        "assets": [
                            {
                                "id": "tent_demo",
                                "layer": "l2_dynamic",
                                "visible_dimensions_px": {"width_px": 100, "height_px": 200},
                            }
                        ],
                    }
                ),
                encoding="utf-8",
            )
            (l2 / "tent_demo_01_trans_OK.webp").write_bytes(b"old")
            (l2 / "tent_demo_01_trans_QA.webp").write_bytes(b"new-webp")
            (l2 / "assets_meta.json").write_text(
                json.dumps(
                    {
                        "assets": [
                            {
                                "file": "tent_demo_01_trans_OK.webp",
                                "status": "OK",
                                "approval": "approved",
                                "integration": {"id": "tent_demo", "layer": "l2_dynamic"},
                            },
                            {
                                "file": "tent_demo_01_trans_QA.webp",
                                "status": "QA",
                                "approval": "stale",
                                "supersedes_ok": True,
                                "anchor": "bottom_center",
                                "integration": {"id": "tent_demo", "layer": "l2_dynamic"},
                            },
                        ]
                    }
                ),
                encoding="utf-8",
            )

            summary = promote_scene_to_runtime.promote_scene(
                root=root, runtime=runtime, pubspec=pubspec, scene_id=scene_id
            )
            self.assertEqual(summary["promoted_qa_frames"], 1)
            self.assertEqual(summary["synced_runtime_assets"], 1)
            self.assertIn(
                "    - game_assets/runtime/scenes/S01_growshop/l2_dynamic/",
                pubspec.read_text(encoding="utf-8"),
            )
            manifest = json.loads((runtime / "manifest.json").read_text(encoding="utf-8"))
            entry = manifest["assets"][0]
            self.assertEqual(entry["status"], "approved")
            self.assertEqual(entry["displayWidthPx"], 200.0)
            self.assertEqual(entry["displayHeightPx"], 400.0)
            self.assertEqual((runtime / "scenes" / scene_id / "l2_dynamic" / "tent_demo_01_trans.webp").read_bytes(), b"new-webp")

    def test_computes_display_sizes_from_physical_dimensions_and_unifies_sheet_bounds(self):
        with tempfile.TemporaryDirectory() as tmp:
            base = Path(tmp)
            root = base / "game_assets"
            runtime = root / "runtime"
            pubspec = base / "pubspec.yaml"
            scene_id = "S01_growshop"
            scene_dir = root / "scenes" / scene_id
            l0 = scene_dir / "l0_behind"
            l2 = scene_dir / "l2_dynamic"
            l0.mkdir(parents=True)
            l2.mkdir(parents=True)
            runtime.mkdir(parents=True)

            pubspec.write_text(
                "flutter:\n"
                "  assets:\n"
                "    - game_assets/runtime/data/\n"
                "    - game_assets/runtime/content/\n"
                "    - game_assets/runtime/scenes/\n"
                "    - game_assets/runtime/sprites/\n"
                "    - game_assets/runtime/audio/\n",
                encoding="utf-8",
            )
            (scene_dir / f"{scene_id}_manifest.json").write_text(
                json.dumps(
                    {
                        "schema_version": "2.0",
                        "global_scale": {"virtual_pixels_per_game_meter": 120},
                        "perspective_presentation": {"interior_camera_zoom_factor": 2.0},
                        "assets": [
                            {
                                "id": "pedestrian_coffee",
                                "layer": "l0_behind",
                                "physical_dimensions_m": {"width_m": 0.85, "height_m": 1.75},
                            },
                            {
                                "id": "counter_mug",
                                "layer": "l2_dynamic",
                                "physical_dimensions_m": {"width_m": 0.12, "height_m": 0.16},
                            },
                        ],
                    }
                ),
                encoding="utf-8",
            )

            # Two animation frames of the same sheet with different visible widths/heights.
            f1 = Image.new("RGBA", (100, 100), (0, 0, 0, 0))
            for x in range(30, 70):
                for y in range(20, 100):
                    f1.putpixel((x, y), (255, 0, 0, 255))
            f1.save(l0 / "pedestrian_coffee_trans_f01_OK.webp", "WEBP", lossless=True)

            f2 = Image.new("RGBA", (100, 100), (0, 0, 0, 0))
            for x in range(20, 80):
                for y in range(30, 100):
                    f2.putpixel((x, y), (0, 255, 0, 255))
            f2.save(l0 / "pedestrian_coffee_trans_f02_OK.webp", "WEBP", lossless=True)

            mug = Image.new("RGBA", (100, 100), (0, 0, 0, 0))
            for x in range(10, 90):
                for y in range(10, 90):
                    mug.putpixel((x, y), (0, 0, 255, 255))
            mug.save(l2 / "counter_mug_trans_OK.webp", "WEBP", lossless=True)

            (l0 / "assets_meta.json").write_text(
                json.dumps(
                    {
                        "assets": [
                            {
                                "file": "pedestrian_coffee_trans_f01_OK.webp",
                                "status": "OK",
                                "approval": "approved",
                                "anchor": "bottom_center",
                                "integration": {"id": "pedestrian_coffee", "layer": "l0_behind"},
                            },
                            {
                                "file": "pedestrian_coffee_trans_f02_OK.webp",
                                "status": "OK",
                                "approval": "approved",
                                "anchor": "bottom_center",
                                "integration": {"id": "pedestrian_coffee", "layer": "l0_behind"},
                            },
                        ]
                    }
                ),
                encoding="utf-8",
            )
            (l2 / "assets_meta.json").write_text(
                json.dumps(
                    {
                        "assets": [
                            {
                                "file": "counter_mug_trans_OK.webp",
                                "status": "OK",
                                "approval": "approved",
                                "anchor": "bottom_center",
                                "integration": {"id": "counter_mug", "layer": "l2_dynamic"},
                            }
                        ]
                    }
                ),
                encoding="utf-8",
            )

            promote_scene_to_runtime.promote_scene(
                root=root, runtime=runtime, pubspec=pubspec, scene_id=scene_id
            )
            manifest = json.loads((runtime / "manifest.json").read_text(encoding="utf-8"))
            by_file = {Path(a["file"]).name: a for a in manifest["assets"]}

            # Both pedestrian frames share the sheet max visible bounds (60x80) and 120 px/m scale.
            for frame_name in ("pedestrian_coffee_trans_f01.webp", "pedestrian_coffee_trans_f02.webp"):
                entry = by_file[frame_name]
                self.assertEqual(entry["displayWidthPx"], 102.0)
                self.assertEqual(entry["displayHeightPx"], 210.0)
                self.assertEqual(entry["visibleWidth"], 60)
                self.assertEqual(entry["visibleHeight"], 80)

            # Interior mug uses physical_dimensions_m * 120 * interior_camera_zoom_factor (2.0).
            mug_entry = by_file["counter_mug_trans.webp"]
            self.assertEqual(mug_entry["displayWidthPx"], 28.8)
            self.assertEqual(mug_entry["displayHeightPx"], 38.4)


if __name__ == "__main__":
    unittest.main()
