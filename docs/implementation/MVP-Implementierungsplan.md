# GrowCrafter Academy — Projektplanung (Master-Überblick)

**Stand:** 26.12.2026 · **Task-Steuerung:** [`TASKS.md`](TASKS.md) → eigene Datei pro Lane unter [`tasks/`](tasks/)

> **Ziel:** Ein spielbares **2D-Adult-Comic-Lernspiel** im 16:9-Querformat (DE/EN, echtes Life-Sim-Gefühl, **0 % Pay-to-Win**, rein kosmetische IAPs) — reif für den **Google Play Store Release 1.0**.

---

## 1. Verbindliche Leitplanken
- **Datenmodell:** `skill_tree.json`, `growshop_catalog.json`, `seedshop_catalog.json`, `growshop_equipment_mapping.json`. MVP-Kerntracks: **T1** (Erde & Indoor), **T8** (Genetik/Samen, ohne Klone), **T9** (Ernte/Trocknung/Curing).
- **Stil & Format:** 16:9-Querformat (Hochformat nur eBook-Lesemodus). 2D-Adult-Comic (`#3B2A20` Outlines, Cel-Shading). 3D-Toon-Charakter auf Quaternius-CC0-Basis im 2D-Ligne-Claire-Stil (`Modular3DCharacterSprite`).
- **Realismus:** Pflanzenstatus nur im geöffneten Zelt; Fernwerte/Alarme nur mit Smart-Grow-Controller (`GrowLink`).
- **Workflow:** Direkt auf `main`, **keine PRs**, 1 gesammelter Commit mit `[<TASK-ID>]` pro Task. ChatGPT hat **keine lokale Flutter/Dart-CLI** — Tests/Format/Analyze prüft GitHub CI / Antigravity. Erledigte Tasks (`DONE (QM)`) werden aus den Lane-Dateien gelöscht.

---

## 2. Status der 9 Säulen bis Play Store 1.0

| # | Säule | Stand | Vorhanden | Offen |
| --- | --- | --- | --- | --- |
| **1** | **Core Gameplay, Simulation & Balance** | ~80 % | Simulation, Shops, `InteractionController`, Smart-Monitor, 3-Modi-Steuerung; Balance-Fix `GAME-01` in CI | `GAME-01` (QM), `GAME-02` (Economy-Balance), `GAME-03` (First-5-Minutes-Onboarding), Game-Feel-Feinschliff |
| **2** | **Welt, Szenen & Animationen** | ~75 % | S01 auf 100 %, S02 datengetrieben + Offers-Sheet, 514 Equipment-Frames im Shop/Zelt, `S10` (133 WebP) + `S08`-Layout, Layer-CI + Goldens | `WORLD-02` (QM), `WORLD-01` (S02-Feinschliff), `WORLD-03` (`S10` anbinden), `ASSETS-01` (`out_sh_t3_02`), `ASSETS-02` (Import-Gates) |
| **3** | **Charakter, Steuerung & Kleiderschrank** | ~95 % | Quaternius-CC0 + 2D-Ligne-Claire, 30 retargetete UAL-Animationen, weiches Drehen + Zielindikator, Kleiderschrank (36 Items, 5 Badges, 2 IAP-Vorschauen) | `CHAR-02` (QM), `CHAR-03` (Touch/Kleiderschrank-Feinschliff), `DEV-02` (2D-C01-Altlasten entfernen) |
| **4** | **Sound Design, SFX, Ambience & Musik** | ~45 % | 139-Cue-Bedarfsmatrix, RMS-/Footstep-/Harvest-Fixes, 58/58 WAVs inventarisiert + CC0-Lizenzbelege vendort | `AUDIO-01` (QA-OGGs + Matrix), `AUDIO-02` (fehlende P0-Cues + gebündelte Hörproben) |
| **5** | **NPC-Dialoge & TTS-Voices** | ~55 % | `VOICE_LINE_CATALOG.md`, natives `qwen3-tts`-Backend (`--emotion`, `--rate`, `--volume`, `--steer-weight`, Inline-Tags), Benchmark `#180` | Optionaler nativer Benchmark-Lauf & Entscheidung v1.0 vs. v1.1 |
| **6** | **Lerninhalte & Prüfungen (T1, T8, T9)** | ~15 % | Code 95 % (`AcademyScreen`, `CourseContentLoader`, `ExamEngine`) | **Größter MVP-Blocker (Nutzer/Gemini):** DE/EN-Kurstexte (erst 1 DE-Datei), Fragenpools (`0`), Medien |
| **7** | **Spielspaß, UX & faire Monetarisierung** | ~25 % | 2 kosmetische `iapPack`-Vorschauen + Dev-Toggle | Guided First Grow (`GAME-03`), Humor/Meilensteine, finales Cosmetic-Pack-Konzept, **Google Play Billing** |
| **8** | **Technik, CI, E2E & Stabilität** | ~82 % | Gestaffelte CI (Schicht 0–3), Golden-Diffs, Android-E2E-Workflow, `tool/check.dart`, APK-Build | `DEV-01` (QM), `DEV-02` (Altlasten), `DEV-03` (`s04_grow_room_open`), App-Größe/PAD, Crash-Reporting, Backup/Restore, `SEC-06` (`Pillow > 13.0.0`) |
| **9** | **Google Play Store Release & Rechtliches** | ~15 % | Age-Gate, Legal-Notice, KCanG-Basis, WCAG-AA-Tests | Cannabis-Policy & IARC/USK 18+, **Closed Testing (12 Tester × 14 Tage)**, `.aab` + Play App Signing, Datenschutz/Data-Safety/Impressum, Store-Grafiken & Texte (DE/EN), DE-Gewerbe/Steuer vor IAP |

---

## 3. Phasen bis Release 1.0
1. **Phase 1 — Spielbarer Kern-Loop am Handy:** `DEV-01`, `GAME-01`, `WORLD-01`, `WORLD-02`, `AUDIO-01`/`02` + erste Ladung Pflanzenwachstums-Sprites & T1-Kursinhalte.
2. **Phase 2 — Kompletter MVP-Inhalt:** `ASSETS-01`/`02`, `WORLD-03` (`S10`), `DEV-02`/`03`, `GAME-02`/`03`, `CHAR-02`/`03`, Tracks T8/T9 + fehlende Gemini-Grafiken, TTS-Entscheidung.
3. **Phase 3 — Monetarisierung & Store-Vorbereitung:** Play Billing, `.aab`/Signing, App-Größen-Check (PAD), Crash-Reporting, Recht/DSGVO, Store-Listing.
4. **Phase 4 — Closed Testing (Pflicht):** Mind. 12 Opt-in-Tester × 14 Tage durchgehend, Feedback einarbeiten.
5. **Phase 5 — Release 1.0 & v1.1+:** Rollout (DE/AT/CH zuerst); später `S07_balkon`, T2–T7, Seminare, weitere Charaktere & ggf. volle TTS-Vertonung.

---

## 4. Offene Nutzer-Lieferungen *(Hörproben sind KEINE Blocker)*
- **P0 · Kurse & Fragenpools (Gemini):** DE/EN für **T1, T8, T9** nach `game_assets/runtime/content/`.
- **P1 · Fehlende Grafiken (Gemini):** Pflanzenwachstums-Sequenzen (`sprites/pflanzen/`), Ernte/UI, `S09_job_lager`-Bilder, 21 `sem*`-Equipment-Sheets, 9 `clone_*`-Sheets, lesbare Dateinamen für `seedshop_products` & `S07_balkon`.
- **Optional · Probehören:** Gebündelte Audio-Sammelprobe pro Szene/Kategorie · TTS-Benchmark `#180` bzw. nativer `qwen3-tts`-Lauf (`confirm_generation=true`).
