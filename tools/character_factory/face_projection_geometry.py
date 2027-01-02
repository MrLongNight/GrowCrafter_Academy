#!/usr/bin/env python3
"""Shared-scale frontal face-projection geometry (CHARACTER_PIPELINE_REVIEW F1).

The face crop and the projected 3D face use ONE coordinate system and ONE scale:

    ppm = (by1 - by0) / (mesh_max_z - mesh_min_z)      # pixels per meter
    cx  = (bx0 + bx1) / 2                               # cutout foreground center
    x   = cx + mesh_x * ppm
    y   = by1 - (mesh_z - mesh_min_z) * ppm             # image y grows downward

No arm-span fractions, no rescaling between cutout and reference image.
Pure Python (no bpy, no PIL) so it can be unit-tested with plain python3.
"""
from __future__ import annotations

from typing import Sequence

# Frontal face band on the normalized mesh (fraction of standing height).
FACE_BAND_LO = 0.82
FACE_BAND_HI = 0.935
FACE_MAX_ABS_X = 0.14
FACE_MIN_FRONT_NY = -0.45
FACE_MIN_POINTS = 20

# Bounds construction from the front-facing vertex cluster.
FACE_WIDTH_ASPECT = 0.72
FACE_HEIGHT_PAD = 1.12
FACE_WIDTH_MAX_RATIO = 1.05
FACE_ENLARGE = 1.08
FACE_FALLBACK_WIDTH = 0.19
FACE_FALLBACK_CENTER_FRAC = 0.89


def alpha_bbox_from_rgba(
    width: int,
    height: int,
    rgba: bytes | bytearray | Sequence[int],
    *,
    alpha_threshold: int = 16,
) -> tuple[int, int, int, int]:
    """Return the tight (x0, y0, x1, y1) foreground box (exclusive end) of an RGBA buffer."""
    if width <= 0 or height <= 0:
        raise ValueError("width and height must be positive")
    if len(rgba) != width * height * 4:
        raise ValueError("rgba buffer length must be width * height * 4")
    x0, y0, x1, y1 = width, height, -1, -1
    for y in range(height):
        row = y * width * 4
        for x in range(width):
            if rgba[row + x * 4 + 3] > alpha_threshold:
                if x < x0:
                    x0 = x
                if x + 1 > x1:
                    x1 = x + 1
                if y < y0:
                    y0 = y
                if y + 1 > y1:
                    y1 = y + 1
    if x1 < 0 or y1 < 0:
        raise ValueError("no foreground pixels above alpha threshold")
    return (x0, y0, x1, y1)


def compute_face_bounds(
    front_points: Sequence[tuple[float, float]],
    *,
    mesh_min_z: float,
    mesh_max_z: float,
    aspect: float = FACE_WIDTH_ASPECT,
    enlarge: float = FACE_ENLARGE,
) -> dict[str, float]:
    """Compute the face rectangle in mesh meters from front-facing (x, z) points."""
    mesh_height = float(mesh_max_z) - float(mesh_min_z)
    if mesh_height <= 0.0:
        raise ValueError("mesh_max_z must be greater than mesh_min_z")
    if aspect <= 0.0:
        raise ValueError("aspect must be positive")
    if enlarge <= 0.0:
        raise ValueError("enlarge must be positive")

    if len(front_points) >= FACE_MIN_POINTS:
        xs = [float(p[0]) for p in front_points]
        zs = [float(p[1]) for p in front_points]
        raw_x_min, raw_x_max = min(xs), max(xs)
        raw_z_min, raw_z_max = min(zs), max(zs)
        raw_w = max(1e-4, raw_x_max - raw_x_min)
        raw_h = max(1e-4, raw_z_max - raw_z_min)
        center_x = 0.5 * (raw_x_min + raw_x_max)
        center_z = 0.5 * (raw_z_min + raw_z_max)
        span_z_base = raw_h * FACE_HEIGHT_PAD
        span_x_base = min(span_z_base * aspect, raw_w * FACE_WIDTH_MAX_RATIO)
    else:
        center_x = 0.0
        center_z = float(mesh_min_z) + FACE_FALLBACK_CENTER_FRAC * mesh_height
        span_x_base = FACE_FALLBACK_WIDTH

    span_x = span_x_base * enlarge
    span_z = span_x / aspect
    return {
        "x_min": center_x - 0.5 * span_x,
        "x_max": center_x + 0.5 * span_x,
        "z_min": center_z - 0.5 * span_z,
        "z_max": center_z + 0.5 * span_z,
        "span_x": span_x,
        "span_z": span_z,
        "center_x": center_x,
        "center_z": center_z,
    }


def pixels_per_meter(fg_bbox: Sequence[float], *, mesh_min_z: float, mesh_max_z: float) -> float:
    """Common scale: foreground height in pixels divided by mesh height in meters."""
    bx0, by0, bx1, by1 = (float(v) for v in fg_bbox)
    mesh_height = float(mesh_max_z) - float(mesh_min_z)
    if mesh_height <= 0.0:
        raise ValueError("mesh_max_z must be greater than mesh_min_z")
    if bx1 <= bx0 or by1 <= by0:
        raise ValueError("fg_bbox must have positive width and height")
    return (by1 - by0) / mesh_height


def project_face_bounds_to_image(
    *,
    face_bounds: dict[str, float],
    mesh_min_z: float,
    mesh_max_z: float,
    fg_bbox: Sequence[float],
    image_size: Sequence[int],
) -> tuple[int, int, int, int]:
    """Project mesh-space face bounds into image pixels with the common scale.

    Returns (x0, y_top, x1, y_bottom) with exclusive right/bottom edges, clamped to the image.
    """
    bx0, by0, bx1, by1 = (float(v) for v in fg_bbox)
    img_w, img_h = int(image_size[0]), int(image_size[1])
    if img_w < 2 or img_h < 2:
        raise ValueError("image_size must be at least 2x2 pixels")
    ppm = pixels_per_meter(fg_bbox, mesh_min_z=mesh_min_z, mesh_max_z=mesh_max_z)
    cx = 0.5 * (bx0 + bx1)

    x_left = cx + float(face_bounds["x_min"]) * ppm
    x_right = cx + float(face_bounds["x_max"]) * ppm
    y_top = by1 - (float(face_bounds["z_max"]) - float(mesh_min_z)) * ppm
    y_bottom = by1 - (float(face_bounds["z_min"]) - float(mesh_min_z)) * ppm
    if x_right <= x_left or y_bottom <= y_top:
        raise ValueError("face_bounds must have positive width and height")

    ix0 = int(round(max(0.0, min(float(img_w - 2), x_left))))
    ix1 = int(round(max(float(ix0 + 2), min(float(img_w), x_right))))
    iy0 = int(round(max(0.0, min(float(img_h - 2), y_top))))
    iy1 = int(round(max(float(iy0 + 2), min(float(img_h), y_bottom))))
    return (ix0, iy0, ix1, iy1)
