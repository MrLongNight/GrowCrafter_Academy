#!/usr/bin/env python3
"""Tests for pure animation helpers (D3D-ANIM-01)."""
import math
import unittest

import anim_utils as anim


class TestAnimUtils(unittest.TestCase):
    def test_quat_compatible_keeps_sign_and_flips_opposite(self):
        self.assertEqual(anim.quat_compatible(None, (1.0, 0.0, 0.0, 0.0)), (1.0, 0.0, 0.0, 0.0))
        self.assertEqual(anim.quat_compatible((1.0, 0.0, 0.0, 0.0), (0.9, 0.1, 0.0, 0.0)), (0.9, 0.1, 0.0, 0.0))
        flipped = anim.quat_compatible((1.0, 0.0, 0.0, 0.0), (-0.9, 0.1, 0.0, 0.0))
        self.assertEqual(flipped, (0.9, -0.1, 0.0, 0.0))
        self.assertGreaterEqual(sum(a * b for a, b in zip((1.0, 0.0, 0.0, 0.0), flipped)), 0.0)
        with self.assertRaises(ValueError):
            anim.quat_compatible(None, (1.0, 0.0, 0.0))

    def test_twist_angle_rotates_reference_around_axis(self):
        angle = anim.twist_angle((0.0, 1.0, 0.0), (1.0, 0.0, 0.0), (0.0, 0.0, -1.0))
        self.assertAlmostEqual(angle, math.pi / 2.0, places=5)
        angle = anim.twist_angle((0.0, 1.0, 0.0), (1.0, 0.0, 0.0), (0.0, 0.0, 1.0))
        self.assertAlmostEqual(angle, -math.pi / 2.0, places=5)
        self.assertAlmostEqual(anim.twist_angle((0.0, 1.0, 0.0), (1.0, 0.5, 0.0), (1.0, 2.0, 0.0)), 0.0, places=5)
        self.assertEqual(anim.twist_angle((0.0, 1.0, 0.0), (0.0, 1.0, 0.0), (1.0, 0.0, 0.0)), 0.0)
        with self.assertRaises(ValueError):
            anim.twist_angle((0.0, 0.0, 0.0), (1.0, 0.0, 0.0), (1.0, 0.0, 0.0))

    def test_two_bone_ik_reaches_lifted_target(self):
        hip = (0.0, 0.0, 0.78)
        knee = (0.10, 0.0, 0.47)
        ankle = (0.12, 0.0, 0.15)
        target = (0.12, 0.0, 0.21)
        new_knee, new_ankle = anim.solve_two_bone_ik(hip, knee, ankle, target)
        self.assertAlmostEqual(new_ankle[2], 0.21, places=4)
        self.assertAlmostEqual(new_ankle[0], 0.12, places=4)
        l1 = math.dist(hip, knee)
        l2 = math.dist(knee, ankle)
        self.assertAlmostEqual(math.dist(hip, new_knee), l1, places=3)
        self.assertAlmostEqual(math.dist(new_knee, new_ankle), l2, places=3)
        self.assertAlmostEqual(math.dist(hip, new_ankle), math.dist(hip, target), places=3)
        self.assertLess(ankle[2], new_knee[2])
        self.assertLess(new_knee[2], hip[2])

    def test_two_bone_ik_clamps_unreachable_target(self):
        hip = (0.0, 0.0, 0.8)
        knee = (0.0, -0.05, 0.45)
        ankle = (0.0, -0.02, 0.12)
        l1 = math.dist(hip, knee)
        l2 = math.dist(knee, ankle)
        _, new_ankle = anim.solve_two_bone_ik(hip, knee, ankle, (0.0, 0.0, 5.0))
        self.assertAlmostEqual(math.dist(hip, new_ankle), l1 + l2 - 1e-4, places=3)
        with self.assertRaises(ValueError):
            anim.solve_two_bone_ik(hip, hip, ankle, (0.0, 0.0, 0.2))
        with self.assertRaises(ValueError):
            anim.solve_two_bone_ik(hip, knee, ankle, hip)


if __name__ == "__main__":
    unittest.main()
