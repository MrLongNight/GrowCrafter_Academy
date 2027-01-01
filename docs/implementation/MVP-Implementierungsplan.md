# GrowCrafter Academy — Stufenplan bis Play Store 1.0

**Stand:** 01.01.2027 · **Tasks:** [`TASKS.md`](TASKS.md) → [`tasks/`](tasks/) · **Reserve:** [`BACKLOG.md`](BACKLOG.md) · **Playbook:** [`WORKFLOW_PLAYBOOK.md`](WORKFLOW_PLAYBOOK.md) · **Entscheidungen:** `D-073`–`D-079`

> **Ziel:** Spielbares **2D-Adult-Comic-Lernspiel** (16:9, DE/EN, Life-Sim-Gefühl, **0 % Pay-to-Win**) — nichts wird gestrichen, sondern in klaren Stufen umgesetzt.

## Leitplanken
- **Daten & Kurse:** `skill_tree.json`, `growshop_catalog.json`, `seedshop_catalog.json`, `growshop_equipment_mapping.json`; Kerntracks **T1, T8 (ohne Klone vor Legal-Review), T9**. XP fest (`+60` Teilprüfung / `+250` Abschlussprüfung). Alle 11 DeepResearch-Dossiers liegen unter `docs/content_review/deepsearch/`. Die `CONTENT`-Lane erstellt daraus die Basis-Markdown-Dateien (`reviewStatus: needsReview`); `approved` setzt nur der Nutzer.
- **3D im echten Growzelt (`D-074`):** `flutter_scene` 0.25.1 ist eingebunden; `ASSETS-05`, `GAME-12`, `WORLD-06` sind erledigt. Der letzte echte APK-Build (`880f97d`) zeigte dem Nutzer jedoch **keine sichtbaren 3D-Pflanzen** und **keinen sichtbaren 3D-Charakter**. `WORLD-20` klärt die stille 2D-Fallback-Ursache und verlangt den Nachweis im Dev-APK; `DEV-05` bleibt Nutzer-Sichtprüfung.
- **3D-Charakter (`WORLD.md`):** `CHAR-15A/B/C` erledigt; 10 A-Pose-Vorlagen im Repo. `CHAR-15I` (2. Kaggle-Run) läuft, `CHAR-15F/G/H` und `CHAR-16` sind offen, `CHAR-15E` wartet auf `CHAR-15D` (Nutzer-`REVIEW`), `CHAR-15J` auf Guthaben.
- **Szenen, Grow-Tagebuch & Editor (Nutzer-Feedback 31.12.2026):**
  - **Grow-Tagebuch entfernen:** `WORLD-04` (`REWORK`) entfernt den Journal-Block aus dem Growzelt; `WORLD-18` entfernt Journal-Route, `JournalScreen`, Wohnzimmer-Notizbuch-Hotspot, Stadtkarten-Aktion und Academy-Tagebuch-Tab. Die Simulationsdaten `GrowJournal` bleiben erhalten.
  - **Szenenpfade:** `WORLD-18` verdrahtet `S03_wohnzimmer` ↔ `S04_schlafzimmer_growzelt` ohne Straßenschnitt; S04 zeigt die vorhandene Runtime-Szene und öffnet von dort das Growzelt. Die Stadtkarte zeigt nur erlaubte Ziele.
  - **Szenen-Editor (`WORLD-19`):** Tippen auf Assets im Editor-Modus, Zwei-Finger-Pinch zum Vorskalieren, feinere größere Buttons (`X/Y` 1/5 px, Größe 1 %/5 %), kompakte Auswahlmenüs oben, Mindestgröße 44×44 px, lesbare Positions-/Größenanzeige und vollständiger, wieder einlesbarer JSON-Export (`SceneLayoutConfig.fromJson → toJson`), inklusive `pool[0]` = gewählte Variante. `WORLD-17` sichert die vorhandenen Layout-Invarianten (ohne nicht existierende Hotspot-/Walkline-Felder).
- **Seedshop (`S02`):** eigenes Gebäude mit 3 Subszenen; Wohnzimmer (`S03`) verbindet Schlafzimmer (`S04`) und Balkon (`S07`, gesperrt); S04/S07 sind keine eigenen Stadtkarten-Gebäude.
- **Schlanker Batch-Workflow (`D-075`, `D-076`, `D-077`):** 3 Lanes (`ENGINE`, `WORLD`, `CONTENT`), je **≥ 6 kollisionsfreie `OPEN`-Tasks**, P0-Nutzerfehler zuerst. ChatGPT/Freebuff committen direkt auf `main`. Docs-only-Tasks werden ohne CI per Tool-Check abgenommen. Antigravity (Operations Manager) führt nur den stündlichen Statuslauf `/gca_manager` aus (max. 8 Zeilen, kein 10-Minuten-Takt). Den 10-Minuten-Takt (Lane-Läufe, QM-Abschluss, CI-Fixes auf `main`, einmalige Aufgabe am Ende erneut auf 10 Minuten stellen) übernimmt Freebuff `QM · CI-Fix` (`/gca_pipeline`, max. 4 Zeilen, nur auf Abruf); der CI-QA-Chat protokolliert in `tasks/CI-QA.md` und spricht nur mit Antigravity oder diesem Vertreter, nie direkt mit den Lanes. Planung und Refill-Vorschläge laufen über den Freebuff-Planungs-Chat. Kurztexte in `TASKS.md`.

## 5 Stufen bis 1.0 (und Ausbau)
| Stufe | Fokus | Kern-Tasks (offen/aktuell) | Erledigt |
| --- | --- | --- | --- |
| **Stufe 1** | Fundament, Szenen, 3D sichtbar, Charakter | `DEV-05` (`REVIEW`), `WORLD-04` (`REWORK`), `WORLD-18/19/20` (`OPEN`), `CHAR-15I` (`IN_PROGRESS`), `CHAR-15F/G/H/16` (`OPEN`), `CHAR-15D` (`REVIEW`), `CHAR-15E` (`BLOCKED`) | `DEV-07`, `DEV-13`, `DEV-04`, `WORLD-11/12/13/14/15/16`, `ASSETS-05/06/08`, `WORLD-06/10`, `GAME-12`, `CHAR-15A/B/C` |
| **Stufe 2** | Spielbarer Kern-Loop (T1 → Kauf → Grow → Ernte → Curing → Entsorgung) | `GAME-03B` (`IN_PROGRESS`), `GAME-04`, `DEV-14`, `WORLD-17`, `CHAR-10`, `CONTENT-02` (`READY_FOR_QM`) | `WORLD-01`, `WORLD-03`, `GAME-02/03/07/10` |
| **Stufe 3** | Lern-Tooling, Single-Source-Content & Audio | `CONTENT-26`–`CONTENT-31` (`OPEN`), `AUDIO-05B/03` (`BLOCKED`) | `CONTENT-03/04/06–10/12–25`, `AUDIO-02/04/05A/06–11` |
| **Stufe 4** | QA, Bundle-Budget, Compliance, Release-Signing | `DEV-18/19/20/21/22`, `GAME-13` (`OPEN`), `DEV-09` (`BLOCKED`) | `GAME-08`, `DEV-12` (`READY_FOR_QM`), `DEV-15/16/17` (`READY_FOR_QM`) |
| **Stufe 5** | Closed Test, Play Store 1.0 & Ausbau | `WORLD-06B` (`BLOCKED`), `CHAR-11` (`BLOCKED`), `T2–T7`, Klone nach Legal-Review (`D-065`) | — |

## Aktueller Ist-Stand (01.01.2027 · `D-080`)
- **Pipeline & Workstock:** `DEV · Build Pipeline` (`#53212684705 @ 4fb13e8`) grün; Lanes per `/gca fill` auf **`6/6/6 OPEN`** (18 aktive Tasks) aufgefüllt.
- **3D-Masterplan:** [`3D_MODELS_MASTER_PLAN.md`](../architecture/3D_MODELS_MASTER_PLAN.md) bündelt `C1–C4` (Charaktere & NPCs) und `P1–P4` (3D-Pflanzen) inkl. 10 neuen Reserve-Tasks (`CHAR-23..27`, `PLANT-01..05`) in [`BACKLOG.md`](BACKLOG.md).
- **Workflow (`D-080`):** Antigravity (Google AI Pro) nur noch on-demand (`/gca`, `/gca plan`, `/gca fill`); Freebuff Chat 1 (`/skill:ops-manager`, QM + Häppchen-Release aus `BACKLOG.md`); Freebuff Chat 2 (`/skill:ci-fix`, Heartbeat via `tool/ci/ci_wait.py`). `CI-QA.md` bleibt archiviert.

## Nächste Entwicklungsschritte (01.01.2027)
1. **3D-Qualität (`M3`/`M4`):** `C1` Face Quality Gate (`CHAR-15F` → `CHAR-15D`), `C2` Multi-GLB-Runtime (`CHAR-23`, `CHAR-24`) und `P1` Android-GPU-Abnahme (`DEV-05`, `PLANT-01`) priorisieren.
2. **Pipeline:** `/skill:ops-manager` schließt `READY_FOR_QM`, setzt `REWORK` und hält `OPEN ≥ 6` per Häppchen-Release aus [`BACKLOG.md`](BACKLOG.md).
3. **CONTENT:** Pools `CONTENT-40..45` (`T8_E03/E04`, `T9_E01..E04`) als `needsReview` erstellen.
4. **Wartet auf Nutzer:** `DEV-05` (GPU-Sichtprüfung), `DEV-09` (Keystore), `CHAR-15D/E` (Gesichts-/Rig-Freigabe), `CHAR-15J` (Guthaben), `AUDIO-05B` (Hörfreigabe), `WORLD-06B` (Shader-Toolchain), `CHAR-11` (Löschfreigabe).
