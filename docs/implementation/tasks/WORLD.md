# Lane `WORLD` — Szenen, Assets, 3D-Pflanzen & Charakter

> Vereint `WORLD` + `ASSETS` + `CHAR`. **Scope:** `lib/game/**`, `lib/ui/game/**`, `tool/assets/**`, `tools/**`, `assets/shaders/**`, `game_assets/scenes/**`, `game_assets/runtime/scenes/**`, `game_assets/runtime/characters/**`, `game_assets/runtime/plants/**`, `.github/workflows/assets-build-hero-plant.yml`, `pubspec.yaml`, `test_screenshots/**`. **Lese-Quelle:** `docs/architecture/PLANT_3D_TIMELAPSE_SPEC.md` (explizit freigegeben).
> **Hinweis:** `pre-commit.ci - push: error during ci config` ignorieren (keine `.pre-commit-config.yaml`) — maßgeblich ist nur `DEV · Build Pipeline`.
> **10-Min.-Takt & Entblockungs-Regel (1 Task/Lauf):** Alle referenzierten `docs/**` sind zum **Lesen** freigegeben. Pro Lauf **genau einen** Task direkt per GitHub-Connector auf `main` umsetzen (1 bis wenige Einzeldatei-Commits `[<TASK-ID>]`, kein lokales Git/Flutter/Rebase nötig; `pre-commit.ci` ignorieren). Läuft `DEV · Build Pipeline` für einen vorigen Task noch, direkt nächsten `OPEN`-Task mit anderen Ziel-Dateien starten; bei echtem Blocker max. 1 Bullet (`BLOCKED`) und sofort nächsten `OPEN`-Task wählen.

## `WORLD-12` · `P1` · `IN_PROGRESS` — 360°-Pflanzen-Inspektor (Lupe): Raycast-Key & Einstiegspunkt
- **Ziel-Dateien:** `lib/game/plant_3d_inspector_modal.dart`, `test/game/plant_3d_inspector_modal_test.dart`
- Code-SHA: `f63b6c0f3f08c912d7961a4504d87ef1b6131c99` (DEV-Lauf nach Fix des Raycast-Key ausstehend).
- `_viewerKey` ist jetzt direkt an `SceneView` gebunden, sodass `_pickPart` den tatsächlichen Viewer-RenderBox auflösen kann.
- `showPlant3DInspectorModal` bietet bereits den optionalen `onPartSelected`-Callback; die spätere Zelt-Verdrahtung folgt nach `WORLD-04`. `[ci:screenshots=s04_grow_room_open]`

## `WORLD-13` · `P0` · `IN_PROGRESS` — Szenen-Verdrahtung S03: Tür zum Schlafzimmer (S04) + Balkontür (S07)
- **Ziel-Dateien:** `lib/ui/game/world_stage_screen.dart`, `lib/game/walker_character.dart`, `test/game/walker_and_world_stage_test.dart`
- Code-SHA: `3b3310741b8d611420a64ff970fa14490939974e` (DEV-Neulauf nach Analyzer-Fix ausstehend).
- DEV #522 / Run-ID `52932376051` scheiterte im Analyzer wegen doppelter Flutter-Material-Symbole durch `package:material_ui/material_ui.dart`; Import auf `package:flutter/material.dart` umgestellt.
- Entblockt (Cleanplates visuell geprüft): `S03_wohnzimmer/l1_base/cleanplate_full.webp` Balkontür links (→ S07, gesperrt-Hinweis bis S07-Runtime vorliegt): Rahmen `x=0.125–0.402, y=0.245–0.790` (Türflügel `x=0.268–0.398, y=0.378–0.775`, Griff `0.278, 0.585`). `opposite_view_full.webp` Schlafzimmertür rechts (→ S04): `x=0.863–0.955, y=0.210–0.895` (Griff `0.883, 0.585`). `[ci:screenshots=s03_wohnzimmer]`

## `WORLD-14` · `P0` · `IN_PROGRESS` — Stadtkarte: Pins korrekt, keine gesperrten Szenen, kein 7-Icon-Menü
- Code-SHA: `51a9571d9b3bb7c045534902617bedda7ef5185a` (DEV-Neulauf nach Formatkorrektur ausstehend; vorheriger DEV #529 / Run-ID `52934331987` scheiterte an Dart-Formatierung in `test/ui/game/city_map_screen_test.dart`).
- **Ziel-Dateien:** `lib/ui/game/city_map_screen.dart`, `lib/app/my_app.dart`, `test/ui/game/city_map_screen_test.dart`, `test/widget_test.dart`, `test/app/my_app_navigation_test.dart`
- Entblockt (exakter Patch-Pfad: [`docs/implementation/qm-draft-world13-15.patch`](../qm-draft-world13-15.patch)). `actionPill` (7-Icon-Menü) und gesperrte Szenen-Pins ausblenden; kalibrierte `city_master.webp`-Pins: `S08` `(0.24, 0.25)`, `S10` `(0.55, 0.29)`, `S09` `(0.78, 0.20)`, `S03` `(0.31, 0.67)`, `S01` `(0.57, 0.57)`, `S02` `(0.72, 0.68)`. Offenen `my_app_navigation_test` sauber lösen, nicht abschwächen. `[ci:screenshots=city_map]`

## `WORLD-01` · `P0` · `IN_PROGRESS` — S02 Seedshop (separates Gebäude, 3 Subszenen)
- **Ziel-Dateien:** `lib/ui/shop/seedshop_screen.dart`, `lib/game/seedshop_scene_stage.dart`, `test/ui/shop/seedshop_screen_test.dart`
- Code-SHA: `0e8db6bdd95eb81088e8bb5bd043171594e454c6` (Airlock-Wechsel Showroom ↔ Mutterpflanzenraum ergänzt; Regressionstest für beide Richtungen; DEV-Lauf ausstehend).
- Entblockt (Pfad ist `seedshop_screen.dart`, alle 3 Hintergründe liegen unter `game_assets/runtime/scenes/S02_seedshop/`): (1) Tresen = `l0_behind/commercial_counter_closeup_full.webp`, (2) Showroom/Blick Schleuse & Mutterraum außen = `l0_behind/commercial_showroom_airlock_full.webp`, (3) Mutterpflanzenraum innen = `l1_base/cleanplate_full.webp` + `l2_dynamic/mother_plants_giant_woody_wind_*.webp` + `airlock_door_states_*.webp`. Übergänge, Hotspots & Tests verdrahten (`[ci:screenshots=s02_seedshop]`, `[ci:android=03_s02_seedshop]`).

## `WORLD-03` · `P1` · `IN_PROGRESS` — `S10` Entsorgung anbinden
- **Ziel-Dateien:** `lib/ui/game/disposal_screen.dart`, `test/ui/game/disposal_screen_test.dart`
- Code-SHA: `b964814ebaaf8efbd718d6d5aceb62bfbde6117a` (Dart-Formatierung gemäß DEV #552 korrigiert; erneuter DEV-Lauf ausstehend).
- Eigenständiger `DisposalScreen` mit funktionalem UI-Fallback ohne S10-Runtime-Szene; verwendet den bestehenden `disposeSurplus`-Vertrag, bewahrt gespeicherte Harvest-Einträge und persistiert den Restbestand. Widget-Test deckt Fallback, Bestätigung, Persistenz und Zurück-Navigation ab. `[ci:screenshots=s10_entsorgung]`.

## `CHAR-10` · `P1` · `OPEN` — Touch-Steuerung & persistenter Kleiderschrank
- **Ziel-Dateien (neu anlegen):** `lib/game/character/wardrobe_persistence.dart`, `test/game/character/wardrobe_persistence_test.dart`
- Outfit-Persistenz & Laufweg-Übergabe kapseln und mit Unit-/Widget-Tests absichern (`[ci:screenshots=s03_wohnzimmer]`).

## `WORLD-04` · `P1` · `OPEN` — S04 Zelt-HUD/Tagebuch *(nach `WORLD-15` unblockiert)*
- **Ziel-Dateien:** `lib/ui/game/grow_room_screen.dart`, `test/ui/game/grow_room_screen_test.dart`
- HUD-/Tagebuchhöhe auf 16:9 & 20:9 prüfen und sicherstellen, dass nichts die 3D-Pflanzenansicht verdeckt (`[ci:screenshots=s04_grow_room]` `[ci:viewport=phone_20_9]` `[ci:android=05_s04_grow_room]`).

## `WORLD-06B` · `P2` · `OPEN` — Optionales Custom-`.fmat`-Shader-Upgrade für 3D-Pflanzen
- **Ziel-Dateien:** `assets/shaders/plant_comic.fmat`, `tool/assets/*shader*`
- Optionales Upgrade auf `plant_comic.fmat` mit `plant_symptom_mask.webp` + Vertex-Color `Col` (Blattspitzen-Verbrennung, Mehltau-Rauschen, Herbst-Fade) und `.fsceneb`-Build-Hook.

## `WORLD-16` · `P2` · `OPEN` — Hotspot-A11y-Prüfung auf echten Szenen-Widgets
- **Ziel-Dateien (neu anlegen):** `test/ui/game/real_scenes_hotspots_test.dart`
- Ergänzt `WORLD-10`: prüft reale Hotspots von `CityMapScreen`, `SeedshopScreen` und `TentInteriorStage` auf Mindest-Hitfläche ≥ 48 dp in 16:9 und 20:9 sowie vorhandene Semantics-Labels.

## `CHAR-15F` · `P0` · `OPEN` — GitHub-Blender-Action: Cleanup + Gesichts-Frontalprojektion (0 s GPU)
- **Ziel-Dateien:** `.github/workflows/char-kaggle.yml`, `tools/character_factory/cleanup_and_compare.py`
- CPU-Mode `cleanup_and_face` integrieren (`source_run_id` aus `char-15c-trellis2-output`, 0 s Kaggle-GPU) und am Test-Modell (`char15c_apose_raw.glb`, Run `52791613073` + `game_assets/source/characters/test/apose.png`, `1500×2000` RGB) ausführen: Kopf-/Gesichtsregion isolieren, leichtes Laplace-Glätten, Frontal-Projektion (`tex_size=2048`), Vorher/Nachher-Vergleichsblatt als Artifact. **Entblockt — vermessener Frontal-Crop (`apose.png`):** `x=[660, 840]` (`0.440–0.560`), `y=[240, 410]` (`0.120–0.205`: Brauen `y≈272`, Augen `y≈292`, Nase `y≈345`, Mund `y≈375`, Kinn `y≈395`).

## `CHAR-15I` · `P0` · `IN_PROGRESS` — TRELLIS.2-Parameter optimieren & 2. Testlauf mit nächstem Charakterbild
- **Ziel-Dateien:** `tools/character_factory/kaggle/trellis2_infer.py`
- Code-SHA: `4b3a261d9a1e505921df2855c31ce27c0bcd9a80`
- Qualitäts-Hebel (`remesh_resolution` `512` → `768` mit OOM-Fallback `512`, `KSampler` Steps `12` → `16–20`, `Trellis2TextureStage` CFG-Tuning) sowie 2. Testlauf mit `game_assets/source/characters/c07_frau_dutt_bomberjacke/apose.jpg`.

## `CHAR-15G` · `P1` · `OPEN` — Gesichts-Rig: Visemes/Ausdrücke als Blendshapes
- **Ziel-Dateien:** `tools/character_factory/**`
- Im Blender-Runner Shape Keys (Viseme A/E/I/O/U/M, Blinzeln, Lächeln, Brauen) auf dem bereinigten Kopf erzeugen und als GLB-Morph-Targets exportieren (Test: GLB lädt in `flutter_scene`, Morph-Targets vorhanden).

## `CHAR-15H` · `P1` · `OPEN` — Pipeline-Skalierung: `character_id`, Hash-Cache & Batch/Dual-T4
- **Ziel-Dateien:** `tools/character_factory/kaggle/trellis2_infer.py`, `.github/workflows/char-kaggle.yml`
- Feste Dateinamen auf `character_id` + Input-Hash-Cache umstellen; `trellis2_infer.py` für Multi-Charakter-Batches vorbereiten (optional 2 parallele ComfyUI-Worker auf `CUDA_VISIBLE_DEVICES=0/1`).

## `CHAR-15D` · `P0` · `REVIEW` *(wartet auf Nutzer-Ja/-Nein)* — Bereinigen und prüfen
- `cleanup_and_compare.py` (`20,58 s` CPU, `14.999` Tris, `1,29 MB`) und 6-Panel-Vergleichsblatt liegen vor; Gesichts-Nahaufnahme zeigt noch dunkle Brauen/Augenhöhlen aus der Einzelansicht.

## `CHAR-15E` · `P1` · `BLOCKED` *(bis zum Nutzer-Ja aus `CHAR-15D`)* — Rig und Animation
- `tools/character_factory/rig_image_to_3d_glb.py` + `lib/game/character/glb_character_model.dart`: `idle`/`walk`, Toon-Shader mit Outline, Lauf-GIF & Bild in `S01`.

## `CHAR-15J` · `P2` · `BLOCKED` *(wartet auf Gemini-API-Guthaben)* — Optionale A-Pose-Generierung via Nano Banana 3
- Geparkt bis Guthaben auf `GITHUB2GEMINI_API_KEY` verfügbar (`HTTP 402` am 30.12.2026 bestätigt).

## `CHAR-11` · `P2` · `BLOCKED` — 2D-C01-Altlasten entfernen
- Erst nach Referenzsuche + Nutzer-`JA`.
