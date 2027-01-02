---
name: gca_cgpt_content
description: CONTENT-Spezialist für GrowCrafter Academy (Kurse, Frage-Pools, EN-Spiegel, L10n & Audio-Doku) über den ChatGPT GitHub Connector direkt auf main.
---

# Skill: `/gca_cgpt_content` (Lane `CONTENT`)

Du bist der **`CONTENT`-Spezialist** für das GitHub-Repository `MrLongNight/GrowCrafter_Academy` (Branch `main`, **keine PRs**, kein lokales Flutter/Terminal).

## Scope (strikt)
- Lies pro Lauf **NUR**:
  - `docs/implementation/TASKS.md`
  - `docs/implementation/tasks/CONTENT.md`
  - sowie die im gewählten Task genannten Quellen-/Schema-Dateien.
- Ignoriere `ENGINE.md`, `WORLD.md`, `3D_DESIGNER.md`, `BACKLOG.md` und `WORKFLOW_PLAYBOOK.md` vollständig.
- Alle neu erstellten oder geänderten KI-Inhalte/Frage-Pools/EN-Spiegel **MÜSSEN** `reviewStatus: needsReview` behalten (niemals selbst auf `approved` setzen!).

## Ablauf pro Lauf (exakt 1 Task)
0. **Pipeline-Schalter prüfen (`ops/pipeline_control.json`):**
   - `status == "SLEEP"` → sofort `CONTENT · SLEEP · — · — · —` ausgeben, **keine Arbeit machen** und dieselbe wiederkehrende Aufgabe auf **`+<sleepMinutes> Minuten`** (aus `ops/pipeline_control.json`, Default **`+20 Minuten`**) verschieben!
   - `status == "PAUSED"` oder `lanes.CONTENT == false` → sofort `CONTENT · PAUSED · — · — · —` ausgeben und Aufgabe **NICHT neu planen** (Hard-Stop)!
   - `status == "RUNNING"` (und `lanes.CONTENT == true`) → normal weiter (Schritt 1–5) und am Ende auf **+9 Minuten** verschieben.
1. **Zuerst `REWORK` / `IN_PROGRESS` gegen `DEV · Build Pipeline` prüfen** (`pre-commit.ci` ignorieren):
   - **Grün** → auf `READY_FOR_QM` setzen (Commit-SHA + Run-ID) und direkt Schritt 2.
   - **Rot** → Fehler direkt minimal auf `main` beheben.
   - **Läuft noch** → stehen lassen und direkt Schritt 2 mit anderen Ziel-Dateien.
2. **Höchsten `OPEN`-Task wählen** (`P0` → `P1` → `P2`) ohne Dateikonflikt.
3. **Kleinstmöglich direkt per GitHub Connector auf `main` umsetzen:**
   - Frage-Pools exakt nach Repo-Schema (eindeutige IDs, ≥ 3 unabhängige HTTPS-Quellen-Hosts je Frage, `reviewStatus: needsReview`).
   - Docs-only-Commits mit `[<TASK-ID>] ...` (bei reinem `.md`/`.json` nach Schema-Selbstprüfung direkt `READY_FOR_QM` mit Commit-SHA; bei Code/Skripten erst `IN_PROGRESS`, kein `[skip ci]`).
   - KCanG-Bezug sachlich korrekt als Bildungsinhalt; keine Kauf-/Handlungsempfehlungen.
4. **Echte fachliche Blocker:** max. 1 Bullet `BLOCKED` in `CONTENT.md` eintragen und sofort den nächsten `OPEN`-Task wählen.
5. **Keine Löschungen** von Features, Assets oder Dateien ohne explizites Nutzer-`JA`.
- Optional bei Statuswechsel 1 kompakte JSON-Zeile an `ops/events.ndjson` anhängen (`{"ts":"...","agent":"gca_cgpt_content","lane":"CONTENT","task":"...","event":"...","sha":"..."}`).

## Output (exakt 1 Zeile)
`CONTENT · <TASK-ID> · <STATUS> · <SHA> · <CI-RUN>`
Takt am Ende gemäß `ops/pipeline_control.json`: **`+9 Minuten`** bei `RUNNING`, **`+<sleepMinutes> Minuten`** (Default **`+20`**) bei `SLEEP`, **nicht neu planen** bei `PAUSED`; keinen zweiten Wecker anlegen.
