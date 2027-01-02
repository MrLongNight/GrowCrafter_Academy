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

## `DEV-27` · `P2` · `READY_FOR_QM` — `LogRedactor` & `FileAppLogger` Datenschutz-/PII-Tests
- **Status:** `READY_FOR_QM`
- **Code-SHA:** `bd6b6c05edc17a311f4a169e1727b9a00482e556`
- **CI-Nachweis:** `DEV · Build Pipeline` #739 (`53293709080`, `SUCCESS`) auf exakt diesem SHA.
- **Ziel-Dateien:** `test/data/logging/log_redactor_privacy_test.dart` (neu; lesend `lib/data/logging/log_redactor.dart`, `lib/data/logging/file_app_logger.dart`)
- Prüft, dass Tokens, Secrets, Dateipfade mit Nutzernamen und E-Mail-Adressen zuverlässig maskiert werden, ohne Fehlerkontext zu zerstören.
- Nachweis: `flutter test test/data/logging/log_redactor_privacy_test.dart` grün.

## `DEV-28` · `P1` · `READY_FOR_QM` — `ExamPoolLoader` & `ExamEngine` Randfall-Tests
- **Code-SHA:** `1073591f436a31f3a74be5caf2fd5d3bc485fcff`
- **CI-Nachweis:** `DEV · Build Pipeline` #737 (`53276665785`, `SUCCESS`) auf exakt diesem SHA; QA/Format/Analyze/Unit- und Widget-Tests sowie Android-Release-APK-Build erfolgreich.
- **Ziel-Dateien:** `test/core/courses/exam_pool_edge_cases_test.dart` (neu; lesend `lib/data/content/exam_pool_loader.dart`, `lib/core/courses/exam_engine.dart`)
- Deterministische Tests für fehlendes Asset, ungültiges JSON, zu wenig Fragen, doppelte IDs und reproduzierbare Ziehung per `SeededRng`.

## `DEV-05` · `P0` · `REVIEW` — `flutter_scene`-Android-GPU-Abnahme
- Wartet auf Nutzer-Sichtprüfung am Android-Gerät; `EnableFlutterGPU=true`, `flutter_scene: 0.25.1` und `hero_cannabis_v1.glb` sind grün. Sichtbare 3D-Prüfung im APK läuft über `WORLD-20`.

## `DEV-09` · `P1` · `BLOCKED` — Release-Signing & `.aab`-Workflow
- Wartet auf Upload-Keystore-Secrets vom Nutzer. Danach `android/app/build.gradle.kts` + Release-Workflow (Upload-Key aus CI-Secrets, R8, `versionCode`, 16-KB-Page-Size).
