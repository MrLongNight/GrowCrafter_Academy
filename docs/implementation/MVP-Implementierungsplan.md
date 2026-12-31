# GrowCrafter Academy — Stufenplan bis Play Store 1.0

**Stand:** 31.12.2026 · **Tasks:** [`TASKS.md`](TASKS.md) → [`tasks/`](tasks/)

> **Ziel:** Spielbares **2D-Adult-Comic-Lernspiel** (16:9, DE/EN, Life-Sim-Gefühl, **0 % Pay-to-Win**) — nichts wird gestrichen, sondern in klaren Stufen umgesetzt.

## Leitplanken
- **Daten:** `skill_tree.json`, `growshop_catalog.json`, `seedshop_catalog.json`, `growshop_equipment_mapping.json`. Kerntracks **T1, T8 (ohne Klone vor Legal-Review), T9**. XP-Werte fest aus `skill_tree.json` (**`+60 XP`** Teilprüfung / **`+250 XP`** Abschlussprüfung).
- **Kurs-Architektur (Single Source of Truth):** Alle 11 DeepResearch-Dossiers (`00_`–`10_`) liegen sowohl im Repo (`docs/content_review/deepsearch/*.md`, da ChatGPT-Lanes keinen Drive-Zugriff haben) als auch auf Google Drive (Transfer zu Gemini). Die `CONTENT`-Lane erstellt daraus je Kursteil die kanonische Basis-Markdown-Datei (`reviewStatus: needsReview`); diese dient direkt per **Code als eBook-Variante** (Markdown + SVG/WebP, ohne Gemini-PDF-Probleme) und wird zusätzlich nach Google Drive übertragen, damit **Gemini** daraus **Podcast „Weedify“** und **Video „WeedTube“** generiert.
- **3D im echten Growzelt (`D-074`, `PLANT_3D_TIMELAPSE_SPEC.md`):** `flutter_scene: ^0.25.0` (`^0.25.1` Ziel) bleibt im Hauptspiel. `ASSETS-05` (`hero_cannabis_v1.glb` + WebP-Maske), `GAME-12` (`PlantVisualParams`) und `WORLD-06` (`Plant3DTentOverlay` + lazy-init Fallback) sind erledigt; offen sind `DEV-05` (`REVIEW`, Android-GPU-Abnahme) und `WORLD-12` (`REWORK`, `_viewerKey` anhängen).
- **3D-Charakter (in `WORLD.md`):** `CHAR-15A/B/C` sind **erledigt** (Kaggle `GPU T4 x2` + native ComfyUI `TRELLIS.2` ohne `nvdiffrast`, 322 s, 10,06 GiB VRAM). 10 A-Pose-Vorlagen liegen im Repo. Offen: `CHAR-15F` (entblockt mit vermessenem `apose.png`-Gesichtscrop), `CHAR-15I` (`IN_PROGRESS`, Parameter-Tuning + 2. Testlauf `c07_frau_dutt_bomberjacke`), `CHAR-15G/H` (Blendshapes, Batch/Dual-T4), `CHAR-15E` (Rig/Animation nach Gesichts-OK). `CHAR-15J` (Nano Banana 3 via `GITHUB2GEMINI_API_KEY`) geparkt bis API-Guthaben verfügbar.
- **Szenen-Pipeline (`D-073`):** `ASSETS-08`, `WORLD-11`, `WORLD-15`, `ASSETS-06` und `WORLD-10` sind **erledigt**. Fokus jetzt auf spielbarer Szenen-Verdrahtung (`WORLD-13/14/01/03/04`, alle entblockt mit verifizierten Cleanplate-/Patch-Pfaden).
- **Seedshop (`S02`):** Separates Gebäude mit **3 Subszenen** (`commercial_counter_closeup_full.webp`, `commercial_showroom_airlock_full.webp`, `cleanplate_full.webp` + Mutterpflanzen-Sprites, `WORLD-01`). Wohnzimmer (`S03`) hat Türen zu Schlafzimmer (`S04`) und Balkon (`S07`); `S04` und `S07` sind keine eigenen Gebäude auf der Stadtkarte.
- **Schlanker Batch-Workflow (`D-075`):** **3 Spezialisten-Lanes** (`ENGINE`, `WORLD` inkl. `ASSETS`/`CHAR`, `CONTENT`), dauerhaft je **≥ 6 kollisionsfreie `OPEN`-Tasks** (= ≥ 18 Aufgaben/Stunde). Spezialisten committen direkt via GitHub-Connector auf `main`; stündliches `/gca_manager` prüft CI/Diffs, schließt bestandene Tasks und füllt alle 3 Lanes wieder auf ≥ 6 `OPEN`-Tasks auf. Keine Extra-Steuerungsdateien, keine Blocker-Tagebücher; Löschungen, Recht/Lizenzen, Optik-Abnahmen und Release nur mit Nutzer-`JA`.

## 5 Stufen bis 1.0 (und Ausbau)
| Stufe | Fokus | Kern-Tasks (offen) | Erledigt |
| --- | --- | --- | --- |
| **Stufe 1** | Fundament, Szenen-Verdrahtung, 3D-Pflanzen & 3D-Charakter | `WORLD-13/14`, `DEV-05` (`REVIEW`), `WORLD-12` (`REWORK`), `CHAR-15F/I/G/H/E` | `DEV-07`, `DEV-13`, `DEV-04`, `WORLD-11`, `WORLD-15`, `ASSETS-05`, `ASSETS-06`, `ASSETS-08`, `WORLD-06`, `WORLD-10`, `GAME-12`, `CHAR-15A/B/C` |
| **Stufe 2** | Spielbarer Kern-Loop & Sim-Bibel (T1 → Kauf → Grow → Ernte → Curing → Entsorgung) | `GAME-03`, `GAME-02`, `GAME-04`, `DEV-14`, `WORLD-01`, `WORLD-03` (`S10`), `WORLD-04`, `CONTENT-02` (`BLOCKED`) | `GAME-07`, `GAME-10` |
| **Stufe 3** | Lern-Tooling, Single-Source-Content (eBook / Weedify / WeedTube) & Audio-Engine | `CONTENT-11..15`, `AUDIO-08/09`, `CONTENT-03/04` (`BLOCKED`), `AUDIO-05B/03` (`BLOCKED`) | `CONTENT-06..10`, `AUDIO-02`, `AUDIO-04`, `AUDIO-05A`, `AUDIO-06`, `AUDIO-07` |
| **Stufe 4** | Kosmetik-IAP-Flag, Bundle-Budget, Compliance-Checks, Release-Signing `.aab` | `DEV-11`, `DEV-12`, `DEV-15`, `DEV-09` (`BLOCKED`) | `GAME-08` |
| **Stufe 5** | Closed Test & Play Store 1.0 + Ausbau | `CHAR-10`, `WORLD-16`, `WORLD-06B`, `S07`, `S09`, `T2–T7` (`02_..05_`-Dossiers vorhanden), Klone nach Legal-Review (`D-065`) | — |

## Aktueller Ist-Stand (31.12.2026)
- **CI & Guardrails:** `DEV · Build Pipeline` (`52926926267` auf `66006e6` sowie `52920012362` inkl. APK & Golden-Diff) **GRÜN**, `tool/check.dart` **PASS**, alle Python-Testsuiten (`tool/content` 21/21, `tool/audio` 5/5, `tool/ci` 20/20) und `check_l10n_parity.py` (`514 DE / 514 EN`) **PASS**.
- **QM-Abnahme (31.12.2026):** **13 Tasks abgenommen** (`ENGINE`: `DEV-13`, `GAME-08`, `DEV-04` · `WORLD`: `WORLD-15`, `ASSETS-06`, `WORLD-10` · `CONTENT`: `CONTENT-06..10`, `AUDIO-06`, `AUDIO-07`); `WORLD-12` auf `REWORK` (`_viewerKey` nicht angehängt). Alle falschen Blocker (`GAME-02/03/04`, `WORLD-01/03/13/14`, `CHAR-15F`) wurden direkt im Repo verifiziert & entblockt.
- **Arbeitsvorrat (3 Lanes, kollisionsfrei):** `ENGINE` = **7 `OPEN`**, `WORLD` = **10 `OPEN`** (inkl. `CHAR-15F/G/H`, + `WORLD-12` `REWORK`, `WORLD-13`/`CHAR-15I` `IN_PROGRESS`), `CONTENT` = **7 `OPEN`**.
