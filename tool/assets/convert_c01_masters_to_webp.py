#!/usr/bin/env python3
"""Create lossless WebP repository copies of the seven C01 source master sheets.

The original JPGs and approved runtime WebPs are never modified.
"""
from __future__ import annotations
import argparse, json
from pathlib import Path
from PIL import Image, features

CHARACTER_ID = "C01_character-male"
SHEET_STEMS = (
    "C01_character-male_body__grid3x3__raw_NEW",
    "C01_character-male_head_hands__grid4x2__raw_NEW",
    "C01_character-male_face_parts_3q__grid4x4__xs_NEW",
    "C01_character-male_face_parts_front__grid4x4__xs_NEW",
    "C01_character-male_face_parts_side__grid4x4__xs_NEW",
    "C01_character-male_hands_extra__grid4x2__raw_NEW",
    "C01_character-male_hands_device__grid4x2__raw_NEW",
)

def convert_character_masters(character_dir: str | Path) -> dict:
    root = Path(character_dir)
    if not root.is_dir():
        raise FileNotFoundError(f"Character directory not found: {root}")
    if not features.check("webp"):
        raise RuntimeError("Pillow WebP support is required.")
    manifest_path = root / f"{CHARACTER_ID}_manifest.json"
    manifest = json.loads(manifest_path.read_text(encoding="utf-8-sig"))
    if manifest.get("character_id") != CHARACTER_ID:
        raise ValueError("Unexpected character manifest.")
    assets = {item.get("id"): item for item in manifest.get("assets", [])}
    if len(assets) != 7:
        raise ValueError(f"Expected 7 manifest assets, found {len(assets)}.")
    converted = []
    for stem in SHEET_STEMS:
        source, target = root / f"{stem}.jpg", root / f"{stem}.webp"
        if not source.is_file():
            raise FileNotFoundError(f"Expected source JPG is missing: {source.name}")
        if target.exists():
            raise FileExistsError(f"Refusing to overwrite existing WebP: {target.name}")
        with Image.open(source) as image:
            decoded = image.convert("RGB")
            dimensions = decoded.size
            decoded.save(target, "WEBP", lossless=True, quality=100, method=6)
        with Image.open(target) as check:
            if check.format != "WEBP" or check.size != dimensions or check.mode not in ("RGB", "RGBA"):
                target.unlink(missing_ok=True)
                raise RuntimeError(f"WebP verification failed for {target.name}")
            if check.convert("RGB").tobytes() != decoded.tobytes():
                target.unlink(missing_ok=True)
                raise RuntimeError(f"Lossless pixel comparison failed for {target.name}")
        converted.append({"source": source.name, "webp": target.name,
                          "width": dimensions[0], "height": dimensions[1],
                          "bytes_jpg": source.stat().st_size, "bytes_webp": target.stat().st_size})
    by_stem = {Path(item["filename"]).stem: item for item in manifest["assets"]}
    for entry in converted:
        asset = by_stem.get(Path(entry["source"]).stem)
        if asset is None:
            raise ValueError(f"No manifest asset maps to {entry['source']}.")
        asset["repo_webp_filename"] = entry["webp"]
        asset["repo_webp_path"] = f"game_assets/sprites/characters/{CHARACTER_ID}/{entry['webp']}"
    manifest["repo_master_format"] = "webp_lossless"
    manifest["repo_master_source_note"] = (
        "Lossless WebP copies generated from decoded, archived JPG source masters. "
        "Original JPGs are retained unchanged; runtime-approved *_OK.webp assets are separate."
    )
    manifest_path.write_text(json.dumps(manifest, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
    summary_path = root / f"{CHARACTER_ID}_summary.md"
    summary = summary_path.read_text(encoding="utf-8")
    summary = summary.replace(
        "**Quellformat / Zielformat:** `.png` → `.webp`",
        "**Repo-Masterformat / Runtimeformat:** `.webp` (verlustfreie Repo-Kopie) → `.webp` (freigestellte Runtime-Assets)"
    )
    summary = summary.replace(
        "- **Quellformat / Zielformat:** `.png` → `.webp`",
        "- **Repo-Masterformat / Runtimeformat:** `.webp` (verlustfreie Repo-Kopie) → `.webp` (freigestellte Runtime-Assets)"
    )
    note = (
        "\n\n## WebP-Masterkopien (2026-12-18)\n\n"
        "Alle sieben Master-Sheets liegen zusätzlich als verlustfreie WebP-Dateien im Repository. "
        "Die WebP-Dateien wurden pixelgenau gegen die dekodierten JPG-Quellen geprüft "
        "(identische Abmessungen und RGB-Pixel). Die JPG-Originale bleiben unverändert als "
        "Quellarchiv erhalten; die freigegebenen `*_OK.webp`-Runtime-Dateien wurden nicht ersetzt.\n"
    )
    if "## WebP-Masterkopien" not in summary:
        summary += note
    summary_path.write_text(summary, encoding="utf-8")
    return {"character_id": CHARACTER_ID, "converted": converted, "count": len(converted)}

def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--character-dir", default="game_assets/sprites/characters/C01_character-male")
    args = parser.parse_args()
    print(json.dumps(convert_character_masters(args.character_dir), ensure_ascii=False, indent=2))
    return 0

if __name__ == "__main__":
    raise SystemExit(main())
