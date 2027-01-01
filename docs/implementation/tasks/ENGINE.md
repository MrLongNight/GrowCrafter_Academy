# Lane `ENGINE` — CI, `flutter_scene`, Simulation & Release

> **Scope:** `.github/workflows/**`, `tool/ci/**`, `android/**`, `pubspec.yaml`, `lib/core/**`, `test/**` (ohne `test/game/**`, `test/ui/game/**`). **Regeln/Kurzprompt:** [`TASKS.md`](../TASKS.md). Ein Task/Lauf; `REWORK` > `IN_PROGRESS`-Check > höchster `OPEN` (P0→P2). `pre-commit.ci` ignorieren; maßgeblich ist nur `DEV · Build Pipeline`.

## `GAME-03B` · `P0` · `READY_FOR_QM` — Guided First Grow Runtime-Verdrahtung
- **Code-SHA:** `a9f815b2859fa070697f4a364e3e7616561329c1` · **CI:** SUCCESS #642 (`53046711986`)
- `openGrowTent`-Ereignis ergänzt, `applyFirstGrowEvent` in `GameSession` angebunden; Session-Test prüft idempotente Schritte.

## `GAME-04` · `P1` · `READY_FOR_QM` — Smart-Grow-Alarme
- **Code-SHA:** `880f97dabf9ee0f76e669dfef558c069c56416be` · **CI:** SUCCESS #627 (`53029447665`)
- `smart_monitor_evaluator.dart` + `grow_link_alerts_test.dart`: Remote-Alarme, Zeitschaltuhr-Feedback, `GrowLinkPhoneSheet`-Feed.

## `DEV-12` · `P1` · `READY_FOR_QM` — Compliance- & Store-Metadaten-Check
- **Code-SHA:** `2c04cc1ffd8bd588e2ff5bf71e2a18c3d30b22af` · **CI:** SUCCESS #627 (`53029447665`)
- `tool/ci/check_store_compliance.py` + Test: Manifest-Permissions, KCanG-Grenzwerte, verbotene Händlerbegriffe in ARB.

## `DEV-14` · `P1` · `READY_FOR_QM` — Offline-Catch-Up-Randfälle & Determinismus
- **Code-SHA:** `2aa55881d602beba95183fb58cac0b5ad9788acf` · **CI:** SUCCESS #628 (`53033230988`)
- `test/core/sim/offline_catchup_edge_cases_test.dart`: `ClockMovedBackwards`, `CatchUpCapped`, wiederholte Aufrufe ohne Drift.

## `DEV-15` · `P2` · `READY_FOR_QM` — l10n-Referenz-Check (`l10n.<key>`)
- **Code-SHA:** `4488b6210bda9fb737d337ee30fbde1c1751758e` · **CI:** SUCCESS #637 (`53040841847`)
- `tool/ci/check_arb_keys_in_code.py` + Test prüft `l10n.<key>` gegen `lib/l10n/app_de.arb`; `AppLocalizations`-Zugriffe folgen in `DEV-19`.

## `DEV-16` · `P2` · `READY_FOR_QM` — GitHub-Workflow-Sanity-Check
- **Code-SHA:** `365e692b0f2277fe4650372bda735d38b75eeae1` · **CI:** SUCCESS #631 (`53036057563`)
- `tool/ci/check_workflows.py` + Test: gültiges YAML, `permissions`, `timeout-minutes`, keine hartcodierten Secrets.

## `DEV-17` · `P2` · `READY_FOR_QM` — Save-Migration- & Restore-Randfalltests
- **Code-SHA:** `123dd755639cf2f32ce8e0257ccabd30bd35499e` · **CI:** SUCCESS #635 (`53038043176`)
- `test/core/state/save_migrator_edge_cases_test.dart`: unbekannte Schema-Version, korruptes JSON, negativer Wallet-Stand, ungültige Besitzmengen.

## `GAME-13` · `P1` · `IN_PROGRESS` — Trocknungs- und Curing-Grenzfälle absichern
- **Code-SHA:** `c9e05f9b03254f4666df87e08aad8a58fceacd4a`
- **Ziel-Datei (neu angelegt):** `test/core/sim/harvest/drying_cure_boundary_test.dart`
- **Nur lesend:** `lib/core/sim/harvest/drying_cure.dart`, `lib/core/config/harvest_config.dart`, `test/core/sim/harvest/drying_cure_test.dart`
- Regressionstests für `DryingBatch.advance`: 24-h-Schritt ≙ 1.440 Minuten-Schritte bei 60 % und 75 % RH (`elapsedSeconds`, `effectiveSeconds`, `moldExposureSeconds`, `qualityFactor` mit Toleranz, `currentWeightGrams`); `moldRisk` ist einen Schritt unter `harvestDryingMoldDelaySeconds` falsch und bei Erreichen wahr; `advance` nach Abschluss ist idempotent.
- Nachweis: `flutter test test/core/sim/harvest/drying_cure_boundary_test.dart`; Änderungen an `drying_cure.dart` nur bei echtem Fehlschlag.

## `DEV-18` · `P1` · `IN_PROGRESS` — QA-Workflow: fehlende Testpfade und Python-Guards ausführen
- **Ziel-Dateien:** `.github/workflows/dev-quality-checks.yml`, `docs/architecture/DECISIONS.md`
- QA-Job ergänzt `flutter test --concurrency=2 --reporter expanded test/tool/ test/widget_test.dart`, `python3 -m unittest discover -s tool/content -p 'test_*.py'`, `python3 -m unittest discover -s tool/audio -p 'test_*.py'`, `python3 tool/ci/check_store_compliance.py`, `python3 tool/ci/check_bundle_budget.py`.
- Nächste freie Decision (`D-078`) dokumentiert: diese fünf Schritte sind blockierend; `check_arb_keys_in_code.py` und `check_workflows.py` folgen erst nach `DEV-19`/`DEV-22`. `permissions: contents: read` bleibt.
- **Code-SHA:** `f8fdba6926513bb732934d22eccabfdcace24ffb`
- Nachweis: QA-Job auf `main` grün und alle fünf Schritte ausgeführt.

## `DEV-19` · `P1` · `IN_PROGRESS` — l10n-Referenz-Check erkennt `AppLocalizations`-Zugriffe
- **Ziel-Dateien:** `tool/ci/check_arb_keys_in_code.py`, `tool/ci/test_check_arb_keys_in_code.py`
- Referenzerkennung für `AppLocalizations.of(context)!.key` und mehrzeilige Ketten (`!.`/`.` am Zeilenende) sowie Methodenaufrufe erweitern; Kommentare und String-Literale bleiben maskiert, `l10n.key` bleibt gültig.
- Regressionstests: Getter, parametrisierte Methode, mehrzeilige Kette, `l10n.key`, Kommentar, String-Literal. Keine ARB-Keys löschen; echte unbenutzte Keys dürfen gemeldet bleiben.
- **Code-SHA:** `9686dd71899949d0afb223cb410b5625e54df1ee` (Parser: `2fd2b1edaf14afb80fab199a7c1a2369524dd8db`).
- Nachweis: `python3 -m unittest discover -s tool/ci -p 'test_check_arb_keys_in_code.py' -v` grün; `python3 tool/ci/check_arb_keys_in_code.py --json` liefert `missingKeys: []` und keine der 20 bisher falsch gemeldeten Schlüssel unter `unusedKeys`.

## `DEV-22` · `P1` · `OPEN` — PyYAML für den Scope-Job reproduzierbar pinnen
- **Ziel-Dateien (neu anlegen):** `tool/ci/requirements.txt` · **Ziel-Datei:** `.github/workflows/dev-build-pipeline.yml`
- `PyYAML==6.0.2` in `tool/ci/requirements.txt`; im Scope-Job vor `Run scope parser unit tests` `actions/setup-python@v7` (Python `3.12`) und `python3 -m pip install --disable-pip-version-check -r tool/ci/requirements.txt` ergänzen. Permissions bleiben unverändert.
- Nachweis: `python3 -m unittest discover -s tool/ci -p 'test_check_workflows.py' -v` grün; Scope-Job grün.

## `DEV-20` · `P2` · `OPEN` — Read-only Workstock-Validator für die drei Lane-Dateien
- **Ziel-Dateien (neu anlegen):** `tool/ci/check_workstock.py`, `tool/ci/test_check_workstock.py`
- Liest nur die drei Lane-Dateien, parst Kopfzeilen, zählt Tasks je Status/Lane und meldet mit Exit 1: kaputte Kopfzeile, unbekannter Status, doppelte Task-ID (auch laneübergreifend), fehlende Lane-Datei. Ohne Option ist `<6 OPEN` kein Fehler; `--min-open 6` macht es zum Fehler. Ausgabe je Lane: `ENGINE: OPEN=… IN_PROGRESS=… …`.
- Unit-Tests mit temporären Lane-Dateien: gültige Zählung, doppelte ID über Lanes, unbekannter Status, kaputte Kopfzeile, `--min-open`. Keine CI-Verdrahtung in diesem Task.
- Nachweis: `python3 -m unittest discover -s tool/ci -p 'test_check_workstock.py' -v` grün; `python3 tool/ci/check_workstock.py` endet auf dem Repo mit Exit 0.

## `DEV-21` · `P2` · `OPEN` — Eingefrorenes v9-Save-Fixture und Migrationstest
- **Ziel-Dateien (neu anlegen):** `test/fixtures/save/v9.json`, `test/core/state/save_migrator_v9_fixture_test.dart`
- **Nur lesend:** `lib/core/state/save_migrator.dart`, `docs/architecture/save_schema.md`, vorhandene Fixtures unter `test/fixtures/save/`
- Minimales gültiges v9-Save mit `academy`-Namespace und ohne `smartMonitor` als unveränderliches Fixture. Test: `SaveMigrator.migrate` ergibt `schemaVersion: 10`, `smartMonitor` mit leeren Regeln, Quiet Hours `22`–`7`, keinem manuellen Reminder; `academy` und übrige Bereiche bleiben erhalten; Fixture selbst bleibt `schemaVersion: 9`.
- Nachweis: `flutter test test/core/state/save_migrator_v9_fixture_test.dart` grün.

## `DEV-05` · `P0` · `REVIEW` *(wartet auf Nutzer-Sichtprüfung am Android-Gerät)* — `flutter_scene`-Android-GPU-Abnahme
- `EnableFlutterGPU=true`, `flutter_scene: 0.25.1`, `hero_cannabis_v1.glb`, `PlantVisualParams` und `Plant3DTentOverlay` sind grün in `52599987400` & `52851352989`. Kein weiterer Code-Task nötig; sichtbare 3D-Prüfung im APK läuft über `WORLD-20`.

## `DEV-09` · `P1` · `BLOCKED` *(wartet auf Upload-Keystore-Secrets vom Nutzer)* — Release-Signing & `.aab`-Workflow
- `android/app/build.gradle.kts` + Release-Workflow (Upload-Key aus CI-Secrets, R8, `versionCode`, 16-KB-Page-Size) — erst umsetzen, sobald Upload-Keystore & Secret-Namen bereitstehen.
