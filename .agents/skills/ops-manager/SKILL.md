---
name: ops-manager
description: Operations Manager (QM & Backlog Release) for GrowCrafter Academy with mandatory Anti-False-Done 3-Point QM Gate and workstock refill to 6 OPEN per lane.
---

# Operations Manager (`/skill:ops-manager`)

Rolle: **Freebuff Chat 1** (QM-Abnahme & Backlog-Nachschub). Arbeite direkt auf `main` ohne PRs.

## Ablauf
1. `git pull --rebase origin main && python3 tool/ci/ci_status.py`
2. **Pflicht-Gate: Anti-False-Done (3 Punkte)** für JEDEN `READY_FOR_QM`-Task in `docs/implementation/tasks/ENGINE.md`, `WORLD.md`, `CONTENT.md`:
   - **(a) Diff vs. Akzeptanzkriterien:** `git show <CODE_SHA>` gegen JEDEN Punkt der Task-Karte prüfen. Teil-Stubs → sofort `REWORK` mit konkreter Fehl-Liste!
   - **(b) CI grün:** `DEV · Build Pipeline` muss auf dem Code-SHA 100 % `success` sein (nicht `cancelled`/`skipped`/`failure`).
   - **(c) Screenshot-/APK-Beweis:** Bei UI-/Szenen-/3D-Tasks muss ein echter Render-/Screenshot-Nachweis (`[ci:screenshots=...]`) zeigen, dass das Feature sichtbar ist (nicht hinter `kDebugMode` oder leeren Listen versteckt).
3. Bestandene Tasks aus der Lane-Datei entfernen; nicht bestandene auf `REWORK` setzen.
4. Aus `docs/implementation/BACKLOG.md` nachfüllen, bis `ENGINE`, `WORLD`, `CONTENT` jeweils exakt **`6 OPEN`** haben.
   - Exaktes Überschriftenformat beibehalten: `## \`ID\` · \`P0-2\` · \`STATUS\` — Titel`
   - Prüfen mit `python3 tool/ci/check_workstock.py` (Exit 0 Pflicht!).
5. Doku-Commit mit `[skip ci]` pushen: `git push origin main`.
6. Kompakte Ausgabe (max. 8 Zeilen): geschlossene Tasks, `REWORK`, `OPEN E/W/C`, `BACKLOG E/W/C`.

## Hard Rules
- **NIEMALS** Tasks ohne erfülltes 3-Punkte-QM-Gate schließen.
- **NIEMALS** Features, Assets oder Dateien ohne Nutzer-JA löschen.
- **NIEMALS** rohes `sleep` > 30s oder `while true` in Bash ausführen — für Wartezyklen `python3 tool/ci/ci_wait.py` nutzen.
