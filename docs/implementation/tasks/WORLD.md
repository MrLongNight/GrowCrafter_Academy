# Lane `WORLD` — Szenen, Editor, 3D & Charakter

> **Scope:** `lib/game/**`, `lib/ui/game/**`, `lib/ui/character/**`, `lib/ui/shell/**`, `lib/ui/journal/**`, `lib/app/my_app.dart`, `tool/assets/**`, `tools/**`, `game_assets/shaders/**`, `game_assets/scenes/**`, `game_assets/runtime/scenes/**`, `game_assets/runtime/characters/**`, `game_assets/runtime/plants/**`, `.github/workflows/char-kaggle.yml`, `test/game/**`, `test/ui/game/**`, `test/ui/shell/**`, `test/app/my_app_navigation_test.dart`, `test_screenshots/**`, `test_journeys/**`, `integration_test/**`.
> **Regeln:** [`TASKS.md`](../TASKS.md). Ein Task/Lauf (`REWORK` > `IN_PROGRESS`-Check > höchster `OPEN`, P0→P2). `pre-commit.ci` ignorieren.

## `CHAR-10` · `P1` · `IN_PROGRESS` — Persistenzprüfung statt doppelter Kleiderschrank-Implementierung
- **Code-SHA:** `e3e366374821fe9269391368d6d888277e0ab6f6`
- **Ziel-Dateien:** `test/game/character_appearance_persistence_test.dart` (neu; lesend `lib/game/character/character_wardrobe_models.dart`)
- End-to-End-Test ergänzt: Outfit über den bestehenden Notifier wählen, GameState speichern/laden und Auswahl nach Wiederherstellung prüfen; DEV-Gate ausstehend.

## `WORLD-17` · `P2` · `REWORK` — Tests für tatsächliche `SceneLayoutConfig`-Invarianten
- **Ziel-Dateien:** `test/game/scene_layout_config_test.dart` (neu; lesend `lib/game/scene_layout_config.dart`, nach `WORLD-19`)
- Nur reale Felder prüfen: positive Canvas-/Crop-Abmessungen, eindeutige Slot-/Crop-IDs, positive finite Skalierung, `spawnChance` in `[0,1]`, konsistente Track-Intervalle/Größen/Geschwindigkeiten; `SceneLayoutConfig.fallback` bleibt gültig.

## `WORLD-06B` · `P2` · `REWORK` — Custom-Shader in der 3D-Pflanze binden
- **Ziel-Dateien:** `lib/game/plant_3d_tent_overlay.dart`, `tool/assets/validate_plant_shader.py` (nach `WORLD-20`)
- `game_assets/shaders/plant_comic.fmat` liegt bereits regelkonform unter `game_assets/shaders/`; offen ist nur noch die Laufzeit-Materialbindung in `plant_3d_tent_overlay.dart` mit PBR-Fallback + Test.

## `CHAR-15I` · `P0` · `REWORK` — `c07_frau_dutt_bomberjacke` Gesicht ohne Dutt/„Bart“ neu projizieren (`/3d-designer`)
- **Code-SHA:** `4b3a261d9a1e505921df2855c31ce27c0bcd9a80`
- **Ziel-Dateien:** `tools/character_factory/cleanup_and_compare.py` (nur falls nötig), neues Vergleichsblatt `c07_frau_dutt_bomberjacke_comparison_sheet.png`
- Roh-GLB liegt in Run `53216885930` (`char-c07-trellis2-output/char15c_apose_raw.glb`, 0 s GPU). Lokal in `/3d-designer` mit `--face-projection --face-crop 655,265,845,455` (ohne Dutt!) feinjustieren, bis die Mund-Doppelung („Bart“) verschwunden ist; Vergleichsblatt zeigen und auf `REVIEW` setzen.

## `CHAR-15E` · `P0` · `OPEN` — Rig & Integration `c01_spieler_hoodie` ins Spiel (`/3d-designer`)
- **Ziel-Dateien:** `game_assets/runtime/characters/C01_textured/c01_trellis2_v1.glb` (ersetzen), optional `lib/game/character/glb_character_model.dart` (nur falls Clip-Alias nötig)
- Nutzer-`JA` für `c01` liegt vor (Run `53216855790`, Artifact `char-clean-c01_spieler_hoodie/c01_spieler_hoodie_clean.glb`). Lokal in `/3d-designer` mit `tools/character_factory/rig_image_to_3d_glb.py` riggen (22 `DEF-*`-Bones, 21 CC0-UAL-Clips, **projizierte `2048×2048` `Char15F_BaseColor`-Textur erhalten!**), QA-Renders prüfen und mit `[CHAR-15E] [ci:android=05_s04_grow_room]` direkt auf `main` committen.

## `CHAR-15G` · `P1` · `OPEN` — Gesichts-Rig: Visemes/Ausdrücke als Blendshapes
- **Ziel-Dateien:** `tools/character_factory/face_blendshapes.py`, `tools/character_factory/test_face_blendshapes.py` (neu)
- Isoliertes Blender-/Python-Modul + Unit-Tests für Shape-Key-Definitionen (A/E/I/O/U/M, Blinzeln, Lächeln, Brauen) und GLB-Morph-Target-Export.

## `CHAR-15H` · `P1` · `OPEN` — Pipeline-Skalierung: `character_id`, Hash-Cache & Batch-Manifest
- **Ziel-Dateien:** `tools/character_factory/kaggle/batch_manifest.py`, `tools/character_factory/kaggle/test_batch_manifest.py` (neu)
- Isoliertes Python-Modul + Unit-Tests für `character_id`, Input-Hash-Cache-Key und Multi-Charakter-Batch-Partitionierung (optional Dual-T4 Slots `0/1`).

## `CHAR-16` · `P1` · `OPEN` — Rig-Validator-Profil für Image-to-3D-Charaktere
- **Ziel-Dateien:** `tools/character_factory/validate_character_build.py`, `tools/character_factory/test_validate_character_build.py` (neu)
- CLI `--profile modular|image3d` (Default `modular`): prüft Skin, `JOINTS_0`/`WEIGHTS_0`, max. 4 Bone-Einflüsse/Vertex, `DEF-*`-Bones, Clips `Idle_Loop`/`Walk_Loop` inkl. Unit-Tests.

## `WORLD-23` · `P1` · `OPEN` — `SeedshopScreen` Subscene-Übergänge & A11y-Tests
- **Ziel-Dateien:** `test/ui/shop/seedshop_navigation_test.dart` (neu; lesend `lib/ui/shop/seedshop_screen.dart`, `lib/game/seedshop_scene_stage.dart`)
- Prüft Wechsel zwischen Tresen, Showroom/Schleuse und Mutterpflanzenraum sowie Semantics-Labels ≥ 48 dp.

## `WORLD-24` · `P1` · `OPEN` — `DmiGrowshopScreen` Kategorien-Filter & Scroll-Tests
- **Ziel-Dateien:** `test/ui/shop/dmi_growshop_filter_test.dart` (neu; lesend `lib/ui/shop/dmi_growshop_screen.dart`)
- Testet Kategorie-Umschaltung, gesperrte Kategorien und overflow-freies Layout auf 16:9 & 20:9.

## `CHAR-23` · `P0` · `OPEN` — Multi-GLB-Registry & `characterId`-Auflösung in `FlutterSceneCharacterView` (`C2`)
- **Ziel-Dateien:** `lib/game/character/flutter_scene_character_view.dart`, `lib/game/character/glb_character_model.dart`, `test/game/character/multi_glb_registry_test.dart` (neu)
- Lädt Charaktere/NPCs generisch per `characterId` aus einem Manifest statt hardcoded `c01_trellis2_v1.glb`, ohne Platzhalter-Flash.

## `CHAR-15J` · `P2` · `BLOCKED` — Optionale A-Pose-Generierung via Nano Banana 3
- Wartet auf Gemini-API-Guthaben (`GITHUB2GEMINI_API_KEY`, `HTTP 402`).

## `CHAR-11` · `P2` · `BLOCKED` — 2D-C01-Altlasten entfernen
- Wartet auf Referenzsuche + explizites Nutzer-`JA`.
