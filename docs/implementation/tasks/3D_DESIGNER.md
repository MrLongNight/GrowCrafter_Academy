# Lane `3D_DESIGNER` — Freebuff Chat 3 (Blender 4.2.21 LTS lokal, `D-082`)

> **Owner:** Freebuff `/gca_fb_3d` (`~/.local/bin/blender`, Cycles CPU, kein EEVEE).
> **ID-Schema:** `D3D-<BEREICH>-<NR>` (`RIG`, `FACE`, `BLEND`, `CHAR`, `PLANT`, `PET`, `PIPE`, `ANIM`, `STYLE`, `PARAM`, `BATCH`, `QUAD`).
> **Hinweis:** ChatGPT `/gca_cgpt_world` liest diese Datei **NICHT**! Keine PRs, direkt auf `main`.

## `D3D-FACE-02` · `P1` · `READY_FOR_QM` — Optionales Porträt `faceImage` & Augen-/Mund-Ausrichtung (`2a`)
- **Status:** `READY_FOR_QM` (DEV-Lauf `#762` / Run-ID `53311166529`, Head `2f6006ae402bf9bd5990cb160d87279287fe2a65`, grün; FACE-02-Code `abd37ddc` enthalten; 20+22 Tests grün)
- **REWORK (QM 2027-01-02T14:08Z):** DEV-Lauf `53307283399` (Head `3056d77a`, enthält `abd37ddc`) endete `failure`: QA `Analyze Flutter project` und World Scenes `Verify changed Dart formatting` (Dart-Dateien anderer Tasks, nicht FACE-02); Scope-Job „Run character factory unit tests“ grün. Für den Gate fehlt ein grüner DEV-Lauf für den FACE-02-Code; sobald `main` wieder grün ist, erneut `READY_FOR_QM` melden.
- **REWORK erledigt (2027-01-02T14:40Z):** Dart-Format/Analyzer in `7d40e457` behoben (plant_blueprint.dart, world_scene_stages.dart, scene_mood_and_oneliners_test.dart), Guardrail-Verstoß `420` durch CI-FIX `09341dc2`/`f04ef956` behoben; DEV-Lauf `#762` (Run-ID `53311166529`, Head `2f6006ae`, enthält `abd37ddc`) grün → wieder `READY_FOR_QM`.
- **Code-SHA:** `abd37ddc68472e248a4a737c6f3c82ddc90ecf45`
- **Ziel-Dateien:** `.github/workflows/char-kaggle.yml`, `tools/character_factory/cleanup_and_compare.py`, `tools/character_factory/face_projection_geometry.py`, `tools/character_factory/kaggle/resolve_dispatch.py`, `tools/character_factory/test_face_projection.py`, `tools/character_factory/kaggle/test_resolve_dispatch.py`
- **Ergebnis:** Optionales Queue-Feld `faceImage` (und Workflow-Input `face_image`): `resolve_dispatch.py` prüft Existenz im Repo und Endung (`.png`/`.jpg`/`.jpeg`/`.webp`) und reicht `face_image` durch; der Cleanup-Job gibt `--face-image` an Blender weiter (Abbruch, wenn die Datei fehlt). `cleanup_and_compare.py` nimmt das Porträt nur bei `--face-crop auto` und prüft mind. **1024×1024 px** (`validate_portrait_size`, sonst `ValueError`). `detect_portrait_landmarks` findet Augen und Mund auf einem auf ≤192 px verkleinerten Porträt (Hautmaske, größte Komponente, dunkle Blobs mit Zeilenrand-Schutz), `compute_portrait_face_crop` setzt daraus den Ausschnitt: Augenlinie bei 44 % der Ausschnitthöhe, Augenabstand = 46 % der Ausschnittbreite, Mund bei 76 %; Projektion auf die Mesh-Grenzen wie bisher. `crop_source = "portrait-landmarks"`, Report-Feld `face_image_used`. Ohne Porträt oder ohne gefundene Merkmale Rückfall auf den Cutout-Ausschnitt (`cutout-shared-scale`/`ref-shared-scale`), explizite Pixel-Crops bleiben auf `--ref`. Probe mit synthetischem 1024er-Porträt: `crop_px = [277, 121, 743, 910]`, `crop_source = portrait-landmarks`, Ausschnitt visuell geprüft (Augen/Mund mittig); leeres Porträt → Rückfall `ref-shared-scale`; 512×512 → `ValueError`. Nachweis: 20 Tests in `tools/character_factory` (4 neue) und 22 Tests in `kaggle` (1 neuer) grün, `py_compile` OK, Workflow-YAML + `bash -n` OK.

## `D3D-FACE-03` · `P1` · `READY_FOR_QM` — Kopf-UV-Fläche (2×), weicher Übergang, Dezimier-Schutz & Nahaufnahmen (`2a`)
- **Status:** `READY_FOR_QM` (DEV-Lauf `#762` / Run-ID `53311166529`, Head `2f6006ae402bf9bd5990cb160d87279287fe2a65`, grün; FACE-03-Code `9f2effb5` enthalten; 23+22 Tests grün)
- **REWORK (QM 2027-01-02T14:19Z):** DEV-Lauf `53308751572` (Head `7d40e457`, enthält `9f2effb5`) endete `failure` im QA-Schritt `Run project guardrails`; Ursache im geänderten Dart-Code: verbotenes Token `420` (`maxWidth: 420` in `lib/game/world_scene_stages.dart`, WLD-UI-01). Scope-Job mit Character-Factory-Tests grün, lokal 23+22 Tests grün. Für den Gate fehlt ein grüner DEV-Lauf; sobald `main` grün ist, erneut `READY_FOR_QM` melden.
- **REWORK erledigt (2027-01-02T14:40Z):** Guardrail-Verstoß `420` durch CI-FIX `09341dc2`/`f04ef956` behoben, Dart-Format vorher in `7d40e457`; DEV-Lauf `#762` (Run-ID `53311166529`, Head `2f6006ae`, enthält `9f2effb5`) grün → wieder `READY_FOR_QM`.
- **Code-SHA:** `9f2effb52f1615411caec0012de2ce2c9559ed57`
- **Ziel-Dateien:** `tools/character_factory/cleanup_and_compare.py`, `tools/character_factory/face_projection_geometry.py`, `tools/character_factory/head_preserving_decimate.py` (neu), `tools/character_factory/rig_image_to_3d_glb.py`, `tools/character_factory/test_face_projection.py`
- **Kopf-UV (2×):** Neuer Schalter `--head-uv-scale` (Standard 2,0 = doppelte Kopf-UV-Fläche; `head_uv_chart_dims` skaliert linear mit √Faktor). Planare Gesichts-Chart 0,25×0,36 → **0,3536×0,5091**, Körper-Inseln bleiben ×0,62; Report `clean.head_uv` (`area_factor`, `chart_w`, `chart_h`, `body_shrink`, `face_loops`).
- **1024-vs-2048-Test (c07, gleiche Roh-GLB):** identische Geometrie (15.124 Tris, 6.680 Verts, 1,6796 m, Z_min 0,0 m); Head-Chart 724 px / 2,71 MB bei 2048 gegenüber 362 px / 1,49 MB bei 1024. Standard bleibt 2048; 1024 ist für Mobile tauglich.
- **Dezimier-Schutz Kopf:** Neues Modul `head_preserving_decimate.py` (`decimate_preserving_head`, `HEAD_TRIS_SHARE = 0.40`, Kopfband ≥ 0,80 der Höhe): trennt Kopf und Körper, dezimiert getrennt auf das Budget (Kopf 40 %, Körper 60 %) und fügt wieder zusammen; im Rig-Skript dieselbe Funktion. Probe c07: Kopf **40.591 → 6.124 Tris**, Körper **108.944 → 9.000 Tris**, gesamt **15.124 Tris** (uniform wären nur ~4.000 Tris im Kopf); Rig-Probe: 15.000 Tris, 1,68 m, Kopf 6.000/40.975, Körper 9.000/108.970.
- **Weicher Übergang:** Ausschnitt weiterhin mit Haut-Inhaltsmaske + Ellipsen-Feather; neues Report-Feld `face_projection.edge_fade.crop_border_alpha_max = 0` (Ausschnittrand voll transparent, kein harter Rand zu Haar/Hals).
- **Nahaufnahmen:** Zwei neue Cycles-CPU-Panels `face_34_left` und `face_34_right` (Kamera ±0,55/−0,68/+0,05 m um den Kopf, 65 mm) neben `face_closeup`; das Vergleichsblatt ist jetzt **4×2 mit 8 Feldern** (Referenz, Vorn, Seite, Hinten, Gesicht frontal, Gesicht 3/4 links, Gesicht 3/4 rechts, Hand), das Layout richtet sich nach der Panel-Zahl. Probe-Sheet `/tmp/d3d_work/r17_face03/c07_sheet.png` visuell geprüft: Figur vollständig, Gesicht frontal sauber, 3/4-Ansichten zeigen Gesicht und Hairline.
- **Nachweis:** 23 Tests in `tools/character_factory` (3 neue für UV-Faktor und Kopf-Split) und 22 Tests in `kaggle` grün, `py_compile` OK, Blender-Probeläufe c07 (2048 und 1024) exit 0.

## `D3D-BLEND-01` · `P1` · `READY_FOR_QM` — Gesichts-Blendshapes & Mimik für `c01`/`c07`
- **Status:** `READY_FOR_QM` (DEV-Lauf `#762` / Run-ID `53311166529`, Head `2f6006ae402bf9bd5990cb160d87279287fe2a65`, grün; Code-SHA `b5cfe9ce` enthalten; 29+22 Tests grün)
- **Code-SHA:** `b5cfe9ce3939e3708e71b9509578946ba703d410`
- **Ziel-Dateien:** `tools/character_factory/face_blendshapes.py`, `tools/character_factory/test_face_blendshapes.py`, `tools/character_factory/cleanup_and_compare.py`
- **Ergebnis:** `fit_face_blendshapes(vertices, face_bounds, max_y=None, normals=None, max_ny=None)` erzeugt aus den F1-Gesichtsgrenzen Delta-Sätze für alle 12 Shape-Keys (`viseme_A/E/I/O/U/M`, `blink_left/right`, `smile`, `brow_raise_left/right`, `brow_furrow`) mit Fraktions-Positionen Mund 0,24 · Augen 0,56 · Brauen 0,68. Ist eine Region im Low-Poly-Gesicht zu dünn besetzt, wählt eine adaptive Suche die 12 nächsten frontalen Vertreter (Gewicht mit 0,6-Skalierung). `apply_face_blendshapes(obj, face_bounds, max_y=None, max_ny=-0,15)` blendet nur Vorderseiten-Vertreter ein (Weltnormale `y ≤ -0,15`, kein Einfluss auf Hinterkopf/Haar) und legt die Blender-Shape-Keys an; `cleanup_and_compare.py` hat den Schalter `--face-blendshapes`, exportiert das GLB mit `export_morph=True` und schreibt das Report-Feld `blendshapes` (`enabled`, `shapes`, `shape_count`, `face_bounds`, `front_normal_max_y`, `vertices_total`).
- **Probe c07:** `/tmp/d3d_work/r19_blend01/c07_clean.glb` (15.124 Tris, 6.680 Verts, 1,68 m, 4,41 MB bei 1024er-Textur): GLB-Mesh hat **12** `targets` und `extras.targetNames` mit allen 12 Namen in Reihenfolge. Delta-Bereiche in mm (glTF, Y-up): `viseme_A` −10,7..+3,3 · `viseme_E` −5,7..+4,6 · `viseme_I` −3,6..+6,1 · `viseme_O` −8,5..+2,6 · `viseme_U` −5,1..+1,5 · `viseme_M` −0,5..+1,7 · `blink_left` −8,9..0 · `blink_right` −8,5..0 · `smile` 0..+5,6 · `brow_raise_left` 0..+4,6 · `brow_raise_right` 0..+7,8 · `brow_furrow` −4,5..+2,6.
- **Nachweis:** 29 Tests in `tools/character_factory` (6 neue für Fitting, Normalfilter und Regionen) und 22 Tests in `kaggle` grün, `py_compile` OK, Blender-Probelauf c07 mit `--face-blendshapes` exit 0, GLB-Targets per Parser geprüft (12/12).

## `D3D-RIG-01` · `P1` · `READY_FOR_QM` — Gelenkmessung (2D-Pose), Data-Transfer-Gewichte & starre Teile
- **Status:** `READY_FOR_QM` (DEV-Lauf `#765` / Run-ID `53312994492`, Head `1b455e37d784b1e8f6e91f876ac6e0be8be032d0`, grün; 35+22 Tests grün)
- **Code-SHA:** `1b455e37d784b1e8f6e91f876ac6e0be8be032d0`
- **Ziel-Dateien:** `tools/character_factory/rig_image_to_3d_glb.py`, `tools/character_factory/pose2d_landmarks.py` (neu), `tools/character_factory/test_pose2d_landmarks.py` (neu)
- **2D-Pose auf dem Cutout:** Neues Modul `pose2d_landmarks.py` (reines Python, PIL nur im Loader, in Blender Rückfall über System-`python3`): liest die Alpha-Silhouette zeilenweise als Läufe (`silhouette_from_rgba`) und misst mit `measure_pose2d` Hals, Schulterlinie, Handreihe, Schritt, Hüfte, Knöchel und Breiten als Anteile der Figurhöhe; `build_rig_landmarks` setzt daraus die 22-Bone-Positionen (Schultern/Hüfte/Arme/Beine), `weight_regions` die Masken-Schwellen. Neuer Schalter `--cutout <png>`; ohne Cutout gelten unverändert die alten Fraktionswerte.
- **UAL-Gewichte per Data Transfer:** `transfer_ual_reference_weights` importiert das CC0-UAL-Mannequin (T-Pose), dreht die Oberarme um den gemessenen A-Pose-Winkel (c07: 58,4°) um die Schultergelenke, backt die Pose, skaliert/zentriert das Mannequin in den Charakter-Maßstab und überträgt die Vertex-Gruppen per `DATA_TRANSFER`-Modifier (`VGROUP_WEIGHTS`, `POLYINTERP_NEAREST`, Ziel per Name) auf die 22 `DEF-*`-Gruppen. Die Abstandsgewichtung (`assign_clean_plane_separated_weights`) läuft nur für Vertreter ohne Transfergewicht (Summe ≤ 0,05) und ohne Cutout als Rückfall; danach 8 Glättungsrunden, max. 4 Einflüsse. Schalter `--weights auto|transfer|distance`, Report `--report <json>`.
- **Starre Teile:** `rigid_accessory_binding` (Tabelle `RIGID_ACCESSORIES`) bindet für `c02` den Taschenbereich starr an `DEF-hips` und für `c06` den Brillenbereich starr an `DEF-head` (je 1 Knochen, 100 %, Boxen in Höhenanteilen); `--character-id` aktiviert die Bindung nach der Glättung.
- **Probe c07 (1,68 m, 15.124 Tris):** 2D-Pose: Schulter 0,223 · Hüfte 0,533 · Schritt 0,558 · Hand 0,538 · Knöchel 0,910 (Schulter z 1,305 m, Hüfte z 0,784 m). Data Transfer: **20.457 / 21.107 Vertreter (96,9 %)** aus dem Mannequin, **650** Rückfall per Abstand; 22 Bones, 21 UAL-Clips, GLB 2,09 MB; max. 4 Einflüsse, 0 unnormalisierte Vertreter (21.305 nach Export-Split). Prüfung `Walk_Loop`, `Idle_Loop`, `Dance_Loop`: bewegt, Füße am Boden (z ≈ 0); 3 Cycles-CPU-Kontrollbilder (A-Pose, Schritt, Sitzen) visuell geprüft, sauber. Legacy-Lauf `--weights distance` ohne Cutout exit 0 (21.107 / 21.107 Rückfall).
- **Nachweis:** 35 Tests in `tools/character_factory` (6 neue in `test_pose2d_landmarks.py`: Silhouette, synthetische Pose, Landmarken, Masken, starre Teile) und 22 Tests in `kaggle` grün, `py_compile` OK, Blender-Probeläufe exit 0.

## `D3D-RIG-02` · `P1` · `READY_FOR_QM` — Workflow-Job `rig-and-validate` mit Gehzyklus-Prüfbildern
- **Status:** `READY_FOR_QM` (DEV-Lauf `#768` / Run-ID `53315642205`, Head `16e141a22a9d4d1732e8d89fb0a42a1b8993b77d`, grün; enthält RIG-02-Code `fc676a3d`; Workflow-YAML + `bash -n` OK; 35+22 Tests grün)
- **Hinweis Gate (2027-01-02T15:20Z):** DEV-Lauf `#767` (Run-ID `53313993608`, Head `fc676a3d`) endete `failure` im QA-Job, Schritt „Enforce per-file and aggregate Core coverage failure“ (Dart/Flutter, nicht RIG-02); Scope-Job Asset-Tooling grün. Gate über grünen Folgelauf `#768` auf `16e141a2` (enthält `fc676a3d`) erfüllt.
- **Code-SHA:** `fc676a3d35ab0d9896ffda5f37533eee8c715035`
- **Ziel-Dateien:** `.github/workflows/char-kaggle.yml`, `tools/character_factory/rig_image_to_3d_glb.py`
- **Workflow-Job:** Neuer Job `rig-and-validate` (`CHAR · Rig 22-bone UAL & QA renders (CPU)`, `needs: [resolve-params, cleanup-and-face]`, startet nach erfolgreichem Cleanup in `full_character` und `cleanup_and_face`): lädt `char-clean-<char>` und optional `char-preprocess-<char>` (Cutout), nutzt den gecachten Blender 4.2.21, ruft `rig_image_to_3d_glb.py` mit `--yaw-deg 0 --character-id <CHAR_ID> --weights auto --cutout ... --qa-dir rig-out/qa --report rig-out/rig_report.json` auf und schreibt eine Zusammenfassung (GLB-Größe, 2D-Pose, Data-Transfer-Quote, starres Teil, Clip-Zahl, QA-Liste) in die Step-Summary. Artefakt `char-rigged-<char>` enthält GLB, Report und QA-Bilder (14 Tage).
- **QA-Renders (Cycles CPU):** `render_qa_shots` rendert 11 PNGs (320×400, 12 Samples): `front`, `side`, `back` (Idle-Pose), `hand_closeup` (Kamera folgt `DEF-hand.L`), Gehzyklus `walk_side_00/25/50/75` + `walk_front_25`, dazu `act_dance` und `act_sit` (3/4-Ansicht).
- **Probe c07:** Lauf 21,8 s lokal, 11/11 PNGs, Rig-GLB 2,09 MB, 20.457/21.107 Transfer-Vertreter, 650 Rückfall; Kontaktblatt visuell geprüft (Vorn/Seite/Hinten, Hand-Nahaufnahme, 4 Gehzyklus-Frames, Tanz, Sitzen sauber).
- **Nachweis:** Workflow-YAML mit PyYAML geparst (5 Jobs), alle `run`-Blöcke `bash -n` exit 0, `py_compile` OK, 35+22 Tests grün, Blender-Probe exit 0.

## `D3D-ANIM-01` · `P1` · `READY_FOR_QM` — Flüssige Animationen: `make_compatible`, Arm-Twist, Fuß-IK & In-Place-Walk
- **Status:** `READY_FOR_QM` (DEV-Lauf `#768` / Run-ID `53315642205`, Head `16e141a22a9d4d1732e8d89fb0a42a1b8993b77d`, grün; 39+22 Tests grün)
- **Code-SHA:** `16e141a22a9d4d1732e8d89fb0a42a1b8993b77d`
- **Offen (QM/CEO):** Abnahme als **Video** auf dem Gerät steht aus.
- **Ziel-Dateien:** `tools/character_factory/rig_image_to_3d_glb.py`, `tools/character_factory/anim_utils.py` (neu), `tools/character_factory/test_anim_utils.py` (neu)
- **Ergebnis:** Neues Modul `anim_utils.py` (pur, testbar): `quat_compatible` (Vorzeichen an Vorgänger-Quaternion angleichen), `twist_angle` (Drehwinkel um Achse), `solve_two_bone_ik` (analytische 2-Knochen-IK, Ellbogen/Knie nach vorn). `retarget_ual_animations` macht jetzt: Quaternion-Kontinuität über alle Frames, überträgt Arm-Twist um die Armlängsachse, entfernt Root-Bewegung in `IN_PLACE_CLIPS` (Walk_Loop, Walk_Formal_Loop, Jog_Fwd_Loop, Sprint_Loop, Crouch_Fwd_Loop: `delta_pos.x/y = 0`) und hebt Füße per Fuß-IK auf Rest-Bodenniveau (`rest_foot_z`, 2 Pässe, Fuß-Weltorientierung bleibt). Fuß-IK läuft auch auf Zwischenframes (neue Keys nur wo nötig). Report-Feld `animation` (`quaternion_continuity`, `arm_twist`, `in_place_clips`, `foot_ik` mit `frames_corrected`, `extra_frames`, `max_lift_m`, `clips`).
- **Probe c07 (UAL, 24 fps, 21 Clips):** `frames_corrected` 544, `extra_frames` 98, `max_lift_m` 0,1049 m. Vergleich alt → neu (Fuß-Minimum am Boden, Hüft-Drift): Walk_Loop 0,0089 → **0,0250 m**, Drift 0,0603 → **0,0000**; Jog_Fwd_Loop −0,0475 → **0,0253 m**, Drift 0,0306 → **0,0000**; Idle_Loop 0,0216 → 0,0253; Sitting_Idle_Loop 0,0076 → 0,0253; Dance_Loop 0,0142 → 0,0252; Quaternion-Sprünge 0. GLB 2,18 MB, 21 Clips. Hinweis: an importierten glTF-Gelenken per FK geprüft (Blender-Reimport-Tails sind durch die Restpose-Rekonstruktion verfälscht, Gelenk-Ursprünge stimmen).
- **QA-Bilder (Cycles CPU):** 11/11 PNGs in `/tmp/d3d_work/r22_anim01/qa/`, Kontaktblatt `/tmp/d3d_work/r22_anim01/qa_sheet.png` visuell geprüft (Gehzyklus 4 Phasen seitlich, Vorn, Sitzen, Hand-Nahaufnahme, Vorn/Hinten: sauber, Füße am Boden).
- **Nachweis:** 39 Tests in `tools/character_factory` (4 neue in `test_anim_utils.py`) und 22 Tests in `kaggle` grün, `py_compile` OK, Blender-Probelauf exit 0, Vergleichsskript `check_anim.py` (alt/neu) OK.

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
