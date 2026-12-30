# GrowCrafter Academy — Stufenplan bis Play Store 1.0

**Stand:** 30.12.2026 · **Tasks:** [`TASKS.md`](TASKS.md) → [`tasks/`](tasks/)

> **Ziel:** Spielbares **2D-Adult-Comic-Lernspiel** (16:9, DE/EN, Life-Sim-Gefühl, **0 % Pay-to-Win**) — nichts wird gestrichen, sondern in klaren Stufen umgesetzt.

## Leitplanken
- **Daten:** `skill_tree.json`, `growshop_catalog.json`, `seedshop_catalog.json`, `growshop_equipment_mapping.json`. Kerntracks **T1, T8 (ohne Klone vor Legal-Review), T9**. XP-Werte fest aus `skill_tree.json` (**`+60 XP`** Teilprüfung / **`+250 XP`** Abschlussprüfung).
- **Kurs-Architektur (Single Source of Truth):** Pro Kursbaustein existiert genau **eine** kanonische Basisdatei — daraus werden **eBook** (Markdown + SVG/WebP), **Podcast „Weedify“** und **Video „WeedTube“** inhaltsgleich abgeleitet (PDF nur optional als Workflow-Export, sonst ganz ohne PDF).
- **3D im echten Growzelt (`D-074`, `PLANT_3D_TIMELAPSE_SPEC.md`):** `flutter_scene: ^0.25.0` (`^0.25.1` Ziel) bleibt im Hauptspiel. `ASSETS-05` (`hero_cannabis_v1.glb` + WebP-Maske) ist erledigt, `GAME-12` (`PlantVisualParams`) und `WORLD-06` (`Plant3DTentOverlay` + lazy-init Fallback) sind implementiert; offen sind `DEV-05` (Android-GPU-Abnahme) und `WORLD-12` (360°-Lupe).
- **3D-Charakter (`CHAR.md`):** `CHAR-15A/B/C` sind **erledigt** (Kaggle `GPU T4 x2` + native ComfyUI `TRELLIS.2` ohne `nvdiffrast`, 322 s, 10,06 GiB VRAM). 10 A-Pose-Vorlagen liegen im Repo. Offen: `CHAR-15F` (GitHub-Blender-Gesichtskorrektur, 0 s GPU), `CHAR-15I` (Parameter-Tuning + 2. Testlauf `c07_frau_dutt_bomberjacke`), `CHAR-15G/H` (Blendshapes, Batch/Dual-T4), `CHAR-15E` (Rig/Animation nach Gesichts-OK). `CHAR-15J` (Nano Banana 3 via `GITHUB2GEMINI_API_KEY`) geparkt bis API-Guthaben verfügbar.
- **Szenen-Pipeline (`D-073`):** `ASSETS-08` (Schema-2.0-Manifest, `physical_dimensions_m`, `resolveVisibleSpriteBox`, Überlappungswarnungen) und `WORLD-11` (Scene Inspector inkl. Outline, D-Pad, Touch-Drag) sind **erledigt**. Fokus jetzt auf spielbarer Szenen-Verdrahtung (`WORLD-13/14/15` + `WORLD-01`).
- **Seedshop (`S02`):** Separates Gebäude mit **3 Subszenen**: (1) Tresen, (2) Blick Mutterpflanzenraum von außen, (3) Mutterpflanzenraum innen (`WORLD-01`). Wohnzimmer (`S03`) hat Türen zu Schlafzimmer (`S04`) und Balkon (`S07`); `S04` und `S07` sind keine eigenen Gebäude auf der Stadtkarte.
- **Schlanker Batch-Workflow (`D-075`):** 3 Haupt-Lanes (`ENGINE`, `WORLD`, `CONTENT`) + `CHAR`, dauerhaft je **≥ 6 kollisionsfreie `OPEN`-Tasks** (= ≥ 18 Aufgaben/Stunde). Spezialisten committen direkt via GitHub-Connector auf `main`; stündliches `/gca_manager` prüft CI/Diffs, schließt bestandene Tasks und füllt alle Lanes wieder auf ≥ 6 `OPEN`-Tasks auf. Keine Extra-Steuerungsdateien, keine Blocker-Tagebücher; Löschungen, Recht/Lizenzen, Optik-Abnahmen und Release nur mit Nutzer-`JA`.

## 5 Stufen bis 1.0 (und Ausbau)
| Stufe | Fokus | Kern-Tasks (offen) | Erledigt |
| --- | --- | --- | --- |
| **Stufe 1** | Fundament, Szenen-Verdrahtung, 3D-Pflanzen & 3D-Charakter | `WORLD-13/14/15`, `DEV-05` (`REVIEW`), `WORLD-12`, `CHAR-15F/I/G/H/E` | `DEV-07`, `WORLD-11`, `ASSETS-05`, `ASSETS-08`, `WORLD-06`, `GAME-12`, `CHAR-15A/B/C` |
| **Stufe 2** | Spielbarer Kern-Loop & Sim-Bibel (T1 → Kauf → Grow → Ernte → Curing → Entsorgung) | `GAME-11`, `GAME-03`, `GAME-04`, `GAME-02`, `GAME-09`, `WORLD-01`, `WORLD-03` (`S10`), `WORLD-04`, `CONTENT-02` (`BLOCKED`) | `GAME-07`, `GAME-10` |
| **Stufe 3** | Lern-Tooling, Single-Source-Content (eBook / Weedify / WeedTube) & Audio-Engine | `CONTENT-05/06/07/08/09`, `AUDIO-05A`, `AUDIO-06`, `CONTENT-03/04` (`BLOCKED`), `AUDIO-05B/03` (`BLOCKED`) | `AUDIO-02`, `AUDIO-04` |
| **Stufe 4** | Kosmetik-IAP-Flag, Bundle-Budget, Compliance-Checks, Release-Signing `.aab` | `GAME-08`, `DEV-11`, `DEV-12`, `DEV-09` (`BLOCKED`) | — |
| **Stufe 5** | Closed Test & Play Store 1.0 + Ausbau | `CHAR-10`, `ASSETS-06`, `WORLD-10`, `WORLD-06B`, `S07`, `S09`, `T2–T7` (`02_..05_`-Dossiers vorhanden), Klone nach Legal-Review (`D-065`) | — |

## Aktueller Ist-Stand (30.12.2026)
- **CI & Guardrails:** `DEV · Build Pipeline` (`52851352989`) und `GEMINI · Sync Project Context to Drive` (`52853544497`) **GRÜN**, `tool/check.dart` **PASS**.
- **3D & Szenen:** 3D-Pflanze (`hero_cannabis_v1.glb` + `Plant3DTentOverlay`) und 3D-Platzhalter-Charakter (`c01_textured_v1.glb` via `flutter_scene`) sind in der DEV-APK aktiv. `ASSETS-08` abgeschlossen; höchster Spieler-Nutzen liegt jetzt bei `WORLD-13/14/15` (S03-Türen, saubere Stadtkarte, echte S04-Szene) und `WORLD-01` (Seedshop 3 Subszenen).
- **3D-Charakter-Pipeline (`CHAR.md`):** `CHAR-15C` auf Kaggle grün (`322 s`), `CHAR-15D` lokal bereinigt (`15k` Tris, `1,29 MB`). Nächste Schritte: `CHAR-15F` (Gesicht im GitHub-Blender-Runner) + `CHAR-15I` (Parameter-Tuning + 2. Testlauf `c07_frau_dutt_bomberjacke`). Alle 10 A-Pose-Vorlagen sind im Repo.
- **Simulation & Core (`ENGINE.md`):** `GAME-10` abgeschlossen; 8 kollisionsfreie `OPEN`-Tasks (`GAME-11`, `GAME-03`, `GAME-08`, `GAME-02`, `GAME-09`, `GAME-04`, `DEV-11`, `DEV-12`) stehen bereit.
- **Content & Audio (`CONTENT.md`):** `AUDIO-02` abgeschlossen (25/25 P0-Cues). Um die Lane trotz wartender Dossiers (`01_`/`08_`/`09_`) voll auszulasten, sind 7 echte Infrastruktur-/Tooling-/SVG-/Audio-Engine-Tasks (`CONTENT-05..09`, `AUDIO-05A`, `AUDIO-06`) unblockiert offen.
