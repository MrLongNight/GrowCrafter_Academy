# Lane `WORLD` — Szenen, Layout & Animationen

> **Chat-Ausgabe:** Im Chat nur kurz (Task-ID, Commit-Hash, 1–2 Zeilen Ergebnis). Alle Details/Probleme hier in die Datei schreiben.

## `WORLD-01` · `P0` · `READY_FOR_QM` — S02 Seedshop visuell feinschleifen
- **Voraussetzung erfüllt:** `DEV-01` ist `DONE (QM)` (echtes `s02_seedshop.png` liegt als Golden unter `test_screenshots/goldens/reference_16_9/` vor).
- **Scope:** `lib/game/seedshop_scene_stage.dart`, `lib/ui/shop/seedshop_screen.dart`, `game_assets/scenes/S02_seedshop/S02_seedshop_layout.json`, `test/game/**`, `test/ui/shop/**`.
- **Aufgabe:** Proportionen, Tür-Occlusion, Walker-Polygon und Überlappung des Offers-Sheets mit den Hotspots prüfen und korrigieren.
- **Umsetzung:** Walker-Laufbereich und Spawn-/Hotspot-Ziel auf den sichtbaren Bodenstreifen oberhalb des initialen Offers-Sheets begrenzt. Widget-Test prüft, dass die Walker-Figur beim initialen Sheet-Zustand vollständig oberhalb der Sheet-Kante bleibt.

## `WORLD-04` · `P1` · `OPEN` — S04 Grow-Room / Zelt-Ansicht visuell prüfen
- **Scope:** `lib/game/tent_interior_stage.dart`, `lib/ui/game/grow_room_screen.dart`, `test/game/tent_interior_stage_test.dart`.
- **Aufgabe:** Anhand von `s04_grow_room.png` (und später `s04_grow_room_open`) die Zelt-Platzierung, HUD-Abstände und Fallback-Karten auf 16:9 & 20:9 prüfen und sichtbare Ausreißer korrigieren.
