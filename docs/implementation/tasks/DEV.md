# Lane `DEV` — CI, Visual-QA & Repo-Hygiene

> **Chat-Ausgabe:** Im Chat nur kurz (Task-ID, Commit-Hash, 1–2 Zeilen Ergebnis). Alle Details/Probleme hier in die Datei schreiben.

## `DEV-02` · `P1` · `IN_PROGRESS` — C01-2D-Altlasten & alte Workflows aufräumen
- **Scope:** Alte 2D-C01-Sprites, `c01_*.dart`, `.github/workflows/assets-approve-character.yml`, `assets-c01-two-pass-candidates.yml`, `assets-normalize-c01-masters-webp.yml`, ungenutzte Legacy-Screens (`home_screen`/`shop_screen`).
- **Aufgabe:** Alles noch Referenzierte behalten; vollständig ungenutzte C01-2D-Dateien/Workflows entfernen. Keine `.trigger`-Dateien anfassen.
- **Audit 2026-12-26:** Keine der konkret genannten Dateien/Komponenten ist nachweislich vollständig unreferenziert. Deshalb wurden keine Dateien gelöscht.
  - `assets-approve-character.yml` ist in `game_assets/README.md` als Freigabepipeline dokumentiert und verarbeitet Charakterfreigaben.
  - `assets-c01-two-pass-candidates.yml` wird über die Request-Datei und manuell gestartet; es erzeugt isolierte QA-Kandidaten aus den C01-Mastern.
  - `assets-normalize-c01-masters-webp.yml` wird über die WebP-Request-Datei gestartet und prüft/konvertiert sieben Master-Sheets.
  - Alle vier `lib/game/c01_*.dart`-Dateien haben produktive Querverweise untereinander bzw. aus Charakterauswahl und Rig-Editor; zusätzlich bestehen dedizierte Tests.
  - C01-Quell- und Runtime-Sprites sind über `pubspec.yaml`, Runtime-Manifest und Asset-Werkzeuge eingebunden. Die PNG-Importpaket-Sprites werden vom v3-Rig-Renderer geladen.
  - `lib/ui/home/home_screen.dart` wird von `academy_shell_screen.dart` und Tests verwendet.
  - `lib/ui/shop/shop_screen.dart` ist nicht als aktueller App-Einstieg verdrahtet, wird aber durch `test/ui/shop/shop_screen_test.dart` geprüft und in der Datenmodell-Dokumentation referenziert. Daher nicht vollständig ungenutzt.
- **Blocker:** Der aktuelle Scope benennt aktive Pipelines, Runtime-Assets und getestete Legacy-Komponenten. Vor einer Löschung muss der Scope auf konkrete, tatsächlich verwaiste Dateien eingegrenzt werden.

## `DEV-03` · `P1` · `OPEN` — Stage-A Screenshot für geöffnetes Zelt (`s04_grow_room_open`)
- **Scope:** `test_screenshots/capture_screens_test.dart`, `test_screenshots/screenshot_harness.dart`.
- **Aufgabe:** Zusätzlichen Screen `s04_grow_room_open` (Zelt per Tap auf `tent-open` geöffnet, mit Starter-Equipment) ergänzen, damit die Equipment-Frames im Zelt visuell prüfbar sind.

## `DEV-04` · `P1` · `OPEN` — `dev-e2e-android.yml` Report-Helfer absichern
- **Scope:** `tool/ci/build_e2e_report.py`, `tool/ci/test_parse_scope.py`, ggf. neuer Unit-Test `tool/ci/test_build_e2e_report.py`.
- **Aufgabe:** Kurze Python-Unit-Tests für `build_e2e_report.py` ergänzen (leere/fehlerhafte/grüne Inputs) und sicherstellen, dass `dev-e2e-android.yml` sauber dokumentiert ist.
