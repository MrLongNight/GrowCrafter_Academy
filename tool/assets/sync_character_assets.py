#!/usr/bin/env python3
"""Download, slice, key and export one selected character's sprite sheets."""
from __future__ import annotations

import argparse
import json
import re
import shutil
from pathlib import Path
from typing import Any

from PIL import Image, ImageDraw

from process_game_assets import parse_source_name, process_file

CHARACTER_FOLDER_ID = "1iUgH2i9TgAEozKHTK5uWMHa5-fWDTb7E"
CHARACTER_FOLDERS = tuple(
    [f"C{i:02d}_character-male" for i in range(1, 6)]
    + [f"C{i:02d}_character-female" for i in range(1, 6)]
)
CHARACTER_DRIVE_UPLOAD_ORDER = (
    "head_hands", "body", "face_parts_3q", "face_parts_front",
    "face_parts_side", "hands_extra", "hands_device",
)
IMAGE_EXTENSIONS = {".png", ".jpg", ".jpeg", ".webp"}
TIMESTAMP_IMAGE = re.compile(r"^\d{13}\.(?:png|jpe?g|webp)$", re.I)


def validate_character_root(source_root: str | Path, character_id: str | None = None) -> dict[str, int]:
    source = Path(source_root).resolve()
    if not source.is_dir():
        raise ValueError(f"Character source directory does not exist: {source_root}")
    if character_id is not None and character_id not in CHARACTER_FOLDERS:
        raise ValueError(f"Unknown character ID: {character_id}")
    if any(path.is_symlink() for path in source.rglob("*")):
        raise ValueError("Symlinks are not allowed in character source folders.")
    if character_id is None:
        counts: dict[str, int] = {}
        for folder in CHARACTER_FOLDERS:
            directory = source / folder
            if not directory.is_dir():
                raise ValueError(f"Missing required character folder: {folder}")
            files = [path for path in directory.rglob("*") if path.is_file()]
            if not files:
                raise ValueError(f"Character folder is empty: {folder}")
            counts[folder] = len(files)
        return counts
    directory = source / character_id if (source / character_id).is_dir() else source
    files = [path for path in directory.rglob("*") if path.is_file()]
    if not files:
        raise ValueError(f"Character source directory is empty: {directory}")
    return {character_id: len(files)}


def import_character_tree(source_root: str | Path, game_assets_root: str | Path,
                          *, dry_run: bool = False, character_id: str | None = None) -> dict[str, Any]:
    """Legacy safe-copy helper retained for non-manifest character trees."""
    source = Path(source_root).resolve()
    counts = validate_character_root(source, character_id)
    selected_folders = (character_id,) if character_id else CHARACTER_FOLDERS
    central = Path(game_assets_root).resolve() / "sprites" / "characters"
    copied = unchanged = 0
    for folder in selected_folders:
        src_dir = source / folder if (source / folder).is_dir() else source
        target_root = central / folder
        for src in sorted(src_dir.rglob("*")):
            if not src.is_file():
                continue
            dst = target_root / src.relative_to(src_dir)
            if dst.exists():
                if not dst.is_file() or src.read_bytes() != dst.read_bytes():
                    raise ValueError(f"Refusing to overwrite different character asset: {dst}")
                unchanged += 1
                continue
            copied += 1
            if not dry_run:
                dst.parent.mkdir(parents=True, exist_ok=True)
                shutil.copy2(src, dst)
    return {
        "source": str(source),
        "destination": str(central),
        "characters": counts,
        "copied": copied,
        "unchanged": unchanged,
        "dry_run": dry_run,
    }


def locate_character_root(download_dir: str | Path, character_id: str | None = None) -> Path:
    root = Path(download_dir).resolve()
    required = (character_id,) if character_id else CHARACTER_FOLDERS
    directories = [root, *[p for p in root.rglob("*") if p.is_dir()]]
    candidates = [candidate for candidate in directories if all((candidate / folder).is_dir() for folder in required)]
    if len(candidates) == 1:
        return candidates[0]
    if character_id:
        selected = [
            directory for directory in directories
            if directory.name == character_id and any(path.is_file() for path in directory.rglob("*"))
        ]
        if len(selected) == 1:
            return selected[0].parent
        if any(path.is_file() for path in root.rglob("*")):
            return root
    observed = [str(path.relative_to(root)) or "." for path in directories]
    raise ValueError(
        f"Could not locate character folder(s) {', '.join(required)} in the Drive download. "
        f"Found directories: {', '.join(observed[:80]) or '(none)'}."
    )


def _load_character_manifest(source_root: Path, character_id: str) -> tuple[Path, dict[str, Any]]:
    matches = sorted(source_root.rglob(f"{character_id}_manifest.json"))
    if len(matches) != 1:
        raise ValueError(f"Expected exactly one {character_id}_manifest.json; found {len(matches)}.")
    path = matches[0]
    try:
        manifest = json.loads(path.read_text(encoding="utf-8-sig"))
    except (OSError, UnicodeError, json.JSONDecodeError) as exc:
        raise ValueError(f"Cannot read character manifest {path.name}: {exc}") from exc
    if not isinstance(manifest, dict) or manifest.get("character_id") != character_id:
        raise ValueError(f"Character manifest does not declare the selected ID {character_id}.")
    assets = manifest.get("assets")
    if not isinstance(assets, list) or not assets:
        raise ValueError("Character manifest must contain a non-empty assets array.")
    if manifest.get("total_assets") not in (None, len(assets)):
        raise ValueError(f"Manifest total_assets={manifest.get('total_assets')} but contains {len(assets)} entries.")
    return path, manifest


def _ordered_images(source_root: Path) -> list[Path]:
    images = [p for p in source_root.rglob("*") if p.is_file() and p.suffix.lower() in IMAGE_EXTENSIONS]
    def sort_key(path: Path):
        return (0, int(path.stem)) if path.stem.isdigit() else (1, path.name.casefold())
    return sorted(images, key=sort_key)


def map_character_sheets(source_root: str | Path, manifest: dict[str, Any]) -> dict[str, Path]:
    """Resolve sheets by declared names or the verified timestamp upload order."""
    source = Path(source_root).resolve()
    assets = manifest["assets"]
    images = _ordered_images(source)
    if len(images) != len(assets):
        raise ValueError(f"Sheet count mismatch: manifest declares {len(assets)}, Drive contains {len(images)} images.")
    exact = {image.name.casefold(): image for image in images}
    mapped: dict[str, Path] = {}
    for asset in assets:
        asset_id = str(asset.get("id"))
        candidates = [Path(str(asset.get("filename", ""))).name]
        if asset.get("drive_filename"):
            candidates.append(Path(str(asset["drive_filename"])).name)
        found = [exact[name.casefold()] for name in candidates if name and name.casefold() in exact]
        if len(set(found)) > 1:
            raise ValueError(f"Ambiguous source image for manifest asset {asset_id}.")
        if found:
            mapped[asset_id] = found[0]
    if len(mapped) == len(assets):
        if len(set(mapped.values())) != len(assets):
            raise ValueError("A Drive image is assigned to more than one manifest asset.")
        return mapped
    asset_ids = tuple(str(asset.get("id")) for asset in assets)
    if set(asset_ids) != set(CHARACTER_DRIVE_UPLOAD_ORDER):
        raise ValueError("Timestamp-named Drive files cannot be mapped safely for this manifest.")
    ordered = dict(zip(CHARACTER_DRIVE_UPLOAD_ORDER, images, strict=True))
    for asset_id, image in mapped.items():
        if ordered[asset_id] != image:
            raise ValueError(f"Conflicting source mapping for manifest asset {asset_id}.")
    return ordered


def _canonical_source_name(asset: dict[str, Any], source_image: Path) -> str:
    declared = Path(str(asset.get("filename", ""))).name
    if not declared or Path(declared).suffix.lower() not in IMAGE_EXTENSIONS:
        raise ValueError(f"Manifest asset {asset.get('id')} has no valid source filename.")
    return Path(declared).with_suffix(source_image.suffix.lower()).name


def _validate_sheet_metadata(asset: dict[str, Any], source_image: Path, canonical_name: str) -> None:
    info = parse_source_name(canonical_name)
    mode = str(asset.get("mode", "")).lower()
    if mode.startswith(("grid", "loop")):
        match = re.fullmatch(r"(grid|loop)(\d+)x(\d+)", mode)
        if not match or info["mode"] != match.group(1) or info["cols"] != int(match.group(2)) or info["rows"] != int(match.group(3)):
            raise ValueError(f"Filename grid does not match manifest for {asset.get('id')}.")
    if asset.get("columns") is not None and int(asset["columns"]) != info["cols"]:
        raise ValueError(f"Manifest columns mismatch for {asset.get('id')}.")
    if asset.get("rows") is not None and int(asset["rows"]) != info["rows"]:
        raise ValueError(f"Manifest rows mismatch for {asset.get('id')}.")
    try:
        with Image.open(source_image) as image:
            if abs(image.width / max(1, image.height) - 16 / 9) > 0.02:
                raise ValueError(f"Sheet {source_image.name} is not 16:9 ({image.width}x{image.height}).")
    except OSError as exc:
        raise ValueError(f"Cannot decode source sheet {source_image.name}: {exc}") from exc


def _write_contact_sheet(outputs: list[Path], destination: Path) -> None:
    if not outputs:
        return
    columns, cell_w, cell_h = 6, 220, 190
    rows = (len(outputs) + columns - 1) // columns
    canvas = Image.new("RGB", (columns * cell_w, rows * cell_h), (238, 238, 238))
    draw = ImageDraw.Draw(canvas)
    for index, path in enumerate(outputs):
        x, y = (index % columns) * cell_w, (index // columns) * cell_h
        with Image.open(path) as source:
            thumb = source.convert("RGBA")
            thumb.thumbnail((cell_w - 16, cell_h - 42), Image.Resampling.LANCZOS)
            preview = Image.new("RGBA", thumb.size, (255, 255, 255, 255))
            preview.alpha_composite(thumb)
            canvas.paste(preview.convert("RGB"), (x + (cell_w - thumb.width) // 2, y + 6))
        draw.text((x + 6, y + cell_h - 28), path.name[:32], fill=(20, 20, 20))
    destination.parent.mkdir(parents=True, exist_ok=True)
    canvas.save(destination, format="PNG", optimize=True)


def process_character_assets(source_root: str | Path, game_assets_root: str | Path,
                             character_id: str, *, dry_run: bool = False,
                             qa_dir: str | Path = "build/character-qa",
                             diagnostics_dir: str | Path = "build/character-qa/key-diagnostics") -> dict[str, Any]:
    """Use the shared two-pass pipeline to slice, key and export every manifest sheet."""
    source = Path(source_root).resolve()
    _, manifest = _load_character_manifest(source, character_id)
    mapping = map_character_sheets(source, manifest)
    target = Path(game_assets_root).resolve() / "sprites" / "characters" / character_id
    assets_by_id = {str(asset["id"]): asset for asset in manifest["assets"]}
    source_mapping: dict[str, str] = {}
    if dry_run:
        for asset_id, image in mapping.items():
            _validate_sheet_metadata(assets_by_id[asset_id], image, _canonical_source_name(assets_by_id[asset_id], image))
            source_mapping[asset_id] = image.name
        return {
            "character_id": character_id, "destination": str(target),
            "sheets_declared": len(manifest["assets"]), "sheets_processed": 0,
            "frames_exported": 0, "qa_passed": 0, "qa_failed": 0,
            "source_mapping": source_mapping, "dry_run": True,
        }

    target.mkdir(parents=True, exist_ok=True)
    imported_sources: list[Path] = []
    outputs: list[Path] = []
    all_records: list[dict[str, Any]] = []
    failures: list[str] = []
    for asset in manifest["assets"]:
        asset_id = str(asset["id"])
        source_image = mapping[asset_id]
        canonical_name = _canonical_source_name(asset, source_image)
        _validate_sheet_metadata(asset, source_image, canonical_name)
        staged_source = target / canonical_name
        if staged_source.exists():
            if staged_source.read_bytes() != source_image.read_bytes():
                raise ValueError(f"Refusing to overwrite changed source sheet {staged_source.name}.")
        else:
            shutil.copy2(source_image, staged_source)
        imported_sources.append(staged_source)
        source_mapping[asset_id] = source_image.name
        integration = {
            "id": asset_id,
            "background": asset.get("background", "magenta_#FF00FE"),
            "key_tolerance": asset.get("key_tolerance", 12),
            "keep_magenta_regions": asset.get("keep_magenta_regions", []),
            "key_profile": asset.get("key_profile", "auto"),
            "blend_mode": asset.get("blend_mode", "normal"),
            "layout": asset.get("layout"),
            "frames_per_sequence": asset.get("frames_per_sequence"),
        }
        generated, records, sheet_failures = process_file(
            staged_source, Path(game_assets_root).resolve(), qa_dir,
            keying_pipeline="two-pass", diagnostics_dir=diagnostics_dir,
            integration_override=integration,
        )
        expected_frames = int(asset.get("frame_count", len(generated)))
        if len(generated) != expected_frames:
            raise ValueError(f"Sheet {asset_id} produced {len(generated)} frames; manifest expects {expected_frames}.")
        for output in generated:
            if output.suffix.lower() != ".webp":
                raise ValueError(f"Non-WebP character output: {output.name}")
            with Image.open(output) as image:
                if image.format != "WEBP":
                    raise ValueError(f"Character output is not encoded as WebP: {output.name}")
                if image.getchannel("A").getextrema()[0] != 0:
                    raise ValueError(f"Character output has no transparent background: {output.name}")
        outputs.extend(generated)
        all_records.extend(records)
        failures.extend(sheet_failures)

    # Remove only numeric timestamp transport files left by the former raw-only importer.
    for old in target.iterdir():
        if old.is_file() and TIMESTAMP_IMAGE.fullmatch(old.name):
            old.unlink()
    for suffix in ("_manifest.json", "_summary.md"):
        matches = sorted(source.rglob(f"{character_id}{suffix}"))
        if len(matches) == 1:
            shutil.copy2(matches[0], target / matches[0].name)

    qa_passed = sum(record.get("status") in {"QA", "OK"} for record in all_records)
    qa_failed = sum(record.get("status") == "FAIL" for record in all_records)
    expected_total = int(manifest.get("total_cells", len(outputs)))
    if len(outputs) != expected_total:
        raise ValueError(f"Total frame count mismatch: exported {len(outputs)}, manifest expects {expected_total}.")
    if failures or qa_failed:
        raise RuntimeError(f"Character QA failed: {qa_failed} of {len(all_records)} frames failed. " + "; ".join(failures[:8]))
    contact_sheet = Path(qa_dir) / f"{character_id}_contact_sheet.png"
    _write_contact_sheet(outputs, contact_sheet)
    return {
        "character_id": character_id, "destination": str(target),
        "sheets_declared": len(manifest["assets"]), "sheets_processed": len(imported_sources),
        "frames_exported": len(outputs), "qa_passed": qa_passed, "qa_failed": qa_failed,
        "source_mapping": source_mapping, "source_format": manifest.get("source_format"),
        "target_runtime_format": manifest.get("target_runtime_format"), "output_format": "webp",
        "keying_pipeline": "two_pass_v1", "background": "manifest-declared magenta",
        "contact_sheet": str(contact_sheet), "dry_run": False,
    }


def sync_character_assets(folder_id: str, game_assets_root: str | Path,
                          workdir: str | Path, report_path: str | Path,
                          *, dry_run: bool = False, character_id: str | None = None) -> dict[str, Any]:
    if not folder_id or not folder_id.strip():
        raise ValueError("A Google Drive character folder ID is required.")
    if character_id is None:
        raise ValueError("A character_id is required for a selected character import.")
    work = Path(workdir).resolve()
    if work.exists():
        shutil.rmtree(work)
    work.mkdir(parents=True, exist_ok=True)
    import gdown
    downloaded = gdown.download_folder(
        url=f"https://drive.google.com/drive/folders/{folder_id}",
        output=str(work), quiet=False, use_cookies=True, retries=3,
    )
    if downloaded is None:
        raise RuntimeError("Google Drive character folder download returned no files.")
    source_root = locate_character_root(work, character_id)
    result = process_character_assets(source_root, game_assets_root, character_id, dry_run=dry_run)
    result["drive_folder_id"] = folder_id
    result["downloaded_items"] = len(downloaded)
    report = Path(report_path)
    report.parent.mkdir(parents=True, exist_ok=True)
    report.write_text(json.dumps(result, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
    return result


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--folder-id", default=CHARACTER_FOLDER_ID)
    parser.add_argument("--root", default="game_assets")
    parser.add_argument("--workdir", default="build/character-drive-transfer")
    parser.add_argument("--report", default="build/character-import-report.json")
    parser.add_argument("--character-id", choices=CHARACTER_FOLDERS, required=True)
    parser.add_argument("--dry-run", action="store_true")
    args = parser.parse_args()
    result = sync_character_assets(
        args.folder_id, args.root, args.workdir, args.report,
        dry_run=args.dry_run, character_id=args.character_id,
    )
    print(json.dumps(result, ensure_ascii=False, indent=2))
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
