# Lane `ASSETS` — Sprites, 3-Dateien-Importer & GLB-Import

## `ASSETS-08` · `P0` · `OPEN` — 3-Dateien-Importer, gemeinsamer Maßstab & S01-Abnahme
- `tool/assets/process_game_assets.py` (v2.12.0): gemeinsamer Skalierungsfaktor je Sheet/Animationsgruppe, `bottom_center`-Anker (`top_left` für volle Layer).
- Padding-Tabellen in `lib/game/growshop_scene_stage.dart` & `seedshop_scene_stage.dart` entfernen.
- Erst `S01` per `[ci:screenshots=s01_growshop]` abnehmen, danach weitere Szenen.

## `ASSETS-05` · `P0` · `OPEN` — 3 Hero-Pflanzen-GLBs für `WORLD-06` bereitstellen
- Die geprüften CC0-Kandidaten aus `CHAR-07` (`hemp_bs` 1,3 MB geriggt, `sativa_plant_mods` 2,4 MB, `sativa_plant_fixed` 3,9 MB, `tools/plant_factory/`) inkl. Lizenzdaten sauber unter `game_assets/runtime/` + Manifest/`pubspec.yaml` einbinden.

## `ASSETS-06` · `P1` · `OPEN` — Kompakte Grafik-Lückenliste
- `docs/implementation/assets/ASSET_GAPS.md`: fehlende Grafiken getrennt nach 1.0 vs. v1.1+.

## `ASSETS-04` · `P0` · `IN_PROGRESS` — Placement S01/S02
- Verdacht S02 `anchor_source: top_left` vs. `anchor_applied: center`; nach `ASSETS-08` mit `[ci:screenshots=s01_growshop,s02_seedshop]` prüfen.
