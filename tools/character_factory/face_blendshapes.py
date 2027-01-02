#!/usr/bin/env python3
"""Reusable facial shape-key definitions and GLB morph-target export helpers.

Vertex deltas are supplied by a character-specific fitting step. This module
intentionally does not assume a shared face topology or vertex-index layout.
"""
from __future__ import annotations

from dataclasses import dataclass
import math
from pathlib import Path
from typing import Mapping, Sequence


@dataclass(frozen=True)
class BlendShapeDefinition:
    name: str
    group: str


BLENDSHAPES = (
    BlendShapeDefinition("viseme_A", "viseme"),
    BlendShapeDefinition("viseme_E", "viseme"),
    BlendShapeDefinition("viseme_I", "viseme"),
    BlendShapeDefinition("viseme_O", "viseme"),
    BlendShapeDefinition("viseme_U", "viseme"),
    BlendShapeDefinition("viseme_M", "viseme"),
    BlendShapeDefinition("blink_left", "eyelid"),
    BlendShapeDefinition("blink_right", "eyelid"),
    BlendShapeDefinition("smile", "mouth"),
    BlendShapeDefinition("brow_raise_left", "brow"),
    BlendShapeDefinition("brow_raise_right", "brow"),
    BlendShapeDefinition("brow_furrow", "brow"),
)
SHAPE_NAMES = tuple(item.name for item in BLENDSHAPES)

# Face landmark fractions inside the F1 face bounds (0 = chin, 1 = top of face box).
FACE_MOUTH_FZ = 0.24
FACE_EYE_FZ = 0.56
FACE_BROW_FZ = 0.68
FACE_EYE_FX = 0.22
FACE_MOUTH_RX = 0.26
FACE_MOUTH_RZ = 0.11
# Viseme profile: (jaw/lip opening in face heights, corner widen in face widths).
# Positive opens the mouth (lower lip down, upper lip up); negative presses the lips together.
VISEME_PROFILES = {
    "viseme_A": (0.075, 0.020),
    "viseme_E": (0.040, 0.045),
    "viseme_I": (0.025, 0.060),
    "viseme_O": (0.060, -0.030),
    "viseme_U": (0.035, -0.050),
    "viseme_M": (-0.012, 0.000),
}


def _falloff(r: float) -> float:
    if r >= 1.0:
        return 0.0
    return 0.5 * (1.0 + math.cos(math.pi * max(0.0, r)))


def _mouth_weight(fx: float, fz: float) -> float:
    return _falloff(math.sqrt((fx / FACE_MOUTH_RX) ** 2 + ((fz - FACE_MOUTH_FZ) / FACE_MOUTH_RZ) ** 2))


def _smile_weight(fx: float, fz: float) -> float:
    return _falloff(math.sqrt((fx / 0.34) ** 2 + ((fz - FACE_MOUTH_FZ) / 0.14) ** 2))


def _eye_weight(fx: float, fz: float, side: float) -> float:
    if fz < FACE_EYE_FZ - 0.03:
        return 0.0
    return _falloff(math.sqrt(((fx - FACE_EYE_FX * side) / 0.11) ** 2 + ((fz - FACE_EYE_FZ) / 0.09) ** 2))


def _brow_weight(fx: float, fz: float, side: float) -> float:
    return _falloff(math.sqrt(((fx - FACE_EYE_FX * side) / 0.15) ** 2 + ((fz - FACE_BROW_FZ) / 0.06) ** 2))


def fit_face_blendshapes(
    vertices: Sequence[Sequence[float]],
    face_bounds: Mapping[str, float],
    *,
    max_y: float | None = None,
    normals: Sequence[Sequence[float]] | None = None,
    max_ny: float | None = None,
) -> dict[str, dict[int, tuple[float, float, float]]]:
    """Fit sparse vertex deltas for all facial shape keys on one frontal face region.

    `vertices` and `face_bounds` share one coordinate system (mesh meters, z up, facing -Y).
    `max_y` optionally skips vertices behind the front half (y > max_y); `normals` with
    `max_ny` skips vertices whose normal points away from the front (normal.y > max_ny).
    Returns only shapes that affect at least one vertex.
    """
    x_min, x_max = float(face_bounds["x_min"]), float(face_bounds["x_max"])
    z_min, z_max = float(face_bounds["z_min"]), float(face_bounds["z_max"])
    width, height = x_max - x_min, z_max - z_min
    if width <= 0.0 or height <= 0.0:
        raise ValueError("face_bounds must have positive width and height")
    if normals is not None and len(normals) != len(vertices):
        raise ValueError("normals must match the vertex count")
    center_x = 0.5 * (x_min + x_max)
    points: list[tuple[int, float, float]] = []
    for idx, raw in enumerate(vertices):
        if len(raw) < 3:
            raise ValueError("each vertex must have three components")
        x, y, z = float(raw[0]), float(raw[1]), float(raw[2])
        if max_y is not None and y > float(max_y):
            continue
        if normals is not None and max_ny is not None:
            if len(normals[idx]) < 3:
                raise ValueError("each normal must have three components")
            if float(normals[idx][1]) > float(max_ny):
                continue
        if not (x_min <= x <= x_max and z_min <= z <= z_max):
            continue
        points.append((idx, (x - center_x) / width, (z - z_min) / height))
    if not points:
        raise ValueError("no vertices inside face_bounds")

    deltas: dict[str, dict[int, tuple[float, float, float]]] = {name: {} for name in SHAPE_NAMES}

    def _side_sign(fx: float) -> float:
        return 1.0 if fx > 0.0 else (-1.0 if fx < 0.0 else 0.0)

    def _region_points(
        center_fx: float, center_fz: float, rx: float, rz: float, side: float | None = None
    ) -> list[tuple[int, float, float, float]]:
        """Strict ellipse weights; if the low-poly mesh has < 3 verts there, use nearest verts."""
        strict: list[tuple[int, float, float, float]] = []
        for idx, fx, fz in points:
            if side is not None and ((side < 0.0 and fx >= 0.0) or (side > 0.0 and fx <= 0.0)):
                continue
            w = _falloff(math.sqrt(((fx - center_fx) / rx) ** 2 + ((fz - center_fz) / rz) ** 2))
            if side is not None and fz < FACE_EYE_FZ - 0.03:
                w = 0.0
            if w > 0.0:
                strict.append((idx, fx, fz, w))
        if len(strict) >= 3 and max(item[3] for item in strict) >= 0.2:
            return strict
        candidates: list[tuple[float, int, float, float]] = []
        for idx, fx, fz in points:
            if side is not None and ((side < 0.0 and fx >= 0.0) or (side > 0.0 and fx <= 0.0)):
                continue
            if side is not None and fz < FACE_EYE_FZ - 0.03:
                continue
            d = math.sqrt(((fx - center_fx) / rx) ** 2 + ((fz - center_fz) / rz) ** 2)
            candidates.append((d, idx, fx, fz))
        candidates.sort(key=lambda item: (item[0], item[1]))
        chosen = candidates[:12]
        if not chosen:
            return []
        dmax = max(item[0] for item in chosen) or 1.0
        return [
            (idx, fx, fz, _falloff(min(1.0, d / dmax * 0.6))) for d, idx, fx, fz in chosen
        ]

    mouth_pts = _region_points(0.0, FACE_MOUTH_FZ, FACE_MOUTH_RX, FACE_MOUTH_RZ)
    smile_pts = _region_points(0.0, FACE_MOUTH_FZ, 0.34, 0.14)
    eye_pts = {-1.0: _region_points(-FACE_EYE_FX, FACE_EYE_FZ, 0.11, 0.09, -1.0),
               1.0: _region_points(FACE_EYE_FX, FACE_EYE_FZ, 0.11, 0.09, 1.0)}
    brow_pts = {-1.0: _region_points(-FACE_EYE_FX, FACE_BROW_FZ, 0.15, 0.06, -1.0),
                1.0: _region_points(FACE_EYE_FX, FACE_BROW_FZ, 0.15, 0.06, 1.0)}

    for idx, fx, fz, weight in mouth_pts:
        sign_x = _side_sign(fx)
        lower_dir = -1.0 if fz <= FACE_MOUTH_FZ else 0.35
        for name, (open_h, widen) in VISEME_PROFILES.items():
            dx = widen * width * sign_x * weight
            dz = open_h * height * weight * lower_dir
            if abs(dx) > 1e-6 or abs(dz) > 1e-6:
                deltas[name][idx] = (dx, 0.0, dz)
    for idx, fx, fz, weight in smile_pts:
        sign_x = _side_sign(fx)
        dx = 0.055 * width * sign_x * weight
        dz = 0.030 * height * weight * (1.0 if fz >= FACE_MOUTH_FZ else 0.35)
        if abs(dx) > 1e-6 or abs(dz) > 1e-6:
            deltas["smile"][idx] = (dx, 0.0, dz)
    for side, blink_name, raise_name in ((-1.0, "blink_left", "brow_raise_left"), (1.0, "blink_right", "brow_raise_right")):
        for idx, fx, fz, weight in eye_pts[side]:
            deltas[blink_name][idx] = (0.0, 0.0, -0.050 * height * weight)
        for idx, fx, fz, weight in brow_pts[side]:
            sign_x = _side_sign(fx)
            deltas[raise_name][idx] = (0.0, 0.0, 0.050 * height * weight)
            deltas["brow_furrow"][idx] = (-0.040 * width * sign_x * weight, 0.0, -0.025 * height * weight)

    return {name: values for name, values in deltas.items() if values}


def apply_face_blendshapes(
    obj,
    face_bounds: Mapping[str, float],
    *,
    max_y: float | None = None,
    max_ny: float | None = -0.15,
) -> tuple[str, ...]:
    """Fit and create facial shape keys on a Blender mesh inside the given face bounds.

    By default only vertices whose world normal points to the front (-Y, normal.y <= max_ny)
    are moved, so the back of the head and hair stay untouched.
    """
    try:
        import bpy  # noqa: F401
        from mathutils import Vector  # type: ignore
    except ImportError as exc:
        raise RuntimeError("Facial blendshapes require Blender's Python runtime") from exc
    if obj is None or getattr(obj, "type", None) != "MESH":
        raise TypeError("obj must be a Blender mesh object")
    matrix = obj.matrix_world
    normal_matrix = matrix.to_3x3().inverted().transposed()
    world_verts = [tuple(matrix @ v.co) for v in obj.data.vertices]
    world_normals = [tuple((normal_matrix @ v.normal).normalized()) for v in obj.data.vertices]
    world_deltas = fit_face_blendshapes(
        world_verts, face_bounds, max_y=max_y, normals=world_normals, max_ny=max_ny
    )
    inverse = matrix.inverted().to_3x3()
    local_deltas = {
        name: {idx: tuple(inverse @ Vector(delta)) for idx, delta in values.items()}
        for name, values in world_deltas.items()
    }
    return create_shape_keys(obj, local_deltas)


def validate_deltas(
    deltas: Mapping[str, Mapping[int, Sequence[float]]], vertex_count: int
) -> dict[str, dict[int, tuple[float, float, float]]]:
    """Validate sparse per-shape vertex displacement vectors."""
    if vertex_count < 1:
        raise ValueError("mesh must contain at least one vertex")
    unknown = sorted(set(deltas) - set(SHAPE_NAMES))
    if unknown:
        raise ValueError(f"unknown blendshape(s): {', '.join(unknown)}")
    result: dict[str, dict[int, tuple[float, float, float]]] = {}
    for shape_name, vertices in deltas.items():
        if not isinstance(vertices, Mapping):
            raise TypeError(f"{shape_name}: vertex deltas must be a mapping")
        normalized: dict[int, tuple[float, float, float]] = {}
        for index, vector in vertices.items():
            if isinstance(index, bool) or not isinstance(index, int):
                raise TypeError(f"{shape_name}: vertex index must be an integer")
            if index < 0 or index >= vertex_count:
                raise ValueError(f"{shape_name}: vertex index {index} out of range")
            if len(vector) != 3:
                raise ValueError(f"{shape_name}: each delta must have three components")
            xyz = tuple(float(component) for component in vector)
            if not all(math.isfinite(component) for component in xyz):
                raise ValueError(f"{shape_name}: delta components must be finite")
            normalized[index] = xyz
        if not normalized:
            raise ValueError(f"{shape_name}: at least one vertex delta is required")
        result[shape_name] = normalized
    if not result:
        raise ValueError("at least one blendshape delta set is required")
    return result


def create_shape_keys(obj, deltas: Mapping[str, Mapping[int, Sequence[float]]]) -> tuple[str, ...]:
    """Create Blender shape keys from sparse, character-specific vertex deltas."""
    if obj is None or getattr(obj, "type", None) != "MESH":
        raise TypeError("obj must be a Blender mesh object")
    mesh = obj.data
    normalized = validate_deltas(deltas, len(mesh.vertices))
    basis = mesh.shape_keys.key_blocks.get("Basis") if mesh.shape_keys else None
    if basis is None:
        basis = obj.shape_key_add(name="Basis", from_mix=False)
    created = []
    for definition in BLENDSHAPES:
        if definition.name not in normalized:
            continue
        key = obj.shape_key_add(name=definition.name, from_mix=False)
        for index, delta in normalized[definition.name].items():
            source = basis.data[index].co
            key.data[index].co = tuple(source[axis] + delta[axis] for axis in range(3))
        created.append(definition.name)
    return tuple(created)


def export_glb(obj, output_path: str | Path) -> Path:
    """Export the selected mesh as GLB with glTF morph targets enabled."""
    try:
        import bpy
    except ImportError as exc:
        raise RuntimeError("GLB export requires Blender's Python runtime") from exc
    path = Path(output_path)
    if path.suffix.lower() != ".glb":
        raise ValueError("output_path must end in .glb")
    path.parent.mkdir(parents=True, exist_ok=True)
    bpy.ops.object.select_all(action="DESELECT")
    obj.select_set(True)
    bpy.context.view_layer.objects.active = obj
    result = bpy.ops.export_scene.gltf(
        filepath=str(path),
        export_format="GLB",
        export_morph=True,
        use_selection=True,
    )
    if "FINISHED" not in result or not path.is_file():
        raise RuntimeError(f"Blender GLB export failed: {result}")
    return path
