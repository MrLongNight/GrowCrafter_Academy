#!/usr/bin/env python3
"""Unit tests for tools/character_factory/face_projection_geometry.py (F1)."""

from __future__ import annotations

import math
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


def _synthetic_portrait(w: int = 160, h: int = 200, *, with_face: bool = True) -> bytes:
    """Frontal test face: skin oval, two dark eyes and a dark mouth on a blue-gray background."""
    buf = bytearray(w * h * 3)

    def put(x: int, y: int, rgb: tuple[int, int, int]) -> None:
        if 0 <= x < w and 0 <= y < h:
            i = (y * w + x) * 3
            buf[i], buf[i + 1], buf[i + 2] = rgb

    for y in range(h):
        for x in range(w):
            put(x, y, (70, 90, 140))
    if not with_face:
        return bytes(buf)
    cx, cy, rx, ry = 80, 96, 46, 66
    for y in range(h):
        for x in range(w):
            if ((x - cx) / rx) ** 2 + ((y - cy) / ry) ** 2 <= 1.0:
                put(x, y, (232, 190, 160))
    for y in range(cy - 78, cy - 42):
        for x in range(cx - 52, cx + 52):
            if ((x - cx) / 52.0) ** 2 + ((y - (cy - 10)) / 78.0) ** 2 <= 1.0:
                put(x, y, (48, 34, 26))
    for ex, ey in ((63, 88), (97, 88)):
        for y in range(ey - 5, ey + 6):
            for x in range(ex - 6, ex + 7):
                if ((x - ex) / 6.0) ** 2 + ((y - ey) / 4.0) ** 2 <= 1.0:
                    put(x, y, (28, 22, 20))
    for y in range(126, 131):
        for x in range(68, 93):
            put(x, y, (120, 52, 48))
    return bytes(buf)


class TestPortraitLandmarks(unittest.TestCase):
    def test_detects_eyes_and_mouth_on_frontal_portrait(self) -> None:
        w, h = 160, 200
        lm = geo.detect_portrait_landmarks(_synthetic_portrait(w, h), w, h)
        self.assertTrue(lm["valid"])
        self.assertAlmostEqual(lm["eye_left"][0], 63 / w, delta=0.02)
        self.assertAlmostEqual(lm["eye_left"][1], 88 / h, delta=0.02)
        self.assertAlmostEqual(lm["eye_right"][0], 97 / w, delta=0.02)
        self.assertAlmostEqual(lm["eye_right"][1], 88 / h, delta=0.02)
        self.assertAlmostEqual(lm["mouth"][0], 80 / w, delta=0.03)
        self.assertAlmostEqual(lm["mouth"][1], 128 / h, delta=0.03)

    def test_rejects_image_without_face(self) -> None:
        w, h = 96, 120
        lm = geo.detect_portrait_landmarks(_synthetic_portrait(w, h, with_face=False), w, h)
        self.assertFalse(lm["valid"])
        with self.assertRaises(ValueError):
            geo.detect_portrait_landmarks(b"", w, h)

    def test_crop_places_eyes_and_mouth_at_defined_fractions(self) -> None:
        w, h = 160, 200
        lm = geo.detect_portrait_landmarks(_synthetic_portrait(w, h), w, h)
        size = (1024, 1024)
        x0, y0, x1, y1 = geo.compute_portrait_face_crop(lm, size)
        self.assertGreater(x1, x0 + 2)
        self.assertGreater(y1, y0 + 2)
        cw, ch = x1 - x0, y1 - y0
        eye_x = 0.5 * (lm["eye_left"][0] + lm["eye_right"][0]) * size[0]
        eye_y = 0.5 * (lm["eye_left"][1] + lm["eye_right"][1]) * size[1]
        mouth_y = lm["mouth"][1] * size[1]
        self.assertAlmostEqual((eye_x - x0) / cw, 0.5, delta=0.03)
        self.assertAlmostEqual((eye_y - y0) / ch, geo.PORTRAIT_EYE_LINE_FRAC, delta=0.03)
        self.assertAlmostEqual((mouth_y - y0) / ch, geo.PORTRAIT_MOUTH_LINE_FRAC, delta=0.05)

    def test_portrait_min_size_and_invalid_landmarks(self) -> None:
        self.assertEqual(geo.validate_portrait_size((1024, 1024)), (1024, 1024))
        self.assertEqual(geo.validate_portrait_size((2048, 1024)), (2048, 1024))
        with self.assertRaises(ValueError):
            geo.validate_portrait_size((1024, 1023))
        with self.assertRaises(ValueError):
            geo.compute_portrait_face_crop({"valid": False}, (1024, 1024))
        pts = {"valid": True, "eye_left": [0.4, 0.4], "eye_right": [0.4, 0.4], "mouth": [0.4, 0.7]}
        with self.assertRaises(ValueError):
            geo.compute_portrait_face_crop(pts, (1024, 1024))


class TestHeadUvAndDecimateProtection(unittest.TestCase):
    def test_head_uv_chart_doubles_area(self) -> None:
        w0, h0 = geo.head_uv_chart_dims(0.25, 0.36, 1.0)
        self.assertAlmostEqual(w0, 0.25, places=6)
        self.assertAlmostEqual(h0, 0.36, places=6)
        w2, h2 = geo.head_uv_chart_dims(0.25, 0.36, 2.0)
        self.assertAlmostEqual(w2, 0.25 * math.sqrt(2.0), places=6)
        self.assertAlmostEqual(h2, 0.36 * math.sqrt(2.0), places=6)
        self.assertAlmostEqual((w2 * h2) / (w0 * h0), 2.0, places=6)
        self.assertEqual(geo.HEAD_UV_AREA_FACTOR, 2.0)

    def test_head_uv_rejects_bad_factor_or_base(self) -> None:
        for bad in (0.0, -1.0, 20.0):
            with self.assertRaises(ValueError):
                geo.head_uv_chart_dims(0.25, 0.36, bad)
        with self.assertRaises(ValueError):
            geo.head_uv_chart_dims(0.0, 0.36, 2.0)

    def test_split_head_protect_indices(self) -> None:
        zs = [0.0, 0.8, 1.343, 1.344, 1.68]
        body, head = geo.split_head_protect_indices(zs, 0.0, 1.68)
        self.assertEqual(body, [0, 1, 2])
        self.assertEqual(head, [3, 4])
        body2, head2 = geo.split_head_protect_indices(zs, 0.0, 1.68, 0.5)
        self.assertEqual(body2, [0, 1])
        self.assertEqual(head2, [2, 3, 4])
        with self.assertRaises(ValueError):
            geo.split_head_protect_indices(zs, 1.0, 1.0)
        for bad in (0.0, 1.0, -0.2):
            with self.assertRaises(ValueError):
                geo.split_head_protect_indices(zs, 0.0, 1.68, bad)


if __name__ == "__main__":
    unittest.main()
