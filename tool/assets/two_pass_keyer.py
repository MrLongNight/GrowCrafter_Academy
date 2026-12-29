"""Two-pass magenta chroma keying with profile selection and QA diagnostics.

Pass A removes border-connected key pixels and their antialiased exterior transition.
Pass B removes enclosed key regions (including narrow JPEG-squeezed crevices),
recovers translucent steam/glow fringes, and despills residual magenta along the
silhouette without eroding solid artwork outlines. No AI model or GPU is used.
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
        "inner_offset": 2,
        "outer_tolerance": 56,
        "edge_radius": 3,
        "interior_tolerance": 16,
        "interior_min_pixels": 4,
        "edge_cleanup_radius": 5,
        "edge_max_alpha": 0.96,
        "despill_radius": 5,
    },
    "soft_edge": {
        "inner_offset": 0,
        "outer_tolerance": 64,
        "edge_radius": 4,
        "interior_tolerance": 18,
        "interior_min_pixels": 4,
        "edge_cleanup_radius": 5,
        "edge_max_alpha": 0.97,
        "despill_radius": 5,
    },
    "fine_detail": {
        "inner_offset": -2,
        "outer_tolerance": 50,
        "edge_radius": 3,
        "interior_tolerance": 14,
        "interior_min_pixels": 6,
        "edge_cleanup_radius": 4,
        "edge_max_alpha": 0.92,
        "despill_radius": 4,
    },
    "low_contrast": {
        "inner_offset": -4,
        "outer_tolerance": 38,
        "edge_radius": 1,
        "interior_tolerance": 6,
        "interior_min_pixels": 14,
        "edge_cleanup_radius": 2,
        "edge_max_alpha": 0.82,
        "despill_radius": 2,
    },
}

_STRUCT_8 = np.ones((3, 3), dtype=bool)
_BLEED_RADIUS = 2.5


def _parse_background(background: str | None) -> tuple[str | None, tuple[int, int, int] | None]:
    if background is None:
        return None, None
    if not isinstance(background, str):
        raise ValueError(f"background must be a string or null, got {type(background).__name__}")
    value = background.strip()
    lowered = value.casefold()
    if lowered in {"black", "opaque"} or lowered.startswith(("black_", "opaque_")):
        return "skip", None
    match = re.fullmatch(r"magenta_#?([0-9a-fA-F]{6})", value, re.IGNORECASE)
    if not match:
        raise ValueError(
            f"Unsupported background directive {background!r}; expected magenta_#RRGGBB, black_*, opaque or opaque_*"
        )
    code = match.group(1)
    return "key", tuple(int(code[index:index + 2], 16) for index in (0, 2, 4))


def _perimeter_magenta(rgb: np.ndarray) -> tuple[int, int, int] | None:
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
        if isinstance(region, (list, tuple)) and len(region) == 4:
            x, y, w, h = region
        elif isinstance(region, dict):
            x = region.get("x", region.get("left"))
            y = region.get("y", region.get("top"))
            if "width" in region and "height" in region:
                w, h = region["width"], region["height"]
            else:
                right = region.get("right")
                bottom = region.get("bottom")
                if right is None or bottom is None or x is None or y is None:
                    raise ValueError(
                        f"keep_magenta_regions[{index}] needs x,y,width,height or left,top,right,bottom"
                    )
                w, h = right - x, bottom - y
        else:
            raise ValueError(f"keep_magenta_regions[{index}] must be an object or [x,y,width,height]")
        if any(not isinstance(value, int) or isinstance(value, bool) for value in (x, y, w, h)):
            raise ValueError(f"keep_magenta_regions[{index}] coordinates must be integers")
        if x < 0 or y < 0 or w < 1 or h < 1 or x + w > width or y + h > height:
            raise ValueError(
                f"keep_magenta_regions[{index}] rectangle {(x, y, w, h)} is outside image size {(width, height)}"
            )
        keep[y:y + h, x:x + w] = True
    return keep


def _border_connected(mask: np.ndarray) -> np.ndarray:
    """Fast O(N) 8-connected border flood using connected-component labeling."""
    if not mask.any():
        return np.zeros(mask.shape, dtype=bool)
    labels, count = ndimage.label(mask, structure=_STRUCT_8)
    if count == 0:
        return np.zeros(mask.shape, dtype=bool)
    border_ids = np.unique(
        np.concatenate((labels[0, :], labels[-1, :], labels[:, 0], labels[:, -1]))
    )
    border_ids = border_ids[border_ids > 0]
    if border_ids.size == 0:
        return np.zeros(mask.shape, dtype=bool)
    lut = np.zeros(count + 1, dtype=bool)
    lut[border_ids] = True
    return lut[labels]


def _connected_to_seeds(mask: np.ndarray, seeds: np.ndarray) -> np.ndarray:
    """Fast O(N) 8-connected components of `mask | seeds` that intersect `seeds`."""
    if not seeds.any() or not mask.any():
        return np.zeros(mask.shape, dtype=bool)
    labels, count = ndimage.label(mask | seeds, structure=_STRUCT_8)
    if count == 0:
        return np.zeros(mask.shape, dtype=bool)
    seed_ids = np.unique(labels[seeds])
    seed_ids = seed_ids[seed_ids > 0]
    if seed_ids.size == 0:
        return np.zeros(mask.shape, dtype=bool)
    lut = np.zeros(count + 1, dtype=bool)
    lut[seed_ids] = True
    return lut[labels] & ~seeds


def key_chroma_excess(rgb: np.ndarray, key_rgb: np.ndarray) -> np.ndarray:
    """Channel-normalized magenta excess: ~255 at pure key, <=0 for neutral/R/G/B/Y."""
    kr = max(float(key_rgb[0]), 1.0)
    kb = max(float(key_rgb[2]), 1.0)
    kmax = max(kr, kb)
    sr = rgb[..., 0] / kr
    sb = rgb[..., 2] / kb
    sg = rgb[..., 1] / kmax
    return (np.minimum(sr, sb) - sg) * 255.0


def _project_alpha(
    rgb: np.ndarray,
    key_rgb: np.ndarray,
    target_mask: np.ndarray,
    foreground_mask: np.ndarray,
    distance: np.ndarray,
    inner: float,
    outer: float,
    *,
    nearest_indices: tuple[np.ndarray, np.ndarray] | None = None,
    nearest_distances: np.ndarray | None = None,
) -> tuple[np.ndarray, np.ndarray, np.ndarray, np.ndarray | None]:
    """Estimate key coverage from the nearest confident local foreground colour."""
    fallback = np.clip((distance[target_mask] - inner) / max(1.0, outer - inner), 0.0, 1.0)
    count = int(target_mask.sum())
    if count == 0 or not foreground_mask.any():
        return fallback, np.zeros(count, dtype=bool), np.zeros((count, 3), dtype=np.float32), None

    if nearest_indices is None:
        nearest_distances, nearest_indices = ndimage.distance_transform_edt(
            ~foreground_mask, return_distances=True, return_indices=True
        )
    foreground_rgb = rgb[nearest_indices[0][target_mask], nearest_indices[1][target_mask]]
    foreground_vector = foreground_rgb - key_rgb[None, :]
    observed_vector = rgb[target_mask] - key_rgb[None, :]
    denominator = np.sum(foreground_vector * foreground_vector, axis=1)
    numerator = np.sum(observed_vector * foreground_vector, axis=1)
    alpha = np.divide(numerator, denominator, out=fallback.copy(), where=denominator > 1.0)
    projected = np.clip(alpha, 0.0, 1.0)
    reconstructed_vector = projected[:, None] * foreground_vector
    residual = np.linalg.norm(observed_vector - reconstructed_vector, axis=1)
    foreground_length = np.linalg.norm(foreground_vector, axis=1)
    reliable = (denominator > 1.0) & (residual <= np.maximum(22.0, foreground_length * 0.18))
    fg_dist = nearest_distances[target_mask] if nearest_distances is not None else None
    return projected, reliable, foreground_rgb, fg_dist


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
    if object_core.any():
        core_distances = distance[object_core]
        contrast_p10 = float(np.percentile(core_distances, 10))
        contrast_p50 = float(np.percentile(core_distances, 50))
    else:
        contrast_p10 = 0.0
        contrast_p50 = 0.0
    if contrast_p10 < 48 and contrast_p50 < 96:
        contrast_group = "low"
    elif contrast_p10 < 112:
        contrast_group = "medium"
    else:
        contrast_group = "high"

    object_mask = visible & ~transition_neighbourhood & ~keep & (distance > probe_inner)
    object_area = int(object_mask.sum())
    if object_area:
        eroded = ndimage.binary_erosion(object_mask, structure=_STRUCT_8, border_value=0)
        boundary_ratio = float((object_mask & ~eroded).sum() / object_area)
        _, component_count = ndimage.label(object_mask, structure=_STRUCT_8)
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
    """Remove outside key first, then enclosed key, translucent wisps and residual edge spill."""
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
            "stage_b_unremoved_small_components": 0,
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

    sampled_key = _perimeter_magenta(pixels[:, :, :3])
    canonical = (255, 0, 254)
    if declared_kind == "key":
        key = declared_key
        if any(abs(key[c] - canonical[c]) > 12 for c in range(3)):
            warnings.append(f"Declared key {background} differs from #FF00FE by more than 12 per channel.")
        if sampled_key is not None:
            if any(abs(sampled_key[c] - key[c]) > 12 for c in range(3)):
                warnings.append(
                    f"Detected source key RGB{tuple(int(v) for v in sampled_key)} "
                    f"differs from declared {background} by more than 12 per channel."
                )
            key = sampled_key
    else:
        key = sampled_key
        if key is None:
            return unchanged("No magenta chroma key was inferred from the source perimeter; image was left unchanged.")
        if any(abs(key[c] - canonical[c]) > 12 for c in range(3)):
            warnings.append(
                f"Detected key RGB{tuple(int(v) for v in key)} differs from #FF00FE by more than 12 per channel."
            )

    key_rgb = np.asarray(key, dtype=np.float32)
    distance = np.max(np.abs(rgb - key_rgb[None, None, :]), axis=2)
    mex = key_chroma_excess(rgb, key_rgb)
    key_mex = max(1.0, float(key_chroma_excess(key_rgb, key_rgb)))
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
    is_low_contrast = selected_profile == "low_contrast"
    inner = float(np.clip(float(tolerance) + float(config["inner_offset"]), 2.0, 48.0))
    outer = max(inner + 1.0, float(config["outer_tolerance"]))
    edge_radius = int(config["edge_radius"])

    # Pass A: border-connected key core (plus immediate pure-magenta JPEG ringing for non-low-contrast sheets).
    hard_key = (distance <= inner) & visible & ~keep
    outside_core = _border_connected(hard_key)
    if not outside_core.any() and not hard_key.any():
        if declared_kind == "key":
            raise ValueError(
                f"expected magenta key {background}, but no border-connected key pixels were found at tolerance {inner:g}"
            )
        return unchanged("No border-connected magenta key pixels were found; image was left unchanged.", key)

    if not is_low_contrast:
        jpeg_outer_ring = (distance <= max(inner, 26.0)) & (mex >= 215.0) & visible & ~keep
        outside_core = _border_connected(outside_core | jpeg_outer_ring)

    outside_dilated = ndimage.binary_dilation(outside_core, iterations=edge_radius)
    outside_band = outside_dilated & ~outside_core & visible & ~keep & (
        (distance <= outer) if is_low_contrast else ((distance <= outer) | (mex > 50.0))
    )

    # Strict clean foreground excludes immediate contaminated border pixels so local
    # projection and despill never sample magenta-tinted JPEG ringing pixels.
    near_outside_1 = ndimage.binary_dilation(outside_core, iterations=1)
    strict_fg_a = visible & ~outside_core & ~outside_band & ~keep & (~near_outside_1) & (mex <= 8.0)
    if is_low_contrast or not strict_fg_a.any():
        foreground_a = visible & ~outside_core & ~outside_band & ~keep & (distance > inner)
    else:
        foreground_a = strict_fg_a

    key_alpha_a = np.ones(rgb.shape[:2], dtype=np.float32)
    key_alpha_a[outside_core] = 0.0
    if outside_band.any() and foreground_a.any():
        proj_a, rel_a, fg_a, _ = _project_alpha(
            rgb, key_rgb, outside_band, foreground_a, distance, inner, outer
        )
        if is_low_contrast:
            key_alpha_a[outside_band] = proj_a
        else:
            mex_a = mex[outside_band]
            fg_mex_a = np.maximum(0.0, key_chroma_excess(fg_a, key_rgb))
            cd_a = np.clip(
                (key_mex - mex_a) / np.maximum(1.0, key_mex - np.where(rel_a, fg_mex_a, 0.0)),
                0.0, 1.0,
            )
            alpha_a = np.where(rel_a, np.minimum(proj_a, np.where(mex_a > 75.0, cd_a + 0.04, 1.0)), cd_a)
            key_alpha_a[outside_band] = np.where(alpha_a < 0.05, 0.0, alpha_a)
    key_alpha_a[keep] = 1.0

    # Pass B1: O(N) enclosed key islands via bincount (fast even with thousands of components).
    interior_tol = max(inner, float(config["interior_tolerance"])) if not is_low_contrast else min(inner, float(config["interior_tolerance"]))
    if is_low_contrast:
        interior_cand = hard_key & ~outside_core & ~keep
    else:
        interior_cand = (
            hard_key
            | ((distance <= max(inner, 26.0)) & (mex >= 190.0) & ~near_outside_1)
        ) & visible & ~outside_core & ~keep
    labels, component_count = ndimage.label(interior_cand, structure=_STRUCT_8)
    interior_removed = np.zeros(interior_cand.shape, dtype=bool)
    minimum_area = int(config["interior_min_pixels"])
    unremoved_small = 0
    if component_count > 0:
        flat_labels = labels.ravel()
        counts = np.bincount(flat_labels, minlength=component_count + 1)
        mean_dist = np.bincount(flat_labels, weights=distance.ravel(), minlength=component_count + 1) / np.maximum(counts, 1)
        mean_mex = np.bincount(flat_labels, weights=mex.ravel(), minlength=component_count + 1) / np.maximum(counts, 1)
        valid_comp = np.zeros(component_count + 1, dtype=bool)
        if is_low_contrast:
            valid_comp[1:] = (counts[1:] >= minimum_area) & (mean_dist[1:] <= interior_tol)
        else:
            valid_comp[1:] = (counts[1:] >= minimum_area) & (mean_dist[1:] <= max(interior_tol, 20.0)) & (mean_mex[1:] >= 195.0)
        interior_removed = valid_comp[labels]
        unremoved_small = int(np.sum((counts[1:] > 0) & (counts[1:] < minimum_area)))

    # Narrow JPEG-squeezed enclosed magenta crevices (bicycle spokes, arm gaps, handles)
    # where JPEG 4:2:0 prevents the gap centre from reaching pure #FF00FF.
    narrow_soft = np.zeros(rgb.shape[:2], dtype=bool)
    if not is_low_contrast:
        narrow_cand = (
            (mex >= 90.0)
            & (rgb[:, :, 1] <= 42.0)
            & (np.abs(rgb[:, :, 0] - rgb[:, :, 2]) <= 36.0)
            & (rgb[:, :, 0] >= 115.0)
            & (rgb[:, :, 2] >= 105.0)
            & visible & ~outside_core & ~interior_removed & ~keep
        )
        if narrow_cand.any():
            nl, nc = ndimage.label(narrow_cand, structure=_STRUCT_8)
            ncounts = np.bincount(nl.ravel(), minlength=nc + 1)
            eroded_n = ndimage.binary_erosion(narrow_cand, structure=_STRUCT_8, border_value=0)
            interior_n = np.bincount(nl.ravel(), weights=eroded_n.ravel().astype(np.float64), minlength=nc + 1)
            nvalid = np.zeros(nc + 1, dtype=bool)
            # Thin crevices have a low interior-to-area ratio (protects large solid purple fills).
            nvalid[1:] = (ncounts[1:] >= 3) & ((interior_n[1:] / np.maximum(ncounts[1:], 1)) < 0.65)
            narrow_soft = nvalid[nl]

    bg_core = outside_core | interior_removed

    # Single clean-foreground EDT reused for Pass B matting and silhouette despill.
    near_bg_1 = ndimage.binary_dilation(bg_core, iterations=1)
    near_bg_4 = ndimage.binary_dilation(bg_core, iterations=4)
    strict_clean_fg = visible & ~bg_core & ~narrow_soft & ~keep & (~near_bg_1) & (mex <= 8.0)
    if is_low_contrast or not strict_clean_fg.any():
        clean_fg = visible & ~bg_core & ~keep & ((~near_bg_1 & (mex <= 8.0)) | (~near_bg_4 & (distance > inner)))
        if not clean_fg.any():
            clean_fg = visible & ~bg_core & ~keep
    else:
        clean_fg = strict_clean_fg

    fg_distances, fg_nearest = ndimage.distance_transform_edt(
        ~clean_fg, return_distances=True, return_indices=True
    )

    # Pass B2: refine interior hole edges, exterior soft fringes, translucent steam/glow
    # wisps touching the key, and narrow squeezed magenta crevices.
    key_alpha_b = key_alpha_a.copy()
    key_alpha_b[interior_removed] = 0.0

    interior_band = (
        ndimage.binary_dilation(interior_removed, iterations=edge_radius)
        & visible & ~bg_core & ~keep
        & ((distance <= outer) if is_low_contrast else ((distance <= outer) | (mex > 50.0)))
    ) if interior_removed.any() else np.zeros(rgb.shape[:2], dtype=bool)

    connected_wisp = np.zeros(rgb.shape[:2], dtype=bool)
    if not is_low_contrast:
        translucent_cand = (
            (mex > 50.0)
            | ((mex > 10.0) & (rgb[:, :, 0] > 145.0) & ((rgb[:, :, 1] > 20.0) | (rgb[:, :, 2] > 110.0)))
        ) & visible & ~keep
        connected_wisp = _connected_to_seeds(translucent_cand, bg_core)

    narrow_band = (
        ndimage.binary_dilation(narrow_soft, iterations=1) & (mex > 50.0) & visible & ~bg_core & ~keep
    ) if narrow_soft.any() else np.zeros(rgb.shape[:2], dtype=bool)

    cleanup_radius = int(config["edge_cleanup_radius"])
    cleanup_ring = (
        ndimage.binary_dilation(bg_core, iterations=cleanup_radius)
        & ~bg_core & visible & ~keep
        & ((mex > 50.0) if not is_low_contrast else (distance <= outer))
    )

    b_refine_mask = interior_band | connected_wisp | narrow_band | cleanup_ring
    edge_pixels = 0
    reliable_map = np.zeros(rgb.shape[:2], dtype=bool)
    if b_refine_mask.any() and clean_fg.any():
        proj_b, rel_b, fg_b, dist_b = _project_alpha(
            rgb, key_rgb, b_refine_mask, clean_fg, distance, inner, outer,
            nearest_indices=fg_nearest, nearest_distances=fg_distances,
        )
        if is_low_contrast:
            # Stay conservative on low-contrast magenta artwork.
            accept = rel_b & (proj_b < float(config["edge_max_alpha"])) & (proj_b > 0.04)
            if accept.any():
                rows, cols = np.nonzero(b_refine_mask)
                sr, sc = rows[accept], cols[accept]
                prev = key_alpha_b[sr, sc]
                updated = np.minimum(prev, proj_b[accept])
                edge_pixels = int(np.sum(updated < prev - 1e-4))
                key_alpha_b[sr, sc] = updated
                reliable_map[sr, sc] = True
        else:
            mex_b = mex[b_refine_mask]
            fg_mex_b = np.maximum(0.0, key_chroma_excess(fg_b, key_rgb))
            # Pixels far from clean solid foreground (>4.5px) belong to wide translucent wisps/glows;
            # using pure color-difference matting there prevents Voronoi colour switching seams.
            near_solid = (dist_b <= 4.5) if dist_b is not None else np.ones(len(proj_b), dtype=bool)
            use_proj = rel_b & near_solid
            cd_b = np.clip(
                (key_mex - mex_b) / np.maximum(1.0, key_mex - np.where(use_proj, fg_mex_b, 0.0)),
                0.0, 1.0,
            )
            alpha_b = np.where(
                use_proj,
                np.minimum(proj_b, np.where(mex_b > 75.0, cd_b + 0.04, 1.0)),
                cd_b,
            )
            alpha_b = np.where(alpha_b < 0.05, 0.0, alpha_b)
            rows, cols = np.nonzero(b_refine_mask)
            prev = key_alpha_b[rows, cols]
            updated = np.minimum(prev, alpha_b)
            edge_pixels = int(np.sum(updated < prev - 1e-4))
            key_alpha_b[rows, cols] = updated
            reliable_map[rows, cols] = use_proj

    key_alpha_b[keep] = 1.0
    pass_a_alpha = np.clip(alpha_original * key_alpha_a, 0.0, 1.0)
    output_alpha = np.clip(alpha_original * key_alpha_b, 0.0, 1.0)
    output_alpha[keep] = alpha_original[keep]

    # Recover foreground RGB on soft matte pixels (blending faint AA pixels toward clean fg).
    soft = (key_alpha_b > 0.0) & (key_alpha_b < 0.999) & visible & ~keep
    if soft.any():
        a_col = key_alpha_b[soft, None]
        recovered = np.clip(
            (rgb[soft] - (1.0 - a_col) * key_rgb[None, :]) / np.maximum(a_col, 1.0 / 255.0),
            0.0, 255.0,
        )
        if not is_low_contrast:
            fg_soft = rgb[fg_nearest[0][soft], fg_nearest[1][soft]]
            blend_w = np.where(reliable_map[soft, None], np.clip(a_col / 0.40, 0.0, 1.0), 1.0)
            recovered = blend_w * recovered + (1.0 - blend_w) * fg_soft
        pixels[:, :, :3][soft] = np.clip(np.rint(recovered), 0, 255).astype(np.uint8)

    # Despill residual magenta chroma in the silhouette band (removes 4:2:0 JPEG purple cast
    # on solid dark outlines without lowering their alpha).
    despill_radius = int(config["despill_radius"])
    semi_or_trans = output_alpha < 0.98
    if despill_radius > 0 and semi_or_trans.any() and clean_fg.any():
        despill_band = (
            ndimage.binary_dilation(semi_or_trans, iterations=despill_radius)
            & (output_alpha > 0.03) & visible & ~keep
        )
        if despill_band.any():
            px = pixels[:, :, :3][despill_band].astype(np.float32)
            fg_d = rgb[fg_nearest[0][despill_band], fg_nearest[1][despill_band]]
            allowed = np.maximum(0.0, key_chroma_excess(fg_d, key_rgb))
            if not is_low_contrast:
                allowed = np.where(allowed <= 8.0, 0.0, allowed)
            spill = np.maximum(0.0, key_chroma_excess(px, key_rgb) - allowed)
            has_spill = spill > 0.5
            if has_spill.any():
                sp = spill[has_spill]
                px_s = px[has_spill].copy()
                bright = px_s[:, 1] > 90.0
                px_s[:, 0] = np.clip(px_s[:, 0] - np.where(bright, sp * 0.72, sp), 0, 255)
                px_s[:, 2] = np.clip(px_s[:, 2] - np.where(bright, sp * 0.72, sp), 0, 255)
                px_s[:, 1] = np.clip(px_s[:, 1] + np.where(bright, sp * 0.28, 0.0), 0, 255)
                px[has_spill] = px_s
                pixels[:, :, :3][despill_band] = np.rint(px).astype(np.uint8)

    pixels[:, :, 3] = np.rint(output_alpha * 255.0).astype(np.uint8)

    # Bleed clean foreground RGB a few pixels under transparent borders (prevents GPU
    # bilinear magenta fringes) and zero distant transparent RGB for faster/smaller WebP.
    transparent = output_alpha <= 0.03
    solid_foreground = (output_alpha > 0.20) & visible
    if not solid_foreground.any():
        solid_foreground = (output_alpha > 0.03) & visible
    if transparent.any() and solid_foreground.any():
        distances, nearest_vis = ndimage.distance_transform_edt(
            ~solid_foreground, return_distances=True, return_indices=True
        )
        bleed = transparent & (distances <= _BLEED_RADIUS)
        pixels[:, :, :3][bleed] = pixels[nearest_vis[0][bleed], nearest_vis[1][bleed], :3]
        far_transparent = (pixels[:, :, 3] == 0) & (distances > _BLEED_RADIUS)
        pixels[:, :, :3][far_transparent] = 0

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
        "stage_a_pixels": int((outside_core | outside_band).sum()),
        "stage_b_enclosed_pixels": int(interior_removed.sum()),
        "stage_b_edge_pixels": edge_pixels,
        "stage_b_unremoved_small_components": unremoved_small,
    }
    if unremoved_small:
        warnings.append(
            f"Pass B retained {unremoved_small} small enclosed magenta component(s) to protect fine artwork details."
        )
    return result, diagnostics
