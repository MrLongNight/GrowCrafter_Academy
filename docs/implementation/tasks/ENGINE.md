# Lane `ENGINE` — CI, `flutter_scene`, Simulation & Release

> **Scope:** `.github/workflows/**`, `tool/ci/**`, `android/**`, `pubspec.yaml`, `lib/core/**`, `test/**` (ohne `test/game/**`, `test/ui/game/**`). **Regeln/Kurzprompt:** [`TASKS.md`](../TASKS.md). Ein Task/Lauf; `REWORK` > `IN_PROGRESS`-Check > höchster `OPEN` (P0→P2). `pre-commit.ci` ignorieren; maßgeblich ist nur `DEV · Build Pipeline`.

## `DEV-22` · `P1` · `READY_FOR_QM` — PyYAML für den Scope-Job reproduzierbar pinnen
- **Ziel-Dateien (neu angelegt):** `tool/ci/requirements.txt` · **Ziel-Datei:** `.github/workflows/dev-build-pipeline.yml`
- `PyYAML==6.0.2` in `tool/ci/requirements.txt`; im Scope-Job vor `Run scope parser unit tests` `actions/setup-python@v7` (Python `3.12`) und `python3 -m pip install --disable-pip-version-check -r tool/ci/requirements.txt` ergänzt. Permissions bleiben unverändert.
- **Code-SHA:** `e9f503243c2b178e8a795a0ad0deda4eac709906` (Dependency-Datei: `079d65450970841aa0f59e1183d9f0780bc28df1`).
- Nachweis: `python3 -m unittest discover -s tool/ci -p 'test_check_workflows.py' -v` grün; Scope-Job grün.
- **DEV · Build Pipeline:** SUCCESS, Run `#676` / ID `53191345668` auf `b091e033aace5a5210f6cfb18db4db7c251334e3`; DEV-22-Code-SHA ist nachweislich Vorfahr dieses geprüften Commits.

## `DEV-21` · `P2` · `BLOCKED` — Eingefrorenes v9-Save-Fixture und Migrationstest
- **Ziel-Dateien:** `test/fixtures/save/v9.json`, `test/core/state/save_migrator_v9_fixture_test.dart`
- v9-Fixture und Regressionstest sind committed; der CI-Nachweis bleibt offen.
- **Code-SHA:** `ccc0899f1bea1e250b7213f9b1a883dc5c708dd3`.
- **BLOCKED:** DEV · Build Pipeline #664 bricht vor dem Testschritt im globalen Analyzer an `unused_element`-Warnungen in `lib/ui/game/grow_room_screen.dart` ab; diese Datei liegt außerhalb der ENGINE-Zielpfade und wird nicht ohne eigenen Task verändert.

## `DEV-05` · `P0` · `REVIEW` *(wartet auf Nutzer-Sichtprüfung am Android-Gerät)* — `flutter_scene`-Android-GPU-Abnahme
- `EnableFlutterGPU=true`, `flutter_scene: 0.25.1`, `hero_cannabis_v1.glb`, `PlantVisualParams` und `Plant3DTentOverlay` sind grün in `52599987400` & `52851352989`. Kein weiterer Code-Task nötig; sichtbare 3D-Prüfung im APK läuft über `WORLD-20`.

## `DEV-09` · `P1` · `BLOCKED` *(wartet auf Upload-Keystore-Secrets vom Nutzer)* — Release-Signing & `.aab`-Workflow
- `android/app/build.gradle.kts` + Release-Workflow (Upload-Key aus CI-Secrets, R8, `versionCode`, 16-KB-Page-Size) — erst umsetzen, sobald Upload-Keystore & Secret-Namen bereitstehen.
