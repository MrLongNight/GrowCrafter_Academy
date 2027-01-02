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
