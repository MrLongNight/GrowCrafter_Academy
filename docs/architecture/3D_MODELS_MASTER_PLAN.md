# 3D-Modelle Master-Plan — Charaktere/NPCs & Pflanzen

**Stand:** 01.01.2027 · **Meilensteine:** [`MILESTONES.md`](../implementation/MILESTONES.md) (`M3` Charaktere, `M1`/`M4` Pflanzen) · **Reserve:** [`BACKLOG.md`](../implementation/BACKLOG.md) · **Pflanzen-Spez:** [`PLANT_3D_TIMELAPSE_SPEC.md`](PLANT_3D_TIMELAPSE_SPEC.md) · **Charakter-Bestand:** [`CHAR-15-bestand.md`](../implementation/char/CHAR-15-bestand.md)

> **Ziel:** Keine Platzhalter oder hässlichen Übergangsmodelle im Spiel (`D-080`). Klare, überprüfbare Phasen `C1–C4` (3D-Charaktere & NPCs) und `P1–P4` (3D-Pflanzen) mit festen Performance-, Lizenz- und Sichtprüfungs-Gates.

---

## Teil A — 3D-Charaktere & NPCs (`C1–C4`)

### 1. Rollen-Mapping der 16 A-Pose-Quellen (`game_assets/source/characters/`)

| Quell-Datei / Ordner | Rolle / Szene | Pipeline-Status | Hinweis |
| --- | --- | --- | --- |
| `test/apose.png` | **Spieler (Avatar 1)** (`S03`, `S04`, Onboarding) | `c01_trellis2_v1.glb` **live** | Gesichts-Upgrade über `CHAR-15F` → `CHAR-15D` |
| `c02_handwerker_flanell` | **S01 Growshop** Verkäufer | Offen (`CHAR-25`) | Welle 1 NPC-Produktion |
| `c06_frau_weste_gartenschere` | **S02 Seedshop** Beraterin | Offen (`CHAR-25`) | Welle 1 NPC-Produktion |
| `c03_mann_beanie_jeansjacke` | **S08 Buddy Alex** (Mentor) | Offen (`CHAR-25`) | Welle 1 NPC-Produktion |
| `c07_frau_dutt_bomberjacke` | **Spieler / NPC** (2. Kaggle-Testrun) | `IN_PROGRESS` (`CHAR-15I`) | Prüft Multi-Charakter-Tauglichkeit der Pipeline |
| `c04`, `c05`, `c08`, `c09`, `c11`–`c16` | **Welle 2** (Avatare & Stadt-NPCs) | Offen (`CHAR-26`) | Erst nach erfolgreichem `C3`-Testrun |
| `c10_katze_orange` | **S03/S04 Katze** (Quadruped) | **Ausgeschlossen vom Humanoid-Rig** | **NIEMALS** durch das 22-Bone-Humanoid-Rig schicken |

### 2. Umsetzungsphasen (`C1–C4`)

| Phase | Fokus | Tasks | Abnahme-Gate |
| --- | --- | --- | --- |
| **`C1`** | **Face Quality Gate** — Frontalprojektion statt unscharfem KI-Gesicht | `c01` **abgenommen** (`CHAR-15F`/`15D`) → `CHAR-15E` (`P0 OPEN`, `/gca_fb_3d`) | 360°-Vergleichsbild + In-App-Screenshot + Nutzer-JA |
| **`C2`** | **Multi-GLB Runtime & NPC-LOD** — generische `characterId`-Auflösung, Cache, LOD | `CHAR-23` (`P0`), `CHAR-24` (`P0`), `CHAR-16` (`OPEN`) | **Max. 3 gleichzeitige 3D-Figuren pro Szene**, stabiler Frame-Cache |
| **`C3`** | **2. Testrun & Welle-1-Batch-Produktion** — `c07`, `c02`, `c06`, `c03` + Welle 2 | `CHAR-15I` (`REWORK`, `/gca_fb_3d`), `CHAR-15H` (`OPEN`), `CHAR-25` (`P1`), `CHAR-26` (`P1`) | `char-kaggle.yml` Report + polygon-/texturkonform (`14–16k` Tris) |
| **`C4`** | **Blendshapes, Mimik & EU-Lizenzhygiene** — saubere Release-Pipeline | `CHAR-15G` (`OPEN`), `CHAR-27` (`P2`), `CHAR-11` (`BLOCKED`, Lösch-JA) | Lizenz-Matrix vollständig, keine nicht-commercial-Artefakte |

### 3. Arbeitsteilung: GitHub/Kaggle GPU vs. Freebuff `/gca_fb_3d` (Blender 4.2.21 LTS lokal)
- **Kaggle T4 (`char-kaggle.yml`):** ausschließlich GPU-Rohgenerierung (`Image → Raw GLB`).
- **Freebuff Chat 3 (`/gca_fb_3d`, Cycles CPU lokal):** alle iterativen Blender-Schritte mit 15-Sek.-Feedback (`cleanup_and_compare.py` Face-Crop-Feinschliff, `rig_image_to_3d_glb.py`, Blendshapes, 3D-Pflanzen & später Quadruped-Rig `c10_katze_orange`).

---

## Teil B — 3D-Pflanzen (`P1–P4`)

### 1. Ist-Bestand (`game_assets/runtime/plants/`)

| Artefakt | Ist-Werte | Status |
| --- | --- | --- |
| `hero_cannabis_v1.glb` | `1.907 MB`, `17.706` Tris, `16` Bones, 3 Morph-Targets (`droop`, `taco_curl`, `bud_swell`), 3 Clips (`grow_cycle`, `circadian_breath`, `wind_sway`) | Im Repo, Demo-Ansicht im offenen Zelt aktiv |
| `plant_symptom_mask.webp` | Symptom-Maske für Verfärbung/Stress | Im Repo, noch nicht per Shader angebunden (`WORLD-06B`) |
| `game_assets/shaders/plant_comic.fmat` | Comic-Shader-Material | Im Repo, noch ungebunden (`WORLD-06B`) |
| `LICENSE.txt` | Alt-Verweis auf `sativa_plant_mods.blend` (CGTrader) | **Verworfen per `D-085` → 100 % CC0 (`hemp_bs.blend` + Eigenleistung) in `D3D-PLANT-01`** |

### 2. Umsetzungsphasen (`P1–P4`, Zielarchitektur: [`PLANT_3D_TECHNIK_KONZEPT_V7.md`](PLANT_3D_TECHNIK_KONZEPT_V7.md))

| Phase | Fokus | Tasks | Abnahme-Gate |
| --- | --- | --- | --- |
| **`P1`** | **Android-GPU-Abnahme & Demo-Zugang** — sicherstellen, dass 3D-Pflanze im echten APK rendert | `DEV-05` (`REVIEW`), `PLANT-01` (`P0`) | Screenshot im echten Android-APK (`[ci:android=05_s04_grow_room]`) |
| **`P2`** | **Comic-Shader & Technik-Spike (`V7` B7 / Tor G3)** — `plant_comic.fmat` + `plant_symptom_mask.webp` | `WLD-PLANT-05` (`P0`), `WORLD-06B` | Android-Spike bestanden (Instancing vs. Merged-Mesh-Fallback) |
| **`P3`** | **100 % CC0-Baukasten & Bauplan (`D-085`)** — `hemp_bs.blend` + eigene prozedurale Teile | `D3D-PLANT-01` (`P0`), `D3D-PLANT-02` (`P1`), `ENG-PLANT-01` (`P1`), `PLANT-02`, `PLANT-03` | 3 Töpfe bodennah ohne Clipping; 0 % CGTrader; Repo bleibt `PUBLIC` |
| **`P4`** | **360°-Diagnose, Trichom-Erntecheck & CC0-Lizenz-Abschluss** | `PLANT-04` (`P1`), `D3D-PLANT-01` (`LICENSE.txt`) | Lupen-/Trichom-Ansicht nutzbar; 100 % CC0-/Eigenleistungs-Nachweis |

---

## Verbindliche Guardrails
- **Keine Platzhalter-Regression:** Keine `Icons.person`- oder alten 3D-Modelle während des Ladens einblitzen (`FlutterSceneCharacterView`).
- **Performance-Budget:** Max. **3 gleichzeitige 3D-Figuren pro Szene**; Pflanzen-GLB ≤ **2,5 MB**.
- **Lizenz-Pflicht:** Jedes Runtime-GLB braucht einen dokumentierten Eintrag in `LICENSE.txt` vor Play-Store-Release 1.0.
