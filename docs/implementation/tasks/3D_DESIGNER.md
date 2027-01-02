# Lane `3D_DESIGNER` — Freebuff Chat 3 (Blender 4.2.21 LTS lokal, `D-082`)

> **Owner:** Freebuff `/gca_fb_3d` (`~/.local/bin/blender`, Cycles CPU, kein EEVEE).
> **ID-Schema:** `D3D-<BEREICH>-<NR>` (`RIG`, `FACE`, `BLEND`, `CHAR`, `PLANT`, `PET`).
> **Hinweis:** ChatGPT `/gca_cgpt_world` liest diese Datei **NICHT**! Keine PRs, direkt auf `main`.

## `D3D-RIG-01` · `P0` · `READY_FOR_QM` — Rig & Integration `c01_spieler_hoodie` ins Spiel (`ehem. CHAR-15E`)
- **Status:** `READY_FOR_QM`
- **Code-SHA:** `c3c55a117691837a0c535ff9e98e383f3885e532`
- **Ziel-Dateien:** `game_assets/runtime/characters/C01_textured/c01_trellis2_v1.glb` (ersetzt; `lib/game/character/glb_character_model.dart` unverändert, Clip-Aliase sind bereits über `resolveTexturedGlbClipName` in `lib/game/character/flutter_scene_character_view.dart` abgedeckt)
- **Nachweis:** `char-clean-c01_spieler_hoodie/c01_spieler_hoodie_clean.glb` (Run `53216855790`) lokal in Blender 4.2.21 LTS mit `tools/character_factory/rig_image_to_3d_glb.py --target-tris 16000` geriggt: **14.999 Tris**, **22 `DEF-*`-Bones**, **21 CC0-UAL-Clips**, Höhe **1,90 m**, `Z_min = 0.0`, eingebettete **`2048×2048` `Char15F_BaseColor`**-Textur (JPEG, 562 KB). QA-Renders geprüft (Idle, Walk, Dance, Gesicht, Seite, Rücken). Android-/Sichtnachweis über Commit `[D3D-RIG-01] [ci:android=05_s04_grow_room]`.

## `D3D-FACE-01` · `P0` · `REVIEW` — `c07_frau_dutt_bomberjacke` Gesicht ohne Dutt/„Bart“ neu projizieren (`ehem. CHAR-15I`)
- **Status:** `REVIEW` (Rework nach CEO-`REJECTED`: Hautfarbe zu hell, Augen zu weit auseinander; CEO-Optik-`JA` steht aus)
- **Code-SHA:** `ee314fe57be348ee2e3e709e981599735f60ff96`
- **Ziel-Dateien:** `tools/character_factory/cleanup_and_compare.py`, `docs/implementation/char/c07_frau_dutt_bomberjacke_comparison_sheet.png`
- **Vergleichsblatt:** `docs/implementation/char/c07_frau_dutt_bomberjacke_comparison_sheet.png`
- **Rework-Fix:** Crop-Seitenverhältnis bleibt erhalten (360×512 statt 512×512, keine horizontale Streckung) und die Projektion nutzt ein seitenverhältnistreues, vertikal größeres Fenster (`face_bounds_x = -0.0879..0.0806`, `face_bounds_z = 1.5491..1.7887`; Augenabstand ca. 30 % kleiner). Hauttöne der 2D-Gesichtsfläche werden linear an die gebackene Körperhaut angepasst (`skin_match`, Ziel-sRGB `0.773/0.424/0.388`). Konturbasierte Gesichtsmaske (nur Haut + umschlossene Augen/Brauen/Lippen, kein Haar/Hintergrund/Rand) und Bereinigung der unscharfen rohen Gesichtszüge auf Hautton vor der Projektion. Lauf aus Run `53216885930` (`char-c07-trellis2-output/char15c_apose_raw.glb`): `--face-projection --face-crop 655,200,845,470` (Blend `0.92`), **15.000 Tris**, **6.469 Verts**, **1,90 m**, `Z_min = 0.0002 m`, `Char15F_BaseColor` **2048×2048** (2,51 MB GLB). Mund-Doppelung/„Bart“, heller Hautton und zu weiter Augenabstand sind im Vergleichsblatt weg.

## `D3D-BLEND-01` · `P1` · `OPEN` — Gesichts-Blendshapes & Mimik für `c01`/`c07`
- **Ziel-Dateien:** `tools/character_factory/face_blendshapes.py`, `tools/character_factory/test_face_blendshapes.py` (neu)
- Shape-Keys (A/E/I/O/U/M, Blinzeln, Lächeln, Brauen) für GLB-Morph-Target-Export erstellen & lokal testen.

## `D3D-PLANT-01` · `P0` · `OPEN` — 100 % CC0-Ersatz für `hero_cannabis_v1.glb` + Vorschau (`D-085`, kein CGTrader)
- **Ziel-Dateien:** `game_assets/runtime/plants/hero_cannabis_v1.glb`, `game_assets/runtime/plants/LICENSE.txt`, `tools/plant_factory/build_hero_plant.py`
- Baut die Hero-Pflanze **ausschließlich** aus `hemp_bs.blend` (CC0 1.0) + eigener prozeduraler Blender-Geometrie & eigener Comic-Textur neu (**KEIN** `sativa_plant_mods.blend` / CGTrader, damit das Repo `PUBLIC` bleibt!). Rendert Vorschaubilder für `seed_t1_04` (Keimling / Veg / Blüte) zur Nutzer-Abnahme (`REVIEW`) und stellt `LICENSE.txt` auf 100 % CC0 + Eigenleistung um.

## `D3D-PET-01` · `P2` · `OPEN` — Separates Quadruped-Rig für Wohnzimmer-Katze `c10_katze_orange`
- **Ziel-Dateien:** `game_assets/runtime/characters/c10_katze/` (neu), `tools/character_factory/rig_quadruped.py` (neu)
- **NIEMALS** durch das 22-Bone-Humanoid-Rig schicken! Eigenes einfaches Vierbeiner-Rig (`idle`, `walk`, `sleep`) für `S03_wohnzimmer`.
