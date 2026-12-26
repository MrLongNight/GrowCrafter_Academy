# Lane `DEV` — CI, Visual-QA & Repo-Hygiene

> **Chat-Ausgabe:** Im Chat nur kurz (Task-ID, Commit-Hash, 1–2 Zeilen Ergebnis). Alle Details/Probleme hier in die Datei schreiben.

## `CI-01` · `P0` · `REWORK` — 6 rote CI-Widget-Tests tatsächlich beheben
- **Commit:** `3bc71070` (`--concurrency=1` hat die Fehler nicht gelöst; Run `51912466123` rot).
- **QM-Befund (exakt reproduziert):**
  1. `test/game/world_scene_stages_test.dart:165` (`S10 stays locked while indexed artwork awaits approval`): `await AssetRegistry.loadFromBundle();` läuft direkt im `testWidgets` ohne `tester.runAsync(...)` → 10-Minuten-Timeout (`FakeAsync`) auf CI.
  2. `test/ui/shop/dmi_shops_screen_test.dart` (3 Tests), `test/app/my_app_navigation_test.dart` (`dmi-shop-inventory-tab`) und `test/ui/a11y_audit_test.dart`: finden ihre Stage-/Tab-Keys (`s01-l3-ordering-terminal`, `s02-seedshop-stage`, `dmi-shop-inventory-tab`) nicht — schon ab `619742d4` (`51903918220`) reproduzierbar (auch lokal in 34 s). Prüfen, ob `pumpAfterAssets`/`setUpAll` oder ein Fehler in `DmiGrowshopScreen`/`SeedshopScreen` den Baum blockiert.
- **Hinweis:** Ohne lokale Flutter-CLI bitte gezielt `tester.runAsync` / Lade-Wartelogik / Diff zu `dmi_shops_screen_test.dart` prüfen; CI bestätigt den Fix.

## `DEV-02` · `P1` · `IN_PROGRESS` — C01-2D-Altlasten & alte Workflows aufräumen
- **Scope:** Alte 2D-C01-Sprites, `c01_*.dart`, `.github/workflows/assets-approve-character.yml`, `assets-c01-two-pass-candidates.yml`, `assets-normalize-c01-masters-webp.yml`, `lib/ui/shop/shop_screen.dart`.
- **Stand (`5e73ff27`):** Audit abgeschlossen — keines der genannten Elemente ist vollständig unreferenziert (`home_screen.dart` aktiv genutzt; alle C01-Workflows & `c01_*.dart` haben aktive Referenzen/Tests). **Wartet auf Scope-Entscheidung des Nutzers im Chat.**

## `DEV-03` · `P1` · `OPEN` — Stage-A Screenshot für geöffnetes Zelt (`s04_grow_room_open`)
- **Scope:** `test_screenshots/capture_screens_test.dart`, `test_screenshots/screenshot_harness.dart`.
- **Aufgabe:** Zusätzlichen Screen `s04_grow_room_open` (Zelt per Tap auf `tent-open` geöffnet, mit Starter-Equipment) ergänzen, damit die Equipment-Frames im Zelt visuell prüfbar sind.

## `DEV-04` · `P1` · `OPEN` — `dev-e2e-android.yml` Report-Helfer absichern
- **Scope:** `tool/ci/build_e2e_report.py`, `tool/ci/test_parse_scope.py`, ggf. neuer Unit-Test `tool/ci/test_build_e2e_report.py`.
- **Aufgabe:** Kurze Python-Unit-Tests für `build_e2e_report.py` ergänzen (leere/fehlerhafte/grüne Inputs) und sicherstellen, dass `dev-e2e-android.yml` sauber dokumentiert ist.
