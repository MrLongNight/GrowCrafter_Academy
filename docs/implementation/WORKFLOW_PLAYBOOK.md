# Workflow-Playbook (`D-081` — Hybrid-Modell mit `.agents/skills/`, Blender & Watchdog)

> **Ziel:** Google AI Pro (Antigravity) nur noch für strategische Planung & komplexe Aufgaben on-demand nutzen; Freebuff übernimmt `/ops-manager`, `/ci-fix` (+ `tool/ci/ci_wait.py`) und `/3d-designer` (Blender 4.2.21 LTS lokal); die 3 ChatGPT-Lanes laufen token-minimal über `.agents/skills/gca-*`. **Push-Alerts laufen zentral über `ops-watchdog.yml` — Freebuff braucht kein `ntfy`.**

## Rollen
| Stufe | Tool / Agent | Aufgabe | Aufruf / Takt |
| --- | --- | --- | --- |
| 0 | **CEO (Nutzer)** | Produktentscheidungen, `approved`, Lösch-/Optik-/Release-`JA` | bei Bedarf |
| 1 | **Antigravity (Google AI Pro)** | Strategischer Architekt: `BACKLOG.md` & `MILESTONES.md` planen, komplexe Bugfixes | **nur auf Abruf** (`/gca`, `/gca fill`, `/gca plan`, `/gca fix`, `/gca apk`) |
| 2 | **Freebuff Chat 1 (`/ops-manager`)** | `READY_FOR_QM` per **Anti-False-Done 3-Punkte-Gate** prüfen, `REWORK` setzen, `STALLED` melden, **Häppchen aus `BACKLOG.md`** auf **`6 OPEN`** pro Lane freigeben | on-demand / periodisch |
| 3 | **Freebuff Chat 2 (`/ci-fix`)** | **Check-First**-Loop mit Heartbeat-Script `tool/ci/ci_wait.py`: rote `DEV · Build Pipeline` lokal fixen, bei Leerlauf sauber stoppen (`Exit 20`) | endliche Runden, Auto-Stopp |
| 3b | **Freebuff Chat 3 (`/3d-designer`)** | Lokales **Blender 4.2.21 LTS** (Cycles CPU): Gesichts-Feinschliff (`--face-crop`), 22-Bone-Rigging (`CHAR-15E`), Blendshapes, 3D-Pflanzen & Quadruped-Rig (`c10`) | on-demand bei `CHAR-*`/`PLANT-*` |
| 4 | **3 ChatGPT-Spezialisten (`.agents/skills/`)** | Je Lauf exakt 1 Task direkt auf `main`, Antwort max. 1 Zeile (`(/3d-designer)` überspringen!) | 9-Min.-Trigger mit `/gca-engine`, `/gca-world`, `/gca-content` |

## Warum `ci_wait.py` statt `sleep 600` (Freebuff)
- Freebuff führt `run_terminal_command` **synchron/blockierend** aus — rohes `sleep 600` oder `while true` friert den Chat stumm ein.
- `python3 tool/ci/ci_wait.py --max-seconds <S> --poll 30 --idle-stop <M>` prüft **zuerst**, sendet alle 30 s einen **flushed Heartbeat**, wacht bei CI-Fehler/neuem Commit/`READY_FOR_QM` sofort auf (`Exit 0`) und beendet sich bei Timeout (`Exit 10`) oder Leerlauf (`Exit 20`) sauber.

## Start-Prompts

### 1. Freebuff Chat 1 — Operations Manager (`/ops-manager`)
Skill-Datei: [`.agents/skills/ops-manager/SKILL.md`](../../.agents/skills/ops-manager/SKILL.md) (in Freebuff Web einmalig als `ops-manager` speichern).
```text
/ops-manager
Führe einen Durchlauf aus: READY_FOR_QM mit dem 3-Punkte-QM-Gate prüfen, STALLED melden,
Lanes aus BACKLOG.md auf je 6 OPEN auffüllen und check_workstock.py --min-open 6 prüfen.
Kein Warten, keine PRs, max. 8 Zeilen Zusammenfassung.
```

### 2. Freebuff Chat 2 — CI & QA Fixer (`/ci-fix`)
Skill-Datei: [`.agents/skills/ci-fix/SKILL.md`](../../.agents/skills/ci-fix/SKILL.md) (in Freebuff Web einmalig als `ci-fix` speichern).
- **Test (ca. 2 Min.):**
```text
/ci-fix
Starte einen PRODUKTIVTEST mit max. 2 Runden.
Warten NUR mit: python3 tool/ci/ci_wait.py --max-seconds 60 --poll 30 --idle-stop 40
Kein rohes sleep, kein while true. Am Ende 3 Zeilen Status und STOP.
```
- **Produktiv (nach bestandenem Test):**
```text
/ci-fix
Starte bis zu 18 Runden direkt auf main.
Warten NUR mit: python3 tool/ci/ci_wait.py --max-seconds 600 --poll 30 --idle-stop 40
Bei Exit 20 (Idle-Stop) sofort 3 Zeilen Status ausgeben und STOP.
```

### 3. ChatGPT-Spezialisten (`ENGINE`, `WORLD`, `CONTENT`) via `.agents/skills/`
Skill-Dateien liegen direkt im Repo unter `.agents/skills/gca-engine|gca-world|gca-content/SKILL.md`. Einmalig den **Skill-Router** aus [`LANE_PROMPT.md`](LANE_PROMPT.md) in den ChatGPT Custom Instructions hinterlegen — danach in den 9-Min.-Aufgaben nur noch:
- `/gca-engine Führe genau einen ENGINE-Lauf auf main aus und plane die Aufgabe +9 Min. neu.`
- `/gca-world Führe genau einen WORLD-Lauf auf main aus und plane die Aufgabe +9 Min. neu.`
- `/gca-content Führe genau einen CONTENT-Lauf auf main aus und plane die Aufgabe +9 Min. neu.`

*(Optional für ChatGPT Plus: Custom GPTs aus [`gpts/GCA-Engine.md`](gpts/GCA-Engine.md), [`gpts/GCA-World.md`](gpts/GCA-World.md), [`gpts/GCA-Content.md`](gpts/GCA-Content.md) mit `@GCA-*`. 3D-Charakter-Builds triggert `WORLD` vollautomatisch über `tools/character_factory/kaggle/dispatch_queue.json` → `char-kaggle.yml`.)*

### 4. Antigravity Steuerbefehle (nur bei Bedarf)
- `/gca` — Kompakter Live-Status (`ci_status.py` + `pending_user_decisions.md`, max. 10 Zeilen).
- `/gca fill` — Lanes sofort aus `BACKLOG.md` auf `6/6/6` auffüllen.
- `/gca plan` — Strategische Prüfung + `BACKLOG.md` & `MILESTONES.md` nachfüllen.
- `/gca fix` — Direkter CI-Fix auf `main` (Fallback für Freebuff Chat 2).
- `/gca apk` — Manueller `DEV · Build Pipeline`-Lauf auf `main`.
- `/gca ja <ID>` / `/gca nein <ID>` — Offene Nutzer-Entscheidung schließen und in der Lane umsetzen.

## Smart Alerts (`ntfy`) & Event-Log
- **Zentrales Push-Gate:** [`.github/workflows/ops-watchdog.yml`](../../.github/workflows/ops-watchdog.yml) (`tool/ci/notify_gate.py`) läuft alle 30 Min. + nach `DEV · Build Pipeline` / `CHAR · Kaggle GPU Pipeline` (0 LLM-Tokens, mit Deduplizierung). Voraussetzung: Secret `NTFY_TOPIC` in GitHub *Settings → Secrets and variables → Actions* anlegen.
- **Event-Log:** `ops/events.ndjson` (append-only, 1 kompakte JSON-Zeile pro Ereignis via `python3 tool/ci/append_event.py`).
- **Hybrid-Kommunikation (`D-081`):** Lanes + Freebuff bleiben auf schnellen Repo-Dateien + `ops/events.ndjson` + `dispatch_queue.json` (minimale API-Calls); nur CEO-Abnahmen & Notfälle laufen über `ntfy`-Alerts + optionale GitHub Issues (`needs:ceo`).

### Start-Prompt Freebuff Chat 3 (`/3d-designer`)
Skill-Datei: [`.agents/skills/3d-designer/SKILL.md`](../../.agents/skills/3d-designer/SKILL.md) · Task-Liste: [`tasks/3D_DESIGNER.md`](tasks/3D_DESIGNER.md)
```text
/3d-designer
Arbeite D3D-RIG-01 (c01_spieler_hoodie mit projiziertem Gesicht riggen & ins Spiel übernehmen)
und D3D-FACE-01 (c07_frau_dutt_bomberjacke Gesicht ohne Dutt/„Bart“ neu projizieren) mit lokalem Blender 4.2.21 LTS ab.
```

## Schnellstart & 1-Klick-Stopp (`D-082`)
- **Handy (GitHub App → Actions):** **`OPS · Pipeline Switch (START / STOP)`** → `STOP_ALL`, `START_ALL` oder `PAUSE_ALERTS_ONLY`.
- **Antigravity:** `/gca stop` bzw. `/gca start`.
- **Wirkung von `STOP_ALL`:** Schreibt `ops/pipeline_control.json` (`status: "PAUSED"`): ChatGPT-Skills planen sich **nicht** neu, Freebuff `/ci-fix` (`ci_wait.py`) beendet sich mit `Exit 20` und `ops-watchdog.yml` sendet **0 `ntfy`-Alerts**.
