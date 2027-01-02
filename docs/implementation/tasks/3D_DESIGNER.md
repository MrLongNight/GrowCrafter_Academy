# Lane `3D_DESIGNER` — Freebuff Chat 3 (Blender 4.2.21 LTS lokal, `D-082`)

> **Owner:** Freebuff `/gca_fb_3d` (`~/.local/bin/blender`, Cycles CPU, kein EEVEE).
> **ID-Schema:** `D3D-<BEREICH>-<NR>` (`RIG`, `FACE`, `BLEND`, `CHAR`, `PLANT`, `PET`, `PIPE`, `ANIM`, `STYLE`, `PARAM`, `BATCH`, `QUAD`).
> **Hinweis:** ChatGPT `/gca_cgpt_world` liest diese Datei **NICHT**! Keine PRs, direkt auf `main`.

## `D3D-PIPE-03` · `P0` · `READY_FOR_QM` — Gesichtsprojektion auf gemeinsamen Maßstab (`F1`) + Unit-Test
- **Status:** `READY_FOR_QM`
- **REWORK erledigt (2027-01-02T13:53Z):** `DEV · Build Pipeline` **#748 grün** (Run-ID `53305615172`, Head `af74511f42331308cc26a92e070052488bdb6013`). Fix: `dev-build-pipeline.yml` löst jetzt bei `tools/character_factory/**` aus und führt im Scope-Job die Unit-Tests beider Ordner aus (`tools/character_factory` 16 Tests + `tools/character_factory/kaggle` 21 Tests, alle grün im Lauf); Analyzer-Warnung (`unnecessary_non_null_assertion` in `lib/core/sim/plant/plant_blueprint.dart`) und Dart-Formatierung behoben, damit QA grün durchläuft. Code-SHA `af74511f42331308cc26a92e070052488bdb6013` (enthält Pipeline-Testlauf + CI-Fix), Vorgänger `fc0ac250b94708e4dc9705b70a3e5ee051cb32c7` bleibt in der Historie.
- **REWORK (QM 2027-01-02T13:28Z):** Nachweis nicht verifiziert – kein `DEV · Build Pipeline`-Lauf für Code-SHA `fc0ac250b94708e4dc9705b70a3e5ee051cb32c7` (Pfad `tools/**` löst den Workflow nicht aus; `ASSETS · Build 3D Characters` #48 ist grün, führt die geänderten Tests aber nicht aus). 16 Unit-Tests in `test_face_projection.py` lokal grün. Nächster Schritt: grünen `DEV · Build Pipeline`-Lauf für den Task-Code auslösen (`workflow_dispatch` oder Push mit Workflow-Pfad) und Run-ID nachtragen; danach erneut `READY_FOR_QM`.
- **Code-SHA:** `af74511f42331308cc26a92e070052488bdb6013` (Task-Code `fc0ac250b94708e4dc9705b70a3e5ee051cb32c7` + Pipeline-Testlauf `64ad9f982e7cc1db3676e2658bd635e529f6cdbb` + CI-Fix `af74511f42331308cc26a92e070052488bdb6013`)
- **Ziel-Dateien:** `tools/character_factory/cleanup_and_compare.py`, `tools/character_factory/face_projection_geometry.py` (neu), `tools/character_factory/test_face_projection.py` (neu), `.github/workflows/dev-build-pipeline.yml`
- **Ergebnis:** Die Gesichtsgrenzen werden zuerst am normalisierten Mesh gemessen (Front-Vertices im Kopfband, `compute_face_bounds`), danach mit EINEM Maßstab ins Bild projiziert (`ppm = (by1 - by0) / (mesh_max_z - mesh_min_z)`, `x = cx + x·ppm`, `y = by1 − (z − min_z)·ppm`). Bei `--face-crop auto` wird direkt aus `apose_cutout_rgba.png` geschnitten (Alpha-Bbox); ohne Cutout dieselbe Formel auf `--ref`, explizite Pixel-Crops bleiben auf `--ref`. Die Projektion nutzt exakt dieselben Mesh-Grenzen (kein Masken-Center-Rescale, keine Armspannweiten-Fraktionen mehr). Probe-Lauf c07 (`--face-crop auto`, `--target-height 1.68`): `crop_px = [462, 81, 557, 213]` (`cutout-shared-scale`, 95×132 px nativ), `face_bounds_x = [-0.0857, 0.0793]`, `face_bounds_z = [1.3611, 1.5901]`, 14.999 Tris, 1,68 m, 2,91 MB; Gesicht sitzt mittig (Augen, Nase, Mund). Nachweis: 16 Unit-Tests in `test_face_projection.py` grün, `py_compile` OK.

## `D3D-FACE-01` · `P0` · `REVIEW` — `c07_frau_dutt_bomberjacke` Gesicht ohne Dutt/„Bart“ neu projizieren (`ehem. CHAR-15I`)
- **Status:** `REVIEW` (erneutes Rework nach CEO-Feedback: Mund schief/zu klein, Nase unsymmetrisch, Beule neben rechtem Auge, Gesichtsrand sichtbar, Hautton zu rötlich; CEO-Optik-`JA` steht aus)
- **Code-SHA:** `238843f171a314b0e128643a2e258baf69b453af`
- **Ziel-Dateien:** `tools/character_factory/cleanup_and_compare.py`, `docs/implementation/char/c07_frau_dutt_bomberjacke_comparison_sheet.png`
- **Vergleichsblatt:** `docs/implementation/char/c07_frau_dutt_bomberjacke_comparison_sheet.png`
- **Rework-Fix:** Crop spiegelsymmetrisch gemittelt (Augen/Brauen/Nase/Mund symmetrisch) und Mund per Warp 1,20×/1,14× vergrößert; Projektion voll deckend (Blend `1.0`, `face_bounds_x = -0.0946..0.0874`, `face_z = 1.541..1.7998`) statt 92 %. Das gesamte gebackene Hautbild ist per HSV auf den Original-Peach-Ton umgefärbt (Shift +19,6°, Sättigung ×0,79, Wert ×1,16); rohe Gesichtszüge/ Haarstriche innerhalb der Gesichtsbox werden zu Hautton bereinigt. Vorderes Gesicht hat eine einzige nahtlose planare UV-Chart (2.780 px/m, 0,36 mm/Texel statt ~48×66 px im Atlas). Schläfen-Haarsträhnen neben den Augen sind geometrisch zurückgezogen und als dunkles Haar maskiert. Der dunkle gezeichnete Gesichtsumriss ist 5 px beschnitten, der Maskenrand blendet über Hautton-Feather aus, Augenschwänze 30 % eingezogen. Lauf aus Run `53216885930` (`char-c07-trellis2-output/char15c_apose_raw.glb`): `--face-projection --face-crop 655,200,845,470`, **15.000 Tris**, **6.469 Verts**, **1,90 m**, `Z_min = 0.0002 m`, `Char15F_BaseColor` **2048×2048** (2,93 MB GLB). Visuell geprüft: Mund gerade/symmetrisch/größer unter der Nase, Nase symmetrisch, keine Beule an der Schläfe, kein sichtbarer Gesichtsrand, Hautton wie Original (Vergleichsblatt + Ortho-Zoom + 2×-Closeup).

## `D3D-FACE-02` · `P1` · `READY_FOR_QM` — Optionales Porträt `faceImage` & Augen-/Mund-Ausrichtung (`2a`)
- **Status:** `READY_FOR_QM`
- **Code-SHA:** `abd37ddc68472e248a4a737c6f3c82ddc90ecf45`
- **Ziel-Dateien:** `.github/workflows/char-kaggle.yml`, `tools/character_factory/cleanup_and_compare.py`, `tools/character_factory/face_projection_geometry.py`, `tools/character_factory/kaggle/resolve_dispatch.py`, `tools/character_factory/test_face_projection.py`, `tools/character_factory/kaggle/test_resolve_dispatch.py`
- **Ergebnis:** Optionales Queue-Feld `faceImage` (und Workflow-Input `face_image`): `resolve_dispatch.py` prüft Existenz im Repo und Endung (`.png`/`.jpg`/`.jpeg`/`.webp`) und reicht `face_image` durch; der Cleanup-Job gibt `--face-image` an Blender weiter (Abbruch, wenn die Datei fehlt). `cleanup_and_compare.py` nimmt das Porträt nur bei `--face-crop auto` und prüft mind. **1024×1024 px** (`validate_portrait_size`, sonst `ValueError`). `detect_portrait_landmarks` findet Augen und Mund auf einem auf ≤192 px verkleinerten Porträt (Hautmaske, größte Komponente, dunkle Blobs mit Zeilenrand-Schutz), `compute_portrait_face_crop` setzt daraus den Ausschnitt: Augenlinie bei 44 % der Ausschnitthöhe, Augenabstand = 46 % der Ausschnittbreite, Mund bei 76 %; Projektion auf die Mesh-Grenzen wie bisher. `crop_source = "portrait-landmarks"`, Report-Feld `face_image_used`. Ohne Porträt oder ohne gefundene Merkmale Rückfall auf den Cutout-Ausschnitt (`cutout-shared-scale`/`ref-shared-scale`), explizite Pixel-Crops bleiben auf `--ref`. Probe mit synthetischem 1024er-Porträt: `crop_px = [277, 121, 743, 910]`, `crop_source = portrait-landmarks`, Ausschnitt visuell geprüft (Augen/Mund mittig); leeres Porträt → Rückfall `ref-shared-scale`; 512×512 → `ValueError`. Nachweis: 20 Tests in `tools/character_factory` (4 neue) und 22 Tests in `kaggle` (1 neuer) grün, `py_compile` OK, Workflow-YAML + `bash -n` OK.

## `D3D-FACE-03` · `P1` · `OPEN` — Kopf-UV-Fläche (2×), weicher Übergang, Dezimier-Schutz & Nahaufnahmen (`2a`)
- **Ziel-Dateien:** `tools/character_factory/cleanup_and_compare.py`, `tools/character_factory/rig_image_to_3d_glb.py`
- Kopf-UV-Inseln vor dem Backen vergrößern (Faktor 2, 1024 vs. 2048 px testen), Rand zu Haaren/Hals ausblenden, Kopf beim Dezimieren schützen, Nahaufnahmen frontal & 3/4 erzeugen.

## `D3D-BLEND-01` · `P1` · `OPEN` — Gesichts-Blendshapes & Mimik für `c01`/`c07`
- **Ziel-Dateien:** `tools/character_factory/face_blendshapes.py`, `tools/character_factory/test_face_blendshapes.py`
- Shape-Keys (A/E/I/O/U/M, Blinzeln, Lächeln, Brauen) für GLB-Morph-Target-Export erstellen & lokal testen.

## `D3D-RIG-01` · `P1` · `OPEN` — Gelenkmessung (2D-Pose), Data-Transfer-Gewichte & starre Teile
- **Ziel-Dateien:** `tools/character_factory/rig_image_to_3d_glb.py`
- Schultern/Hüfte/Masken per 2D-Pose auf dem Cutout messen, UAL-Referenzgewichte per Data Transfer übertragen (Abstandsgewichtung nur Rückfall), Taschen/Brillen (`C02`, `C06`) starr an 1 Knochen binden.

## `D3D-RIG-02` · `P1` · `OPEN` — Workflow-Job `rig-and-validate` mit Gehzyklus-Prüfbildern
- **Ziel-Dateien:** `.github/workflows/char-kaggle.yml`
- Rigging als eigenen Workflow-Job mit automatischen Prüfrenders (Vorderansicht, Seite, Rücken, Hand-Nahaufnahme, Gehzyklus) anhängen.

## `D3D-ANIM-01` · `P1` · `OPEN` — Flüssige Animationen: `make_compatible`, Arm-Twist, Fuß-IK & In-Place-Walk
- **Ziel-Dateien:** `tools/character_factory/rig_image_to_3d_glb.py`
- Quaternion-Vorzeichensprünge mit `make_compatible` beheben, Arm-Verdrehung übertragen, Bodenkontakt per IK backen, Gehen auf der Stelle (`in-place`); Abnahme als **Video** auf dem Gerät.

## `D3D-STYLE-01` · `P1` · `OPEN` — Ganzkörper-Frontprojektion & Farbpaletten-Glättung (`C02`, `C07`)
- **Ziel-Dateien:** `tools/character_factory/cleanup_and_compare.py`
- Saubere Linien der Vorlage per Flächenwinkel auf die ganze Figur projizieren, Rücken farblich angleichen, Doppelprojektion an Armen prüfen, Palette beruhigen.

## `D3D-STYLE-02` · `P1` · `OPEN` — Comic-Shader (`.fmat`), Kontur-Test (`#3B2A20`) & Kontaktschatten
- **Ziel-Dateien:** `game_assets/runtime/characters/`, `lib/game/character/flutter_scene_character_view.dart`
- Comic-Shader analog `plant_comic.fmat` (ohne Glanz, schwache warme Schattenstufe), prüfen ob `flutter_scene` Backface-Culling für Konturhülle erlaubt, FPS/Dreiecke mit 3 Figuren messen.

## `D3D-PLANT-01` · `P0` · `REVIEW` — 100 % CC0-Ersatz für `hero_cannabis_v1.glb` + Vorschau (`D-085`, kein CGTrader)
- **Status:** `REVIEW` (CEO-Sichtprüfung der Vorschau steht aus)
- **Code-SHA:** `126800d56da0526e3b205d030d415ad737c44ef4`
- **Ziel-Dateien:** `game_assets/runtime/plants/hero_cannabis_v1.glb`, `game_assets/runtime/plants/plant_symptom_mask.webp`, `game_assets/runtime/plants/hero_plant_report.json`, `game_assets/runtime/plants/LICENSE.txt`, `tools/plant_factory/build_hero_plant.py`, `.github/workflows/assets-build-hero-plant.yml`, `docs/implementation/char/hero_cannabis_v1_preview.png`
- **Vorschau:** `docs/implementation/char/hero_cannabis_v1_preview.png` (Keimling · späte Vegetation · reife Blüte `seed_t1_04`)
- **Workflow-Nachweis:** `ASSETS · Build 3D Timelapse Hero Plant GLB` **#3 grün** (Run-ID `53305615181`, Head `af74511f42331308cc26a92e070052488bdb6013`; Pillow-Schritt für WebP-Maske/Vorschau ergänzt).
- **Ergebnis:** Komplett prozeduraler Neuaufbau **ohne** `sativa_plant_mods.blend` / CGTrader: eigener Comic-Atlas (1024 px, numpy gemalt), eigene 512-px-Symptommaske (WebP), Hauptstamm, 4 Astetagen (5 Äste je Etage), 5-/7-Finger-Fächerblätter, 6 Blüten (Hauptcola + Seitenblüten), Keimling, 16-Bone-Rig, 3 Morph-Targets, 3 Clips. Inventar der CC0-Referenz `hemp_bs.blend` (BlendSwap #84220; 4 Büsche ~1000 Tris, 3 Blattmeshes, 83-Bone-`windAction`, 24 fps) ist nur als Haltungs-/Wind-Referenz im Report; keine Daten daraus kopiert. Lauf: **4.040 Tris**, **4.841 Verts**, Höhe **1,5231 m**, **2,26 MB** GLB, 1 eingebettetes PNG (`hero_comic_atlas`), 16 Joints, Morphs `droop`/`taco_curl`/`bud_swell`, Clips `grow_cycle`/`circadian_breath`/`wind_sway`. Nachweis: `tool/assets/test_plant_shader.py` 4 Tests grün, Workflow-YAML gültig, Shell-Blöcke `bash -n` OK, GLB-Vertrag per Parser geprüft, Vorschau visuell geprüft.

## `D3D-PLANT-02` · `P1` · `OPEN` — 3D-Pflanzen-Baukasten Bauteile (100 % CC0, `D-085`: Blätter 3/5/7/9 Finger, 5 Bud-Typen, Atlas)
- **Ziel-Dateien:** `tools/plant_factory/`, `game_assets/runtime/plants/parts/` (neu)
- Nach `PLANT_3D_TECHNIK_KONZEPT_V7.md` (Teil B2): Bauteile inkl. Vertex-Daten & LOD0/LOD1 ausschließlich aus `hemp_bs.blend` (CC0 1.0) + eigener prozeduraler Blender-Geometrie & eigenem Comic-Atlas (**kein CGTrader**, Repo bleibt `PUBLIC`).

## `D3D-CHAR-02` · `P1` · `OPEN` — `c07_frau_dutt_bomberjacke` mit neuem Vorlagenbild neu bauen & riggen
- **Ziel-Dateien:** `game_assets/runtime/characters/c07/` (neu), `tools/character_factory/rig_image_to_3d_glb.py`
- *Altmodell verworfen (02.01.2027).* Nach `D3D-PIPE-01..03` (`P0`) mit neuem Vorlagenbild neu erzeugen, mit gemessenen Gelenken riggen und als Video abnehmen.

## `D3D-CHAR-03` · `P1` · `OPEN` — Welle-1-NPCs (`c02`, `c06`, `c03`) Cleanup, Face-Projektion & 22-Bone-Rig
- **Ziel-Dateien:** `game_assets/runtime/characters/c02/`, `c06/`, `c03/`
- Roh-GLBs aus Kaggle-Batch lokal in Blender 4.2.21 LTS bereinigen, frontal projizieren (`14–16k` Tris) und Vergleichsblätter für CEO-`REVIEW` erstellen.

## `D3D-CHAR-04` · `P2` · `OPEN` — Welle-2-NPCs (`c04`, `c05`, `c08`, `c09`) Cleanup & Rig-Batch
- **Ziel-Dateien:** `game_assets/runtime/characters/c04/`, `c05/`, `c08/`, `c09/`
- Zweite NPC-Welle nach Abschluss und Abnahme von Welle 1 (neue Vorlagen: `C01` ohne Kopfhörer, `C05` schlichtes Motiv, `C09` ohne Gurte).

## `D3D-PARAM-01` · `P2` · `OPEN` — TRELLIS.2 Parameter-Schalter & A/B-Test (`shift=3`, `0.769`/`0.667`, UV-Padding)
- **Ziel-Dateien:** `tools/character_factory/kaggle/trellis2_infer.py`
- Nach `CHARACTER_PIPELINE_PARAMETER.md`: alle Schalter mit aktuellem Stand als Standard einbauen, A/B-Läufe mit gleichem Bild & Seed durchführen; Wechsel erst nach CEO-Sichtabnahme.

## `D3D-BATCH-01` · `P2` · `OPEN` — 3 Seeds, Batch-Liste, `~/.u2net`-Cache, Version-Pins & Modul-Refactor
- **Ziel-Dateien:** `.github/workflows/char-kaggle.yml`, `tools/character_factory/`
- Mehrere Figuren & 3 Seeds je Kernel-Start, `rembg`-Cache, feste Paketversionen, eingebettete YAML-/`exec()`-Python-Blöcke in testbare Module auslagern; DINOv3-Lizenz prüfen.

## `D3D-QUAD-01` · `P2` · `OPEN` — Queue-Feld `bodyType: "quadruped"` & Abbruch im Humanoid-Rig
- **Ziel-Dateien:** `.github/workflows/char-kaggle.yml`, `tools/character_factory/rig_image_to_3d_glb.py`
- Erlaubt saubere Trennung von Humanoids und Vierbeinern (`C10` Katze); Humanoid-Rig bricht bei `bodyType: "quadruped"` explizit ab.

## `D3D-PET-01` · `P2` · `OPEN` — Separates Quadruped-Rig für Wohnzimmer-Katze `c10_katze_orange`
- **Ziel-Dateien:** `game_assets/runtime/characters/c10_katze/` (neu), `tools/character_factory/rig_quadruped.py` (neu)
- **NIEMALS** durch das 22-Bone-Humanoid-Rig schicken! Eigenes einfaches Vierbeiner-Rig (`idle`, `walk`, `sleep`) für `S03_wohnzimmer`.

## `D3D-QUAD-02` · `P2` · `OPEN` — `C10` Katzen-Rig (~25 Knochen, `0,28 m`) & CC0-/Keyframe-Clips
- **Ziel-Dateien:** `tools/character_factory/rig_quadruped.py` (neu), `game_assets/runtime/characters/c10/`
- Wartet auf neues 3/4-Seitenansichts-Vorlagenbild (alle 4 Beine + Schwanz frei); Clips: Atmen, Schwanzschwingen, Ohrzucken, Sitzen, Schlafen, Gehen, Strecken, Putzen.
