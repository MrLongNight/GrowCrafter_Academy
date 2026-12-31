# Lane `ENGINE` — CI, `flutter_scene`, Simulation & Release

> Vereint `DEV` + `GAME`. **Scope:** `.github/workflows/**`, `tool/ci/**`, `android/**`, `pubspec.yaml`, `lib/core/**`, `test/**`. **Lese-Quelle:** `docs/architecture/SIM_PARAMS_REFERENCE.md`, `docs/architecture/PLANT_3D_TIMELAPSE_SPEC.md` (explizit freigegeben).
> **Hinweis:** `pre-commit.ci - push: error during ci config` ignorieren (keine `.pre-commit-config.yaml` im Repo) — maßgeblich ist nur `DEV · Build Pipeline`. **Mehrere aufeinanderfolgende Einzeldatei-Commits sind ausdrücklich erlaubt** (kein atomarer Multi-File-Commit nötig).
> **10-Min.-Takt & Entblockungs-Regel (1 Task/Lauf):** Alle referenzierten `docs/**` sind zum **Lesen** freigegeben. Pro Lauf **genau einen** Task direkt per GitHub-Connector auf `main` umsetzen (1 bis wenige Einzeldatei-Commits `[<TASK-ID>]`, kein lokales Git/Flutter/Rebase nötig; `pre-commit.ci` ignorieren). Läuft `DEV · Build Pipeline` für einen vorigen Task noch, direkt nächsten `OPEN`-Task mit anderen Ziel-Dateien starten; bei echtem Blocker max. 1 Bullet (`BLOCKED`) und sofort nächsten `OPEN`-Task wählen.

## `GAME-03` · `P0` · `OPEN` — Guided First Grow (automatische Checkliste)
- **Ziel-Dateien:** `lib/core/events/game_event.dart`, `lib/app/game_session.dart`, `lib/app/my_app.dart`, `lib/ui/academy/academy_screen.dart`, `lib/ui/shop/dmi_growshop_screen.dart`, `test/core/events/first_grow_events_test.dart`
- 4 fehlende `GameEvent`-Typen (`Kurs-Abschluss`, `Equipment-Kauf`, `Samen-Saat`, `Pflegeaktion`) in `game_event.dart` ergänzen und über `lib/app/game_session.dart` (`pendingEvents`) emittieren (`game_session_notifier.dart` existiert nicht).
- Verbindliche Einstiegspunkte: `academy_screen.dart` (`completeUnit`/`completeStage`, Z. 122–135), `dmi_growshop_screen.dart` (`_purchase`, Z. 169); Saat/Pflege-Callbacks in `my_app.dart` mit `_updateFirstGrowChecklist` verbinden (ohne `grow_room_screen.dart` / `seedshop_screen.dart` anzufassen — kollisionsfrei zu `WORLD`). Unit-Test für alle 5 Checklisten-Schritte (`[ci:screenshots=city_map,s04_grow_room]`).

## `GAME-02` · `P1` · `OPEN` — Economy-Balance
- **Ziel-Dateien:** `lib/core/config/job_config.dart`, `test/core/economy/economy_balance_test.dart`
- Kanonischen Default-Lohn aus `lib/app/my_app.dart:163–166` (`id: 'warehouse'`, `payPerShift: 100`) als `const int kDefaultWarehousePayPerShift = 100;` in `job_config.dart` definieren (Marker `// coverage: declaration-only` behalten; `my_app.dart` nicht anfassen).
- Testdatei (`package:flutter_test/flutter_test.dart`) gegen echte Katalog-JSONs (`growshop_catalog.json`, `seedshop_catalog.json`): Startset + erste Samen (z. B. `seed_t1_03` = 15 Coins, keine Klone in 1.0) ≤ 500 Coins sowie zweiter Grow (günstigster Samen + Substrat-Nachkauf) aus ≤ 2 Lager-Schichten (`200` Coins) finanzierbar.

## `GAME-04` · `P1` · `OPEN` — Smart-Grow-Alarme
- **Ziel-Dateien:** `lib/core/automation/smart_monitor_evaluator.dart`, `test/ui/game/grow_link_alerts_test.dart`
- Remote-Alarme aus `remoteTelemetry` (Pfad korrigiert unter `lib/core/automation/`); Zeitschaltuhr-Feedback & `GrowLink`-Feed per Unit-/Widget-Test absichern (`[ci:screenshots=s04_grow_room]`).

## `DEV-11` · `P1` · `OPEN` — App-Größen- & Runtime-Asset-Budget-Check
- **Ziel-Dateien (neu anlegen):** `tool/ci/check_bundle_budget.py`, `tool/ci/test_check_bundle_budget.py`
- Read-only Python-Check + Unit-Tests für `game_assets/runtime/`: prüft Gesamtgröße (< 120 MB Runtime-Assets für < 150 MB AAB), Einzeldatei-Limit und verbotene Nicht-Runtime-Formate (`.png`/`.jpg`/`.wav` außerhalb erlaubter Ausnahmen) mit klarer JSON-/CLI-Ausgabe.

## `DEV-12` · `P1` · `OPEN` — Compliance- & Store-Metadaten-Check
- **Ziel-Dateien (neu anlegen):** `tool/ci/check_store_compliance.py`, `tool/ci/test_check_store_compliance.py`
- Read-only Python-Check + Unit-Tests gegen `docs/legal/COMPLIANCE.md`: prüft `AndroidManifest.xml` (keine verbotenen Tracking-/Location-Permissions), zentrale KCanG-Grenzwerte in `lib/core/legal/cang_rules.dart` und verbotene Händler-/Verkaufsbegriffe in `lib/l10n/*.arb`.

## `DEV-14` · `P1` · `OPEN` — `tool/content/` & `tool/audio/` Python-Checks in CI verdrahten
- **Ziel-Dateien:** `.github/workflows/dev-quality-checks.yml`, `tool/ci/parse_scope.py`, `tool/ci/test_parse_scope.py`
- `python3 -m unittest discover -s tool/content -p 'test_*.py' -v`, `python3 -m unittest discover -s tool/audio -p 'test_*.py' -v` und `python3 tool/content/check_l10n_parity.py` als schnellen Schritt in `dev-quality-checks.yml` aufnehmen.
- `parse_scope.py` (+ `test_parse_scope.py`) so erweitern, dass Änderungen in `tool/content/`, `tool/audio/` oder `lib/l10n/` die QA-Schicht zuverlässig aktivieren (ohne `run_android_build` unnötig zu triggern).

## `DEV-15` · `P1` · `OPEN` — Deterministischer 90-Tage-T1-Grow-Sim-Smoke
- **Ziel-Dateien:** `tool/sim_balance.dart`, `test/core/sim/t1_grow_lifecycle_smoke_test.dart`
- 90-Tage-Simulation eines Standard-T1-Erde-Grows (Seed → Keimung → Veg → Blüte → Ernte) unter normaler Pflege testen: kein unerwarteter Tod, Ertrag > 0, deterministisches Ergebnis für identischen Seed und plausible `SimParams`-Kennzahlen.

## `DEV-05` · `P0` · `REVIEW` *(wartet auf Nutzer-Sichtprüfung am Android-Gerät)* — `flutter_scene`-Android-GPU-Abnahme
- `EnableFlutterGPU=true`, `flutter_scene: 0.25.1`, `hero_cannabis_v1.glb`, `PlantVisualParams` und `Plant3DTentOverlay` sind grün in `52599987400`, `52851352989` & `52905462519`. Kein weiterer Code-Task nötig.

## `DEV-09` · `P1` · `BLOCKED` *(wartet auf Upload-Keystore-Secrets vom Nutzer)* — Release-Signing & `.aab`-Workflow
- `android/app/build.gradle.kts` + Release-Workflow (Upload-Key aus CI-Secrets, R8, `versionCode`, 16-KB-Page-Size) — erst umsetzen, sobald Upload-Keystore & Secret-Namen bereitstehen.
