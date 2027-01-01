# Lane `WORLD` — Szenen, Editor, 3D & Charakter

> **Scope:** `lib/game/**`, `lib/ui/game/**`, `lib/ui/character/**`, `lib/ui/shell/**`, `lib/ui/journal/**`, `lib/app/my_app.dart`, `tool/assets/**`, `tools/**`, `game_assets/shaders/**`, `game_assets/scenes/**`, `game_assets/runtime/scenes/**`, `game_assets/runtime/characters/**`, `game_assets/runtime/plants/**`, `.github/workflows/char-kaggle.yml`, `test/game/**`, `test/ui/game/**`, `test/ui/shell/**`, `test/app/my_app_navigation_test.dart`, `test_screenshots/**`, `test_journeys/**`, `integration_test/**`.
> **Regeln:** [`TASKS.md`](../TASKS.md). Ein Task/Lauf (`REWORK` > `IN_PROGRESS`-Check > höchster `OPEN`, P0→P2). `pre-commit.ci` ignorieren.

## `WORLD-19` · `P0` · `REWORK` — Szenen-Editor: `SceneLayoutConfig.toJson()` Rundlauf & kompaktes Kopfmenü
- **Code-SHA:** `5311840c5ed49d57b880158e89c7ae85dc933d55`
- **Ziel-Dateien:** `lib/game/scene_layout_config.dart`, `lib/game/debug/scene_inspector_controller.dart`, `lib/ui/game/scene_inspector_drawer.dart`, `test/ui/game/scene_inspector_drawer_test.dart`, `test/game/scene_and_registry_test.dart`
- Restpunkte: `SceneLayoutConfig.toJson()`/`toJsonString()` fehlt noch komplett (Rundlauf `fromJsonString → toJson → fromJsonString` inkl. unbekannter Quellfelder + `pool[0]` = gewählte Variante); im Drawer obere Auswahlmenüs als kompaktes 2-Spalten-Kopfmenü und Live-Anzeige `X … px · Y … px · Größe … (Scale …)`.
- Nachweis: `flutter test test/ui/game/scene_inspector_drawer_test.dart test/game/scene_and_registry_test.dart` + APK-Job `[ci:android=02_s01_growshop,03_s02_seedshop]`.

## `WORLD-20` · `P0` · `REWORK` — 3D-Pflanze & 3D-Charakter im Release-Dev-APK sichtbar + Diagnose-Fix
- **Code-SHA:** `3049dc608094cece1432c8b064094f17b74c4212`
- **Ziel-Dateien:** `lib/game/plant_3d_tent_overlay.dart`, `lib/game/tent_interior_stage.dart`, `lib/game/character/flutter_scene_character_view.dart`, `test/game/plant_3d_tent_overlay_test.dart`, `test/game/character/flutter_scene_character_view_test.dart`
- Restpunkte: (1) `plant_3d_tent_overlay.dart` nutzt `kDebugMode` statt `kSceneInspectorAvailable` (in der Release-APK unsichtbar); (2) `flutter_scene_character_view.dart` braucht `_fallbackReason` + `Key('c01-3d-fallback-reason')` bei `kSceneInspectorAvailable`; (3) `tent_interior_stage.dart` rendert noch `Icon(Icons.person, size: 38)` statt `Modular3DCharacterSprite` und braucht im QA-Modus eine sichtbare Demo-3D-Pflanze bei `plantVisuals.isEmpty`.
- Nachweis: Widget-Tests + APK-Job `[ci:android=05_s04_grow_room]`.

## `CHAR-10` · `P1` · `REWORK` — Persistenzprüfung statt doppelter Kleiderschrank-Implementierung
- **Ziel-Dateien:** `test/game/character_appearance_persistence_test.dart` (neu; lesend `lib/game/character/character_wardrobe_models.dart`)
- Keine zweite Persistenz-Abstraktion bauen; End-to-End-Nachweis ergänzen: Outfit speichern, Spielstand sichern/laden, Auswahl nach Wiederherstellung verifizieren.

## `WORLD-17` · `P2` · `REWORK` — Tests für tatsächliche `SceneLayoutConfig`-Invarianten
- **Ziel-Dateien:** `test/game/scene_layout_config_test.dart` (neu; lesend `lib/game/scene_layout_config.dart`, nach `WORLD-19`)
- Nur reale Felder prüfen: positive Canvas-/Crop-Abmessungen, eindeutige Slot-/Crop-IDs, positive finite Skalierung, `spawnChance` in `[0,1]`, konsistente Track-Intervalle/Größen/Geschwindigkeiten; `SceneLayoutConfig.fallback` bleibt gültig.

## `WORLD-06B` · `P2` · `REWORK` — Custom-Shader in der 3D-Pflanze binden
- **Ziel-Dateien:** `lib/game/plant_3d_tent_overlay.dart`, `tool/assets/validate_plant_shader.py` (nach `WORLD-20`)
- `game_assets/shaders/plant_comic.fmat` liegt bereits regelkonform unter `game_assets/shaders/`; offen ist nur noch die Laufzeit-Materialbindung in `plant_3d_tent_overlay.dart` mit PBR-Fallback + Test.

## `CHAR-15I` · `P0` · `IN_PROGRESS` — TRELLIS.2-Parameter optimieren & 2. Testlauf mit nächstem Charakterbild
- **Code-SHA:** `4b3a261d9a1e505921df2855c31ce27c0bcd9a80`
- **Ziel-Datei:** `tools/character_factory/kaggle/trellis2_infer.py`
- 2. Testlauf mit `game_assets/source/characters/c07_frau_dutt_bomberjacke/apose.jpg` steht aus (kein Run seit `52791613073`).

## `CHAR-15F` · `P0` · `OPEN` — GitHub-Blender-Action: Cleanup + Gesichts-Frontalprojektion (0 s GPU)
- **Ziel-Dateien:** `.github/workflows/char-kaggle.yml`, `tools/character_factory/cleanup_and_compare.py`
- CPU-Mode `cleanup_and_face` (`source_run_id` aus `char-15c-trellis2-output`) an Run `52791613073` + `game_assets/source/characters/test/apose.png`, Frontal-Crop `x=[660,840]`, `y=[240,410]` (`tex_size=2048`), Vergleichsblatt als Artifact.

## `CHAR-15G` · `P1` · `OPEN` — Gesichts-Rig: Visemes/Ausdrücke als Blendshapes
- **Ziel-Dateien:** `tools/character_factory/face_blendshapes.py`, `tools/character_factory/test_face_blendshapes.py` (neu)
- Isoliertes Blender-/Python-Modul + Unit-Tests für Shape-Key-Definitionen (A/E/I/O/U/M, Blinzeln, Lächeln, Brauen) und GLB-Morph-Target-Export.

## `CHAR-15H` · `P1` · `OPEN` — Pipeline-Skalierung: `character_id`, Hash-Cache & Batch-Manifest
- **Ziel-Dateien:** `tools/character_factory/kaggle/batch_manifest.py`, `tools/character_factory/kaggle/test_batch_manifest.py` (neu)
- Isoliertes Python-Modul + Unit-Tests für `character_id`, Input-Hash-Cache-Key und Multi-Charakter-Batch-Partitionierung (optional Dual-T4 Slots `0/1`).

## `CHAR-16` · `P1` · `OPEN` — Rig-Validator-Profil für Image-to-3D-Charaktere
- **Ziel-Dateien:** `tools/character_factory/validate_character_build.py`, `tools/character_factory/test_validate_character_build.py` (neu)
- CLI `--profile modular|image3d` (Default `modular`): prüft Skin, `JOINTS_0`/`WEIGHTS_0`, max. 4 Bone-Einflüsse/Vertex, `DEF-*`-Bones, Clips `Idle_Loop`/`Walk_Loop` inkl. Unit-Tests.

## `WORLD-21` · `P1` · `READY_FOR_QM` — 360°-Pflanzen-Inspektor (Lupe) aus dem Growzelt erreichbar machen
- **Code-SHA:** `b7850eb6712ead24f54c77cea551f6d64881b253`
- **CI:** DEV · Build Pipeline #686 · Run-ID `53205103673` · SUCCESS
- **Ziel-Dateien:** `lib/ui/game/grow_room_screen.dart`, `test/ui/game/grow_room_inspector_entry_test.dart` (neu; lesend `lib/game/plant_3d_inspector_modal.dart`)
- Lupen-Button im offenen Growzelt / Pflanzen-Panel öffnet `showPlant3DInspectorModal`; Widget-Test prüft Öffnen & Schließen. `[ci:screenshots=s04_grow_room]`

## `WORLD-22` · `P2` · `IN_PROGRESS` — `WorldStageScreen` & `CollapsibleGameHudBar` Viewport- & TextScale-Tests
- **Code-SHA:** `5f767845f9ba40eef0de3ddc32f440f37c7cfc74`
- **Ziel-Dateien:** `test/ui/game/world_hud_responsive_test.dart` (neu; lesend `lib/game/collapsible_game_hud_bar.dart`, `lib/ui/game/world_stage_screen.dart`)
- Prüft overflow-freies Layout auf 16:9 (`960×540`), 20:9 (`1000×450`) und TextScale `1.3×`.

## `CHAR-15D` · `P0` · `REVIEW` — Bereinigen und prüfen
- Wartet auf Nutzer-Ja/-Nein zum Gesicht. `cleanup_and_compare.py` (`20,58 s` CPU, `14.999` Tris, `1,29 MB`) und Vergleichsblatt liegen vor.

## `CHAR-15E` · `P1` · `BLOCKED` — Rig und Animation
- Wartet auf Nutzer-Ja aus `CHAR-15D`. Danach `rig_image_to_3d_glb.py` + `glb_character_model.dart` (`idle`/`walk`, Toon-Shader, Lauf-GIF).

## `CHAR-15J` · `P2` · `BLOCKED` — Optionale A-Pose-Generierung via Nano Banana 3
- Wartet auf Gemini-API-Guthaben (`GITHUB2GEMINI_API_KEY`, `HTTP 402`).

## `CHAR-11` · `P2` · `BLOCKED` — 2D-C01-Altlasten entfernen
- Wartet auf Referenzsuche + explizites Nutzer-`JA`.
