# Lane `3D_DESIGNER` — Freebuff Chat 3 (Blender 4.2.21 LTS lokal, `D-082`)

> **Owner:** Freebuff `/gca_fb_3d` (`~/.local/bin/blender`, Cycles CPU, kein EEVEE).
> **ID-Schema:** `D3D-<BEREICH>-<NR>` (`RIG`, `FACE`, `BLEND`, `CHAR`, `PLANT`, `PET`).
> **Hinweis:** ChatGPT `/gca_cgpt_world` liest diese Datei **NICHT**! Keine PRs, direkt auf `main`.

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
