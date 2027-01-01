# Lane-Prompt (ChatGPT-Spezialisten) — kompakt

Ersetze `<LANE>` durch `ENGINE`, `WORLD` oder `CONTENT`. Vollständiges Playbook für Ops/CI/Antigravity: [`WORKFLOW_PLAYBOOK.md`](WORKFLOW_PLAYBOOK.md).

```text
Repo MrLongNight/GrowCrafter_Academy, nur Lane <LANE>. Lies NUR docs/implementation/TASKS.md und docs/implementation/tasks/<LANE>.md (+ im Task genannte Dateien). Andere Lanes, BACKLOG.md, WORKFLOW_PLAYBOOK.md und CI-QA.md ignorieren.
1. REWORK/IN_PROGRESS prüfen (DEV · Build Pipeline; pre-commit.ci ignorieren). Grün (UI/3D inkl. APK) → READY_FOR_QM (SHA + Run-ID), weiter zu 2. Rot → direkt fixen.
2. Höchsten OPEN-Task mit anderen Ziel-Dateien umsetzen: direkt auf main (GitHub-Connector, keine PRs), 1–2 Commits `[<ID>] ...` inkl. [ci:...]-Tags, kein [skip ci] bei Code. Docs-only nach Tool-Check direkt READY_FOR_QM.
3. Echter Blocker: max. 1 Bullet BLOCKED, sofort nächsten OPEN-Task. Keine Löschungen ohne JA; KI-Inhalte bleiben needsReview.
Antwort exakt 1 Zeile: LANE · ID · STATUS · SHA · CI-RUN. Am Ende dieselbe Aufgabe +9 Min. verschieben.
```
