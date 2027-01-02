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


if __name__ == "__main__":
    unittest.main()
