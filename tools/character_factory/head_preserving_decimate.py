#!/usr/bin/env python3
"""Head-preserving decimation helper (D3D-FACE-03).

The head band keeps a larger share of the triangle budget than a uniform collapse would give
it, so facial topology stays dense enough for the frontal face projection. Works in Blender
headless; the pure split logic lives in face_projection_geometry.split_head_protect_indices.
"""
from __future__ import annotations

import bpy

from face_projection_geometry import HEAD_PROTECT_FRAC, split_head_protect_indices

HEAD_TRIS_SHARE = 0.40


def _tri_count(obj: bpy.types.Object) -> int:
    depsgraph = bpy.context.evaluated_depsgraph_get()
    eval_obj = obj.evaluated_get(depsgraph)
    mesh = eval_obj.to_mesh()
    mesh.calc_loop_triangles()
    count = len(mesh.loop_triangles)
    eval_obj.to_mesh_clear()
    return count


def _decimate_to(obj: bpy.types.Object, budget: int) -> tuple[int, int]:
    before = _tri_count(obj)
    if before <= budget:
        return before, before
    mod = obj.modifiers.new(name="HeadShareDecimate", type="DECIMATE")
    mod.decimate_type = "COLLAPSE"
    mod.ratio = max(0.01, min(1.0, float(budget) / float(before)))
    mod.use_collapse_triangulate = True
    bpy.ops.object.select_all(action="DESELECT")
    obj.select_set(True)
    bpy.context.view_layer.objects.active = obj
    bpy.ops.object.modifier_apply(modifier=mod.name)
    return before, _tri_count(obj)


def decimate_preserving_head(
    obj: bpy.types.Object,
    target_tris: int,
    protect_frac: float = HEAD_PROTECT_FRAC,
    head_share: float = HEAD_TRIS_SHARE,
) -> dict:
    """Decimate the mesh to `target_tris`; the head band above `protect_frac` gets `head_share`."""
    if target_tris <= 0:
        raise ValueError("target_tris must be positive")
    if not (0.0 < head_share < 1.0):
        raise ValueError("head_share must be in (0, 1)")
    mat_w = obj.matrix_world
    zs = [(mat_w @ v.co).z for v in obj.data.vertices]
    body_idx, head_idx = split_head_protect_indices(zs, min(zs), max(zs), protect_frac)
    total_before = _tri_count(obj)
    info: dict = {
        "band_frac": float(protect_frac),
        "head_share": float(head_share),
        "tris_before": total_before,
        "head_vertices": len(head_idx),
        "body_vertices": len(body_idx),
    }
    if total_before <= target_tris or not body_idx or not head_idx:
        info["tris_after"] = total_before
        info["split"] = False
        return info

    bpy.ops.object.select_all(action="DESELECT")
    obj.select_set(True)
    bpy.context.view_layer.objects.active = obj
    bpy.ops.object.mode_set(mode="EDIT")
    bpy.ops.mesh.select_mode(type="VERT")
    bpy.ops.mesh.select_all(action="DESELECT")
    bpy.ops.object.mode_set(mode="OBJECT")
    for idx in head_idx:
        obj.data.vertices[idx].select = True
    before_objs = set(bpy.data.objects)
    bpy.ops.object.mode_set(mode="EDIT")
    bpy.ops.mesh.separate(type="SELECTED")
    bpy.ops.object.mode_set(mode="OBJECT")
    new_objs = [o for o in bpy.data.objects if o not in before_objs]
    if not new_objs:
        raise RuntimeError("Head separation failed: no new object created.")
    head = new_objs[0]
    body = obj

    head_budget = max(64, int(round(target_tris * head_share)))
    head_tris_raw = _tri_count(head)
    if head_tris_raw <= head_budget:
        head_budget = head_tris_raw
    body_budget = max(64, int(target_tris) - head_budget)
    body_tris_raw = _tri_count(body)
    if body_tris_raw <= body_budget:
        body_budget = body_tris_raw
        head_budget = max(64, int(target_tris) - body_budget)

    head_before, head_after = _decimate_to(head, head_budget)
    body_before, body_after = _decimate_to(body, body_budget)

    bpy.ops.object.select_all(action="DESELECT")
    head.select_set(True)
    body.select_set(True)
    bpy.context.view_layer.objects.active = body
    bpy.ops.object.join()
    info.update(
        {
            "split": True,
            "head_tris_before": head_before,
            "head_tris_after": head_after,
            "body_tris_before": body_before,
            "body_tris_after": body_after,
            "tris_after": _tri_count(body),
            "head_vertices_preserved": len(head_idx),
        }
    )
    return info
