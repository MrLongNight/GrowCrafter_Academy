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
- **Status:** REWORK; Korrektur committed (`street_vehicles=0.62`, `sidewalk_pedestrians=0.58`). Screenshot-Neuaufnahme und Sichtprüfung in 16:9 sowie 20:9 sind mit diesem Commit angefordert; erst nach Artefaktprüfung auf DONE setzen.
- **CI-Prüfung (Commit-Tag):** `[ci:screenshots=s01_growshop]` `[ci:viewport=all]`.

## `WORLD-04` · `P1` · `IN_PROGRESS` — S04 Grow-Room / Zelt-Ansicht visuell prüfen
- **Scope:** `lib/game/tent_interior_stage.dart`, `lib/ui/game/grow_room_screen.dart`, `test/game/tent_interior_stage_test.dart`.
- **Aufgabe:** Anhand von `s04_grow_room.png` (und später `s04_grow_room_open`) die Zelt-Platzierung, HUD-Abstände und Fallback-Karten auf 16:9 & 20:9 prüfen und sichtbare Ausreißer korrigieren.
- **Screenshot-Befund (16:9 & 20:9):** Die geschlossene Zeltfläche war nahezu vollständig flachgrau; im 20:9-Viewport kollidierte die rechte HUD-Gruppe optisch mit der Pflanzenanzahl. Das Tagebuch beanspruchte pauschal 28 % der Bildschirmhöhe und verdeckte dadurch unnötig viel Szenenfläche.
- **Korrektur:** HUD-Titel ist jetzt flexibel mit Ellipsis, Aktionsbuttons nutzen kompakte Dichte und die Pflanzenanzahl bleibt begrenzt in einer eigenen flexiblen Spalte. Tagebuchhöhe ist responsiv auf 22 % (112–200 px) begrenzt. Der prozedurale Zelt-Fallback erhielt dunklere Innenwände, sichtbare Stoff-/Bodenflächen, Kanten und Reißverschlussdetails statt einer leeren grauen Fläche.
- **Regression:** Viewport-Test für die neue Tagebuchhöhe angepasst. CI-Screenshot- und Android-Aufnahmen laufen; finale visuelle Freigabe erst nach Prüfung der neuen Artefakte.
- **CI-Prüfung (Commit-Tag):** Commit-Message um `[ci:screenshots=s04_grow_room]` `[ci:viewport=phone_20_9]` und `[ci:android=05_s04_grow_room]` ergänzen; Ergebnis-Artifact vor Abschluss prüfen.

## `WORLD-06` · `P2` · `OPEN` — `flutter_scene` direkt im Growzelt (S04 / S03) einbinden
- **Abhängig von:** `DEV-05` (`flutter_scene` Android-/CI-Setup grün) und `CHAR-06` / `CHAR-07` (bestes CC0-Pflanzen-GLB in 1024-px-Qualität ausgewählt).
- **Scope:** `lib/game/tent_interior_stage.dart`, `lib/ui/game/grow_room_screen.dart`, `test/game/tent_interior_stage_test.dart`.
- **Aufgabe:** Kein extra Test-Screen — das ausgewählte Pflanzen-GLB direkt als transparentes `flutter_scene`-Overlay in der Growzelt-Szene über dem 2D-Hintergrund einbinden (inkl. passender Beleuchtung/Skalierung).
- **CI-Prüfung (Commit-Tag):** Commit-Message um `[ci:screenshots=s04_grow_room]` und `[ci:android=05_s04_grow_room]` ergänzen; Ergebnis-Artifact vor Abschluss prüfen.

