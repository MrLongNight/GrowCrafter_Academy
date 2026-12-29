# Lane `ENGINE` — CI, `flutter_scene`, Simulation & Release

> Vereint `DEV` + `GAME`. **Scope:** `.github/workflows/**`, `tool/ci/**`, `android/**`, `pubspec.yaml`, `lib/core/**`, `test/**`.

## `GAME-07` · `P0` · `OPEN` — `skill_tree.json` als einzige Kursquelle
- BLOCKED: D-061/D-062 und Save-Migration v8→v9 sind im aktuellen Code bereits implementiert und durch vorhandene Unit-Tests abgedeckt; der aktuelle Main-HEAD `71774c96ecd85cce474680f260205b3f04db7c6d` hat jedoch `pre-commit.ci - push: error` und keinen Push-Workflow-Run. Der konkrete Pre-Commit-Fehler ist über den Ergebnislink nicht abrufbar; ohne Diagnose und vollständig grünen CI-Nachweis keine sichere weitere Codeänderung oder READY_FOR_QM.
- `D-061/D-062` in `lib/core/academy/academy_progress_service.dart`, `lib/core/economy/growshop_service.dart`, `lib/core/economy/seedshop_service.dart`, `lib/core/state/game_state.dart` abschließen + Save-Migration v8→v9 in `test/` testen; Alt-Kataloge erst nach Nutzer-`JA` löschen.

## `DEV-05` · `P0` · `BLOCKED` — `flutter_scene` im Hauptspiel für Android & CI scharfstellen
- `android/app/src/main/AndroidManifest.xml` (`EnableFlutterGPU=true`) und `pubspec.yaml` (`c01_textured_v1.glb`, `flutter_scene: ^0.25.0`) sind eingetragen (`d468fac3`).
- Wartet auf **`WORLD-06`** (`flutter_scene`-Einbindung in `lib/game/tent_interior_stage.dart`); erst danach Headless-Test-Fallback für `flutter test` ergänzen und `[ci:android=05_s04_grow_room]` abnehmen.

## `GAME-03` · `P1` · `OPEN` — Guided First Grow (automatische Checkliste)
- Checkliste vorhanden (`950dd7e2`). Die 5 Schritte in `lib/app/my_app.dart` an die echten Spielereignisse (Kurs-Abschluss, Equipment-Kauf, Samen-Saat, Pflegeaktion, Ernte) anbinden + Unit-Test (`[ci:screenshots=city_map,s04_grow_room]`).

## `GAME-04` · `P1` · `OPEN` — Smart-Grow-Alarme
- Remote-Alarme aus `remoteTelemetry`; Zeitschaltuhr-Feedback & `GrowLink`-Feed im echten Spiel prüfen (`[ci:screenshots=s04_grow_room]`).

## `GAME-09` · `P1` · `OPEN` — Vertical-Slice-Journey
- Nach `GAME-07`: automatischer Test T1 → Kauf → Aufbau → Saat → Ernte → Trocknung → Curing → Entsorgung inkl. Save/Load.

## `GAME-02` · `P1` · `OPEN` — Economy-Balance
- Startset + erste Samen mit 500 Coins, zweiter Grow über Ernte/Jobs erreichbar (`lib/core/config/`).

## `GAME-08` · `P1` · `OPEN` — Feature-Flag `kEnableCosmeticIap`
- Default `false` (im Release 1.0 unsichtbar, Code bleibt erhalten); Widget-Test für `false`/`true`.

## `DEV-09` · `P1` · `OPEN` — Release-Signing & `.aab`-Workflow
- `android/app/build.gradle.kts` + Release-Workflow (Upload-Key aus CI-Secrets, R8, `versionCode`, 16-KB-Page-Size).

## `DEV-03` · `P1` · `OPEN` — Screenshot `s04_grow_room_open`
- Umgesetzt (`03c99bcc`), aber Duplicate-Key-Bug `tent-equipment-frame-vent_t1_01-tentActive` im offenen Zelt beheben + `[ci:screenshots=s04_grow_room_open]` grün prüfen.

## `DEV-04` · `P2` · `OPEN` — E2E-Report-Helfer
- Code und Unit-Tests vorhanden; grünen Lauf von `dev-e2e-android.yml` prüfen.

## `GAME-10` · `P2` · `OPEN` — Save-Robustheit
- Migrationskette v1→aktuell, `.bak` bei korrupter Datei, Export/Import-Tests.
