# Lane `DEV` — CI, `flutter_scene`, Build & Release

## `DEV-07` · `P0` · `OPEN` — CI-Tags aus allen Commits eines Push auswerten
- `.github/workflows/dev-build-pipeline.yml`, `tool/ci/parse_scope.py` + Tests: Messages aus `BASE_SHA..HEAD` vereinigen statt `git log -1`; unbekannte IDs nur warnen; `s10_entsorgung` ergänzen.

## `DEV-05` · `P0` · `OPEN` — `flutter_scene` im Hauptspiel für Android & CI scharfstellen
- `pubspec.yaml` (`flutter_scene: ^0.25.0` / `0.25.1`), `pubspec.lock`, `android/app/src/main/AndroidManifest.xml` (`io.flutter.embedding.android.EnableFlutterGPU=true`), GLB-Import/Build-Hook + sicherer Headless-Test-Fallback für `flutter test`.
- Abnahme: APK-Build grün + `[ci:android=05_s04_grow_room]`.

## `DEV-08` · `P1` · `OPEN` — `agents.md` an schlanken Workflow & `D-073..D-075` angleichen
- Kurzer Abgleich auf `tasks/<LANE>.md` ohne `COORDINATION.md`; `dart run tool/check.dart` grün.

## `DEV-09` · `P1` · `OPEN` — Release-Signing & `.aab`-Workflow
- `android/app/build.gradle.kts` + Release-Workflow (Upload-Key aus CI-Secrets, R8, `versionCode`, 16-KB-Page-Size).

## `DEV-03` · `P1` · `IN_PROGRESS` — Screenshot `s04_grow_room_open`
- Umgesetzt (`03c99bcc`); offen: Lauf mit `[ci:screenshots=s04_grow_room_open]` prüfen.

## `DEV-04` · `P2` · `IN_PROGRESS` — E2E-Report-Helfer
- Code und Unit-Tests vorhanden; offen: grüner Lauf von `dev-e2e-android.yml`.
