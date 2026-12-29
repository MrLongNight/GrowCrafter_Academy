# Lane `ENGINE` — CI, `flutter_scene`, Simulation & Release

> Vereint `DEV` + `GAME`. **Scope:** `.github/workflows/**`, `tool/ci/**`, `android/**`, `pubspec.yaml`, `lib/core/**`, `test/**`.

## `DEV-05` · `P0` · `OPEN` — `flutter_scene` im Hauptspiel für Android & CI scharfstellen
- BLOCKED: Manifest-GPU-Metadatum und GLB-Assetregistrierung sind bereits vorhanden; `TentInteriorStage` bindet `flutter_scene` noch nicht ein. Der in ENGINE.md geforderte Headless-Test-Fallback ist ausdrücklich erst nach WORLD-06 fällig, daher fehlt derzeit die Voraussetzung für eine sichere DEV-05-Codeänderung.
- `android/app/src/main/AndroidManifest.xml` (`EnableFlutterGPU=true`) und `pubspec.yaml` (`c01_textured_v1.glb`) sind eingetragen.
- Offen: Headless-Test-Fallback für `flutter test` anlegen, sobald `WORLD-06` `flutter_scene` in `lib/game/tent_interior_stage.dart` einbindet; `flutter_scene: ^0.25.0` ist bereits in `pubspec.yaml:33`.
- Abnahme: APK-Build grün + `[ci:android=05_s04_grow_room]`. Danach weiter mit **`GAME-07`**.

## `GAME-07` · `P0` · `OPEN` — `skill_tree.json` als einzige Kursquelle
- `D-061/D-062` abschließen + Save-Migration testen; Alt-Kataloge erst nach Nutzer-`JA` löschen.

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
