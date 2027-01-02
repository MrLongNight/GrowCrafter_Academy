"""Pure helpers for whole-body front projection and palette calming (D3D-STYLE-01).

No Blender or numpy imports so the logic runs in plain Python and in unit tests.
The Blender side (cleanup_and_compare.py) builds the shader graph from these
constants and calls the palette functions on a pixel sample.
"""

from __future__ import annotations

# Front projection: full strength while the surface faces the camera
# (normal.y <= FULL_NY), faded out completely at grazing / side normals
# (normal.y >= ZERO_NY) and zero on the back. This suppresses the double
# projection where arms or clothing layers overlap in the 2D reference.
BODY_FULL_NY = -0.35
BODY_ZERO_NY = 0.05

# Back alignment: mix the back-facing baked colour slightly toward the
# dominant reference tone so back and front share one palette.
BACK_TONE_START_NY = 0.15
BACK_TONE_END_NY = 0.40
BACK_TONE_STRENGTH = 0.25

# Palette calming: k-means palette on a sample, soft blend toward it.
PALETTE_SIZE = 24
PALETTE_STRENGTH = 0.35
PALETTE_ITERATIONS = 8

# Side-facing test for the arm double-projection check.
SIDE_FACING_ABS_NY = 0.20
ARM_CELL_SIZE_M = 0.05


def clamp01(value: float) -> float:
    return 0.0 if value < 0.0 else (1.0 if value > 1.0 else float(value))


def smoothstep(edge0: float, edge1: float, x: float) -> float:
    """Hermite smoothstep between edge0 and edge1 (works for edge1 < edge0 too)."""
    if edge0 == edge1:
        return 0.0 if x < edge0 else 1.0
    t = clamp01((x - edge0) / (edge1 - edge0))
    return t * t * (3.0 - 2.0 * t)


def projection_weight(
    normal_y: float,
    full_ny: float = BODY_FULL_NY,
    zero_ny: float = BODY_ZERO_NY,
) -> float:
    """Front projection weight from the surface normal's Y component.

    1.0 on the front (normal_y <= full_ny), 0.0 at side/back (normal_y >= zero_ny).
    """
    if zero_ny <= full_ny:
        return 1.0 if normal_y <= full_ny else 0.0
    t = clamp01((zero_ny - normal_y) / (zero_ny - full_ny))
    return t * t * (3.0 - 2.0 * t)


def back_tone_weight(
    normal_y: float,
    start_ny: float = BACK_TONE_START_NY,
    end_ny: float = BACK_TONE_END_NY,
) -> float:
    """Weight for the back colour alignment (0 on the front, 1 on the back)."""
    return smoothstep(start_ny, end_ny, normal_y)


def side_facing_share(normals, limit: float = SIDE_FACING_ABS_NY) -> float:
    """Share of normals that face sideways (|normal.y| < limit) -> projection risk."""
    normals = list(normals)
    if not normals:
        return 0.0
    side = 0
    for ny in normals:
        if abs(float(ny)) < limit:
            side += 1
    return side / float(len(normals))


def arm_double_projection_risk(arm_points, torso_points, cell: float = ARM_CELL_SIZE_M) -> dict:
    """Share of arm points whose projected (x, z) cell is also occupied by torso points.

    A high share means the 2D reference overlaps arm and torso pixels in the
    same frontal cell, so projecting by angle alone must suppress grazing faces.
    """
    arm_points = [(float(p[0]), float(p[1])) for p in arm_points]
    torso_points = [(float(p[0]), float(p[1])) for p in torso_points]
    if not arm_points:
        return {"arm_points": 0, "torso_points": len(torso_points), "overlapping_arm_points": 0, "overlap_share": 0.0}
    inv = 1.0 / max(1e-6, float(cell))
    torso_cells = {(int(round(x * inv)), int(round(z * inv))) for x, z in torso_points}
    overlap = 0
    for x, z in arm_points:
        if (int(round(x * inv)), int(round(z * inv))) in torso_cells:
            overlap += 1
    return {
        "arm_points": len(arm_points),
        "torso_points": len(torso_points),
        "overlapping_arm_points": overlap,
        "overlap_share": round(overlap / float(len(arm_points)), 4),
    }


def mean_opaque_color(rgba_pixels, skip_skin: bool = True) -> list[float]:
    """Mean RGB (0..1) of opaque, non-skin pixels from RGBA tuples (0..255 or 0..1)."""
    acc = [0.0, 0.0, 0.0]
    count = 0
    for px in rgba_pixels:
        r, g, b = float(px[0]), float(px[1]), float(px[2])
        a = float(px[3]) if len(px) > 3 else 255.0
        if a > 255.0 or (a <= 1.0 and len(px) > 3 and a > 0.0):
            # Normalise 0..1 inputs to the 0..255 alpha range.
            a = a * 255.0 if a <= 1.0 else a
        if a < 128.0:
            continue
        if max(r, g, b) <= 1.0:
            r, g, b = r * 255.0, g * 255.0, b * 255.0
        if skip_skin and r > g > b and (r - b) > 35.0 and r > 90.0:
            continue
        acc[0] += r
        acc[1] += g
        acc[2] += b
        count += 1
    if count == 0:
        return [0.5, 0.5, 0.5]
    return [round((acc[0] / count) / 255.0, 4), round((acc[1] / count) / 255.0, 4), round((acc[2] / count) / 255.0, 4)]


def _luminance(rgb) -> float:
    return 0.2126 * rgb[0] + 0.7152 * rgb[1] + 0.0722 * rgb[2]


def _dist2(a, b) -> float:
    dr = a[0] - b[0]
    dg = a[1] - b[1]
    db = a[2] - b[2]
    return dr * dr + dg * dg + db * db


def quantize_palette(samples, palette_size: int = PALETTE_SIZE, iterations: int = PALETTE_ITERATIONS) -> list[list[float]]:
    """Deterministic k-means palette (RGB 0..1) initialised by luminance quantiles."""
    pts = [(float(p[0]), float(p[1]), float(p[2])) for p in samples]
    if not pts:
        return []
    k = max(1, min(int(palette_size), len(pts)))
    ordered = sorted(pts, key=_luminance)
    centers = [list(ordered[min(len(ordered) - 1, int((i + 0.5) * len(ordered) / k))]) for i in range(k)]
    for _ in range(max(1, int(iterations))):
        sums = [[0.0, 0.0, 0.0] for _ in range(k)]
        counts = [0] * k
        for p in pts:
            best = 0
            best_d = _dist2(p, centers[0])
            for ci in range(1, k):
                d = _dist2(p, centers[ci])
                if d < best_d:
                    best_d = d
                    best = ci
            sums[best][0] += p[0]
            sums[best][1] += p[1]
            sums[best][2] += p[2]
            counts[best] += 1
        moved = 0.0
        for ci in range(k):
            if counts[ci] == 0:
                continue
            new_c = [sums[ci][j] / counts[ci] for j in range(3)]
            moved += _dist2(centers[ci], new_c)
            centers[ci] = new_c
        if moved < 1e-10:
            break
    return [[round(c[0], 5), round(c[1], 5), round(c[2], 5)] for c in centers]


def nearest_palette_color(rgb, palette):
    if not palette:
        return [float(rgb[0]), float(rgb[1]), float(rgb[2])]
    best = palette[0]
    best_d = _dist2(rgb, best)
    for c in palette[1:]:
        d = _dist2(rgb, c)
        if d < best_d:
            best_d = d
            best = c
    return best


def calm_palette(samples, strength: float = PALETTE_STRENGTH, palette_size: int = PALETTE_SIZE):
    """Blend RGB samples toward their nearest palette colour.

    Returns (calmed_samples, palette, stats) where stats carries the mean
    absolute channel shift and the variance reduction.
    """
    pts = [(float(p[0]), float(p[1]), float(p[2])) for p in samples]
    if not pts:
        return [], [], {"samples": 0, "mean_shift": 0.0, "variance_before": 0.0, "variance_after": 0.0}
    s = clamp01(strength)
    palette = quantize_palette(pts, palette_size=palette_size)
    out = []
    shift = 0.0
    for p in pts:
        c = nearest_palette_color(p, palette)
        q = (p[0] + (c[0] - p[0]) * s, p[1] + (c[1] - p[1]) * s, p[2] + (c[2] - p[2]) * s)
        out.append([round(q[0], 5), round(q[1], 5), round(q[2], 5)])
        shift += (abs(c[0] - p[0]) + abs(c[1] - p[1]) + abs(c[2] - p[2])) / 3.0
    var_before = sum(_dist2(p, [sum(q[i] for q in pts) / len(pts) for i in range(3)]) for p in pts) / len(pts)
    var_after = sum(_dist2(p, [sum(q[i] for q in out) / len(out) for i in range(3)]) for p in out) / len(out)
    stats = {
        "samples": len(pts),
        "palette_colors": len(palette),
        "mean_shift": round(shift / len(pts), 5),
        "variance_before": round(var_before, 5),
        "variance_after": round(var_after, 5),
    }
    return out, palette, stats
