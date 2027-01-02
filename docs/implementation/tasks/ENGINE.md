# Lane `ENGINE` — CI, `flutter_scene`, Simulation & Release

> **Scope:** `.github/workflows/**`, `tool/ci/**`, `android/**`, `pubspec.yaml`, `lib/core/**`, `test/**` (ohne `test/game/**`, `test/ui/game/**`).
> **Regeln:** [`TASKS.md`](../TASKS.md). Ein Task/Lauf (`REWORK` > `IN_PROGRESS`-Check > höchster `OPEN`, P0→P2). `pre-commit.ci` ignorieren; maßgeblich ist `DEV · Build Pipeline`.

## `DEV-23` · `P0` · `BLOCKED` — `check_workflows.py`, `check_workstock.py` & `check_arb_keys_in_code.py` im Quality-Workflow aktivieren
- **Code-SHA:** `678e8f5799319e526a22b14da37df260cbb1fb9a`
- **Ziel-Dateien:** `.github/workflows/dev-quality-checks.yml`, `tool/ci/requirements.txt`
- PyYAML aus `tool/ci/requirements.txt` im Quality-Job installieren und `check_workflows.py`, `check_workstock.py` sowie `check_arb_keys_in_code.py` (`missingKeys == []`) als blockierende Prüfungen ausführen (`D-078`).
- Nachweis: `python3 -m unittest discover -s tool/ci -p 'test_*.py' -v` + grüner Quality-Job auf `main`.
- **BLOCKED:** Quality-Job #678 scheitert an `timeout_missing` in 13 weiteren Workflow-Dateien außerhalb des DEV-23-Ziel-Scope; deren globale Timeout-Policy muss als eigener, abgestimmter Scope behoben werden.

## `DEV-24` · `P1` · `BLOCKED` — KCanG-Grenzwerte & Besitzregeln Randfalltests
- **Status:** `BLOCKED`
- **Code-SHA:** `9df749139dee860efc192df40c4425442636c4d3`
- **BLOCKED:** Zugriffsschutz-Randfall ist derzeit nicht testbar: Im legalen Core existiert kein Modell/API für abschließbare Aufbewahrung oder Zugriff durch Dritte; zusätzlich blockiert die DEV-Pipeline den grünen Nachweis durch fehlende `timeout-minutes` in 13 bestehenden Workflow-Jobs außerhalb dieses Test-Tasks.
- **Ziel-Dateien:** `test/core/legal/cang_rules_boundary_test.dart` (neu; lesend `lib/core/legal/cang_rules.dart`, `lib/core/legal/possession_policy.dart`)
- Deterministische Unit-Tests für 0/3/4 Pflanzen, 49,9/50,0/50,1 g Wohnsitz, 25,0/25,1 g unterwegs und Zugriffsschutz.
- Nachweis: `flutter test test/core/legal/cang_rules_boundary_test.dart` grün.

## `GAME-13` · `P1` · `READY_FOR_QM` — Zeit-Boost-Neutralität & Balance-Regressionstest (Goldene Regel G8)
- **Code-SHA:** `5930f2d5f461f58aeb8c9c41992474b0e6ff8c45`
- **CI-Nachweis:** DEV · Build Pipeline · Run-ID `53242663999` · SUCCESS
- **Ziel-Dateien:** `test/core/sim/balance/boost_neutrality_test.dart` (neu; lesend `lib/core/sim/simulation_engine.dart`, `lib/core/time/time_controller.dart`)
- Bei gleichem Seed und gleichen Aktionen liefern 1× vs. 2×/4× Zeit-Boost identisches Trockengewicht und identische Qualität (Boost wirkt nur auf Zeit).
- Nachweis: `flutter test test/core/sim/balance/boost_neutrality_test.dart` grün.

## `DEV-25` · `P1` · `BLOCKED` — `GameEvent`-Vollständigkeits- & Lokalisierungstests
- **Status:** `BLOCKED`
- **Code-SHA:** `4ea2338359588b5c2b4b33958dd9232170d4f7de`
- **BLOCKED:** DEV Pipeline #690 scheitert an einem Analyzer-Fehler in `lib/ui/shop/seedshop_screen.dart`, außerhalb des ENGINE-Lane-Scope; UI-Datei darf in dieser Lane nicht geändert werden.
- **Ziel-Dateien:** `test/core/events/game_event_exhaustiveness_test.dart` (neu; lesend `lib/core/events/game_event.dart`, `lib/ui/events/game_event_mapper.dart`)
- Prüft, dass alle Event-Subtypen (inkl. `CourseCompleted`, `EquipmentPurchased`, `SeedPlanted`, `PlantCarePerformed`, `GrowModeUnlocked`, `SaveRecovered`) nicht-leere DE/EN-Texte liefern.
- Nachweis: `flutter test test/core/events/game_event_exhaustiveness_test.dart` grün.

## `DEV-26` · `P2` · `IN_PROGRESS` — `AcademyProgressService` & `CurriculumProgressResolver` OR-Unlock-Randfälle
- **Code-SHA:** `97d01d19649c23eb16a3aeaba927d4323620fd99`
- **Ziel-Dateien:** `test/core/academy/academy_unlock_edge_cases_test.dart` (neu; lesend `lib/core/academy/academy_progress_service.dart`, `lib/data/content/curriculum_progress_resolver.dart`)
- Randfälle zu `D-061`/`D-062`: OR-Semantik auf `unlock_any_of`, leere Listen, unbekannte IDs, Tier-1-Abschluss schaltet Grow-Modus frei.
- Nachweis: `flutter test test/core/academy/academy_unlock_edge_cases_test.dart` grün.

## `DEV-27` · `P2` · `IN_PROGRESS` — `LogRedactor` & `FileAppLogger` Datenschutz-/PII-Tests
- **Status:** `IN_PROGRESS`
- **Code-SHA:** `839107c4ba4773ce564c92c7ed4c70c95b86d146`
- **Ziel-Dateien:** `test/data/logging/log_redactor_privacy_test.dart` (neu; lesend `lib/data/logging/log_redactor.dart`, `lib/data/logging/file_app_logger.dart`)
- Prüft, dass Tokens, Secrets, Dateipfade mit Nutzernamen und E-Mail-Adressen zuverlässig maskiert werden, ohne Fehlerkontext zu zerstören.
- Nachweis: `flutter test test/data/logging/log_redactor_privacy_test.dart` grün.

## `DEV-28` · `P1` · `IN_PROGRESS` — `ExamPoolLoader` & `ExamEngine` Randfall-Tests
- **Status:** `IN_PROGRESS`
- **Code-SHA:** `f86685153354cb62488ce959eb0a4342b037ce13`
- **Ziel-Dateien:** `test/core/courses/exam_pool_edge_cases_test.dart` (neu; lesend `lib/data/content/exam_pool_loader.dart`, `lib/core/courses/exam_engine.dart`)
- Deterministische Tests für fehlendes Asset, ungültiges JSON, zu wenig Fragen, doppelte IDs und reproduzierbare Ziehung per `SeededRng`.

## `DEV-29` · `P1` · `READY_FOR_QM` — `JobChangePolicy` & `JobSchedule` Schicht-/Mitternacht-Tests
- **Status:** `READY_FOR_QM`
- **CI-Nachweis:** DEV · Build Pipeline · Run-ID `53218516490` · SUCCESS
- **Code-SHA:** `d50aab97016923d1a39ca564bfd1191cbc8de787`
- **Ziel-Dateien:** `test/core/jobs/job_shift_edge_cases_test.dart` (neu; lesend `lib/core/jobs/job_change_policy.dart`, `lib/core/jobs/job_schedule.dart`)
- Testet Schichtwechsel während/außerhalb der Arbeitszeit, Mitternachtsschichten, Wochenenden und 48h-Sperrlogik.

## `GAME-14` · `P1` · `READY_FOR_QM` — `SmartMonitorEvaluator` Hysterese & Schwellwert-Tests
- **Status:** `READY_FOR_QM`
- **Code-SHA:** `1b150b449bbe861fad4431c5c2b3ce2a6930ce62`
- **CI-Nachweis:** DEV · Build Pipeline #715 (`53223495063`) · SUCCESS
- **Ziel-Dateien:** `test/core/automation/smart_monitor_evaluator_edge_cases_test.dart` (neu; lesend `lib/core/automation/smart_monitor_evaluator.dart`)
- Prüft Alarmauslösung an exakten Temperatur-/Luftfeuchte-Grenzen, Deaktivierung bei `isEnabled=false` und fehlender Telemetrie.

## `GAME-15` · `P1` · `READY_FOR_QM` — `DryingCure` Langzeit- & Über-/Untertrocknungs-Tests
- **Status:** `READY_FOR_QM`
- **Code-SHA:** `726dd9a23cc3e8479de535b79abc174403c86646`
- **CI-Nachweis:** DEV · Build Pipeline #718 (`53226505435`) · SUCCESS
- **Ziel-Dateien:** `test/core/sim/harvest/drying_cure_edge_cases_test.dart` (neu; lesend `lib/core/sim/harvest/harvest_process.dart`, `lib/core/config/harvest_config.dart`)
- Verifiziert Schimmelrisiko bei hoher Feuchte, Qualitätsverlust bei Übertrocknung und deterministisches Curing-Ende.

## `GAME-16` · `P1` · `READY_FOR_QM` — `Diagnosis` Symptom-Priorisierung & Konflikt-Tests
- **Status:** `READY_FOR_QM`
- **Code-SHA:** `7a79c08d3e35f4050ef7f5b06047e2eae491fac3`
- **CI-Nachweis:** DEV · Build Pipeline #721 (`53228661326`) · SUCCESS
- **Ziel-Dateien:** `test/core/sim/diagnosis/diagnosis_priority_test.dart` (neu; lesend `lib/core/sim/diagnosis/diagnosis.dart`)
- Prüft kombinierte Stresszustände (Hitze + Trockenheit + Nährstoffmangel) auf stabile, reproduzierbare Befundreihenfolge.

## `DEV-30` · `P2` · `READY_FOR_QM` — `CourseUnlockService` Mehrstufen- & Seminar-Tests
- **Status:** `READY_FOR_QM`
- **CI-Nachweis:** DEV · Build Pipeline #729 (`53242663999`) · SUCCESS
- **Code-SHA:** `5930f2d5f461f58aeb8c9c41992474b0e6ff8c45`
- **Ziel-Dateien:** `test/core/courses/course_unlock_edge_cases_test.dart` (neu; lesend `lib/core/courses/course_unlock_service.dart`)
- Prüft Vorbedingungen über mehrere Stufen, parallele Freischaltpfade und Ablehnung bei nicht bestandener Prüfung.

## `GAME-17` · `P2` · `READY_FOR_QM` — `SeedGermination` Grenztemperatur- & Fehlerfall-Tests
- **Status:** `READY_FOR_QM`
- **Code-SHA:** `4915a87e9bf98cf8a59326524d3625f1e9d6b4c7`
- **CI-Nachweis:** DEV · Build Pipeline #726 (`53238624137`) · SUCCESS
- **Ziel-Dateien:** `test/core/sim/genetics/seed_germination_edge_cases_test.dart` (neu; lesend `lib/core/sim/genetics/seed_germination.dart`, `lib/core/sim/genetics/strain_def.dart`)
- Deterministische Tests für Temperaturgrenzen, ungültige Werte und Reproduzierbarkeit über Seed.
- **BLOCKED:** Alte Samen/geringe Vitalität sind nicht testbar, da `SeedGermination.attempt` und `StrainDef` weder Samenalter noch Vitalität modellieren; dafür ist eine separate fachliche Modellentscheidung erforderlich.

## `DEV-05` · `P0` · `REVIEW` — `flutter_scene`-Android-GPU-Abnahme
- Wartet auf Nutzer-Sichtprüfung am Android-Gerät; `EnableFlutterGPU=true`, `flutter_scene: 0.25.1` und `hero_cannabis_v1.glb` sind grün. Sichtbare 3D-Prüfung im APK läuft über `WORLD-20`.

## `DEV-09` · `P1` · `BLOCKED` — Release-Signing & `.aab`-Workflow
- Wartet auf Upload-Keystore-Secrets vom Nutzer. Danach `android/app/build.gradle.kts` + Release-Workflow (Upload-Key aus CI-Secrets, R8, `versionCode`, 16-KB-Page-Size).
