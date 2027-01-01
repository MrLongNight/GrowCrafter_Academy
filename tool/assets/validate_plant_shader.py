#!/usr/bin/env python3
"""Validate the checked-in PlantComic .fmat source and its runtime mask input."""

from __future__ import annotations

import argparse
import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
DEFAULT_MATERIAL = ROOT / "game_assets/shaders/plant_comic.fmat"
DEFAULT_MASK = ROOT / "game_assets/runtime/plants/plant_symptom_mask.webp"


def _block(source: str, keyword: str) -> str:
    match = re.search(rf"\b{re.escape(keyword)}\s*\{{", source)
    if match is None:
        return ""
    start = match.end()
    depth = 1
    for index in range(start, len(source)):
        if source[index] == "{":
            depth += 1
        elif source[index] == "}":
            depth -= 1
            if depth == 0:
                return source[start:index]
    return ""


def validate_material(source: str, *, mask_exists: bool = True) -> list[str]:
    """Return structural or contract violations; an empty list means valid."""
    clean = re.sub(r"/\*.*?\*/|//[^\n]*", "", source, flags=re.DOTALL)
    errors: list[str] = []

    for opening, closing, label in (("{", "}", "brace"), ("[", "]", "bracket"), ("(", ")", "parenthesis")):
        if clean.count(opening) != clean.count(closing):
            errors.append(f"Unbalanced {label}s in .fmat source.")

    material = _block(clean, "material")
    vertex = _block(clean, "vertex")
    fragment = _block(clean, "fragment")
    if not material:
        errors.append("Missing material block.")
    if not vertex or "void Vertex(inout VertexInputs vertex)" not in vertex:
        errors.append("Missing supported Vertex(inout VertexInputs) stage.")
    if not fragment or "void Surface(inout MaterialInputs material)" not in fragment:
        errors.append("Missing supported Surface(inout MaterialInputs) stage.")

    declarations = re.findall(
        r"\{\s*type:\s*([A-Za-z0-9_]+)\s*,\s*name:\s*([A-Za-z0-9_]+)",
        material,
    )
    names = [name for _, name in declarations]
    duplicates = sorted({name for name in names if names.count(name) > 1})
    if duplicates:
        errors.append("Duplicate material parameters: " + ", ".join(duplicates))

    required = {
        "base_color_texture": "sampler2d",
        "symptom_mask_texture": "sampler2d",
        "base_tint": "vec4",
        "yellow_lower": "float",
        "crispy_tips": "float",
        "white_fuzz": "float",
        "autumn_fade": "float",
        "wind_strength": "float",
        "wind_phase": "float",
    }
    declared = {name: kind for kind, name in declarations}
    for name, kind in required.items():
        if declared.get(name) != kind:
            errors.append(f"Parameter {name!r} must be declared as {kind}.")
    for sampler in ("base_color_texture", "symptom_mask_texture"):
        if not re.search(rf"texture\s*\(\s*{sampler}\s*,", fragment):
            errors.append(f"Sampler {sampler!r} is not sampled in Surface().")

    for _, name in declarations:
        if name not in ("base_color_texture", "symptom_mask_texture") and (
            f"material_params.{name}" not in vertex
            and f"material_params.{name}" not in fragment
        ):
            errors.append(f"Declared parameter {name!r} is unused.")

    required_contracts = (
        ("vertex color height channel", "vertex.color.r", vertex),
        ("vertex color wind-flex channel", "vertex.color.g", vertex),
        ("vertex color zone channel", "vertex_color.b", fragment),
        ("symptom mask crispy channel", "mask.r", fragment),
        ("symptom mask yellow channel", "mask.g", fragment),
        ("symptom mask mildew channel", "mask.b", fragment),
        ("procedural mildew noise", "NoiseSimplex2", fragment),
        ("PBR material preparation", "PrepareMaterial(material)", fragment),
    )
    for label, token, body in required_contracts:
        if token not in body:
            errors.append(f"Missing {label} ({token}).")

    if "shading_model: lit" not in material:
        errors.append("PlantComic must use the lit shading model.")
    if not mask_exists:
        errors.append(f"Required runtime mask is missing: {DEFAULT_MASK.relative_to(ROOT)}.")
    return errors


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--material", type=Path, default=DEFAULT_MATERIAL)
    parser.add_argument("--mask", type=Path, default=DEFAULT_MASK)
    args = parser.parse_args()

    try:
        source = args.material.read_text(encoding="utf-8")
    except OSError as error:
        print(f"ERROR: Cannot read {args.material}: {error}", file=sys.stderr)
        return 2

    errors = validate_material(source, mask_exists=args.mask.is_file())
    if errors:
        for error in errors:
            print(f"ERROR: {error}", file=sys.stderr)
        return 1

    print(f"PlantComic shader source validated: {args.material}")
    print(f"Symptom mask present: {args.mask}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
