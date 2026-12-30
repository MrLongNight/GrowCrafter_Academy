# Lane `ENGINE` — CI, `flutter_scene`, Simulation & Release

> Vereint `DEV` + `GAME`. **Scope:** `.github/workflows/**`, `tool/ci/**`, `android/**`, `pubspec.yaml`, `lib/core/**`, `test/**`. **Lese-Quelle:** `docs/architecture/SIM_PARAMS_REFERENCE.md`, `docs/architecture/PLANT_3D_TIMELAPSE_SPEC.md` (explizit freigegeben).
> **Hinweis:** `pre-commit.ci - push: error during ci config` ignorieren (keine `.pre-commit-config.yaml` im Repo) — maßgeblich ist nur `DEV · Build Pipeline`. **Mehrere aufeinanderfolgende Einzeldatei-Commits sind ausdrücklich erlaubt** (kein atomarer Multi-File-Commit nötig).

## `GAME-11` · `P0` · `IN_PROGRESS` — Simulation gegen `SIM_PARAMS_REFERENCE.md` abgleichen
BLOCKED: Eine sichere pH-/Substrat-Änderung ist noch nicht möglich: PlantState.substrateType ist nachweislich das Nährstoffpreset (light/preFertilized), während plant_config.dart und plant_simulation.dart weiterhin globale pH-Stressgrenzen 5,5–7,5 verwenden; ohne ein separates Medium-Feld samt expliziter Legacy-Zuordnung würde eine Umdeutung bestehende Saves verfälschen. Die notwendige autoritative Referenz für substratspezifische Soll-/Stressbereiche liegt außerhalb des ausdrücklich erlaubten Lesebereichs dieses Laufs; daher keine Grenzwerte erfinden. Zusätzlich persistiert TentClimate nur einen Temperaturwert, sodass DIF erst nach einem rückwärtskompatiblen Tag-/Nacht-Datenvertrag und Regressionstests ergänzt werden kann. Im Code sind 15 °C, 35 % rH und die blütephasige 75-%-rH-Grenze bereits umgesetzt.
Referenz `docs/architecture/SIM_PARAMS_REFERENCE.md` ist freigegebene Lesequelle und wurde geprüft. Konkrete offene Abweichungen: Stressgrenzen in `plant_config.dart` (Temperatur aktuell <16 °C statt Referenz <15 °C; rH <25 % statt <35 %; obere rH-Schwelle global 80 % statt blütephasenspezifisch >75 %), Substrat-pH-Schwellen (aktuell 5,5–7,5; Referenz unterscheidet Erde 6,0–7,0 und Soilless/Hydro 5,5–6,2 mit Stressbereichen) sowie fehlende Tag/Nacht-/DIF-Abbildung. pH-/DIF-Änderungen erst nach eindeutiger Zuordnung der vorhandenen Substrattypen und Klimadaten modellieren; keine pauschalen Grenzwertänderungen ohne passende Tests.
- `climate_physics.dart` + `smart_monitor_evaluator.dart` (`58dfc359`, Remote-VPD & Taupunkt-Alarme) sind formatiert & getestet. Stichprobe `plant_config.dart` vs. `SIM_PARAMS_REFERENCE.md` S. 76: Tagestemp-Ziele passen (Seedling `24 °C` ∈ `23–26`, Veg `25 °C` ∈ `24–28`, Flower `23 °C` ∈ `23–26`/`20–24`). **Hinweis:** `docs/architecture/SIM_PARAMS_REFERENCE.md` ist in Zeile 3 ausdrücklich als Lese-Quelle freigegeben; Rest-Abgleich (rH/pH/Stress-Grenzen/DIF) kann ohne Blocker abgeschlossen werden.

## `GAME-03` · `P1` · `OPEN` — Guided First Grow (automatische Checkliste)
- BLOCKED: Die vier Aktionen liegen in getrennten UI-/Service-Flows (Academy-Abschluss, Growshop-Kauf, Seedshop-Saat und Grow-Room-Pflege); ihre bestätigten Erfolgs-/Persistenzpunkte sind in den geprüften Screens allein noch nicht durchgängig bis zur zentralen Session-Event-Pipeline nachgewiesen, daher wäre eine Emission an UI-Tap-Callbacks nicht zuverlässig.
- Fehlende 4 `GameEvent`-Typen (`Kurs-Abschluss`, `Equipment-Kauf`, `Samen-Saat`, `Pflegeaktion`) in `lib/core/events/game_event.dart` ergänzen, an den echten Auslösepunkten emittieren und mit den 5 Schritten in `lib/app/my_app.dart` + Unit-Test verbinden (`[ci:screenshots=city_map,s04_grow_room]`).

## `GAME-04` · `P1` · `OPEN` — Smart-Grow-Alarme
- Remote-Alarme aus `remoteTelemetry`; Zeitschaltuhr-Feedback & `GrowLink`-Feed im echten Spiel prüfen (`[ci:screenshots=s04_grow_room]`). *(Nie auf fehlende CI-Runs bei `.md`-Commits warten.)*

## `GAME-12` · `P0` · `BLOCKED` — Stufenlose Timelapse- & 3D-Pflanzen-Visual-Brücke (`PlantVisualParams`)
BLOCKED: Für den Implementierungs-SHA `5c1c7271d95e3e7b48d7fee9f11b6cfa0b2a8dd9` ist weiterhin nur DEV-Lauf #381 (`52559224487`, `cancelled`) dokumentiert; ein vollständig grüner DEV-/APK-Nachweis fehlt, daher keine QM-Freigabe.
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
BLOCKED: Quell- und Regressionstest sind unter lib/game/tent_interior_stage.dart und test/game/tent_interior_stage_test.dart vorhanden; die Multi-Slot-Regression ist bereits abgedeckt, aber der erforderliche Screenshot-Lauf [ci:screenshots=s04_grow_room_open] kann mit den verfügbaren GitHub-Aktionen nicht dispatcht werden und ein code-seitiger offener Fix ist nicht belegt.
- Duplicate-Key-Ursache behoben (`TentInteriorStage`: 17 Multi-Slot-Bundles wie `vent_t1_01` in `exhaust`/`carbon_filter`/`circulation` werden jetzt über `seenProductIds` einmalig gerendert + Regressionstest). Ausstehend: `[ci:screenshots=s04_grow_room_open]` grün prüfen.

## `DEV-04` · `P2` · `OPEN` — E2E-Report-Helfer
- Code und Unit-Tests vorhanden; grünen Lauf von `dev-e2e-android.yml` prüfen.

## `GAME-10` · `P2` · `OPEN` — Save-Robustheit
- Migrationskette v1→aktuell, `.bak` bei korrupter Datei, Export/Import-Tests.
