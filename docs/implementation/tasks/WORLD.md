# Lane `WORLD` — Szenen, Assets, 3D-Pflanzen & Charakter

> Vereint `WORLD` + `ASSETS` + `CHAR`. **Scope:** `lib/game/**`, `lib/ui/game/**`, `tool/assets/**`, `tools/**`, `assets/shaders/**`, `game_assets/scenes/**`, `game_assets/runtime/scenes/**`, `game_assets/runtime/characters/**`, `game_assets/runtime/plants/**`, `.github/workflows/assets-build-hero-plant.yml`, `pubspec.yaml`, `test_screenshots/**`. **Lese-Quelle:** `docs/architecture/PLANT_3D_TIMELAPSE_SPEC.md` (explizit freigegeben).
> **Hinweis:** `pre-commit.ci - push: error during ci config` ignorieren (keine `.pre-commit-config.yaml`) — maßgeblich ist nur `DEV · Build Pipeline`.

## `ASSETS-08` · `P0` · `OPEN` — Generische Szenen-Pipeline & Renderer für S01–S10 (kein manuelles Nachfummeln!)
- **`tool/assets/import_scene_documents.py` + `scene_action.py`:** (1) Drive-`<SCENE>_manifest.json` (Schema 2.0 inkl. `visible_dimensions_px` & `interior_camera_zoom_factor`) als kanonische Datei übernehmen; (2) `cell:`-Referenzen auf `mode: trans`-Assets automatisch als Fehler/Konvertierung nach `asset:` abfangen; (3) Warnung bei überlappenden `l2_dynamic`-Slots.
- **Gemeinsamer Renderer (`lib/game/growshop_scene_stage.dart`, `seedshop_scene_stage.dart`, `scene_layout_config.dart`):** (1) `_resolveVisibleSpriteBox` als gemeinsamen Helfer für alle Szenen **und** Moving Tracks nutzen; (2) generische Z-Sortierung (`slot.y` vs. `playerY`, damit die Tür hinter dem Charakter liegt); (3) Proximity-Trigger für automatische Türen/Sensoren (Tür öffnet nur, wenn Charakter im Sensorbereich steht, kein Dauer-Loop).
- Abnahme: Python- + Flutter-Tests grün + `[ci:screenshots=s01_growshop,s02_seedshop]`. *(Hinweis: Widget-Key bleibt fest `s01-l2-wall_order_terminal` — nicht auf `s01-l3-ordering-terminal` zurückändern.)*
- **CI-Prüfprotokoll (2026-12-29, Status weiterhin `OPEN`):** Für den angeforderten Commit `51b3b384b65f55f64d23a73c3cd95712e2db49e5` wurden `push`-Workflow-Runs geprüft: `0` vorhanden. Der Combined Status ist `error` und weist ausschließlich den Kontext `pre-commit.ci - push` aus; dessen `target_url` (`https://results.pre-commit.ci/run/github/1486432070/1798543564.PapxEm5BRRy-ARdxLf-nSQ`) war nicht abrufbar. Laut obigem Lane-Hinweis ist dieser Konfigurationsfehler zu ignorieren und nicht als Build-Fehler zu werten.
- **Aktueller `main`-Prüfstand vor diesem Dokumentations-Commit:** HEAD `73833eef989fac3a972dd0e80f0949cbbc33202e`; dafür wurden ebenfalls `0` Push-Workflow-Runs und `0` Combined-Status-Einträge zurückgegeben. Damit ist die maßgebliche `DEV · Build Pipeline` für diesen HEAD nicht als grün nachgewiesen. Es liegt aus diesen Ergebnissen kein konkreter Code-Fehler vor; daher keine Codeänderung, kein READY_FOR_QM und kein Abnahme-Hash dokumentiert. Nach dem Dokumentations-Commit muss dessen neuer HEAD erneut gegen `DEV · Build Pipeline` geprüft werden.
- **Nachtrag zum Dokumentations-Commit `bea933dfbe0f7fa0ef8ff27ac97b92fcaac99898`:** `push`-Workflow-Runs `0`; Combined Status enthält `pre-commit.ci - push: pending` mit `target_url` `https://results.pre-commit.ci/run/github/1486432070/1798557504.yPcrKV7nRwWk1KDZP6FXog`. Der Lane-Hinweis stuft diesen Pre-Commit-Kontext als nicht maßgeblich ein; für `DEV · Build Pipeline` liegt weiterhin kein grüner Nachweis vor. Status bleibt `OPEN`; keine Codeänderung und kein READY_FOR_QM. Die Folgeprüfung ist auf denselben Automation-Datensatz umgestellt und prüft diesen SHA sowie den dann aktuellen `main`-HEAD.

## `WORLD-11` · `P0` · `OPEN` — Ausklappbares Dev-QA-Menü („Scene Inspector Drawer“) für alle Szenen
- Nur im Debug-/Dev-Modus (`kDebugMode`) ein schmaler Reiter am Bildschirmrand, der in **jeder** Szene ein kompaktes Kontroll-Panel ausklappt:
  1. **Varianten-Stepper (`< | >`) + Auto-Karussell:** alle nicht-permanenten/varianten-basierten Assets, Clips, Wetter, Tageszeit, Tür/Sensor und NPC-Modi durchklicken.
  2. **Box-/Anker-Overlay (Toggle):** grüne Zielbox, roter `bottom_center`-Ankerpunkt, `slot_id` + `(x, y, scale)` direkt über jedem Sprite.
  3. **Live-Finetuning + JSON-Kopieren:** gewählten Slot per `±1 / ±5 px` & Scale testen und die geänderte Layout-JSON-Zeile in die Zwischenablage kopieren.
- Abnahme: Widget-Tests + `[ci:screenshots=s01_growshop]`.

## `ASSETS-05` · `P0` · `OPEN` — Hero-Timelapse-Pflanzen-GLB (`hero_cannabis_v1.glb`) per Blender-Action bauen
- Spec: `docs/architecture/PLANT_3D_TIMELAPSE_SPEC.md` (Abschnitt 2). Bestehenden `char-07-compare-plant-sources.yml` behalten und neuen Blender-4.2-Build-Workflow + `tools/plant_factory/build_hero_plant.py` ergänzen.
- Kombiniert `sativa_plant_mods.blend` (`stem.001`, ~200–240× 40-Tri-`leaf`, 6 separate 3D-Buds, Comic-harmonisierter 1024px-Atlas) + aufrechte Blattstellung/Wind-Prinzip aus `hemp_bs.blend` (CC0) + prozedurales `stage_seedling` & `cutting_base` — **ohne Topf** (`Z = 0` am Stammfuß), mit **16-Bone-Rig**, **3 Morph Targets** (`droop`, `taco_curl`, `bud_swell`), **3 Clips** (`grow_cycle` 0→1 inkl. `KHR_node_visibility` für Samen vs. Steckling, `circadian_breath`, `wind_sway`), Vertex-Color (`R=height`, `G=wind`, `B=zone`) und `plant_symptom_mask.png` (512 px).
- Output sauber unter `game_assets/runtime/plants/` (`hero_cannabis_v1.glb` ≤ 1,8 MB, `plant_symptom_mask.png`, `LICENSE.txt`) + Manifest/`pubspec.yaml` eintragen. Abnahme: Python-/Action-Build grün.

## `WORLD-06` · `P0` · `OPEN` — 3D-Timelapse-Pflanzen per `flutter_scene` (`^0.25.1`) direkt in die 2D-Shop-Töpfe im Growzelt einbinden
- Nach `ASSETS-05` + `GAME-12` (Spec: `docs/architecture/PLANT_3D_TIMELAPSE_SPEC.md` Abschnitt 4): `flutter_scene` auf `^0.25.1` (Flutter-Minimum 3.47.6) inkl. `.fmat` Custom-Material (`assets/shaders/plant_comic.fmat` für Comic-Look, Sorten-Tint, Reife-/Herbst-Fade & stufenlose Symptome) und optionalem `.fsceneb`-Build-Hook einbinden.
- In `lib/game/tent_interior_stage.dart` & `lib/ui/game/grow_room_screen.dart` die bestehenden 2D-Zelt- & 2D-Shop-Topf-Assets (automatisch `dry`/`normal`/`wet` über `PlantVisualParams.potMoistureState`) beibehalten und die 3D-Pflanzen (1–3 Slots) per `SceneView` + Kontakt-Schatten darüber legen; `AnimationPlayer`-Blending für `grow_cycle` + `circadian_breath` + `wind_sway` + Morphs an `PlantVisualParams` anbinden, inkl. Headless-Test-Fallback für `flutter test`.
- Abnahme: Widget-Tests grün + `[ci:screenshots=s04_grow_room,s04_grow_room_open]`, `[ci:android=05_s04_grow_room]`.

## `WORLD-12` · `P1` · `OPEN` — 360°-Pflanzen-Inspektor (Lupe) für Diagnose & Ernte-Check
- Nach `WORLD-06`: Beim Antippen einer Pflanze im Growzelt öffnet sich eine Zoom-Ansicht, die nur die gewählte 3D-Pflanze mit `OrbitCameraController` (360° drehbar) und Raycast-Picking auf Blätter/Buds zeigt (trotz fester 2D-Töpfe im Zelt). Abnahme: Widget-Test + `[ci:screenshots=s04_grow_room_open]`.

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
