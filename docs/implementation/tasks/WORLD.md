# Lane `WORLD` — Szenen, Editor, 3D & Charakter

> **Scope:** `lib/game/**`, `lib/ui/game/**`, `lib/ui/character/**`, `lib/ui/shell/**`, `lib/ui/journal/**`, `lib/app/my_app.dart`, `tool/assets/**`, `tools/**`, `game_assets/shaders/**`, `game_assets/scenes/**`, `game_assets/runtime/scenes/**`, `game_assets/runtime/characters/**`, `game_assets/runtime/plants/**`, `.github/workflows/char-kaggle.yml`, `test/game/**`, `test/ui/game/**`, `test/ui/shell/**`, `test/app/my_app_navigation_test.dart`, `test_screenshots/**`, `test_journeys/**`, `integration_test/**`.
> **Regeln:** [`TASKS.md`](../TASKS.md). Ein Task/Lauf (`REWORK` > `IN_PROGRESS`-Check > höchster `OPEN`, P0→P2). `pre-commit.ci` ignorieren.

## `CHAR-10` · `P1` · `READY_FOR_QM` — Persistenzprüfung statt doppelter Kleiderschrank-Implementierung
- **Code-SHA:** `e3e366374821fe9269391368d6d888277e0ab6f6`
- **DEV · Build Pipeline:** Run `#728` (`53241733655`) · `SUCCESS` · geprüft am 2027-01-02
- **Ziel-Dateien:** `test/game/character_appearance_persistence_test.dart` (neu; lesend `lib/game/character/character_wardrobe_models.dart`)
- End-to-End-Test ergänzt: Outfit über den bestehenden Notifier wählen, GameState speichern/laden und Auswahl nach Wiederherstellung prüfen; DEV-Gate grün.

## `WORLD-17` · `P2` · `REWORK` — Tests für tatsächliche `SceneLayoutConfig`-Invarianten
- **Ziel-Dateien:** `test/game/scene_layout_config_test.dart` (neu; lesend `lib/game/scene_layout_config.dart`, nach `WORLD-19`)
- Nur reale Felder prüfen: positive Canvas-/Crop-Abmessungen, eindeutige Slot-/Crop-IDs, positive finite Skalierung, `spawnChance` in `[0,1]`, konsistente Track-Intervalle/Größen/Geschwindigkeiten; `SceneLayoutConfig.fallback` bleibt gültig.

## `WORLD-06B` · `P2` · `REWORK` — Custom-Shader in der 3D-Pflanze binden
- **Ziel-Dateien:** `lib/game/plant_3d_tent_overlay.dart`, `tool/assets/validate_plant_shader.py` (nach `WORLD-20`)
- `game_assets/shaders/plant_comic.fmat` liegt bereits regelkonform unter `game_assets/shaders/`; offen ist nur noch die Laufzeit-Materialbindung in `plant_3d_tent_overlay.dart` mit PBR-Fallback + Test.

## `CHAR-15G` · `P1` · `IN_PROGRESS` — Gesichts-Rig: Visemes/Ausdrücke als Blendshapes
- **Code-SHA:** `d3a0e23ba5dcd933bed493b177cb7ecf13d4eac3`
- **Ziel-Dateien:** `tools/character_factory/face_blendshapes.py`, `tools/character_factory/test_face_blendshapes.py`
- Isoliertes Blender-/Python-Modul + Unit-Tests für Shape-Key-Definitionen (A/E/I/O/U/M, Blinzeln, Lächeln, Brauen) und GLB-Morph-Target-Export; charakterbezogene Vertex-Deltas bleiben explizite Eingabe, ohne erfundene Topologieannahmen.

## `CHAR-15H` · `P1` · `IN_PROGRESS` — Pipeline-Skalierung: `character_id`, Hash-Cache & Batch-Manifest
- **Code-SHA:** `9a730491ec23e4e58ea6e590f40d5219f3bf8c34`
- **Ziel-Dateien:** `tools/character_factory/kaggle/batch_manifest.py`, `tools/character_factory/kaggle/test_batch_manifest.py`
- Isoliertes Python-Modul + Unit-Tests für `character_id`, Input-Hash-Cache-Key und Multi-Charakter-Batch-Partitionierung (optional Dual-T4 Slots `0/1`); DEV-Gate ausstehend.

## `CHAR-16` · `P1` · `OPEN` — Rig-Validator-Profil für Image-to-3D-Charaktere
- **Ziel-Dateien:** `tools/character_factory/validate_character_build.py`, `tools/character_factory/test_validate_character_build.py` (neu)
- CLI `--profile modular|image3d` (Default `modular`): prüft Skin, `JOINTS_0`/`WEIGHTS_0`, max. 4 Bone-Einflüsse/Vertex, `DEF-*`-Bones, Clips `Idle_Loop`/`Walk_Loop` inkl. Unit-Tests.

## `WORLD-23` · `P1` · `IN_PROGRESS` — `SeedshopScreen` Subscene-Übergänge & A11y-Tests
- **Code-SHA:** `145cc38c51d81feba7c0c85dfcb44410069dbe22`
- **DEV · Build Pipeline:** vorheriger Lauf #730 (`53264813225`) fehlgeschlagen: QA-Analyse wegen `SemanticsNode.hasAction`/fehlendem `SemanticsAction`-Import in diesem Test. Minimalfix gepusht; neuer DEV-Lauf ausstehend. Status bleibt IN_PROGRESS.
- **Ziel-Dateien:** `test/ui/shop/seedshop_navigation_test.dart` (neu; lesend `lib/ui/shop/seedshop_screen.dart`, `lib/game/seedshop_scene_stage.dart`)
- Prüft Wechsel zwischen Tresen, Showroom/Schleuse und Mutterpflanzenraum sowie Semantics-Labels ≥ 48 dp.

## `WORLD-24` · `P1` · `IN_PROGRESS` — `DmiGrowshopScreen` Kategorien-Filter & Scroll-Tests
- **Code-SHA:** `ccc72b8148490cb79fea303ae695be9595da31a2`
- **DEV · Build Pipeline:** Push-Lauf für den Code-SHA noch nicht abrufbar; Status bleibt IN_PROGRESS.
- **Ziel-Dateien:** `test/ui/shop/dmi_growshop_filter_test.dart` (neu; lesend `lib/ui/shop/dmi_growshop_screen.dart`)
- Widget-Test ergänzt: Kategorie-Umschaltung, gesperrter Kauf-Button und overflow-freies Layout auf 16:9 & 20:9.

## `CHAR-23` · `P0` · `OPEN` — Multi-GLB-Registry & `characterId`-Auflösung in `FlutterSceneCharacterView` (`C2`)
- **Ziel-Dateien:** `lib/game/character/flutter_scene_character_view.dart`, `lib/game/character/glb_character_model.dart`, `test/game/character/multi_glb_registry_test.dart` (neu)
- Lädt Charaktere/NPCs generisch per `characterId` aus einem Manifest statt hardcoded `c01_trellis2_v1.glb`, ohne Platzhalter-Flash.
- **BLOCKED:** Manifest-Schema und verbindlicher Runtime-Manifestpfad sind in den Referenzdocs/Assets nicht definiert; vor Implementierung ist ein gemeinsamer Datenvertrag erforderlich.

## `CHAR-15J` · `P2` · `BLOCKED` — Optionale A-Pose-Generierung via Nano Banana 3
- Wartet auf Gemini-API-Guthaben (`GITHUB2GEMINI_API_KEY`, `HTTP 402`).
