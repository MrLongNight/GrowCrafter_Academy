# Lane `ENGINE` — CI, `flutter_scene`, Simulation & Release

> Vereint `DEV` + `GAME`. **Scope:** `.github/workflows/**`, `tool/ci/**`, `android/**`, `pubspec.yaml`, `lib/core/**`, `test/**`. **Lese-Quelle:** `docs/architecture/SIM_PARAMS_REFERENCE.md`, `docs/architecture/PLANT_3D_TIMELAPSE_SPEC.md` (explizit freigegeben).
> **Hinweis:** `pre-commit.ci - push: error during ci config` ignorieren (keine `.pre-commit-config.yaml` im Repo) — maßgeblich ist nur `DEV · Build Pipeline`. **Mehrere aufeinanderfolgende Einzeldatei-Commits sind ausdrücklich erlaubt** (kein atomarer Multi-File-Commit nötig).

## `GAME-11` · `P0` · `OPEN` — Simulation gegen `SIM_PARAMS_REFERENCE.md` abgleichen
- `climate_physics.dart` + `smart_monitor_evaluator.dart` (`58dfc359`, Remote-VPD & Taupunkt-Alarme) sind formatiert & getestet. Stichprobe `plant_config.dart` vs. `SIM_PARAMS_REFERENCE.md` S. 76: Tagestemp-Ziele passen (Seedling `24 °C` ∈ `23–26`, Veg `25 °C` ∈ `24–28`, Flower `23 °C` ∈ `23–26`/`20–24`). **Hinweis:** `docs/architecture/SIM_PARAMS_REFERENCE.md` ist in Zeile 3 ausdrücklich als Lese-Quelle freigegeben; Rest-Abgleich (rH/pH/Stress-Grenzen/DIF) kann ohne Blocker abgeschlossen werden.

## `GAME-03` · `P1` · `OPEN` — Guided First Grow (automatische Checkliste)
- BLOCKED: Die vier Aktionen liegen in getrennten UI-/Service-Flows (Academy-Abschluss, Growshop-Kauf, Seedshop-Saat und Grow-Room-Pflege); ihre bestätigten Erfolgs-/Persistenzpunkte sind in den geprüften Screens allein noch nicht durchgängig bis zur zentralen Session-Event-Pipeline nachgewiesen, daher wäre eine Emission an UI-Tap-Callbacks nicht zuverlässig.
- Fehlende 4 `GameEvent`-Typen (`Kurs-Abschluss`, `Equipment-Kauf`, `Samen-Saat`, `Pflegeaktion`) in `lib/core/events/game_event.dart` ergänzen, an den echten Auslösepunkten emittieren und mit den 5 Schritten in `lib/app/my_app.dart` + Unit-Test verbinden (`[ci:screenshots=city_map,s04_grow_room]`).

## `GAME-04` · `P1` · `OPEN` — Smart-Grow-Alarme
- Remote-Alarme aus `remoteTelemetry`; Zeitschaltuhr-Feedback & `GrowLink`-Feed im echten Spiel prüfen (`[ci:screenshots=s04_grow_room]`). *(Nie auf fehlende CI-Runs bei `.md`-Commits warten.)*

## `GAME-12` · `P0` · `IN_PROGRESS` — Stufenlose Timelapse- & 3D-Pflanzen-Visual-Brücke (`PlantVisualParams`)
BLOCKED: DEV Build #396 (Run 52599987400, SHA da8d4fd303c1a8789c3d5e7f7c5d76aeb82c8fbb) bestätigt `grow_room_screen_test.dart:427`: `_openPlantSeedDialog` liefert für `seed_t1_01` keine Kandidaten; der Code filtert bei fehlendem Katalogprodukt/Mapping, Clone-Mapping, `mvpPlayable=false` oder weniger als einer verbleibenden Einheit. Welche Bedingung für die Testdaten zutrifft, ist aus dem Joblog allein nicht unterscheidbar; aktueller dokumentierter main-SHA `2702679b2360e5a10e3deea64ddb5af6a5144d7a` hat keinen DEV-Push-Run. Separat bleibt DEV Build #386 (Run 52592350257, SHA 9bd960a2cd5621c98bbcfc40d044108075dc8845) beim Release-APK-Build abgebrochen; ein erfolgreicher APK-Nachweis fehlt.
- Implementiert in `5c1c727` (`lib/core/sim/plant/plant_visual_params.dart` + Test, `dart format` sauber, inkl. `lerp()`, `timeAccelerationFactor` & `extraSymptoms`). CI-Lauf `52559224487` steht noch aus. `strainTintRgb` ist im Konstruktor und bei `lerp()` bereits durch unveränderliche Snapshots geschützt; Regressionstest vorhanden.

## `DEV-05` · `P0` · `BLOCKED` — `flutter_scene`-Android-GPU-Abnahme
- `EnableFlutterGPU=true`, `c01_textured_v1.glb`, `c01_trellis2_v1.glb` und `flutter_scene` sind drin (`25986299` grün; bei Einbau auf `flutter_scene: ^0.25.1` gehen, da `0.25.1` das Flutter-Minimum auf `3.47.6` senkt).
- Wartet auf **`WORLD-06`** (`TentInteriorStage` + `.fmat` + Headless-Test-Fallback); danach APK-Build + `[ci:android=05_s04_grow_room]` abnehmen.

## `GAME-09` · `P1` · `OPEN` — Vertical-Slice-Journey
- Automatischer Test T1 → Kauf → Aufbau → Saat → Ernte → Trocknung → Curing → Entsorgung inkl. Save/Load. (Hinweis: `lib/ui/harvest/harvest_screen.dart` liest noch altes `strains.json` — Alt-Kataloge erst nach Nutzer-`JA` löschen.)

## `GAME-02` · `P1` · `OPEN` — Economy-Balance
- Startset + erste Samen mit 500 Coins, zweiter Grow über Ernte/Jobs erreichbar (`lib/core/config/`).

## `GAME-08` · `P1` · `OPEN` — Feature-Flag `kEnableCosmeticIap`
- Default `false` (im Release 1.0 unsichtbar, Code bleibt erhalten); Widget-Test für `false`/`true`.

## `DEV-09` · `P1` · `OPEN` — Release-Signing & `.aab`-Workflow
- `android/app/build.gradle.kts` + Release-Workflow (Upload-Key aus CI-Secrets, R8, `versionCode`, 16-KB-Page-Size).

## `DEV-03` · `P1` · `IN_PROGRESS` — Screenshot `s04_grow_room_open`
- Duplicate-Key-Ursache behoben (`TentInteriorStage`: 17 Multi-Slot-Bundles wie `vent_t1_01` in `exhaust`/`carbon_filter`/`circulation` werden jetzt über `seenProductIds` einmalig gerendert + Regressionstest). Ausstehend: `[ci:screenshots=s04_grow_room_open]` grün prüfen.

## `DEV-04` · `P2` · `OPEN` — E2E-Report-Helfer
- Code und Unit-Tests vorhanden; grünen Lauf von `dev-e2e-android.yml` prüfen.

## `GAME-10` · `P2` · `OPEN` — Save-Robustheit
- Migrationskette v1→aktuell, `.bak` bei korrupter Datei, Export/Import-Tests.
