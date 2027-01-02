#!/usr/bin/env python3
"""Build GrowCrafter Academy's 100 % CC0 procedural 3D timelapse Hero Cannabis GLB (D-085).

No CGTrader / no sativa_plant_mods.blend. Everything is produced here:
- Own procedural Blender geometry (Python lists -> mesh, Blender 4.2.21 LTS, Cycles CPU).
- Own comic texture atlas (1024 px, painted in numpy) + own 512 px symptom mask.
- Optional inventory of the CC0 reference `hemp_bs.blend` (BlendSwap #84220, CC0 1.0)
  is recorded in the report (posture tiers, 83-bone wind reference); no geometry or
  texture from the reference file is copied into the GLB.
- 16-bone timelapse rig (`Root`, `Stem_0..3`, `Branch_1..4`, `SeedlingBone`,
  `BudSocket_1..6`) with the runtime contract: 3 morph targets (`droop`, `taco_curl`,
  `bud_swell`), vertex color `Col` (R=height_norm, G=wind_flex, B=zone_id) and the
  three baked clips `grow_cycle`, `circadian_breath`, `wind_sway`.

Usage:
  blender --background --python-exit-code 1 --python tools/plant_factory/build_hero_plant.py -- \
    --output-dir game_assets/runtime/plants \
    [--hemp-blend /path/to/hemp_bs.blend] [--preview build/hero_cannabis_preview.png]
"""
from __future__ import annotations

import argparse
import json
import math
import os
import subprocess
import sys
from pathlib import Path

import bpy
import numpy as np
from mathutils import Euler, Vector

ATLAS_SIZE = 1024
MASK_SIZE = 512

# Atlas regions (u0, v0, u1, v1) in bottom-up image coordinates.
REGION_LEAF = (0.02, 0.34, 0.62, 0.98)
REGION_STEM = (0.02, 0.02, 0.10, 0.30)
REGION_SEED = (0.12, 0.02, 0.30, 0.30)
REGION_BUD = (0.64, 0.02, 0.98, 0.98)


def parse_args() -> argparse.Namespace:
    argv = sys.argv
    args = argv[argv.index("--") + 1 :] if "--" in argv else []
    p = argparse.ArgumentParser(description="Build 100% CC0 procedural Hero Cannabis GLB.")
    p.add_argument("--output-dir", required=True, help="Output directory for GLB, mask, report.")
    p.add_argument("--hemp-blend", default="", help="Optional path to hemp_bs.blend (CC0) for inventory/provenance only.")
    p.add_argument("--preview", default="", help="Optional 3-stage preview PNG output path.")
    p.add_argument("--atlas-size", type=int, default=ATLAS_SIZE)
    p.add_argument("--mask-size", type=int, default=MASK_SIZE)
    p.add_argument("--seed", type=int, default=4)
    return p.parse_args(args)


# --------------------------------------------------------------------------------------
# Texture atlas (own comic painting, raw sRGB values)
# --------------------------------------------------------------------------------------

def paint_atlas(size: int, seed: int = 4) -> np.ndarray:
    """Return (size, size, 3) float32 sRGB comic atlas (row 0 = bottom = v 0)."""
    u = (np.arange(size, dtype=np.float32) + 0.5) / size
    v = (np.arange(size, dtype=np.float32) + 0.5) / size
    U, V = np.meshgrid(u, v)
    rng = np.random.default_rng(seed)
    img = np.zeros((size, size, 3), dtype=np.float32)
    img[:] = (0.09, 0.22, 0.11)

    # --- Leaf field: 5 finger strips centered at u = 0.065 + 0.11*k ---------------
    leaf_m = (U >= REGION_LEAF[0]) & (U <= REGION_LEAF[2]) & (V >= REGION_LEAF[1]) & (V <= REGION_LEAF[3])
    strip = (U - 0.065) / 0.11
    k = np.floor(strip + 0.5)
    d = (strip - k) * 0.11  # signed distance from strip center in u units
    d_abs = np.abs(d)
    vv = np.clip((V - 0.34) / 0.64, 0.0, 1.0)
    c_base = np.array([0.13, 0.37, 0.17], dtype=np.float32)
    c_mid = np.array([0.30, 0.63, 0.25], dtype=np.float32)
    c_tip = np.array([0.56, 0.78, 0.28], dtype=np.float32)
    leaf = c_base[None, None, :] * (1.0 - vv[..., None]) + c_tip[None, None, :] * vv[..., None]
    bump = np.exp(-((vv - 0.45) / 0.28) ** 2)
    leaf = leaf * (1.0 - 0.38 * bump[..., None]) + c_mid[None, None, :] * 0.38 * bump[..., None]
    mid = np.exp(-(d_abs / 0.0065) ** 2)
    leaf = leaf * (1.0 - 0.58 * mid[..., None]) + np.array([0.52, 0.73, 0.33], dtype=np.float32)[None, None, :] * 0.58 * mid[..., None]
    vein = np.exp(-(((vv * 4.0 + 1.0 + k * 0.25) % 1.0 - 0.5) / 0.075) ** 2) * (d_abs < 0.041)
    leaf = leaf * (1.0 - 0.30 * vein[..., None]) + np.array([0.43, 0.67, 0.29], dtype=np.float32)[None, None, :] * 0.30 * vein[..., None]
    edge = np.clip((d_abs - 0.031) / 0.017, 0.0, 1.0)
    leaf = leaf * (1.0 - 0.42 * edge[..., None]) + np.array([0.07, 0.20, 0.09], dtype=np.float32)[None, None, :] * 0.42 * edge[..., None]
    serr = 0.5 + 0.5 * np.sin(vv * 92.0 + k * 1.7)
    leaf = leaf * (0.94 + 0.06 * serr[..., None])
    band = 0.5 + 0.5 * np.sin(vv * 21.0 + k * 1.3)
    leaf = leaf * (0.93 + 0.07 * band[..., None])
    in_strip = d_abs <= 0.052
    use_leaf = leaf_m & in_strip
    img[use_leaf] = leaf[use_leaf]

    # --- Stem strip: light center, dark edges, node rings --------------------------
    stem_m = (U >= REGION_STEM[0]) & (U <= REGION_STEM[2]) & (V >= REGION_STEM[1]) & (V <= REGION_STEM[3])
    tc = np.clip(1.0 - np.abs((U - 0.06) / 0.04), 0.0, 1.0)
    stem_col = (
        np.array([0.12, 0.19, 0.08], dtype=np.float32)[None, None, :] * (1.0 - tc[..., None])
        + np.array([0.30, 0.41, 0.17], dtype=np.float32)[None, None, :] * tc[..., None]
    )
    node = 1.0 - np.clip(np.abs(((V - 0.02) / 0.28 * 5.0) % 1.0 - 0.5) / 0.10, 0.0, 1.0) * 0.35
    stem_col = stem_col * (0.80 + 0.20 * node[..., None])
    img[stem_m] = stem_col[stem_m]

    # --- Seedling strip: fresh bright green with midrib ----------------------------
    seed_m = (U >= REGION_SEED[0]) & (U <= REGION_SEED[2]) & (V >= REGION_SEED[1]) & (V <= REGION_SEED[3])
    s_t = np.clip(1.0 - np.abs((U - 0.21) / 0.085), 0.0, 1.0)
    seed_col = (
        np.array([0.24, 0.50, 0.19], dtype=np.float32)[None, None, :] * (1.0 - s_t[..., None])
        + np.array([0.49, 0.76, 0.34], dtype=np.float32)[None, None, :] * s_t[..., None]
    )
    s_mid = np.exp(-(((U - 0.21) / 0.006) ** 2))
    seed_col = seed_col * (1.0 - 0.5 * s_mid[..., None]) + np.array([0.74, 0.88, 0.50], dtype=np.float32)[None, None, :] * 0.5 * s_mid[..., None]
    img[seed_m] = seed_col[seed_m]

    # --- Bud field: calyx cells, orange pistils, frost, purple hints --------------
    bud_m = (U >= REGION_BUD[0]) & (U <= REGION_BUD[2]) & (V >= REGION_BUD[1]) & (V <= REGION_BUD[3])
    bu, bv = U - REGION_BUD[0], V - REGION_BUD[1]
    cell_x = bu / 0.068
    cell_y = bv / 0.068
    gx, gy = np.floor(cell_x), np.floor(cell_y)
    fx, fy = cell_x - gx - 0.5, cell_y - gy - 0.5
    # jitter cell centers deterministically
    jx = 0.18 * np.sin(gx * 12.9898 + gy * 78.233)
    jy = 0.18 * np.sin(gx * 39.3467 + gy * 11.135)
    rr = np.sqrt((fx - jx) ** 2 + (fy - jy) ** 2)
    calyx = np.clip(1.0 - rr / 0.36, 0.0, 1.0)
    cell_tone = 0.5 + 0.5 * np.sin(gx * 4.1 + gy * 2.7)
    bud = (
        np.array([0.26, 0.40, 0.16], dtype=np.float32)[None, None, :] * (1.0 - cell_tone[..., None])
        + np.array([0.40, 0.56, 0.22], dtype=np.float32)[None, None, :] * cell_tone[..., None]
    )
    bud = bud * (1.0 - 0.62 * calyx[..., None]) + np.array([0.47, 0.70, 0.31], dtype=np.float32)[None, None, :] * 0.62 * calyx[..., None]
    calyx_edge = np.exp(-((rr - 0.36) / 0.055) ** 2)
    bud = bud * (1.0 - 0.40 * calyx_edge[..., None]) + np.array([0.14, 0.24, 0.10], dtype=np.float32)[None, None, :] * 0.40 * calyx_edge[..., None]
    # wavy orange pistils (two scales)
    p1 = np.abs(((bu * 9.0 + 0.22 * np.sin(bv * 46.0 + gx)) % 1.0) - 0.5)
    p2 = np.abs(((bv * 7.0 + 0.18 * np.sin(bu * 52.0 + gy)) % 1.0) - 0.5)
    pmin = np.minimum(p1, p2)
    pistil = (pmin < 0.016) & (calyx_edge < 0.7)
    bud[pistil] = (0.84, 0.44, 0.12)
    pistil_hot = pmin < 0.008
    bud[pistil_hot] = (0.96, 0.64, 0.22)
    # frost speckles (deterministic hash)
    hsh = np.mod(np.sin(bu * 12345.678 + bv * 7654.321 + gx * 3.7) * 43758.5453, 1.0)
    frost = hsh > 0.988
    bud[frost] = (0.93, 0.95, 0.82)
    # purple hints
    purple = (np.sin(bu * 61.0 + bv * 37.0) > 0.90) & (cell_tone > 0.45)
    bud[purple] = bud[purple] * 0.55 + np.array([0.50, 0.30, 0.56], dtype=np.float32) * 0.45
    img[bud_m] = bud[bud_m]

    # subtle deterministic grain so flat colours stay lively
    grain = (rng.random((size, size, 1), dtype=np.float32) - 0.5) * 0.025
    img = np.clip(img + grain, 0.0, 1.0)
    return img.astype(np.float32)


def paint_mask(size: int) -> np.ndarray:
    """Return (size, size, 4) RGBA float32 symptom mask (R tips, G leaf interior, B bud)."""
    u = (np.arange(size, dtype=np.float32) + 0.5) / size
    v = (np.arange(size, dtype=np.float32) + 0.5) / size
    U, V = np.meshgrid(u, v)
    out = np.zeros((size, size, 4), dtype=np.float32)
    out[..., 3] = 1.0
    leaf_m = (U >= REGION_LEAF[0]) & (U <= REGION_LEAF[2]) & (V >= REGION_LEAF[1]) & (V <= REGION_LEAF[3])
    strip = (U - 0.065) / 0.11
    d_abs = np.abs((strip - np.floor(strip + 0.5)) * 0.11)
    vv = np.clip((V - 0.34) / 0.64, 0.0, 1.0)
    in_strip = leaf_m & (d_abs <= 0.052)
    out[..., 1] = np.where(in_strip, 0.82, 0.0)
    tip = in_strip & ((vv > 0.78) & (d_abs > 0.018) | (d_abs > 0.036))
    out[..., 0] = np.where(tip, np.clip(0.55 + 0.45 * (vv - 0.78) / 0.22, 0.0, 1.0), 0.0)
    bud_m = (U >= REGION_BUD[0]) & (U <= REGION_BUD[2]) & (V >= REGION_BUD[1]) & (V <= REGION_BUD[3])
    out[..., 2] = np.where(bud_m, 1.0, 0.0)
    return out


def save_image_datablock(name: str, rgb: np.ndarray, path: Path, *, raw_srgb: bool = True, alpha: bool = False) -> None:
    """Write float array (row 0 = bottom) to a PNG through a Non-Color image (no colour transform)."""
    h, w = rgb.shape[:2]
    img = bpy.data.images.new(name, width=w, height=h, alpha=alpha, float_buffer=False)
    img.colorspace_settings.name = "Non-Color"
    if alpha:
        rgba = rgb.astype(np.float32)
        if rgba.shape[2] == 3:
            rgba = np.concatenate([rgba, np.ones((h, w, 1), np.float32)], axis=2)
        flat = np.ascontiguousarray(rgba.ravel())
    else:
        flat = np.empty((h, w, 4), dtype=np.float32)
        flat[..., :3] = rgb
        flat[..., 3] = 1.0
        flat = np.ascontiguousarray(flat.ravel())
    img.pixels.foreach_set(flat)
    img.filepath_raw = str(path)
    img.file_format = "PNG"
    img.save()
    bpy.data.images.remove(img)


def convert_png_to_webp(png_path: Path, webp_path: Path) -> bool:
    """Convert PNG mask to WebP via Pillow (Blender python or system python3 fallback)."""
    code = (
        "import sys\n"
        "from PIL import Image\n"
        "im = Image.open(sys.argv[1]); im.save(sys.argv[2], 'WEBP', quality=90, method=6)\n"
    )
    try:
        from PIL import Image  # type: ignore

        Image.open(png_path).save(webp_path, "WEBP", quality=90, method=6)
        return True
    except Exception:
        pass
    try:
        subprocess.run([sys.executable, "-c", code, str(png_path), str(webp_path)], check=True)
        return True
    except Exception:
        pass
    try:
        subprocess.run(["python3", "-c", code, str(png_path), str(webp_path)], check=True)
        return True
    except Exception:
        return False


# --------------------------------------------------------------------------------------
# Geometry builder
# --------------------------------------------------------------------------------------

class PlantBuilder:
    def __init__(self) -> None:
        self.verts: list[tuple[float, float, float]] = []
        self.faces: list[tuple[int, ...]] = []
        self.face_uvs: list[list[tuple[float, float]]] = []
        self.v_zone: list[int] = []   # 0 stem, 1 leaf, 2..7 bud 0..5, 8 seedling
        self.v_tier: list[int] = []   # Branch_1..4 for branch/leaf verts, else 0
        self.v_bud: list[int] = []    # bud index 0..5 when zone 2..7
        self.v_special: list[int] = []  # 0 normal, 1 branch tube (zone 0, tier bone), 8 seeding base

    def vert(self, co, zone: int, tier: int = 0, bud: int = -1, special: int = 0) -> int:
        idx = len(self.verts)
        self.verts.append((float(co[0]), float(co[1]), float(co[2])))
        self.v_zone.append(zone)
        self.v_tier.append(tier)
        self.v_bud.append(bud)
        self.v_special.append(special)
        return idx

    def face(self, idxs, uvs) -> None:
        self.faces.append(tuple(idxs))
        self.face_uvs.append([(float(u), float(v)) for u, v in uvs])

    # -- primitive helpers ---------------------------------------------------------
    def add_tube(self, points, radii, sides: int, *, zone: int, tier: int = 0, bud: int = -1,
                 special: int = 0, uv_fn=None) -> list[list[int]]:
        rings = []
        n = len(points)
        for i, (p, r) in enumerate(zip(points, radii)):
            p = Vector(p)
            if i == 0:
                tangent = (Vector(points[1]) - p).normalized()
            elif i == n - 1:
                tangent = (p - Vector(points[i - 1])).normalized()
            else:
                tangent = (Vector(points[i + 1]) - Vector(points[i - 1])).normalized()
            ref = Vector((1.0, 0.0, 0.0)) if abs(tangent.x) < 0.8 else Vector((0.0, 1.0, 0.0))
            side = tangent.cross(ref).normalized()
            up = side.cross(tangent).normalized()
            ring = []
            for s in range(sides):
                a = 2.0 * math.pi * s / sides
                co = p + side * (math.cos(a) * r) + up * (math.sin(a) * r)
                ring.append(self.vert(co, zone, tier, bud, special))
            rings.append(ring)
        for i in range(n - 1):
            t0, t1 = i / (n - 1), (i + 1) / (n - 1)
            for s in range(sides):
                ns = (s + 1) % sides
                a0, a1 = 2.0 * math.pi * s / sides, 2.0 * math.pi * (s + 1) / sides
                quad = (rings[i][s], rings[i][ns], rings[i + 1][ns], rings[i + 1][s])
                if uv_fn is not None:
                    uvs = [uv_fn(t0, a0), uv_fn(t0, a1), uv_fn(t1, a1), uv_fn(t1, a0)]
                else:
                    uvs = [(0.06, 0.02 + 0.28 * t0), (0.06, 0.02 + 0.28 * t0), (0.06, 0.02 + 0.28 * t1), (0.06, 0.02 + 0.28 * t1)]
                self.face(quad, uvs)
        return rings

    def add_finger(self, origin: Vector, fwd: Vector, side: Vector, up: Vector, *, length: float, width: float,
                   half_angle: float, base_angle: float, zone: int, tier: int, leaf_seed: int, finger_idx: int,
                   arch: float = 0.16, cup: float = 0.10, uv_v0: float = 0.36, uv_v1: float = 0.96,
                   uv_u_center: float = 0.175) -> None:
        dir2 = fwd * math.cos(half_angle) + side * math.sin(half_angle)
        nrm = up
        ts = [0.0, 0.28, 0.60, 0.88, 1.0]
        ws = [0.10, 1.0, 0.86, 0.42, 0.0]
        rows = []
        for t, wf in zip(ts[:-1], ws[:-1]):
            center = origin + dir2 * (length * t) - nrm * (arch * length * t * t) + nrm * (cup * length * t)
            hw = width * 0.5 * wf
            vl = self.vert(center - side * hw + nrm * (-0.004 * (1.0 if t > 0 else 0.0)), zone, tier, -1)
            vr = self.vert(center + side * hw + nrm * (-0.004 * (1.0 if t > 0 else 0.0)), zone, tier, -1)
            rows.append((vl, vr, t, hw))
        tip = origin + dir2 * length - nrm * (arch * length) + nrm * (cup * length)
        vt = self.vert(tip, zone, tier, -1)
        u0 = uv_u_center - 0.040
        u1 = uv_u_center + 0.040
        for i in range(len(rows) - 1):
            l0, r0, t0, hw0 = rows[i]
            l1, r1, t1, hw1 = rows[i + 1]
            v0 = uv_v0 + (uv_v1 - uv_v0) * t0
            v1 = uv_v0 + (uv_v1 - uv_v0) * t1
            self.face((l0, r0, r1, l1), [(u0, v0), (u1, v0), (u1, v1), (u0, v1)])
        l_last, r_last, t_last, _ = rows[-1]
        v_last = uv_v0 + (uv_v1 - uv_v0) * t_last
        self.face((l_last, r_last, vt), [(u0, v_last), (u1, v_last), (uv_u_center, uv_v1)])

    def add_fan_leaf(self, origin: Vector, yaw: float, pitch: float, length: float, fingers: int, *,
                     zone: int, tier: int, rng: np.random.Generator, cup_angle: float = 0.35) -> None:
        fwd = Vector((math.cos(yaw) * math.cos(pitch), math.sin(yaw) * math.cos(pitch), math.sin(pitch)))
        side = Vector((-math.sin(yaw), math.cos(yaw), 0.0))
        up = side.cross(fwd).normalized()
        if up.z < 0:
            up = -up
        # make the leaf face mostly upward (pitch shallow) with a little roll
        if fingers >= 7:
            angles = [-68, -45, -23, 0, 23, 45, 68]
            lens = [0.42, 0.62, 0.82, 1.0, 0.82, 0.62, 0.42]
        elif fingers == 5:
            angles = [-58, -30, 0, 30, 58]
            lens = [0.52, 0.78, 1.0, 0.78, 0.52]
        else:
            angles = [-50, 0, 50]
            lens = [0.62, 1.0, 0.62]
        leaf_seed = int(rng.integers(0, 100000))
        uc_base = 0.065 + (leaf_seed % 5) * 0.11
        for fi, (ang, lf) in enumerate(zip(angles, lens)):
            ha = math.radians(ang)
            uc = uc_base + ((fi % 3) - 1) * 0.012
            self.add_finger(
                origin, fwd, side, up,
                length=length * lf, width=length * (0.36 if fingers >= 5 else 0.40),
                half_angle=ha, base_angle=yaw, zone=zone, tier=tier, leaf_seed=leaf_seed,
                finger_idx=fi, arch=0.20 + 0.05 * (fi % 2), cup=cup_angle * (1.0 - 0.25 * abs(ang) / 68.0),
                uv_u_center=uc,
            )

    def add_bud(self, center: Vector, axis: Vector, radius: float, length: float, *, bud_idx: int, tier: int,
                rng: np.random.Generator) -> None:
        zone = 2 + bud_idx
        axis = axis.normalized()
        ref = Vector((1.0, 0.0, 0.0)) if abs(axis.x) < 0.8 else Vector((0.0, 1.0, 0.0))
        bx = axis.cross(ref).normalized()
        by = axis.cross(bx).normalized()
        base = center - axis * (length * 0.5)
        # core ovoid (6 sides, 4 rings)
        rings = []
        for t, rf in ((0.0, 0.30), (0.30, 0.85), (0.62, 1.0), (0.86, 0.72), (1.0, 0.18)):
            ring = []
            r = radius * rf
            c = base + axis * (length * t)
            for s in range(6):
                a = 2.0 * math.pi * s / 6
                ring.append(self.vert(c + bx * (math.cos(a) * r) + by * (math.sin(a) * r), zone, tier, bud_idx))
            rings.append(ring)
        for i in range(len(rings) - 1):
            t0, t1 = i / 4.0, (i + 1) / 4.0
            for s in range(6):
                ns = (s + 1) % 6
                u0, u1 = 0.66 + s * 0.014, 0.66 + (s + 1) * 0.014
                self.face(
                    (rings[i][s], rings[i][ns], rings[i + 1][ns], rings[i + 1][s]),
                    [(u0, 0.06 + 0.86 * t0), (u1, 0.06 + 0.86 * t0), (u1, 0.06 + 0.86 * t1), (u0, 0.06 + 0.86 * t1)],
                )
        # bract lozenges around the ovoid
        bract_count = max(34, int(round(44 * (radius / 0.055))))
        for bi in range(bract_count):
            t = float(rng.uniform(0.10, 0.96))
            a = float(rng.uniform(0.0, 2.0 * math.pi))
            rf = (0.34, 0.90, 1.0, 0.78, 0.26)
            # interpolate profile
            seg = min(3, int(t / 0.25))
            ft = (t - seg * 0.25) / 0.25
            prof = rf[seg] * (1.0 - ft) + rf[seg + 1] * ft
            radial = bx * math.cos(a) + by * math.sin(a)
            surf = base + axis * (length * t) + radial * (radius * prof)
            d = (radial * 0.72 + axis * (0.62 + 0.25 * rng.random())).normalized()
            tang = d.cross(axis)
            if tang.length < 1e-4:
                tang = bx.copy()
            tang.normalize()
            L = radius * float(rng.uniform(0.62, 0.95))
            W = radius * float(rng.uniform(0.55, 0.85))
            s0 = surf - axis * (radius * 0.15)
            s1 = s0 + d * (L * 0.42) - tang * (W * 0.5)
            s2 = s0 + d * L
            s3 = s0 + d * (L * 0.42) + tang * (W * 0.5)
            rr = s0 + d * (L * 0.40)
            ids = [
                self.vert(s0, zone, tier, bud_idx),
                self.vert(s1, zone, tier, bud_idx),
                self.vert(s2, zone, tier, bud_idx),
                self.vert(s3, zone, tier, bud_idx),
                self.vert(rr + (radial * 0.25 - axis * 0.0) * (W * 0.18), zone, tier, bud_idx),
            ]
            u0 = float(rng.uniform(0.66, 0.90))
            v0 = float(rng.uniform(0.04, 0.88))
            du, dv = 0.065, 0.065
            # two folded triangles (tent) + two side triangles for a fuller lozenge
            self.face((ids[0], ids[1], ids[4]), [(u0, v0), (u0, v0 + dv * 0.5), (u0 + du * 0.42, v0 + dv * 0.5)])
            self.face((ids[4], ids[1], ids[2]), [(u0 + du * 0.42, v0 + dv * 0.5), (u0, v0 + dv * 0.5), (u0 + du * 0.5, v0 + dv)])
            self.face((ids[0], ids[4], ids[3]), [(u0, v0), (u0 + du * 0.42, v0 + dv * 0.5), (u0 + du, v0 + dv * 0.5)])
            self.face((ids[4], ids[2], ids[3]), [(u0 + du * 0.42, v0 + dv * 0.5), (u0 + du * 0.5, v0 + dv), (u0 + du, v0 + dv * 0.5)])
        # pistil spikes
        for _ in range(max(8, int(round(12 * (radius / 0.055))))):
            t = float(rng.uniform(0.25, 0.98))
            a = float(rng.uniform(0.0, 2.0 * math.pi))
            radial = bx * math.cos(a) + by * math.sin(a)
            base_p = base + axis * (length * t) + radial * (radius * (0.85 if 0.3 < t < 0.9 else 0.5))
            d = (radial * 0.8 + axis * 0.5 + Vector((float(rng.uniform(-0.25, 0.25)), float(rng.uniform(-0.25, 0.25)), 0.0))).normalized()
            hw = 0.0045 * (radius / 0.055)
            p0 = base_p - axis.cross(radial) * hw
            p1 = base_p + axis.cross(radial) * hw
            p2 = base_p + d * (radius * float(rng.uniform(0.55, 0.9)))
            i0 = self.vert(p0, zone, tier, bud_idx)
            i1 = self.vert(p1, zone, tier, bud_idx)
            i2 = self.vert(p2, zone, tier, bud_idx)
            u0 = float(rng.uniform(0.68, 0.92))
            v0 = float(rng.uniform(0.10, 0.85))
            self.face((i0, i1, i2), [(u0, v0), (u0 + 0.02, v0), (u0 + 0.01, v0 + 0.05)])


def stem_surface(z_top: float, z: float) -> Vector:
    return Vector((0.022 * math.sin(z * 3.4 + 0.4) * (z / max(z_top, 1e-4)), 0.016 * math.sin(z * 2.7), z))


def build_plant_mesh(seed: int = 4):
    rng = np.random.default_rng(seed)
    b = PlantBuilder()
    z_top = 1.30

    # --- main stem ------------------------------------------------------------------
    stem_pts = []
    stem_rad = []
    for i in range(9):
        z = z_top * i / 8.0
        stem_pts.append(stem_surface(z_top, z))
        stem_rad.append(0.019 * (1.0 - 0.68 * i / 8.0))
    b.add_tube(
        stem_pts, stem_rad, 6, zone=0, special=0,
        uv_fn=lambda t, a: (0.06 + 0.04 * math.cos(a), 0.02 + 0.28 * t),
    )

    # --- branches + leaves ------------------------------------------------------------
    tier_settings = [
        # tier, z_frac, branches, elev_deg, length, leaf_len, fingers
        (1, 0.30, 5, 66.0, 0.46, 0.165, 7),
        (2, 0.52, 5, 60.0, 0.37, 0.155, 7),
        (3, 0.72, 5, 52.0, 0.28, 0.140, 5),
        (4, 0.88, 5, 44.0, 0.21, 0.125, 5),
    ]
    branch_tips: list[tuple[int, int, Vector, float]] = []  # (tier, k, tip, az)
    for tier, zf, nb, elev, blen, llen, fingers in tier_settings:
        for k in range(nb):
            az = 0.35 + tier * 0.55 + k * (2.0 * math.pi / nb)
            z0 = z_top * zf
            attach = stem_surface(z_top, z0)
            el = math.radians(elev)
            ddir = Vector((math.cos(az) * math.sin(el), math.sin(az) * math.sin(el), math.cos(el)))
            p0 = attach
            p1 = attach + ddir * (blen * 0.55) + Vector((0, 0, 0.02))
            p2 = attach + ddir * blen + Vector((0, 0, 0.055))
            b.add_tube(
                [p0, p1, p2], [0.0075 * (1.0 - 0.12 * tier), 0.0052, 0.0028], 4,
                zone=0, tier=tier, special=1,
                uv_fn=lambda t, a: (0.06 + 0.04 * math.cos(a), 0.02 + 0.28 * t),
            )
            branch_tips.append((tier, k, p2.copy(), az))
            yaw_h = math.atan2(ddir.y, ddir.x)
            # fan leaf at 60 % along the branch, pointing outward/up
            mid = p1.lerp(p2, 0.15)
            b.add_fan_leaf(mid, yaw_h + 0.25, math.radians(12.0 + 3.0 * tier), llen * 0.88, 5, zone=1, tier=tier, rng=rng)
            # fan leaf at branch tip (tilted outward/up so the comic blade faces the camera)
            b.add_fan_leaf(p2, yaw_h, math.radians(6.0 + 3.5 * tier), llen, fingers, zone=1, tier=tier, rng=rng)
        # one extra stem leaf per tier for a fuller comic canopy
        az = 0.35 + tier * 0.55 + 0.8
        z0 = z_top * (zf + 0.055)
        b.add_fan_leaf(stem_surface(z_top, z0), az, math.radians(15.0), llen * 0.95, 5, zone=1, tier=tier, rng=rng)

    # --- crown fan leaves around the main cola ---------------------------------------
    for k in range(6):
        az = k * (2.0 * math.pi / 6.0) + 0.2
        b.add_fan_leaf(stem_surface(z_top, z_top * 0.985), az, math.radians(26.0), 0.092 if k % 2 else 0.108, 5, zone=1, tier=4, rng=rng)

    # --- buds at the main stem top and selected upper branch tips --------------------
    buds_spec = []  # (center, axis, radius, length, tier)
    top_center = stem_surface(z_top, z_top) + Vector((0, 0, 0.095))
    buds_spec.append((top_center, Vector((0.05, 0.02, 1.0)), 0.074, 0.215, 4))
    tier4 = [t for t in branch_tips if t[0] == 4]
    tier3 = [t for t in branch_tips if t[0] == 3]
    for idx in range(3):
        _, _, tip, az = tier4[idx % len(tier4)]
        axis = (Vector((math.cos(az) * 0.35, math.sin(az) * 0.35, 1.0))).normalized()
        buds_spec.append((tip + axis * 0.05, axis, 0.054, 0.145, 4))
    for idx in range(2):
        _, _, tip, az = tier3[idx % len(tier3)]
        axis = (Vector((math.cos(az) * 0.42, math.sin(az) * 0.42, 1.0))).normalized()
        buds_spec.append((tip + axis * 0.045, axis, 0.048, 0.130, 3))
    for bi, (center, axis, radius, length, tier) in enumerate(buds_spec):
        b.add_bud(center, axis, radius, length, bud_idx=bi, tier=tier, rng=rng)
        # two small sugar leaves at the bud base
        for s in range(2):
            az = math.atan2(center.y, center.x) + (0.0 if s == 0 else math.pi) + 0.4 * bi
            base = center - axis.normalized() * (length * 0.45)
            b.add_fan_leaf(base, az, math.radians(10.0 + 12.0 * s), radius * 1.15, 3, zone=1, tier=tier, rng=rng, cup_angle=0.2)

    # --- seedling (zone 8, SeedlingBone) ---------------------------------------------
    seed_pts = [Vector((0, 0, 0.0)), Vector((0.004, 0.0, 0.055)), Vector((-0.003, 0.0, 0.118))]
    b.add_tube(seed_pts, [0.0080, 0.0062, 0.0044], 5, zone=8, special=8,
               uv_fn=lambda t, a: (0.15 + 0.12 * t, 0.03 + 0.25 * t))
    # cotyledons (rounded oval cards, clearly visible in the seedling stage)
    for side_sign in (-1.0, 1.0):
        origin = Vector((0.0, 0.0, 0.116))
        d = Vector((-0.10, side_sign, 0.06)).normalized()
        tang = Vector((0.0, 1.0, 0.0)) * side_sign
        up = Vector((0.0, 0.0, 1.0))
        L, W = 0.086, 0.046
        p0 = origin
        pl = origin + d * (L * 0.42) - tang * (W * 0.5) + up * 0.008
        pr = origin + d * (L * 0.42) + tang * (W * 0.5) + up * 0.008
        pt = origin + d * L + up * 0.004
        i0 = b.vert(p0, 8, 0, -1, 8); il = b.vert(pl, 8, 0, -1, 8); ir = b.vert(pr, 8, 0, -1, 8); it = b.vert(pt, 8, 0, -1, 8)
        b.face((i0, il, ir), [(0.16, 0.04), (0.18, 0.14), (0.24, 0.14)])
        b.face((il, it, ir), [(0.18, 0.14), (0.21, 0.26), (0.24, 0.14)])
    # first tiny true leaves
    for k, az in enumerate((0.45, 0.45 + math.pi)):
        b.add_fan_leaf(Vector((0.0, 0.0, 0.12)), az, math.radians(28.0), 0.088, 3, zone=8, tier=0, rng=rng, cup_angle=0.15)

    return b, buds_spec, z_top


# --------------------------------------------------------------------------------------
# Mesh / material / rig / animation
# --------------------------------------------------------------------------------------

def create_mesh_object(b: PlantBuilder, material: bpy.types.Material) -> bpy.types.Object:
    mesh = bpy.data.meshes.new("HeroCannabisMesh")
    mesh.from_pydata(b.verts, [], b.faces)
    mesh.update()
    uv_layer = mesh.uv_layers.new(name="UVMap")
    for poly, uvs in zip(mesh.polygons, b.face_uvs):
        for li, uv in zip(poly.loop_indices, uvs):
            uv_layer.data[li].uv = uv
    mesh.validate()
    mesh.update()
    obj = bpy.data.objects.new("HeroCannabis", mesh)
    obj.data.materials.append(material)
    bpy.context.scene.collection.objects.link(obj)
    return obj


def build_material(atlas_path: Path) -> bpy.types.Material:
    atlas = bpy.data.images.load(str(atlas_path), check_existing=False)
    atlas.name = "HeroComicAtlas"
    atlas.colorspace_settings.name = "sRGB"
    atlas.pack()
    mat = bpy.data.materials.new("hero_cannabis_mat")
    mat.use_nodes = True
    mat.blend_method = "CLIP"
    mat.alpha_threshold = 0.5
    mat.use_backface_culling = False
    nt = mat.node_tree
    nt.nodes.clear()
    out = nt.nodes.new("ShaderNodeOutputMaterial")
    bsdf = nt.nodes.new("ShaderNodeBsdfPrincipled")
    bsdf.inputs["Roughness"].default_value = 0.88
    if "Specular IOR Level" in bsdf.inputs:
        bsdf.inputs["Specular IOR Level"].default_value = 0.12
    tex = nt.nodes.new("ShaderNodeTexImage")
    tex.image = atlas
    nt.links.new(tex.outputs["Color"], bsdf.inputs["Base Color"])
    nt.links.new(bsdf.outputs["BSDF"], out.inputs["Surface"])
    return mat


def add_vertex_colors_shape_keys(obj: bpy.types.Object, b: PlantBuilder, buds_spec, max_z: float) -> None:
    me = obj.data
    col_attr = me.color_attributes.new(name="Col", type="BYTE_COLOR", domain="CORNER")
    verts = me.vertices
    for poly in me.polygons:
        for li in poly.loop_indices:
            vi = me.loops[li].vertex_index
            co = verts[vi].co
            zc = b.v_zone[vi]
            h_norm = max(0.0, min(1.0, co.z / max(max_z, 1e-4)))
            rad = math.hypot(co.x, co.y)
            if zc == 0:
                zone_b = 0.0
                wind_g = max(0.0, min(1.0, h_norm * 0.65))
            elif zc == 1 or zc == 8:
                zone_b = 0.5
                wind_g = max(0.0, min(1.0, 0.25 + h_norm * 0.45 + min(1.0, rad / 0.35) * 0.30))
            else:
                zone_b = 1.0
                wind_g = max(0.0, min(1.0, 0.35 + h_norm * 0.55))
            col_attr.data[li].color = (h_norm, wind_g, zone_b, 1.0)

    obj.shape_key_add(name="Basis", from_mix=False)
    sk_droop = obj.shape_key_add(name="droop", from_mix=False)
    sk_taco = obj.shape_key_add(name="taco_curl", from_mix=False)
    sk_swell = obj.shape_key_add(name="bud_swell", from_mix=False)
    bud_centers = [Vector(c) for c, _, _, _, _ in buds_spec]
    for vi, v in enumerate(verts):
        co = v.co
        zc = b.v_zone[vi]
        rad = math.hypot(co.x, co.y)
        if zc == 1 or zc == 8:
            sag = min(0.24, rad * 0.62) * (0.50 + 0.50 * (co.z / max(max_z, 1e-4)))
            inward = 0.14 * min(1.0, rad / 0.30)
            sk_droop.data[vi].co = Vector((co.x * (1.0 - inward), co.y * (1.0 - inward), co.z - sag))
        else:
            sk_droop.data[vi].co = co.copy()
        if zc == 1:
            curl_amt = min(0.085, rad * 0.22)
            ang = math.atan2(co.y, co.x)
            margin_wave = 0.65 + 0.35 * abs(math.sin(ang * 7.0 + co.z * 14.0))
            sk_taco.data[vi].co = Vector((co.x * 0.94, co.y * 0.94, co.z + curl_amt * margin_wave))
        else:
            sk_taco.data[vi].co = co.copy()
        if 2 <= zc <= 7:
            bc = bud_centers[zc - 2]
            delta = co - bc
            sk_swell.data[vi].co = bc + delta * 1.36
        else:
            sk_swell.data[vi].co = co.copy()


def build_rig(obj: bpy.types.Object, b: PlantBuilder, buds_spec, max_z: float) -> bpy.types.Object:
    arm_data = bpy.data.armatures.new("PlantRigData")
    arm = bpy.data.objects.new("PlantRig", arm_data)
    bpy.context.scene.collection.objects.link(arm)
    bpy.context.view_layer.objects.active = arm
    bpy.ops.object.mode_set(mode="EDIT")
    eb = arm_data.edit_bones

    def add_bone(name, head, tail, parent=None):
        bone = eb.new(name)
        bone.head = Vector(head)
        bone.tail = Vector(tail)
        if parent:
            bone.parent = eb[parent]
        return bone

    add_bone("Root", (0, 0, 0), (0, 0, 0.06))
    z1, z2, z3, z4 = max_z * 0.25, max_z * 0.50, max_z * 0.76, max_z
    add_bone("Stem_0", (0, 0, 0), (0, 0, z1), "Root")
    add_bone("Stem_1", (0, 0, z1), (0, 0, z2), "Stem_0")
    add_bone("Stem_2", (0, 0, z2), (0, 0, z3), "Stem_1")
    add_bone("Stem_3", (0, 0, z3), (0, 0, z4), "Stem_2")
    add_bone("Branch_1", (0, 0, z1 * 0.72), (0, 0, z1 * 0.72 + 0.12), "Stem_0")
    add_bone("Branch_2", (0, 0, (z1 + z2) * 0.5), (0, 0, (z1 + z2) * 0.5 + 0.12), "Stem_1")
    add_bone("Branch_3", (0, 0, (z2 + z3) * 0.5), (0, 0, (z2 + z3) * 0.5 + 0.12), "Stem_2")
    add_bone("Branch_4", (0, 0, (z3 + z4) * 0.5), (0, 0, (z3 + z4) * 0.5 + 0.12), "Stem_3")
    add_bone("SeedlingBone", (0, 0, 0), (0, 0, 0.18), "Root")
    for i, (c, _, _, _, _) in enumerate(buds_spec):
        if c.z < z2:
            parent = "Stem_1"
        elif c.z < z3:
            parent = "Stem_2"
        else:
            parent = "Stem_3"
        add_bone(f"BudSocket_{i + 1}", (c.x, c.y, c.z - 0.03), (c.x, c.y, c.z + 0.06), parent)
    bpy.ops.object.mode_set(mode="OBJECT")
    assert len(arm_data.bones) == 16, f"Expected 16 bones, got {len(arm_data.bones)}"

    names = [bone.name for bone in arm_data.bones]
    groups = {name: obj.vertex_groups.new(name=name) for name in names}
    verts = obj.data.vertices
    for vi, v in enumerate(verts):
        zc = b.v_zone[vi]
        tier = b.v_tier[vi]
        special = b.v_special[vi]
        if zc == 8 or special == 8:
            groups["SeedlingBone"].add([vi], 1.0, "REPLACE")
        elif 2 <= zc <= 7:
            groups[f"BudSocket_{zc - 1}"].add([vi], 1.0, "REPLACE")
        elif zc == 1 or special == 1:
            tname = f"Branch_{min(4, max(1, tier))}"
            groups[tname].add([vi], 1.0, "REPLACE")
        else:
            t = max(0.0, min(1.0, v.co.z / max(max_z, 1e-4)))
            if t < 0.25:
                groups["Stem_0"].add([vi], 1.0, "REPLACE")
            elif t < 0.50:
                w = (t - 0.25) / 0.25
                groups["Stem_0"].add([vi], 1.0 - w, "REPLACE")
                groups["Stem_1"].add([vi], w, "REPLACE")
            elif t < 0.76:
                w = (t - 0.50) / 0.26
                groups["Stem_1"].add([vi], 1.0 - w, "REPLACE")
                groups["Stem_2"].add([vi], w, "REPLACE")
            else:
                w = (t - 0.76) / 0.24
                groups["Stem_2"].add([vi], 1.0 - w, "REPLACE")
                groups["Stem_3"].add([vi], w, "REPLACE")

    obj.parent = arm
    mod = obj.modifiers.new("PlantArmature", type="ARMATURE")
    mod.object = arm
    return arm


def bake_animations(arm: bpy.types.Object, max_z: float) -> None:
    bpy.context.scene.render.fps = 24
    pbones = arm.pose.bones
    for pb in pbones:
        pb.rotation_mode = "XYZ"

    def reset_pose() -> None:
        for pb in pbones:
            pb.location = (0.0, 0.0, 0.0)
            pb.rotation_euler = (0.0, 0.0, 0.0)
            pb.scale = (1.0, 1.0, 1.0)

    def push_to_nla(action, track_name):
        if arm.animation_data is None:
            arm.animation_data_create()
        track = arm.animation_data.nla_tracks.new()
        track.name = track_name
        strip = track.strips.new(name=track_name, start=int(action.frame_range[0]), action=action)
        strip.action_frame_end = action.frame_range[1]
        arm.animation_data.action = None

    def smoothstep(e0, e1, x):
        t = max(0.0, min(1.0, (x - e0) / max(e1 - e0, 1e-5)))
        return t * t * (3.0 - 2.0 * t)

    # grow_cycle (0..120 frames = 5 s normalized timeline 0.0 -> 1.0)
    arm.animation_data_create()
    act = bpy.data.actions.new("grow_cycle")
    arm.animation_data.action = act
    for frame in range(0, 121, 5):
        p = frame / 120.0
        reset_pose()
        s_up = smoothstep(0.01, 0.13, p)
        s_down = 1.0 - smoothstep(0.18, 0.28, p)
        seed_sc = max(0.001, s_up * s_down)
        pbones["SeedlingBone"].scale = (seed_sc, seed_sc, seed_sc)
        for idx, name in enumerate(("Stem_0", "Stem_1", "Stem_2", "Stem_3")):
            t0 = 0.08 + 0.10 * idx
            st = max(0.001, smoothstep(t0, t0 + 0.34, p))
            pbones[name].scale = (st, st, st)
        for idx, name in enumerate(("Branch_1", "Branch_2", "Branch_3", "Branch_4")):
            t0 = 0.14 + 0.12 * idx
            u = smoothstep(t0, t0 + 0.28, p)
            sc = max(0.001, u)
            pbones[name].scale = (sc, sc, sc)
        for bi in range(6):
            stagger = bi * 0.022
            b_u = smoothstep(0.54 + stagger, 0.94 + stagger * 0.4, p)
            bsc = max(0.001, b_u)
            pbones[f"BudSocket_{bi + 1}"].scale = (bsc, bsc, bsc)
        for pb in pbones:
            pb.keyframe_insert(data_path="scale", frame=frame)
    push_to_nla(act, "grow_cycle")

    # circadian_breath (0..48 frames = 2 s loop)
    act = bpy.data.actions.new("circadian_breath")
    arm.animation_data.action = act
    for frame in range(0, 49, 4):
        phase = 2.0 * math.pi * (frame / 48.0)
        breath = -math.cos(phase)
        reset_pose()
        for idx, name in enumerate(("Branch_1", "Branch_2", "Branch_3", "Branch_4")):
            amp = math.radians(6.5 + idx * 1.4)
            pbones[name].rotation_euler = (-amp * breath, 0.0, 0.0)
            pbones[name].keyframe_insert(data_path="rotation_euler", frame=frame)
        for pb in pbones:
            pb.keyframe_insert(data_path="scale", frame=frame)
    push_to_nla(act, "circadian_breath")

    # wind_sway (0..72 frames = 3 s loop, phase-shifted sine)
    act = bpy.data.actions.new("wind_sway")
    arm.animation_data.action = act
    for frame in range(0, 73, 4):
        t = 2.0 * math.pi * (frame / 72.0)
        reset_pose()
        for idx, name in enumerate(("Stem_0", "Stem_1", "Stem_2", "Stem_3")):
            lag = idx * 0.55
            amp = math.radians(1.0 + idx * 1.35)
            pbones[name].rotation_euler = (amp * math.sin(t - lag), 0.0, amp * 0.65 * math.cos(t * 2.0 - lag))
            pbones[name].keyframe_insert(data_path="rotation_euler", frame=frame)
        for idx, name in enumerate(("Branch_1", "Branch_2", "Branch_3", "Branch_4")):
            lag = idx * 0.75 + 0.4
            amp = math.radians(2.2 + idx * 1.1)
            pbones[name].rotation_euler = (amp * math.sin(t * 2.0 - lag), amp * 0.7 * math.cos(t - lag), 0.0)
            pbones[name].keyframe_insert(data_path="rotation_euler", frame=frame)
        for pb in pbones:
            pb.keyframe_insert(data_path="scale", frame=frame)
    push_to_nla(act, "wind_sway")
    reset_pose()


def export_glb(glb_path: Path) -> None:
    bpy.ops.object.select_all(action="SELECT")
    kwargs = {
        "filepath": str(glb_path),
        "export_format": "GLB",
        "use_selection": True,
        "export_apply": False,
        "export_texcoords": True,
        "export_normals": True,
        "export_tangents": False,
        "export_materials": "EXPORT",
        "export_image_format": "AUTO",
        "export_skins": True,
        "export_morph": True,
        "export_morph_normal": False,
        "export_animations": True,
        "export_nla_strips": True,
        "export_animation_mode": "NLA_TRACKS",
        "export_optimize_animation_size": True,
    }
    op_props = bpy.ops.export_scene.gltf.get_rna_type().properties.keys()
    if "export_vertex_color" in op_props:
        kwargs["export_vertex_color"] = "MATERIAL"
    elif "export_colors" in op_props:
        kwargs["export_colors"] = True
    if "export_image_quality" in op_props:
        kwargs["export_image_quality"] = 88
    filtered = {k: v for k, v in kwargs.items() if k in op_props}
    bpy.ops.export_scene.gltf(**filtered)


def hemp_inventory(blend_path: Path) -> dict:
    """Record provenance facts about the CC0 hemp_bs.blend without copying any data."""
    info = {"file": blend_path.name, "license": "CC0 1.0 Universal (BlendSwap #84220)", "exists": blend_path.is_file()}
    if not blend_path.is_file():
        return info
    try:
        with bpy.data.libraries.load(str(blend_path), link=False) as (data_from, _data_to):
            info["objects"] = sorted(data_from.objects)[:40]
            info["armatures"] = sorted(data_from.armatures)
            info["meshes"] = sorted(data_from.meshes)
            info["actions"] = sorted(data_from.actions)
    except Exception as exc:  # pragma: no cover - optional provenance info
        info["error"] = f"{type(exc).__name__}: {exc}"
    return info


def render_preview(arm: bpy.types.Object, out_path: Path) -> bool:
    """Render three grow_cycle stages (seedling / late veg / ripe bloom) into one PNG."""
    scene = bpy.context.scene
    scene.render.engine = "CYCLES"
    scene.cycles.device = "CPU"
    scene.cycles.samples = 24
    scene.render.resolution_x = 420
    scene.render.resolution_y = 620
    scene.render.resolution_percentage = 100
    scene.render.image_settings.file_format = "PNG"
    scene.view_settings.view_transform = "Standard"
    world = bpy.data.worlds.new("PreviewWorld")
    scene.world = world
    world.use_nodes = True
    bg = world.node_tree.nodes.get("Background")
    if bg:
        bg.inputs[0].default_value = (0.86, 0.90, 0.86, 1.0)
        bg.inputs[1].default_value = 0.85

    cam_data = bpy.data.cameras.new("PreviewCam")
    cam = bpy.data.objects.new("PreviewCam", cam_data)
    scene.collection.objects.link(cam)
    cam.rotation_euler = (Vector((0.0, 0.0, 0.62)) - cam.location).to_track_quat("-Z", "Y").to_euler()
    cam_data.lens = 46
    scene.camera = cam

    sun_data = bpy.data.lights.new("PreviewSun", type="SUN")
    sun_data.energy = 3.2
    sun = bpy.data.objects.new("PreviewSun", sun_data)
    scene.collection.objects.link(sun)
    sun.rotation_euler = Euler((math.radians(52.0), 0.0, math.radians(-35.0)), "XYZ")
    fill_data = bpy.data.lights.new("PreviewFill", type="AREA")
    fill_data.energy = 60.0
    fill_data.size = 3.0
    fill = bpy.data.objects.new("PreviewFill", fill_data)
    scene.collection.objects.link(fill)
    fill.location = (1.8, -1.6, 1.6)
    fill.rotation_euler = (Vector((0.0, 0.0, 0.62)) - fill.location).to_track_quat("-Z", "Y").to_euler()

    tracks = {t.name: t for t in arm.animation_data.nla_tracks}
    for name, tr in tracks.items():
        tr.mute = name != "grow_cycle"
    tmp_dir = out_path.parent / "_preview_tmp"
    tmp_dir.mkdir(parents=True, exist_ok=True)
    stages = [(0.105, "seedling"), (0.64, "late_veg"), (0.965, "ripe_bloom")]
    panel_paths = []
    for prog, label in stages:
        if label == "seedling":
            cam.location = (0.0, -2.35, 0.34)
            cam.rotation_euler = (Vector((0.0, 0.0, 0.10)) - cam.location).to_track_quat("-Z", "Y").to_euler()
            cam_data.lens = 150
        else:
            cam.location = (0.0, -2.10, 1.00)
            cam.rotation_euler = (Vector((0.0, 0.0, 0.68)) - cam.location).to_track_quat("-Z", "Y").to_euler()
            cam_data.lens = 42
        scene.frame_set(int(round(prog * 120.0)))
        panel = tmp_dir / f"panel_{label}.png"
        scene.render.filepath = str(panel)
        bpy.ops.render.render(write_still=True)
        panel_paths.append(panel)
    for tr in tracks.values():
        tr.mute = False
    scene.frame_set(0)
    bpy.data.objects.remove(cam, do_unlink=True)
    bpy.data.objects.remove(sun, do_unlink=True)
    bpy.data.objects.remove(fill, do_unlink=True)

    compose = (
        "import sys\n"
        "from PIL import Image, ImageDraw\n"
        "paths, out = sys.argv[1:4], sys.argv[4]\n"
        "labels = ['Seedling (seed_t1_04)', 'Late vegetation', 'Ripe bloom (White Widow)']\n"
        "ims = [Image.open(p).convert('RGB') for p in paths]\n"
        "w, h = ims[0].size\n"
        "sheet = Image.new('RGB', (w * len(ims), h + 34), (24, 30, 26))\n"
        "d = ImageDraw.Draw(sheet)\n"
        "for i, (im, lab) in enumerate(zip(ims, labels)):\n"
        "    sheet.paste(im, (i * w, 34))\n"
        "    d.text((i * w + 10, 10), lab, fill=(235, 240, 230))\n"
        "sheet.save(out)\n"
    )
    try:
        from PIL import Image, ImageDraw  # type: ignore

        ims = [Image.open(p).convert("RGB") for p in panel_paths]
        w, h = ims[0].size
        sheet = Image.new("RGB", (w * len(ims), h + 34), (24, 30, 26))
        d = ImageDraw.Draw(sheet)
        labels = ["Seedling (seed_t1_04)", "Late vegetation", "Ripe bloom (White Widow)"]
        for i, (im, lab) in enumerate(zip(ims, labels)):
            sheet.paste(im, (i * w, 34))
            d.text((i * w + 10, 10), lab, fill=(235, 240, 230))
        out_path.parent.mkdir(parents=True, exist_ok=True)
        sheet.save(out_path)
    except Exception:
        try:
            subprocess.run(["python3", "-c", compose, *(str(p) for p in panel_paths), str(out_path)], check=True)
        except Exception as exc:  # pragma: no cover
            print(f"[preview] PIL compose failed: {exc}")
            return False
    for p in panel_paths:
        try:
            p.unlink()
        except OSError:
            pass
    try:
        tmp_dir.rmdir()
    except OSError:
        pass
    return out_path.is_file()


def main() -> None:
    args = parse_args()
    out_dir = Path(args.output_dir)
    out_dir.mkdir(parents=True, exist_ok=True)
    glb_path = out_dir / "hero_cannabis_v1.glb"
    mask_webp = out_dir / "plant_symptom_mask.webp"
    report_path = out_dir / "hero_plant_report.json"
    work_tmp = out_dir / "_tmp_hero_plant"
    work_tmp.mkdir(parents=True, exist_ok=True)

    bpy.ops.wm.read_factory_settings(use_empty=True)
    bpy.context.scene.render.fps = 24

    # 1. Own comic atlas + symptom mask
    atlas = paint_atlas(args.atlas_size, seed=args.seed)
    atlas_png = work_tmp / "hero_comic_atlas.png"
    save_image_datablock("HeroComicAtlasSrc", atlas, atlas_png, alpha=False)
    mask_rgba = paint_mask(args.mask_size)
    mask_png = work_tmp / "plant_symptom_mask.png"
    save_image_datablock("HeroSymptomMaskSrc", mask_rgba, mask_png, raw_srgb=True, alpha=True)
    mask_ok = convert_png_to_webp(mask_png, mask_webp)
    if not mask_ok:
        mask_webp = out_dir / "plant_symptom_mask.png"
        if mask_png != mask_webp:
            mask_png.replace(mask_webp)

    # 2. Geometry, material, vertex colors, morph targets, rig, clips
    mat = build_material(atlas_png)
    b, buds_spec, _z_top = build_plant_mesh(seed=args.seed)
    hero = create_mesh_object(b, mat)
    min_z = min(v.co.z for v in hero.data.vertices)
    if abs(min_z) > 1e-5:
        for v in hero.data.vertices:
            v.co.z -= min_z
        buds_spec = [(c - Vector((0, 0, min_z)), a, r, l, t) for c, a, r, l, t in buds_spec]
    max_z = max(v.co.z for v in hero.data.vertices)
    add_vertex_colors_shape_keys(hero, b, buds_spec, max_z)
    arm = build_rig(hero, b, buds_spec, max_z)
    bake_animations(arm, max_z)

    # 3. Export GLB + report
    export_glb(glb_path)
    tri_count = sum(max(0, len(p.vertices) - 2) for p in hero.data.polygons)
    report = {
        "glb_path": str(glb_path),
        "glb_bytes": glb_path.stat().st_size,
        "glb_mb": round(glb_path.stat().st_size / (1024 * 1024), 3),
        "mask_path": str(mask_webp),
        "mask_bytes": mask_webp.stat().st_size,
        "vertices": len(hero.data.vertices),
        "triangles": tri_count,
        "bones": [bone.name for bone in arm.data.bones],
        "shape_keys": [k.name for k in hero.data.shape_keys.key_blocks],
        "animations": [t.name for t in arm.animation_data.nla_tracks],
        "height_m": round(max_z, 4),
        "bud_centers": [[round(c.x, 4), round(c.y, 4), round(c.z, 4)] for c, _, _, _, _ in buds_spec],
        "atlas_size": args.atlas_size,
        "mask_size": args.mask_size,
        "sources": {
            "geometry": "own procedural (tools/plant_factory/build_hero_plant.py)",
            "texture": "own comic atlas (numpy painted, 100% original)",
            "reference": "hemp_bs.blend (CC0 1.0, BlendSwap #84220) posture/wind reference only",
            "sativa_plant_mods": "not used (D-085)",
        },
        "hemp_reference_inventory": hemp_inventory(Path(args.hemp_blend)) if args.hemp_blend else None,
        "blender_version": bpy.app.version_string,
    }
    if args.preview:
        preview_path = Path(args.preview)
        report["preview_path"] = str(preview_path)
        report["preview_ok"] = render_preview(arm, preview_path)
    report_path.write_text(json.dumps(report, indent=2) + "\n", encoding="utf-8")
    for tmp_file in (atlas_png, mask_png):
        if tmp_file.exists():
            try:
                tmp_file.unlink()
            except OSError:
                pass
    try:
        work_tmp.rmdir()
    except OSError:
        pass
    print("HERO_PLANT_BUILD_OK:", json.dumps({k: report[k] for k in ("glb_mb", "vertices", "triangles", "height_m", "mask_path")}))


if __name__ == "__main__":
    main()
