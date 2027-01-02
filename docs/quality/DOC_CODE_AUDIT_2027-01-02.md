# Doku-vs.-Code-Audit (Stichproben, 02.01.2027)

Gezielter Abgleich zwischen Dokumentation, Katalogdaten, Assets und aktuellem Code-Stand (`main`).

## 1. Stichproben-Ergebnis (10 Prüfungen)

| # | Prüfbereich | Doku-Aussage | Tatsächlicher Code-/Asset-Stand | Status |
| --- | --- | --- | --- | --- |
| 1 | **`README.md` Katalogzahlen** | `9` Tracks, `27` Stufen, `157` Units, `8` Seminare, `28` Marken, `148` Produkte, `6` Breeder, `34` Seedshop-Angebote | Exakt identisch in `game_assets/runtime/data/skill_tree.json`, `growshop_catalog.json`, `seedshop_catalog.json` | ✅ OK |
| 2 | **`docs/README.md` Links** | Einstiegspunkt aller Dokus | 8 kaputte Links auf bereits archivierte Dateien gefunden | 🔧 Behoben |
| 3 | **Workflow-Doku** | `MVP-Implementierungsplan.md` verwies noch auf `D-077` / `CI-QA.md` | Widerspruch zu `WORKFLOW_PLAYBOOK.md` (`D-081`), `CI-QA.md` nach `docs/archive/` verschoben | 🔧 Behoben |
| 4 | **Grow-Tagebuch (`WORLD-18`)** | Grow-Tagebuch-UI entfernt | Panel in `grow_room_screen.dart` weg, aber `JournalScreen` & `_AppRoute.journal` noch in `lib/app/my_app.dart` (Z. 52, 118, 730, 848, 1358) | ⚠️ Drift (`JA`-Liste) |
| 5 | **3D-Charaktere** | `c01_trellis2_v1.glb` aktiv | `FlutterSceneCharacterView` nutzt `c01_trellis2_v1.glb`; `c01_textured_v1.glb` (EU-Sperre) hat **0 Refs** in `lib/`; `modular_humanoid_v1.glb` noch in `glb_character_model.dart`; kein `Icons.person`-Platzhalter im Schlafzimmer mehr | ✅ OK (Altlast auf `JA`-Liste) |
| 6 | **3D-Pflanze & Shader** | `hero_cannabis_v1.glb` aktiv, Shader offen | `hero_cannabis_v1.glb` in `plant_3d_tent_overlay.dart` & `plant_3d_inspector_modal.dart`; `plant_comic.fmat` noch **0 Refs** in `lib/` (korrekt offen in `WORLD-06B`); `LICENSE.txt` (`sativa_plant_mods.blend`) offen in `PLANT-05` | ✅ Konsistent |
| 7 | **Szenen & City-Map** | 10+ kanonische Szenen | `12` Ordner in `game_assets/scenes/`, `1.119` WebP-Dateien in `game_assets/runtime/scenes/` | ✅ OK |
| 8 | **Lerninhalte** | DE-Kerndokus + Pools (`needsReview`) | `15` DE-Unit-MDs (`T1`/`T8`/`T9`), `14` JSON-Pools, `0` EN-Spiegel (Backlog ab `CONTENT-50`), `game_assets/runtime/content/` korrekt leer vor Nutzer-`approved` | ✅ OK |
| 9 | **Audio** | OGG-Cues warten auf Hörfreigabe | `132` Quell-Dateien in `game_assets/audio/`, `0` Runtime-OGGs in `game_assets/runtime/audio/` (korrekt blockiert in `AUDIO-05B`) | ✅ OK |
| 10 | **Tests & Repo-Hygiene** | Sauberes Repo, gute Testdeckung | `152` Dart-Tests, `57` Python-Tests, `0` getrackte Temp-/Cache-Dateien, `0` Nicht-WebP/OGG-Medien in `runtime/`, `0` Dateien ≥ 5 MB | ✅ OK |

## 2. Aufräum-Kandidaten — Alle 5 erledigt (02.01.2027, nach Nutzer-`5× JA`)
1. ✅ **`c01_textured_v1.glb`** (Hunyuan3D, EU-Lizenzsperre) gelöscht & aus `pubspec.yaml` entfernt.
2. ✅ **2D-C01-Altpfad (`CHAR-11`)** gelöscht (`C01_character-male_import_package/`, `lib/game/c01_*.dart`, `c01_rig_editor_panel.dart`, zugehörige Tests & `pubspec.yaml`-Einträge).
3. ✅ **`JournalScreen` & `_AppRoute.journal`** aus `lib/app/my_app.dart`, `academy_shell_screen.dart`, `city_map_screen.dart`, `world_stage_screen.dart` & Tests entfernt (`GrowJournal`-Core-Daten bleiben erhalten).
4. ✅ **6 redundante Audio-Dokus** in `docs/assets/` entfernt und in `AUDIO_SPEC.md` + `AUDIO_NEEDS_MATRIX.md` konsolidiert.
5. ✅ **`docs/archive/CI-QA.md` & `docs/archive/qm-draft-world13-15.patch`** endgültig gelöscht.
