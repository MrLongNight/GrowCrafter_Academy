# Lane `ASSETS` — Sprites, Pipeline & Import-Gates

> Im Chat nur kurz; Details hier.

## `ASSETS-04` · `P0` · `IN_PROGRESS` — Placement S01/S02
- Keine Koordinaten ohne echtes Rendering ändern. Verdacht: S02-Metadaten `anchor_source: top_left` vs. `anchor_applied: center`.
- Fehlender Lauf zu `fdc9f76`: siehe `DEV-07`. Tag im letzten Commit neu auslösen: `[ci:screenshots=s01_growshop,s02_seedshop]`.
- Mit `WORLD-01/05` abstimmen, nicht doppelt ändern.

## `ASSETS-07` · `P0` · `OPEN` — Wachstumssprites aus CC0-3D-Modellen (ersetzt `ASSETS-05`)
- **Scope:** `tools/plant_factory/**`, CI-Workflow, `game_assets/runtime/sprites/**`, Manifest.
- **Schritt 1:** `hemp_bs`, `sativa_plant_mods`, `sativa_plant_fixed` mit fester Kamera, Toon-Shader und Outline als Vergleichsblatt vor dem Zelt-Hintergrund rendern. Nutzer wählt.
- **Schritt 2:** Gewähltes Modell in Phasen Keimling, Vegetativ, Blüte, Reif plus Stressvarianten als WebP rendern.
- Quellen (Google Drive, nie ins Repo): Ordner `1oMDRlh3lT0jID0uW-rYg5fuGXAXGVZG_`. Befunde in `CHAR-06/07` (Git-Historie von `tasks/CHAR.md`, Stand `03657b76`). Lizenzbeleg je Modell ablegen.

## `ASSETS-06` · `P1` · `OPEN` — Grafik-Lückenliste 1.0
- Exakte Dateiliste mit Größe und Zielpfad: Ernte/UI, für 1.0 nötige `sem*`-Sheets, lesbare `seedshop_products`-Namen. Ohne `clone_*`, `S07`, `S09`.

## `ASSETS-01` · `P2` · `OPEN` — `out_sh_t3_02` ergänzen oder aus Mapping nehmen
