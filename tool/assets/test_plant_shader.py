"""Regression tests for the PlantComic material contract."""

from pathlib import Path
import unittest

from validate_plant_shader import validate_material

ROOT = Path(__file__).resolve().parents[2]
MATERIAL = ROOT / "game_assets/shaders/plant_comic.fmat"
MASK = ROOT / "game_assets/runtime/plants/plant_symptom_mask.webp"


class PlantShaderValidationTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.source = MATERIAL.read_text(encoding="utf-8")

    def test_checked_in_material_and_mask_satisfy_contract(self):
        self.assertEqual(validate_material(self.source, mask_exists=MASK.is_file()), [])

    def test_missing_symptom_sampler_is_rejected(self):
        broken = self.source.replace(
            "texture(symptom_mask_texture, uv)",
            "texture(base_color_texture, uv)",
            1,
        )
        errors = validate_material(broken, mask_exists=True)
        self.assertTrue(any("symptom_mask_texture" in error for error in errors))

    def test_duplicate_parameter_is_rejected(self):
        broken = self.source.replace(
            "    { type: float, name: yellow_lower, hint: range(0.0, 1.0, 0.01), default: 0.0 },",
            "    { type: float, name: yellow_lower, hint: range(0.0, 1.0, 0.01), default: 0.0 },\n"
            "    { type: float, name: yellow_lower, default: 0.0 },",
            1,
        )
        errors = validate_material(broken, mask_exists=True)
        self.assertTrue(any("Duplicate material parameters" in error for error in errors))

    def test_missing_pbr_prepare_call_is_rejected(self):
        broken = self.source.replace("    PrepareMaterial(material);", "", 1)
        errors = validate_material(broken, mask_exists=True)
        self.assertTrue(any("PrepareMaterial(material)" in error for error in errors))


if __name__ == "__main__":
    unittest.main()
