#!/usr/bin/env python3
"""Authoritative registry of the eleven canonical GrowCrafter scene IDs."""
from __future__ import annotations

import argparse
from typing import Any

# IDs are stable API values shared by code, asset paths, manifests and workflows.
# Display names and functions are kept here as the single source of truth.
SCENES = {
    "S01_growshop": {"name": "Growshop (Innenraum)", "function": "Einkauf, Beratung & Equipment-Hub"},
    "S02_seedshop": {"name": "Seedshop / Mutterpflanzen-Growraum", "function": "Saatgut, Stecklinge & Verkaufstresen"},
    "S03_wohnzimmer": {"name": "Wohnzimmer", "function": "Haupt-Wohnraum, Lernen (Tablet/E-Book), Freizeit & Easter Eggs"},
    "S04_schlafzimmer": {"name": "Schlafzimmer", "function": "Privater Indoor-Anbauraum (Standort des Growzelts)"},
    "S05_schlafzimmer_growzelt": {"name": "Growzelt-Innenansicht", "function": "Pflegeansicht für bis zu 3 Töpfe"},
    "S06_stadtstrasse_01": {"name": "Wohnstraße (Heimat-Kiez)", "function": "Übergang Wohnung und Stadt"},
    "S07_stadtstrasse_02": {"name": "Einkaufsstraße (Growshop-Meile)", "function": "Übergang zum Growshop"},
    "S08_balkon": {"name": "Balkon (2. OG)", "function": "Outdoor-Anbau direkt am Wohnzimmer"},
    "S09_stadtpark": {"name": "Stadtpark", "function": "Öffentliche Erholungs- & Lauf-Szene"},
    "S10_job_lager": {"name": "Nebenjob – Warenlager / Logistik", "function": "Geld verdienen"},
    "S11_entsorgung": {"name": "Entsorgungs-Station (Innenhof)", "function": "KCanG-konforme Überschuss-Vernichtung (> 50 g)"},
}
SCENE_IDS = frozenset(SCENES)


def validate_scene_id(value: Any) -> str:
    if not isinstance(value, str) or value not in SCENE_IDS:
        allowed = ", ".join(SCENES)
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
