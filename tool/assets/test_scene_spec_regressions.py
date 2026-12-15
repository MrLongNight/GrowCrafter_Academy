"""Regression tests for scene manifest field precedence and mode normalization."""
import unittest
from scene_spec import compile_scene_spec

class SceneSpecRegressionTests(unittest.TestCase):
    def _manifest(self, **overrides):
        asset = {
            "id": "fan",
            "repo_path": "game_assets/scenes/S03_wohnzimmer/l2_dynamic/fan__loop4x2__m_NEW.png",
            "mode": "loop4x2", "columns": 4, "rows": 2, "frame_count": 8,
            "layout": "row_groups",
            "cells_or_frames": {"fps": None, "playback": None},
            "fps": 7, "playback": "ping_pong",
        }
        asset.update(overrides)
        return {"scene": "S03_wohnzimmer", "assets": [asset]}

    def test_nested_null_does_not_mask_top_level_fps_and_playback(self):
        result = compile_scene_spec(self._manifest(), "# Guide")
        self.assertFalse(result["errors"])
        sequences = result["assets"][0]["sequences"]
        self.assertEqual([item["fps"] for item in sequences], [7, 7])
        self.assertEqual([item["playback"] for item in sequences], ["ping_pong", "ping_pong"])

    def test_loop_mode_detection_is_case_insensitive(self):
        result = compile_scene_spec(self._manifest(mode="LOOP4X2"), "# Guide")
        self.assertFalse(result["errors"])
        self.assertEqual(len(result["assets"][0]["sequences"]), 2)
        self.assertEqual(result["assets"][0]["sequences"][0]["playback"], "ping_pong")

if __name__ == "__main__":
    unittest.main()
