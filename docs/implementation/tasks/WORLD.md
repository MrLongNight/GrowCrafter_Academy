# Lane `WORLD` — Szenen, Layout & 3D-Pflanzen im Growzelt

## `WORLD-05` · `P0` · `READY_FOR_QM` — S01 Verkehrsmaßstab
- `street_vehicles=0.62`, `sidewalk_pedestrians=0.58` (`5a83cf68`).

## `WORLD-06` · `P0` · `OPEN` — 3D-Pflanzen per `flutter_scene` direkt im echten Growzelt
- Nach `DEV-05` + `ASSETS-05`: in `lib/game/tent_interior_stage.dart` & `lib/ui/game/grow_room_screen.dart` die 3 GLB-Kandidaten auf den `floorPots`-Slots (1–3 Pflanzen) einbinden; bestehendes 2D-Zelt bleibt erhalten.
- Umschaltbar/vergleichbar im offenen Zelt; Bodenanker, stufenloses Wachstum, Zustands-/Mangelfärbung und Comic-Look testen.
- Prüfen mit `[ci:screenshots=s04_grow_room,s04_grow_room_open]` und `[ci:android=05_s04_grow_room]`.

## `WORLD-01` · `P0` · `BLOCKED` — S02 Seedshop
- Walker-Bereich angepasst (`170a563c`); wartet auf `ASSETS-08` (`seedshop_scene_stage.dart`). Danach `[ci:screenshots=s02_seedshop]` + `[ci:android=03_s02_seedshop]`.

## `WORLD-04` · `P1` · `IN_PROGRESS` — S04 Zelt-HUD/Tagebuch
- HUD/Tagebuchhöhe korrigiert; offen: `[ci:screenshots=s04_grow_room]` `[ci:viewport=phone_20_9]` + `[ci:android=05_s04_grow_room]` sichten.

## `WORLD-03` · `P1` · `OPEN` — `S10` Entsorgung anbinden
- Layout, Freigabe-Flag und Entsorgungs-Flow (`GAME-09`); nach `DEV-07` mit `[ci:screenshots=s10_entsorgung]`.

## `WORLD-10` · `P2` · `OPEN` — Hotspot-/Viewport-Durchgang aller 1.0-Szenen
- Hotspots ≥ 48 dp, keine Sackgassen, `[ci:viewport=all]`.
