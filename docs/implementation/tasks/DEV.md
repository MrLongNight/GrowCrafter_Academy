# Lane `DEV` — CI, Build, Release & `LAB-01`

> Im Chat nur kurz; Details hier. Max. 5 `OPEN`-Tasks. Kein lokales Flutter nötig (CI prüft).

## `DEV-07` · `P0` · `OPEN` — Commit-Tags aller Commits eines Push auswerten
- **Ziel:** CI-Tags aus allen Commits eines Push (`BASE_SHA..HEAD`) vereinigen statt nur `git log -1`.
- **Scope:** `.github/workflows/dev-build-pipeline.yml`, `tool/ci/parse_scope.py` + Tests.
- **Abhängigkeiten:** keine.
- **Schritte:** Messages aus `BASE_SHA..HEAD` sammeln, gleiche Tag-Keys vereinigen, unbekannte IDs nur warnen, `s10_entsorgung` in Capture-Test und `KNOWN_SCREENS` ergänzen.
- **Abnahme:** Unit-Test mit 3 Commits grün; ein realer Multi-Commit-Push erzeugt das Artifact.

## `DEV-10` · `P0` · `OPEN` — `flutter_scene` aus dem Hauptspiel entfernen (isoliert nach `LAB-01`)
- **Ziel:** Hauptspiel bleibt leicht und ohne `flutter_scene`-Risiko; 3D-Test läuft separat in `LAB-01`.
- **Scope:** `pubspec.yaml`, `pubspec.lock`, `android/app/src/main/AndroidManifest.xml` (falls `EnableFlutterGPU` vorhanden).
- **Abhängigkeiten:** keine (kann parallel zu `LAB-01` laufen).
- **Schritte:** `flutter_scene` aus `pubspec.yaml` entfernen, etwaigen Pilot-Code prüfen, Lockfile anpassen (falls CI-fähig, sonst im Workflow dokumentieren).
- **Abnahme:** CI-QA und APK-Build grün; APK-Größe vorher/nachher notiert.

## `DEV-08` · `P0` · `OPEN` — Doku-Widersprüche auf `D-073..D-075` angleichen
- **Ziel:** `agents.md` und `ANFORDERUNGEN.md` entsprechen dem neuen Stufenplan (nichts gestrichen) und der `COORDINATION.md`-Regel.
- **Scope:** `agents.md`, `docs/product/ANFORDERUNGEN.md`, `docs/legal/COMPLIANCE.md` (nur Abgleich).
- **Abhängigkeiten:** keine.
- **Schritte:** Task-Quelle = Lane-Dateien (`tasks/<LANE>.md`), `COORDINATION.md` als Gedächtnis, `D-073..D-075` referenzieren; Widersprüche mit `COMPLIANCE.md` nicht still überschreiben.
- **Abnahme:** `dart run tool/check.dart` grün; keine Widersprüche zu `D-073..D-075`.

## `LAB-01` · `P1` · `OPEN` — Separate Labor-App `tools/scene_lab/` für `flutter_scene`
- **Ziel:** `flutter_scene` + 3D-Pflanzenmodelle + geriggter Charakter isoliert vom Hauptspiel testen.
- **Scope:** `tools/scene_lab/**`, neuer manueller Workflow `.github/workflows/scene-lab.yml`.
- **Abhängigkeiten:** keine (Hauptspiel bleibt ohne `flutter_scene`, `ASSETS-07` wartet auf Ergebnis).
- **Schritte:** Eigenes Flutter-Projekt `tools/scene_lab/` anlegen; beide Pflanzenmodelle, Comic-Look, stufenloses Wachstum, Mangelfarbe je Blattebene, 3 Pflanzen gleichzeitig, FPS, Speicher, APK-Größe und geriggten Charakter testen; Vergleichs-Screenshots/Messwerte ausgeben.
- **Abnahme:** Eigener CI-Build baut `scene_lab`-APK; Messbericht (FPS, Speicher, APK-Größe) + Screenshots liegen als Artifact vor.

## `DEV-09` · `P1` · `OPEN` — Release-Signing und `.aab`
- **Ziel:** Signiertes Release-Bundle für internen Play-Test-Track.
- **Scope:** `android/app/build.gradle.kts`, neuer Release-Workflow.
- **Abhängigkeiten:** `DEV-07`.
- **Schritte:** Upload-Key ausschließlich aus CI-Secrets, kein Debug-Signing im Release, R8, automatischer `versionCode`, 16-KB-Page-Size prüfen.
- **Abnahme:** Signiertes `.aab` als Artifact; lokal/CI keine Secrets im Repo.

## `DEV-03` · `P1` · `IN_PROGRESS` — Screenshot `s04_grow_room_open`
- **Stand:** Umgesetzt (`03c99bcc`), Capture öffnet über `tent-open`.
- **Offen:** Lauf mit `[ci:screenshots=s04_grow_room_open]` prüfen, dann `READY_FOR_QM`.

## `DEV-04` · `P2` · `IN_PROGRESS` — E2E-Report-Helfer
- **Stand:** Code und Unit-Tests vorhanden.
- **Offen:** Grüner Lauf von `dev-e2e-android.yml`.

<!-- Backlog (erst nach Abschluss einer OPEN-Task aktivieren):
- DEV-11 (P1): App-Größe, Performance, Stabilität (nach LAB-01/DEV-10)
- DEV-12 (P1): Store- & Rechtspaket docs/release/** (M-E)
- DEV-13 (P2): Golden-Diff als Blocker (fail_on_diff: true)
- DEV-14 (P2): Workflow-Hygiene & SEC-06
-->
