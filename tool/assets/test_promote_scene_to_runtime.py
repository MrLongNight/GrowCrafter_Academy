import json
import tempfile
import unittest
from pathlib import Path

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


if __name__ == "__main__":
    unittest.main()
