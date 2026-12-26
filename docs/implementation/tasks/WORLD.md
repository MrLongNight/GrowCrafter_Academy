# Lane `WORLD` — Szenen, Layout & Animationen

## `WORLD-02` · `P1` · `READY_FOR_QM` — S08 Park Sprite-Scale & Test-Fix
- **Commits:** `3075ee72`, `fc4474ec` *(CI auf HEAD `47f7e4c2` läuft noch)*
- **Scope:** `lib/game/world_scene_stages.dart`, `test/game/world_scene_layer_composition_test.dart`.

## `WORLD-01` · `P0` · `OPEN` — S02 Seedshop nach `DEV-01` visuell feinschleifen
- **Voraussetzung:** Erst starten, wenn `DEV-01` `DONE (QM)` ist (echte `s02_seedshop.png` in CI/Goldens vorhanden — liegt als Golden in `47f7e4c2` vor).
- **Scope:** `lib/game/seedshop_scene_stage.dart`, `lib/ui/shop/seedshop_screen.dart`, `game_assets/scenes/S02_seedshop/S02_seedshop_layout.json`, `test/game/**`, `test/ui/shop/**`.
- **Aufgabe:** Proportionen, Tür-Occlusion, Walker-Polygon und Überlappung des Offers-Sheets mit den Hotspots prüfen und korrigieren.

## `WORLD-03` · `P1` · `READY_FOR_QM` — `S10_entsorgung` (133 importierte WebPs) an Runtime anbinden
- **Scope:** `game_assets/scenes/S10_entsorgung/**` (read-only), `lib/game/scene_manager.dart`, `pubspec.yaml`, `test/game/**`.
- **Aufgabe:** 133 WebPs und `S10_processed_index.json` in `AssetRegistry` / `WorldStageScreen` einbinden. Assets bleiben `qa_pending_review`; die Szene bleibt gemäß Unlock-Regel gesperrt bis Entsorgungsbedarf.
