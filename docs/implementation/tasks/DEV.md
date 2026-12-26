# Lane `DEV` — CI, Visual-QA & Repo-Hygiene

> **Chat-Ausgabe:** Im Chat nur kurz (Task-ID, Commit-Hash, 1–2 Zeilen Ergebnis). Alle Details/Probleme hier in die Datei schreiben.

## `CI-01` · `P0` · `IN_PROGRESS` — 6 rote CI-Widget-Tests tatsächlich beheben
- **Bisheriger Befund:** Run `51912466123` bestätigte sechs Fehler. `--concurrency=1` änderte daran nichts.
- **Root cause:** Seit `WORLD-03` lädt `AssetRegistry.loadFromBundle()` zusätzlich `game_assets/scenes/S10_entsorgung/S10_processed_index.json`. Die betroffenen Widgettests wärmten nur `runtime/manifest.json` vor; der neue Index blieb im `FakeAsync`-Asset-Ladevorgang ungecached. Dadurch wurde die asynchrone Registry-Ladung nicht rechtzeitig abgeschlossen und die Shop-/HUD-Widgets blieben im Ladezustand.
- **Fix in Arbeit:** Den S10-Index in `setUpAll` von `dmi_shops_screen_test.dart`, `my_app_navigation_test.dart` und `a11y_audit_test.dart` vorladen. Der direkte Registry-Aufruf in `world_scene_stages_test.dart` läuft über `tester.runAsync`.
- **CI-Nachweis:** Der Fix ist erst nach einem grünen Lauf der vollständigen QA-Tests bestätigt.

## `DEV-02` · `P1` · `OPEN` — C01-2D-Altlasten: Entkopplungs- & Entfernungsplan liefern (nichts löschen!)
- **Scope:** Alte 2D-C01-Sprites, `lib/game/c01_*.dart`, `.github/workflows/assets-approve-character.yml`, `assets-c01-two-pass-candidates.yml`, `assets-normalize-c01-masters-webp.yml`, `lib/ui/shop/shop_screen.dart` *(Dokumentation/Analyse — **keine Dateien löschen**, keine `.trigger`-Dateien anfassen)*.
- **Stand (`5e73ff27`):** Erst-Audit bestätigt: alle genannten Dateien haben noch aktive Referenzen/Tests.
- **Aufgabe (Vorarbeit für spätere Entfernung durch Antigravity):**
  1. Konkrete Referenzen tabellarisch **direkt hier in `DEV.md`** auflisten: `Datei/Gruppe | Aktive Caller (Code, Tests, pubspec.yaml, Docs, Workflows) | Nötige Vorarbeit zum Entkoppeln (z. B. Umleitung auf 3D-Charakter / DMI-Shop / Test-Bereinigung)`.
  2. Sichere Entfernungsreihenfolge in 2–3 kleinen Schritten notieren (was zuerst entkoppelt werden muss, bevor Sprites/Workflows fallen).
  3. Kurz abschließen und `READY_FOR_QM` setzen — **kein Löschen in diesem Task**.

## `DEV-03` · `P1` · `OPEN` — Stage-A Screenshot für geöffnetes Zelt (`s04_grow_room_open`)
- **Scope:** `test_screenshots/capture_screens_test.dart`, `test_screenshots/screenshot_harness.dart`.
- **Aufgabe:** Zusätzlichen Screen `s04_grow_room_open` (Zelt per Tap auf `tent-open` geöffnet, mit Starter-Equipment) ergänzen, damit die Equipment-Frames im Zelt visuell prüfbar sind.
- **CI-Prüfung (Commit-Tag):** Commit-Message um `[ci:screenshots=s04_grow_room,s04_grow_room_open]` ergänzen; Ergebnis-Artifact vor Abschluss prüfen.

## `DEV-04` · `P1` · `OPEN` — `dev-e2e-android.yml` Report-Helfer absichern
- **Scope:** `tool/ci/build_e2e_report.py`, `tool/ci/test_parse_scope.py`, ggf. neuer Unit-Test `tool/ci/test_build_e2e_report.py`.
- **Aufgabe:** Kurze Python-Unit-Tests für `build_e2e_report.py` ergänzen (leere/fehlerhafte/grüne Inputs) und sicherstellen, dass `dev-e2e-android.yml` sauber dokumentiert ist.
