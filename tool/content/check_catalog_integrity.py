#!/usr/bin/env python3
"""Cross-check GrowCrafter catalogs, skill-tree unlocks and equipment mappings."""
from __future__ import annotations

import argparse
import json
import sys
from pathlib import Path
from typing import Any


def _unique_ids(items: Any, key: str, label: str, errors: list[str]) -> set[str]:
    found: set[str] = set()
    if not isinstance(items, list):
        errors.append(f"{label} must be an array")
        return found
    for index, item in enumerate(items):
        if not isinstance(item, dict):
            errors.append(f"{label}[{index}] must be an object")
            continue
        value = item.get(key)
        if not isinstance(value, str) or not value.strip():
            errors.append(f"{label}[{index}].{key} must be a non-empty string")
        elif value in found:
            errors.append(f"duplicate {label} {key}: {value}")
        else:
            found.add(value)
    return found


def validate_catalogs(skill: dict[str, Any], grow: dict[str, Any],
                      seed: dict[str, Any], mapping: dict[str, Any]) -> list[str]:
    errors: list[str] = []
    grow_products = grow.get("products")
    seed_products = seed.get("products")
    entries = mapping.get("entries")
    grow_ids = _unique_ids(grow_products, "id", "growshop.products", errors)
    seed_ids = _unique_ids(seed_products, "id", "seedshop.products", errors)
    _unique_ids(grow.get("brands"), "brand_id", "growshop.brands", errors)
    _unique_ids(seed.get("breeders"), "breeder_id", "seedshop.breeders", errors)
    stage_ids: set[str] = set()
    unit_ids: set[str] = set()
    categories: set[str] = set()
    for track in skill.get("tracks", []):
        if not isinstance(track, dict):
            errors.append("skill_tree.tracks entries must be objects")
            continue
        for stage in track.get("stages", []):
            if not isinstance(stage, dict):
                errors.append(f"{track.get('track_id', '?')}: stage must be an object")
                continue
            sid = stage.get("stage_id")
            if not isinstance(sid, str) or not sid.strip() or sid in stage_ids:
                errors.append(f"invalid or duplicate stage_id: {sid!r}")
            else:
                stage_ids.add(sid)
            prereqs = stage.get("prerequisite_stage_ids", [])
            if not isinstance(prereqs, list):
                errors.append(f"{sid}: prerequisite_stage_ids must be an array")
            else:
                for prereq in prereqs:
                    if prereq not in stage_ids and prereq not in {
                        s.get("stage_id") for t in skill.get("tracks", []) if isinstance(t, dict)
                        for s in t.get("stages", []) if isinstance(s, dict)
                    }:
                        errors.append(f"{sid}: unknown prerequisite stage {prereq}")
            for unit in stage.get("units", []):
                if not isinstance(unit, dict):
                    errors.append(f"{sid}: unit must be an object")
                    continue
                uid = unit.get("unit_id")
                if not isinstance(uid, str) or not uid.strip() or uid in unit_ids:
                    errors.append(f"invalid or duplicate unit_id: {uid!r}")
                else:
                    unit_ids.add(uid)
                unlocks = unit.get("unlocks_categories", [])
                if not isinstance(unlocks, list):
                    errors.append(f"{uid}: unlocks_categories must be an array")
                else:
                    categories.update(x for x in unlocks if isinstance(x, str))
    seminar_ids = _unique_ids(skill.get("special_seminars"), "seminar_id", "skill_tree.special_seminars", errors)
    valid_unlocks = stage_ids | unit_ids | seminar_ids
    for label, products in (("growshop", grow_products), ("seedshop", seed_products)):
        if not isinstance(products, list):
            continue
        for product in products:
            if not isinstance(product, dict):
                continue
            pid = product.get("id")
            price = product.get("price_eur")
            if isinstance(price, bool) or not isinstance(price, (int, float)) or price <= 0:
                errors.append(f"{label} {pid}: price_eur must be positive")
            for key in ("category", "subcategory") if label == "growshop" else ("unit_type",):
                if not isinstance(product.get(key), str) or not product[key].strip():
                    errors.append(f"{label} {pid}: {key} must be non-empty")
            unlocks = product.get("unlock_any_of", [])
            if not isinstance(unlocks, list):
                errors.append(f"{label} {pid}: unlock_any_of must be an array")
            else:
                for unlock in unlocks:
                    if unlock not in valid_unlocks:
                        errors.append(f"{label} {pid}: unknown unlock reference {unlock}")
            if label == "growshop" and product.get("brand_id") not in {
                b.get("brand_id") for b in grow.get("brands", []) if isinstance(b, dict)
            }:
                errors.append(f"growshop {pid}: unknown brand_id {product.get('brand_id')}")
            if label == "seedshop" and product.get("breeder_id") not in {
                b.get("breeder_id") for b in seed.get("breeders", []) if isinstance(b, dict)
            }:
                errors.append(f"seedshop {pid}: unknown breeder_id {product.get('breeder_id')}")
    catalog_categories = {
        product.get("category") for product in grow_products or []
        if isinstance(product, dict) and isinstance(product.get("category"), str)
    }
    for category in sorted(categories - catalog_categories):
        errors.append(f"skill tree unlock references unknown growshop category {category}")
    for category in sorted(catalog_categories - categories):
        errors.append(f"growshop category has no skill-tree unlock reference {category}")

    mapping_ids = _unique_ids(entries, "product_id", "equipment_mapping.entries", errors)
    for pid in sorted(grow_ids - mapping_ids):
        errors.append(f"equipment mapping missing growshop product {pid}")
    for pid in sorted(mapping_ids - grow_ids):
        errors.append(f"equipment mapping references unknown growshop product {pid}")
    if isinstance(entries, list):
        for entry in entries:
            if not isinstance(entry, dict):
                continue
            slots = entry.get("equipment_slots")
            if not isinstance(slots, list) or not slots or any(not isinstance(x, str) or not x.strip() for x in slots):
                errors.append(f"{entry.get('product_id')}: equipment_slots must be a non-empty string array")
            elif len(slots) != len(set(slots)):
                errors.append(f"{entry.get('product_id')}: duplicate equipment slot")
            maximum = entry.get("max_installed")
            if isinstance(maximum, bool) or not isinstance(maximum, int) or maximum <= 0:
                errors.append(f"{entry.get('product_id')}: max_installed must be positive")
    known_slots = {slot for entry in entries or [] if isinstance(entry, dict)
                   for slot in entry.get("equipment_slots", []) if isinstance(slot, str)}
    for dependency in mapping.get("slot_dependencies", []):
        if not isinstance(dependency, dict):
            errors.append("slot_dependencies entries must be objects")
            continue
        slot, required = dependency.get("slot"), dependency.get("requires")
        if slot not in known_slots:
            errors.append(f"slot dependency references unknown slot {slot}")
        if not isinstance(required, list) or not required:
            errors.append(f"{slot}: requires must be a non-empty array")
        else:
            for item in required:
                if item not in known_slots:
                    errors.append(f"{slot}: required unknown slot {item}")
    return errors


def validate_directory(directory: Path) -> list[str]:
    names = ("skill_tree.json", "growshop_catalog.json", "seedshop_catalog.json",
             "growshop_equipment_mapping.json")
    try:
        docs = [json.loads((directory / name).read_text(encoding="utf-8")) for name in names]
    except (OSError, UnicodeError, json.JSONDecodeError) as error:
        return [f"cannot read valid UTF-8 JSON: {error}"]
    if not all(isinstance(doc, dict) for doc in docs):
        return ["all source files must contain JSON objects"]
    return validate_catalogs(*docs)


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("directory", type=Path, help="Directory containing the four source JSON files")
    errors = validate_directory(parser.parse_args().directory)
    if errors:
        print("\n".join(errors), file=sys.stderr)
        return 1
    print("Catalog and skill-tree integrity validation passed.")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
