# Lane `WORLD` — Szenen, Assets, 3D-Pflanzen & Charakter

> Vereint `WORLD` + `ASSETS` + `CHAR`. **Scope:** `lib/game/**`, `lib/ui/game/**`, `tool/assets/**`, `tools/**`, `assets/shaders/**`, `game_assets/scenes/**`, `game_assets/runtime/scenes/**`, `game_assets/runtime/characters/**`, `game_assets/runtime/plants/**`, `.github/workflows/assets-build-hero-plant.yml`, `pubspec.yaml`, `test_screenshots/**`. **Lese-Quelle:** `docs/architecture/PLANT_3D_TIMELAPSE_SPEC.md` (explizit freigegeben).
> **Hinweis:** `pre-commit.ci - push: error during ci config` ignorieren (keine `.pre-commit-config.yaml`) — maßgeblich ist nur `DEV · Build Pipeline`.
> **10-Min.-Takt & Entblockungs-Regel (1 Task/Lauf):** Alle referenzierten `docs/**` sind zum **Lesen** freigegeben. Pro Lauf **genau einen** Task direkt per GitHub-Connector auf `main` umsetzen (1 bis wenige Einzeldatei-Commits `[<TASK-ID>]`, kein lokales Git/Flutter/Rebase nötig; `pre-commit.ci` ignorieren). Läuft `DEV · Build Pipeline` für einen vorigen Task noch, direkt nächsten `OPEN`-Task mit anderen Ziel-Dateien starten; bei echtem Blocker max. 1 Bullet (`BLOCKED`) und sofort nächsten `OPEN`-Task wählen.

## `WORLD-13` · `P0` · `OPEN` — Szenen-Verdrahtung S03: Schlafzimmertür (S04) + Balkontür (S07)
- **Ziel-Dateien:** `lib/ui/game/world_stage_screen.dart`, `lib/game/walker_character.dart`, `test/game/walker_and_world_stage_test.dart`
- Entblockt (beide Cleanplates vom QM visuell geprüft; `showBadge`/`badgeIcon` aus [`qm-draft-world13-15.patch`](../qm-draft-world13-15.patch) noch nicht in `walker_character.dart` übernommen):
  - `S03_wohnzimmer/l1_base/cleanplate_full.webp` (Hauptansicht): linke Glastür = Balkontür → `S07` (`x ≈ 0.27–0.40, y ≈ 0.38–0.79`).
  - `S03_wohnzimmer/l1_base/opposite_view_full.webp` (Gegenansicht): rechte Holztür = Schlafzimmertür → `S04` (`x ≈ 0.86–0.96, y ≈ 0.22–0.90`). Badges sichtbar; S04/S07 nur über S03 erreichbar. `[ci:screenshots=s03_wohnzimmer]`

## `WORLD-01` · `P0` · `OPEN` — S02 Seedshop (separates Gebäude, 3 Subszenen)
- **Ziel-Dateien:** `lib/ui/shop/seedshop_screen.dart`, `lib/game/seedshop_scene_stage.dart`, `test/ui/shop/seedshop_screen_test.dart`
- Entblockt (Pfad korrigiert: `seedshop_screen.dart`, nicht `dmi_seedshop_screen.dart`). Alle 3 Raum-Cleanplates liegen geprüft unter `game_assets/runtime/scenes/S02_seedshop/`:
  - (1) Tresen: `l0_behind/commercial_counter_closeup_full.webp`; (2) Showroom / Blick Schleuse: `l0_behind/commercial_showroom_airlock_full.webp`; (3) Mutterpflanzenraum innen: `l1_base/cleanplate_full.webp` (+ `l2_dynamic/mother_plants_giant_woody_wind_*`). Übergänge, Hotspots & 16:9/20:9 testen (`[ci:screenshots=s02_seedshop]` `[ci:android=03_s02_seedshop]`).

## `WORLD-16` · `P0` · `OPEN` — Stadtkarten-Pin `S03` kalibrieren & WORLD-14/15-Screenshots nachholen
- **Ziel-Dateien:** `lib/ui/game/city_map_screen.dart`, `test/ui/game/city_map_screen_test.dart`
- In `game_assets/scenes/city_map/l1_base/city_master.webp` liegt das Wohnhaus mit Balkonen bei `x ≈ 0.24–0.37, y ≈ 0.58–0.86` (Pin `s03Wohnzimmer` steht noch bei `0.19, 0.44` über den Reihenhäusern darüber). Pin auf das Wohnhaus kalibrieren (übrige 5 Pins sind bereits passend) und in `city_map_screen_test.dart` absichern.
- Holt zudem die durch `cancel-in-progress` übersprungenen Screenshots der abgenommenen Tasks `WORLD-14`/`WORLD-15` nach: `[ci:screenshots=city_map,s04_grow_room]`.

## `WORLD-12` · `P1` · `OPEN` — 360°-Pflanzen-Inspektor (Lupe) für Diagnose & Ernte-Check
- **Ziel-Dateien (neu anlegen):** `lib/game/plant_3d_inspector_modal.dart`, `test/game/plant_3d_inspector_modal_test.dart`
- Beim Antippen einer Pflanze im Growzelt öffnet sich eine Zoom-Ansicht der gewählten 3D-Pflanze mit `OrbitCameraController` (360° drehbar) und Raycast-Picking auf Blätter/Buds (mit Headless-Fallback für Tests). Widget-Test + `[ci:screenshots=s04_grow_room_open]`.

## `WORLD-03` · `P1` · `OPEN` — `S10` Entsorgung anbinden
- **Ziel-Dateien (neu anlegen):** `lib/ui/game/disposal_screen.dart`, `test/ui/game/disposal_screen_test.dart`
- Layout, Freigabe-Flag und Entsorgungs-Flow (`GAME-09`) mit Widget-Test + `[ci:screenshots=s10_entsorgung]`.

## `ASSETS-06` · `P1` · `OPEN` — Grafik-Lückenliste
- **Ziel-Dateien (neu anlegen):** `docs/implementation/assets/ASSET_GAPS.md`
- Fehlende Grafiken über S01–S10 und Charaktere getrennt nach 1.0 vs. v1.1+ erfassen (aktuell fehlen in `game_assets/runtime/scenes/`: `S07_balkon`, `S09_job_lager`, `S10_entsorgung`; `[skip ci]`).

## `CHAR-10` · `P1` · `OPEN` — Touch-Steuerung & persistenter Kleiderschrank
- **Ziel-Dateien (neu anlegen):** `lib/game/character/wardrobe_persistence.dart`, `test/game/character/wardrobe_persistence_test.dart`
- Lücken bei Laufwegen und Outfit-Persistenz schließen (`[ci:screenshots=s03_wohnzimmer]`).

## `WORLD-04` · `P1` · `OPEN` — S04 Zelt-HUD/Tagebuch
- **Ziel-Dateien:** `lib/ui/game/grow_room_screen.dart`, `test/ui/game/grow_room_screen_test.dart`
- `WORLD-15` ist abgeschlossen (echte S04-Cleanplates + reales `GrowJournal`). HUD-/Tagebuchhöhe auf 16:9 & 20:9 prüfen und absichern (`[ci:screenshots=s04_grow_room]` `[ci:viewport=phone_20_9]` `[ci:android=05_s04_grow_room]`).

## `WORLD-10` · `P2` · `OPEN` — Hotspot-/Viewport-Durchgang aller 1.0-Szenen
- **Ziel-Dateien (neu anlegen):** `test/ui/game/scene_hotspots_accessibility_test.dart`
- Automatisierter Check: alle Hotspots ≥ 48 dp, keine Sackgassen, `[ci:viewport=all]`.

## `WORLD-06B` · `P2` · `OPEN` — Optionales Custom-`.fmat`-Shader-Upgrade für 3D-Pflanzen
- **Ziel-Dateien (neu anlegen):** `assets/shaders/plant_comic.fmat`, `tool/assets/build_plant_shader.py`
- Optionales Upgrade auf `plant_comic.fmat` mit `plant_symptom_mask.webp` + Vertex-Color `Col` (Blattspitzen-Verbrennung, Mehltau-Rauschen, Herbst-Fade) und `.fsceneb`-Build-Hook.

## `CHAR` — Ausgelagert nach [`CHAR.md`](CHAR.md)
- 3D-Charakter-Pipeline (`CHAR-15F`, `CHAR-15I`, `CHAR-15G`, `CHAR-15H` offen in [`docs/implementation/tasks/CHAR.md`](CHAR.md)).

## `CHAR-11` · `P2` · `BLOCKED` — 2D-C01-Altlasten entfernen
- Erst nach Referenzsuche + Nutzer-`JA`.
