# Workflow-Playbook (`D-083` — `SLEEP`-Modus, `gca_<plattform>_<rolle>`-Skills, Blender & Watchdog)

> **Ziel:** Google AI Pro (Antigravity) nur noch für strategische Planung & komplexe Aufgaben on-demand nutzen; Freebuff übernimmt `/gca_fb_ops`, `/gca_fb_cifix` (+ `tool/ci/ci_wait.py`) und `/gca_fb_3d` (Blender 4.2.21 LTS lokal); die 3 ChatGPT-Lanes laufen token-minimal über `.agents/skills/gca_cgpt_*`. **Push-Alerts laufen zentral über `ops-watchdog.yml` — Freebuff braucht kein `ntfy`.**

## Rollen
| Stufe | Tool / Agent | Aufgabe | Aufruf / Takt |
| --- | --- | --- | --- |
| 0 | **CEO (Nutzer)** | Produktentscheidungen, `approved`, Lösch-/Optik-/Release-`JA` | bei Bedarf |
| 1 | **Antigravity (Google AI Pro)** | Strategischer Architekt: `BACKLOG.md` & `MILESTONES.md` planen, Repo-Hygiene, komplexe Bugfixes | **nur auf Abruf** (`/gca_agy_ctrl`, `/gca_agy_plan`, `/gca_agy_clean`) |
| 2 | **Freebuff Chat 1 (`/gca_fb_ops`)** | `READY_FOR_QM` per **Anti-False-Done 3-Punkte-Gate** prüfen, `REWORK` setzen, `STALLED` melden, **Häppchen aus `BACKLOG.md`** auf **`6 OPEN`** pro Lane freigeben | on-demand / periodisch |
| 3 | **Freebuff Chat 2 (`/gca_fb_cifix`)** | **Check-First**-Loop mit Heartbeat-Script `tool/ci/ci_wait.py`: rote `DEV · Build Pipeline` lokal fixen, bei Leerlauf/`SLEEP`/`PAUSED` sauber stoppen (`Exit 20`) | endliche Runden, Auto-Stopp |
| 3b | **Freebuff Chat 3 (`/gca_fb_3d`)** | Lokales **Blender 4.2.21 LTS** (Cycles CPU): Gesichts-Feinschliff (`--face-crop`), 22-Bone-Rigging (`D3D-RIG-01`), Blendshapes, 3D-Pflanzen & Quadruped-Rig (`c10`) | on-demand bei `D3D-*` |
| 4 | **3 ChatGPT-Spezialisten (`.agents/skills/`)** | Je Lauf exakt 1 Task direkt auf `main`, Antwort max. 1 Zeile (`(/gca_fb_3d)` überspringen!) | `RUNNING`: +9 Min. · `SLEEP`: +60 Min. · `PAUSED`: Stop |

## Warum `ci_wait.py` statt `sleep 600` (Freebuff)
- Freebuff führt `run_terminal_command` **synchron/blockierend** aus — rohes `sleep 600` oder `while true` friert den Chat stumm ein.
- `python3 tool/ci/ci_wait.py --max-seconds <S> --poll 30 --idle-stop <M>` prüft **zuerst**, sendet alle 30 s einen **flushed Heartbeat**, wacht bei CI-Fehler/neuem Commit/`READY_FOR_QM` sofort auf (`Exit 0`) und beendet sich bei Timeout (`Exit 10`) oder Leerlauf/`SLEEP`/`PAUSED` (`Exit 20`) sauber.

## Start-Prompts

### 1. Freebuff Chat 1 — Operations Manager (`/gca_fb_ops`)
Skill-Datei: [`.agents/skills/gca_fb_ops/SKILL.md`](../../.agents/skills/gca_fb_ops/SKILL.md) (in Freebuff Web einmalig als `gca_fb_ops` speichern).
```text
/gca_fb_ops
Führe einen Durchlauf aus: READY_FOR_QM mit dem 3-Punkte-QM-Gate prüfen, STALLED melden,
Lanes aus BACKLOG.md auf je 6 OPEN auffüllen und check_workstock.py --min-open 6 prüfen.
Kein Warten, keine PRs, max. 8 Zeilen Zusammenfassung.
```

### 2. Freebuff Chat 2 — CI & QA Fixer (`/gca_fb_cifix`)
Skill-Datei: [`.agents/skills/gca_fb_cifix/SKILL.md`](../../.agents/skills/gca_fb_cifix/SKILL.md) (in Freebuff Web einmalig als `gca_fb_cifix` speichern).
- **Test (ca. 2 Min.):**
```text
/gca_fb_cifix
Starte einen PRODUKTIVTEST mit max. 2 Runden.
Warten NUR mit: python3 tool/ci/ci_wait.py --max-seconds 60 --poll 30 --idle-stop 40
Kein rohes sleep, kein while true. Am Ende 3 Zeilen Status und STOP.
```
- **Produktiv (nach bestandenem Test):**
```text
/gca_fb_cifix
Starte bis zu 18 Runden direkt auf main.
Warten NUR mit: python3 tool/ci/ci_wait.py --max-seconds 600 --poll 30 --idle-stop 40
Bei Exit 20 (Idle-Stop / SLEEP / PAUSED) sofort 3 Zeilen Status ausgeben und STOP.
```

### 3. ChatGPT-Spezialisten (`ENGINE`, `WORLD`, `CONTENT`) via `.agents/skills/`
Skill-Dateien liegen direkt im Repo unter `.agents/skills/gca_cgpt_engine|gca_cgpt_world|gca_cgpt_content/SKILL.md`. Einmalig den **Skill-Router** aus [`LANE_PROMPT.md`](LANE_PROMPT.md) in den ChatGPT Custom Instructions hinterlegen — danach in den Aufgaben nur noch:
- `/gca_cgpt_engine Führe genau einen ENGINE-Lauf auf main aus (Takt gemäß ops/pipeline_control.json).`
- `/gca_cgpt_world Führe genau einen WORLD-Lauf auf main aus (Takt gemäß ops/pipeline_control.json).`
- `/gca_cgpt_content Führe genau einen CONTENT-Lauf auf main aus (Takt gemäß ops/pipeline_control.json).`

*(Optional für ChatGPT Plus: Custom GPTs aus [`gpts/GCA-Engine.md`](gpts/GCA-Engine.md), [`gpts/GCA-World.md`](gpts/GCA-World.md), [`gpts/GCA-Content.md`](gpts/GCA-Content.md) mit `@GCA-*`. 3D-Charakter-Builds triggert `WORLD` vollautomatisch über `tools/character_factory/kaggle/dispatch_queue.json` → `char-kaggle.yml`.)*

### 4. Antigravity Steuerbefehle (nur bei Bedarf)
- `/gca_agy_ctrl` — Kompakter Live-Status (`ci_status.py` + `pending_user_decisions.md`, max. 10 Zeilen).
- `/gca_agy_ctrl start` / `sleep` / `stop` — Pipeline-Schalter (`START_ALL` / `SLEEP` / `STOP_ALL`).
- `/gca_agy_ctrl fill` — Lanes sofort aus `BACKLOG.md` auf `6/6/6` auffüllen.
- `/gca_agy_ctrl plan` (oder `/gca_agy_plan`) — Strategische Prüfung + `BACKLOG.md` & `MILESTONES.md` nachfüllen.
- `/gca_agy_ctrl fix` — Direkter CI-Fix auf `main` (Fallback für Freebuff Chat 2).
- `/gca_agy_ctrl apk` — Manueller `DEV · Build Pipeline`-Lauf auf `main`.
- `/gca_agy_ctrl ja <ID>` / `/gca_agy_ctrl nein <ID>` — Offene Nutzer-Entscheidung schließen und in der Lane umsetzen.
- `/gca_agy_clean` — Repo-Aufräum- & Hygiene-Audit (`scripts/audit.py`).

## Smart Alerts (`ntfy`) & Event-Log
- **Zentrales Push-Gate:** [`.github/workflows/ops-watchdog.yml`](../../.github/workflows/ops-watchdog.yml) (`tool/ci/notify_gate.py`) läuft alle 30 Min. + nach `DEV · Build Pipeline` / `CHAR · Kaggle GPU Pipeline` (0 LLM-Tokens, mit Deduplizierung). Voraussetzung: Secret `NTFY_TOPIC` in GitHub *Settings → Secrets and variables → Actions* anlegen.
- **Event-Log:** `ops/events.ndjson` (append-only, 1 kompakte JSON-Zeile pro Ereignis via `python3 tool/ci/append_event.py`).
- **Hybrid-Kommunikation (`D-081`):** Lanes + Freebuff bleiben auf schnellen Repo-Dateien + `ops/events.ndjson` + `dispatch_queue.json` (minimale API-Calls); nur CEO-Abnahmen & Notfälle laufen über `ntfy`-Alerts + optionale GitHub Issues (`needs:ceo`).

### Start-Prompt Freebuff Chat 3 (`/gca_fb_3d`)
Skill-Datei: [`.agents/skills/gca_fb_3d/SKILL.md`](../../.agents/skills/gca_fb_3d/SKILL.md) · Task-Liste: [`tasks/3D_DESIGNER.md`](tasks/3D_DESIGNER.md)
```text
/gca_fb_3d
Arbeite D3D-RIG-01 (c01_spieler_hoodie mit projiziertem Gesicht riggen & ins Spiel übernehmen)
und D3D-FACE-01 (c07_frau_dutt_bomberjacke Gesicht ohne Dutt/„Bart“ neu projizieren) mit lokalem Blender 4.2.21 LTS ab.
```

## Schnellstart, Schlummer-Modus (`SLEEP`) & Control-PWA (`D-084`)
- **Mobile Control-PWA (empfohlen, `D-087`):** `ops/control_pwa/` (GitHub Pages: `https://mrlongnight.github.io/GrowCrafter_Academy/`) — 5 Tabs: 1-Tap `START / SLEEP (15|20|30m) / STOP / ALERTS`, **`Abnahme`** (großer APK-Download, CEO-Entscheidungen inkl. 3D-Vorschaubild, APK-Tests via `ops/ceo_inbox.json` & `ops-ceo-action.yml` ohne extra Token-Rechte), 4 Lanes (`ENGINE`, `WORLD`, `CONTENT`, `D3D`), Live-Status + `ntfy`-Alerts & Prompt-Copier.
- **Handy (GitHub App → Actions):** **`OPS · Pipeline Switch (START / SLEEP / STOP)`** → `SLEEP` (Default, `sleep_minutes`: `15`/`20`/`30`), `START_ALL`, `STOP_ALL` oder `PAUSE_ALERTS_ONLY`.
- **Antigravity:** `/gca_agy_ctrl sleep`, `/gca_agy_ctrl start` bzw. `/gca_agy_ctrl stop`.

| Modus (`ops/pipeline_control.json`) | ChatGPT-Lanes (`gca_cgpt_*`) | Freebuff `/gca_fb_cifix` & `/gca_fb_3d` | `ops-watchdog.yml` (`ntfy`) | Aufwecken |
| --- | --- | --- | --- | --- |
| **`START_ALL` (`RUNNING`)** | Arbeiten normal (**+9 Min.**) | Laufen normal | Alerts **AN** | aktiv |
| **`SLEEP` (Schlummer-Modus)** | Keine Arbeit (**+20 Min.**, wählbar `15/20/30`) | Stoppen sofort (`Exit 20`, `PIPELINE_SLEEP`) | **0 Alerts** | **`START_ALL`** (≤ `sleepMinutes` automatisch!) |
| **`STOP_ALL` (`PAUSED`)** | **Nicht** neu planen (Hard-Stop) | Stoppen sofort (`Exit 20`, `PIPELINE_PAUSED`) | **0 Alerts** | `START_ALL` + Wecker manuell neu starten |
