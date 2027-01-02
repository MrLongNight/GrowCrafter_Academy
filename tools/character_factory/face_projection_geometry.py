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

import math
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


# ---------------------------------------------------------------------------
# D3D-FACE-02 (2a): optional frontal portrait `faceImage` aligned by eye/mouth points.
# The portrait is not tied to the body box: eyes and mouth place the face crop, which
# is then projected onto the mesh face bounds exactly like the cutout crop.
# ---------------------------------------------------------------------------
PORTRAIT_MIN_SIDE = 1024
PORTRAIT_EYE_LINE_FRAC = 0.44   # eye line inside the face crop (from crop top)
PORTRAIT_EYE_SPAN_FRAC = 0.46   # interocular distance / crop width
PORTRAIT_CROP_ASPECT = 1.35     # crop height / crop width
PORTRAIT_MOUTH_LINE_FRAC = 0.76  # expected mouth line inside the face crop (from top)


def validate_portrait_size(size: Sequence[int]) -> tuple[int, int]:
    """Reject portraits smaller than PORTRAIT_MIN_SIDE on either side."""
    w, h = int(size[0]), int(size[1])
    if w < PORTRAIT_MIN_SIDE or h < PORTRAIT_MIN_SIDE:
        raise ValueError(
            f"faceImage must be at least {PORTRAIT_MIN_SIDE}x{PORTRAIT_MIN_SIDE} px (got {w}x{h})."
        )
    return w, h


def _is_skin_pixel(r: int, g: int, b: int) -> bool:
    return r > 60 and g > 30 and b > 15 and r > g and r > b and (r - g) > 10 and (max(r, g, b) - min(r, g, b)) > 15


def detect_portrait_landmarks(
    rgb: bytes | bytearray | Sequence[int],
    width: int,
    height: int,
) -> dict[str, object]:
    """Detect eye and mouth centres on a small frontal RGB portrait (pure Python).

    Caller passes a downscaled RGB buffer (working size, e.g. <= 192 px) for speed.
    Landmarks are returned as normalized fractions (0..1) of the working image.
    """
    if width <= 0 or height <= 0:
        raise ValueError("width and height must be positive")
    if len(rgb) != width * height * 3:
        raise ValueError("rgb buffer length must be width * height * 3")

    # 1. Skin mask -> largest connected component -> face box.
    skin = bytearray(width * height)
    for i in range(width * height):
        skin[i] = 1 if _is_skin_pixel(rgb[i * 3], rgb[i * 3 + 1], rgb[i * 3 + 2]) else 0

    seen = bytearray(width * height)
    best: list[int] = []
    for start in range(width * height):
        if not skin[start] or seen[start]:
            continue
        seen[start] = 1
        stack = [start]
        comp: list[int] = []
        while stack:
            idx = stack.pop()
            comp.append(idx)
            x = idx % width
            y = idx // width
            if x > 0 and skin[idx - 1] and not seen[idx - 1]:
                seen[idx - 1] = 1
                stack.append(idx - 1)
            if x + 1 < width and skin[idx + 1] and not seen[idx + 1]:
                seen[idx + 1] = 1
                stack.append(idx + 1)
            if y > 0 and skin[idx - width] and not seen[idx - width]:
                seen[idx - width] = 1
                stack.append(idx - width)
            if y + 1 < height and skin[idx + width] and not seen[idx + width]:
                seen[idx + width] = 1
                stack.append(idx + width)
        if len(comp) > len(best):
            best = comp

    invalid: dict[str, object] = {"valid": False}
    if len(best) < max(64, int(0.01 * width * height)):
        return invalid
    xs = [idx % width for idx in best]
    ys = [idx // width for idx in best]
    sx0, sx1 = min(xs), max(xs) + 1
    sy0, sy1 = min(ys), max(ys) + 1
    fw = sx1 - sx0
    fh = min(sy1 - sy0, int(round(fw * 1.45)))
    if fw < 10 or fh < 12:
        return invalid
    cx = 0.5 * (sx0 + sx1)

    lum_mean = sum(
        0.299 * rgb[idx * 3] + 0.587 * rgb[idx * 3 + 1] + 0.114 * rgb[idx * 3 + 2] for idx in best
    ) / float(len(best))
    eye_thr = max(30.0, lum_mean * 0.62)
    mouth_thr = max(32.0, lum_mean * 0.74)

    # Per-row skin extents keep dark background next to the jaw/chin edges out of the features.
    row_lo = [width] * height
    row_hi = [-1] * height
    for idx in best:
        y = idx // width
        x = idx % width
        if x < row_lo[y]:
            row_lo[y] = x
        if x > row_hi[y]:
            row_hi[y] = x
    margin = max(1, int(round(fw * 0.05)))

    def _dark_centroid(
        y0: int, y1: int, x0: int, x1: int, thr: float
    ) -> tuple[float, float, int] | None:
        sx = sy = weight = 0.0
        count = 0
        for y in range(max(0, y0), min(height, y1)):
            row = y * width
            for x in range(max(0, x0), min(width, x1)):
                if x - row_lo[y] < margin or row_hi[y] - x < margin:
                    continue
                idx = row + x
                lum = 0.299 * rgb[idx * 3] + 0.587 * rgb[idx * 3 + 1] + 0.114 * rgb[idx * 3 + 2]
                if lum < thr:
                    wgt = thr - lum
                    sx += x * wgt
                    sy += y * wgt
                    weight += wgt
                    count += 1
        if count == 0 or weight <= 0.0:
            return None
        return (sx / weight, sy / weight, count)

    # 2. Eyes: dark blobs in the left and right half of the upper face band.
    band_y0 = sy0 + int(round(fh * 0.30))
    band_y1 = sy0 + int(round(fh * 0.56))
    min_eye_px = max(3, int(round(fw * fh * 0.0006)))
    left = _dark_centroid(band_y0, band_y1, int(cx - 0.36 * fw), int(cx - 0.04 * fw), eye_thr)
    right = _dark_centroid(band_y0, band_y1, int(cx + 0.04 * fw), int(cx + 0.36 * fw), eye_thr)
    if left is None or right is None or left[2] < min_eye_px or right[2] < min_eye_px:
        return invalid
    eye_sep = right[0] - left[0]
    if not (0.12 * fw <= eye_sep <= 0.62 * fw):
        return invalid
    eye_y = 0.5 * (left[1] + right[1])

    # 3. Mouth: dark blob below the eye line, centred between the eyes.
    m_y0 = int(round(eye_y + 0.16 * fh))
    m_y1 = sy0 + int(round(fh * 0.98))
    mouth = _dark_centroid(m_y0, m_y1, int(cx - 0.28 * fw), int(cx + 0.28 * fw), mouth_thr)
    if mouth is None or mouth[2] < max(2, int(round(fw * fh * 0.0002))):
        return invalid
    if mouth[1] <= eye_y:
        return invalid

    return {
        "valid": True,
        "eye_left": [left[0] / width, left[1] / height],
        "eye_right": [right[0] / width, right[1] / height],
        "mouth": [mouth[0] / width, mouth[1] / height],
        "face_box": [sx0 / width, sy0 / height, sx1 / width, (sy0 + fh) / height],
    }


def compute_portrait_face_crop(
    landmarks: dict[str, object],
    image_size: Sequence[int],
) -> tuple[int, int, int, int]:
    """Turn normalized eye/mouth landmarks into a face crop rect on the portrait."""
    if not landmarks.get("valid"):
        raise ValueError("landmarks are not valid")
    img_w, img_h = int(image_size[0]), int(image_size[1])
    if img_w < 2 or img_h < 2:
        raise ValueError("image_size must be at least 2x2 pixels")

    def _pt(key: str) -> tuple[float, float]:
        raw = landmarks[key]
        return (float(raw[0]) * img_w, float(raw[1]) * img_h)

    lx, ly = _pt("eye_left")
    rx, ry = _pt("eye_right")
    mx, my = _pt("mouth")
    inter = abs(rx - lx)
    if inter <= 0.0:
        raise ValueError("eye landmarks must have a positive distance")
    eye_x = 0.5 * (lx + rx)
    eye_y = 0.5 * (ly + ry)
    crop_w = inter / PORTRAIT_EYE_SPAN_FRAC
    crop_h = crop_w * PORTRAIT_CROP_ASPECT
    mouth_dy = my - eye_y
    if mouth_dy > 0.0:
        h_from_mouth = mouth_dy / (PORTRAIT_MOUTH_LINE_FRAC - PORTRAIT_EYE_LINE_FRAC)
        crop_h = max(0.75 * crop_w * PORTRAIT_CROP_ASPECT, min(1.35 * crop_w * PORTRAIT_CROP_ASPECT, h_from_mouth))
    x0 = eye_x - 0.5 * crop_w
    y0 = eye_y - PORTRAIT_EYE_LINE_FRAC * crop_h
    x1 = x0 + crop_w
    y1 = y0 + crop_h
    ix0 = max(0, min(img_w - 2, int(round(x0))))
    iy0 = max(0, min(img_h - 2, int(round(y0))))
    ix1 = max(ix0 + 2, min(img_w, int(round(x1))))
    iy1 = max(iy0 + 2, min(img_h, int(round(y1))))
    return (ix0, iy0, ix1, iy1)


# ---------------------------------------------------------------------------
# D3D-FACE-03 (2a): larger head UV chart (2x area) and head protection while decimating.
# ---------------------------------------------------------------------------
HEAD_UV_AREA_FACTOR = 2.0
HEAD_UV_CHART_W = 0.25
HEAD_UV_CHART_H = 0.36
HEAD_UV_MIN_FACTOR = 0.25
HEAD_UV_MAX_FACTOR = 8.0
HEAD_PROTECT_FRAC = 0.80


def head_uv_chart_dims(
    base_w: float = HEAD_UV_CHART_W,
    base_h: float = HEAD_UV_CHART_H,
    area_factor: float = HEAD_UV_AREA_FACTOR,
) -> tuple[float, float]:
    """Scale the planar head UV chart so its area grows by `area_factor` (linear x sqrt)."""
    if base_w <= 0.0 or base_h <= 0.0:
        raise ValueError("base chart size must be positive")
    factor = float(area_factor)
    if not (HEAD_UV_MIN_FACTOR <= factor <= HEAD_UV_MAX_FACTOR):
        raise ValueError(f"head UV area factor must be in {HEAD_UV_MIN_FACTOR}..{HEAD_UV_MAX_FACTOR}")
    k = math.sqrt(factor)
    return (base_w * k, base_h * k)


def split_head_protect_indices(
    z_values: Sequence[float],
    min_z: float,
    max_z: float,
    protect_frac: float = HEAD_PROTECT_FRAC,
) -> tuple[list[int], list[int]]:
    """Split vertex indices into (body, head) so decimation leaves the head untouched."""
    height = float(max_z) - float(min_z)
    if height <= 0.0:
        raise ValueError("max_z must be greater than min_z")
    frac = float(protect_frac)
    if not (0.0 < frac < 1.0):
        raise ValueError("protect_frac must be in (0, 1)")
    limit = float(min_z) + frac * height
    body: list[int] = []
    head: list[int] = []
    for idx, z in enumerate(z_values):
        if float(z) >= limit:
            head.append(idx)
        else:
            body.append(idx)
    return body, head
