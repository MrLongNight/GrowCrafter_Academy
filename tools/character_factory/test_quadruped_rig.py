"""Unit tests for tools/character_factory/rig_quadruped_spec.py (D3D-PET-01)."""

from __future__ import annotations

import sys
import unittest
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import rig_quadruped_spec as spec  # noqa: E402


class QuadrupedLayoutTests(unittest.TestCase):
    def test_layout_has_25_bones_and_valid_parents(self) -> None:
        layout = spec.quadruped_bone_layout(0.28)
        self.assertEqual(len(layout), 25)
        names = [b["name"] for b in layout]
        self.assertEqual(len(set(names)), 25)
        seen = set()
        for b in layout:
            if b["parent"] is not None:
                self.assertIn(b["parent"], seen, f"parent {b['parent']} must come before {b['name']}")
            seen.add(b["name"])
        self.assertEqual(sum(1 for n in names if n.startswith("leg_")), 12)
        self.assertEqual(sum(1 for n in names if n.startswith("tail.")), 4)
        self.assertNotIn("DEF-hips", names)
        zs = [c for b in layout for c in (b["head"][2], b["tail"][2])]
        self.assertGreaterEqual(min(zs), 0.0)
        self.assertLessEqual(max(zs), 0.28 * 0.95)

    def test_layout_scales_with_height(self) -> None:
        small = spec.quadruped_bone_layout(0.28)
        big = spec.quadruped_bone_layout(0.56)
        self.assertAlmostEqual(big[1]["head"][2], small[1]["head"][2] * 2.0, places=4)
        with self.assertRaises(ValueError):
            spec.quadruped_bone_layout(0.0)


class QuadrupedWeightTests(unittest.TestCase):
    def test_nearest_bone_assigns_paws_and_ears(self) -> None:
        layout = spec.quadruped_bone_layout(0.28)
        paw_tip = (0.09 * 0.28, -0.27 * 0.28, 0.03 * 0.28)
        self.assertEqual(spec.assign_vertex_bone(paw_tip, layout), "leg_FL_paw")
        ear_tip = (0.06 * 0.28, -0.38 * 0.28, 0.92 * 0.28)
        self.assertEqual(spec.assign_vertex_bone(ear_tip, layout), "ear.L")
        tail_tip = (0.0, 0.62 * 0.28, 0.90 * 0.28)
        self.assertEqual(spec.assign_vertex_bone(tail_tip, layout), "tail.04")


class QuadrupedClipTests(unittest.TestCase):
    def test_clips_exist_and_reject_unknown(self) -> None:
        self.assertEqual(spec.CLIP_NAMES, ("idle", "walk", "sleep"))
        for clip in spec.CLIP_NAMES:
            self.assertGreater(spec.clip_frame_count(clip), 0)
        with self.assertRaises(ValueError):
            spec.clip_pose("jump", 0)
        with self.assertRaises(ValueError):
            spec.clip_frame_count("jump")

    def test_walk_has_diagonal_phase_opposition(self) -> None:
        pose = spec.clip_pose("walk", 6)
        fl = pose["leg_FL_upper"][0]
        fr = pose["leg_FR_upper"][0]
        bl = pose["leg_BL_upper"][0]
        br = pose["leg_BR_upper"][0]
        self.assertAlmostEqual(fl, -fr)
        self.assertAlmostEqual(bl, fr * 0.9)
        self.assertAlmostEqual(br, fl * 0.9)
        self.assertNotEqual(fl, 0.0)
        self.assertIn("tail.01", pose)

    def test_sleep_folds_legs_and_lowers_head(self) -> None:
        pose = spec.clip_pose("sleep", 0)
        self.assertGreater(pose["leg_BL_upper"][0], 0.3)
        self.assertLess(pose["leg_BL_lower"][0], -0.5)
        self.assertLess(pose["neck"][0], -0.1)
        self.assertIn("ear.L", pose)

    def test_idle_is_a_loop(self) -> None:
        p0 = spec.clip_pose("idle", 0)
        p_end = spec.clip_pose("idle", spec.clip_frame_count("idle"))
        self.assertEqual(p0.keys(), p_end.keys())
        for key in p0:
            for a, b in zip(p0[key], p_end[key]):
                self.assertAlmostEqual(a, b, places=5)


if __name__ == "__main__":
    unittest.main()
