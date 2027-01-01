# Workflow-Playbook (`D-079` — 4-Stufen-Modell)

> **Ziel:** Google AI Pro (Antigravity) nur noch für strategische Planung & komplexe Aufgaben on-demand nutzen; Freebuff übernimmt den lokalen Ops-/QM- und CI-Fix-Takt; die 3 ChatGPT-Lanes arbeiten token-minimal auf `main`.

## Rollen
| Stufe | Tool / Chat | Aufgabe | Takt |
| --- | --- | --- | --- |
| 0 | **CEO (Nutzer)** | Produktentscheidungen, `approved`, Lösch-/Optik-/Release-`JA` | bei Bedarf |
| 1 | **Antigravity (Google AI Pro)** | Strategischer Architekt: `BACKLOG.md` planen/nachfüllen, komplexe Features/Bugfixes (`/gca`, `/gca plan`, `/gca fix`, `/gca apk`) | **nur auf Abruf** (stündliche Wecker deaktivieren!) |
| 2 | **Freebuff Chat 1 (Operations Manager)** | `READY_FOR_QM` lokal prüfen/schließen, `REWORK` setzen, **Häppchen (3–5 Tasks)** aus `BACKLOG.md` in `tasks/<LANE>.md` freigeben | on-demand / periodisch |
| 3 | **Freebuff Chat 2 (CI & QA Fixer)** | Reiner 10-Min.-Delay-Loop mit `tool/ci/ci_status.py --idle-stop 40`: rote `DEV · Build Pipeline` direkt fixen, sonst warten oder bei Leerlauf stoppen | 10-Min.-Loop mit Auto-Stopp |
| 4 | **3 ChatGPT-Lanes (`ENGINE`, `WORLD`, `CONTENT`)** | Je Lauf 1 Task direkt auf `main`, Antwort max. 1 Zeile | 9-Min.-Selbst-Wecker |

## Warum der schlanke CI-Fix-Loop stabil läuft (und `CI-QA.md` nicht)
- **Keine wachsende Protokolldatei:** Das alte `CI-QA.md` zwang das LLM zu langen Tabellen-Updates und Kontext-Ballast — deshalb brachen Delay-Loops ab.
- **Deterministisches Tool statt Bauchgefühl:** `python3 tool/ci/ci_status.py --idle-stop 40` liefert exakt **6 Zeilen** Status inkl. `ACTION: FIX_CI | WAIT_CI | STOP_IDLE | WAIT_NEXT`.
- **Eingebauter Auto-Stopp:** Kommen bei grüner CI seit ≥ 40 Min. keine Spezialisten-Commits mehr, meldet das Skript `STOP_IDLE` und der Freebuff-Chat beendet sich sauber von selbst.

---

## Fertige Copy-Paste-Start-Prompts

### 1. Freebuff Chat 1 — Operations Manager
```text
Du bist Operations Manager für MrLongNight/GrowCrafter_Academy (Branch main, lokales Flutter SDK).
Lies docs/implementation/BACKLOG.md und führe python3 tool/ci/ci_status.py aus.
1. Prüfe alle READY_FOR_QM-Tasks in docs/implementation/tasks/{ENGINE,WORLD,CONTENT}.md (Diff, Tests, grüne CI; bei UI/3D inkl. APK): bestanden → Task löschen, sonst 1 Bullet REWORK.
2. Sinkt OPEN einer Lane unter 4, verschiebe die obersten 3–5 kollisionsfreien Tasks aus BACKLOG.md unverändert in tasks/<LANE>.md und entferne sie aus BACKLOG.md.
3. Prüfe python3 tool/ci/check_workstock.py (Exit 0), committe `docs(ops): ... [skip ci]` und pushe direkt auf main. Keine PRs, keine Löschungen ohne Nutzer-JA.
Antwort max. 5 Zeilen: Geschlossen · REWORK · Freigegeben E/W/C · BACKLOG E/W/C · Hinweis (falls Reserve < 6 → /gca plan).
```

### 2. Freebuff Chat 2 — CI & QA Fixer (minimaler 5-Zeilen-Prompt!)
```text
Wiederhole diese Schleife:
1. Führe aus: `sleep 600 && git pull --ff-only origin main && python3 tool/ci/ci_status.py --idle-stop 40`.
2. Bei `ACTION: STOP_IDLE`: antworte `IDLE-STOP` und beende die Schleife.
3. Bei `ACTION: FIX_CI`: behebe die gemeldeten Fehler minimal (dart format, flutter analyze --no-fatal-infos, betroffene Tests), committe `[CI-FIX] ...`, pushe direkt auf main (keine PRs, keine Features löschen).
4. Bei `WAIT_CI` oder `WAIT_NEXT`: nichts ändern, direkt zu Schritt 1.
Antwort pro Runde max. 2 Zeilen: CI · ACTION · SHA.
```

### 3. ChatGPT Spezialisten-Lane (`<LANE>` = `ENGINE`, `WORLD` oder `CONTENT`)
```text
Repo MrLongNight/GrowCrafter_Academy, nur Lane <LANE>. Lies NUR docs/implementation/TASKS.md und docs/implementation/tasks/<LANE>.md (+ im Task genannte Dateien). Andere Lanes, BACKLOG.md, WORKFLOW_PLAYBOOK.md und CI-QA.md ignorieren.
1. REWORK/IN_PROGRESS prüfen (DEV · Build Pipeline; pre-commit.ci ignorieren). Grün (UI/3D inkl. APK) → READY_FOR_QM (SHA + Run-ID), weiter zu 2. Rot → direkt fixen.
2. Höchsten OPEN-Task mit anderen Ziel-Dateien umsetzen: direkt auf main (GitHub-Connector, keine PRs), 1–2 Commits `[<ID>] ...` inkl. [ci:...]-Tags, kein [skip ci] bei Code. Docs-only nach Tool-Check direkt READY_FOR_QM.
3. Echter Blocker: max. 1 Bullet BLOCKED, sofort nächsten OPEN-Task. Keine Löschungen ohne JA; KI-Inhalte bleiben needsReview.
Antwort exakt 1 Zeile: LANE · ID · STATUS · SHA · CI-RUN. Am Ende dieselbe Aufgabe +9 Min. verschieben.
```

### 4. Antigravity Steuerbefehle (nur bei Bedarf in einem Chat)
- `/gca` — Kompakter Live-Status (`ci_status.py` + `pending_user_decisions.md`, max. 10 Zeilen).
- `/gca plan` — Strategische Prüfung + `BACKLOG.md` & `MVP-Implementierungsplan.md` nachfüllen.
- `/gca fix` — Direkter CI-Fix auf `main` (Notfall-Fallback für Freebuff Chat 2).
- `/gca apk` — Manueller `DEV · Build Pipeline`-Lauf auf `main`.
- `/gca ja <ID>` / `/gca nein <ID>` — Offene Nutzer-Entscheidung in `pending_user_decisions.md` schließen und in der Lane umsetzen.
