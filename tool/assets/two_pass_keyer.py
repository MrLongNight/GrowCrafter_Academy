"""Two-pass magenta chroma keying with profile selection and QA diagnostics.

Pass A removes border-connected key pixels and their narrow antialiased edge band.
Pass B removes sufficiently large enclosed key regions and cleans residual key spill
near the silhouette. No AI model or GPU is used.
"""
from __future__ import annotations

import math
import re
from typing import Any

import numpy as np
from PIL import Image
from scipy import ndimage


PROFILE_CONFIGS: dict[str, dict[str, float | int]] = {
    "hard_edge": {
        "inner_offset": 2, "outer_tolerance": 56, "edge_radius": 2,
        "interior_tolerance": 7, "interior_min_pixels": 4,
        "edge_cleanup_radius": 4, "edge_max_alpha": 0.94,
    },
    "soft_edge": {
        "inner_offset": 0, "outer_tolerance": 64, "edge_radius": 3,
        "interior_tolerance": 6, "interior_min_pixels": 6,
        "edge_cleanup_radius": 5, "edge_max_alpha": 0.97,
    },
    "fine_detail": {
        "inner_offset": -2, "outer_tolerance": 50, "edge_radius": 1,
        "interior_tolerance": 5, "interior_min_pixels": 10,
        "edge_cleanup_radius": 2, "edge_max_alpha": 0.90,
    },
    "low_contrast": {
        "inner_offset": -4, "outer_tolerance": 38, "edge_radius": 1,
        "interior_tolerance": 4, "interior_min_pixels": 14,
        "edge_cleanup_radius": 2, "edge_max_alpha": 0.82,
    },
}


def _parse_background(background: str | None) -> tuple[str | None, tuple[int, int, int] | None]:
    if background is None:
        return None, None
    if not isinstance(background, str):
        raise ValueError(f"background must be a string or null, got {type(background).__name__}")
    value = background.strip()
    lowered = value.casefold()
    if lowered.startswith(("black_", "opaque_")):
        return "skip", None
    match = re.fullmatch(r"magenta_#?([0-9a-fA-F]{6})", value, re.IGNORECASE)
    if not match:
        raise ValueError(
            f"Unsupported background directive {background!r}; expected magenta_#RRGGBB, black_*, or opaque_*"
        )
    code = match.group(1)
    return "key", tuple(int(code[index:index + 2], 16) for index in (0, 2, 4))


def _perimeter_magenta(rgb: np.ndarray) -> tuple[int, int, int] | None:
    h, w = rgb.shape[:2]
    border = np.concatenate((rgb[0], rgb[-1], rgb[:, 0], rgb[:, -1]), axis=0).astype(np.int16)
    red, green, blue = border.T
    mask = (red > 115) & (blue > 75) & (green < np.minimum(red, blue) * 0.58)
    if int(mask.sum()) < max(3, math.ceil(len(border) * 0.01)):
        return None
    samples = border[mask]
    return tuple(int(np.median(samples[:, channel])) for channel in range(3))


def _keep_mask(shape: tuple[int, int], regions: Any) -> np.ndarray:
    keep = np.zeros(shape, dtype=bool)
    if regions is None:
        return keep
    if not isinstance(regions, list):
        raise ValueError("keep_magenta_regions must be an array of rectangles")
    height, width = shape
    for index, region in enumerate(regions):
        if not isinstance(region, dict):
            raise ValueError(f"keep_magenta_regions[{index}] must be an object")
        x = region.get("x")
        y = region.get("y")
        w = region.get("width")
        h = region.get("height")
        if any(not isinstance(value, int) or isinstance(value, bool) for value in (x, y, w, h)):
            raise ValueError(f"keep_magenta_regions[{index}] coordinates must be integers")
        if x < 0 or y < 0 or w < 1 or h < 1 or x + w > width or y + h > height:
            raise ValueError(
                f"keep_magenta_regions[{index}] rectangle {(x, y, w, h)} is outside image size {(width, height)}"
            )
        keep[y:y + h, x:x + w] = True
    return keep


def _border_connected(mask: np.ndarray) -> np.ndarray:
    seeds = np.zeros(mask.shape, dtype=bool)
    seeds[0, :] = mask[0, :]
    seeds[-1, :] = mask[-1, :]
    seeds[:, 0] |= mask[:, 0]
    seeds[:, -1] |= mask[:, -1]
    if not seeds.any():
        return np.zeros(mask.shape, dtype=bool)
    return ndimage.binary_propagation(seeds, structure=np.ones((3, 3), dtype=bool), mask=mask)


def _project_alpha(
    rgb: np.ndarray,
    key_rgb: np.ndarray,
    target_mask: np.ndarray,
    foreground_mask: np.ndarray,
    distance: np.ndarray,
    inner: float,
    outer: float,
) -> tuple[np.ndarray, np.ndarray]:
    """Estimate key coverage from the nearest confident local foreground colour."""
    fallback = np.clip((distance[target_mask] - inner) / max(1.0, outer - inner), 0.0, 1.0)
    if not target_mask.any() or not foreground_mask.any():
        return fallback, np.zeros(int(target_mask.sum()), dtype=bool)

    _, nearest = ndimage.distance_transform_edt(
        ~foreground_mask, return_distances=True, return_indices=True
    )
    foreground_rgb = rgb[nearest[0][target_mask], nearest[1][target_mask]]
    foreground_vector = foreground_rgb - key_rgb[None, :]
    observed_vector = rgb[target_mask] - key_rgb[None, :]
    denominator = np.sum(foreground_vector * foreground_vector, axis=1)
    numerator = np.sum(observed_vector * foreground_vector, axis=1)
    alpha = np.divide(numerator, denominator, out=fallback.copy(), where=denominator > 1.0)
    projected = np.clip(alpha, 0.0, 1.0)
    reconstructed = key_rgb[None, :] + projected[:, None] * foreground_vector
    residual = np.linalg.norm(observed_vector - reconstructed, axis=1)
    foreground_length = np.linalg.norm(foreground_vector, axis=1)
    reliable = (denominator > 1.0) & (residual <= np.maximum(18.0, foreground_length * 0.16))
    return projected, reliable


def _choose_profile(
    distance: np.ndarray,
    visible: np.ndarray,
    keep: np.ndarray,
    probe_connected: np.ndarray,
    probe_inner: float,
) -> tuple[str, dict[str, Any]]:
    transition_neighbourhood = ndimage.binary_dilation(probe_connected, iterations=3)
    edge_ring = transition_neighbourhood & ~probe_connected & visible & ~keep
    transition = edge_ring & (distance > probe_inner) & (distance <= 64.0)
    soft_ratio = float(transition.sum() / max(1, edge_ring.sum()))

    object_core = visible & ~transition_neighbourhood & ~keep & (distance > probe_inner)
    if not object_core.any():
        object_core = visible & ~probe_connected & ~keep & (distance > probe_inner)
    contrast_p10 = float(np.percentile(distance[object_core], 10)) if object_core.any() else 0.0
    if contrast_p10 < 48:
        contrast_group = "low"
    elif contrast_p10 < 112:
        contrast_group = "medium"
    else:
        contrast_group = "high"

    object_mask = visible & ~transition_neighbourhood & ~keep & (distance > probe_inner)
    object_area = int(object_mask.sum())
    if object_area:
        eroded = ndimage.binary_erosion(object_mask, structure=np.ones((3, 3), dtype=bool), border_value=0)
        boundary_ratio = float((object_mask & ~eroded).sum() / object_area)
        labels, component_count = ndimage.label(object_mask, structure=np.ones((3, 3), dtype=bool))
    else:
        boundary_ratio = 0.0
        component_count = 0
    detail_grade = "high" if boundary_ratio >= 0.16 or component_count >= 8 else "low"
    edge_type = "soft" if soft_ratio >= 0.12 else "hard"

    if contrast_group == "low":
        profile = "low_contrast"
    elif detail_grade == "high":
        profile = "fine_detail"
    elif edge_type == "soft":
        profile = "soft_edge"
    else:
        profile = "hard_edge"

    metrics = {
        "edge_type": edge_type,
        "detail_grade": detail_grade,
        "contrast_group": contrast_group,
        "contrast_p10": round(contrast_p10, 3),
        "soft_edge_ratio": round(soft_ratio, 4),
        "boundary_to_area_ratio": round(boundary_ratio, 4),
        "object_component_count": int(component_count),
    }
    return profile, metrics


def remove_key_two_pass(
    image: Image.Image,
    background: str | None = None,
    tolerance: int | float = 12,
    keep_magenta_regions: list[dict[str, int]] | None = None,
    profile: str = "auto",
    warning_sink: list[str] | None = None,
) -> tuple[Image.Image, dict[str, Any]]:
    """Remove outside key first, then enclosed key and residual edge spill."""
    rgba = image.convert("RGBA")
    declared_kind, declared_key = _parse_background(background)
    pixels = np.asarray(rgba, dtype=np.uint8).copy()
    rgb = pixels[:, :, :3].astype(np.float32)
    alpha_original = pixels[:, :, 3].astype(np.float32) / 255.0
    visible = alpha_original > 0.03
    warnings = warning_sink if warning_sink is not None else []

    def unchanged(reason: str, selected_key: tuple[int, int, int] | None = None):
        warnings.append(reason)
        alpha = Image.fromarray(np.rint(alpha_original * 255).astype(np.uint8), mode="L")
        return rgba, {
            "profile": "skipped",
            "metrics": {},
            "key_rgb": list(selected_key) if selected_key else None,
            "pass_a_mask": alpha,
            "pass_b_mask": alpha.copy(),
            "source": rgba.copy(),
            "result": rgba.copy(),
            "stage_a_pixels": 0,
            "stage_b_enclosed_pixels": 0,
            "stage_b_edge_pixels": 0,
        }

    if declared_kind == "skip":
        return unchanged(f"Background directive {background} disables chroma keying.")
    if not isinstance(tolerance, (int, float)) or isinstance(tolerance, bool) or tolerance < 0 or tolerance > 64:
        raise ValueError(f"key tolerance must be between 0 and 64, got {tolerance!r}")
    if not visible.any():
        if declared_kind == "key":
            raise ValueError(f"expected magenta key {background}, but the source has no visible pixels to key")
        return unchanged("Source already contains a fully transparent alpha channel; no visible pixels were available for key detection.")
    if rgba.getchannel("A").getextrema()[0] < 255 and declared_kind is None:
        return unchanged("Source already contains alpha; existing transparency was preserved.")

    sampled_key = _perimeter_magenta(rgb.astype(np.uint8))
    if declared_kind == "key":
        key = declared_key
        if sampled_key is not None and all(abs(sampled_key[i] - key[i]) <= 12 for i in range(3)):
            key = sampled_key
    else:
        key = sampled_key
        if key is None:
            return unchanged("No magenta chroma key was inferred from the source perimeter; image was left unchanged.")

    key_rgb = np.asarray(key, dtype=np.float32)
    distance = np.max(np.abs(rgb - key_rgb[None, None, :]), axis=2)
    keep = _keep_mask(rgb.shape[:2], keep_magenta_regions)
    probe_inner = max(4.0, float(tolerance))
    probe_core = (distance <= probe_inner) & visible & ~keep
    probe_connected = _border_connected(probe_core)

    if not probe_connected.any() and not ((distance <= probe_inner) & visible & keep).any():
        if declared_kind == "key":
            if not ((distance <= 64.0) & visible).any():
                raise ValueError(
                    f"expected magenta key {background}, but no visible source pixels matched it within 64 channel levels"
                )
        else:
            return unchanged("No chroma key pixels were found; image was left unchanged.", key)

    if profile == "auto":
        selected_profile, metrics = _choose_profile(
            distance, visible, keep, probe_connected, probe_inner
        )
    elif profile in PROFILE_CONFIGS:
        selected_profile = profile
        _, metrics = _choose_profile(distance, visible, keep, probe_connected, probe_inner)
    else:
        raise ValueError(f"unknown key profile {profile!r}; choose auto or one of {sorted(PROFILE_CONFIGS)}")

    config = PROFILE_CONFIGS[selected_profile]
    inner = float(np.clip(float(tolerance) + float(config["inner_offset"]), 2.0, 48.0))
    outer = max(inner + 1.0, float(config["outer_tolerance"]))
    hard_key = (distance <= inner) & visible & ~keep
    outside_core = _border_connected(hard_key)
    if not outside_core.any():
        if declared_kind == "key":
            raise ValueError(
                f"expected magenta key {background}, but no border-connected key pixels were found at tolerance {inner:g}"
            )
        return unchanged("No border-connected magenta key pixels were found; image was left unchanged.", key)

    outside_band = (
        ndimage.binary_dilation(outside_core, iterations=int(config["edge_radius"]))
        & visible & (distance <= outer) & ~keep
    )
    stage_a_mask = outside_core | outside_band
    key_alpha_a = np.ones(rgb.shape[:2], dtype=np.float32)
    key_alpha_a[outside_core] = 0.0
    soft_a = outside_band & ~outside_core
    foreground_a = visible & ~outside_band & ~keep & (distance > inner)
    if soft_a.any():
        alpha, _ = _project_alpha(rgb, key_rgb, soft_a, foreground_a, distance, inner, outer)
        key_alpha_a[soft_a] = alpha
    key_alpha_a[keep] = 1.0

    # Pass B1: remove high-confidence key-colour islands that are enclosed by
    # foreground. Tiny components are retained to avoid deleting real artwork details.
    interior_core = hard_key & ~outside_core & ~keep
    labels, component_count = ndimage.label(interior_core, structure=np.ones((3, 3), dtype=bool))
    interior_removed = np.zeros(interior_core.shape, dtype=bool)
    minimum_area = int(config["interior_min_pixels"])
    interior_tolerance = min(inner, float(config["interior_tolerance"]))
    for component in range(1, component_count + 1):
        component_mask = labels == component
        if int(component_mask.sum()) >= minimum_area and float(np.mean(distance[component_mask])) <= interior_tolerance:
            interior_removed |= component_mask

    key_alpha_b = key_alpha_a.copy()
    key_alpha_b[interior_removed] = 0.0
    interior_band = (
        ndimage.binary_dilation(interior_removed, iterations=int(config["edge_radius"]))
        & visible & (distance <= outer) & ~keep & ~interior_removed
    )
    foreground_b = visible & (key_alpha_b >= 0.95) & ~keep & (distance > inner)
    if interior_band.any():
        alpha, _ = _project_alpha(rgb, key_rgb, interior_band, foreground_b, distance, inner, outer)
        key_alpha_b[interior_band] = np.minimum(key_alpha_b[interior_band], alpha)

    # Pass B2: locally unmix residual magenta spill in a narrow silhouette ring.
    # This is deliberately conservative and uses nearby foreground colour, not
    # a global tolerance increase.
    edge_neighbourhood = ndimage.binary_dilation(
        outside_core, iterations=int(config["edge_cleanup_radius"])
    )
    edge_ring = edge_neighbourhood & ~stage_a_mask & visible & ~keep
    edge_ring &= key_alpha_b > 0.0
    foreground_edge = visible & ~stage_a_mask & ~keep & (distance > inner)
    edge_pixels = 0
    if edge_ring.any() and foreground_edge.any():
        projected, reliable = _project_alpha(
            rgb, key_rgb, edge_ring, foreground_edge, distance, inner, outer
        )
        positions = np.flatnonzero(edge_ring)
        accepted = reliable & (projected < float(config["edge_max_alpha"])) & (projected > 0.04)
        if accepted.any():
            rows, columns = np.nonzero(edge_ring)
            selected_rows = rows[accepted]
            selected_columns = columns[accepted]
            key_alpha_b[selected_rows, selected_columns] = np.minimum(
                key_alpha_b[selected_rows, selected_columns], projected[accepted]
            )
            edge_pixels = int(accepted.sum())

    key_alpha_b[keep] = 1.0
    pass_a_alpha = np.clip(alpha_original * key_alpha_a, 0.0, 1.0)
    output_alpha = np.clip(alpha_original * key_alpha_b, 0.0, 1.0)

    # Recover foreground RGB along soft matte pixels to remove magenta spill.
    soft = (key_alpha_b > 0.0) & (key_alpha_b < 1.0) & visible & ~keep
    if soft.any():
        denominator = np.maximum(key_alpha_b[soft, None], 1.0 / 255.0)
        recovered = (
            rgb[soft] - (1.0 - key_alpha_b[soft, None]) * key_rgb[None, :]
        ) / denominator
        pixels[:, :, :3][soft] = np.clip(np.rint(recovered), 0, 255).astype(np.uint8)
    pixels[:, :, 3] = np.rint(output_alpha * 255.0).astype(np.uint8)

    # RGB bleed under transparent pixels avoids coloured fringes in straight-alpha sampling.
    transparent = output_alpha <= 0.03
    visible_foreground = (output_alpha > 0.03) & visible
    if transparent.any() and visible_foreground.any():
        distances, nearest = ndimage.distance_transform_edt(
            transparent, return_distances=True, return_indices=True
        )
        bleed = transparent & (distances <= 2.0)
        pixels[:, :, :3][bleed] = pixels[nearest[0][bleed], nearest[1][bleed], :3]

    result = Image.fromarray(pixels, mode="RGBA")
    pass_a_mask = Image.fromarray(np.rint(pass_a_alpha * 255.0).astype(np.uint8), mode="L")
    pass_b_mask = Image.fromarray(np.rint(output_alpha * 255.0).astype(np.uint8), mode="L")
    diagnostics = {
        "profile": selected_profile,
        "metrics": metrics,
        "key_rgb": [int(channel) for channel in key],
        "pass_a_mask": pass_a_mask,
        "pass_b_mask": pass_b_mask,
        "source": rgba.copy(),
        "result": result.copy(),
        "stage_a_pixels": int((outside_core | soft_a).sum()),
        "stage_b_enclosed_pixels": int(interior_removed.sum()),
        "stage_b_edge_pixels": edge_pixels,
        "stage_b_unremoved_small_components": int(
            sum(1 for component in range(1, component_count + 1)
                if int((labels == component).sum()) < minimum_area)
        ),
    }
    if diagnostics["stage_b_unremoved_small_components"]:
        warnings.append(
            f"Pass B retained {diagnostics['stage_b_unremoved_small_components']} small enclosed magenta component(s) to protect fine artwork details."
        )
    return result, diagnostics
