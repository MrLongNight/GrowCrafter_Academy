# Lane `ENGINE` — CI, `flutter_scene`, Simulation & Release

> Vereint `DEV` + `GAME`. **Scope:** `.github/workflows/**`, `tool/ci/**`, `android/**`, `pubspec.yaml`, `lib/core/**`, `test/**`. **Lese-Quelle:** `docs/architecture/SIM_PARAMS_REFERENCE.md`, `docs/architecture/PLANT_3D_TIMELAPSE_SPEC.md` (explizit freigegeben).
> **Hinweis:** `pre-commit.ci - push: error during ci config` ignorieren (keine `.pre-commit-config.yaml` im Repo) — maßgeblich ist nur `DEV · Build Pipeline`. **Mehrere aufeinanderfolgende Einzeldatei-Commits sind ausdrücklich erlaubt** (kein atomarer Multi-File-Commit nötig).

## `GAME-11` · `P0` · `OPEN` — Simulation gegen `SIM_PARAMS_REFERENCE.md` abgleichen
- BLOCKED: DEV Build Pipeline #373 für `58dfc3597b9bb188a94e008a47e548046bb21c33` scheitert in Schicht 1 bei `Verify Dart formatting`; Analyse und Tests werden dadurch übersprungen.
- `climate_physics.dart` + Tests (`3b2b923e`, CI `52544220712` **grün**) sind fertig. Nächster konkreter Schritt: `docs/architecture/SIM_PARAMS_REFERENCE.md` (Teil 2.1–2.7, explizit freigegebene Lese-Quelle) gegen `lib/core/config/climate_config.dart`, `lib/core/config/plant_config.dart` und `lib/core/automation/smart_monitor_evaluator.dart` abgleichen — `airVaporPressureDeficitKpa` / `leafVaporPressureDeficitKpa` / `dewPointCelsius` einbinden bzw. Abweichungen direkt mit Unit-Tests korrigieren (Einzeldatei-Commits nacheinander sind OK).

## `GAME-03` · `P1` · `OPEN` — Guided First Grow (automatische Checkliste)
- BLOCKED: Die vier Aktionen liegen in getrennten UI-/Service-Flows (Academy-Abschluss, Growshop-Kauf, Seedshop-Saat und Grow-Room-Pflege); ihre bestätigten Erfolgs-/Persistenzpunkte sind in den geprüften Screens allein noch nicht durchgängig bis zur zentralen Session-Event-Pipeline nachgewiesen, daher wäre eine Emission an UI-Tap-Callbacks nicht zuverlässig.
- Fehlende 4 `GameEvent`-Typen (`Kurs-Abschluss`, `Equipment-Kauf`, `Samen-Saat`, `Pflegeaktion`) in `lib/core/events/game_event.dart` ergänzen, an den echten Auslösepunkten emittieren und mit den 5 Schritten in `lib/app/my_app.dart` + Unit-Test verbinden (`[ci:screenshots=city_map,s04_grow_room]`).

## `GAME-04` · `P1` · `OPEN` — Smart-Grow-Alarme
- Remote-Alarme aus `remoteTelemetry`; Zeitschaltuhr-Feedback & `GrowLink`-Feed im echten Spiel prüfen (`[ci:screenshots=s04_grow_room]`). *(Nie auf fehlende CI-Runs bei `.md`-Commits warten.)*

## `GAME-12` · `P0` · `OPEN` — Stufenlose Timelapse- & 3D-Pflanzen-Visual-Brücke (`PlantVisualParams`)
- Spec: `docs/architecture/PLANT_3D_TIMELAPSE_SPEC.md` (Abschnitt 3) — sofort startbar, keine Asset-Abhängigkeit.
- Neue reine Dart-Klasse `lib/core/sim/plant/plant_visual_params.dart` + Unit-Tests (`test/core/sim/plant/plant_visual_params_test.dart`): übersetzt `(PlantState, TentClimate, StrainDef, List<DiagnosisFinding>)` deterministisch in stufenlose `0.0..1.0`-Werte (`growthProgress`, `budMaturity`, `originMode` `seed`/`cutting` mit Default `seed` für bestehende Saves, `heightScale`/`widthScale`/`budScale`, `strainTintRgb`/`purpleFade`/`autumnFade`, `circadianPhase`/`circadianWeight` für Tag/Nacht-Atmen im Zeitraffer, `windSpeed`/`windWeight`, kontinuierliche Symptom-Intensitäten `droopy`/`yellowLowerLeaves`/`crispyTips`/`curledUp`/`whiteFuzz` plus offene `extraSymptoms`-Map für spätere `SIM_PARAMS_REFERENCE`-Erweiterungen, sowie `potMoistureState` `dry`/`normal`/`wet`).
- Stellt flüssige, sprungfreie Interpolation auch bei extremer Spielbeschleunigung (kompletter Timelapse-Zyklus) sicher. Abnahme: `flutter test` grün.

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

## `DEV-03` · `P1` · `OPEN` — Screenshot `s04_grow_room_open`
- Umgesetzt (`03c99bcc`), aber Duplicate-Key-Bug `tent-equipment-frame-vent_t1_01-tentActive` im offenen Zelt beheben + `[ci:screenshots=s04_grow_room_open]` grün prüfen.

## `DEV-04` · `P2` · `OPEN` — E2E-Report-Helfer
- Code und Unit-Tests vorhanden; grünen Lauf von `dev-e2e-android.yml` prüfen.

## `GAME-10` · `P2` · `OPEN` — Save-Robustheit
- Migrationskette v1→aktuell, `.bak` bei korrupter Datei, Export/Import-Tests.
