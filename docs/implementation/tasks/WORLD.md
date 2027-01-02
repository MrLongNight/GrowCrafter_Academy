# Lane `WORLD` — Szenen, Editor, 3D & Charakter

> **Scope:** `lib/game/**`, `lib/ui/game/**`, `lib/ui/character/**`, `lib/ui/shell/**`, `lib/ui/journal/**`, `lib/app/my_app.dart`, `tool/assets/**`, `tools/**`, `game_assets/shaders/**`, `game_assets/scenes/**`, `game_assets/runtime/scenes/**`, `game_assets/runtime/characters/**`, `game_assets/runtime/plants/**`, `.github/workflows/char-kaggle.yml`, `test/game/**`, `test/ui/game/**`, `test/ui/shell/**`, `test/app/my_app_navigation_test.dart`, `test_screenshots/**`, `test_journeys/**`, `integration_test/**`.
> **Regeln:** [`TASKS.md`](../TASKS.md). Ein Task/Lauf (`REWORK` > `IN_PROGRESS`-Check > höchster `OPEN`, P0→P2). `pre-commit.ci` ignorieren.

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
- **Code-SHA:** `5742ddcc2533a31517b62ca20b40e3dcb2843249`
- **DEV · Build Pipeline:** Run `#731` (`53266937197`) FAILURE wegen nicht formatiertem Semantics-Assertion-Block; Formatfix gepusht, neuer DEV-Lauf für diesen SHA noch nicht abrufbar. Status bleibt IN_PROGRESS.
- **Ziel-Dateien:** `test/ui/shop/seedshop_navigation_test.dart` (neu; lesend `lib/ui/shop/seedshop_screen.dart`, `lib/game/seedshop_scene_stage.dart`)
- Prüft Wechsel zwischen Tresen, Showroom/Schleuse und Mutterpflanzenraum sowie Semantics-Labels ≥ 48 dp.

## `WORLD-24` · `P1` · `IN_PROGRESS` — `DmiGrowshopScreen` Kategorien-Filter & Scroll-Tests
- **Code-SHA:** `ccc72b8148490cb79fea303ae695be9595da31a2`
- **DEV · Build Pipeline:** Run `#733` (`53267859555`) · `CANCELLED` nach nachfolgendem Push; keine QM-Freigabe, Status bleibt IN_PROGRESS.
- **Ziel-Dateien:** `test/ui/shop/dmi_growshop_filter_test.dart` (neu; lesend `lib/ui/shop/dmi_growshop_screen.dart`)
- Widget-Test ergänzt: Kategorie-Umschaltung, gesperrter Kauf-Button und overflow-freies Layout auf 16:9 & 20:9.

## `CHAR-23` · `P0` · `OPEN` — Multi-GLB-Registry & `characterId`-Auflösung in `FlutterSceneCharacterView` (`C2`)
- **Ziel-Dateien:** `lib/game/character/flutter_scene_character_view.dart`, `lib/game/character/glb_character_model.dart`, `test/game/character/multi_glb_registry_test.dart` (neu)
- Lädt Charaktere/NPCs generisch per `characterId` aus einem Manifest statt hardcoded `c01_trellis2_v1.glb`, ohne Platzhalter-Flash.
- **BLOCKED:** Manifest-Schema und verbindlicher Runtime-Manifestpfad sind in den Referenzdocs/Assets nicht definiert; vor Implementierung ist ein gemeinsamer Datenvertrag erforderlich.

## `CHAR-15J` · `P2` · `BLOCKED` — Optionale A-Pose-Generierung via Nano Banana 3
- Wartet auf Gemini-API-Guthaben (`GITHUB2GEMINI_API_KEY`, `HTTP 402`).

## `WLD-MAP-01` · `P0` · `BLOCKED` — Alle 15 fertigen `city_map`-Layer live rendern
- **Ziel-Dateien:** `lib/ui/game/city_map_screen.dart`, `test/ui/game/city_map_layers_test.dart` (neu)
- Aktiviert Verkehr, Fußgänger, Radfahrer, Brunnen, Dachdampf, Tag/Nacht & Regen aus `game_assets/runtime/scenes/city_map/` statt nur `city_master.webp`.
- **BLOCKED:** City-Map-Manifest weist visuelle Prüfung und Runtime-Freigabe weiterhin als pending aus; Import Summary bestätigt keinen abgeschlossenen Runtime-Import. Layer dürfen vor visueller Freigabe und Runtime-Promotion nicht in die App eingebunden werden.

## `WLD-UI-01` · `P1` · `IN_PROGRESS` — `ComicSpeechBubble`-Oneliner (`S01`/`S02`/`S08`) & Tag/Nacht-Licht (`S03`/`S04`)
- **Code-SHA:** `ab1738af5fee8c0c8378afe13f57c631f5d5573a`
- **Ziel-Dateien:** `lib/game/world_scene_stages.dart`, `test/game/scene_mood_and_oneliners_test.dart` (neu)
- Kurze humorvolle Oneliner beim Betreten + dezente Tageszeit-/Zeltlicht-Tönung ohne Lesbarkeitsverlust.

## `WLD-UI-02` · `P1` · `BLOCKED` — `Weedify`-Radio-Mini-Player & Wohnzimmer-Trophäenregal (`S03`)
- **Ziel-Dateien:** `lib/ui/game/grow_room_screen.dart`, `lib/ui/game/world_stage_screen.dart`, `test/ui/game/homebase_props_test.dart` (neu)
- Kleines Radio-Widget (`lib/app/radio_catalog.dart`) und sichtbares Urkunden-/Erfolg-Regal in `S03_wohnzimmer`.
- **BLOCKED:** `RadioCatalog` enthält absichtlich keine freigegebenen Tracks; technische QA, Lizenzprüfung und Listening-Freigabe fehlen. Ein abspielbarer Mini-Player wäre ohne freigegebene Audioinhalte nicht umsetzbar.

## `WLD-MINI-01` · `P1` · `OPEN` — Minispiel-Overlay + Pfand- & Recycling-Sortier-Run (`S08`/`S10`)
- **Ziel-Dateien:** `lib/ui/minigames/recycling_sort_game.dart` (neu), `test/ui/minigames/recycling_sort_game_test.dart` (neu)
- Wiederverwendbares 30-Sek.-Minispiel-Overlay (immer verfügbar, 0 % Weed, `Coins`-Reward via `SideQuestService`).

## `WLD-MINI-02` · `P1` · `OPEN` — Paket-Tetris (`S09`) & Kiosk-Stoßzeit (`S06`)
- **Ziel-Dateien:** `lib/ui/minigames/packet_stack_game.dart` (neu), `test/ui/minigames/packet_stack_game_test.dart` (neu)
- Kompakte 40–45-Sek.-Alltags-Minispiele für Coins außerhalb der Schicht.

## `WLD-MINI-03` · `P1` · `OPEN` — Temporäre Glücks-Events UI (Hinweis-Pin + Zeitungsrunde / Entlaufener Hund)
- **Ziel-Dateien:** `lib/ui/minigames/lucky_encounter_sheet.dart` (neu), `test/ui/minigames/lucky_encounter_sheet_test.dart` (neu)
- Zeigt den aktiven Szenen-Hinweis-Pin nur im echten Zeit-/Wetterfenster (`LuckyEncounterScheduler`) inkl. Briefkasten-Zielwurf-Minispiel.

## `CHAR-24` · `P0` · `IN_PROGRESS` — NPC-LOD-Manager & Frame-Cache (`max. 3` gleichzeitige 3D-Figuren/Szene) (`C2`)
- **Code-SHA:** `c7ea2899bf334c8a6761ec2f66203369c92292b9`
- **Ziel-Dateien:** `lib/game/character/npc_lod_manager.dart` (neu), `test/game/character/npc_lod_manager_test.dart` (neu)
- Begrenzt aktive 3D-Figuren pro Szene auf max. `3`, recycelt geladene Modelle sauber und hält Textur-/RAM-Verbrauch stabil.

## `CHAR-26` · `P1` · `OPEN` — Welle-2-Avatare & Stadt-NPCs (`c04`, `c05`, `c08`, `c09`, `c11`–`c16`; ohne `c10` Katze) (`C3`)
- **Ziel-Dateien:** `docs/implementation/char/CHAR-wave2-batch.md` (neu), `game_assets/runtime/characters/manifest.json`
- Batch-Verarbeitung der restlichen A-Pose-Quellen inkl. Polygon-/Lizenzreport. `c10_katze_orange` bleibt strikt ausgeschlossen vom 22-Bone-Humanoid-Rig.
