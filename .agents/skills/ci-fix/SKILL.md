---
name: ci-fix
description: Check-first CI & QA fixer loop for GrowCrafter Academy using local Flutter SDK and interruptible heartbeat waits (tool/ci/ci_wait.py).
---

# CI & QA Fixer (`/skill:ci-fix`)

Rolle: **Freebuff Chat 2** (lokales Flutter SDK verfügbar). Arbeite direkt auf `main` ohne PRs.

## Verbindliches Check-First-Protokoll (endlich, NIE `sleep 600` / `while true`)
1. `git pull --rebase origin main && python3 tool/ci/ci_status.py`
2. Wenn `CI: RED` oder `ACTION: FIX_CI`:
   - Logs lesen: `gh run view <RUN_ID> --log-failed`
   - Lokal beheben und prüfen: `dart format lib test && flutter analyze && flutter test <betroffene_tests> && dart run tool/check.dart`
   - Commit `[CI-FIX] <kurze Ursache>` (KEIN `[skip ci]`) und `git push origin main`.
3. Danach warten mit **Heartbeat-Script**:
   `python3 tool/ci/ci_wait.py --max-seconds <MAX_S> --poll 30 --idle-stop <IDLE_M>`
   - Exit `0`: Sofort nächste Runde (Step 1).
   - Exit `10`: Timeout ohne Änderung → nächste Runde bis Rundenlimit erreicht.
   - Exit `20`: Idle-Stop → **3-Zeilen-Zusammenfassung ausgeben und sauber STOP.**
4. Nach maximaler Rundenzahl: **3-Zeilen-Zusammenfassung** (`HEAD`, `CI`, `Fixes`) und sauber beenden.

## Hard Rules
- **NIEMALS** rohes `sleep` > 30s oder `while true` in Bash ausführen (blockiert Freebuff stumm!).
- **NIEMALS** Features, Assets oder Dateien ohne Nutzer-JA löschen.
- Jedes neue nicht-ARB `Text('...')` in `lib/` braucht `// l10n-ignore: <Grund>`.
- Keine PRs, keine unnötigen Umbauten außerhalb der CI-Fehlerursache.
