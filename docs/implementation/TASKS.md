# Task-Index (3 Spezialisten-Lanes)

> **Gesamtplan:** [`MVP-Implementierungsplan.md`](MVP-Implementierungsplan.md) · **Playbook (Ops/CI/Strategie):** [`WORKFLOW_PLAYBOOK.md`](WORKFLOW_PLAYBOOK.md) · **Reserve (nicht von Lanes lesen):** [`BACKLOG.md`](BACKLOG.md) · **Entscheidungen:** `D-075`–`D-079`

| Lane | Datei | Thema | Ziel-Vorrat |
| --- | --- | --- | --- |
| `ENGINE` | [`tasks/ENGINE.md`](tasks/ENGINE.md) | CI, Simulation, Balance, Compliance & Release | **≥ 4–6 `OPEN`** |
| `WORLD` | [`tasks/WORLD.md`](tasks/WORLD.md) | Szenen, Editor, Stadtkarte, S04-Growzelt, 3D & Charakter | **≥ 4–6 `OPEN`** |
| `CONTENT` | [`tasks/CONTENT.md`](tasks/CONTENT.md) | Lerninhalte, Fragenpools, l10n & Audio | **≥ 4–6 `OPEN`** |

## Kurzregeln für alle 3 Spezialisten-Lanes
1. **Ein Task pro Lauf:** `REWORK` > laufenden `IN_PROGRESS`-Task prüfen > höchster `OPEN`-Task (`P0` → `P1` → `P2`). Keine Datei-Überschneidung mit laufendem Task.
2. **Direkt auf `main`:** Keine PRs, kein Branch, kein Rebase. 1–2 fokussierte Commits `[<TASK-ID>] …`, kein `[skip ci]` bei Code.
3. **Docs-only ohne CI (`D-076`):** Reine `docs/**`-Tasks (`CONTENT`) nach Tool-Check direkt `READY_FOR_QM` mit Commit-SHA setzen.
4. **Code-/UI-Tasks:** `READY_FOR_QM` erst bei grünem `DEV · Build Pipeline`-Lauf (UI/3D inkl. `Schicht 3 · Build Android APK`). `pre-commit.ci` ignorieren.
5. **Kein Leerlauf:** Echte fachliche Blocker max. 1 Bullet `BLOCKED`, sofort nächsten `OPEN`-Task wählen.
6. **Grenzen & Ausgabe:** Keine Löschungen ohne Nutzer-`JA`; KI-Inhalte bleiben `needsReview`; keine CI-Logs/Fragen in Lane-Dateien; Antwort exakt 1 Zeile: `LANE · ID · STATUS · SHA · CI-RUN`.

## Ergänzung D-080 bis D-084 (2027-01-01/02)
- **Eindeutiges Task-ID-Schema (`D-082`):** `<AGENT>-<BEREICH>-<NR>` — **`ENG-*`** (`tasks/ENGINE.md`), **`WLD-*`** (`tasks/WORLD.md`), **`CNT-*`** (`tasks/CONTENT.md`), **`D3D-*`** ([`tasks/3D_DESIGNER.md`](tasks/3D_DESIGNER.md), Freebuff `/gca_fb_3d` — voll in `check_workstock.py`, `ci_status.py`, `notify_gate.py`, `append_event.py` & `BACKLOG.md` integriert). Alt-IDs laufen rückwärtskompatibel aus.
- **1-Klick Start/Sleep/Stop & Control-PWA (`D-083`/`D-084`):** `ops/pipeline_control.json` + [`.github/workflows/ops-pipeline-switch.yml`](../../.github/workflows/ops-pipeline-switch.yml) + mobile Web-App **`ops/control_pwa/`** (`START_ALL` / `SLEEP` `15|20|30m` Default **`20m`** / `STOP_ALL` / `PAUSE_ALERTS_ONLY`) oder `/gca_agy_ctrl start|sleep|stop`.
  - `SLEEP`: keine Arbeit, 0 Alerts, Freebuff stoppt sofort (`Exit 20`), ChatGPT-Lanes planen sich **`+<sleepMinutes> Min.`** (Default `+20 Min.`) neu.
- **Meilensteine (`M1–M4`):** [`docs/implementation/MILESTONES.md`](MILESTONES.md) · **3D-Masterplan:** [`3D_MODELS_MASTER_PLAN.md`](../architecture/3D_MODELS_MASTER_PLAN.md)
- **Freebuff Skills:** `/gca_fb_ops`, `/gca_fb_cifix` (`tool/ci/ci_wait.py`), `/gca_fb_3d` (Blender 4.2.21 LTS lokal).
- **ChatGPT-Skills (`.agents/skills/`):** `/gca_cgpt_engine`, `/gca_cgpt_world`, `/gca_cgpt_content`.
- **Alerts & Events:** `ops/events.ndjson` (`tool/ci/append_event.py`) + zentraler Watchdog [`.github/workflows/ops-watchdog.yml`](../../.github/workflows/ops-watchdog.yml) (`NTFY_TOPIC`).
