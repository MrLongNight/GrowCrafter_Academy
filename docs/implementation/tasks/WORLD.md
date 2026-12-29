# Lane `WORLD` — Szenen, Assets, 3D-Pflanzen & Charakter

> Vereint `WORLD` + `ASSETS` + `CHAR`. **Scope:** `lib/game/**`, `lib/ui/game/**`, `tool/assets/**`, `tools/**`, `assets/shaders/**`, `game_assets/scenes/**`, `game_assets/runtime/scenes/**`, `game_assets/runtime/characters/**`, `game_assets/runtime/plants/**`, `.github/workflows/assets-build-hero-plant.yml`, `pubspec.yaml`, `test_screenshots/**`. **Lese-Quelle:** `docs/architecture/PLANT_3D_TIMELAPSE_SPEC.md` (explizit freigegeben).
> **Hinweis:** `pre-commit.ci - push: error during ci config` ignorieren (keine `.pre-commit-config.yaml`) — maßgeblich ist nur `DEV · Build Pipeline`.

## `ASSETS-08` · `P0` · `OPEN` — Generische Szenen-Pipeline & Renderer für S01–S10 (kein manuelles Nachfummeln!)
- **Schritte 1–3 erledigt** (`1f733766`–`f6b568a2` + S01-Layout `wall_chalkboard`/`wall_order_terminal` + `resolveVisibleSpriteBox` in S02).
- **Noch offen (Schritt 4):** `tool/assets/import_scene_documents.py` + `scene_action.py` — Drive-Schema-2.0-Manifest übernehmen, `cell:`→`asset:` bei `mode: trans` abfangen, Warnung bei überlappenden `l2_dynamic`-Slots.
- Abnahme nach Code-Push: `[ci:screenshots=s01_growshop,s02_seedshop]` grün.

## `CHAR` — Ausgelagert nach [`CHAR.md`](CHAR.md)
- `CHAR-08`, `CHAR-09`, `CHAR-12`, `CHAR-13`, `CHAR-14` wurden durch **`CHAR-15A`–`15E`** in [`docs/implementation/tasks/CHAR.md`](CHAR.md) ersetzt (aktuell `CHAR-15A` `BLOCKED` auf Lizenz-Entscheidungen in [`CHAR-15-bestand.md`](../char/CHAR-15-bestand.md)).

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

## `WORLD-01` · `P0` · `OPEN` — S02 Seedshop (separates Gebäude, 3 Subszenen)
- **Nutzer-Entscheidung (29.12.2026):** Seedshop wird als **separates Gebäude** getrennt (kein Hinterzimmer im Growshop) mit **3 Subszenen**:
  1. **Tresen** (Verkaufs-/Beratungsbereich),
  2. **Blick Mutterpflanzenraum von außen** (Schaufenster/Schleuse),
  3. **Mutterpflanzenraum innen** (Mutterpflanzen/Stecklinge).
- `S02_seedshop`-Übergänge, Assets & 16:9/20:9-Screenshots entsprechend aufsetzen (`[ci:screenshots=s02_seedshop]`, `[ci:android=03_s02_seedshop]`).

## `WORLD-04` · `P1` · `OPEN` — S04 Zelt-HUD/Tagebuch
- HUD/Tagebuchhöhe + `[ci:screenshots=s04_grow_room]` `[ci:viewport=phone_20_9]` + `[ci:android=05_s04_grow_room]` prüfen.

## `WORLD-03` · `P1` · `OPEN` — `S10` Entsorgung anbinden
- Layout, Freigabe-Flag und Entsorgungs-Flow (`GAME-09`); mit `[ci:screenshots=s10_entsorgung]`.

## `CHAR-10` · `P1` · `OPEN` — Touch-Steuerung & persistenter Kleiderschrank
- Lücken bei Laufwegen und Outfit-Persistenz schließen (`[ci:screenshots=s03_wohnzimmer]`).

## `ASSETS-06` · `P1` · `OPEN` — Grafik-Lückenliste
- `docs/implementation/assets/ASSET_GAPS.md`: fehlende Grafiken getrennt nach 1.0 vs. v1.1+.

## `WORLD-10` · `P2` · `OPEN` — Hotspot-/Viewport-Durchgang aller 1.0-Szenen
- Hotspots ≥ 48 dp, keine Sackgassen, `[ci:viewport=all]`.

## `CHAR-11` · `P2` · `BLOCKED` — 2D-C01-Altlasten entfernen
- Erst nach Referenzsuche + Nutzer-`JA`.
