# Lane `DEV` — CI, Visual-QA & Repo-Hygiene

> **Chat-Ausgabe:** Im Chat nur kurz (Task-ID, Commit-Hash, 1–2 Zeilen Ergebnis). Alle Details/Probleme hier in die Datei schreiben.

## `DEV-02` · `P1` · `OPEN` — C01-2D-Altlasten & alte Workflows aufräumen
- **Scope:** Alte 2D-C01-Sprites, `c01_*.dart`, `.github/workflows/assets-approve-character.yml`, `assets-c01-two-pass-candidates.yml`, `assets-normalize-c01-masters-webp.yml`, ungenutzte Legacy-Screens (`home_screen`/`shop_screen`).
- **Aufgabe:** Alles noch Referenzierte behalten; vollständig ungenutzte C01-2D-Dateien/Workflows entfernen. Keine `.trigger`-Dateien anfassen.

## `DEV-03` · `P1` · `OPEN` — Stage-A Screenshot für geöffnetes Zelt (`s04_grow_room_open`)
- **Scope:** `test_screenshots/capture_screens_test.dart`, `test_screenshots/screenshot_harness.dart`.
- **Aufgabe:** Zusätzlichen Screen `s04_grow_room_open` (Zelt per Tap auf `tent-open` geöffnet, mit Starter-Equipment) ergänzen, damit die Equipment-Frames im Zelt visuell prüfbar sind.

## `DEV-04` · `P1` · `OPEN` — `dev-e2e-android.yml` Report-Helfer absichern
- **Scope:** `tool/ci/build_e2e_report.py`, `tool/ci/test_parse_scope.py`, ggf. neuer Unit-Test `tool/ci/test_build_e2e_report.py`.
- **Aufgabe:** Kurze Python-Unit-Tests für `build_e2e_report.py` ergänzen (leere/fehlerhafte/grüne Inputs) und sicherstellen, dass `dev-e2e-android.yml` sauber dokumentiert ist.
