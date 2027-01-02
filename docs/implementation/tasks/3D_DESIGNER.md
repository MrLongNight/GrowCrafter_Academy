# Lane `3D_DESIGNER` — Freebuff Chat 3 (Blender 4.2.21 LTS lokal, `D-082`)

> **Owner:** Freebuff `/gca_fb_3d` (`~/.local/bin/blender`, Cycles CPU, kein EEVEE).
> **ID-Schema:** `D3D-<BEREICH>-<NR>` (`RIG`, `FACE`, `BLEND`, `CHAR`, `PLANT`, `PET`).
> **Hinweis:** ChatGPT `/gca_cgpt_world` liest diese Datei **NICHT**! Keine PRs, direkt auf `main`.

## `D3D-RIG-01` · `P0` · `OPEN` — Rig & Integration `c01_spieler_hoodie` ins Spiel (`ehem. CHAR-15E`)
- **Ziel-Dateien:** `game_assets/runtime/characters/C01_textured/c01_trellis2_v1.glb` (ersetzen), optional `lib/game/character/glb_character_model.dart` (nur falls Clip-Alias nötig)
- Nutzer-`JA` für `c01` liegt vor (Run `53216855790`, Artifact `char-clean-c01_spieler_hoodie/c01_spieler_hoodie_clean.glb`). Lokal in `/gca_fb_3d` mit `tools/character_factory/rig_image_to_3d_glb.py` riggen (22 `DEF-*`-Bones, 21 CC0-UAL-Clips, **projizierte `2048×2048` `Char15F_BaseColor`-Textur erhalten!**), QA-Renders prüfen und mit `[D3D-RIG-01] [ci:android=05_s04_grow_room]` direkt auf `main` committen.

## `D3D-FACE-01` · `P0` · `REWORK` — `c07_frau_dutt_bomberjacke` Gesicht ohne Dutt/„Bart“ neu projizieren (`ehem. CHAR-15I`)
- **Ziel-Dateien:** `tools/character_factory/cleanup_and_compare.py` (nur falls nötig), neues Vergleichsblatt `c07_frau_dutt_bomberjacke_comparison_sheet.png`
- Roh-GLB liegt in Run `53216885930` (`char-c07-trellis2-output/char15c_apose_raw.glb`, 0 s GPU). Lokal mit `--face-projection --face-crop 655,265,845,455` (ohne Dutt!) feinjustieren, bis die Mund-Doppelung („Bart“) verschwunden ist; Vergleichsblatt zeigen und auf `REVIEW` setzen.

## `D3D-BLEND-01` · `P1` · `OPEN` — Gesichts-Blendshapes & Mimik für `c01`/`c07`
- **Ziel-Dateien:** `tools/character_factory/face_blendshapes.py`, `tools/character_factory/test_face_blendshapes.py` (neu)
- Shape-Keys (A/E/I/O/U/M, Blinzeln, Lächeln, Brauen) für GLB-Morph-Target-Export erstellen & lokal testen.

## `D3D-PLANT-01` · `P0` · `OPEN` — 100 % CC0-Ersatz für `hero_cannabis_v1.glb` + Vorschau (`D-085`, kein CGTrader)
- **Ziel-Dateien:** `game_assets/runtime/plants/hero_cannabis_v1.glb`, `game_assets/runtime/plants/LICENSE.txt`, `tools/plant_factory/build_hero_plant.py`
- Baut die Hero-Pflanze **ausschließlich** aus `hemp_bs.blend` (CC0 1.0) + eigener prozeduraler Blender-Geometrie & eigener Comic-Textur neu (**KEIN** `sativa_plant_mods.blend` / CGTrader, damit das Repo `PUBLIC` bleibt!). Rendert Vorschaubilder für `seed_t1_04` (Keimling / Veg / Blüte) zur Nutzer-Abnahme (`REVIEW`) und stellt `LICENSE.txt` auf 100 % CC0 + Eigenleistung um.

## `D3D-PET-01` · `P2` · `OPEN` — Separates Quadruped-Rig für Wohnzimmer-Katze `c10_katze_orange`
- **Ziel-Dateien:** `game_assets/runtime/characters/c10_katze/` (neu), `tools/character_factory/rig_quadruped.py` (neu)
- **NIEMALS** durch das 22-Bone-Humanoid-Rig schicken! Eigenes einfaches Vierbeiner-Rig (`idle`, `walk`, `sleep`) für `S03_wohnzimmer`.
