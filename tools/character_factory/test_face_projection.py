#!/usr/bin/env python3
"""Unit tests for tools/character_factory/face_projection_geometry.py (F1)."""

from __future__ import annotations

import sys
import unittest
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import face_projection_geometry as geo  # noqa: E402


class TestAlphaBbox(unittest.TestCase):
    def test_finds_tight_foreground_box(self) -> None:
        w, h = 5, 4
        buf = bytearray(w * h * 4)
        for (x, y) in ((1, 1), (3, 1), (2, 2)):
            buf[(y * w + x) * 4 + 3] = 255
        buf[(0 * w + 4) * 4 + 3] = 10  # below default threshold 16
        self.assertEqual(geo.alpha_bbox_from_rgba(w, h, bytes(buf)), (1, 1, 4, 3))

    def test_rejects_empty_or_malformed_buffers(self) -> None:
        with self.assertRaises(ValueError):
            geo.alpha_bbox_from_rgba(2, 2, bytes(2 * 2 * 4))
        with self.assertRaises(ValueError):
            geo.alpha_bbox_from_rgba(2, 2, bytes(3))
        with self.assertRaises(ValueError):
            geo.alpha_bbox_from_rgba(0, 2, b"")


class TestFaceBounds(unittest.TestCase):
    def test_bounds_are_centered_scaled_and_enlarged(self) -> None:
        # Symmetric cluster around x=0, z=1.40..1.52 on a 1.68 m mesh.
        pts = [(-0.08, 1.40), (0.08, 1.40), (-0.08, 1.52), (0.08, 1.52)] + [(0.0, 1.46)] * 20
        bounds = geo.compute_face_bounds(pts, mesh_min_z=0.0, mesh_max_z=1.68)
        self.assertAlmostEqual(bounds["center_x"], 0.0, places=6)
        self.assertAlmostEqual(bounds["center_z"], 1.46, places=6)
        self.assertAlmostEqual(bounds["span_x"], bounds["span_z"] * geo.FACE_WIDTH_ASPECT, places=6)
        # raw_w=0.16 -> span_z_base=0.12*1.12=0.1344, aspect-limited width=0.09677 < 0.16*1.05
        self.assertAlmostEqual(bounds["span_x"], 0.1344 * geo.FACE_WIDTH_ASPECT * geo.FACE_ENLARGE, places=5)
        self.assertAlmostEqual(bounds["x_min"], -bounds["x_max"], places=6)

    def test_width_cap_uses_raw_width(self) -> None:
        # Very wide cluster: width cap raw_w * 1.05 must limit the span.
        pts = [(-0.20, 1.00), (0.20, 1.00), (-0.20, 1.60), (0.20, 1.60)] + [(0.0, 1.30)] * 20
        bounds = geo.compute_face_bounds(pts, mesh_min_z=0.0, mesh_max_z=1.68)
        self.assertAlmostEqual(bounds["span_x"], 0.40 * geo.FACE_WIDTH_MAX_RATIO * geo.FACE_ENLARGE, places=5)

    def test_fallback_for_too_few_points(self) -> None:
        bounds = geo.compute_face_bounds([(0.0, 1.4)], mesh_min_z=0.0, mesh_max_z=1.68)
        self.assertAlmostEqual(bounds["center_x"], 0.0, places=6)
        self.assertAlmostEqual(bounds["center_z"], 0.89 * 1.68, places=6)
        self.assertAlmostEqual(bounds["span_x"], geo.FACE_FALLBACK_WIDTH * geo.FACE_ENLARGE, places=6)

    def test_rejects_invalid_mesh_height(self) -> None:
        with self.assertRaises(ValueError):
            geo.compute_face_bounds([], mesh_min_z=1.0, mesh_max_z=1.0)


class TestProjection(unittest.TestCase):
    def setUp(self) -> None:
        self.bbox = (100.0, 50.0, 300.0, 850.0)  # 800 px tall foreground
        self.mesh = (0.0, 1.6)  # 800 / 1.6 = 500 px per meter
        self.bounds = {"x_min": -0.10, "x_max": 0.10, "z_min": 1.20, "z_max": 1.40}

    def test_ppm_and_centered_projection(self) -> None:
        self.assertEqual(geo.pixels_per_meter(self.bbox, mesh_min_z=0.0, mesh_max_z=1.6), 500.0)
        rect = geo.project_face_bounds_to_image(
            face_bounds=self.bounds,
            mesh_min_z=0.0,
            mesh_max_z=1.6,
            fg_bbox=self.bbox,
            image_size=(400, 1000),
        )
        # cx=200 -> x 200-50=150 .. 200+50=250; y_top=850-1.40*500=150; y_bottom=850-1.20*500=250
        self.assertEqual(rect, (150, 150, 250, 250))

    def test_higher_mesh_z_maps_to_smaller_image_y(self) -> None:
        low = dict(self.bounds, z_min=1.0, z_max=1.1)
        high = dict(self.bounds, z_min=1.2, z_max=1.3)
        r_low = geo.project_face_bounds_to_image(face_bounds=low, mesh_min_z=0.0, mesh_max_z=1.6, fg_bbox=self.bbox, image_size=(400, 1000))
        r_high = geo.project_face_bounds_to_image(face_bounds=high, mesh_min_z=0.0, mesh_max_z=1.6, fg_bbox=self.bbox, image_size=(400, 1000))
        self.assertLess(r_high[1], r_low[1])
        self.assertEqual(r_low[1] - r_high[1], 100)  # 0.2 m * 500 px/m

    def test_common_scale_matches_cutout_numbers(self) -> None:
        # c07 cutout: alpha bbox (223, 30, 800, 995), height 1.68 m -> 574.40 px/m
        bbox = (223, 30, 800, 995)
        ppm = geo.pixels_per_meter(bbox, mesh_min_z=0.0, mesh_max_z=1.68)
        self.assertAlmostEqual(ppm, 965 / 1.68, places=6)
        bounds = {"x_min": -0.09, "x_max": 0.09, "z_min": 1.38, "z_max": 1.60}
        rect = geo.project_face_bounds_to_image(face_bounds=bounds, mesh_min_z=0.0, mesh_max_z=1.68, fg_bbox=bbox, image_size=(1024, 1024))
        cx = 511.5
        self.assertAlmostEqual(rect[0], round(cx - 0.09 * ppm), delta=1)
        self.assertAlmostEqual(rect[2], round(cx + 0.09 * ppm), delta=1)
        self.assertAlmostEqual(rect[1], round(995 - 1.60 * ppm), delta=1)
        self.assertAlmostEqual(rect[3], round(995 - 1.38 * ppm), delta=1)

    def test_clamps_to_image_bounds(self) -> None:
        bounds = {"x_min": -0.5, "x_max": 0.5, "z_min": 1.50, "z_max": 1.70}
        rect = geo.project_face_bounds_to_image(
            face_bounds=bounds, mesh_min_z=1.4, mesh_max_z=1.6, fg_bbox=(0, 0, 100, 100), image_size=(80, 60)
        )
        self.assertEqual(rect[0], 0)
        self.assertEqual(rect[2], 80)
        self.assertEqual(rect[1], 0)
        self.assertEqual(rect[3], 50)

    def test_rejects_degenerate_inputs(self) -> None:
        with self.assertRaises(ValueError):
            geo.project_face_bounds_to_image(
                face_bounds=self.bounds, mesh_min_z=1.0, mesh_max_z=1.0, fg_bbox=self.bbox, image_size=(400, 1000)
            )
        with self.assertRaises(ValueError):
            geo.project_face_bounds_to_image(
                face_bounds=self.bounds, mesh_min_z=0.0, mesh_max_z=1.6, fg_bbox=(10, 10, 10, 50), image_size=(400, 1000)
            )
        with self.assertRaises(ValueError):
            geo.project_face_bounds_to_image(
                face_bounds={"x_min": 0.0, "x_max": 0.0, "z_min": 1.2, "z_max": 1.4},
                mesh_min_z=0.0, mesh_max_z=1.6, fg_bbox=self.bbox, image_size=(400, 1000),
            )


if __name__ == "__main__":
    unittest.main()
