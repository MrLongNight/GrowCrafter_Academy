#!/usr/bin/env python3
"""Authoritative allow-list for scene IDs accepted by the asset pipeline."""
from __future__ import annotations

import argparse
from typing import Any

# Adding a scene is an explicit repository change: create its scene directory,
# then add its stable ID here. Folder/document names never create IDs implicitly.
SCENE_IDS = frozenset({
    "balkon_terrasse",
    "entsorgung",
    "gemeinschaftsgarten",
    "growshop",
    "job",
    "mutterpflanzen_growroom",
    "schlafzimmer",
    "stadt_strasse_01",
    "stadt_strasse_02",
    "stadtpark",
    "wohnzimmer",
})


def validate_scene_id(value: Any) -> str:
    if not isinstance(value, str) or value not in SCENE_IDS:
        allowed = ", ".join(sorted(SCENE_IDS))
        raise ValueError(f"Unknown scene ID {value!r}; not registered. Allowed IDs: {allowed}")
    return value


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("scene_id")
    args = parser.parse_args()
    print(validate_scene_id(args.scene_id))
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
