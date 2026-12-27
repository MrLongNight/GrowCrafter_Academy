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

## `DEV-05` · `P1` · `IN_PROGRESS` — `flutter_scene` experimentell auf Android/CI vorbereiten und technische Eignung prüfen
- **Ziel / wichtige Abgrenzung:** `flutter_scene` ist noch **nicht** als gemeinsame 3D-Engine freigegeben. Diese Aufgabe dient ausschließlich dazu, die technische Funktionsfähigkeit, Stabilität und Kompatibilität in der realen App zu testen. Keine bestehende 2D-Szene wird ersetzt oder entfernt.
- **Scope:** `pubspec.yaml`, `pubspec.lock`, `android/app/src/main/AndroidManifest.xml`, Android-CI sowie ein klar isolierter 3D-Test-/Pilotbereich.
- **Dependency:** `flutter_scene: ^0.25.0` ergänzt. Der Resolver muss Version 0.25.1 wählen: 0.25.0 verlangt Flutter 3.50, 0.25.1 unterstützt Flutter 3.47.6+ und passt damit zur bestehenden Toolchain.
- **Android:** `io.flutter.embedding.android.EnableFlutterGPU=true` als `<meta-data>` unter `<application>` ergänzt; Impeller bleibt der native Renderer.
- **Gameplay:** Keine pauschale Migration und keine Entfernung bestehender 2D-Assets oder 2D-Renderpfade.
- **Lockfile:** Auf `flutter_scene` 0.25.1 aufgelöst; die neuen Laufzeit-/Build-Hook-Abhängigkeiten sind im Lockfile ergänzt. Flutter-Mindestversion im Lockfile auf 3.47.6 angehoben.
- **CI-Fix (Run #243):** `flutter pub get` bestätigte `scene3d 0.25.0` als zusätzliche Abhängigkeit und entfernte die nicht mehr benötigten Einträge `cli_util`, `glob` und `native_toolchain_c`. Die zuvor manuell übernommene Lockfile-Fassung hatte diese Resolver-Differenzen und doppelte Leerzeilen; Lockfile wird exakt an den Resolver-Befund angepasst. QA-/Android-Build-Verifikation läuft danach erneut.
- **Abnahmekriterien für technische Freigabe:** erfolgreicher Android-Debug-/Release-Build; reproduzierbares Laden und Anzeigen von GLB/GLTF in einem realen Lauf der App; korrekte Kamera-, Transform-, Material-, Textur-, Alpha- und Lichtdarstellung; Lifecycle (Route-Wechsel, Pause/Resume, Dispose); keine Crashes, GPU-/Speicherlecks oder dauerhaft steigenden Ressourcen; dokumentierte Geräte-/OS-/GPU-Grenzen; messbare Framerate und Ladezeiten auf repräsentativen Android-Geräten.
- **Visuelle Pflichtprüfung:** Screenshots/Video müssen aus dem tatsächlich laufenden Spiel stammen, nicht aus Blender oder einem isolierten Modellviewer. Teste mindestens 16:9 und 20:9. Sichtprüfung der Artefakte ist Teil der Abnahme.
- **Freigabe-Gate:** Erst wenn alle technischen Tests und die In-Game-Visual-QA bestanden und vom Nutzer freigegeben sind, darf `flutter_scene` als gemeinsame 3D-Rendering-Schicht für Charaktere, Pflanzen und weitere 3D-Szenen geplant bzw. ausgerollt werden. Bei Problemen bleibt es ein Pilot; der bestehende 2D-Spielbetrieb bleibt erhalten.
- **CI-Prüfung (Commit-Tag):** Android-Build sowie passende Screenshot-/Android-E2E-Tags für den isolierten Test-Pilot ausführen und Artefakte tatsächlich prüfen. Nicht allein aufgrund grüner Unit-Tests freigeben.

## `DEV-06` · `P1` · `OPEN` — In-Game-Testmatrix und Freigabebericht für `flutter_scene` erstellen
- **Abhängig von:** `DEV-05`.
- **Scope:** `docs/testing/**`, `test_screenshots/**`, Android-E2E-/Screenshot-Workflows und bei Bedarf isolierte Test-Fixtures.
- **Aufgabe:** Eine reproduzierbare Testmatrix für reale Android-Läufe ergänzen: GLB-Laden, mehrere Modelle, Texturen/Alpha, Beleuchtung, Kamera/Skalierung, Animation, Szenenwechsel, Pause/Resume, Speicherfreigabe, Fehler-/Fallback-Verhalten und längere Laufzeit. 16:9- und 20:9-Viewports abdecken.
- **Wichtig:** Bestehende 2D-Szenenassets und Hintergründe bleiben aktiv. Der Pilot wird als 3D-Layer über bzw. innerhalb einer unveränderten 2D-Szene getestet, nicht als Ersatz der Szene.
- **Abnahme:** Bericht enthält Gerät/Android-Version/GPU, Build- und Run-IDs, reproduzierbare Ergebnisse, bekannte Einschränkungen, Screenshots aus dem laufenden Spiel und eine klare Empfehlung (freigeben / nacharbeiten / verwerfen). Keine automatische Freigabe allein durch CI.
- **Freigabe-Gate:** DEV-06 muss durch Nutzer-Sichtprüfung freigegeben sein, bevor WORLD-07/08 oder CHAR-09 eine produktive gemeinsame Renderer-Migration beginnen.

