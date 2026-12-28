# Lane `WORLD` — Szenen, Layout & Animationen

> Im Chat nur kurz; Details hier. `WORLD-06/07/08` (3D) entfallen für 1.0 (Plan P-1).

## `WORLD-05` · `P0` · `READY_FOR_QM` — S01 Verkehrsmaßstab
- `street_vehicles=0.62`, `sidewalk_pedestrians=0.58`; laut Commit `5a83cf68` in beiden Viewports geprüft. QM bestätigt anhand der Artefakte.

## `WORLD-01` · `P0` · `IN_PROGRESS` — S02 Seedshop
- Walker-Bereich über dem Offers-Sheet, Viewport-Regression (`170a563c`). **Offen:** 16:9/20:9-Screenshots + `[ci:android=03_s02_seedshop]` sichten.

## `WORLD-04` · `P1` · `IN_PROGRESS` — S04 Zelt-Ansicht
- HUD, Tagebuchhöhe (22 %, 112–200 px) und Zelt-Fallback korrigiert. **Offen:** `[ci:screenshots=s04_grow_room]` `[ci:viewport=phone_20_9]` und `[ci:android=05_s04_grow_room]` sichten.

## `WORLD-09` · `P1` · `OPEN` — Wachstumssprites im Zelt
- Abhängig von `ASSETS-07`.
- **Scope:** `lib/game/tent_interior_stage.dart`, `test/game/**`. Phase und Zustand (durstig, gestresst, reif) auf Sprites abbilden, 1–3 Slots, fester Bodenanker, leichtes Wippen per Flame.

## `WORLD-03` · `P1` · `OPEN` — `S10` Entsorgung anbinden
- Layout, Freigabe-Flag, Verknüpfung mit dem Entsorgungs-Ablauf aus `GAME-09`.

## `WORLD-10` · `P2` · `OPEN` — Interaktions-Durchgang aller 1.0-Szenen
- Hotspots ≥ 48 dp, keine Sackgassen, Zurück-Geste, 16:9 und 20:9.
