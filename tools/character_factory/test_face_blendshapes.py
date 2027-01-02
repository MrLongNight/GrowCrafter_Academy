#!/usr/bin/env python3
"""Unit tests for CHAR-15G facial blendshape definitions and export."""
from __future__ import annotations

import sys
import tempfile
import types
import unittest
from pathlib import Path
from unittest.mock import Mock

sys.path.insert(0, str(Path(__file__).resolve().parent))
import face_blendshapes as face


class TestBlendshapeDefinitions(unittest.TestCase):
    def test_required_visemes_and_expressions_are_defined(self):
        for name in (
            "viseme_A", "viseme_E", "viseme_I", "viseme_O", "viseme_U",
            "viseme_M", "blink_left", "blink_right", "smile",
            "brow_raise_left", "brow_raise_right", "brow_furrow",
        ):
            self.assertIn(name, face.SHAPE_NAMES)
        self.assertEqual(len(face.SHAPE_NAMES), len(set(face.SHAPE_NAMES)))

    def test_validates_sparse_vertex_deltas(self):
        result = face.validate_deltas({"smile": {0: (0.1, 0, -0.2)}}, 3)
        self.assertEqual(result["smile"][0], (0.1, 0.0, -0.2))

    def test_rejects_unknown_shape_and_out_of_range_vertex(self):
        with self.assertRaises(ValueError):
            face.validate_deltas({"grin": {0: (0, 0, 0)}}, 1)
        with self.assertRaises(ValueError):
            face.validate_deltas({"smile": {1: (0, 0, 0)}}, 1)

    def test_rejects_non_finite_or_malformed_delta(self):
        with self.assertRaises(ValueError):
            face.validate_deltas({"smile": {0: (0, float("nan"), 0)}}, 1)
        with self.assertRaises(ValueError):
            face.validate_deltas({"smile": {0: (0, 0)}}, 1)


class TestGlbMorphExport(unittest.TestCase):
    def test_export_enables_gltf_morph_targets(self):
        with tempfile.TemporaryDirectory() as directory:
            output = Path(directory) / "face.glb"
            exporter = Mock()
            exporter.return_value = {"FINISHED"}

            def export_side_effect(**kwargs):
                Path(kwargs["filepath"]).write_bytes(b"glTF")
                return {"FINISHED"}

            exporter.side_effect = export_side_effect
            bpy = types.SimpleNamespace(
                ops=types.SimpleNamespace(
                    object=types.SimpleNamespace(select_all=Mock()),
                    export_scene=types.SimpleNamespace(gltf=exporter),
                ),
                context=types.SimpleNamespace(
                    view_layer=types.SimpleNamespace(objects=types.SimpleNamespace(active=None))
                ),
            )
            previous = sys.modules.get("bpy")
            sys.modules["bpy"] = bpy
            try:
                obj = Mock()
                result = face.export_glb(obj, output)
            finally:
                if previous is None:
                    sys.modules.pop("bpy", None)
                else:
                    sys.modules["bpy"] = previous

            self.assertEqual(result, output)
            self.assertTrue(output.is_file())
            self.assertTrue(exporter.call_args.kwargs["export_morph"])
            self.assertEqual(exporter.call_args.kwargs["export_format"], "GLB")


class TestFitFaceBlendshapes(unittest.TestCase):
    BOUNDS = {"x_min": -0.10, "x_max": 0.10, "z_min": 1.50, "z_max": 1.76}

    @staticmethod
    def _grid():
        verts = []
        for zi in range(14):
            z = round(1.50 + zi * 0.02, 4)
            for xi in range(11):
                x = round(-0.10 + xi * 0.02, 4)
                verts.append((x, -0.10, z))
        return verts

    @staticmethod
    def _idx(verts, x, z):
        for i, v in enumerate(verts):
            if abs(v[0] - x) < 1e-6 and abs(v[2] - z) < 1e-6:
                return i
        raise AssertionError(f"vertex {x},{z} not found")

    def test_fit_produces_all_shapes_with_valid_deltas(self):
        verts = self._grid()
        deltas = face.fit_face_blendshapes(verts, self.BOUNDS)
        self.assertEqual(set(deltas), set(face.SHAPE_NAMES))
        validated = face.validate_deltas(deltas, len(verts))
        self.assertEqual(set(validated), set(face.SHAPE_NAMES))

    def test_visemes_open_and_close_the_mouth(self):
        verts = self._grid()
        deltas = face.fit_face_blendshapes(verts, self.BOUNDS)
        lower = self._idx(verts, 0.0, 1.56)
        upper = self._idx(verts, 0.0, 1.58)
        dz_a = deltas["viseme_A"][lower][2]
        dz_m = deltas["viseme_M"][lower][2]
        self.assertLess(dz_a, -0.003)
        self.assertGreater(dz_m, 0.0)
        self.assertLess(dz_a, dz_m)
        self.assertGreater(deltas["viseme_A"][upper][2], 0.0)
        self.assertLess(deltas["viseme_M"][upper][2], 0.0)
        self.assertEqual(deltas["viseme_A"][lower][0], 0.0)

    def test_blink_is_side_specific(self):
        verts = self._grid()
        deltas = face.fit_face_blendshapes(verts, self.BOUNDS)
        left = self._idx(verts, -0.04, 1.64)
        right = self._idx(verts, 0.04, 1.64)
        self.assertIn(left, deltas["blink_left"])
        self.assertNotIn(left, deltas["blink_right"])
        self.assertIn(right, deltas["blink_right"])
        self.assertNotIn(right, deltas["blink_left"])
        self.assertLess(deltas["blink_left"][left][2], 0.0)
        self.assertLess(deltas["blink_right"][right][2], 0.0)

    def test_brows_and_smile_directions(self):
        verts = self._grid()
        deltas = face.fit_face_blendshapes(verts, self.BOUNDS)
        brow_l = self._idx(verts, -0.04, 1.68)
        brow_r = self._idx(verts, 0.04, 1.68)
        self.assertGreater(deltas["brow_raise_left"][brow_l][2], 0.0)
        self.assertGreater(deltas["brow_raise_right"][brow_r][2], 0.0)
        self.assertLess(deltas["brow_furrow"][brow_l][2], 0.0)
        self.assertGreater(deltas["brow_furrow"][brow_l][0], 0.0)
        self.assertLess(deltas["brow_furrow"][brow_r][0], 0.0)
        corner = self._idx(verts, 0.06, 1.56)
        self.assertGreater(deltas["smile"][corner][0], 0.0)
        self.assertGreater(deltas["smile"][corner][2], 0.0)

    def test_max_y_filter_and_invalid_inputs(self):
        verts = self._grid()
        with self.assertRaises(ValueError):
            face.fit_face_blendshapes(verts, self.BOUNDS, max_y=-0.5)
        with self.assertRaises(ValueError):
            face.fit_face_blendshapes([], self.BOUNDS)
        bad = {"x_min": 0.1, "x_max": 0.1, "z_min": 1.50, "z_max": 1.76}
        with self.assertRaises(ValueError):
            face.fit_face_blendshapes(verts, bad)

    def test_normal_filter_skips_back_facing_vertices(self):
        verts = self._grid()
        back = [0.0, 1.0, 0.0]
        front = [0.0, -1.0, 0.0]
        normals = [front] * len(verts)
        lower = self._idx(verts, 0.0, 1.56)
        normals[lower] = back
        deltas = face.fit_face_blendshapes(verts, self.BOUNDS, normals=normals, max_ny=-0.15)
        self.assertNotIn(lower, deltas["viseme_A"])
        self.assertIn(self._idx(verts, 0.02, 1.56), deltas["viseme_A"])
        with self.assertRaises(ValueError):
            face.fit_face_blendshapes(verts, self.BOUNDS, normals=normals[:-1], max_ny=-0.15)


if __name__ == "__main__":
    unittest.main()
