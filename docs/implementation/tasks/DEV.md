# Lane `DEV` — CI, Visual-QA & Repo-Hygiene

> **Chat-Ausgabe:** Im Chat nur kurz (Task-ID, Commit-Hash, 1–2 Zeilen Ergebnis). Alle Details/Probleme hier in die Datei schreiben.

## `DEV-02` · `P1` · `OPEN` — C01-2D-Altlasten: Entkopplungs- & Entfernungsplan liefern (nichts löschen!)
- **Scope:** Alte 2D-C01-Sprites, `lib/game/c01_*.dart`, `.github/workflows/assets-approve-character.yml`, `assets-c01-two-pass-candidates.yml`, `assets-normalize-c01-masters-webp.yml`, `lib/ui/shop/shop_screen.dart` *(Dokumentation/Analyse — **keine Dateien löschen**, keine `.trigger`-Dateien anfassen)*.
- **Stand (`5e73ff27`):** Erst-Audit bestätigt: alle genannten Dateien haben noch aktive Referenzen/Tests.
- **Aufgabe (Vorarbeit für spätere Entfernung durch Antigravity):**
  1. Konkrete Referenzen tabellarisch **direkt hier in `DEV.md`** auflisten: `Datei/Gruppe | Aktive Caller (Code, Tests, pubspec.yaml, Docs, Workflows) | Nötige Vorarbeit zum Entkoppeln`.
  2. Sichere Entfernungsreihenfolge in 2–3 kleinen Schritten notieren.
  3. Kurz abschließen und `READY_FOR_QM` setzen — **kein Löschen in diesem Task**.

## `DEV-03` · `P1` · `OPEN` — Stage-A Screenshot für geöffnetes Zelt (`s04_grow_room_open`)
- **Scope:** `test_screenshots/capture_screens_test.dart`, `test_screenshots/screenshot_harness.dart`.
- **Aufgabe:** Zusätzlichen Screen `s04_grow_room_open` (Zelt per Tap auf `tent-open` geöffnet, mit Starter-Equipment) ergänzen, damit die Equipment-Frames im Zelt visuell prüfbar sind.
- **CI-Prüfung (Commit-Tag):** Commit-Message um `[ci:screenshots=s04_grow_room,s04_grow_room_open]` ergänzen; Ergebnis-Artifact vor Abschluss prüfen.

## `DEV-04` · `P1` · `OPEN` — `dev-e2e-android.yml` Report-Helfer absichern
- **Scope:** `tool/ci/build_e2e_report.py`, `tool/ci/test_parse_scope.py`, ggf. neuer Unit-Test `tool/ci/test_build_e2e_report.py`.
- **Aufgabe:** Kurze Python-Unit-Tests für `build_e2e_report.py` ergänzen (leere/fehlerhafte/grüne Inputs) und sicherstellen, dass `dev-e2e-android.yml` sauber dokumentiert ist.
