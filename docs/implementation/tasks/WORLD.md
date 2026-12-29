# Lane `WORLD` — Szenen, Assets, 3D-Pflanzen & Charakter

> Vereint `WORLD` + `ASSETS` + `CHAR`. **Scope:** `lib/game/**`, `lib/ui/game/**`, `tool/assets/**`, `tools/**`, `game_assets/scenes/**`, `game_assets/runtime/scenes/**`, `game_assets/runtime/characters/**`, `test_screenshots/**`.
> **Hinweis:** `pre-commit.ci - push: error during ci config` ignorieren (keine `.pre-commit-config.yaml`) — maßgeblich ist nur `DEV · Build Pipeline`.

## `ASSETS-08` · `P0` · `OPEN` — Generische Szenen-Pipeline & Renderer für S01–S10 (kein manuelles Nachfummeln!)
- **`tool/assets/import_scene_documents.py` + `scene_action.py`:** (1) Drive-`<SCENE>_manifest.json` (Schema 2.0 inkl. `visible_dimensions_px` & `interior_camera_zoom_factor`) als kanonische Datei übernehmen; (2) `cell:`-Referenzen auf `mode: trans`-Assets automatisch als Fehler/Konvertierung nach `asset:` abfangen; (3) Warnung bei überlappenden `l2_dynamic`-Slots.
- **Gemeinsamer Renderer (`lib/game/growshop_scene_stage.dart`, `seedshop_scene_stage.dart`, `scene_layout_config.dart`):** (1) `_resolveVisibleSpriteBox` als gemeinsamen Helfer für alle Szenen **und** Moving Tracks nutzen; (2) generische Z-Sortierung (`slot.y` vs. `playerY`, damit die Tür hinter dem Charakter liegt); (3) Proximity-Trigger für automatische Türen/Sensoren (Tür öffnet nur, wenn Charakter im Sensorbereich steht, kein Dauer-Loop).
- Abnahme: Python- + Flutter-Tests grün + `[ci:screenshots=s01_growshop,s02_seedshop]`. *(Hinweis: Widget-Key bleibt fest `s01-l2-wall_order_terminal` — nicht auf `s01-l3-ordering-terminal` zurückändern.)*

## `WORLD-11` · `P0` · `OPEN` — Ausklappbares Dev-QA-Menü („Scene Inspector Drawer“) für alle Szenen
- Nur im Debug-/Dev-Modus (`kDebugMode`) ein schmaler Reiter am Bildschirmrand, der in **jeder** Szene ein kompaktes Kontroll-Panel ausklappt:
  1. **Varianten-Stepper (`< | >`) + Auto-Karussell:** alle nicht-permanenten/varianten-basierten Assets, Clips, Wetter, Tageszeit, Tür/Sensor und NPC-Modi durchklicken.
  2. **Box-/Anker-Overlay (Toggle):** grüne Zielbox, roter `bottom_center`-Ankerpunkt, `slot_id` + `(x, y, scale)` direkt über jedem Sprite.
  3. **Live-Finetuning + JSON-Kopieren:** gewählten Slot per `±1 / ±5 px` & Scale testen und die geänderte Layout-JSON-Zeile in die Zwischenablage kopieren.
- Abnahme: Widget-Tests + `[ci:screenshots=s01_growshop]`.

## `ASSETS-05` · `P0` · `OPEN` — 3 Hero-Pflanzen-GLBs für `WORLD-06` bereitstellen
- Nach `ASSETS-08`/`WORLD-11`: die geprüften CC0-Kandidaten aus `CHAR-07` (`hemp_bs` 1,3 MB geriggt, `sativa_plant_mods` 2,4 MB, `sativa_plant_fixed` 3,9 MB, `tools/plant_factory/`) inkl. Lizenzdaten sauber unter `game_assets/runtime/` + Manifest/`pubspec.yaml` einbinden.

## `WORLD-06` · `P0` · `OPEN` — 3D-Pflanzen per `flutter_scene` direkt im echten Growzelt
- Nach `ASSETS-05` (`EnableFlutterGPU=true` & `flutter_scene: ^0.25.0` sind bereits aktiv): in `lib/game/tent_interior_stage.dart` & `lib/ui/game/grow_room_screen.dart` die 3 GLB-Kandidaten auf den `floorPots`-Slots (1–3 Pflanzen) inkl. Headless-Test-Fallback für `flutter test` einbinden; bestehendes 2D-Zelt bleibt erhalten (`[ci:screenshots=s04_grow_room,s04_grow_room_open]`, `[ci:android=05_s04_grow_room]`).

## `WORLD-01` · `P1` · `OPEN` — S02 Seedshop (Re-Import nach `ASSETS-08`)
- Nach `ASSETS-08` neue S02-Assets aus Drive importieren und 16:9/20:9-Screenshots prüfen (`[ci:screenshots=s02_seedshop]`, `[ci:android=03_s02_seedshop]`).

## `WORLD-04` · `P1` · `OPEN` — S04 Zelt-HUD/Tagebuch
- HUD/Tagebuchhöhe + `[ci:screenshots=s04_grow_room]` `[ci:viewport=phone_20_9]` + `[ci:android=05_s04_grow_room]` prüfen.

## `WORLD-03` · `P1` · `OPEN` — `S10` Entsorgung anbinden
- Layout, Freigabe-Flag und Entsorgungs-Flow (`GAME-09`); mit `[ci:screenshots=s10_entsorgung]`.

## `CHAR-13` · `P1` · `OPEN` — Texturierte Charakter-GLBs einbinden (`c01_textured_v1.glb` & `c01_trellis2_v1.glb`)
- Beide vorläufig übernommen unter `game_assets/runtime/characters/C01_textured/` (je 22 Bones, 21 CC0-UAL-Clips; Pipeline: `tools/character_factory/rig_image_to_3d_glb.py`): `c01_textured_v1.glb` (1,73 MB, Hunyuan3D — **EU-Lizenzsperre**, nur intern/Prototyp) und `c01_trellis2_v1.glb` (2,48 MB, **TRELLIS.2-Turbo MIT**, 16k Tris, 1,90 m).
- Einbindung nach `DEV-05` per `flutter_scene` (oder `baseColorTexture`-Support in `GlbCharacterModel`), inkl. **2D-Mimik-Overlay** am `DEF-head`-Bone und **`hand_socket`-Anker** an `DEF-hand.R`/`.L` für Props (Gießkanne, Schere, Handy).

## `CHAR-10` · `P1` · `OPEN` — Touch-Steuerung & persistenter Kleiderschrank
- Lücken bei Laufwegen und Outfit-Persistenz schließen (`[ci:screenshots=s03_wohnzimmer]`).

## `CHAR-08` · `P1` · `OPEN` — Finale Entscheidung & ggf. Feinschliff-Mesh (`TRELLIS.2` MIT)
- Vor Release EU-sauberes Modell final festlegen (`c01_trellis2_v1.glb` oder optimierter `TRELLIS.2`-Lauf durch `rig_image_to_3d_glb.py`) und `c01_textured_v1.glb` (Hunyuan3D) nur mit Nutzer-`JA` entfernen (`docs/implementation/char/CHAR-08-model-evaluation.md`).

## `ASSETS-06` · `P1` · `OPEN` — Grafik-Lückenliste
- `docs/implementation/assets/ASSET_GAPS.md`: fehlende Grafiken getrennt nach 1.0 vs. v1.1+.

## `WORLD-10` · `P2` · `OPEN` — Hotspot-/Viewport-Durchgang aller 1.0-Szenen
- Hotspots ≥ 48 dp, keine Sackgassen, `[ci:viewport=all]`.

## `CHAR-12` · `P0` · `BLOCKED` — 2D-Figuren aus NPC-Bogen (ohne fremdes Markenlogo)
- Wartet auf Nutzer-`JA` (Optik).

## `CHAR-11` · `P2` · `BLOCKED` — 2D-C01-Altlasten entfernen
- Erst nach Referenzsuche + Nutzer-`JA`.
