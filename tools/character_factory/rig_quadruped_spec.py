"""Pure spec helpers for the dedicated quadruped rig (D3D-PET-01 / D3D-QUAD-02).

NEVER used by the 22-bone humanoid rig. All sizes are fractions of the
quadruped height (default 0.28 m for c10_katze_orange), Z up, front = -Y.
"""

from __future__ import annotations

import math

DEFAULT_HEIGHT_M = 0.28
DEFAULT_FPS = 24
CLIP_NAMES = ("idle", "walk", "sleep")

# (name, parent, head, tail) in fractions of height; head/tail = (x, y, z)
_BONES = [
    ("root", None, (0.0, 0.20, 0.0), (0.0, 0.20, 0.10)),
    ("hips", "root", (0.0, 0.24, 0.55), (0.0, 0.05, 0.60)),
    ("spine", "hips", (0.0, 0.05, 0.60), (0.0, -0.15, 0.62)),
    ("chest", "spine", (0.0, -0.15, 0.62), (0.0, -0.27, 0.63)),
    ("neck", "chest", (0.0, -0.27, 0.63), (0.0, -0.36, 0.72)),
    ("head", "neck", (0.0, -0.36, 0.72), (0.0, -0.47, 0.70)),
    ("jaw", "head", (0.0, -0.40, 0.68), (0.0, -0.47, 0.65)),
    ("ear.L", "head", (0.045, -0.38, 0.79), (0.060, -0.38, 0.92)),
    ("ear.R", "head", (-0.045, -0.38, 0.79), (-0.060, -0.38, 0.92)),
    ("tail.01", "hips", (0.0, 0.25, 0.56), (0.0, 0.37, 0.60)),
    ("tail.02", "tail.01", (0.0, 0.37, 0.60), (0.0, 0.49, 0.68)),
    ("tail.03", "tail.02", (0.0, 0.49, 0.68), (0.0, 0.58, 0.79)),
    ("tail.04", "tail.03", (0.0, 0.58, 0.79), (0.0, 0.62, 0.90)),
    # Front legs (shoulder -> upper -> lower -> paw)
    ("leg_FL_upper", "chest", (0.09, -0.20, 0.58), (0.09, -0.20, 0.31)),
    ("leg_FL_lower", "leg_FL_upper", (0.09, -0.20, 0.31), (0.09, -0.20, 0.07)),
    ("leg_FL_paw", "leg_FL_lower", (0.09, -0.20, 0.07), (0.09, -0.27, 0.03)),
    ("leg_FR_upper", "chest", (-0.09, -0.20, 0.58), (-0.09, -0.20, 0.31)),
    ("leg_FR_lower", "leg_FR_upper", (-0.09, -0.20, 0.31), (-0.09, -0.20, 0.07)),
    ("leg_FR_paw", "leg_FR_lower", (-0.09, -0.20, 0.07), (-0.09, -0.27, 0.03)),
    # Hind legs (hip -> upper -> lower -> paw)
    ("leg_BL_upper", "hips", (0.10, 0.22, 0.55), (0.10, 0.24, 0.29)),
    ("leg_BL_lower", "leg_BL_upper", (0.10, 0.24, 0.29), (0.10, 0.22, 0.07)),
    ("leg_BL_paw", "leg_BL_lower", (0.10, 0.22, 0.07), (0.10, 0.15, 0.03)),
    ("leg_BR_upper", "hips", (-0.10, 0.22, 0.55), (-0.10, 0.24, 0.29)),
    ("leg_BR_lower", "leg_BR_upper", (-0.10, 0.24, 0.29), (-0.10, 0.22, 0.07)),
    ("leg_BR_paw", "leg_BR_lower", (-0.10, 0.22, 0.07), (-0.10, 0.15, 0.03)),
]


def quadruped_bone_layout(height_m: float = DEFAULT_HEIGHT_M) -> list[dict]:
    """Return the 25-bone quadruped layout scaled to height_m (Z min = 0)."""
    h = float(height_m)
    if h <= 0:
        raise ValueError("height_m must be positive")
    out = []
    for name, parent, head, tail in _BONES:
        out.append(
            {
                "name": name,
                "parent": parent,
                "head": [round(c * h, 5) for c in head],
                "tail": [round(c * h, 5) for c in tail],
            }
        )
    return out


def _point_segment_distance(p, a, b) -> float:
    ab = [b[i] - a[i] for i in range(3)]
    ap = [p[i] - a[i] for i in range(3)]
    denom = sum(c * c for c in ab)
    t = 0.0 if denom <= 1e-12 else max(0.0, min(1.0, sum(ap[i] * ab[i] for i in range(3)) / denom))
    proj = [a[i] + ab[i] * t for i in range(3)]
    return math.sqrt(sum((p[i] - proj[i]) ** 2 for i in range(3)))


def assign_vertex_bone(point, layout: list[dict]) -> str:
    """Nearest bone (segment distance) for a vertex in the same space as layout coordinates."""
    best_name = layout[0]["name"]
    best_d = None
    for bone in layout:
        d = _point_segment_distance(point, bone["head"], bone["tail"])
        if best_d is None or d < best_d:
            best_d = d
            best_name = bone["name"]
    return best_name


def clip_pose(clip: str, frame: int, fps: int = DEFAULT_FPS) -> dict[str, tuple[float, float, float]]:
    """Euler rotation deltas (radians, XYZ) per bone for a clip frame (procedural loops)."""
    if clip not in CLIP_NAMES:
        raise ValueError(f"Unknown quadruped clip '{clip}' (valid: {', '.join(CLIP_NAMES)})")
    t = float(frame) / float(fps)
    pose: dict[str, tuple[float, float, float]] = {}
    if clip == "idle":
        breath = math.sin(2.0 * math.pi * t / 2.5)
        pose["chest"] = (0.025 * breath, 0.0, 0.0)
        pose["head"] = (-0.04 * breath, 0.05 * math.sin(2.0 * math.pi * t / 2.5), 0.0)
        pose["tail.02"] = (0.0, 0.0, 0.10 * math.sin(2.0 * math.pi * t / 2.5))
        pose["ear.L"] = (0.0, 0.0, 0.08 * math.sin(2.0 * math.pi * t / 1.25))
        pose["ear.R"] = (0.0, 0.0, -0.08 * math.sin(2.0 * math.pi * t / 1.25))
        return pose
    if clip == "walk":
        phase = 2.0 * math.pi * t / 1.0
        swing_front = 0.42 * math.sin(phase)
        swing_hind = 0.42 * math.sin(phase)
        # Diagonal pairs: FL with BR, FR with BL (opposite phase).
        pose["leg_FL_upper"] = (swing_front, 0.0, 0.0)
        pose["leg_BR_upper"] = (swing_front * 0.9, 0.0, 0.0)
        pose["leg_FR_upper"] = (-swing_front, 0.0, 0.0)
        pose["leg_BL_upper"] = (-swing_hind * 0.9, 0.0, 0.0)
        pose["leg_FL_lower"] = (max(0.0, -swing_front) * 0.8, 0.0, 0.0)
        pose["leg_BR_lower"] = (max(0.0, -swing_front) * 0.7, 0.0, 0.0)
        pose["leg_FR_lower"] = (max(0.0, swing_front) * 0.8, 0.0, 0.0)
        pose["leg_BL_lower"] = (max(0.0, swing_front) * 0.7, 0.0, 0.0)
        pose["tail.01"] = (0.0, 0.0, 0.18 * math.sin(phase * 0.5))
        pose["head"] = (0.03 * math.sin(phase * 2.0), 0.0, 0.0)
        return pose
    # sleep: curled up, slow breathing only
    breath = math.sin(2.0 * math.pi * t / 4.0)
    pose["hips"] = (0.10 + 0.01 * breath, 0.0, 0.0)
    pose["spine"] = (-0.18, 0.0, 0.22)
    pose["neck"] = (-0.35, 0.0, 0.0)
    pose["head"] = (-0.30, 0.25, 0.0)
    pose["ear.L"] = (0.25, 0.0, 0.0)
    pose["ear.R"] = (0.25, 0.0, 0.0)
    for leg in ("leg_FL", "leg_FR", "leg_BL", "leg_BR"):
        pose[f"{leg}_upper"] = (0.75, 0.0, 0.0)
        pose[f"{leg}_lower"] = (-1.15, 0.0, 0.0)
    pose["tail.01"] = (-0.2, 0.0, 0.35)
    pose["tail.02"] = (-0.15, 0.0, 0.35)
    pose["tail.03"] = (-0.1, 0.0, 0.35)
    pose["chest"] = (0.02 * breath, 0.0, 0.0)
    return pose


def clip_frame_count(clip: str, fps: int = DEFAULT_FPS) -> int:
    """Loop length in frames: idle 60 (2.5 s), walk 24 (1.0 s), sleep 96 (4.0 s)."""
    if clip not in CLIP_NAMES:
        raise ValueError(f"Unknown quadruped clip '{clip}'")
    return {"idle": 60, "walk": 24, "sleep": 96}[clip]
