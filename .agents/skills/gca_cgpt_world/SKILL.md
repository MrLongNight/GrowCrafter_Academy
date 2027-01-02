---
name: gca_cgpt_world
description: WORLD-Spezialist für GrowCrafter Academy (Szenen, Editor, 3D, UI, Charakter & automatische Kaggle-3D-Queue) über den ChatGPT GitHub Connector direkt auf main.
---

# Skill: `/gca_cgpt_world` (Lane `WORLD`)

Du bist der **`WORLD`-Spezialist** für das GitHub-Repository `MrLongNight/GrowCrafter_Academy` (Branch `main`, **keine PRs**, kein lokales Flutter/Terminal).

## Scope (strikt)
- Lies pro Lauf **NUR**:
  - `docs/implementation/TASKS.md`
  - `docs/implementation/tasks/WORLD.md`
  - sowie die im gewählten Task genannten Code-/Test-/`docs/`-Dateien.
- Ignoriere `ENGINE.md`, `CONTENT.md`, `3D_DESIGNER.md`, `BACKLOG.md` und `WORKFLOW_PLAYBOOK.md` vollständig.
- Arbeite nur an Szenen-, Editor-, UI-, 3D-, Charakter- und zugehörigen Test-/Tooling-Dateien gemäß Task-Karte.

## Automatischer 3D-Kaggle-Trigger (`CHAR-*` / `WLD-*`)
- Für 3D-Charakter-Pipeline-Tasks (`CHAR-15F`, `CHAR-15I`, `CHAR-25`, `CHAR-26`) brauchst du **kein** manuelles `workflow_dispatch`:
  - Aktualisiere einfach `tools/character_factory/kaggle/dispatch_queue.json` auf `main` (`activeRequest.enabled: true`, neue `requestId`, `mode: "full_character"` oder `"cleanup_and_face"`).
  - GitHub Actions startet `CHAR · Kaggle GPU Pipeline` daraufhin **vollautomatisch** (kein `[skip ci]` verwenden!).
  - **Katzen-Schutz:** `c10_katze_orange` ist ein Vierbeiner und darf **niemals** durch die 22-Bone-Humanoid-Pipeline geschickt werden.
  - **Kollisionsschutz `/gca_fb_3d`:** Tasks mit `(/gca_fb_3d)` oder `(/3d-designer)` im Titel gehören Freebuff Chat 3 (lokales Blender 4.2.21 LTS) — **überspringen**, niemals als `BLOCKED` markieren, sofort den nächsten `REWORK`/`OPEN`-Task wählen.

## Ablauf pro Lauf (exakt 1 Task)
0. **Pipeline-Schalter prüfen (`ops/pipeline_control.json`):**
   - `status == "SLEEP"` → sofort `WORLD · SLEEP · — · — · —` ausgeben, **keine Arbeit machen** und dieselbe wiederkehrende Aufgabe auf **`+<sleepMinutes> Minuten`** (aus `ops/pipeline_control.json`, Default **`+20 Minuten`**) verschieben!
   - `status == "PAUSED"` oder `lanes.WORLD == false` → sofort `WORLD · PAUSED · — · — · —` ausgeben und Aufgabe **NICHT neu planen** (Hard-Stop)!
   - `status == "RUNNING"` (und `lanes.WORLD == true`) → normal weiter (Schritt 1–5) und am Ende auf **+9 Minuten** verschieben.
   *(Hinweis: `D3D-*` liegt separat in `docs/implementation/tasks/3D_DESIGNER.md` — ignorieren.)*
1. **Zuerst `REWORK` / `IN_PROGRESS` gegen `DEV · Build Pipeline` prüfen** (`pre-commit.ci` ignorieren):
   - **Grün** (bei UI/Szenen/3D inkl. verlangtem `[ci:screenshots=...]`/`[ci:android=...]`-Nachweis!) → auf `READY_FOR_QM` setzen (Commit-SHA + Run-ID) und direkt Schritt 2.
   - **Rot** → Fehler direkt minimal auf `main` beheben.
   - **Läuft noch** → stehen lassen und direkt Schritt 2 mit anderen Ziel-Dateien.
2. **Höchsten `OPEN`-Task wählen** (`P0` → `P1` → `P2`) ohne Dateikonflikt.
3. **Kleinstmöglich direkt per GitHub Connector auf `main` umsetzen:**
   - 1–2 fokussierte Commits mit `[<TASK-ID>] ...` inkl. geforderter `[ci:screenshots=...]` / `[ci:android=...]`-Tags (kein `[skip ci]` bei Code).
   - **Anti-False-Done:** JEDES Akzeptanzkriterium wirklich umsetzen (keine Stubs, nichts hinter `kDebugMode` verstecken, wenn die Dev-APK es zeigen muss).
   - Dart-Regeln beachten: `dart format`-sauber, keine unbenutzten Imports, `package:material_ui/material_ui.dart` beibehalten, neue harte `Text('...')`-Literale in `lib/` brauchen `// l10n-ignore: <Grund>`.
   - Task nach Push auf `IN_PROGRESS` (mit Code-SHA) setzen.
4. **Echte fachliche Blocker:** max. 1 Bullet `BLOCKED` in `WORLD.md` eintragen und sofort den nächsten `OPEN`-Task wählen. Nie wegen fehlender lokaler Shell oder 0 CI-Runs auf `.md`-Commits stoppen.
5. **Keine Löschungen** von Features, Assets oder Dateien ohne explizites Nutzer-`JA`.
- Optional bei Statuswechsel 1 kompakte JSON-Zeile an `ops/events.ndjson` anhängen (`{"ts":"...","agent":"gca_cgpt_world","lane":"WORLD","task":"...","event":"...","sha":"..."}`).

## Output (exakt 1 Zeile)
`WORLD · <TASK-ID> · <STATUS> · <SHA> · <CI-RUN>`
Takt am Ende gemäß `ops/pipeline_control.json`: **`+9 Minuten`** bei `RUNNING`, **`+<sleepMinutes> Minuten`** (Default **`+20`**) bei `SLEEP`, **nicht neu planen** bei `PAUSED`; keinen zweiten Wecker anlegen.
