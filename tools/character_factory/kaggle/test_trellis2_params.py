"""Unit tests for tools/character_factory/kaggle/trellis2_params.py and prompt wiring (D3D-PARAM-01)."""

from __future__ import annotations

import sys
import unittest
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import trellis2_params as tp  # noqa: E402
from trellis2_infer import build_trellis2_prompt, parse_cli_params  # noqa: E402


def make_prompt(params):
    return build_trellis2_prompt(
        image_filename="apose.png",
        seed=42,
        use_upsample=True,
        upsample_resolution=1024,
        remesh_resolution=768,
        decimate_faces=150000,
        texture_size=2048,
        filename_prefix="char15c_test",
        params=params,
    )


class Trellis2ParamsTests(unittest.TestCase):
    def test_current_profile_matches_today(self) -> None:
        p = tp.get_param_profile("current")
        self.assertEqual(p["structure_steps"], 16)
        self.assertEqual(p["structure_shift"], 5.0)
        self.assertAlmostEqual(p["structure_guidance_end"], 0.667)
        self.assertIsNone(p["shape_shift"])
        self.assertAlmostEqual(p["shape_guidance_end"], 0.769)
        self.assertIsNone(p["texture_shift"])
        self.assertEqual(p["uv_padding"], 1)
        self.assertEqual(p["crease_angle"], 180.0)

    def test_ab_profile_official_values(self) -> None:
        p = tp.get_param_profile("ab_test")
        self.assertAlmostEqual(p["structure_guidance_end"], 0.769)
        self.assertAlmostEqual(p["shape_guidance_end"], 0.667)
        self.assertEqual(p["shape_shift"], 3.0)
        self.assertEqual(p["texture_shift"], 3.0)
        self.assertEqual(p["uv_padding"], 4)

    def test_overrides_validation(self) -> None:
        name, p = tp.resolve_params("current", {"shape_shift": 3, "uv_padding": 4, "crease_angle": 70})
        self.assertEqual(name, "current")
        self.assertEqual(p["shape_shift"], 3.0)
        self.assertEqual(p["uv_padding"], 4)
        self.assertEqual(p["crease_angle"], 70.0)
        with self.assertRaises(ValueError):
            tp.resolve_params("nope", {})
        with self.assertRaises(ValueError):
            tp.resolve_params("current", {"uv_padding": 99})
        with self.assertRaises(ValueError):
            tp.resolve_params("current", {"shape_steps": 2.5})
        with self.assertRaises(ValueError):
            tp.resolve_params("current", {"bogus": 1})

    def test_prompt_current_has_no_shift_nodes(self) -> None:
        prompt = make_prompt(tp.get_param_profile("current"))
        self.assertAlmostEqual(prompt["8"]["inputs"]["start_percent"], 0.667)
        self.assertAlmostEqual(prompt["13"]["inputs"]["start_percent"], 0.769)
        self.assertEqual(prompt["10"]["inputs"]["shift"], 5.0)
        self.assertEqual(prompt["16"]["inputs"]["model"], ["14", 0])
        self.assertEqual(prompt["18"]["inputs"]["model"], ["14", 0])
        self.assertEqual(prompt["21"]["inputs"]["model"], ["3", 0])
        self.assertEqual(prompt["26"]["inputs"]["padding"], 1)
        self.assertEqual(prompt["25"]["inputs"]["crease_angle"], 180.0)
        self.assertNotIn("31", prompt)
        self.assertNotIn("32", prompt)

    def test_prompt_ab_adds_shift_nodes(self) -> None:
        prompt = make_prompt(tp.get_param_profile("ab_test"))
        self.assertAlmostEqual(prompt["8"]["inputs"]["start_percent"], 0.769)
        self.assertAlmostEqual(prompt["13"]["inputs"]["start_percent"], 0.667)
        self.assertEqual(prompt["31"]["class_type"], "ModelSamplingSD3")
        self.assertEqual(prompt["31"]["inputs"]["model"], ["14", 0])
        self.assertEqual(prompt["31"]["inputs"]["shift"], 3.0)
        self.assertEqual(prompt["16"]["inputs"]["model"], ["31", 0])
        self.assertEqual(prompt["18"]["inputs"]["model"], ["31", 0])
        self.assertEqual(prompt["32"]["class_type"], "ModelSamplingSD3")
        self.assertEqual(prompt["32"]["inputs"]["model"], ["3", 0])
        self.assertEqual(prompt["32"]["inputs"]["shift"], 3.0)
        self.assertEqual(prompt["21"]["inputs"]["model"], ["32", 0])
        self.assertEqual(prompt["26"]["inputs"]["padding"], 4)

    def test_cli_params_parse(self) -> None:
        name, p = parse_cli_params(["--param-profile", "ab_test", "--uv-padding", "8", "--crease-angle", "75"])
        self.assertEqual(name, "ab_test")
        self.assertEqual(p["uv_padding"], 8)
        self.assertEqual(p["crease_angle"], 75.0)
        self.assertEqual(p["shape_shift"], 3.0)
        _, p2 = parse_cli_params([])
        self.assertEqual(p2, tp.get_param_profile("current"))


if __name__ == "__main__":
    unittest.main()
