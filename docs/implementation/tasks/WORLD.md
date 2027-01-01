# Lane `WORLD` — Szenen, Editor, 3D & Charakter

> **Scope:** `lib/game/**`, `lib/ui/game/**`, `lib/ui/character/**`, `lib/ui/shell/**`, `lib/ui/journal/**`, `lib/app/my_app.dart`, `tool/assets/**`, `tools/**`, `assets/shaders/**`, `game_assets/scenes/**`, `game_assets/runtime/scenes/**`, `game_assets/runtime/characters/**`, `game_assets/runtime/plants/**`, `.github/workflows/char-kaggle.yml`, `test/game/**`, `test/ui/game/**`, `test/ui/shell/**`, `test/ui/journal/**`, `test/app/my_app_navigation_test.dart`, `test_screenshots/**`, `test_journeys/**`, `integration_test/**`. **Regeln/Kurzprompt:** [`TASKS.md`](../TASKS.md). Ein Task/Lauf; `REWORK` > `IN_PROGRESS`-Check > höchster `OPEN` (P0→P2). `pre-commit.ci` ignorieren.
> **Nutzer-Freigaben 31.12.2026:** Grow-Tagebuch-UI samt Links entfernen (Kern-Daten `GrowJournal` bleiben); 3D-Pflanzen und 3D-Charakter müssen im APK sichtbar sein; Szenen-Editor bedienbar machen.
> **BLOCKED-Hinweis:** `WORLD-06B` braucht die fehlende Shader-Toolchain (`assets/shaders/plant_comic.fmat` + Validator). `WORLD-17` ist entblockt und prüft nur vorhandene Modellfelder.

## `WORLD-04` · `P0` · `REWORK` — Grow-Tagebuch aus dem Growzelt-HUD entfernen
- **Ursache (Nutzer, 31.12.2026):** Das Grow-Tagebuch im Growzelt stört; kein Tagebuch-Link im Growzelt.
- **Ziel-Dateien:** `lib/ui/game/grow_room_screen.dart`, `test/ui/game/grow_room_screen_test.dart`
- `_buildJournalSection`, `_JournalChartPainter`, `_readGrowJournal` und zugehörige Imports aus `grow_room_screen.dart` entfernen; das Statuspanel zeigt nur noch Arbeitsschicht-Hinweis bzw. bleibt kompakt. Kern-Simulation (`lib/core/journal/grow_journal.dart`, Save, `SimulationEngine`) nicht ändern.
- Tests: kein „Grow-Tagebuch“/Journal-Chart mehr; `grow-room-tent-stage` und `grow-room-status-panel` bleiben auf 960×540 und 1000×450 sichtbar.
- Nachweis: `flutter test test/ui/game/grow_room_screen_test.dart`; `DEV · Build Pipeline` inkl. `Schicht 3 · Build Android APK` grün.

## `CHAR-15I` · `P0` · `IN_PROGRESS` — TRELLIS.2-Parameter optimieren & 2. Testlauf mit nächstem Charakterbild
- **Code-SHA:** `4b3a261d9a1e505921df2855c31ce27c0bcd9a80`
- **Ziel-Datei:** `tools/character_factory/kaggle/trellis2_infer.py`
- Qualitäts-Parameter erhöht; 2. Testlauf mit `game_assets/source/characters/c07_frau_dutt_bomberjacke/apose.jpg` steht aus (kein Run seit `52791613073`).

## `WORLD-18` · `P0` · `OPEN` — Szenenpfade korrigieren & Grow-Tagebuch-Links entfernen
- **Ziel-Dateien:** `lib/app/my_app.dart`, `lib/game/world_scene_stages.dart`, `lib/ui/game/world_stage_screen.dart`, `lib/ui/game/city_map_screen.dart`, `lib/ui/shell/academy_shell_screen.dart`, `lib/ui/journal/journal_screen.dart` (löschen), `test/app/my_app_navigation_test.dart`, `test/game/walker_and_world_stage_test.dart`, `test/game/world_scene_stages_test.dart`, `test/ui/game/city_map_screen_test.dart`, `test/ui/game/real_scenes_hotspots_test.dart`, `test/ui/shell/academy_shell_screen_test.dart`, `test/ui/journal/journal_screen_test.dart` (löschen), `test/ui/a11y_audit_test.dart`, `test_journeys/app_journey_smoke_test.dart`, `test_screenshots/capture_screens_test.dart`, `integration_test/app_e2e_test.dart`
- **Grow-Tagebuch weg:** `_AppRoute.journal`, `JournalScreen`, `onOpenJournal`-Props, `notebook-journal`-Hotspot, Tagebuch-Aktion auf der Stadtkarte und Tagebuch-Eintrag in der Academy-Shell entfernen. Kein Link von einer Szene oder Growzelt-Ansicht zum Tagebuch.
- **Szenen verdrahten:** `S03_wohnzimmer` Schlafzimmertür führt in die Szene `S04_schlafzimmer_growzelt` (nicht direkt in den GrowRoom). S04 rendert die vorhandene Runtime-Szene (Cleanplate/Fenster) und hat Hotspots `tent-entry` → `onOpenGrowRoom` sowie `bedroom-back` → `S03`. S03↔S04 ohne Straßen-Übergangsschnitt. Stadtkarte zeigt weiterhin nur erlaubte Ziele (S03, S01, S02, S08; gesperrte Ziele bleiben gesperrt).
- Tests: Navigation S03→S04→GrowRoom und zurück; keine Journal-Keys/Buttons in Welt, Karte, Shell oder A11y-Audit; `my_app_navigation_test` prüft, dass die Journal-Route fehlt.
- Nachweis: `flutter test test/app/my_app_navigation_test.dart test/game/world_scene_stages_test.dart test/ui/game/city_map_screen_test.dart test/ui/game/real_scenes_hotspots_test.dart test/ui/shell/academy_shell_screen_test.dart`; `DEV · Build Pipeline` inkl. APK-Job und `[ci:android=04_s03_wohnzimmer,05_s04_grow_room]`.

## `WORLD-19` · `P0` · `OPEN` — Szenen-Editor: Touch-Auswahl, Zwei-Finger-Skalierung & valides JSON
- **Ziel-Dateien:** `lib/game/debug/scene_inspector_controller.dart`, `lib/game/scene_layout_config.dart`, `lib/game/growshop_scene_stage.dart`, `lib/game/seedshop_scene_stage.dart`, `lib/ui/game/scene_inspector_drawer.dart`, `test/ui/game/scene_inspector_drawer_test.dart`, `test/game/scene_and_registry_test.dart`
- **Touch:** Im Editor-Modus (`inspector.isOpen`) liegen klickbare Slot-Overlays über der Szene; Tippen auf ein sichtbares Asset selektiert es (auch wenn es unter einer anderen Ebene liegt). Ausgewähltes Asset: Ein-Finger-Drag verschiebt, Zwei-Finger-Pinch skaliert grob (`scale` geklemmt auf `0.05..5.0`), Live-Anzeige aktualisiert sich.
- **Bedienung:** Obere Auswahlmenüs (Zeit, Wetter, Seed, NPC, Variante/Animation) als kompakte, platzsparende Dropdown-/Chip-Leiste; Schaltflächen mindestens 44×44 logische Pixel. Große D-Pad- und Nudge-/Größen-Buttons: Position `X/Y` in 1-px- und 5-px-Schritten, Größe `−5 %`, `−1 %`, `+1 %`, `+5 %`. Anzeige deutlich: `X … px · Y … px · Größe … (Scale …)`. Panel bei 960×540 und 1000×450 ohne Overflow.
- **JSON vollständig:** `SceneLayoutConfig.toJson()`/`toJsonString()` erhalten (Rundlauf `fromJsonString → toJson → fromJsonString`), inkl. Canvas, Crops, Clips, Moving Tracks, Full Layers und aller Slot-Felder (`slot_id`, `layer`, `x`, `y`, `scale`, `anchor`, `spawn_chance`, `pick_mode`, `interaction_id`, `pool`, `state_chain`); unbekannte Quellfelder aus der geladenen JSON bleiben erhalten. „Alles kopieren“ exportiert das komplette Szenen-Dokument mit allen effektiven Slots; gewählte Variante steht in `pool[0]`; „Slot kopieren“ liefert den vollständigen Slot. Beide Ergebnisse müssen von `SceneLayoutConfig.fromJsonString` fehlerfrei parsebar sein.
- Nachweis: `flutter test test/ui/game/scene_inspector_drawer_test.dart test/game/scene_and_registry_test.dart`; Widget-Tests für Tap-Auswahl, Pinch, Buttons, Panel-Overflow und JSON-Rundlauf; APK-Job grün + manuelle Touch-Prüfung im Dev-APK (`[ci:android=02_s01_growshop,03_s02_seedshop]`).

## `WORLD-20` · `P0` · `OPEN` — 3D-Pflanzen & 3D-Charakter im Dev-APK sichtbar machen
- **Ursache:** `Plant3DTentOverlay` und `FlutterSceneCharacterView` fangen jeden Fehler still ab und zeigen die 2D-Fallback-Ansicht. Im getesteten APK waren weder 3D-Pflanzen noch 3D-Charakter sichtbar.
- **Ziel-Dateien:** `lib/game/plant_3d_tent_overlay.dart`, `lib/game/tent_interior_stage.dart`, `lib/game/character/flutter_scene_character_view.dart`, `lib/game/character/modular_3d_character_sprite.dart`, `lib/game/walker_character.dart`, `lib/ui/character/character_designer_screen.dart`, `test/game/plant_3d_tent_overlay_test.dart`, `test/game/character/flutter_scene_character_view_test.dart`
- Fehlerursache auf Android ermitteln und beheben, sodass `SceneView` mit `tent-3d-plant-scene` (Pflanzen) und `c01-textured-3d-scene` (Charakter in Welt + Designer) tatsächlich rendert; Headless-Test-Fallback bleibt. Fallback-Ansicht mit eigenen Keys (`plant-3d-fallback`, `c01-textured-3d-fallback`) und nur im Dev-/Inspector-Modus sichtbarer Fehlerursache (`Key('plant-3d-fallback-reason')`, `Key('c01-3d-fallback-reason')`) ergänzen, damit ein Gerätetest die Ursache zeigt. Assets in `pubspec.yaml` bleiben eingebunden.
- Tests: Headless-Fallback weiter grün; Widget-Test prüft Diagnose-Keys und dass `forceFallbackForTest: false` auf Nicht-Test-Binding den 3D-Pfad versucht. Gerätetest im Dev-APK: S04-Growzelt offen zeigt `tent-3d-plant-scene`; Welt/Designer zeigen `c01-textured-3d-scene`; Screenshots als Nachweis.
- Nachweis: `flutter test test/game/plant_3d_tent_overlay_test.dart test/game/character/flutter_scene_character_view_test.dart`; `DEV · Build Pipeline` inkl. APK-Job und `[ci:android=05_s04_grow_room]`; `dart format` + `flutter analyze --fatal-infos` grün.

## `CHAR-15F` · `P0` · `OPEN` — GitHub-Blender-Action: Cleanup + Gesichts-Frontalprojektion (0 s GPU)
- **Ziel-Dateien:** `.github/workflows/char-kaggle.yml`, `tools/character_factory/cleanup_and_compare.py`
- CPU-Mode `cleanup_and_face` integrieren (`source_run_id` aus `char-15c-trellis2-output`) und am Test-Modell (`char15c_apose_raw.glb`, Run `52791613073`, `game_assets/source/characters/test/apose.png`) ausführen: Kopfregional isolieren, leichtes Laplace-Glätten, Frontal-Projektion (`tex_size=2048`), Vorher/Nachher-Blatt als Artifact.
- Vermessener Frontal-Crop (`apose.png`): `x=[660,840]`, `y=[240,410]` (Brauen `y≈272`, Augen `y≈292`, Nase `y≈345`, Mund `y≈375`, Kinn `y≈395`).
- Nachweis: Workflow-Lauf grün, Artifact-Vergleichsblatt vorhanden.

## `CHAR-10` · `P1` · `OPEN` — Touch-Steuerung & persistenter Kleiderschrank
- **Ziel-Dateien (neu anlegen):** `lib/game/character/wardrobe_persistence.dart`, `test/game/character/wardrobe_persistence_test.dart`
- Outfit-Persistenz & Laufweg-Übergabe kapseln und mit Unit-/Widget-Tests absichern (`[ci:screenshots=s03_wohnzimmer]`).

## `CHAR-15G` · `P1` · `OPEN` — Gesichts-Rig: Visemes/Ausdrücke als Blendshapes
- **Ziel-Dateien (neu anlegen):** `tools/character_factory/face_blendshapes.py`, `tools/character_factory/test_face_blendshapes.py`
- Isoliertes Blender-/Python-Modul + Unit-Tests für Shape-Key-Definitionen (Viseme A/E/I/O/U/M, Blinzeln, Lächeln, Brauen) und GLB-Morph-Target-Export; Workflow-Einbindung folgt kollisionsfrei nach `CHAR-15F`.

## `CHAR-15H` · `P1` · `OPEN` — Pipeline-Skalierung: `character_id`, Hash-Cache & Batch-Manifest
- **Ziel-Dateien (neu anlegen):** `tools/character_factory/kaggle/batch_manifest.py`, `tools/character_factory/kaggle/test_batch_manifest.py`
- Isoliertes Python-Modul + Unit-Tests für `character_id`, Input-Hash-Cache-Key und Multi-Charakter-Batch-Partitionierung (optional Dual-T4 Worker-Slots `0/1`); Workflow-Anbindung folgt kollisionsfrei.

## `CHAR-16` · `P1` · `OPEN` — Rig-Validator-Profil für Image-to-3D-Charaktere
- **Ziel-Dateien:** `tools/character_factory/validate_character_build.py`, `tools/character_factory/test_validate_character_build.py` (neu anlegen)
- Profil `image3d` (CLI `--profile modular|image3d`, Default `modular`) für die Ausgabe von `rig_image_to_3d_glb.py`: Skin, `JOINTS_0`/`WEIGHTS_0`, höchstens 4 gewichtete Bone-Einflüsse je Vertex, `DEF-*`-Bones gemäß Rig-Vertrag, Clips `Idle_Loop`/`Walk_Loop` mit gültigen Samplern. Profil `modular` und bestehende Workflow-Aufrufe bleiben unverändert.
- Tests mit minimalen GLB-Fixtures: gültiger `image3d`-Build, fehlende Clips/Bones, mehr als vier Einflüsse; kein Kaggle-/GPU-Lauf.
- Nachweis: `python3 tools/character_factory/test_validate_character_build.py -v` grün; Default-Validator bleibt grün.

## `WORLD-17` · `P2` · `OPEN` — `SceneLayoutConfig`-Invarianten-Tests
- **Ziel-Datei (neu anlegen):** `test/game/scene_layout_config_test.dart`
- **Nur lesend:** `lib/game/scene_layout_config.dart`, `game_assets/scenes/S01_growshop/S01_growshop_layout.json`, `game_assets/scenes/S02_seedshop/S02_seedshop_layout.json`
- Deterministische Tests nur für vorhandene Felder: positive Canvas-Maße (S01/S02: 1920×1080), positive Rechteckmaße und innerhalb der Canvas liegende `counterOcclusionCrop`-/`foregroundOcclusionCrops`-Rechtecke, nicht-leere/eindeutige Slot-, Clip-, Track- und Crop-IDs, Slot-Koordinaten innerhalb der Canvas, `spawnChance` in `[0,1]`; `SceneLayoutConfig.fallback` bleibt mit leerer Slot-/Track-Liste gültig.
- **Nicht Teil:** Hotspots, Hitboxen, Walklines oder normierte Koordinaten; diese Felder existieren im Modell nicht.
- Nachweis: `flutter test test/game/scene_layout_config_test.dart`.

## `CHAR-15D` · `P0` · `REVIEW` *(wartet auf Nutzer-Ja/-Nein)* — Bereinigen und prüfen
- `cleanup_and_compare.py` (`20,58 s` CPU, `14.999` Tris, `1,29 MB`) und 6-Panel-Vergleichsblatt liegen vor; Gesichts-Nahaufnahme zeigt noch dunkle Brauen/Augenhöhlen aus der Einzelansicht.

## `CHAR-15E` · `P1` · `BLOCKED` *(bis zum Nutzer-Ja aus `CHAR-15D`)* — Rig und Animation
- `tools/character_factory/rig_image_to_3d_glb.py` + `lib/game/character/glb_character_model.dart`: `idle`/`walk`, Toon-Shader mit Outline, Lauf-GIF & Bild in `S01`.

## `CHAR-15J` · `P2` · `BLOCKED` *(wartet auf Gemini-API-Guthaben)* — Optionale A-Pose-Generierung via Nano Banana 3
- Geparkt bis Guthaben auf `GITHUB2GEMINI_API_KEY` verfügbar (`HTTP 402` am 30.12.2026 bestätigt).

## `WORLD-06B` · `P2` · `BLOCKED` — Optionales Custom-`.fmat`-Shader-Upgrade für 3D-Pflanzen
- **Ziel-Dateien:** `assets/shaders/plant_comic.fmat`, `tool/assets/*shader*`
- Benötigt fehlende Shader-Toolchain: `plant_comic.fmat` mit `plant_symptom_mask.webp` + Vertex-Color `Col` und `.fsceneb`-Build-Hook.

## `CHAR-11` · `P2` · `BLOCKED` — 2D-C01-Altlasten entfernen
- Erst nach Referenzsuche + Nutzer-`JA`.
