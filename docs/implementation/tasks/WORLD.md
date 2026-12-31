# Lane `WORLD` — Szenen, Assets, 3D-Pflanzen & Charakter

> Vereint `WORLD` + `ASSETS` + `CHAR`. **Scope:** `lib/game/**`, `lib/ui/game/**`, `tool/assets/**`, `tools/**`, `assets/shaders/**`, `game_assets/scenes/**`, `game_assets/runtime/scenes/**`, `game_assets/runtime/characters/**`, `game_assets/runtime/plants/**`, `.github/workflows/assets-build-hero-plant.yml`, `pubspec.yaml`, `test_screenshots/**`. **Lese-Quelle:** `docs/architecture/PLANT_3D_TIMELAPSE_SPEC.md` (explizit freigegeben).
> **Hinweis:** `pre-commit.ci - push: error during ci config` ignorieren (keine `.pre-commit-config.yaml`) — maßgeblich ist nur `DEV · Build Pipeline`.
> **10-Min.-Takt & Entblockungs-Regel (1 Task/Lauf):** Alle referenzierten `docs/**` sind zum **Lesen** freigegeben. Pro Lauf **genau einen** Task direkt per GitHub-Connector auf `main` umsetzen (1 bis wenige Einzeldatei-Commits `[<TASK-ID>]`, kein lokales Git/Flutter/Rebase nötig; `pre-commit.ci` ignorieren). Läuft `DEV · Build Pipeline` für einen vorigen Task noch, direkt nächsten `OPEN`-Task mit anderen Ziel-Dateien starten; bei echtem Blocker max. 1 Bullet (`BLOCKED`) und sofort nächsten `OPEN`-Task wählen.

- **BLOCKED:** `docs/implementation/tasks/CHAR.md` fehlt auf `main` (CHAR-Tasks ausgesetzt); für `WORLD-06B` fehlen sowohl `assets/shaders/plant_comic.fmat` als auch ein vorhandener Shader-Validator/Build-Hook unter `tool/assets/`, sodass Materialformat und `.fsceneb`-Build ohne verifizierbare Toolchain nicht sicher implementiert werden können.

## `WORLD-12` · `P1` · `IN_PROGRESS` — 360°-Pflanzen-Inspektor (Lupe): Raycast-Key & Einstiegspunkt
- **Ziel-Dateien:** `lib/game/plant_3d_inspector_modal.dart`, `test/game/plant_3d_inspector_modal_test.dart`
- Code-SHA: `f63b6c0f3f08c912d7961a4504d87ef1b6131c99` (`_viewerKey` an `SceneView` gebunden; wartet auf Ergebnis von `DEV · Build Pipeline` `52945312782`).
- `showPlant3DInspectorModal` bietet bereits den optionalen `onPartSelected`-Callback; die spätere Zelt-Verdrahtung folgt nach `WORLD-04`. `[ci:screenshots=s04_grow_room_open]`

## `WORLD-01` · `P0` · `IN_PROGRESS` — S02 Seedshop (separates Gebäude, 3 Subszenen)
- **Ziel-Dateien:** `lib/ui/shop/seedshop_screen.dart`, `lib/game/seedshop_scene_stage.dart`, `test/ui/shop/seedshop_screen_test.dart`
- Code-SHA: `3e13478fd2d6427231598241a6de64eb1acde032` (QM-Fix: Airlock-Hotspot oberhalb von `WalkerCharacter` platziert, `enableAirlockHotspot: false` + `airlockOpenOverride`; wartet auf `DEV · Build Pipeline` `52945312782`).
- Entblockt (alle 3 Hintergründe unter `game_assets/runtime/scenes/S02_seedshop/`): (1) Tresen = `l0_behind/commercial_counter_closeup_full.webp`, (2) Showroom/Schleuse = `l0_behind/commercial_showroom_airlock_full.webp`, (3) Mutterpflanzenraum innen = `l1_base/cleanplate_full.webp`. `[ci:screenshots=s02_seedshop]` `[ci:android=03_s02_seedshop]`

## `WORLD-03` · `P1` · `IN_PROGRESS` — `S10` Entsorgung anbinden
- **Ziel-Dateien:** `lib/ui/game/disposal_screen.dart`, `test/ui/game/disposal_screen_test.dart`
- Code-SHA: `3e13478fd2d6427231598241a6de64eb1acde032` (QM-Fix: Dialog-Überschrift gezielt in `AlertDialog` geprüft; wartet auf `DEV · Build Pipeline` `52945312782`). `[ci:screenshots=s10_entsorgung]`

## `CHAR-15I` · `P0` · `IN_PROGRESS` — TRELLIS.2-Parameter optimieren & 2. Testlauf mit nächstem Charakterbild
- **Ziel-Dateien:** `tools/character_factory/kaggle/trellis2_infer.py`
- Code-SHA: `4b3a261d9a1e505921df2855c31ce27c0bcd9a80` (Qualitäts-Parameter erhöht; noch kein `CHAR · Kaggle GPU Pipeline`-Run seit `52791613073` ausgelöst).
- 2. Testlauf mit `game_assets/source/characters/c07_frau_dutt_bomberjacke/apose.jpg` steht aus.

## `CHAR-10` · `P1` · `OPEN` — Touch-Steuerung & persistenter Kleiderschrank
- **Ziel-Dateien (neu anlegen):** `lib/game/character/wardrobe_persistence.dart`, `test/game/character/wardrobe_persistence_test.dart`
- Outfit-Persistenz & Laufweg-Übergabe kapseln und mit Unit-/Widget-Tests absichern (`[ci:screenshots=s03_wohnzimmer]`).

## `WORLD-04` · `P1` · `OPEN` — S04 Zelt-HUD/Tagebuch *(nach `WORLD-15` unblockiert)*
- **Ziel-Dateien:** `lib/ui/game/grow_room_screen.dart`, `test/ui/game/grow_room_screen_test.dart`
- HUD-/Tagebuchhöhe auf 16:9 & 20:9 prüfen und sicherstellen, dass nichts die 3D-Pflanzenansicht verdeckt (`[ci:screenshots=s04_grow_room]` `[ci:viewport=phone_20_9]` `[ci:android=05_s04_grow_room]`).

## `WORLD-06B` · `P2` · `BLOCKED` — Optionales Custom-`.fmat`-Shader-Upgrade für 3D-Pflanzen
- **Ziel-Dateien:** `assets/shaders/plant_comic.fmat`, `tool/assets/*shader*`
- Optionales Upgrade auf `plant_comic.fmat` mit `plant_symptom_mask.webp` + Vertex-Color `Col` (Blattspitzen-Verbrennung, Mehltau-Rauschen, Herbst-Fade) und `.fsceneb`-Build-Hook.

## `WORLD-16` · `P2` · `IN_PROGRESS` — Hotspot-A11y-Prüfung auf echten Szenen-Widgets
- **Ziel-Dateien:** `test/ui/game/real_scenes_hotspots_test.dart`
- Code-SHA: `47771c5560cc9395c63c332cd5caa713e1ec0d31` — Format-Fix für DEV · Build Pipeline; neuer Push-Run wird erwartet.
- Ergänzt `WORLD-10`: prüft reale Hotspots von `CityMapScreen`, `SeedshopScreen` und `TentInteriorStage` auf Mindest-Hitfläche ≥ 48 dp in 16:9 und 20:9 sowie vorhandene Semantics-Labels.

## `CHAR-15F` · `P0` · `OPEN` — GitHub-Blender-Action: Cleanup + Gesichts-Frontalprojektion (0 s GPU)
- **Ziel-Dateien:** `.github/workflows/char-kaggle.yml`, `tools/character_factory/cleanup_and_compare.py`
- CPU-Mode `cleanup_and_face` integrieren (`source_run_id` aus `char-15c-trellis2-output`, 0 s Kaggle-GPU) und am Test-Modell (`char15c_apose_raw.glb`, Run `52791613073` + `game_assets/source/characters/test/apose.png`, `1500×2000` RGB) ausführen: Kopf-/Gesichtsregion isolieren, leichtes Laplace-Glätten, Frontal-Projektion (`tex_size=2048`), Vorher/Nachher-Vergleichsblatt als Artifact. **Entblockt — vermessener Frontal-Crop (`apose.png`):** `x=[660, 840]` (`0.440–0.560`), `y=[240, 410]` (`0.120–0.205`: Brauen `y≈272`, Augen `y≈292`, Nase `y≈345`, Mund `y≈375`, Kinn `y≈395`).

## `CHAR-15G` · `P1` · `OPEN` — Gesichts-Rig: Visemes/Ausdrücke als Blendshapes
- **Ziel-Dateien (neu anlegen):** `tools/character_factory/face_blendshapes.py`, `tools/character_factory/test_face_blendshapes.py`
- Isoliertes Blender-/Python-Modul + Unit-Tests für Shape-Key-Definitionen (Viseme A/E/I/O/U/M, Blinzeln, Lächeln, Brauen) und GLB-Morph-Target-Export (kollisionsfrei zu `CHAR-15F`/`CHAR-15H`; Workflow-Einbindung nach `CHAR-15F`).

## `CHAR-15H` · `P1` · `OPEN` — Pipeline-Skalierung: `character_id`, Hash-Cache & Batch-Manifest
- **Ziel-Dateien (neu anlegen):** `tools/character_factory/kaggle/batch_manifest.py`, `tools/character_factory/kaggle/test_batch_manifest.py`
- Isoliertes Python-Modul + Unit-Tests für `character_id`, Input-Hash-Cache-Key und Multi-Charakter-Batch-Partitionierung (optional Dual-T4 Worker-Slots `0/1`); Anbindung an `trellis2_infer.py` / `char-kaggle.yml` folgt kollisionsfrei nach `CHAR-15I`/`CHAR-15F`.

## `CHAR-15D` · `P0` · `REVIEW` *(wartet auf Nutzer-Ja/-Nein)* — Bereinigen und prüfen
- `cleanup_and_compare.py` (`20,58 s` CPU, `14.999` Tris, `1,29 MB`) und 6-Panel-Vergleichsblatt liegen vor; Gesichts-Nahaufnahme zeigt noch dunkle Brauen/Augenhöhlen aus der Einzelansicht.

## `CHAR-15E` · `P1` · `BLOCKED` *(bis zum Nutzer-Ja aus `CHAR-15D`)* — Rig und Animation
- `tools/character_factory/rig_image_to_3d_glb.py` + `lib/game/character/glb_character_model.dart`: `idle`/`walk`, Toon-Shader mit Outline, Lauf-GIF & Bild in `S01`.

## `CHAR-15J` · `P2` · `BLOCKED` *(wartet auf Gemini-API-Guthaben)* — Optionale A-Pose-Generierung via Nano Banana 3
- Geparkt bis Guthaben auf `GITHUB2GEMINI_API_KEY` verfügbar (`HTTP 402` am 30.12.2026 bestätigt).

## `CHAR-11` · `P2` · `BLOCKED` — 2D-C01-Altlasten entfernen
- Erst nach Referenzsuche + Nutzer-`JA`.
