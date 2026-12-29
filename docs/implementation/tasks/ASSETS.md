# Lane `ASSETS` — Sprites, Pipeline & Import-Gates

> Im Chat nur kurz; Details hier. Max. 5 `OPEN`-Tasks.

## `ASSETS-08` · `P0` · `OPEN` — 3-Dateien-Importer, gemeinsamer Maßstab & S01-Abnahme
- **Ziel:** Importer auf die neue 3-Dateien-Struktur umstellen, gemeinsamen Maßstab je Sheet/Animation erzwingen, Renderer-Padding-Tabellen entfernen und den aktuellen `main`-CI-Fehler beheben.
- **Scope:** `tool/assets/process_game_assets.py`, `tool/assets/test_s01_growshop_scene_manifest.py`, `lib/game/growshop_scene_stage.dart`, `lib/game/seedshop_scene_stage.dart`, `game_assets/**` (nur nach Gate).
- **Abhängigkeiten:** keine (blockiert `WORLD-01` wegen Datei-Überschneidung).
- **Schritte:**
  1. Gemeinsamer Skalierungsfaktor je Sheet bzw. Animationsgruppe statt je Zelle; Anker `bottom_center` konsistent anwenden; volle Layer behalten `top_left`.
  2. `assets_meta.json` um native Zellgröße, Skalierungsfaktor, Alpha-Bounds und Anker-Abstand ergänzen; Processor-Version `2.12.0`.
  3. Handgepflegte Padding-Tabellen in `growshop_scene_stage.dart` und `seedshop_scene_stage.dart` entfernen.
  4. CI-Fehler aus Run `52439106565` (`tool/assets/test_s01_growshop_scene_manifest.py:65`, `test_every_approved_frame_is_present_in_runtime_bundle`) beheben.
  5. Gate: **Erst `S01` abnehmen** (Vorher/Nachher-Screenshots), danach weitere Szenen reprocessen.
- **Abnahme:** Python-Tests + `test_s01_growshop_scene_manifest.py` grün; `[ci:screenshots=s01_growshop]` zeigt korrekte Größe und Bodenkontakt ohne Abschneiden.

## `ASSETS-06` · `P1` · `OPEN` — Vollständige Grafik-Lückenliste (gestuft nach Stufe 1–5)
- **Ziel:** Exakte Dateiliste mit Zielpfad und Größe für fehlende Assets (Ernte/UI, `sem*`-Sheets, `seedshop_products`, später `S07`/`S09`/`clone_*` getrennt markiert).
- **Scope:** `docs/implementation/assets/ASSET_GAPS.md`.
- **Abhängigkeiten:** keine.
- **Schritte:** Ist-Bestand gegen Kataloge/Szenen abgleichen, nach Stufe 1 (1.0) vs. Stufe 5 (v1.1+) trennen.
- **Abnahme:** Tabelle mit ID, Zielpfad, Auflösung, Priorität und Stufe.

## `ASSETS-04` · `P0` · `IN_PROGRESS` — Placement S01/S02
- **Stand:** Verdacht S02-Metadaten `anchor_source: top_left` vs. `anchor_applied: center`; Koordinaten nicht blind ändern.
- **Offen:** Mit `ASSETS-08` abgleichen, danach `[ci:screenshots=s01_growshop,s02_seedshop]`.

## `ASSETS-07` · `P1` · `BLOCKED` — Wachstumssprites aus CC0-3D-Modellen
- **Ziel:** Gewähltes 3D-Pflanzenmodell in Wachstumsphasen + Stressvarianten als WebP rendern (oder direkt als 3D in `flutter_scene` übernehmen, je nach `LAB-01`).
- **Scope:** `tools/plant_factory/**`, `game_assets/runtime/sprites/**`, Manifest.
- **Abhängigkeiten:** **wartet auf `LAB-01`** (Entscheidung 2D-Pre-Render vs. echtes 3D im Zelt).
- **Ursache (BLOCKED):** `LAB-01`-Messbericht und Nutzer-Freigabe stehen noch aus.
