#!/usr/bin/env python3
"""Pure-Python animation helpers for the 22-bone rig (D3D-ANIM-01).

No bpy / mathutils imports: quaternion sign continuity ("make_compatible"),
arm twist angle and the analytic two-bone leg IK are unit-testable with plain python3.
"""
from __future__ import annotations

import math
from typing import Sequence

Vec3 = tuple[float, float, float]
Quat = tuple[float, float, float, float]


def _dot(a: Sequence[float], b: Sequence[float]) -> float:
    return sum(x * y for x, y in zip(a, b))


def _sub(a: Sequence[float], b: Sequence[float]) -> Vec3:
    return (a[0] - b[0], a[1] - b[1], a[2] - b[2])


def _add(a: Sequence[float], b: Sequence[float]) -> Vec3:
    return (a[0] + b[0], a[1] + b[1], a[2] + b[2])


def _mul(a: Sequence[float], s: float) -> Vec3:
    return (a[0] * s, a[1] * s, a[2] * s)


def _cross(a: Sequence[float], b: Sequence[float]) -> Vec3:
    return (
        a[1] * b[2] - a[2] * b[1],
        a[2] * b[0] - a[0] * b[2],
        a[0] * b[1] - a[1] * b[0],
    )


def _len(a: Sequence[float]) -> float:
    return math.sqrt(_dot(a, a))


def _norm(a: Sequence[float]) -> Vec3 | None:
    length = _len(a)
    if length < 1e-9:
        return None
    return (a[0] / length, a[1] / length, a[2] / length)


def quat_compatible(previous: Quat | None, current: Quat) -> Quat:
    """Flip the quaternion sign when it lies in the opposite hemisphere (no sign jumps)."""
    if len(current) != 4:
        raise ValueError("quaternion must have four components")
    if previous is None:
        return (float(current[0]), float(current[1]), float(current[2]), float(current[3]))
    if len(previous) != 4:
        raise ValueError("previous quaternion must have four components")
    flip = _dot(previous, current) < 0.0
    sign = -1.0 if flip else 1.0
    return (sign * float(current[0]), sign * float(current[1]), sign * float(current[2]), sign * float(current[3]))


def twist_angle(axis: Sequence[float], ref_a: Sequence[float], ref_b: Sequence[float]) -> float:
    """Twist angle around `axis` that rotates projected `ref_a` onto projected `ref_b`."""
    unit_axis = _norm(axis)
    if unit_axis is None:
        raise ValueError("axis must not be zero")
    proj_a = _norm(_sub(ref_a, _mul(unit_axis, _dot(ref_a, unit_axis))))
    proj_b = _norm(_sub(ref_b, _mul(unit_axis, _dot(ref_b, unit_axis))))
    if proj_a is None or proj_b is None:
        return 0.0
    sin_part = _dot(_cross(proj_a, proj_b), unit_axis)
    cos_part = _dot(proj_a, proj_b)
    return math.atan2(sin_part, cos_part)


def solve_two_bone_ik(
    hip: Sequence[float],
    knee: Sequence[float],
    ankle: Sequence[float],
    target: Sequence[float],
) -> tuple[Vec3, Vec3]:
    """Analytic two-bone IK: returns (new_knee, new_ankle) reaching `target` from `hip`."""
    hip_v, knee_v, ankle_v, target_v = (
        (float(p[0]), float(p[1]), float(p[2])) for p in (hip, knee, ankle, target)
    )
    l1 = _len(_sub(knee_v, hip_v))
    l2 = _len(_sub(ankle_v, knee_v))
    if l1 < 1e-6 or l2 < 1e-6:
        raise ValueError("leg bones must have positive length")
    to_target = _sub(target_v, hip_v)
    distance = _len(to_target)
    if distance < 1e-6:
        raise ValueError("target must not coincide with the hip")
    unit = _mul(to_target, 1.0 / distance)
    clamped = max(abs(l1 - l2) + 1e-4, min(l1 + l2 - 1e-4, distance))
    along = (l1 * l1 - l2 * l2 + clamped * clamped) / (2.0 * clamped)
    height = math.sqrt(max(0.0, l1 * l1 - along * along))
    knee_vec = _sub(knee_v, hip_v)
    bend = _sub(knee_vec, _mul(unit, _dot(knee_vec, unit)))
    bend_dir = _norm(bend)
    if bend_dir is None:
        bend_dir = (0.0, -1.0, 0.0)
    new_knee = _add(_add(hip_v, _mul(unit, along)), _mul(bend_dir, height))
    new_ankle = _add(hip_v, _mul(unit, clamped))
    return new_knee, new_ankle
