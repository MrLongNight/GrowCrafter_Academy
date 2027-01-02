"""Parameter switches for TRELLIS.2 inference (D3D-PARAM-01).

Defaults reproduce the current state of trellis2_infer.py. The "ab_test"
profile enables the official TRELLIS.2 values from
docs/architecture/CHARACTER_PIPELINE_PARAMETER.md: structure guidance end
0.769, shape guidance end 0.667, ModelSamplingSD3 shift=3 for shape and
texture, UV padding 4. The default profile changes ONLY after CEO review.
"""

from __future__ import annotations

PARAM_PROFILES: dict[str, dict[str, float | int | None]] = {
    "current": {
        "structure_steps": 16,
        "structure_cfg": 7.5,
        "structure_shift": 5.0,
        "structure_guidance_end": 0.667,
        "shape_steps": 16,
        "shape_cfg": 7.5,
        "shape_shift": None,
        "shape_guidance_end": 0.769,
        "upsample_steps": 16,
        "texture_steps": 16,
        "texture_cfg": 1.0,
        "texture_shift": None,
        "uv_padding": 1,
        "crease_angle": 180.0,
    },
    "ab_test": {
        "structure_steps": 16,
        "structure_cfg": 7.5,
        "structure_shift": 5.0,
        "structure_guidance_end": 0.769,
        "shape_steps": 16,
        "shape_cfg": 7.5,
        "shape_shift": 3.0,
        "shape_guidance_end": 0.667,
        "upsample_steps": 16,
        "texture_steps": 16,
        "texture_cfg": 1.0,
        "texture_shift": 3.0,
        "uv_padding": 4,
        "crease_angle": 180.0,
    },
}

# Optional single-field overrides (CLI/env) with validation ranges.
PARAM_LIMITS: dict[str, tuple[float | int | None, float | int | None]] = {
    "structure_steps": (1, 100),
    "structure_shift": (0.1, 20.0),
    "structure_guidance_end": (0.0, 1.0),
    "shape_steps": (1, 100),
    "shape_shift": (0.1, 20.0),
    "shape_guidance_end": (0.0, 1.0),
    "upsample_steps": (1, 100),
    "texture_steps": (1, 100),
    "texture_shift": (0.1, 20.0),
    "uv_padding": (0, 32),
    "crease_angle": (0.0, 180.0),
}

OVERRIDE_KEYS = tuple(PARAM_LIMITS.keys())


def get_param_profile(name: str = "current") -> dict[str, float | int | None]:
    """Return a copy of the named profile; raises ValueError for unknown names."""
    key = (name or "current").strip().lower()
    if key not in PARAM_PROFILES:
        raise ValueError(
            f"Unknown param profile '{name}'. Valid: {', '.join(sorted(PARAM_PROFILES))}"
        )
    return dict(PARAM_PROFILES[key])


def apply_param_overrides(profile: dict[str, float | int | None], overrides: dict) -> dict[str, float | int | None]:
    """Apply non-None overrides with range checks; returns a new dict."""
    out = dict(profile)
    for key, value in (overrides or {}).items():
        if key not in PARAM_LIMITS:
            raise ValueError(f"Unknown TRELLIS.2 parameter '{key}'")
        if value is None:
            continue
        if key in ("structure_steps", "shape_steps", "upsample_steps", "texture_steps", "uv_padding"):
            ival = int(value)
            if float(value) != float(ival):
                raise ValueError(f"{key} must be an integer (got {value!r})")
            num: float | int = ival
        else:
            num = float(value)
        lo, hi = PARAM_LIMITS[key]
        if lo is not None and num < lo or hi is not None and num > hi:
            raise ValueError(f"{key}={value!r} out of range [{lo}, {hi}]")
        out[key] = num
    return out


def resolve_params(profile_name: str = "current", overrides: dict | None = None) -> tuple[str, dict[str, float | int | None]]:
    """Return (profile_name, resolved params) for the request."""
    name = (profile_name or "current").strip().lower()
    return name, apply_param_overrides(get_param_profile(name), overrides or {})


def profile_summary(params: dict[str, float | int | None]) -> dict[str, float | int | None]:
    """Stable, JSON-friendly summary for the inference report."""
    return {k: params[k] for k in sorted(params)}
