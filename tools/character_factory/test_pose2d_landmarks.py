#!/usr/bin/env python3
"""Tests for the cutout 2D pose measurement (RIG-01)."""
import unittest

import pose2d_landmarks as pose


def _paint(rgba: bytearray, width: int, x0: int, x1: int, y: int) -> None:
    for x in range(max(0, x0), min(width - 1, x1) + 1):
        rgba[(y * width + x) * 4 + 3] = 255


def _person_rgba(width=200, height=400):
    """Synthetic A-pose silhouette with head, shoulders, torso, arms, legs and boots."""
    rgba = bytearray(width * height * 4)
    cx = width // 2
    for y in range(height):
        f = y / height
        if 0.04 <= f <= 0.20:  # head / hair
            half = 12
            _paint(rgba, width, cx - half, cx + half, y)
        if 0.225 <= f <= 0.55:  # torso
            half = 22
            _paint(rgba, width, cx - half, cx + half, y)
        if 0.225 <= f <= 0.30:  # shoulder yoke
            half = 30
            _paint(rgba, width, cx - half, cx + half, y)
        if 0.24 <= f <= 0.52:  # arms diagonal outwards, gap to torso
            t = (f - 0.24) / 0.28
            center = int(round(34 + t * 18))
            _paint(rgba, width, cx + center - 5, cx + center + 5, y)
            _paint(rgba, width, cx - center - 5, cx - center + 5, y)
        if 0.57 <= f <= 0.90:  # legs
            _paint(rgba, width, cx - 18, cx - 5, y)
            _paint(rgba, width, cx + 5, cx + 18, y)
        if 0.90 <= f <= 0.97:  # boots narrower -> ankle
            _paint(rgba, width, cx - 15, cx - 6, y)
            _paint(rgba, width, cx + 6, cx + 15, y)
        if 0.97 < f <= 0.995:  # feet
            _paint(rgba, width, cx - 20, cx - 4, y)
            _paint(rgba, width, cx + 4, cx + 20, y)
    return width, height, bytes(rgba)


class TestPose2dLandmarks(unittest.TestCase):
    def test_silhouette_bbox_and_runs(self):
        width, height = 20, 10
        rgba = bytearray(width * height * 4)
        _paint(rgba, width, 2, 4, 3)
        _paint(rgba, width, 8, 12, 3)
        _paint(rgba, width, 6, 9, 7)
        sil = pose.silhouette_from_rgba(width, height, bytes(rgba))
        self.assertEqual((sil.x0, sil.y0, sil.x1, sil.y1), (2, 3, 12, 7))
        self.assertEqual(sil.rows[0], ((2, 4), (8, 12)))
        self.assertEqual(sil.rows[1], ())
        self.assertEqual(sil.rows[4], ((6, 9),))
        with self.assertRaises(ValueError):
            pose.silhouette_from_rgba(0, 10, b"")
        with self.assertRaises(ValueError):
            pose.silhouette_from_rgba(2, 2, b"\x00" * 4)
        with self.assertRaises(ValueError):
            pose.silhouette_from_rgba(width, height, bytes(width * height * 4))

    def test_measure_synthetic_pose(self):
        width, height, rgba = _person_rgba()
        sil = pose.silhouette_from_rgba(width, height, rgba)
        m = pose.measure_pose2d(sil)
        self.assertAlmostEqual(m["shoulder"], 0.193, delta=0.02)
        self.assertAlmostEqual(m["hip"], 0.528, delta=0.03)
        self.assertAlmostEqual(m["crotch"], 0.554, delta=0.02)
        self.assertAlmostEqual(m["knee"], 0.5 * (m["hip"] + m["ankle"]), places=3)
        self.assertLess(m["ankle"], 1.0)
        self.assertGreater(m["ankle"], 0.85)
        self.assertGreater(m["hand"], 0.44)
        self.assertLess(m["hand"], 0.52)
        self.assertGreater(m["hand_half"], m["shoulder_half"])
        self.assertGreater(m["hip_half"], m["shoulder_half"] * 0.5)
        self.assertGreater(m["neck"], 0.10)
        self.assertLess(m["neck"], m["shoulder"])
        self.assertGreater(m["height_px"], 300)

    def test_measure_rejects_tiny_silhouette(self):
        rgba = bytearray(10 * 10 * 4)
        _paint(rgba, 10, 2, 8, 5)
        sil = pose.silhouette_from_rgba(10, 10, bytes(rgba))
        with self.assertRaises(ValueError):
            pose.measure_pose2d(sil)

    def test_build_rig_landmarks(self):
        sil = pose.silhouette_from_rgba(*_person_rgba())
        measured = pose.measure_pose2d(sil)
        lm = pose.build_rig_landmarks(measured, 1.68)
        self.assertEqual(lm["height"], 1.68)
        self.assertAlmostEqual(lm["scale"], 1.68 / 1.988)
        self.assertAlmostEqual(lm["head_top"][2], 1.68)
        self.assertLess(abs(lm["th_L"][0]), lm["sh_L"][0])
        self.assertAlmostEqual(lm["sh_L"][0], -lm["sh_R"][0])
        self.assertEqual(lm["el_L"][0], -lm["el_R"][0])
        zs = [lm[k][2] for k in ("hips", "spine1", "spine2", "spine3", "neck", "head", "head_top")]
        self.assertEqual(zs, sorted(zs))
        self.assertLess(lm["hd_L"][2], lm["sh_L"][2])
        self.assertLess(lm["ak_L"][2], lm["kn_L"][2])
        self.assertLess(lm["to_L"][1], lm["ak_L"][1])
        with self.assertRaises(ValueError):
            pose.build_rig_landmarks(measured, 0.0)

    def test_weight_regions(self):
        sil = pose.silhouette_from_rgba(*_person_rgba())
        lm = pose.build_rig_landmarks(pose.measure_pose2d(sil), 1.68)
        regions = pose.weight_regions(lm)
        self.assertGreater(regions["arm_x"], abs(lm["sh_L"][0]))
        self.assertLess(regions["arm_z"][0], regions["arm_z"][1])
        self.assertLess(regions["leg_z"], lm["hips"][2])
        self.assertLess(regions["foot_z"], regions["leg_z"])
        self.assertLess(regions["head_z"], regions["solid_head_z"])
        self.assertLessEqual(regions["solid_head_z"], lm["head_top"][2])
        self.assertEqual(regions["scale"], lm["scale"])

    def test_rigid_accessory_binding(self):
        verts = [(0.28, 0.0, 1.05), (0.0, -0.10, 1.05), (0.06, -0.10, 1.50), (0.0, 0.10, 1.50)]
        bone, indices, part = pose.rigid_accessory_binding("c06_mann_brille", verts, 1.68)
        self.assertEqual(bone, "DEF-head")
        self.assertEqual(part, "brille")
        self.assertEqual(indices, [2])
        bone, indices, part = pose.rigid_accessory_binding("c02_cousin_tasche", verts, 1.68)
        self.assertEqual(bone, "DEF-hips")
        self.assertEqual(part, "tasche")
        self.assertEqual(indices, [0])
        self.assertEqual(
            pose.rigid_accessory_binding("c07_frau_dutt_bomberjacke", verts, 1.68), (None, [], "")
        )
        self.assertEqual(pose.rigid_accessory_binding("", verts, 1.68), (None, [], ""))
        self.assertEqual(pose.rigid_accessory_binding("c06_test", verts, 0.0), (None, [], ""))


if __name__ == "__main__":
    unittest.main()
