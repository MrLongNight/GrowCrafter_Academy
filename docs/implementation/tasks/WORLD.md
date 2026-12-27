# Lane `WORLD` — Szenen, Layout & Animationen

> **Chat-Ausgabe:** Im Chat nur kurz (Task-ID, Commit-Hash, 1–2 Zeilen Ergebnis). Alle Details/Probleme hier in die Datei schreiben.

## `WORLD-01` · `P0` · `IN_PROGRESS` — S02 Seedshop visuell feinschleifen
- **Voraussetzung erfüllt:** `DEV-01` ist `DONE (QM)` (echtes `s02_seedshop.png` liegt als Golden unter `test_screenshots/goldens/reference_16_9/` vor).
- **Scope:** `lib/game/seedshop_scene_stage.dart`, `lib/ui/shop/seedshop_screen.dart`, `game_assets/scenes/S02_seedshop/S02_seedshop_layout.json`, `test/game/**`, `test/ui/shop/**`.
- **Aufgabe:** Proportionen, Tür-Occlusion, Walker-Polygon und Überlappung des Offers-Sheets mit den Hotspots prüfen und korrigieren.
- **Umsetzung:** Walker-Laufbereich und Spawn-/Hotspot-Ziel auf den sichtbaren Bodenstreifen oberhalb des initialen Offers-Sheets begrenzt. Widget-Test prüft, dass die Walker-Figur beim initialen Sheet-Zustand vollständig oberhalb der Sheet-Kante bleibt.
- **QM-Prüfung:** Szene, Tür-/Tisch-Occlusion, Walker-Laufpolygon und initiale Offers-Sheet-Kante werden mit frischen 16:9- und 20:9-Screenshots sowie Android-E2E geprüft. Freigabe erst nach Sichtprüfung der Artefakte.
- **CI-Prüfung (Commit-Tag):** `[ci:screenshots=s02_seedshop]` `[ci:viewport=all]` `[ci:android=03_s02_seedshop]`.

## `WORLD-05` · `P0` · `REWORK` — S01 Growshop: vorhandene Assets anhand Screenshot korrigieren
- **Scope:** `lib/game/growshop_scene_stage.dart`, `lib/ui/shop/dmi_growshop_screen.dart`, `game_assets/scenes/S01_growshop/S01_growshop_layout.json`, `test/game/**`, `test/ui/shop/**`.
- **Ablauf:** Zuerst aktuellen S01-Screenshot aufnehmen und visuell prüfen. Danach die konkret sichtbaren Fehlplatzierungen, Größen- und Occlusion-Fehler beheben; nicht pauschal neue Assets suchen oder ersetzen. Anschließend erneut Screenshot aufnehmen und prüfen. Erst danach S02, S03, S05, S06 und S08 einzeln in derselben Reihenfolge bearbeiten.
- **Screenshot-Befund:** In 16:9 und 20:9 sind die Außenverkehr-Sprites im Fenster unverhältnismäßig groß für die Gebäudeperspektive; Fahrrad/Passanten dominieren die Fensteröffnungen.
- **Korrektur:** `street_vehicles.scale` von `0.78` auf `0.62` und `sidewalk_pedestrians.scale` von `0.74` auf `0.58` reduziert. Regressionstest sichert beide Layoutwerte.
- **Status:** REWORK; Korrektur committed (`street_vehicles=0.62`, `sidewalk_pedestrians=0.58`). Der ursprüngliche Trigger-Commit `fdc9f76` hat keinen Push-Workflow ausgelöst. Die Screenshot-Verifikation wird mit einem erneuten Push-Trigger angefordert; Status bleibt bis zur Prüfung beider Viewport-Artefakte REWORK.
- **CI-Prüfung (Commit-Tag):** `[ci:screenshots=s01_growshop]` `[ci:viewport=all]`.

## `WORLD-04` · `P1` · `IN_PROGRESS` — S04 Grow-Room / Zelt-Ansicht visuell prüfen
- **Scope:** `lib/game/tent_interior_stage.dart`, `lib/ui/game/grow_room_screen.dart`, `test/game/tent_interior_stage_test.dart`.
- **Aufgabe:** Anhand von `s04_grow_room.png` (und später `s04_grow_room_open`) die Zelt-Platzierung, HUD-Abstände und Fallback-Karten auf 16:9 & 20:9 prüfen und sichtbare Ausreißer korrigieren.
- **Screenshot-Befund (16:9 & 20:9):** Die geschlossene Zeltfläche war nahezu vollständig flachgrau; im 20:9-Viewport kollidierte die rechte HUD-Gruppe optisch mit der Pflanzenanzahl. Das Tagebuch beanspruchte pauschal 28 % der Bildschirmhöhe und verdeckte dadurch unnötig viel Szenenfläche.
- **Korrektur:** HUD-Titel ist jetzt flexibel mit Ellipsis, Aktionsbuttons nutzen kompakte Dichte und die Pflanzenanzahl bleibt begrenzt in einer eigenen flexiblen Spalte. Tagebuchhöhe ist responsiv auf 22 % (112–200 px) begrenzt. Der prozedurale Zelt-Fallback erhielt dunklere Innenwände, sichtbare Stoff-/Bodenflächen, Kanten und Reißverschlussdetails statt einer leeren grauen Fläche.
- **Regression:** Viewport-Test für die neue Tagebuchhöhe angepasst. CI-Screenshot- und Android-Aufnahmen laufen; finale visuelle Freigabe erst nach Prüfung der neuen Artefakte.
- **CI-Prüfung (Commit-Tag):** Commit-Message um `[ci:screenshots=s04_grow_room]` `[ci:viewport=phone_20_9]` und `[ci:android=05_s04_grow_room]` ergänzen; Ergebnis-Artifact vor Abschluss prüfen.

## `WORLD-06` · `P1` · `OPEN` — Cannabis-3D-Modelle als In-Game-Pilot im Growzelt integrieren
- **Ziel:** Die vorhandenen Cannabis-3D-Modellkandidaten müssen im tatsächlich laufenden Spiel sichtbar werden, damit der Nutzer Optik und Eignung beurteilen kann. Das ist zunächst ein **Pilot/Test**, keine endgültige Auswahl und keine Freigabe von `flutter_scene` als Engine.
- **Abhängigkeit:** `DEV-05` muss den isolierten Android-Testpfad bereitstellen. Die technische Prüfung darf parallel zur Pflanzenintegration laufen; die gemeinsame Engine-Freigabe erfolgt erst nach DEV-06 und Nutzer-Sichtprüfung.
- **Scope:** `lib/game/tent_interior_stage.dart`, `lib/ui/game/grow_room_screen.dart`, `test/game/tent_interior_stage_test.dart`, Pflanzen-GLB-Import-/Asset-Pipeline.
- **Umsetzung:** Alle drei vorhandenen Kandidaten (`hemp_bs`, `sativa_plant_mods`, `sativa_plant_fixed`) als vergleichbare Testvarianten integrieren. Wenn nicht gleichzeitig performant darstellbar, einzeln über einen reproduzierbaren Dev-/Test-Schalter umschaltbar machen. Keine Vorabauswahl nur aufgrund der bisherigen technischen Empfehlung.
- **Szenenkomposition:** Bestehende 2D-Growzelt-/Szenenassets bleiben vollständig erhalten. 3D-Pflanzen werden als räumlich korrekt positionierte Layer/Objekte in die bestehende 2D-Szene komponiert. Keine Ersetzung des 2D-Hintergrunds durch eine 3D-Raumszene.
- **In-Game-Sichtprüfung:** Tatsächliche App auf Android starten und alle Kandidaten in der Growzeltansicht prüfen. 16:9 und 20:9; geschlossene/geöffnete Zeltansicht, Maßstab, Bodenanker, Perspektive, Blattdetails, Transparenz/Alpha, Materialfarben, Licht/Schatten, Animation/Wind, Überlagerung mit 2D-Assets und Performance dokumentieren. Screenshots/Video aus dem laufenden Spiel beilegen.
- **Ergebnis:** Für jeden Kandidaten Nutzer-Sichtbefund und Liste erforderlicher Anpassungen festhalten (Geometrie, Texturen, Alpha, Rig/Animation, Beleuchtung, Skalierung oder Export). Status erst nach echter Sichtprüfung auf `READY_FOR_QM` setzen. Modellwahl bleibt beim Nutzer.

## `WORLD-07` · `P2` · `BLOCKED` — Gemeinsame 3D-Rendering-Schicht auf weitere Weltobjekte/Szenen ausweiten
- **Freigabe-Gate:** Erst nach technischer und visueller Nutzerfreigabe von `flutter_scene` über `DEV-05`/`DEV-06`.
- **Ziel:** Gemeinsame 3D-Render-Infrastruktur für weitere geeignete 3D-Objekte und ausgewählte Szenenbestandteile nutzen (z. B. Pflanzen, Ausstattung, Interaktionsobjekte, Raumdetails).
- **Leitplanke:** 2D-Szenen-Hintergründe, 2D-Props und vorhandene 2D-Artworks bleiben Standard und werden nicht pauschal ersetzt. Nur dort 3D ergänzen, wo es visuell und technisch einen belegbaren Mehrwert bringt.
- **Aufgabe:** Nach Freigabe Architektur, wiederverwendbare Viewports/Scene-Hosts, Kamera-/Transform-Konventionen, Asset-Lifecycle und Zusammenspiel mit Flame dokumentieren und schrittweise umsetzen.

## `WORLD-08` · `P2` · `BLOCKED` — Weitere Szenen kontrolliert an die freigegebene 3D-Schicht anbinden
- **Freigabe-Gate:** Erst nach `DEV-05`/`DEV-06` und separater Planung pro Szene.
- **Aufgabe:** Nur geeignete 3D-Elemente ergänzen; bestehende 2D-Hintergründe und Szenenassets erhalten. Jede Szene einzeln im tatsächlichen Spiel prüfen, statt eine globale Migration auszuführen.
- **Abnahme:** 16:9/20:9, Layering/Occlusion, Interaktionen, Performance und Fallback bei nicht verfügbarer 3D-Unterstützung mit realen In-Game-Aufnahmen verifizieren.

