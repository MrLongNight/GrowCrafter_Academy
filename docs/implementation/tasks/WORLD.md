# Lane `WORLD` — Szenen, Assets, 3D-Pflanzen & Charakter

> Vereint `WORLD` + `ASSETS` + `CHAR`. **Scope:** `lib/game/**`, `lib/ui/game/**`, `tool/assets/**`, `tools/**`, `game_assets/scenes/**`, `game_assets/runtime/scenes/**`, `game_assets/runtime/characters/**`, `test_screenshots/**`.

## `ASSETS-05` · `P0` · `OPEN` — 3 Hero-Pflanzen-GLBs für `WORLD-06` bereitstellen
- Die geprüften CC0-Kandidaten aus `CHAR-07` (`hemp_bs` 1,3 MB geriggt, `sativa_plant_mods` 2,4 MB, `sativa_plant_fixed` 3,9 MB, `tools/plant_factory/`) inkl. Lizenzdaten sauber unter `game_assets/runtime/` + Manifest/`pubspec.yaml` einbinden.

## `WORLD-06` · `P0` · `OPEN` — 3D-Pflanzen per `flutter_scene` direkt im echten Growzelt
- Nach `DEV-05` + `ASSETS-05`: in `lib/game/tent_interior_stage.dart` & `lib/ui/game/grow_room_screen.dart` die 3 GLB-Kandidaten auf den `floorPots`-Slots (1–3 Pflanzen) einbinden; bestehendes 2D-Zelt bleibt erhalten.
- Umschaltbar/vergleichbar im offenen Zelt; Bodenanker, stufenloses Wachstum, Mangelfärbung und Comic-Look testen (`[ci:screenshots=s04_grow_room,s04_grow_room_open]`, `[ci:android=05_s04_grow_room]`).

## `ASSETS-08` · `P0` · `IN_PROGRESS` — S01-Import & Renderer-Verifikation
- Workflow + S01-Padding/Schema-2.0-Größen in `70402a9d` umgesetzt; offen: S01-Screenshot aus dem laufenden Import prüfen + Padding-Tabelle in `seedshop_scene_stage.dart` entfernen.

## `WORLD-01` · `P0` · `OPEN` — S02 Seedshop
- Walker-Bereich angepasst (`170a563c`); nach S01-Abnahme Placement + 16:9/20:9-Screenshots prüfen (`[ci:screenshots=s02_seedshop]`, `[ci:android=03_s02_seedshop]`).

## `WORLD-04` · `P1` · `IN_PROGRESS` — S04 Zelt-HUD/Tagebuch
- HUD/Tagebuchhöhe korrigiert; offen: `[ci:screenshots=s04_grow_room]` `[ci:viewport=phone_20_9]` + `[ci:android=05_s04_grow_room]` sichten.

## `WORLD-03` · `P1` · `OPEN` — `S10` Entsorgung anbinden
- Layout, Freigabe-Flag und Entsorgungs-Flow (`GAME-09`); nach `DEV-07` mit `[ci:screenshots=s10_entsorgung]`.

## `CHAR-10` · `P1` · `OPEN` — Touch-Steuerung & persistenter Kleiderschrank
- Lücken bei Laufwegen und Outfit-Persistenz schließen (`[ci:screenshots=s03_wohnzimmer]`).

## `CHAR-08` · `P1` · `OPEN` — Parallele 3D-Charaktermodell-Suche
- Lizenzfreie, geriggte Kandidaten in `docs/implementation/char/CHAR-08-model-evaluation.md` (max. 3 Empfehlungen).

## `ASSETS-06` · `P1` · `OPEN` — Grafik-Lückenliste
- `docs/implementation/assets/ASSET_GAPS.md`: fehlende Grafiken getrennt nach 1.0 vs. v1.1+.

## `WORLD-10` · `P2` · `OPEN` — Hotspot-/Viewport-Durchgang aller 1.0-Szenen
- Hotspots ≥ 48 dp, keine Sackgassen, `[ci:viewport=all]`.

## `WORLD-05` · `P0` · `READY_FOR_QM` — S01 Verkehrsmaßstab (`5a83cf68`)
## `CHAR-04` · `P1` · `READY_FOR_QM` — Comic-Stil gegen Goldens
## `CHAR-05` · `P2` · `READY_FOR_QM` — Ankunftsgeste `idle_talking`
## `CHAR-07` · `P2` · `READY_FOR_QM` — Pflanzenmodell-Auswertung (`52014175442`/`52014387815`)

## `CHAR-12` · `P0` · `BLOCKED` — 2D-Figuren aus NPC-Bogen (ohne fremdes Markenlogo)
- Wartet auf Nutzer-`JA` (Optik).

## `CHAR-11` · `P2` · `BLOCKED` — 2D-C01-Altlasten entfernen
- Erst nach Referenzsuche + Nutzer-`JA`.
