# Lane `WORLD` — Szenen, Assets, 3D-Pflanzen & Charakter

> Vereint `WORLD` + `ASSETS` + `CHAR`. **Scope:** `lib/game/**`, `lib/ui/game/**`, `tool/assets/**`, `tools/**`, `assets/shaders/**`, `game_assets/scenes/**`, `game_assets/runtime/scenes/**`, `game_assets/runtime/characters/**`, `game_assets/runtime/plants/**`, `.github/workflows/assets-build-hero-plant.yml`, `pubspec.yaml`, `test_screenshots/**`. **Lese-Quelle:** `docs/architecture/PLANT_3D_TIMELAPSE_SPEC.md` (explizit freigegeben).
> **Hinweis:** `pre-commit.ci - push: error during ci config` ignorieren (keine `.pre-commit-config.yaml`) — maßgeblich ist nur `DEV · Build Pipeline`.
> **10-Min.-Takt & Entblockungs-Regel (1 Task/Lauf):** Alle referenzierten `docs/**` sind zum **Lesen** freigegeben. Pro Lauf **genau einen** Task direkt per GitHub-Connector auf `main` umsetzen (1 bis wenige Einzeldatei-Commits `[<TASK-ID>]`, kein lokales Git/Flutter/Rebase nötig; `pre-commit.ci` ignorieren). Läuft `DEV · Build Pipeline` für einen vorigen Task noch, direkt nächsten `OPEN`-Task mit anderen Ziel-Dateien starten; bei echtem Blocker max. 1 Bullet (`BLOCKED`) und sofort nächsten `OPEN`-Task wählen.

- **BLOCKED-Hinweis:** `WORLD-06B` benötigt die fehlende `assets/shaders/plant_comic.fmat`-Datei und einen Shader-Validator/Build-Hook; `WORLD-17` beschreibt Hotspot-/Hitbox-/Walkline-Invarianten, die das aktuelle `SceneLayoutConfig`-Datenmodell nicht enthält (keine Hotspots, Hitboxes oder Boden-/Walkline-Grenzen; Slot-Koordinaten sind Pixelwerte statt normierter Werte).

## `CHAR-15I` · `P0` · `IN_PROGRESS` — TRELLIS.2-Parameter optimieren & 2. Testlauf mit nächstem Charakterbild
- **Ziel-Dateien:** `tools/character_factory/kaggle/trellis2_infer.py`
- Code-SHA: `4b3a261d9a1e505921df2855c31ce27c0bcd9a80` (Qualitäts-Parameter erhöht; noch kein `CHAR · Kaggle GPU Pipeline`-Run seit `52791613073` ausgelöst).
- 2. Testlauf mit `game_assets/source/characters/c07_frau_dutt_bomberjacke/apose.jpg` steht aus.

## `CHAR-10` · `P1` · `OPEN` — Touch-Steuerung & persistenter Kleiderschrank
- **Ziel-Dateien (neu anlegen):** `lib/game/character/wardrobe_persistence.dart`, `test/game/character/wardrobe_persistence_test.dart`
- Outfit-Persistenz & Laufweg-Übergabe kapseln und mit Unit-/Widget-Tests absichern (`[ci:screenshots=s03_wohnzimmer]`).

## `WORLD-04` · `P1` · `READY_FOR_QM` — S04 Zelt-HUD/Tagebuch
- **Ziel-Dateien:** `lib/ui/game/grow_room_screen.dart`, `test/ui/game/grow_room_screen_test.dart`
- Code-SHA: `5d0d4b99ded52faa4d96be3dbc76dcadabc35f87`.
- DEV · Build Pipeline #613: `52987873271` — alle 9 Jobs erfolgreich (31.12.2026).
- HUD-/Tagebuchhöhe auf 16:9 & 20:9 geprüft; keine Überdeckung der 3D-Pflanzenansicht (`[ci:screenshots=s04_grow_room]` `[ci:viewport=phone_20_9]` `[ci:android=05_s04_grow_room]`).

## `WORLD-17` · `P2` · `BLOCKED` — `SceneLayoutConfig`-Invarianten-Tests
- **Ziel-Dateien (neu anlegen):** `test/game/scene_layout_config_test.dart` (nur lesend: `lib/game/scene_layout_config.dart`)
- Deterministische Unit-Tests für `SceneLayoutConfig`: normierte Koordinaten `[0, 1]`, positive Hitbox-Größen, keine doppelten Hotspot-IDs je Szene und gültige Boden-/Walkline-Grenzen.

## `WORLD-06B` · `P2` · `BLOCKED` — Optionales Custom-`.fmat`-Shader-Upgrade für 3D-Pflanzen
- **Ziel-Dateien:** `assets/shaders/plant_comic.fmat`, `tool/assets/*shader*`
- Optionales Upgrade auf `plant_comic.fmat` mit `plant_symptom_mask.webp` + Vertex-Color `Col` (Blattspitzen-Verbrennung, Mehltau-Rauschen, Herbst-Fade) und `.fsceneb`-Build-Hook.

## `CHAR-15F` · `P0` · `OPEN` — GitHub-Blender-Action: Cleanup + Gesichts-Frontalprojektion (0 s GPU)
- **Ziel-Dateien:** `.github/workflows/char-kaggle.yml`, `tools/character_factory/cleanup_and_compare.py`
- CPU-Mode `cleanup_and_face` integrieren (`source_run_id` aus `char-15c-trellis2-output`, 0 s Kaggle-GPU) und am Test-Modell (`char15c_apose_raw.glb`, Run `52791613073` + `game_assets/source/characters/test/apose.png`, `1500×2000` RGB) ausführen: Kopf-/Gesichtsregion isolieren, leichtes Laplace-Glätten, Frontal-Projektion (`tex_size=2048`), Vorher/Nachher-Vergleichsblatt als Artifact. **Entblockt — vermessener Frontal-Crop (`apose.png`):** `x=[660, 840]` (`0.440–0.560`), `y=[240, 410]` (`0.120–0.205`: Brauen `y≈272`, Augen `y≈292`, Nase `y≈345`, Mund `y≈375`, Kinn `y≈395`).

## `CHAR-15G` · `P1` · `OPEN` — Gesichts-Rig: Visemes/Ausdrücke als Blendshapes
- **Ziel-Dateien (neu anlegen):** `tools/character_factory/face_blendshapes.py`, `tools/character_factory/test_face_blendshapes.py`
- Isoliertes Blender-/Python-Modul + Unit-Tests für Shape-Key-Definitionen (Viseme A/E/I/O/U/M, Blinzeln, Lächeln, Brauen) und GLB-Morph-Target-Export (kollisionsfrei zu `CHAR-15F`/`CHAR-15H`; Workflow-Einbindung nach `CHAR-15F`).

## `CHAR-15H` · `P1` · `OPEN` — Pipeline-Skalierung: `character_id`, Hash-Cache & Batch-Manifest
- **Ziel-Dateien (neu anlegen):** `tools/character_factory/kaggle/batch_manifest.py`, `tools/character_factory/kaggle/test_batch_manifest.py`
- Isoliertes Python-Modul + Unit-Tests für `character_id`, Input-Hash-Cache-Key und Multi-Charakter-Batch-Partitionierung (optional Dual-T4 Worker-Slots `0/1`); Anbindung an `trellis2_infer.py` / `char-kaggle.yml` folgt kollisionsfrei nach `CHAR-15I`/`CHAR-15F`.

## `CHAR-15D` · `P0` · `REVIEW` *(wartet auf Nutzer-Ja/-Nein)* — Bereinigen und prüfen
- `cleanup_and_compare.py` (`20,58 s` CPU, `14.999` Tris, `1,29 MB`) und 6-Panel-Vergleichsblatt liegen vor; Gesichts-Nahaufnahme zeigt noch dunkle Brauen/Augenhöhlen aus der Einzelansicht.

## `CHAR-15E` · `P1` · `BLOCKED` *(bis zum Nutzer-Ja aus `CHAR-15D`)* — Rig und Animation
- `tools/character_factory/rig_image_to_3d_glb.py` + `lib/game/character/glb_character_model.dart`: `idle`/`walk`, Toon-Shader mit Outline, Lauf-GIF & Bild in `S01`.

## `CHAR-15J` · `P2` · `BLOCKED` *(wartet auf Gemini-API-Guthaben)* — Optionale A-Pose-Generierung via Nano Banana 3
- Geparkt bis Guthaben auf `GITHUB2GEMINI_API_KEY` verfügbar (`HTTP 402` am 30.12.2026 bestätigt).

## `CHAR-11` · `P2` · `BLOCKED` — 2D-C01-Altlasten entfernen
- Erst nach Referenzsuche + Nutzer-`JA`.

## Laufprotokoll WORLD

- **2027-01-01, 02:10 Europe/Berlin:** Direkte Prüfung von `main`. WORLD-04 bleibt `READY_FOR_QM` (Code-SHA `5d0d4b99ded52faa4d96be3dbc76dcadabc35f87`; `DEV · Build Pipeline` Run-ID `52987873271`, Run #613, `completed/success`). Es gibt keinen WORLD-Task in `IN_PROGRESS` oder `REWORK`.
- WORLD-17 und WORLD-06B bleiben `BLOCKED`; die bestehende einzelne `BLOCKED`-Notiz oben beschreibt die geprüften Hindernisse. Referenz `PLANT_3D_TIMELAPSE_SPEC.md` sowie `scene_layout_config.dart`, `grow_room_screen.dart` und `grow_room_screen_test.dart` wurden gegengeprüft.
- **Nächster WORLD-Schritt:** In dieser Taskdatei existiert derzeit kein weiterer `OPEN`-WORLD-Task. Die vorhandenen `OPEN`-Einträge gehören zu CHAR und wurden bewusst nicht ausgewählt. Keine Code-/Asset-Änderung oder Löschung vorgenommen; es wird kein WORLD-Task fälschlich als erledigt markiert.
