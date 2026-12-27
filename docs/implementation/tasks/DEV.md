# Lane `DEV` — CI, Visual-QA & Repo-Hygiene

> **Chat-Ausgabe:** Im Chat nur kurz (Task-ID, Commit-Hash, 1–2 Zeilen Ergebnis). Alle Details/Probleme hier in die Datei schreiben.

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

