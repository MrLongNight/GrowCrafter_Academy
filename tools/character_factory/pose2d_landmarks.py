#!/usr/bin/env python3
"""2D pose measurement on an A-pose cutout (silhouette) for the image-to-3D rig.

Pure Python (no bpy, no numpy, no PIL at import time) so it can be unit-tested
with plain python3. The cutout RGBA buffer is reduced to foreground runs per
row; shoulders, hips, hands, crotch, ankles and widths are measured from the
silhouette profile instead of fixed fractions of the standing height.
"""
from __future__ import annotations

from dataclasses import dataclass
from typing import Mapping, Sequence


@dataclass(frozen=True)
class Silhouette:
    width: int
    height: int
    x0: int
    y0: int
    x1: int
    y1: int
    rows: tuple[tuple[tuple[int, int], ...], ...]  # foreground runs for y0..y1


def silhouette_from_rgba(
    width: int,
    height: int,
    rgba: bytes | bytearray | Sequence[int],
    *,
    alpha_threshold: int = 32,
    max_gap: int = 3,
) -> Silhouette:
    """Reduce an RGBA buffer to foreground runs per row (gaps <= max_gap are bridged)."""
    if width <= 0 or height <= 0:
        raise ValueError("width and height must be positive")
    if len(rgba) != width * height * 4:
        raise ValueError("rgba buffer length must be width * height * 4")
    rows: list[tuple[tuple[int, int], ...]] = []
    for y in range(height):
        base = y * width * 4 + 3
        runs: list[tuple[int, int]] = []
        start = None
        prev = None
        for x in range(width):
            if rgba[base + x * 4] >= alpha_threshold:
                if start is None:
                    start = prev = x
                elif x > prev + max_gap:
                    runs.append((start, prev))
                    start = prev = x
                else:
                    prev = x
        if start is not None:
            runs.append((start, prev))
        rows.append(tuple(runs))
    filled = [y for y, runs in enumerate(rows) if runs]
    if not filled:
        raise ValueError("cutout has no foreground pixels")
    y0, y1 = filled[0], filled[-1]
    x0 = min(runs[0][0] for runs in rows[y0 : y1 + 1] if runs)
    x1 = max(runs[-1][1] for runs in rows[y0 : y1 + 1] if runs)
    return Silhouette(
        width=width,
        height=height,
        x0=x0,
        y0=y0,
        x1=x1,
        y1=y1,
        rows=tuple(rows[y0 : y1 + 1]),
    )


def _extent(runs: Sequence[tuple[int, int]]) -> int:
    if not runs:
        return 0
    return runs[-1][1] - runs[0][0] + 1


def measure_pose2d(sil: Silhouette) -> dict[str, float]:
    """Measure shoulder, hip, crotch, hand and ankle fractions from the silhouette.

    Vertical values are fractions of the foreground height measured from the top
    (0 = head top, 1 = feet). Horizontal half widths are fractions of the height.
    """
    total_h = sil.y1 - sil.y0 + 1
    if total_h < 48:
        raise ValueError("silhouette too small for 2D pose measurement")
    rows = sil.rows
    cx = 0.5 * (sil.x0 + sil.x1)

    def at(frac: float) -> int:
        return max(0, min(total_h - 1, int(round(frac * total_h))))

    def band(lo: float, hi: float) -> range:
        return range(at(lo), min(total_h - 1, at(hi)) + 1)

    def central_width(i: int) -> int:
        for left, right in rows[i]:
            if left <= cx <= right:
                return right - left + 1
        return 0

    # Head / hair band, then the first row where the silhouette clearly widens into shoulders.
    head_extent = 0
    for i in band(0.05, 0.17):
        head_extent = max(head_extent, _extent(rows[i]))
    if head_extent <= 0:
        head_extent = max((_extent(rows[i]) for i in range(max(1, total_h // 4))), default=0)
    if head_extent <= 0:
        raise ValueError("no head silhouette found")

    shoulder_i = None
    for i in band(0.10, 0.35):
        if _extent(rows[i]) >= 1.55 * head_extent:
            shoulder_i = i
            break
    if shoulder_i is None:
        shoulder_i = at(0.22)
    shoulder_extent = max(
        _extent(rows[i]) for i in range(shoulder_i, min(total_h, shoulder_i + max(1, at(0.012))) + 1)
    )
    shoulder_frac = shoulder_i / total_h

    # Neck: narrowest row between the hair/head band and the shoulder line.
    neck_candidates = [
        i for i in range(at(0.08), max(at(0.08) + 1, shoulder_i)) if _extent(rows[i]) >= 0.35 * head_extent
    ]
    if neck_candidates:
        neck_i = min(neck_candidates, key=lambda i: (_extent(rows[i]), -i))
    else:
        neck_i = at(0.5 * (0.08 + shoulder_frac))
    neck_frac = min(neck_i / total_h, shoulder_frac - 0.01)

    # Crotch: first row where no run covers the centre and left/right legs appear.
    crotch_i = None
    for i in range(max(shoulder_i + at(0.05), at(0.42)), at(0.82) + 1):
        runs = rows[i]
        if not runs or any(left <= cx <= right for left, right in runs):
            continue
        has_left = any(right < cx for left, right in runs)
        has_right = any(left > cx for left, right in runs)
        if has_left and has_right:
            crotch_i = i
            break
    if crotch_i is None:
        crotch_i = at(0.55)
    crotch_frac = crotch_i / total_h
    hip_frac = max(shoulder_frac + 0.08, crotch_frac - 0.025)

    # Torso / hip half width from the widest central run above the crotch.
    torso_widths = [
        central_width(i)
        for i in range(max(shoulder_i, crotch_i - at(0.18)), max(shoulder_i + 1, crotch_i - at(0.02) + 1))
        if rows[i]
    ]
    torso_max = max(torso_widths, default=0)
    if torso_max <= 0:
        torso_max = max(1, sil.x1 - sil.x0 + 1)
    hip_half_px = 0.5 * torso_max

    # Leg centres just below the crotch give the hip joint offset.
    hip_joint_half_px = None
    leg_row = min(total_h - 1, crotch_i + max(1, at(0.03)))
    legs = [run for run in rows[leg_row] if not (run[0] <= cx <= run[1])]
    if len(legs) >= 2:
        left_center = 0.5 * (legs[0][0] + legs[0][1])
        right_center = 0.5 * (legs[-1][0] + legs[-1][1])
        hip_joint_half_px = 0.5 * (abs(cx - left_center) + abs(right_center - cx))
    if hip_joint_half_px is None or hip_joint_half_px <= 0:
        hip_joint_half_px = 0.55 * hip_half_px

    # Arms: side runs beside the torso; the last row with both arms marks the hands.
    side_limit = min(total_h - 1, crotch_i - max(1, at(0.01)), at(0.80))
    last_side_i = None
    for i in range(min(total_h - 1, shoulder_i + max(1, at(0.02))), side_limit + 1):
        side_runs = [run for run in rows[i] if run[1] < cx or run[0] > cx]
        if len(side_runs) >= 2:
            last_side_i = i
    if last_side_i is None:
        hand_frac = 0.50
        hand_half_px = 0.45 * (sil.x1 - sil.x0 + 1)
    else:
        hand_frac = max(shoulder_frac + 0.10, last_side_i / total_h - 0.01)
        left_centers: list[float] = []
        right_centers: list[float] = []
        for i in range(max(shoulder_i, last_side_i - at(0.04)), last_side_i + 1):
            side_runs = [run for run in rows[i] if run[1] < cx - 1 or run[0] > cx + 1]
            if not side_runs:
                continue
            left_most = min(side_runs, key=lambda run: run[0])
            right_most = max(side_runs, key=lambda run: run[1])
            left_centers.append(0.5 * (left_most[0] + left_most[1]))
            right_centers.append(0.5 * (right_most[0] + right_most[1]))
        if left_centers:
            hand_half_px = 0.5 * (abs(cx - min(left_centers)) + abs(max(right_centers) - cx))
        else:
            hand_half_px = 0.45 * (sil.x1 - sil.x0 + 1)

    # Ankle: narrowest combined leg width below the knee band.
    leg_candidates: list[tuple[int, int]] = []
    for i in range(crotch_i + at(0.15), min(total_h - 1, at(0.97)) + 1):
        runs = rows[i]
        if len(runs) >= 2:
            leg_candidates.append((sum(right - left + 1 for left, right in runs), i))
    if leg_candidates:
        ankle_i = min(leg_candidates, key=lambda item: (item[0], -item[1]))[1]
    else:
        ankle_i = at(0.93)
    ankle_frac = max(hip_frac + 0.15, ankle_i / total_h)
    ankle_half_px = None
    ankle_runs = [run for run in rows[ankle_i] if not (run[0] <= cx <= run[1])]
    if len(ankle_runs) >= 2:
        left_center = 0.5 * (ankle_runs[0][0] + ankle_runs[0][1])
        right_center = 0.5 * (ankle_runs[-1][0] + ankle_runs[-1][1])
        ankle_half_px = 0.5 * (abs(cx - left_center) + abs(right_center - cx))
    if ankle_half_px is None or ankle_half_px <= 0:
        ankle_half_px = hip_joint_half_px * 1.1
    knee_frac = 0.5 * (hip_frac + ankle_frac)

    return {
        "head_top": 0.0,
        "neck": neck_frac,
        "shoulder": shoulder_frac,
        "shoulder_half": shoulder_extent * 0.5 / total_h,
        "hand": hand_frac,
        "hand_half": hand_half_px / total_h,
        "crotch": crotch_frac,
        "hip": hip_frac,
        "hip_half": hip_half_px / total_h,
        "hip_joint_half": hip_joint_half_px / total_h,
        "knee": knee_frac,
        "ankle": ankle_frac,
        "ankle_half": ankle_half_px / total_h,
        "aspect": (sil.x1 - sil.x0 + 1) / total_h,
        "height_px": float(total_h),
    }


def _load_cutout_rgba_via_python(path: str) -> tuple[int, int, bytes]:
    """Fallback for runtimes without Pillow (Blender): decode the PNG via system python3."""
    import subprocess

    script = (
        "import sys\n"
        "from PIL import Image\n"
        "im = Image.open(sys.argv[1]).convert('RGBA')\n"
        "w, h = im.size\n"
        "sys.stdout.buffer.write(w.to_bytes(4, 'little') + h.to_bytes(4, 'little') + im.tobytes())\n"
    )
    proc = subprocess.run(["python3", "-c", script, str(path)], capture_output=True, check=False)
    if proc.returncode != 0 or len(proc.stdout) < 8:
        detail = proc.stderr.decode("utf-8", "replace").strip()[:200]
        raise RuntimeError(f"cannot read cutout {path}: {detail}")
    width = int.from_bytes(proc.stdout[:4], "little")
    height = int.from_bytes(proc.stdout[4:8], "little")
    return width, height, proc.stdout[8:]


def load_cutout_rgba(path: str) -> tuple[int, int, bytes]:
    """Load a cutout PNG as (width, height, rgba bytes) using Pillow (system python fallback)."""
    try:
        from PIL import Image
    except ImportError:
        return _load_cutout_rgba_via_python(path)

    with Image.open(path) as image:
        converted = image.convert("RGBA")
        return converted.size[0], converted.size[1], converted.tobytes()


def measure_cutout_pose(path: str) -> dict[str, float]:
    """Measure the 2D pose on a cutout image file."""
    width, height, rgba = load_cutout_rgba(path)
    return measure_pose2d(silhouette_from_rgba(width, height, rgba))


def build_rig_landmarks(pose: Mapping[str, float], target_height: float) -> dict[str, object]:
    """Convert measured pose fractions into world-space landmarks for the 22-bone rig."""
    height = float(target_height)
    if height <= 0.0:
        raise ValueError("target_height must be positive")
    scale = height / 1.988

    def z_at(frac: float) -> float:
        return height * (1.0 - float(frac))

    head_top_z = z_at(pose.get("head_top", 0.0))
    neck_z = z_at(pose["neck"])
    shoulder_z = z_at(pose["shoulder"])
    hips_z = z_at(pose["hip"])
    hand_z = z_at(pose["hand"])
    ankle_z = z_at(pose["ankle"])
    knee_z = z_at(pose["knee"])
    shoulder_x = float(pose["shoulder_half"]) * height * 0.90
    hand_x = float(pose["hand_half"]) * height
    hip_x = float(pose["hip_joint_half"]) * height
    ankle_x = float(pose["ankle_half"]) * height
    spine_span = neck_z - hips_z
    torso_y = 0.02 * scale
    arm_y = 0.03 * scale
    toe_y = -0.15 * scale
    toe_z = 0.03 * scale

    def lerp(a: float, b: float, t: float) -> float:
        return a + (b - a) * t

    landmarks: dict[str, object] = {
        "scale": scale,
        "height": height,
        "hips": (0.0, torso_y, hips_z),
        "spine1": (0.0, torso_y, hips_z + 0.226 * spine_span),
        "spine2": (0.0, torso_y, hips_z + 0.452 * spine_span),
        "spine3": (0.0, torso_y, hips_z + 0.694 * spine_span),
        "neck": (0.0, torso_y, neck_z),
        "head": (0.0, torso_y, lerp(neck_z, head_top_z, 0.45)),
        "head_top": (0.0, torso_y, head_top_z),
        "clav_L": (0.33 * shoulder_x, torso_y, shoulder_z + 0.02 * scale),
        "clav_R": (-0.33 * shoulder_x, torso_y, shoulder_z + 0.02 * scale),
    }
    for side, sign in (("L", 1.0), ("R", -1.0)):
        sh = (sign * shoulder_x, arm_y, shoulder_z)
        hd = (sign * hand_x, arm_y, hand_z)
        el = tuple(lerp(sh[axis], hd[axis], 0.42) for axis in range(3))
        wr = tuple(lerp(sh[axis], hd[axis], 0.80) for axis in range(3))
        th = (sign * hip_x, 0.0, hips_z)
        ak = (sign * ankle_x, 0.0, ankle_z)
        kn = (0.5 * (th[0] + ak[0]), 0.0, knee_z)
        landmarks[f"sh_{side}"] = sh
        landmarks[f"el_{side}"] = el
        landmarks[f"wr_{side}"] = wr
        landmarks[f"hd_{side}"] = hd
        landmarks[f"th_{side}"] = th
        landmarks[f"kn_{side}"] = kn
        landmarks[f"ak_{side}"] = ak
        landmarks[f"to_{side}"] = (ak[0], toe_y, toe_z)
    return landmarks


def weight_regions(lm: Mapping[str, object]) -> dict[str, object]:
    """Derive weight-mask thresholds from the measured rig landmarks (world meters)."""
    height = float(lm["height"])
    scale = float(lm["scale"])
    sh_x = abs(float(lm["sh_L"][0]))  # type: ignore[index]
    sh_z = float(lm["sh_L"][2])  # type: ignore[index]
    neck_z = float(lm["neck"][2])  # type: ignore[index]
    hip_z = float(lm["hips"][2])  # type: ignore[index]
    hand_z = float(lm["hd_L"][2])  # type: ignore[index]
    head_top_z = float(lm["head_top"][2])  # type: ignore[index]
    ankle_z = float(lm["ak_L"][2])  # type: ignore[index]
    return {
        "arm_x": 1.28 * sh_x,
        "arm_z": (hand_z - 0.10 * height, sh_z + 0.03 * height),
        "shoulder_blend_x": (0.86 * sh_x, 1.46 * sh_x),
        "shoulder_blend_z": (sh_z - 0.08 * height, sh_z + 0.035 * height),
        "head_z": neck_z,
        "solid_head_z": neck_z + 0.45 * (head_top_z - neck_z),
        "leg_z": hip_z - 0.03 * height,
        "foot_z": 0.65 * ankle_z,
        "torso_x": 1.24 * sh_x,
        "strict_arm_x": 1.36 * sh_x,
        "strict_arm_z": (hand_z - 0.02 * height, sh_z - 0.04 * height),
        "strict_torso_x": 1.20 * sh_x,
        "strict_torso_z": sh_z - 0.04 * height,
        "scale": scale,
    }


# Rigid accessories: boxes are fractions of standing height (z from feet, |x|, y with front = -y).
RIGID_ACCESSORIES: dict[str, dict[str, object]] = {
    "c02": {
        "part": "tasche",
        "bone": "DEF-hips",
        "z": (0.44, 0.70),
        "abs_x": (0.12, 0.30),
        "y": (-0.20, 0.22),
    },
    "c06": {
        "part": "brille",
        "bone": "DEF-head",
        "z": (0.85, 0.95),
        "abs_x": (0.0, 0.075),
        "y": (-0.14, -0.015),
    },
}


def rigid_accessory_spec(character_id: str) -> dict[str, object] | None:
    prefix = (character_id or "").strip().lower().split("_")[0]
    return RIGID_ACCESSORIES.get(prefix)


def rigid_accessory_binding(
    character_id: str, vertices: Sequence[Sequence[float]], height: float
) -> tuple[str | None, list[int], str]:
    """Return (bone, vertex indices, part) for a rigid accessory mask, or (None, [], "")."""
    spec = rigid_accessory_spec(character_id)
    if spec is None or height <= 0.0:
        return None, [], ""
    z_lo, z_hi = spec["z"]  # type: ignore[misc]
    x_lo, x_hi = spec["abs_x"]  # type: ignore[misc]
    y_lo, y_hi = spec["y"]  # type: ignore[misc]
    indices: list[int] = []
    for idx, vertex in enumerate(vertices):
        x, y, z = float(vertex[0]), float(vertex[1]), float(vertex[2])
        zn = z / height
        abs_xn = abs(x) / height
        yn = y / height
        if z_lo <= zn <= z_hi and x_lo <= abs_xn <= x_hi and y_lo <= yn <= y_hi:
            indices.append(idx)
    return str(spec["bone"]), indices, str(spec["part"])
