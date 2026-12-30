# Lane `ENGINE` — CI, `flutter_scene`, Simulation & Release

> Vereint `DEV` + `GAME`. **Scope:** `.github/workflows/**`, `tool/ci/**`, `android/**`, `pubspec.yaml`, `lib/core/**`, `test/**`. **Lese-Quelle:** `docs/architecture/SIM_PARAMS_REFERENCE.md`, `docs/architecture/PLANT_3D_TIMELAPSE_SPEC.md` (explizit freigegeben).
> **Hinweis:** `pre-commit.ci - push: error during ci config` ignorieren (keine `.pre-commit-config.yaml` im Repo) — maßgeblich ist nur `DEV · Build Pipeline`. **Mehrere aufeinanderfolgende Einzeldatei-Commits sind ausdrücklich erlaubt** (kein atomarer Multi-File-Commit nötig).
> **Batch- & Entblockungs-Regel:** Alle in dieser Lane referenzierten Docs/Specs unter `docs/` sind ausdrücklich zum **Lesen** freigegeben. Pro Stundenlauf **möglichst mehrere unabhängige `OPEN`-Tasks** abarbeiten — ist ein Task blockiert, Blocker in 1 Bullet dokumentieren und **sofort mit dem nächsten unblockierten `OPEN`-Task fortfahren** (nie den Lauf still beenden). **GitHub-Connector:** Kein lokales Git/Flutter/Rebase nötig — direkt per GitHub-Connector auf `main` committen (CI prüft automatisch nach Code-Push; nie wegen fehlender CI-Läufe auf Docs/`[skip ci]`-Commits blocken).

## `GAME-11` · `P0` · `OPEN` — Simulation gegen `SIM_PARAMS_REFERENCE.md` abgleichen
- **Datenvertrag (verbindlich, rückwärtskompatibel):**
  - `PlantState`: optionales Feld `growingMedium` (`soil` | `soilless` | `hydro`, Default `soil` für Legacy-Saves). pH-Schwellen: `soil` `6.0–7.0`, `soilless`/`hydro` `5.5–6.2`.
  - `TentClimate`: optionale nullable Felder `dayTempCelsius` / `nightTempCelsius` (letzter gemessener Wert je `lampOn`-Phase, wird bei jedem `lampOn`-Tick aktualisiert; Legacy-Fallback `null`, `temperatureCelsius` bleibt erhalten). `difCelsius` = `dayTempCelsius - nightTempCelsius`, falls beide gesetzt, sonst `null`.
- **Bereits umgesetzt:** `climate_physics.dart` + `smart_monitor_evaluator.dart` (`58dfc359`), `15 °C`, `35 % rH` und blütephasige `75 % rH`-Grenze.
- **Umsetzen:** Beide optionalen Felder inkl. `copyWith`/JSON-Save-Fallback + Unit-Tests in `test/core/sim/` direkt umsetzen und pushen (CI verifiziert).

## `GAME-03` · `P1` · `OPEN` — Guided First Grow (automatische Checkliste)
- Fehlende 4 `GameEvent`-Typen (`Kurs-Abschluss`, `Equipment-Kauf`, `Samen-Saat`, `Pflegeaktion`) in `lib/core/events/game_event.dart` ergänzen, an den echten Zustands-/Session-Auslösepunkten emittieren und mit den 5 Schritten in `lib/app/my_app.dart` + Unit-Test verbinden (`[ci:screenshots=city_map,s04_grow_room]`).

## `GAME-08` · `P1` · `OPEN` — Feature-Flag `kEnableCosmeticIap`
- Konstante `kEnableCosmeticIap = false` in `lib/core/config/feature_flags.dart` (oder bestehender Config) anlegen; zugehörige Kosmetik-Sektion in `SettingsScreen` nur rendern wenn Flag `true` (im Release 1.0 unsichtbar); Widget-Test für `false` und `true`.

## `GAME-02` · `P1` · `OPEN` — Economy-Balance
- Startset + erste Samen mit 500 Coins (getestet: 457 Coins); zusätzlich Unit-Test absichern, dass zweiter Grow (1× Starter-Samen + Substrat-Nachkauf) aus ≤ 2 Lager-Schichten oder 1 Ernte erreichbar ist (`lib/core/config/`).

## `GAME-09` · `P1` · `OPEN` — Vertical-Slice-Journey
- Deterministischer Integration-/Service-Test T1 → Kauf → Aufbau → Saat → Ernte → Trocknung → Curing → Entsorgung inkl. Save/Load. (Alt-Kataloge wie `strains.json` erst nach Nutzer-`JA` löschen.)

## `GAME-04` · `P1` · `OPEN` — Smart-Grow-Alarme
- Remote-Alarme aus `remoteTelemetry`; Zeitschaltuhr-Feedback & `GrowLink`-Feed per Widget-/Unit-Test + `[ci:screenshots=s04_grow_room]` absichern.

## `DEV-05` · `P0` · `REVIEW` *(wartet auf Nutzer-Sichtprüfung am Android-Gerät)* — `flutter_scene`-Android-GPU-Abnahme
- `EnableFlutterGPU=true`, `flutter_scene: 0.25.1`, `hero_cannabis_v1.glb`, `PlantVisualParams` und `Plant3DTentOverlay` sind grün in `52599987400` & `52771808261`. Kein weiterer Code-Task nötig; wartet nur auf visuelle Prüfung am echten Gerät.

## `DEV-09` · `P1` · `BLOCKED` *(wartet auf Upload-Keystore-Secrets vom Nutzer)* — Release-Signing & `.aab`-Workflow
- `android/app/build.gradle.kts` + Release-Workflow (Upload-Key aus CI-Secrets, R8, `versionCode`, 16-KB-Page-Size) — erst umsetzen, sobald Upload-Keystore & Secret-Namen bereitstehen.

## `DEV-04` · `P2` · `OPEN` — E2E-Report-Helfer
- Code und Unit-Tests vorhanden; grünen Lauf von `dev-e2e-android.yml` prüfen.

## `GAME-10` · `P2` · `OPEN` — Save-Robustheit
- Migrationskette v1→aktuell, `.bak` bei korrupter Datei, Export/Import-Tests — nach nächstem grünen `DEV · Build Pipeline`-Lauf von QM abschließbar.
