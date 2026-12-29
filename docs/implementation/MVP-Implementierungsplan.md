# GrowCrafter Academy — Stufenplan bis Play Store 1.0

**Stand:** 29.12.2026 · **Tasks:** [`TASKS.md`](TASKS.md) → [`tasks/`](tasks/)

> **Ziel:** Spielbares **2D-Adult-Comic-Lernspiel** (16:9, DE/EN, Life-Sim-Gefühl, **0 % Pay-to-Win**) — nichts wird gestrichen, sondern in klaren Stufen umgesetzt.

## Leitplanken
- **Daten:** `skill_tree.json`, `growshop_catalog.json`, `seedshop_catalog.json`, `growshop_equipment_mapping.json`. Kerntracks **T1, T8 (ohne Klone vor Legal-Review), T9**. XP-Werte fest aus `skill_tree.json` (**`+60 XP`** Teilprüfung / **`+250 XP`** Abschlussprüfung).
- **Kurs-Architektur (Single Source of Truth):** Pro Kursbaustein existiert genau **eine** kanonische Basisdatei — daraus werden **eBook** (Markdown + SVG/WebP), **Podcast „Weedify“** und **Video „WeedTube“** inhaltsgleich abgeleitet (PDF nur optional als Workflow-Export, sonst ganz ohne PDF).
- **3D im echten Growzelt (`D-074`):** `flutter_scene: ^0.25.0` bleibt im Hauptspiel. Reihenfolge (ohne Zirkelbezug): `ASSETS-05` (3 CC0-Hero-GLBs einbinden) → `WORLD-06` (`TentInteriorStage` + Headless-Test-Fallback) → `DEV-05` (Android-GPU-Abnahme `[ci:android=05_s04_grow_room]`).
- **Szenen-Pipeline (`D-073`):** `ASSETS-08` (3-Dateien-Importer, gemeinsamer Maßstab, `bottom_center`, Renderer-Padding raus) + `WORLD-11` (`kDebugMode`-Scene-Inspector) — **erst `S01` zu 100 % fehlerfrei abnehmen, danach `S02`–`S10` neu importieren**.
- **Schlanker Workflow (`D-075`):** Keine Extra-Steuerungsdateien, keine Pflichtformulare. Jeder Spezialist liest nur seine `tasks/<LANE>.md` und den Code. **Nie auf `pre-commit.ci` oder Actions-Runs bei reinen `.md`-Commits warten** (maßgeblich ist der letzte grüne Code-CI-Lauf auf `main`). Löschungen, Recht/Lizenzen, Optik-Abnahmen und Release nur mit Nutzer-`JA`.

## 5 Stufen bis 1.0 (und Ausbau)
| Stufe | Fokus | Kern-Tasks |
| --- | --- | --- |
| **Stufe 1** | Fundament & 3D-Pflanzen im echten Growzelt | `ASSETS-08`, `WORLD-11`, `ASSETS-05`, `WORLD-06`, `DEV-05` *(erledigt: `DEV-07`)* |
| **Stufe 2** | Spielbarer Kern-Loop (T1 → Kauf → Grow → Ernte → Curing → Entsorgung) | `GAME-03`, `GAME-04`, `CONTENT-02`, `WORLD-03` (`S10`), `GAME-09` *(erledigt: `GAME-07`)* |
| **Stufe 3** | Voller Lerninhalt T1/T8/T9 (DE+EN), Audio & TTS | `CONTENT-03/04/05`, `AUDIO-02/05`, `AUDIO-03` (`qwen3-tts`) *(erledigt: `AUDIO-04`)* |
| **Stufe 4** | Kosmetik-IAP-Flag, Release-Signing `.aab`, Größe & Recht | `GAME-08` (`kEnableCosmeticIap`), `DEV-09`, `DEV-11`, `DEV-12` |
| **Stufe 5** | Closed Test & Play Store 1.0 + Ausbau | `S07`, `S09`, `T2–T7` (`02_..05_`-Dossiers bereits vorhanden), Klone nach Legal-Review (`D-065`) |

## Aktueller Ist-Stand (29.12.2026)
- **CI auf `main`:** Letzter Code-Lauf GRÜN (`52520723464` auf `25986299`), `tool/check.dart` PASS. `pre-commit.ci - push` liefert nur mangels `.pre-commit-config.yaml` Fehler und wird ignoriert.
- **DeepSearch-Abgleich & Content:** `00_Master_Curriculum_SimParams.pdf` (104 S.) deckt sich **1:1 mit `skill_tree.json`** (9 Tracks, 157 Einheiten, 0 Abweichungen) und enthält die Sim-Parameter-Bibel (`2.1–2.7`). Einzeldossiers für **T2–T5** (v1.1+) liegen vor; für den MVP fehlen noch **`01_` (T1), `08_` (T8), `09_` (T9)**. `CONTENT-02/03/04` bleiben bis dahin pausiert (3 ungeprüfte `t1_e01_*`-Entwürfe aus `7ecff7d2` liegen im Repo).
- **Audio:** `AUDIO-01` & **`AUDIO-04` abgeschlossen** (`AUDIO_NEEDS_MATRIX.md`: **25 P0-MVP, 114 P1-Polish, 0 P2-Nice**); `AUDIO-02` ist jetzt `OPEN`.
- **Simulation & 3D-Charakter:** `GAME-01`, `GAME-05` (`0` `alive unfinished`), `GAME-07` abgeschlossen. `CHAR-13` (`25986299`) stellt neben Hunyuan3D jetzt das EU-lizenzsaubere **`c01_trellis2_v1.glb`** (`TRELLIS.2-Turbo MIT`, 2,48 MB, 22 Bones, 21 CC0-Clips) bereit.
- **Szenen:** `S01_growshop` importiert (`52455758185`, 57/57 Assets); `WORLD` muss `ASSETS-08` & `WORLD-11` weiterziehen (seit `51c3dc46` kein neuer Commit).
