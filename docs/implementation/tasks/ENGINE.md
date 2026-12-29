# Lane `ENGINE` — CI, `flutter_scene`, Simulation & Release

> Vereint `DEV` + `GAME`. **Scope:** `.github/workflows/**`, `tool/ci/**`, `android/**`, `pubspec.yaml`, `lib/core/**`, `test/**`.

## `DEV-07` · `P0` · `OPEN` — CI-Tags aus allen Commits eines Push auswerten
- `.github/workflows/dev-build-pipeline.yml`, `tool/ci/parse_scope.py` + Tests: Messages aus `BASE_SHA..HEAD` vereinigen statt `git log -1`; unbekannte IDs nur warnen; `s10_entsorgung` ergänzen.

## `DEV-05` · `P0` · `OPEN` — `flutter_scene` im Hauptspiel für Android & CI scharfstellen
- `pubspec.yaml` (`flutter_scene: ^0.25.0` / `0.25.1`), `pubspec.lock`, `android/app/src/main/AndroidManifest.xml` (`io.flutter.embedding.android.EnableFlutterGPU=true`), Headless-Test-Fallback für `flutter test`.
- Abnahme: APK-Build grün + `[ci:android=05_s04_grow_room]`.

## `GAME-05` · `P0` · `IN_PROGRESS` — `alive unfinished` nach 150 Tagen
- Fix (`9f67c537`, `preflower` 12/12) auf `main`; Todesraten ok (`perfect` 9,5 %, `solid` 11,5 %, `neglect` 100 %). Offen: bestätigender 200-Seed-Run (≥ 90 % `perfect` erreichen `ripe`).
BLOCKED: Der bestätigende 200-Seed-Run (≥ 90 % `perfect` bis `ripe`) ist nicht durch einen grünen CI-Lauf belegt; für aktuellen Main-SHA `ab9b1ded971249df6a88dbc1ebc7874ad0151f81` gibt es keine Push-Workflow-Runs und `pre-commit.ci - push` steht auf `error`.

## `GAME-07` · `P0` · `OPEN` — `skill_tree.json` als einzige Kursquelle
- `D-061/D-062` abschließen + Save-Migration testen; Alt-Kataloge erst nach Nutzer-`JA` löschen.

## `GAME-03` · `P1` · `IN_PROGRESS` — Guided First Grow
- Checkliste vorhanden (`950dd7e2`); offen: Schritte automatisch durch Spielereignisse abhaken (`[ci:screenshots=city_map,s04_grow_room]`).

## `GAME-04` · `P1` · `IN_PROGRESS` — Smart-Grow-Alarme
- Remote-Alarme aus `remoteTelemetry`; offen: Zeitschaltuhr-Feedback & `GrowLink`-Feed prüfen (`[ci:screenshots=s04_grow_room]`).

## `GAME-09` · `P1` · `OPEN` — Vertical-Slice-Journey
- Nach `GAME-05`/`07`: automatischer Test T1 → Kauf → Aufbau → Saat → Ernte → Trocknung → Curing → Entsorgung inkl. Save/Load.

## `GAME-02` · `P1` · `OPEN` — Economy-Balance
- Startset + erste Samen mit 500 Coins, zweiter Grow über Ernte/Jobs erreichbar (`lib/core/config/`).

## `GAME-08` · `P1` · `OPEN` — Feature-Flag `kEnableCosmeticIap`
- Default `false` (im Release 1.0 unsichtbar, Code bleibt erhalten); Widget-Test für `false`/`true`.

## `DEV-09` · `P1` · `OPEN` — Release-Signing & `.aab`-Workflow
- `android/app/build.gradle.kts` + Release-Workflow (Upload-Key aus CI-Secrets, R8, `versionCode`, 16-KB-Page-Size).

## `DEV-03` · `P1` · `IN_PROGRESS` — Screenshot `s04_grow_room_open`
- Umgesetzt (`03c99bcc`); offen: Lauf mit `[ci:screenshots=s04_grow_room_open]` prüfen.

## `DEV-04` · `P2` · `IN_PROGRESS` — E2E-Report-Helfer
- Code und Unit-Tests vorhanden; offen: grüner Lauf von `dev-e2e-android.yml`.

## `GAME-10` · `P2` · `OPEN` — Save-Robustheit
- Migrationskette v1→aktuell, `.bak` bei korrupter Datei, Export/Import-Tests.
