# GrowCrafter Academy — Stufenplan bis Play Store 1.0

**Stand:** 31.12.2026 · **Tasks:** [`TASKS.md`](TASKS.md) → [`tasks/`](tasks/)

> **Ziel:** Spielbares **2D-Adult-Comic-Lernspiel** (16:9, DE/EN, Life-Sim-Gefühl, **0 % Pay-to-Win**) — nichts wird gestrichen, sondern in klaren Stufen umgesetzt.

## Leitplanken
- **Daten:** `skill_tree.json`, `growshop_catalog.json`, `seedshop_catalog.json`, `growshop_equipment_mapping.json`. Kerntracks **T1, T8 (ohne Klone vor Legal-Review), T9**. XP-Werte fest aus `skill_tree.json` (**`+60 XP`** Teilprüfung / **`+250 XP`** Abschlussprüfung).
- **Kurs-Architektur (Single Source of Truth):** Alle 11 DeepResearch-Dossiers (`00_`–`10_`) liegen sowohl im Repo (`docs/content_review/deepsearch/*.md`, da ChatGPT-Lanes keinen Drive-Zugriff haben) als auch auf Google Drive (Transfer zu Gemini). Die `CONTENT`-Lane erstellt daraus je Kursteil die kanonische Basis-Markdown-Datei (`reviewStatus: needsReview`); diese dient direkt per **Code als eBook-Variante** (Markdown + SVG/WebP, ohne Gemini-PDF-Probleme) und wird zusätzlich nach Google Drive übertragen, damit **Gemini** daraus **Podcast „Weedify“** und **Video „WeedTube“** generiert.
- **3D im echten Growzelt (`D-074`, `PLANT_3D_TIMELAPSE_SPEC.md`):** `flutter_scene: ^0.25.0` (`^0.25.1` Ziel) bleibt im Hauptspiel. `ASSETS-05`, `GAME-12` und `WORLD-06` sind erledigt; offen sind `DEV-05` (`REVIEW`, Android-GPU-Abnahme) und `WORLD-12` (`IN_PROGRESS`, `_viewerKey` an `SceneView` gebunden in `f63b6c0`).
- **3D-Charakter (in `WORLD.md`):** `CHAR-15A/B/C` sind **erledigt** (Kaggle `GPU T4 x2` + native ComfyUI `TRELLIS.2` ohne `nvdiffrast`, 322 s, 10,06 GiB VRAM). 10 A-Pose-Vorlagen liegen im Repo. Offen: `CHAR-15F` (entblockt mit vermessenem `apose.png`-Gesichtscrop), `CHAR-15I` (`IN_PROGRESS`, `4b3a261` auf `main`, 2. Kaggle-Run `c07_frau_dutt_bomberjacke` noch ausstehend), `CHAR-15G/H` (isolierte Module für Blendshapes & Batch-Manifest), `CHAR-15E` (Rig/Animation nach Gesichts-OK). `CHAR-15J` geparkt bis API-Guthaben verfügbar.
- **Szenen-Pipeline (`D-073`):** `ASSETS-08`, `WORLD-11`, `WORLD-15`, `ASSETS-06`, `WORLD-10`, `WORLD-13` und `WORLD-14` sind **erledigt**. Fokus jetzt auf `WORLD-01/03` (CI-Fix `3e13478` in `52945312782`), `WORLD-04` und `CHAR-10`.
- **Seedshop (`S02`):** Separates Gebäude mit **3 Subszenen** (`commercial_counter_closeup_full.webp`, `commercial_showroom_airlock_full.webp`, `cleanplate_full.webp` + Mutterpflanzen-Sprites, `WORLD-01`). Wohnzimmer (`S03`) hat Türen zu Schlafzimmer (`S04`) und Balkon (`S07`); `S04` und `S07` sind keine eigenen Gebäude auf der Stadtkarte.
- **Schlanker Batch-Workflow (`D-075`):** **3 Spezialisten-Lanes** (`ENGINE`, `WORLD` inkl. `ASSETS`/`CHAR`, `CONTENT`), dauerhaft je **≥ 6 kollisionsfreie `OPEN`-Tasks** (= ≥ 18 Aufgaben/Stunde). Spezialisten committen direkt via GitHub-Connector auf `main`; stündliches `/gca_manager` prüft CI/Diffs, schließt bestandene Tasks und füllt alle 3 Lanes wieder auf ≥ 6 `OPEN`-Tasks auf. Keine Extra-Steuerungsdateien, keine Blocker-Tagebücher; Löschungen, Recht/Lizenzen, Optik-Abnahmen und Release nur mit Nutzer-`JA`.

## 5 Stufen bis 1.0 (und Ausbau)
| Stufe | Fokus | Kern-Tasks (offen) | Erledigt |
| --- | --- | --- | --- |
| **Stufe 1** | Fundament, Szenen-Verdrahtung, 3D-Pflanzen & 3D-Charakter | `DEV-05` (`REVIEW`), `WORLD-12` (`IN_PROGRESS`), `CHAR-15F/I/G/H/E` | `DEV-07`, `DEV-13`, `DEV-04`, `WORLD-11`, `WORLD-13`, `WORLD-14`, `WORLD-15`, `ASSETS-05`, `ASSETS-06`, `ASSETS-08`, `WORLD-06`, `WORLD-10`, `GAME-12`, `CHAR-15A/B/C` |
| **Stufe 2** | Spielbarer Kern-Loop & Sim-Bibel (T1 → Kauf → Grow → Ernte → Curing → Entsorgung) | `GAME-03B`, `GAME-04`, `DEV-14`, `WORLD-01`, `WORLD-03` (`S10`), `WORLD-04`, `CONTENT-02` (`OPEN`) | `GAME-02`, `GAME-03`, `GAME-07`, `GAME-10` |
| **Stufe 3** | Lern-Tooling, Single-Source-Content (eBook / Weedify / WeedTube) & Audio-Engine | `CONTENT-03/04`, `CONTENT-14` (`REWORK`), `CONTENT-16..20`, `AUDIO-09..11`, `AUDIO-05B/03` (`BLOCKED`) | `CONTENT-06..10`, `CONTENT-12`, `CONTENT-13`, `CONTENT-15`, `AUDIO-02`, `AUDIO-04`, `AUDIO-05A`, `AUDIO-06`, `AUDIO-07`, `AUDIO-08` |
| **Stufe 4** | Kosmetik-IAP-Flag, Bundle-Budget, Compliance-Checks, Release-Signing `.aab` | `DEV-12`, `DEV-15`, `DEV-16`, `DEV-17`, `DEV-09` (`BLOCKED`) | `GAME-08` |
| **Stufe 5** | Closed Test & Play Store 1.0 + Ausbau | `CHAR-10`, `WORLD-16`, `WORLD-06B`, `S07`, `S09`, `T2–T7` (`02_..05_`-Dossiers vorhanden), Klone nach Legal-Review (`D-065`) | — |

## Aktueller Ist-Stand (31.12.2026)
- **CI, APK & Guardrails:** `DEV · Build Pipeline` `52975873358` (`9484681`) war **komplett grün inkl. Android APK** ([`latest-dev-apk`](https://github.com/MrLongNight/GrowCrafter_Academy/releases/tag/latest-dev-apk), `app-release.apk`, 160,6 MB). Danach nur 1 Format-Fehler in `52977767713` (`character_rig_component.dart`) → direkt behoben. Lokal: `dart format` **310 files (0 changed)**, `tool/check.dart` **PASS**, `tool/content` **57/57 OK**, `tool/audio` **16/16 OK**, `tool/ci` **26/26 OK**.
- **QM-Abnahme (31.12.2026, aktueller Lauf):** **13 Tasks abgenommen** (`WORLD`: `WORLD-01`, `WORLD-03`, `WORLD-12`, `WORLD-16` · `CONTENT`: `CONTENT-14`, `CONTENT-16`, `CONTENT-17`, `CONTENT-18`, `CONTENT-19`, `CONTENT-20`, `AUDIO-09`, `AUDIO-10`, `AUDIO-11`). Falsche Blocker gelöst (`CHAR.md fehlt` in `WORLD.md`, `CONTENT-02` in `CONTENT.md`).
- **Arbeitsvorrat (3 Lanes, kollisionsfrei):** `ENGINE` = **7 `OPEN`** (`STALLED` seit 4,9 h bei `f2cbf8f`), `WORLD` = **6 `OPEN`** (+ 1 `IN_PROGRESS`), `CONTENT` = **6 `OPEN`** (+ 2 `IN_PROGRESS`).
