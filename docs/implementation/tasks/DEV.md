# Lane `DEV` — CI, Visual-QA & Repo-Hygiene

> **Chat-Ausgabe:** Im Chat nur kurz (Task-ID, Commit-Hash, 1–2 Zeilen Ergebnis). Alle Details/Probleme hier in die Datei schreiben.

## `DEV-02` · `P1` · `READY_FOR_QM` — C01-2D-Altlasten: Entkopplungs- & Entfernungsplan liefern (nichts löschen!)
- **Scope:** Alte 2D-C01-Sprites, `lib/game/c01_*.dart`, `.github/workflows/assets-approve-character.yml`, `assets-c01-two-pass-candidates.yml`, `assets-normalize-c01-masters-webp.yml`, `lib/ui/shop/shop_screen.dart` (Dokumentation/Analyse — **keine Dateien löschen**, keine `.trigger`-Dateien anfassen).
- **Ergebnis:** Referenz-Audit abgeschlossen. In diesem Task wurden keine Produktionsdateien, Assets oder Workflows verändert/gelöscht.

| Datei / Gruppe | Aktive Caller / Referenzen | Nötige Vorarbeit zum Entkoppeln |
| --- | --- | --- |
| `lib/game/c01_animation.dart` | `lib/game/c01_character_sprite.dart`; `test/game/c01_animation_test.dart` | Animationen und Action-API auf den Zielrenderer migrieren; Tests auf Zielrenderer umstellen. |
| `lib/game/c01_character_sprite.dart` | `lib/ui/onboarding/character_selection_screen.dart`, `lib/ui/onboarding/c01_rig_editor_panel.dart`; `test/game/c01_animation_test.dart`, `test/ui/onboarding/character_selection_screen_test.dart` | Character-Selection-Preview und Rig-Editor auf freigegebenen Ersatzrenderer umstellen; Animation-/Preview-Tests migrieren. |
| `lib/game/c01_character_rig_v3_widget.dart` | `lib/game/c01_character_sprite.dart`; `test/game/c01_character_rig_v3_test.dart` | V3-Rig-Assembly aus dem Sprite-Wrapper lösen oder vollständig auf Zielrenderer migrieren; Rig-Tests übertragen. |
| `lib/game/c01_rig_geometry.dart` | `lib/game/c01_character_rig_v3_widget.dart`, `lib/ui/onboarding/c01_rig_editor_panel.dart`; `test/game/c01_rig_geometry_test.dart`, `test/game/c01_character_rig_v3_test.dart` | Editor- und Renderer-Geometrie-API ersetzen; Solver-/Pivot-Regressionstests migrieren. |
| C01-2D-Quellmasters, QA-/OK-Frames, Manifeste und Metadaten unter `game_assets/sprites/characters/C01_character-male/` | C01-Manifest und `assets_meta.json`; `tool/assets/convert_c01_masters_to_webp.py`, `tool/assets/process_game_assets.py`, `tool/assets/measure_c01_alpha_bounds.py`, `tool/assets/build_c01_reference_grid.py`; Runtime-Manifest und Character-Preview | Erst nach Renderer-Migration und Ersatz-Asset-Abnahme die Asset-IDs/Manifest-Einträge ablösen; anschließend Referenzen in Tooling und QA prüfen. |
| C01-Importpaket `game_assets/C01_character-male_import_package/` | `pubspec.yaml` bindet Rig-JSON und Sprite-Unterordner ein; `test/game/c01_character_rig_v3_test.dart`, `test/ui/debug/c01_rig_editor_screen_test.dart`, `test/ui/onboarding/character_selection_screen_test.dart` lesen Paketdateien | Paket erst nach Migration der Rig-Konfiguration und aller dateibasierten Tests aus `pubspec.yaml` entfernen. |
| `.github/workflows/assets-approve-character.yml` | Push-Trigger auf `game_assets/approval_requests/characters/*.json`; ruft `tool/assets/promote_character_assets.py` auf und aktualisiert freigegebene Character-Assets/Runtime-Manifest; dokumentiert in `game_assets/README.md` | Approval-Request-Erzeugung und Promotion-Verantwortung auf den neuen Asset-Release-Prozess übertragen; danach Trigger und Dokumentation gemeinsam entfernen. |
| `.github/workflows/assets-c01-two-pass-candidates.yml` | Push-Trigger auf `tool/assets/requests/C01_TWO_PASS_CANDIDATES.request` sowie manueller `workflow_dispatch`; nutzt C01-WebP-Masters, Two-Pass-Keying, Diagnose-/Vergleichs- und Kalibrierungsskripte | Falls C01-2D entfällt, Candidate-QA und Kalibrierungsnachweise archivieren oder durch den neuen Charakter-Asset-QA-Prozess ersetzen; erst dann Workflow und Request entkoppeln. |
| `.github/workflows/assets-normalize-c01-masters-webp.yml` | Push-Trigger auf `tool/assets/requests/C01_WEBP_CONVERSION.request`; ruft `tool/assets/convert_c01_masters_to_webp.py` und `tool/assets/test_convert_c01_masters_to_webp.py` auf | WebP-Master-Konvertierung in den kanonischen Importprozess überführen; Request-Trigger und dedizierten Workflow erst nach erfolgreichem Ersatzlauf entfernen. |
| `lib/ui/shop/shop_screen.dart` | Direkter Widget-Caller in `test/ui/shop/shop_screen_test.dart`; weitere Referenzen in `test/ui/a11y_audit_test.dart`, `test/ui/shop/dmi_shops_screen_test.dart`, `integration_test/app_e2e_test.dart`, `test_journeys/app_journey_smoke_test.dart`, `test_screenshots/capture_screens_test.dart` sowie Architektur-/Implementierungs-/Audio-Dokumentation. Kein Import in `lib/app/my_app.dart`; damit derzeit kein App-Einstiegspunkt. | Legacy-Shop-Tests und Screenshot-/Journey-Prüfungen auf Grow-/Seedshop-Flows umstellen; Dokumentationsverweise aktualisieren. Erst nach grünen Ersatztests die Klasse und Datei entfernen. |

- **Querschnitt:** `pubspec.yaml` bündelt weiterhin `game_assets/runtime/sprites/characters/C01_character-male/`, `game_assets/runtime/characters/C01_character-male/` sowie Rig-JSON und Sprite-Unterordner des C01-Importpakets. Diese Bundle-Einträge sind vor jeder Asset-Entfernung zu migrieren.
- **Sichere Entfernungsreihenfolge:**
  1. Zielrenderer/Character-Preview und Shop-Ersatzpfade produktiv integrieren; Tests, Onboarding, Rig-Editor, Screenshots und Journeys vollständig auf die Ersatzpfade migrieren.
  2. Ersatz-Assets inklusive Runtime-Manifest freigeben; C01-Import-/Approval-/Candidate-/Normalizer-Prozess auf den neuen Pipelinepfad umstellen und die zugehörigen Request-Trigger sowie `pubspec.yaml`-Einträge aktualisieren.
  3. Erst nach Referenzsuche und grünen CI-/Visual-QA-Läufen alte C01-2D-Dateien, ungenutzte Pipeline-Workflows/-Skripte und `shop_screen.dart` samt Legacy-Dokumentation entfernen.
- **Sicherheitsbefund:** Keine der untersuchten Gruppen ist aktuell gefahrlos als unreferenziert löschbar. Insbesondere sind C01-2D-Renderer, Test-/Editorpfade, Asset-Tooling und die Shop-Legacytests weiterhin direkt referenziert.

## `DEV-03` · `P1` · `IN_PROGRESS` — Stage-A Screenshot für geöffnetes Zelt (`s04_grow_room_open`)
- **Scope:** `test_screenshots/capture_screens_test.dart`, `test_screenshots/screenshot_harness.dart`.
- **Umsetzung:** Zusätzlichen Screen `s04_grow_room_open` ergänzt. Der Capture-Test öffnet das Zelt über `tent-open`, wartet auf die abgeschlossene 550-ms-Annäherungsanimation und prüft das sichtbare Pflanzen-Zonen-Target vor dem Screenshot.
- **Starter-Equipment:** Repräsentativer State verwendet jetzt die kanonischen Produkt-IDs aus `starter_setup.json` und `growshop_equipment_mapping.json` (Zelt, LED, Abluftset, Messgerät, Timer, Sicherheit und Topf/Erde) als `sourceProductId`, damit die Equipment-Frames tatsächlich aufgelöst werden.
- **CI-Prüfung (Commit-Tag):** Der Scope-Parser kennt jetzt auch `s04_grow_room_open`; der Capture-Lauf wird mit `[ci:screenshots=s04_grow_room_open]` gestartet. Ergebnis-Artifact prüfen. Erst nach erfolgreichem Screenshot-Lauf auf `READY_FOR_QM` setzen.

## `DEV-04` · `P1` · `IN_PROGRESS` — `dev-e2e-android.yml` Report-Helfer absichern
- **Scope:** `tool/ci/build_e2e_report.py`, neuer Unit-Test `tool/ci/test_build_e2e_report.py` und `.github/workflows/dev-e2e-android.yml`.
- **Umsetzung:** Unit-Tests für leere Eingaben, fehlerhafte JSON-Marker/nicht-objektförmige JSON-Werte sowie einen grünen Szenario-Report mit Screenshot-Erkennung ergänzt. Der Report-Helfer ignoriert ungültige Marker und behandelt einen ungültigen `E2E_EXIT_CODE` sicher als Fehlercode 1, damit das Diagnose-Artifact trotzdem geschrieben wird.
- **Workflow-Dokumentation:** Am Report-Schritt festgehalten, dass Diagnosedaten auch nach fehlgeschlagenen E2E-Läufen erzeugt werden und der abschließende Schritt den Runner-Exit-Code durchsetzt.
- **CI-Test:** `dev-e2e-android.yml` führt `python3 -m unittest discover -s tool/ci -p 'test_build_e2e_report.py' -v` jetzt vor der Android-Ausführung aus. Der dedizierte Workflow-Lauf steht noch aus; bis zum grünen Lauf bleibt der Task `IN_PROGRESS`.

## `DEV-05` · `P1` · `IN_PROGRESS` — `flutter_scene` im Android-/CI-Setup vorbereiten
- **Scope:** `pubspec.yaml`, `pubspec.lock`, `android/app/src/main/AndroidManifest.xml`, Android-CI.
- **Dependency:** `flutter_scene: ^0.25.0` ergänzt. Der Resolver muss Version 0.25.1 wählen: 0.25.0 verlangt Flutter 3.50, 0.25.1 unterstützt Flutter 3.47.6+ und passt damit zur bestehenden Toolchain.
- **Android:** `io.flutter.embedding.android.EnableFlutterGPU=true` als `<meta-data>` unter `<application>` ergänzt; Impeller bleibt der native Renderer.
- **Gameplay:** Keine Dateien unter `lib/ui/**` oder `lib/game/**` verändert.
- **Lockfile:** Auf `flutter_scene` 0.25.1 aufgelöst; die neuen Laufzeit-/Build-Hook-Abhängigkeiten sind im Lockfile ergänzt. Flutter-Mindestversion im Lockfile auf 3.47.6 angehoben.
- **CI-Fix (Run #243):** `flutter pub get` bestätigte `scene3d 0.25.0` als zusätzliche Abhängigkeit und entfernte die nicht mehr benötigten Einträge `cli_util`, `glob` und `native_toolchain_c`. Die zuvor manuell übernommene Lockfile-Fassung hatte diese Resolver-Differenzen und doppelte Leerzeilen; Lockfile wird exakt an den Resolver-Befund angepasst. QA-/Android-Build-Verifikation läuft danach erneut.
- **Verifikation:** Android-APK-Build und `[ci:screenshots=s04_grow_room]` nach Commit prüfen; bis zur Prüfung bleibt der Task `IN_PROGRESS`.

