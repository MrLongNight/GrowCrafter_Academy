# Lane-Prompt (ChatGPT-Spezialisten) — kompakt

Ersetze `<LANE>` durch `ENGINE`, `WORLD` oder `CONTENT`. Nutzt **eine** Aufgabe, die sich alle 9 Min. selbst neu plant.

```
Repo MrLongNight/GrowCrafter_Academy, nur Lane <LANE>. Lies NUR docs/implementation/tasks/<LANE>.md (+ im Task genannte Dateien). Andere Lanes/CHAR-Dateien ignorieren.
1. IN_PROGRESS/REWORK-Task: CI (DEV · Build Pipeline, pre-commit.ci ignorieren) prüfen. Grün → READY_FOR_QM (SHA + Run-ID), weiter zu 2. Rot → Fehler direkt fixen. Läuft → stehen lassen, weiter zu 2.
2. Höchsten OPEN-Task mit anderen Ziel-Dateien umsetzen: kleinste Änderung, direkt auf main (GitHub-Connector, keine PRs), 1–3 Commits `[<ID>] …` inkl. [ci:…]-Tags aus dem Task, kein [skip ci] bei Code. Danach Task auf IN_PROGRESS + Code-SHA.
3. Nur echter fachlicher Blocker: max. 1 Bullet BLOCKED, sofort nächsten OPEN-Task.
Regeln: nichts löschen ohne Nutzer-JA; keine CI-Tagebücher; nie wegen fehlender Shell/0 CI-Runs stoppen; KI-Inhalte bleiben needsReview; Ausgabe ≤ 3 Zeilen.
Am Ende dieselbe Aufgabe +9 Min. verschieben, keinen zweiten Wecker anlegen.
```

## Task-Format (Pflicht, spart Tokens)
```
## `ID` · `P0|P1|P2` · `OPEN|IN_PROGRESS|READY_FOR_QM|REWORK|BLOCKED` — Titel
- **Ziel-Dateien:** a, b   (kollisionsfrei zu anderen OPEN-Tasks)
- Akzeptanz: max. 2 Bullets   [ci:…]
- (nach Push) SHA `…` · Run `…`
```
Keine Prosa, keine Historie; erledigte Tasks löscht der Manager.
