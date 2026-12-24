#!/usr/bin/env python3
"""Validate and import non-scene asset packages (products, plant growth, harvest/vessels/UI)."""
from __future__ import annotations

import argparse
import hashlib
import json
import shutil
from collections import Counter
from pathlib import Path
from typing import Any

from PIL import Image

IMAGE_EXTENSIONS = {".png", ".jpg", ".jpeg", ".webp"}

PACKAGE_SPECS: dict[str, dict[str, Any]] = {
    "growshop_equipment": {
        "drive_folder_id": "1PEsOYTLxVwMQlZB9-dzFNiI-t-nhHwjb",
        "target_rel": "sprites/equipment",
        "manifest_hint": "growshop_equipment_manifest.json",
        "summary_hint": "growshop_equipment_summary.md",
        "catalog_rel": "runtime/data/growshop_catalog.json",
        "expected_count": 148,
        "description": "Growshop-Equipment/Produkt-Sheets (148 Produkte im Katalog, aktuell 128 im Drive).",
    },
    "seedshop_products": {
        "drive_folder_id": "1mH6nZNRy3nbc8Vs64b_Cndl-Vrhf52R4",
        "target_rel": "sprites/seedshop",
        "manifest_hint": "S02_seedshop_sprites_manifest.json",
        "summary_hint": "S02_seedshop_sprites_summary.md",
        "catalog_rel": "runtime/data/seedshop_catalog.json",
        "expected_count": 34,
        "description": "Seedshop-Produktkarten/Sheets (19 Seeds + 15 Stecklinge = 34 Produkte).",
    },
    "plant_growth_strains": {
        "drive_folder_id": "",
        "target_rel": "sprites/pflanzen",
        "manifest_hint": "plant_growth_strains_manifest.json",
        "summary_hint": "plant_growth_strains_summary.md",
        "catalog_rel": "runtime/data/seedshop_catalog.json",
        "expected_seed_strains": 19,
        "expected_clone_strains": 6,
        "expected_count": 25,
        "description": (
            "Wachstums-Bildsequenzen fürs Growzelt: 19 Seed-Strains + 6 Stecki-Strains "
            "(Hinweis: seedshop_catalog.json führt insgesamt 15 clone_* Produkte)."
        ),
    },
    "harvest_vessels_ui": {
        "drive_folder_id": "",
        "target_rel": "sprites",
        "manifest_hint": "harvest_vessels_ui_manifest.json",
        "summary_hint": "harvest_vessels_ui_summary.md",
        "allowed_subdirs": ("ernte", "gefaesse", "ui"),
        "description": "Ernte-, Gefäße-/Topf- und UI-Sprites (noch nicht im Drive).",
    },
}


def sha256(path: Path) -> str:
    digest = hashlib.sha256()
    with path.open("rb") as stream:
        for chunk in iter(lambda: stream.read(1024 * 1024), b""):
            digest.update(chunk)
    return digest.hexdigest()


def _load_catalog_ids(assets_root: Path, package: str) -> tuple[list[str], list[str], list[str]]:
    spec = PACKAGE_SPECS[package]
    catalog_rel = spec.get("catalog_rel")
    if not catalog_rel:
        return [], [], []
    catalog_path = assets_root / catalog_rel
    if not catalog_path.is_file():
        return [], [], []
    data = json.loads(catalog_path.read_text(encoding="utf-8"))
    products = data.get("products", [])
    all_ids = [str(p["id"]) for p in products if isinstance(p, dict) and p.get("id")]
    seed_ids = [str(p["id"]) for p in products if isinstance(p, dict) and p.get("unit_type") == "seeds"]
    clone_ids = [str(p["id"]) for p in products if isinstance(p, dict) and p.get("unit_type") == "clone"]
    return all_ids, seed_ids, clone_ids


def build_missing_drive_dry_run_report(package: str, assets_root: Path) -> dict[str, Any]:
    spec = PACKAGE_SPECS[package]
    all_ids, seed_ids, clone_ids = _load_catalog_ids(assets_root, package)
    report: dict[str, Any] = {
        "package": package,
        "status": "dry_run_awaiting_drive_upload",
        "drive_folder_id": spec["drive_folder_id"] or None,
        "target_dir": f"game_assets/{spec['target_rel']}",
        "expected_manifest": spec["manifest_hint"],
        "expected_summary": spec["summary_hint"],
        "description": spec["description"],
        "imported_files": 0,
        "warnings": ["Kein Drive-Ordner konfiguriert bzw. Paket noch nicht im Drive vorhanden."],
        "errors": [],
    }
    if package == "plant_growth_strains":
        report["expected_seed_strains"] = spec["expected_seed_strains"]
        report["expected_clone_strains"] = spec["expected_clone_strains"]
        report["catalog_seed_ids"] = seed_ids
        report["catalog_clone_ids"] = clone_ids
        if len(seed_ids) != spec["expected_seed_strains"]:
            report["warnings"].append(
                f"Katalog meldet {len(seed_ids)} Seed-Strains (erwartet {spec['expected_seed_strains']})."
            )
        if len(clone_ids) > spec["expected_clone_strains"]:
            report["warnings"].append(
                f"Katalog führt {len(clone_ids)} clone_* Produkte; Paket erwartet {spec['expected_clone_strains']} Stecki-Strains."
            )
    elif all_ids:
        report["catalog_product_count"] = len(all_ids)
    return report


def _find_single(source: Path, suffix_name: str, fallback_glob: str) -> Path | None:
    exact = sorted(p for p in source.rglob(suffix_name) if p.is_file())
    if exact:
        return exact[0]
    fallback = sorted(p for p in source.rglob(fallback_glob) if p.is_file())
    return fallback[0] if fallback else None


def _asset_filename_candidates(entry: dict[str, Any]) -> list[str]:
    names: list[str] = []
    for key in ("source_filename", "filename", "file", "drive_filename", "repo_target_path"):
        value = entry.get(key)
        if isinstance(value, str) and value.strip():
            names.append(Path(value.strip()).name)
    return list(dict.fromkeys(names))


def _extract_manifest_entries(manifest: dict[str, Any]) -> tuple[list[dict[str, Any]], str, int | None]:
    """Return (entries, schema_key, declared_total) for canonical and Drive manifests."""
    if isinstance(manifest.get("assets"), list) and manifest["assets"]:
        total = manifest.get("total_assets")
        return list(manifest["assets"]), "assets", int(total) if isinstance(total, int) else None
    if isinstance(manifest.get("items"), list) and manifest["items"]:
        total = manifest.get("images_count") or manifest.get("total_assets")
        return list(manifest["items"]), "items", int(total) if isinstance(total, int) else None
    if isinstance(manifest.get("products"), list) and manifest["products"]:
        entries: list[dict[str, Any]] = []
        for entry in manifest["products"]:
            if isinstance(entry, dict):
                entries.append(entry)
        for group_key in ("breeder_logos", "promo_banners"):
            for entry in manifest.get(group_key, []) or []:
                if isinstance(entry, dict):
                    copy = dict(entry)
                    copy.setdefault("id", entry.get("breeder_id") or entry.get("sheet_id"))
                    copy.setdefault("layer", "l2_dynamic")
                    entries.append(copy)
        counts = manifest.get("counts") if isinstance(manifest.get("counts"), dict) else {}
        total = counts.get("total_sheets")
        return entries, "products", int(total) if isinstance(total, int) else None
    return [], "", None


def _resolve_target_path(assets_root: Path, package: str, entry: dict[str, Any], source_file: Path) -> Path:
    spec = PACKAGE_SPECS[package]
    raw_target = entry.get("repo_target_path") or entry.get("repo_path")
    if isinstance(raw_target, str) and raw_target.strip():
        rel = Path(raw_target.strip())
        if rel.parts and rel.parts[0] == "game_assets":
            rel = Path(*rel.parts[1:])
        # Canonicalize legacy Growshop manifest target `game_assets/equipment/...` into `game_assets/sprites/equipment/...`.
        if package == "growshop_equipment" and rel.parts and rel.parts[0] == "equipment":
            rel = Path("sprites", *rel.parts)
        candidate = (assets_root / rel).resolve()
        root_resolved = assets_root.resolve()
        if not candidate.is_relative_to(root_resolved):
            raise ValueError(f"Unsafe repo_target_path outside game_assets: {raw_target}")
        if package == "harvest_vessels_ui":
            allowed = spec["allowed_subdirs"]
            if len(rel.parts) < 3 or rel.parts[0] != "sprites" or rel.parts[1] not in allowed:
                raise ValueError(
                    f"Target for {package} must live under game_assets/sprites/{{{','.join(allowed)}}}/: {raw_target}"
                )
        return candidate
    if package == "harvest_vessels_ui":
        raise ValueError(f"Asset entry {entry.get('id', source_file.name)} requires repo_target_path.")
    return (assets_root / spec["target_rel"] / source_file.name).resolve()


def validate_and_import_package(
    package: str,
    source: Path,
    assets_root: Path,
    *,
    dry_run: bool = False,
    output_format: str = "preserve",
) -> dict[str, Any]:
    if package not in PACKAGE_SPECS:
        raise ValueError(f"Unknown package {package!r}; allowed: {', '.join(PACKAGE_SPECS)}")
    if not source.is_dir():
        raise ValueError(f"Source directory does not exist: {source}")

    spec = PACKAGE_SPECS[package]
    manifest_path = _find_single(source, spec["manifest_hint"], "*manifest*.json")
    summary_path = _find_single(source, spec["summary_hint"], "*summary*.md")
    warnings: list[str] = []
    errors: list[str] = []

    if manifest_path is None:
        errors.append(f"Manifest fehlt (erwartet {spec['manifest_hint']} oder *manifest*.json).")
        return {
            "package": package,
            "status": "failed",
            "errors": errors,
            "warnings": warnings,
            "asset_count": 0,
            "imported_files": 0,
        }
    if summary_path is None:
        warnings.append(f"Summary fehlt ({spec['summary_hint']}).")

    manifest = json.loads(manifest_path.read_text(encoding="utf-8"))
    assets, schema_key, declared_total = _extract_manifest_entries(manifest)
    if not assets:
        errors.append("Manifest enthält kein nicht-leeres assets[]-, items[]- oder products[]-Array.")
        return {
            "package": package,
            "status": "failed",
            "manifest": manifest_path.name,
            "errors": errors,
            "warnings": warnings,
            "asset_count": 0,
            "imported_files": 0,
        }

    if declared_total is not None and declared_total != len(assets):
        warnings.append(
            f"Manifest total={declared_total} ({schema_key}) weicht von len={len(assets)} ab (nur tatsächliche Einträge zählen)."
        )

    files_by_name: dict[str, list[Path]] = {}
    for p in source.rglob("*"):
        if p.is_file() and p.suffix.lower() in IMAGE_EXTENSIONS:
            files_by_name.setdefault(p.name.casefold(), []).append(p)

    seen_ids: set[str] = set()
    seen_targets: set[Path] = set()
    records: list[dict[str, Any]] = []
    layer_counts: Counter[str] = Counter()
    imported_count = 0

    for idx, entry in enumerate(assets):
        if not isinstance(entry, dict):
            errors.append(f"{schema_key}[{idx}] ist kein Objekt.")
            continue
        asset_id = str(
            entry.get("id")
            or entry.get("product_id")
            or entry.get("breeder_id")
            or entry.get("sheet_id")
            or f"asset_{idx}"
        )
        if asset_id in seen_ids:
            errors.append(f"Doppelte Asset-ID: {asset_id}")
            continue
        seen_ids.add(asset_id)
        layer = str(entry.get("layer") or entry.get("z_layer") or "l2_dynamic")
        layer_counts[layer] += 1

        candidates = _asset_filename_candidates(entry)
        matched: Path | None = None
        for cand in candidates:
            hits = files_by_name.get(cand.casefold(), [])
            if len(hits) == 1:
                matched = hits[0]
                break
            if len(hits) > 1:
                errors.append(f"{asset_id}: mehrdeutiger Dateiname {cand} ({len(hits)} Treffer).")
                break
        if matched is None:
            if not any(asset_id in err for err in errors):
                errors.append(f"{asset_id}: Quelldatei nicht gefunden ({candidates}).")
            continue

        try:
            with Image.open(matched) as img:
                img.verify()
            with Image.open(matched) as img:
                width, height = img.size
        except Exception as exc:
            errors.append(f"{asset_id} ({matched.name}): Bild defekt ({exc}).")
            continue

        try:
            target = _resolve_target_path(assets_root, package, entry, matched)
        except ValueError as exc:
            errors.append(str(exc))
            continue

        if target in seen_targets:
            errors.append(f"{asset_id}: doppelter Zielpfad {target}.")
            continue
        seen_targets.add(target)

        record: dict[str, Any] = {
            "id": asset_id,
            "source": matched.name,
            "target": str(target.relative_to(assets_root.resolve())),
            "width": width,
            "height": height,
            "layer": layer,
            "sha256": sha256(matched),
        }
        for meta_key in ("mode", "columns", "rows", "frame_count", "cell_order", "zone", "anchor", "mvp"):
            if meta_key in entry:
                record[meta_key] = entry[meta_key]
        records.append(record)

        if not dry_run:
            target.parent.mkdir(parents=True, exist_ok=True)
            if output_format == "webp" and matched.suffix.lower() != ".webp":
                webp_target = target.with_suffix(".webp")
                with Image.open(matched) as img:
                    img.save(webp_target, format="WEBP", quality=90)
            else:
                shutil.copy2(matched, target)
            imported_count += 1

    # Catalog coverage hints (warnings, not hard failures, so partial deliveries still import cleanly).
    all_ids, seed_ids, clone_ids = _load_catalog_ids(assets_root, package)
    if package == "growshop_equipment" and all_ids:
        matched_ids = {
            str(e.get("product_id") or e.get("id") or "")
            for e in assets
            if isinstance(e, dict)
        }
        missing = sorted(pid for pid in all_ids if pid not in matched_ids)
        extra = sorted(pid for pid in matched_ids if pid and pid not in all_ids)
        if missing:
            warnings.append(
                f"{len(missing)}/{len(all_ids)} Katalog-Produkte noch ohne Sheet: {', '.join(missing[:10])}"
                + (" …" if len(missing) > 10 else "")
            )
        if extra:
            warnings.append(f"Extra-Sheets außerhalb growshop_catalog.json: {', '.join(extra)}")
    elif package == "seedshop_products" and all_ids:
        matched_ids = {
            str(e.get("product_id") or "")
            for e in manifest.get("products", [])
            if isinstance(e, dict)
        }
        missing = sorted(pid for pid in all_ids if pid not in matched_ids)
        if missing:
            warnings.append(
                f"{len(missing)}/{len(all_ids)} Seedshop-Katalog-Produkte noch ohne Sheet: {', '.join(missing)}"
            )
    elif package == "plant_growth_strains":
        if len(assets) < spec["expected_count"]:
            warnings.append(
                f"{len(assets)}/{spec['expected_count']} Wachstums-Sequenzen vorhanden "
                f"(Soll: {spec['expected_seed_strains']} Seed- + {spec['expected_clone_strains']} Stecki-Strains)."
            )
        if len(clone_ids) > spec["expected_clone_strains"]:
            warnings.append(
                f"Hinweis: seedshop_catalog.json enthält {len(clone_ids)} clone_* Produkte (Paket-Ziel: {spec['expected_clone_strains']})."
            )

    if not dry_run and not errors:
        dest_dir = assets_root / spec["target_rel"]
        dest_dir.mkdir(parents=True, exist_ok=True)
        shutil.copy2(manifest_path, dest_dir / manifest_path.name)
        if summary_path is not None:
            shutil.copy2(summary_path, dest_dir / summary_path.name)

    return {
        "package": package,
        "manifest_schema": schema_key,
        "status": "failed" if errors else ("dry_run_ok" if dry_run else "imported"),
        "manifest": manifest_path.name,
        "summary": summary_path.name if summary_path else None,
        "asset_count": len(assets),
        "validated_count": len(records),
        "imported_files": imported_count,
        "layer_counts": dict(layer_counts),
        "warnings": warnings,
        "errors": errors,
        "records": records,
    }


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--package", required=True, choices=sorted(PACKAGE_SPECS))
    parser.add_argument("--source", type=Path, help="Downloaded source folder (optional on dry-run without Drive)")
    parser.add_argument("--root", type=Path, default=Path("game_assets"))
    parser.add_argument("--report", type=Path, required=True)
    parser.add_argument("--output-format", choices=("preserve", "webp"), default="preserve")
    parser.add_argument("--dry-run", action="store_true")
    args = parser.parse_args()

    if args.source is None or (args.dry_run and not args.source.exists()):
        if not args.dry_run:
            raise SystemExit(
                f"Paket {args.package} hat keinen heruntergeladenen Quellordner. "
                "Bitte drive_folder_id angeben oder zuerst in Google Drive hochladen."
            )
        report = build_missing_drive_dry_run_report(args.package, args.root)
    else:
        report = validate_and_import_package(
            args.package,
            args.source,
            args.root,
            dry_run=args.dry_run,
            output_format=args.output_format,
        )

    args.report.parent.mkdir(parents=True, exist_ok=True)
    args.report.write_text(json.dumps(report, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
    print(f"{args.package}: status={report['status']} assets={report.get('asset_count', 0)} imported={report.get('imported_files', 0)}")
    for warn in report.get("warnings", []):
        print(f"WARN: {warn}")
    for err in report.get("errors", []):
        print(f"ERROR: {err}")
    return 1 if report["status"] == "failed" else 0


if __name__ == "__main__":
    raise SystemExit(main())
