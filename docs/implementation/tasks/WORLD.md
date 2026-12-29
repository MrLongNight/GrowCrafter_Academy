# Lane `WORLD` — Szenen, Layout & Animationen

> Im Chat nur kurz; Details hier. Max. 5 `OPEN`-Tasks. 3D im Zelt ist **nicht** gestrichen, sondern wartet auf `LAB-01`.

## `WORLD-05` · `P0` · `READY_FOR_QM` — S01 Verkehrsmaßstab
- **Stand:** `street_vehicles=0.62`, `sidewalk_pedestrians=0.58`; laut Commit `5a83cf68` in beiden Viewports geprüft. QM bestätigt anhand der Artefakte.

## `WORLD-01` · `P0` · `BLOCKED` — S02 Seedshop
- **Ziel:** Walker-Bereich über dem Offers-Sheet und korrektes Placement in 16:9/20:9.
- **Scope:** `lib/game/seedshop_scene_stage.dart`, `assets/scenes/S02_seedshop_layout.json`.
- **Abhängigkeiten:** **`ASSETS-08`** (Datei-Überschneidung in `seedshop_scene_stage.dart`).
- **Stand:** Walker-Bereich angepasst (`170a563c`).
- **Ursache (BLOCKED):** Wartet auf Abschluss von `ASSETS-08`, danach 16:9/20:9-Screenshots + `[ci:android=03_s02_seedshop]` sichten.

## `WORLD-04` · `P1` · `IN_PROGRESS` — S04 Zelt-Ansicht
- **Stand:** HUD, Tagebuchhöhe (22 %, 112–200 px) und Zelt-Fallback korrigiert.
- **Offen:** `[ci:screenshots=s04_grow_room]` `[ci:viewport=phone_20_9]` und `[ci:android=05_s04_grow_room]` sichten.

## `WORLD-03` · `P1` · `OPEN` — `S10` Entsorgung anbinden
- **Ziel:** `S10_entsorgung` im Spiel erreichbar und mit `GAME-09` verknüpft.
- **Scope:** `lib/game/entsorgung_scene_stage.dart`, Layout, Router/Freigabe-Flag.
- **Abhängigkeiten:** `DEV-07` (für CI-Tag `s10_entsorgung`).
- **Schritte:** Layout einbinden, Freigabe-Flag setzen, Entsorgungs-Flow anschließen.
- **Abnahme:** Tests grün; nach `DEV-07` `[ci:screenshots=s10_entsorgung]` grün.

## `WORLD-10` · `P2` · `OPEN` — Interaktions-Durchgang aller 1.0-Szenen
- **Ziel:** Hotspots ≥ 48 dp, keine Sackgassen, Zurück-Geste in 16:9 und 20:9.
- **Scope:** `test_screenshots/**`, aktive Szenen-Screens.
- **Abhängigkeiten:** `WORLD-01`, `WORLD-04`, `WORLD-03`.
- **Schritte:** Durchgang für `city_map`, `s01_growshop`, `s02_seedshop`, `s03_wohnzimmer`, `s04_grow_room`.
- **Abnahme:** `[ci:screenshots=city_map,s01_growshop,s02_seedshop,s03_wohnzimmer,s04_grow_room]` `[ci:viewport=all]`.

## `WORLD-06` · `P1` · `BLOCKED` — 3D-Zelt-Integration (Stufe 4)
- **Ursache (BLOCKED):** Wartet auf `LAB-01`-Ergebnis und Nutzer-`JA` (`NUR MIT MEINEM JA`: neue Abhängigkeit im Hauptspiel).

## `WORLD-09` · `P1` · `BLOCKED` — Wachstumssprites im Zelt
- **Ursache (BLOCKED):** Wartet auf `LAB-01` / `ASSETS-07`.
- **Scope:** `lib/game/tent_interior_stage.dart`, `test/game/**`.
- **CI-Prüfung (Commit-Tag):** `[ci:screenshots=s04_grow_room,s04_grow_room_open]` `[ci:android=05_s04_grow_room]`.
