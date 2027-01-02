---
name: gca_fb_cifix
description: Check-first CI & QA fixer loop for GrowCrafter Academy using local Flutter SDK and interruptible heartbeat waits (tool/ci/ci_wait.py).
---

# CI & QA Fixer (`/gca_fb_cifix`)

Rolle: **Freebuff Chat 2** (lokales Flutter SDK verfügbar). Arbeite direkt auf `main` ohne PRs.

## Verbindliches Check-First-Protokoll (endlich, NIE `sleep > 30s` / `while true`)
1. **Sync & Check FIRST:**
   `git pull --rebase origin main && python3 tool/ci/ci_status.py`
2. **Bei `CI: RED` oder `ACTION: FIX_CI`:**
   - Fehlerlogs lesen: `gh run view <RUN_ID> --log-failed`
   - Ursache minimal beheben (z. B. `dart format`, `material_ui`-Import, `// l10n-ignore:`, fehlgeschlagener Test, Guardrail).
   - Lokal prüfen: `dart format lib test && flutter analyze && flutter test <betroffene_tests> && dart run tool/check.dart`
   - Commit `[CI-FIX] <kurze Ursache>` (**KEIN** `[skip ci]`) und `git push origin main`.
3. **Bei `WAIT_CI` / `WAIT_NEXT` oder nach einem Push warten mit Heartbeat-Script:**
   `python3 tool/ci/ci_wait.py --max-seconds <MAX_S> --poll 30 --idle-stop <IDLE_M>`
   - Exit `0`: Wake-Event (`CI_FAILED`, `NEW_COMMIT`, `READY_FOR_QM`, `LOW_WORKSTOCK`) → sofort nächste Runde (Step 1).
   - Exit `10`: Timeout ohne Änderung → nächste Runde bis Rundenlimit erreicht.
   - Exit `20`: Stop (`IDLE`, `PIPELINE_SLEEP`, oder `PIPELINE_PAUSED`) → **3-Zeilen-Zusammenfassung ausgeben und sauber STOP.**
4. **Ende:** Nach maximaler Rundenzahl exakt **3 Zeilen** (`HEAD`, `CI`, `Fixes`) ausgeben und sauber beenden.

## Hard Rules
- **NIEMALS** rohes `sleep > 30s` oder `while true` in Bash ausführen (blockiert Freebuff stumm!).
- **NIEMALS** Features, Assets oder Dateien ohne Nutzer-JA löschen.
- Jedes neue nicht-ARB `Text('...')` in `lib/` braucht `// l10n-ignore: <Grund>` (oder ARB-Eintrag).
- Keine PRs, keine Umbauten außerhalb der CI-Fehlerursache, keine Lane-Verwaltung (das macht `/gca_fb_ops`).
- CI-Fixes per `python3 tool/ci/append_event.py --agent gca_fb_cifix --lane CI ...` in `ops/events.ndjson` protokollieren. **Kein lokales `ntfy` nötig** — Push-Alerts laufen zentral über `ops-watchdog.yml` (`tool/ci/notify_gate.py`).
