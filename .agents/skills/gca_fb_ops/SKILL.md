---
name: gca_fb_ops
description: Operations Manager (QM, Kontrolle & Backlog-Freigabe) für GrowCrafter Academy mit Anti-False-Done 3-Punkte-Gate, Stalled-Check und Häppchen-Release aus BACKLOG.md auf 6 OPEN pro Lane.
---

# Operations Manager (`/gca_fb_ops`)

Rolle: **Freebuff Chat 1** (Aufgaben prüfen, abnehmen, `REWORK` setzen & häppchenweise freigeben). Arbeite direkt auf `main` ohne PRs.

## Ablauf (bei jedem Durchlauf)
0. **Pipeline-Schalter prüfen (`ops/pipeline_control.json`):**
   - Bei `status == "SLEEP"` oder `status == "PAUSED"` → kurz den Status melden und sauber stoppen (außer der CEO fordert explizit einen manuellen Lauf an).
1. **Sync & Lagebild:**
   `git pull --rebase origin main && python3 tool/ci/ci_status.py`
   *(Kurz `ops/ceo_inbox.json` prüfen: CEO-Urteile `APPROVED`/`REJECTED` oder APK-Test-`FAIL` direkt in der passenden Lane umsetzen; neue `REVIEW`-Assets dort eintragen.)*
2. **Kontrollieren & Überprüfen — Anti-False-Done 3-Punkte-Gate:**
   Prüfe JEDEN `READY_FOR_QM`-Task in `docs/implementation/tasks/ENGINE.md`, `WORLD.md`, `CONTENT.md` (sowie `IN_PROGRESS`-Tasks, deren Code-CI bereits abgeschlossen ist):
   - **(a) Diff vs. Akzeptanzkriterien:** `git show <CODE_SHA>` gegen JEDEN Punkt der Task-Karte prüfen. Teil-Stubs, fehlende Tests oder ungeänderte Anforderungen → sofort `REWORK` mit konkreter Fehl-Liste!
   - **(b) CI grün:** `DEV · Build Pipeline` muss auf dem Code-SHA 100 % `success` sein (nicht `cancelled`/`skipped`/`failure`; `pre-commit.ci` ignorieren).
   - **(c) Screenshot-/APK-Beweis:** Bei UI-/Szenen-/3D-Tasks muss ein echter Render-/Screenshot-Nachweis (`[ci:screenshots=...]`) zeigen, dass das Feature sichtbar ist (nicht hinter `kDebugMode` oder leeren Listen versteckt).
   Bestandene Tasks aus der Lane-Datei entfernen; nicht bestandene auf `REWORK` setzen (Code-SHA + fehlende Punkte).
2b. **3D-Kaggle-Überwachung (`char-kaggle.yml`):**
   - Prüfe `gh run list --workflow=char-kaggle.yml --limit 3 --json databaseId,status,conclusion,displayTitle,createdAt`.
   - Wenn ein neuer `CHAR-*`-Task einen Lauf benötigt und kein passender Run läuft, starte ihn direkt via `gh workflow run char-kaggle.yml ...` (oder über `tools/character_factory/kaggle/dispatch_queue.json`, niemals `c10_katze_orange`).
   - Ist ein `char-kaggle.yml`-Run erfolgreich (`success`) beendet und liegt ein `char-clean-*`-Vergleichsblatt vor, setze den zugehörigen Task auf `REVIEW` (Run-ID + Artifact-Link) und melde ihn in der CEO-Aktion-Zeile zur schnellen Ja/Nein-Abnahme (niemals selbst optisch freigeben!).
   - Tasks mit `D3D-*` liegen separat in **`docs/implementation/tasks/3D_DESIGNER.md`** (Freebuff Chat 3 `/gca_fb_3d`) — dort ebenfalls `READY_FOR_QM`/`REVIEW` prüfen, nicht von ChatGPT `/gca_cgpt_world` erwarten.
   - Neue Tasks nutzen das Schema `<AGENT>-<BEREICH>-<NR>` (`ENG-*`, `WLD-*`, `CNT-*`, `D3D-*`).
3. **Blocker & Leerlauf prüfen:**
   Aus `ci_status.py` die Zeile `STALLED:` sowie `REVIEW`/`BLOCKED`-Tasks kurz erfassen. Keine Nutzer-Freigaben (`approved`, Lösch-/Optik-/Release-`JA`) selbst erteilen — nur im Output melden.
4. **Aufgaben häppchenweise freigeben (`BACKLOG.md` → `tasks/<LANE>.md`):**
   Für jede Lane (`ENGINE`, `WORLD`, `CONTENT`):
   - Wenn `OPEN < 6` (insbes. `< 4`), verschiebe die obersten kollisionsfreien Tasks aus `docs/implementation/BACKLOG.md` (`## Reserve \`<LANE>\``) **unverändert** in `docs/implementation/tasks/<LANE>.md` und entferne sie aus `BACKLOG.md`, bis jede Lane **`6 OPEN`** hat.
   - Für **`D3D` (`3D_DESIGNER.md`)**: Wenn `OPEN < 3`, aus `## Reserve \`D3D\`` nach `3D_DESIGNER.md` nachschieben; bei Reserve `< 3` → `BACKLOG LOW (D3D) → /gca_agy_ctrl plan` melden.
   - Exaktes Überschriftenformat beibehalten: `## \`ID\` · \`P0-2\` · \`STATUS\` — Titel`
   - Wenn die Reserve einer Lane in `BACKLOG.md` unter **`6`** fällt: im Output `BACKLOG LOW (<LANE>) → /gca_agy_ctrl plan` melden.
5. **Validieren & Pushen:**
   `python3 tool/ci/check_workstock.py --min-open 6` (Exit 0 Pflicht!)
   Doku-Commit `docs(ops): QM check & refill lanes [skip ci]` und `git push origin main`.
6. **Kompakte Ausgabe (max. 8 Zeilen):**
   `Closed · REWORK · Released E/W/C/D3D · OPEN E/W/C/D3D · BACKLOG E/W/C/D3D · STALLED · CEO-Aktion`

## Hard Rules
- **NIEMALS** Tasks ohne erfülltes 3-Punkte-QM-Gate schließen.
- **NIEMALS** Features, Assets oder Dateien ohne Nutzer-JA löschen; KI-Inhalte bleiben `needsReview`.
- **NIEMALS** rohes `sleep > 30s` oder `while true` in Bash ausführen — für Wartezyklen ausschließlich `python3 tool/ci/ci_wait.py` nutzen.
- Abschlüsse/REWORK per `python3 tool/ci/append_event.py --agent gca_fb_ops --lane OPS ...` in `ops/events.ndjson` protokollieren. **Kein lokales `ntfy` nötig** — Push-Alerts sendet zentral `.github/workflows/ops-watchdog.yml` (`tool/ci/notify_gate.py`).
