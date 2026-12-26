# GrowCrafter Academy — Master-Roadmap v7 (bis Google Play Store Release 1.0)

**Stand:** 25.12.2026 · **Planung:** diese Datei · **Arbeitsvorrat & QM-Board:** [`TASKS.md`](TASKS.md)

> **Produktziel:** Ein liebevolles, spielbares **2D-Adult-Comic-Lernspiel** im 16:9-Querformat, das Spielspaß (echtes Life-Sim-Gefühl statt trockener App), fundiertes Grow-Wissen (DE/EN) und **faire, rein kosmetische In-App-Käufe (0 % Pay-to-Win)** verbindet — sauber vorbereitet bis zur Veröffentlichung im Google Play Store.
>
> **Arbeitsprinzip (Solo-Projekt, iterativ):** Details zu Steuerung, Sound-Design, Dialogen, Humor, Balance und Monetarisierung werden nicht starr am Reißbrett eingefroren, sondern über echte Spieltests auf dem Handy und späteres Beta-Feedback Schritt für Schritt verfeinert. Diese Roadmap bildet das **vollständige Gesamtbild** ab, damit kein wichtiges Thema (weder im Spiel noch für den Play Store) übersehen wird.

---

## 1. Verbindliche Leitplanken (Architektur & Stil)

- **Datenmodell:** Ausschließlich das große Datenmodell (`skill_tree.json`, `growshop_catalog.json`, `seedshop_catalog.json`, `growshop_equipment_mapping.json`). MVP-Kerntracks: **T1** (Erde & Indoor), **T8** (Genetik/Samen, ohne Klone), **T9** (Ernte/Trocknung/Curing).
- **Game-First & 16:9-Querformat:** Primärer Einstieg über die Spielwelt (`CityMapScreen` / begehbare Szenen). Querformat durchgehend; Hochformat nur im schriftlichen eBook-Lesemodus (`AcademyScreen`).
- **Einheitlicher 2D-Adult-Comic-Stil:** `lib/ui/comic/` + `ASSET_SPEC.md` (`#3B2A20` Outlines, Cel-Shading, warmes Papier-Beige, WCAG AA). Alle neuen Bild-Assets & Kursinhalte liefert der Nutzer via Gemini.
- **3D-Toon-Charakter (Standard):** `Modular3DCharacterSprite` auf Quaternius-CC0-Basis im 2D-Ligne-Claire-Stil (reiner Dart-GLB-Renderer via `CustomPainter`/`Canvas.drawVertices`, keine PlatformView, Impeller-/Test-sicher) löst das alte 2D-C01-Rig vollständig ab.
- **Realismus-Regel:** Pflanzenstatus nur sichtbar im geöffneten Zelt — Fernwerte & Warn-Benachrichtigungen nur bei passendem Smart-Grow-Controller im Inventar (`GrowLink`).
- **Workflow & Delegation:** Direkt auf `main` (keine PRs). In [`TASKS.md`](TASKS.md) liegt pro Spezialisten-Lane (`DEV`, `GAME`, `WORLD`, `ASSETS`, `AUDIO`, `CHAR`) ein **Arbeitsvorrat mit eindeutigen Task-IDs** (`[DEV-01]`, `[GAME-01]` …). Spezialisten committen mit `[<TASK-ID>]` im Commit-Titel (1 Commit pro Task); **nur Antigravity** setzt nach QM-Prüfung `DONE (QM)` oder `REWORK`.
- **S01-Referenz-Gate (Szenen-Pipeline):** `S01_growshop` ist auf 100 % und `S01_PIPELINE_FINDINGS.md` liegt vor. Die Befunde werden als harte Import-Gates in `tool/assets/**` überführt (`ASSETS-02`), damit S02–S10 ohne manuelle Nacharbeit laufen.

---

## 2. Die 9 kompletten Säulen bis Play-Store-Release 1.0

| # | Säule | Stand | Schon da | Was noch offen ist / im Verlauf definiert wird |
| --- | --- | --- | --- | --- |
| **1** | **Core Gameplay, Simulation, Automatisierung & Click-2-Action** | ~75 % | Simulation, DMI-Shops, `InteractionController`, Smart-Monitor/GrowLink, 3-Modi-Steuerung | **Simulations-Balance (`GAME-01`)** (aktuell 71 % Todesrate bei `perfect` → ≤ 10 %), **Economy-Balance (`GAME-02`)**, **First-5-Minutes-Onboarding (`GAME-03`)**, Click-2-Action- & Automatisierungs-Game-Feel. |
| **2** | **Welt, Szenen & lebendige Szenen-Animationen** | ~72 % | S01 auf 100 %, S02 datengetrieben + Offers-Sheet, 128 Equipment-Sheets → 514 WebP-Frames im Shop/Zelt verdrahtet, `S10_entsorgung` (133 WebP) + `S08`-Layout importiert | **S02-Screenshot-Spinner fixen (`DEV-01`) & visuell prüfen (`WORLD-01`)**, `out_sh_t3_02` nachkeyen (`ASSETS-01`), S01-Findings in Import-Skripte (`ASSETS-02`), S03/S04/S08-Feinschliff (`WORLD-02`), `S10` anbinden (`WORLD-03`). **Nutzer-Grafiken offen:** Pflanzenwachstum (`0`), Ernte/UI, `S09_job_lager`, 21 `sem*`, 9 `clone_*`, Dateinamen für `seedshop_products` & `S07`. |
| **3** | **Charakter, Steuerung & Kleiderschrank** | ~92 % | Quaternius-CC0-Modelle im 2D-Ligne-Claire-Stil, GLB-Cache, `CharacterDesignerScreen` (36 Items, 5 Badges, 2 IAP-Packs), 3-Modi-Steuerung + 3D-Yaw | **Steuerungs- & Pose-Feinschliff (`CHAR-01`)** anhand Stage-A-Screenshots + Handy-Playtest, **2D-C01-Altlasten entfernen (`DEV-02`)**. Später (v1.1+): weitere Charaktere. |
| **4** | **Sound Design, SFX, Ambience & Musik** | ~40 % | 139-Cue-Bedarfsmatrix (S01–S10 + City-Map + Global), Audio-Technik-Fixes (RMS, Footsteps, Harvest), 58 vorsortierte WAV-Kandidaten | **58 Kandidaten final prüfen (`AUDIO-01`)**, fehlende P0-Cue-Familien beschaffen (`AUDIO-02`, Download zuerst, Plan B nur begründet), gebündelte Sammel-Hörproben pro Szene/Kategorie (keine Blocker). |
| **5** | **NPC-Dialoge & TTS-Voices** | ~55 % *(Technik 90 %, Konzept 70 %)* | `VOICE_LINE_CATALOG.md` (Spielmomente + Varianten), natives `gabriele-mastrapasqua/qwen3-tts`-Backend (`--emotion`, `--rate`, `--volume`, `--steer-weight`, Inline-Tags), Benchmark `#180` | Optionaler nativer Benchmark-Lauf (`confirm_generation=true`) & Hörprüfung; danach finale Auslieferungs-Entscheidung (Opus/OGG, v1.0 vs. v1.1). |
| **6** | **Lerninhalte, Akademie & Prüfungen (T1, T8, T9)** | ~15 % *(Code 95 %, Inhalte ~5 %)* | `AcademyScreen`, `CourseContentLoader`, `ExamEngine`, `skill_tree.json` | **Größter MVP-Inhalts-Blocker (Nutzer/Gemini):** DE/EN-Kurstexte (aktuell erst 1 DE-Markdown, 0 EN), Prüfungs-Fragenpools (`0` in Runtime), Lernmedien. |
| **7** | **Spielspaß, UX-Polish & faire Monetarisierung (IAP)** | ~25 % | 2 kosmetische `iapPack`-Vorschauen + `wardrobeEntitlementProvider` (Dev-Toggle) | **Guided First Grow (`GAME-03`)**, Humor & Meilensteine, **Monetarisierungs-Feinkonzept** (faire Cosmetic-/Supporter-Packs), **Google Play Billing** (Kauf, Restore, Testkäufe). |
| **8** | **Technik, App-Größe, Stabilität & Playtesting** | ~75 % | 648+ Tests, Stage-A-Screenshot-CI (`dev-capture-screenshots.yml`), `tool/check.dart`, CI-APK-Build (~100 MB) | **Screenshot-Harness härten (`DEV-01`, `DEV-03`)**, **Altlasten & CI-Concurrency (`DEV-02`)**, App-Größe/Play Asset Delivery prüfen, Crash-Reporting, Backup/Restore-CI, Geräte-Playtests, `SEC-06` (`Pillow > 13.0.0`). |
| **9** | **Google Play Store Release, Policy & Rechtliches** | ~15 % | Age-Gate, Legal-Notice, KCanG-Basisregeln, WCAG-AA-Tests | **Cannabis-Policy & IARC/USK 18+**, **Closed-Testing-Pflicht (12 Tester × 14 Tage)**, `.aab`-Release-Build + Play App Signing, Datenschutzerklärung/Data-Safety/Impressum, Store-Grafiken & Texte (DE/EN); vor IAP-Einnahmen Händlerprofil & DE-Gewerbe/Steuer klären. |

---

## 3. Grobe Roadmap in 5 Phasen (bis Veröffentlichung)

### Phase 1 — Spielbarer Kern-Loop auf dem eigenen Handy *(Fokus: sofort anspielbar & spaßig)*
- **P0 Code (Arbeitsvorrat):** `DEV-01` (Screenshot-Harness/S02-Ladebug), `GAME-01` (Simulations-Balance 71 % → ≤ 10 %), `WORLD-01` (S02-Feinschliff), `AUDIO-01`/`AUDIO-02` (P0-Sounds).
- **P0 Content/Assets (Nutzer/Gemini):** Erste Ladung Pflanzenwachstums-Sprites + Track-T1-Kursinhalte & Fragen.
- **P0 Playtest (Nutzer):** Anspielen der aktuellen APK am Smartphone → Steuerung (`CHAR-01`), Lesbarkeit & Spieltempo nachschärfen.

### Phase 2 — Kompletter MVP-Inhalt, lebendige Welt & Atmosphäre
- **Szenen & Pipeline:** `ASSETS-01` (`out_sh_t3_02`), `ASSETS-02` (Import-Gates), `WORLD-02` (S03/S04/S08), `WORLD-03` (`S10_entsorgung`), `DEV-02` (C01-Altlasten), `DEV-03` (`s04_grow_room_open`).
- **Core-Loop & Inhalte:** `GAME-02` (Economy), `GAME-03` (Guided First Grow), Kerntracks **T8 & T9** (DE/EN) + fehlende MVP-Grafiken (`S09`, `sem*`, `clone_*`, `seedshop`/`S07`-Dateinamen).
- **TTS-Entscheidung:** Auf Basis Hörprüfung festlegen, ob Voices in v1.0 oder v1.1 kommen.

### Phase 3 — Monetarisierung, Stabilität & Store-Vorbereitung
- **Faire IAPs:** Cosmetic-/Supporter-Packs + **Google Play Billing** (Kauf, Restore, Testkonten).
- **Technik & Größe:** `.aab`-Release-Build + Upload-Keystore/Play App Signing, App-Größen-Check (ggf. Play Asset Delivery), Crash-Reporting, Backup/Restore-CI, Geräte-Performance-Check.
- **Recht & Store-Listing:** Datenschutzerklärung (URL), Impressum, Play Data-Safety, IARC/USK 18+, Cannabis-Policy-Prüfung, Store-Grafiken & Texte (DE/EN); bei IAP-Einnahmen Händlerprofil & DE-Gewerbe/Steuer klären.

### Phase 4 — Google Play Closed Testing *(Pflicht-Gate)*
- **Mind. 12 Tester über 14 Tage durchgehend** im Google Play Closed Track; Feedback sammeln & nachpolieren.

### Phase 5 — Google Play Release 1.0 & Post-Launch (v1.1+)
- Gestaffelter Rollout (DE/AT/CH zuerst), Crash-/Bewertungs-Monitoring.
- **Post-Launch (v1.1+):** `S07_balkon`, Tracks T2–T7 & Seminare, weitere Charaktere & Cosmetic-Packs, ggf. volle TTS-Vertonung.

---

## 4. Aktiver Arbeitsmodus (Spezialisten + Antigravity)

- **Planung (diese Datei):** Grobe Roadmap, Entscheidungen, Prioritäten.
- **Arbeitsvorrat & QM-Board ([`TASKS.md`](TASKS.md)):** Mehrere priorisierte Aufgaben pro Spezialisten-Lane (`DEV`, `GAME`, `WORLD`, `ASSETS`, `AUDIO`, `CHAR`), jeweils mit fester Task-ID (`[DEV-01]`, `[GAME-01]` …).
- **Verlässlicher Abschluss-Handshake:** Spezialisten committen direkt auf `main` mit **`[<TASK-ID>]`** im Commit-Titel (1 Commit pro Task) und setzen optional `READY_FOR_QM`. **Ausschließlich Antigravity** prüft auf Abruf alle neuen Commits/Task-IDs (Code, Tests, CI, Screenshots) und setzt `DONE (QM)` oder `REWORK`.

---

## 5. Kurzjournal — belegte Meilensteine

| Datum | Bereich | Meilenstein | Nachweis |
| --- | --- | --- | --- |
| 21.12.2026 | WORLD / S01 | Datengetriebenes S01-Growshop-Layout & erste grüne Android-APK | `636e94d`, Run `50850381066` |
| 23.12.2026 | QA / CI / Hygiene | 51 Flutter-Tests + S01-Timeout + 85 Guardrail-Verstöße behoben; `old_assets` (260 MB) bereinigt; Blender 4.2.21 lokal eingerichtet | `205e4e9`, `79127ac`, `1f7fd88` |
| 23.12.2026 | Runde 1 | GLB-Cache/Cel-Shading, `InteractionController`, S08 spielbar, Basis-Audio-Matrix, TTS-Benchmark `#180` (37/37 Clips) | `95e6bab`, `4b2ece5`, `cdfb003`, `778e852` |
| 24.12.2026 | Runde 2 + Assets | S01 auf 100 % + `S01_PIPELINE_FINDINGS.md`, 139-Cue-Audio-Matrix, Audio-RMS/Harvest/Footstep-Fixes, Voice-Katalog + natives `qwen3-tts`, 128 Equipment-Sheets → 514 WebP-Frames im Shop/Zelt verdrahtet, `S10` (133 WebP) + `S08`-Layout importiert | `05a8129`, `f5fbe8f`, `7ade01c`, `378fa1f`, `f5db0d6`, `dec6054`, `d8d1632` |
| 25.12.2026 | CHAR / S02 / Visual-CI | Quaternius-CC0-Charaktere im 2D-Ligne-Claire-Stil, S01 Bottom-Edge-Alignment, S02 datengetriebenes Layout + Offers-Sheet, Stage-A-Screenshot-CI (`DEV · Build Pipeline` grün), Audio-WAVs auf 58 Kandidaten ausgedünnt | `3c350a7`, `49b08a3`, `abd86ff`, `8286357`, `ce08e7e`, Run `51844112114` |
| 26.12.2026 | CHAR / AUDIO | Quaternius CC0 Universal Animation Library (30 retargetete Clips in `modular_humanoid_v1.glb`), weiche Drehung + Laufziel-Indikator (`CHAR-01`), Metadata-/Provenienz-Audit der 58 WAV-Kandidaten | `90d7d52c`, `739a9be9`, `0025b7f0`, `f79d9648`, `cdecbad8`, Run `51869895114` |
