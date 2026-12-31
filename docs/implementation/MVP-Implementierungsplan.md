# GrowCrafter Academy — Stufenplan bis Play Store 1.0

**Stand:** 31.12.2026 · **Tasks:** [`TASKS.md`](TASKS.md) → [`tasks/`](tasks/)

> **Ziel:** Spielbares **2D-Adult-Comic-Lernspiel** (16:9, DE/EN, Life-Sim-Gefühl, **0 % Pay-to-Win**) — nichts wird gestrichen, sondern in klaren Stufen umgesetzt.

## Leitplanken
- **Daten:** `skill_tree.json`, `growshop_catalog.json`, `seedshop_catalog.json`, `growshop_equipment_mapping.json`. Kerntracks **T1, T8 (ohne Klone vor Legal-Review), T9**. XP-Werte fest aus `skill_tree.json` (**`+60 XP`** Teilprüfung / **`+250 XP`** Abschlussprüfung).
- **Kurs-Architektur (Single Source of Truth):** Pro Kursbaustein existiert genau **eine** kanonische Basisdatei — daraus werden **eBook** (Markdown + SVG/WebP), **Podcast „Weedify“** und **Video „WeedTube“** inhaltsgleich abgeleitet (PDF nur optional als Workflow-Export, sonst ganz ohne PDF).
- **3D im echten Growzelt (`D-074`, `PLANT_3D_TIMELAPSE_SPEC.md`):** `flutter_scene: ^0.25.0` (`^0.25.1` Ziel) bleibt im Hauptspiel. `ASSETS-05` (`hero_cannabis_v1.glb` + WebP-Maske) ist erledigt, `GAME-12` (`PlantVisualParams`) und `WORLD-06` (`Plant3DTentOverlay` + lazy-init Fallback) sind implementiert; offen sind `DEV-05` (Android-GPU-Abnahme) und `WORLD-12` (360°-Lupe).
- **3D-Charakter (`CHAR.md`):** `CHAR-15A/B/C` sind **erledigt** (Kaggle `GPU T4 x2` + native ComfyUI `TRELLIS.2` ohne `nvdiffrast`, 322 s, 10,06 GiB VRAM). 10 A-Pose-Vorlagen liegen im Repo. Offen: `CHAR-15F` (GitHub-Blender-Gesichtskorrektur, 0 s GPU), `CHAR-15I` (Parameter-Tuning + 2. Testlauf `c07_frau_dutt_bomberjacke`), `CHAR-15G/H` (Blendshapes, Batch/Dual-T4), `CHAR-15E` (Rig/Animation nach Gesichts-OK). `CHAR-15J` (Nano Banana 3 via `GITHUB2GEMINI_API_KEY`) geparkt bis API-Guthaben verfügbar.
- **Szenen-Pipeline (`D-073`):** `ASSETS-08`, `WORLD-11`, `WORLD-14` (Code/Tests) und `WORLD-15` (echte S04-Cleanplates + `GrowJournal`) sind **erledigt**. Fokus jetzt auf `WORLD-13` (S03-Türen), `WORLD-01` (S02 Seedshop, alle 3 Cleanplates vorhanden!) und `WORLD-16` (S03-Pin + frische Screenshots für `city_map`/`s04_grow_room`).
- **Seedshop (`S02`):** Separates Gebäude mit **3 Subszenen**: (1) Tresen (`l0_behind/commercial_counter_closeup_full.webp`), (2) Showroom/Schleuse (`l0_behind/commercial_showroom_airlock_full.webp`), (3) Mutterpflanzenraum innen (`l1_base/cleanplate_full.webp`). Wohnzimmer (`S03`) hat Türen zu Schlafzimmer (`S04`, Gegenansicht rechts) und Balkon (`S07`, Hauptansicht links); `S04` und `S07` sind keine eigenen Gebäude auf der Stadtkarte.
- **Schlanker Batch-Workflow (`D-075`):** 3 Haupt-Lanes (`ENGINE`, `WORLD`, `CONTENT`) + `CHAR`, dauerhaft je **≥ 6 kollisionsfreie `OPEN`-Tasks** (= ≥ 18 Aufgaben/Stunde). Spezialisten committen direkt via GitHub-Connector auf `main`; stündliches `/gca_manager` prüft CI/Diffs, schließt bestandene Tasks und füllt alle Lanes wieder auf ≥ 6 `OPEN`-Tasks auf. Keine Extra-Steuerungsdateien, keine Blocker-Tagebücher; Löschungen, Recht/Lizenzen, Optik-Abnahmen und Release nur mit Nutzer-`JA`.

## 5 Stufen bis 1.0 (und Ausbau)
| Stufe | Fokus | Kern-Tasks (offen) | Erledigt |
| --- | --- | --- | --- |
| **Stufe 1** | Fundament, Szenen-Verdrahtung, 3D-Pflanzen & 3D-Charakter | `WORLD-13`, `WORLD-16`, `DEV-05` (`REVIEW`), `WORLD-12`, `CHAR-15F/I/G/H/E` | `DEV-07`, `DEV-13`, `WORLD-11`, `WORLD-14`, `WORLD-15`, `ASSETS-05`, `ASSETS-08`, `WORLD-06`, `GAME-12`, `CHAR-15A/B/C` |
| **Stufe 2** | Spielbarer Kern-Loop & Sim-Bibel (T1 → Kauf → Grow → Ernte → Curing → Entsorgung) | `GAME-03`, `GAME-04`, `GAME-02`, `DEV-15`, `WORLD-01`, `WORLD-03` (`S10`), `WORLD-04`, `CONTENT-02` (`BLOCKED`) | `GAME-07`, `GAME-10`, `GAME-11`, `GAME-09` |
| **Stufe 3** | Lern-Tooling, Single-Source-Content (eBook / Weedify / WeedTube) & Audio-Engine | `AUDIO-07` (`IN_PROGRESS`), `AUDIO-08`, `CONTENT-11/12/13/14/15`, `CONTENT-03/04` (`BLOCKED`), `AUDIO-05B/03` (`BLOCKED`) | `CONTENT-05/06/07/08/09/10`, `AUDIO-02/04/05A/06` |
| **Stufe 4** | Kosmetik-IAP-Flag, Bundle-Budget, Compliance-Checks, CI-Verdrahtung, Release `.aab` | `DEV-11`, `DEV-12`, `DEV-14`, `DEV-09` (`BLOCKED`) | `DEV-04`, `GAME-08` |
| **Stufe 5** | Closed Test & Play Store 1.0 + Ausbau | `CHAR-10`, `ASSETS-06`, `WORLD-10`, `WORLD-06B`, `S07`, `S09`, `T2–T7` (`02_..05_`-Dossiers vorhanden), Klone nach Legal-Review (`D-065`) | — |

## Aktueller Ist-Stand (31.12.2026)
- **CI & Guardrails:** `DEV · Build Pipeline` (`52905462519`, Code-SHA `bc391efa`) **GRÜN**, `dart run tool/check.dart` **PASS**, Python-Tool-Suites lokal **46/46 OK** (`tool/content` 21, `tool/audio` 5, `tool/ci` 20). `check_l10n_parity.py` live: 514 DE / 514 EN Keys PASS; `build_audio_manifest.py` live: 139 Cues (`pending_approval`). `AUDIO-07` (`c9d96d7`) lief während des Manager-Laufs frisch ein.
- **QM-Abnahme (31.12.2026):** **11 Tasks abgenommen & geschlossen** (`DEV-13`, `GAME-08`, `DEV-04` · `WORLD-14`, `WORLD-15` · `CONTENT-06/07/08/09/10`, `AUDIO-06`). Falsche Blocker in `GAME-03`, `GAME-02`, `WORLD-13` und `WORLD-01` mit echten Dateipfaden/Bildkoordinaten aufgelöst.
- **Arbeitsvorrat (`OPEN`):** `ENGINE` **7** · `WORLD` **10** · `CONTENT` **6** (`+ 1 IN_PROGRESS`) · `CHAR` **4** (27 kollisionsfreie `OPEN`-Tasks aktiv).
- **Nächster Fokus:** `WORLD-13` (S03-Türen), `WORLD-01` (S02 3 Subszenen), `WORLD-16` (S03-Pin + frische Screenshots `city_map`/`s04_grow_room`), `GAME-03` (Guided First Grow) & `CHAR-15F`/`CHAR-15I`.
