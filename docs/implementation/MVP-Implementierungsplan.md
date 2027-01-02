# GrowCrafter Academy — Stufenplan bis Play Store 1.0

**Stand:** 02.01.2027 · **Tasks:** [`TASKS.md`](TASKS.md) → [`tasks/`](tasks/) · **Reserve:** [`BACKLOG.md`](BACKLOG.md) · **Playbook:** [`WORKFLOW_PLAYBOOK.md`](WORKFLOW_PLAYBOOK.md) · **Entscheidungen:** `D-073`–`D-081`

> **Ziel:** Spielbares **2D-Adult-Comic-Lernspiel** (16:9, DE/EN, Life-Sim-Gefühl, **0 % Pay-to-Win**) — nichts wird gestrichen, sondern in klaren Stufen umgesetzt.

## Leitplanken
- **Daten & Kurse:** `skill_tree.json`, `growshop_catalog.json`, `seedshop_catalog.json`, `growshop_equipment_mapping.json`; Kerntracks **T1, T8 (ohne Klone vor Legal-Review), T9**. XP fest (`+60` Teilprüfung / `+250` Abschlussprüfung). Alle 11 DeepResearch-Dossiers liegen unter `docs/content_review/deepsearch/`. Die `CONTENT`-Lane erstellt daraus die Basis-Markdown-Dateien & Fragenpools (`reviewStatus: needsReview`); `approved` setzt nur der Nutzer.
- **3D-Masterplan (`C1–C4`, `P1–P4`):** [`3D_MODELS_MASTER_PLAN.md`](../architecture/3D_MODELS_MASTER_PLAN.md). `hero_cannabis_v1.glb` ist im offenen Zelt eingebunden (`plant_comic.fmat` noch offen in `WORLD-06B`; Android-GPU-Sichtprüfung `DEV-05` offen). `c01_spieler_hoodie` Gesicht ist abgenommen (`CHAR-15F`/`15D`) → Rigging via Freebuff `/3d-designer` (`CHAR-15E`). `c07` im Gesichts-Feinschliff (`CHAR-15I`).
- **Szenen, Grow-Tagebuch & Editor:** `S03_wohnzimmer` ↔ `S04_schlafzimmer_growzelt` verdrahtet; das leere Grow-Tagebuch-Panel in `grow_room_screen.dart` wurde entfernt. *Audit-Hinweis (02.01.2027):* `JournalScreen` & `_AppRoute.journal` existieren noch als Legacy-Code in `lib/app/my_app.dart` (Entfernung vorgemerkt nach Nutzer-`JA`).
- **Seedshop (`S02`):** eigenes Gebäude mit 3 Subszenen; Wohnzimmer (`S03`) verbindet Schlafzimmer (`S04`) und Balkon (`S07`, gesperrt); `S04`/`S07` sind keine eigenen Stadtkarten-Gebäude.
- **Hybrid-Workflow (`D-080`/`D-081`):** 3 Lanes (`ENGINE`, `WORLD`, `CONTENT`), je **≥ 6 kollisionsfreie `OPEN`-Tasks** via `.agents/skills/gca-*` (ChatGPT Free). Freebuff übernimmt `/ops-manager` (QM + Häppchen-Release aus `BACKLOG.md`), `/ci-fix` (`tool/ci/ci_wait.py`) und `/3d-designer` (Blender 4.2.21 LTS lokal). Push-Alerts laufen zentral über [`.github/workflows/ops-watchdog.yml`](../../.github/workflows/ops-watchdog.yml) (`NTFY_TOPIC`); Ereignisse in `ops/events.ndjson`. `CI-QA.md` ist archiviert ([`docs/archive/CI-QA.md`](../archive/CI-QA.md)).

## 5 Stufen bis 1.0 (und Ausbau)
| Stufe | Fokus | Kern-Tasks (offen/aktuell) | Erledigt |
| --- | --- | --- | --- |
| **Stufe 1** | Fundament, Szenen, 3D sichtbar, Charakter | `DEV-05` (`REVIEW`), `CHAR-15E` (`OPEN`, `/3d-designer`), `CHAR-15I` (`REWORK`, `/3d-designer`), `CHAR-15G/H/16/23` (`OPEN`), `WORLD-06B` (`REWORK`) | `WORLD-01/03/11..16/18..22`, `ASSETS-05/06/08`, `GAME-12`, `CHAR-15A/B/C/D/F` |
| **Stufe 2** | Spielbarer Kern-Loop (T1 → Kauf → Grow → Ernte → Curing → Entsorgung) | `WORLD-17` (`REWORK`), `WORLD-23/24`, `CHAR-10` | `GAME-02/03/03B/07/10` |
| **Stufe 3** | Lern-Tooling, Single-Source-Content & Audio | `CONTENT` Pools `T8/T9`, `AUDIO-05B/03` (`BLOCKED`) | `CONTENT-02..45` (DE-Kerndokus & Pools), `AUDIO-02/04/05A/06–11` |
| **Stufe 4** | QA, Bundle-Budget, Compliance, Release-Signing | `DEV-23..29` / `GAME-13..17`, `DEV-09` (`BLOCKED`) | `GAME-08`, `DEV-12/15..22` |
| **Stufe 5** | Closed Test, Play Store 1.0 & Ausbau | `PLANT-05` (Lizenz-Check), `CHAR-11` (`BLOCKED`), `T2–T7`, Klone nach Legal-Review (`D-065`) | — |

## Nächste Schwerpunkte (02.01.2027)
1. **3D (`/3d-designer`):** `CHAR-15E` (`c01` riggen & ins Spiel übernehmen) und `CHAR-15I` (`c07` Gesicht ohne Dutt/„Bart“).
2. **QM & Vorrat (`/ops-manager`):** `READY_FOR_QM`-Tasks in `ENGINE`/`CONTENT` prüfen und beide Lanes wieder auf **`6 OPEN`** auffüllen.
3. **Gameplay & Entertainment:** Quick-Wins aus [`GAMEPLAY_OPTIMIZATION_PLAN.md`](../gameplay/GAMEPLAY_OPTIMIZATION_PLAN.md) prüfen und nach Nutzer-Go in `BACKLOG.md` einplanen.
4. **Wartet auf Nutzer-`JA`:** siehe [`DOC_CODE_AUDIT_2027-01-02.md`](../quality/DOC_CODE_AUDIT_2027-01-02.md) (u. a. `JournalScreen`, `c01_textured_v1.glb`, `CHAR-11`, `AUDIO-05B`, `DEV-05`, `DEV-09`).
