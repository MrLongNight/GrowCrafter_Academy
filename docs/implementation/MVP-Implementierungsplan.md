# GrowCrafter Academy — Stufenplan bis Play Store 1.0

**Stand:** 29.12.2026 · **Tasks:** [`TASKS.md`](TASKS.md) → [`tasks/`](tasks/)

> **Ziel:** Spielbares **2D-Adult-Comic-Lernspiel** (16:9, DE/EN, Life-Sim-Gefühl, **0 % Pay-to-Win**) — nichts wird gestrichen, sondern in klaren Stufen umgesetzt.

## Leitplanken
- **Daten:** `skill_tree.json`, `growshop_catalog.json`, `seedshop_catalog.json`, `growshop_equipment_mapping.json`. Kerntracks **T1, T8 (ohne Klone vor Legal-Review), T9**.
- **3D im echten Growzelt (`D-074`):** `flutter_scene: ^0.25.0` bleibt im Hauptspiel. Die 3 CC0-Hero-GLB-Pflanzen (`hemp_bs`, `sativa_plant_mods`, `sativa_plant_fixed`) werden direkt im bestehenden 2D-Growzelt (`TentInteriorStage`) getestet, optimiert und behalten (`DEV-05` → `ASSETS-05` → `WORLD-06`).
- **Szenen-Pipeline (`D-073`):** `ASSETS-08` (3-Dateien-Importer, gemeinsamer Maßstab, `bottom_center`, Renderer-Padding raus), erst `S01` abnehmen.
- **Schlanker Workflow (`D-075`):** Keine Extra-Steuerungsdateien, keine Pflichtformulare. Jeder Spezialist liest nur seine `tasks/<LANE>.md` und den Code. Löschungen, Recht/Lizenzen, Optik-Abnahmen und Release nur mit Nutzer-`JA`.

## 5 Stufen bis 1.0 (und Ausbau)
| Stufe | Fokus | Kern-Tasks |
| --- | --- | --- |
| **Stufe 1** | Fundament & 3D-Pflanzen im echten Growzelt | `DEV-07`, `DEV-05`, `ASSETS-08`, `ASSETS-05`, `WORLD-06` |
| **Stufe 2** | Spielbarer Kern-Loop (T1 → Kauf → Grow → Ernte → Curing → Entsorgung) | `GAME-05`, `GAME-07`, `CONTENT-01/02`, `WORLD-03` (`S10`), `GAME-09` |
| **Stufe 3** | Voller Lerninhalt T1/T8/T9 (DE+EN), Audio & TTS | `CONTENT-03/04/05`, `AUDIO-01/02/04/05`, `AUDIO-03` (`qwen3-tts`) |
| **Stufe 4** | Kosmetik-IAP-Flag, Release-Signing `.aab`, Größe & Recht | `GAME-08` (`kEnableCosmeticIap`), `DEV-09`, `DEV-11`, `DEV-12` |
| **Stufe 5** | Closed Test & Play Store 1.0 + Ausbau | `S07`, `S09`, `T2–T7`, Klone nach Legal-Review (`D-065`) |

## Aktueller Ist-Stand (29.12.2026)
- **Content:** 1 DE-Datei (`seeds_genetics.md`, `needsReview`), 0 EN-Dateien.
- **Simulation:** `GAME-01`-Todesraten ok (`perfect` 9,5 %, `solid` 11,5 %, `neglect` 100 %); `GAME-05`-Fix (`9f67c537`) im Code, 200-Seed-Lauf offen.
- **Szenen/Audio:** ~86 MB Roh-Assets (`runtime` 42 MB, `equipment/frames` 20 MB, `S10` 11 MB, `audio` 13 MB); 3 Hero-GLBs aus `CHAR-07` geprüft (`hemp_bs` 1,3 MB geriggt, `sativa_plant_mods` 2,4 MB, `sativa_plant_fixed` 3,9 MB).
