# Lane `ENGINE` — CI, `flutter_scene`, Simulation & Release

> Vereint `DEV` + `GAME`. **Scope:** `.github/workflows/**`, `tool/ci/**`, `android/**`, `pubspec.yaml`, `lib/core/**`, `test/**`. **Lese-Quelle:** `docs/architecture/SIM_PARAMS_REFERENCE.md`, `docs/architecture/PLANT_3D_TIMELAPSE_SPEC.md` (explizit freigegeben).
> **Hinweis:** `pre-commit.ci - push: error during ci config` ignorieren (keine `.pre-commit-config.yaml` im Repo) — maßgeblich ist nur `DEV · Build Pipeline`. **Mehrere aufeinanderfolgende Einzeldatei-Commits sind ausdrücklich erlaubt** (kein atomarer Multi-File-Commit nötig).
> **10-Min.-Takt & Entblockungs-Regel (1 Task/Lauf):** Alle referenzierten `docs/**` sind zum **Lesen** freigegeben. Pro Lauf **genau einen** Task direkt per GitHub-Connector auf `main` umsetzen (1 bis wenige Einzeldatei-Commits `[<TASK-ID>]`, kein lokales Git/Flutter/Rebase nötig; `pre-commit.ci` ignorieren). Läuft `DEV · Build Pipeline` für einen vorigen Task noch, direkt nächsten `OPEN`-Task mit anderen Ziel-Dateien starten; bei echtem Blocker max. 1 Bullet (`BLOCKED`) und sofort nächsten `OPEN`-Task wählen.

## `GAME-03` · `P0` · `OPEN` — Guided First Grow (automatische Checkliste)
- **Ziel-Dateien:** `lib/core/events/game_event.dart`, `lib/app/game_session.dart`, `lib/ui/game/first_grow_checklist.dart`, `test/core/events/game_event_checklist_test.dart`
- Entblockt (Session heißt `lib/app/game_session.dart`, nicht `game_session_notifier.dart`): 4 fehlende `GameEvent`-Typen (`CourseCompleted`, `EquipmentPurchased`, `SeedPlanted`, `PlantCarePerformed`) in `game_event.dart` ergänzen, reinen Event→Checklisten-Reducer (5 Schritte aus `FirstGrowChecklist`) anbinden + Unit-Test (`[ci:screenshots=city_map,s04_grow_room]`).

## `GAME-02` · `P1` · `OPEN` — Economy-Balance
- **Ziel-Dateien:** `lib/core/config/job_config.dart`, `test/core/economy/economy_balance_test.dart`
- Entblockt: Autoritativer Standard-Lagerlohn steht in `lib/app/my_app.dart:163-166` (`id: 'warehouse'`, `payPerShift: 100`). Als `const int kDefaultWarehousePayPerShift = 100;` in `job_config.dart` definieren und in `economy_balance_test.dart` gegen echte Katalog-JSONs (`growshop_catalog.json`/`seedshop_catalog.json`) prüfen: Startset + erste Samen ≤ 500 Coins, zweiter Grow ≤ 2 Schichten.

## `GAME-04` · `P1` · `OPEN` — Smart-Grow-Alarme
- **Ziel-Dateien:** `lib/core/automation/smart_monitor_evaluator.dart`, `test/ui/game/grow_link_alerts_test.dart`
- Pfad korrigiert (`lib/core/automation/`, nicht `lib/core/sim/`): Remote-Alarme aus `remoteTelemetry`, Zeitschaltuhr-Feedback & `GrowLinkPhoneSheet`-Feed per Unit-/Widget-Test + `[ci:screenshots=s04_grow_room]` absichern.

## `DEV-11` · `P1` · `OPEN` — App-Größen- & Runtime-Asset-Budget-Check
- IN_PROGRESS: Code-SHA `225075fba311122540567e18d0cb181987029c6b` (`tool/ci/check_bundle_budget.py`, `tool/ci/test_check_bundle_budget.py`); CI-Nachweis für diesen SHA ausstehend (Push-Runs: 0; `pre-commit.ci` nicht maßgeblich).
- **Ziel-Dateien (neu anlegen):** `tool/ci/check_bundle_budget.py`, `tool/ci/test_check_bundle_budget.py`
- Read-only Python-Check + Unit-Tests für `game_assets/runtime/`: prüft Gesamtgröße (Budget < 120 MB Runtime-Assets für < 150 MB AAB), Einzeldatei-Limit und verbotene Nicht-Runtime-Formate (`.png`/`.jpg`/`.wav` außerhalb erlaubter Ausnahmen); klare JSON-/CLI-Ausgabe.

## `DEV-12` · `P1` · `OPEN` — Compliance- & Store-Metadaten-Check
- **Ziel-Dateien (neu anlegen):** `tool/ci/check_store_compliance.py`, `tool/ci/test_check_store_compliance.py`
- Read-only Python-Check + Unit-Tests gegen `docs/legal/COMPLIANCE.md`: prüft `AndroidManifest.xml` (keine verbotenen Tracking-/Location-Permissions), zentrale KCanG-Grenzwerte in `lib/core/legal/cang_rules.dart` und verbotene Händler-/Verkaufsbegriffe in `lib/l10n/*.arb`.

## `DEV-14` · `P1` · `OPEN` — Offline-Catch-Up-Randfälle & Determinismus
- **Ziel-Dateien (neu anlegen):** `test/core/sim/offline_catchup_edge_cases_test.dart`
- Regressionstests für Rückwärts-Uhr (`ClockMovedBackwards`), Catch-Up-Deckel (`CatchUpCapped`) und wiederholte Catch-Up-Aufrufe ohne Zustandsdrift.

## `DEV-15` · `P2` · `OPEN` — l10n-Referenz-Check (`AppLocalizations` in `lib/`)
- **Ziel-Dateien (neu anlegen):** `tool/ci/check_arb_keys_in_code.py`, `tool/ci/test_check_arb_keys_in_code.py`
- Read-only Python-Check + Unit-Tests: gleicht genutzte `l10n.<key>`-Referenzen in `lib/` gegen `lib/l10n/app_de.arb` ab (meldet fehlende oder ungenutzte Keys als JSON-/CLI-Bericht).

## `DEV-05` · `P0` · `REVIEW` *(wartet auf Nutzer-Sichtprüfung am Android-Gerät)* — `flutter_scene`-Android-GPU-Abnahme
- `EnableFlutterGPU=true`, `flutter_scene: 0.25.1`, `hero_cannabis_v1.glb`, `PlantVisualParams` und `Plant3DTentOverlay` sind grün in `52599987400` & `52851352989`. Kein weiterer Code-Task nötig.

## `DEV-09` · `P1` · `BLOCKED` *(wartet auf Upload-Keystore-Secrets vom Nutzer)* — Release-Signing & `.aab`-Workflow
- `android/app/build.gradle.kts` + Release-Workflow (Upload-Key aus CI-Secrets, R8, `versionCode`, 16-KB-Page-Size) — erst umsetzen, sobald Upload-Keystore & Secret-Namen bereitstehen.
