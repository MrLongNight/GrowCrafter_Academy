"""Unit tests for tools/character_factory/style_projection.py (D3D-STYLE-01)."""

from __future__ import annotations

import math
import sys
import unittest
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import style_projection as sp  # noqa: E402


class ProjectionWeightTests(unittest.TestCase):
    def test_front_is_full_and_back_is_zero(self) -> None:
        self.assertEqual(sp.projection_weight(-1.0), 1.0)
        self.assertEqual(sp.projection_weight(sp.BODY_FULL_NY), 1.0)
        self.assertEqual(sp.projection_weight(sp.BODY_ZERO_NY), 0.0)
        self.assertEqual(sp.projection_weight(0.5), 0.0)
        self.assertEqual(sp.projection_weight(1.0), 0.0)
        self.assertTrue(0.0 < sp.projection_weight(-0.15) < 1.0)

    def test_weight_decreases_with_normal_y(self) -> None:
        ws = [sp.projection_weight(ny) for ny in (-0.35, -0.25, -0.15, -0.05, 0.05)]
        self.assertEqual(ws, sorted(ws, reverse=True))
        self.assertTrue(all(0.0 <= w <= 1.0 for w in ws))
        self.assertGreater(ws[1], 0.0)
        self.assertLess(ws[3], 0.5)

    def test_back_tone_weight_only_on_back(self) -> None:
        self.assertEqual(sp.back_tone_weight(-0.5), 0.0)
        self.assertEqual(sp.back_tone_weight(0.15), 0.0)
        self.assertAlmostEqual(sp.back_tone_weight(0.40), 1.0)
        self.assertGreater(sp.back_tone_weight(0.30), 0.0)
        self.assertLess(sp.back_tone_weight(0.30), 1.0)


class ArmRiskTests(unittest.TestCase):
    def test_side_facing_share(self) -> None:
        self.assertAlmostEqual(sp.side_facing_share([-1.0, 0.0, 0.0, 1.0]), 0.5)
        self.assertEqual(sp.side_facing_share([]), 0.0)

    def test_overlap_risk_full_and_disjoint(self) -> None:
        arm = [(0.01, 1.0), (0.02, 1.02)]
        torso = [(0.0, 1.0), (0.5, 1.5)]
        full = sp.arm_double_projection_risk(arm, torso)
        self.assertEqual(full["overlapping_arm_points"], 2)
        self.assertEqual(full["overlap_share"], 1.0)
        disjoint = sp.arm_double_projection_risk([(1.0, 1.0)], [(0.0, 1.0)])
        self.assertEqual(disjoint["overlap_share"], 0.0)
        empty = sp.arm_double_projection_risk([], torso)
        self.assertEqual(empty["overlap_share"], 0.0)


class PaletteTests(unittest.TestCase):
    def test_mean_opaque_color_skips_transparent_and_skin(self) -> None:
        px = [(255, 0, 0, 0), (10, 20, 240, 255), (220, 160, 130, 255), (20, 20, 20, 255)]
        mean = sp.mean_opaque_color(px)
        self.assertAlmostEqual(mean[0], 15 / 255.0, places=3)
        self.assertAlmostEqual(mean[1], 20 / 255.0, places=3)
        self.assertAlmostEqual(mean[2], 130 / 255.0, places=3)

    def test_quantize_palette_is_deterministic_and_bounded(self) -> None:
        samples = [(i / 64.0, (i % 8) / 8.0, 1.0 - i / 64.0) for i in range(64)]
        a = sp.quantize_palette(samples, palette_size=6)
        b = sp.quantize_palette(samples, palette_size=6)
        self.assertEqual(a, b)
        self.assertLessEqual(len(a), 6)
        self.assertTrue(all(0.0 <= c <= 1.0 for col in a for c in col))
        self.assertEqual(sp.quantize_palette([], palette_size=6), [])

    def test_calm_palette_reduces_variance_and_keeps_mean(self) -> None:
        samples = [(0.10, 0.12, 0.14), (0.12, 0.13, 0.15), (0.80, 0.82, 0.84), (0.82, 0.83, 0.85),
                   (0.11, 0.13, 0.15), (0.81, 0.82, 0.84)]
        out, palette, stats = sp.calm_palette(samples, strength=0.6, palette_size=2)
        self.assertEqual(len(out), len(samples))
        self.assertLessEqual(len(palette), 2)
        self.assertLess(stats["variance_after"], stats["variance_before"])
        self.assertGreater(stats["mean_shift"], 0.0)
        mean_in = [sum(p[i] for p in samples) / len(samples) for i in range(3)]
        mean_out = [sum(p[i] for p in out) / len(out) for i in range(3)]
        for i in range(3):
            self.assertTrue(math.isclose(mean_in[i], mean_out[i], abs_tol=0.08))
        # strength 0 leaves samples untouched
        same, _, _ = sp.calm_palette(samples, strength=0.0, palette_size=2)
        self.assertEqual(same, [[round(c, 5) for c in p] for p in samples])


if __name__ == "__main__":
    unittest.main()
