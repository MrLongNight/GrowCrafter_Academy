from __future__ import annotations

import json
import sys
import tempfile
import unittest
from pathlib import Path
from unittest.mock import patch

from PIL import Image

ROOT = Path(__file__).resolve().parents[2]
SCRIPT = ROOT / "tool/assets/slice_c01_character_rig.py"
CONFIG = ROOT / "game_assets/runtime/characters/C01_character-male/C01_character-male_rig_calibrated.json"


class C01CalibratedSlicerTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls) -> None:
        import importlib.util
        spec = importlib.util.spec_from_file_location("slice_c01_character_rig", SCRIPT)
        if spec is None or spec.loader is None:
            raise RuntimeError("Unable to load calibrated C01 slicer")
        cls.slicer = importlib.util.module_from_spec(spec)
        sys.modules[spec.name] = cls.slicer
        spec.loader.exec_module(cls.slicer)
        cls.config = json.loads(CONFIG.read_text(encoding="utf-8"))

    def test_calibration_has_81_unique_sprites_and_all_20_hand_pivots(self) -> None:
        all_specs = (
            self.config["bodyAndHeads"]
            + self.config["hands"]
            + self.config["faceParts"]
        )
        self.assertEqual(len(all_specs), 81)
        self.assertEqual(len({item["id"] for item in all_specs}), 81)
        self.assertEqual(len(self.config["hands"]), 20)
        self.assertTrue(all("wristPivot" in item and "baseRotationDeg" in item
                            for item in self.config["hands"]))

    def test_all_explicit_source_boxes_stay_inside_the_2720_by_1530_sheet(self) -> None:
        for item in self.config["bodyAndHeads"] + self.config["hands"]:
            box = item["bbox"]
            self.assertGreaterEqual(box["x"], 0, item["id"])
            self.assertGreaterEqual(box["y"], 0, item["id"])
            self.assertLessEqual(box["x"] + box["width"], 2720, item["id"])
            self.assertLessEqual(box["y"] + box["height"], 1530, item["id"])

    def test_projection_slicing_finds_gutters_not_equal_grid_boundaries(self) -> None:
        mask = __import__("numpy").zeros((120, 160), dtype=bool)
        for row in range(4):
            for col in range(4):
                mask[row*30+4:row*30+24, col*40+5:col*40+34] = True
        xcuts = self.slicer.projection_cuts(mask, axis=1)
        ycuts = self.slicer.projection_cuts(mask, axis=0)
        self.assertEqual(len(xcuts), 5)
        self.assertEqual(len(ycuts), 5)
        self.assertNotEqual(xcuts[1], 40)
        self.assertNotEqual(ycuts[1], 30)

    def test_magenta_key_removes_enclosed_islands_and_preserves_dark_outline(self) -> None:
        import numpy as np
        rgb = np.zeros((24, 24, 3), dtype=np.uint8)
        rgb[:] = (255, 0, 255)
        rgb[5:19, 5:19] = (59, 42, 32)
        rgb[10:14, 10:14] = (255, 0, 255)
        rgba = self.slicer.key_and_despill(rgb)
        alpha = np.asarray(rgba.getchannel("A"))
        self.assertEqual(int(alpha[11, 11]), 0)
        self.assertEqual(int(alpha[6, 6]), 255)

    def test_real_sheets_generate_exactly_81_webp_sprites(self) -> None:
        with tempfile.TemporaryDirectory() as temp_dir:
            output = Path(temp_dir)
            with patch.object(sys, "argv", [
                "slice_c01_character_rig.py",
                "--output-dir", str(output),
            ]):
                self.slicer.main()
            sprites = sorted(output.glob("*.webp"))
            self.assertEqual(len(sprites), 81)
            self.assertTrue((output / "qa_rig_sprite_inventory.png").is_file())
            self.assertTrue(all(Image.open(path).mode == "RGBA" for path in sprites))


if __name__ == "__main__":
    unittest.main()
