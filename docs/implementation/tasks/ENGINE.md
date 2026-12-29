# Lane `ENGINE` — CI, `flutter_scene`, Simulation & Release

> Vereint `DEV` + `GAME`. **Scope:** `.github/workflows/**`, `tool/ci/**`, `android/**`, `pubspec.yaml`, `lib/core/**`, `test/**`.
> **Hinweis:** `pre-commit.ci - push: error during ci config` ignorieren (keine `.pre-commit-config.yaml` im Repo) — maßgeblich ist nur `DEV · Build Pipeline`.

## `GAME-03` · `P1` · `OPEN` — Guided First Grow (automatische Checkliste)
- BLOCKED: Die vier Event-Contracts können ohne Prüfung der konkreten Kauf-, Saat-, Pflege- und Kursabschluss-Auslösepunkte nicht regressionssicher ergänzt und verdrahtet werden; die vorhandenen Checklisten-Callbacks bilden nur manuelle Toggles ab.
- Fehlende 4 `GameEvent`-Typen (`Kurs-Abschluss`, `Equipment-Kauf`, `Samen-Saat`, `Pflegeaktion`) in `lib/core/events/game_event.dart` ergänzen, an den echten Auslösepunkten emittieren und mit den 5 Schritten in `lib/app/my_app.dart` + Unit-Test verbinden (`[ci:screenshots=city_map,s04_grow_room]`).

## `GAME-04` · `P1` · `OPEN` — Smart-Grow-Alarme
- BLOCKED: Für den aktuellen Main-HEAD 55f7e35f27e877aeb34eb39dbdf0f38e57dbeb01 existiert kein erfolgreicher DEV-Build-Lauf auf exakt diesem SHA; der letzte grüne Lauf 52520723464 gehört zu 25986299006b8d3f7df6b5155675f4992d9da6c8.
- Remote-Alarme aus `remoteTelemetry`; Zeitschaltuhr-Feedback & `GrowLink`-Feed im echten Spiel prüfen (`[ci:screenshots=s04_grow_room]`). *(Letzter Code-CI-Lauf `52520723464` ist grün — nicht auf fehlende CI-Runs bei `.md`-Commits warten.)*

## `DEV-05` · `P0` · `BLOCKED` — `flutter_scene`-Android-GPU-Abnahme
- `EnableFlutterGPU=true`, `c01_textured_v1.glb`, `c01_trellis2_v1.glb` und `flutter_scene: ^0.25.0` sind bereits drin (`25986299` grün).
- Wartet auf **`WORLD-06`** (`TentInteriorStage` + Headless-Test-Fallback); danach nur noch APK-Build + `[ci:android=05_s04_grow_room]` abnehmen.

## `GAME-09` · `P1` · `OPEN` — Vertical-Slice-Journey
- Automatischer Test T1 → Kauf → Aufbau → Saat → Ernte → Trocknung → Curing → Entsorgung inkl. Save/Load. (Hinweis: `lib/ui/harvest/harvest_screen.dart` liest noch altes `strains.json` — Alt-Kataloge erst nach Nutzer-`JA` löschen.)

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
