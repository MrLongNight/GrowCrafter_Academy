# Lane `ENGINE` — CI, `flutter_scene`, Simulation & Release

> Vereint `DEV` + `GAME`. **Scope:** `.github/workflows/**`, `tool/ci/**`, `android/**`, `pubspec.yaml`, `lib/core/**`, `test/**`. **Lese-Quelle:** `docs/architecture/SIM_PARAMS_REFERENCE.md`, `docs/architecture/PLANT_3D_TIMELAPSE_SPEC.md` (explizit freigegeben).
> **Hinweis:** `pre-commit.ci - push: error during ci config` ignorieren (keine `.pre-commit-config.yaml` im Repo) — maßgeblich ist nur `DEV · Build Pipeline`. **Mehrere aufeinanderfolgende Einzeldatei-Commits sind ausdrücklich erlaubt** (kein atomarer Multi-File-Commit nötig).

## `GAME-11` · `P0` · `OPEN` — Simulation gegen `SIM_PARAMS_REFERENCE.md` abgleichen
BLOCKED: Der DIF-Datenvertrag ist trotz Freigabe des Features nicht definiert: TentClimate persistiert derzeit nur temperatureCelsius; calculate()/advanceMinute() liefern einen lampOn-abhängigen Einzelwert, aber weder getrennte Tages-/Nachtwerte noch deren Aggregationsregel. Unklar bleibt, ob Sollwerte, Messwerte oder Tagesextrema gespeichert werden und wie ein Lampenwechsel innerhalb eines Simulations-Tages zugeordnet wird. Ohne diese Semantik sind Feldnamen, Save-Migration und Regressionstests nicht belastbar festlegbar.
- **Nutzer-Freigabe (30.12.2026):** Rückwärtskompatibles neues Medium-Feld (`soil` vs. `soilless`/`hydro`, Legacy-Fallback über `substrateType`) sowie Tag-/Nacht-Temperatur in `TentClimate` für DIF sind ausdrücklich freigegeben.
- **Bereits umgesetzt:** `climate_physics.dart` + `smart_monitor_evaluator.dart` (`58dfc359`, Remote-VPD & Taupunkt-Alarme), `15 °C`, `35 % rH` und blütephasige `75 % rH`-Grenze.
- **Restarbeit:** (1) Substrat-pH-Schwellen (`Erde 6,0–7,0`, `Soilless/Hydro 5,5–6,2`) über das neue Medium-Feld inkl. Legacy-Migration & Tests; (2) Tag-/Nacht-/DIF-Abbildung in `TentClimate` rückwärtskompatibel + Tests. *(Keine bestehenden Saves verfälschen.)*

## `GAME-03` · `P1` · `OPEN` — Guided First Grow (automatische Checkliste)
- BLOCKED: Die vier Aktionen liegen in getrennten UI-/Service-Flows (Academy-Abschluss, Growshop-Kauf, Seedshop-Saat und Grow-Room-Pflege); ihre bestätigten Erfolgs-/Persistenzpunkte sind in den geprüften Screens allein noch nicht durchgängig bis zur zentralen Session-Event-Pipeline nachgewiesen, daher wäre eine Emission an UI-Tap-Callbacks nicht zuverlässig.
- Fehlende 4 `GameEvent`-Typen (`Kurs-Abschluss`, `Equipment-Kauf`, `Samen-Saat`, `Pflegeaktion`) in `lib/core/events/game_event.dart` ergänzen, an den echten Auslösepunkten emittieren und mit den 5 Schritten in `lib/app/my_app.dart` + Unit-Test verbinden (`[ci:screenshots=city_map,s04_grow_room]`).

## `GAME-04` · `P1` · `OPEN` — Smart-Grow-Alarme
- Remote-Alarme aus `remoteTelemetry`; Zeitschaltuhr-Feedback & `GrowLink`-Feed im echten Spiel prüfen (`[ci:screenshots=s04_grow_room]`). *(Nie auf fehlende CI-Runs bei `.md`-Commits warten.)*

## `DEV-05` · `P0` · `OPEN` — `flutter_scene`-Android-GPU-Abnahme
- `EnableFlutterGPU=true`, `flutter_scene: 0.25.1`, `hero_cannabis_v1.glb` (`ASSETS-05`), `PlantVisualParams` (`GAME-12`) und `Plant3DTentOverlay` (`WORLD-06`) sind drin.
- **Bereits grün:** `Special · Android UI-Interaction E2E (05_s04_grow_room)` in Lauf `52599987400` sowie vollständige `DEV · Build Pipeline` inkl. Release-APK (`growcrafter-academy-android-apk`) in Lauf `52771808261`. Ausstehend: visuelle Sichtprüfung der 3D-Pflanze auf echtem Android-Gerät / GPU-Emulator.

## `GAME-09` · `P1` · `OPEN` — Vertical-Slice-Journey
- Automatischer Test T1 → Kauf → Aufbau → Saat → Ernte → Trocknung → Curing → Entsorgung inkl. Save/Load. (Hinweis: `lib/ui/harvest/harvest_screen.dart` liest noch altes `strains.json` — Alt-Kataloge erst nach Nutzer-`JA` löschen.)

## `GAME-02` · `P1` · `OPEN` — Economy-Balance
- Startset + erste Samen mit 500 Coins, zweiter Grow über Ernte/Jobs erreichbar (`lib/core/config/`).

## `GAME-08` · `P1` · `OPEN` — Feature-Flag `kEnableCosmeticIap`
- Default `false` (im Release 1.0 unsichtbar, Code bleibt erhalten); Widget-Test für `false`/`true`.

## `DEV-09` · `P1` · `OPEN` — Release-Signing & `.aab`-Workflow
- `android/app/build.gradle.kts` + Release-Workflow (Upload-Key aus CI-Secrets, R8, `versionCode`, 16-KB-Page-Size).

## `DEV-04` · `P2` · `OPEN` — E2E-Report-Helfer
- Code und Unit-Tests vorhanden; grünen Lauf von `dev-e2e-android.yml` prüfen.

## `GAME-10` · `P2` · `OPEN` — Save-Robustheit
- Migrationskette v1→aktuell, `.bak` bei korrupter Datei, Export/Import-Tests.
