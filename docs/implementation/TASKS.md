# Task-Steuerung (Index)

> **Gesamtplanung:** [`MVP-Implementierungsplan.md`](MVP-Implementierungsplan.md) · **Schaltzentrale:** [`COORDINATION.md`](COORDINATION.md) (`PIPELINE_STATE` vor jedem Lauf prüfen!)

| Lane | Datei | Schwerpunkt |
| --- | --- | --- |
| `DEV` | [`tasks/DEV.md`](tasks/DEV.md) | CI, Build, `LAB-01`, Release |
| `GAME` | [`tasks/GAME.md`](tasks/GAME.md) | Simulation, Balance, Onboarding |
| `CONTENT` | [`tasks/CONTENT.md`](tasks/CONTENT.md) | Kurse, Fragenpools, Quellen |
| `WORLD` | [`tasks/WORLD.md`](tasks/WORLD.md) | Szenen, Layout, Animationen |
| `ASSETS` | [`tasks/ASSETS.md`](tasks/ASSETS.md) | Sprites, 3-Dateien-Importer, Gates |
| `AUDIO` | [`tasks/AUDIO.md`](tasks/AUDIO.md) | Sound, Provenienz, Mix |
| `CHAR` | [`tasks/CHAR.md`](tasks/CHAR.md) | Charakter, 2D-Prüfung, Steuerung |

**Quellen-Rangfolge:** (1) `COMPLIANCE.md` > (2) neueste Nutzer-Anweisung im Chat > (3) `agents.md`/`DECISIONS.md` > (4) `MVP-Implementierungsplan.md` > (5) `TASKS.md`/`tasks/<LANE>.md`.

**Verbindliche Regeln:**
- Direkt auf `main`, **keine PRs**, kein Force-Push, vor jedem Push `git pull --rebase`. **1 Commit pro Task-ID** (`[<TASK-ID>]`); **kein `[skip ci]` bei Code**.
- Auswahl je Lane: (1) eigenes `REWORK`, (2) eigene `IN_PROGRESS`, (3) höchste `OPEN` (`P0 > P1 > P2`) mit erfüllten Abhängigkeiten. `BLOCKED` und `READY_FOR_QM` nicht anfassen.
- **Max. 5 offene Tasks je Lane**, **max. 2 `IN_PROGRESS`**, keine Datei-Kollisionen zwischen Lanes. Pflichtfelder: ID, Priorität, Status, Ziel, Scope, Abhängigkeiten, Schritte, prüfbare Abnahme.
- `IN_PROGRESS` ohne Commit seit > 2 Stunden wird vom Koordinator geprüft und ggf. auf `OPEN`/`BLOCKED` gesetzt.
- **QM-Abnahme:** Nur Koordinator/QM setzt `[QM][<TASK-ID>]` und löscht bestandene Tasks aus der Lane-Datei. Optik (Stil, Figuren, Pflanzen) nimmt nur der Nutzer ab.
- **CI-Tags:** `[ci:screenshots=…]`, `[ci:viewport=…]`, `[ci:goldens=…]`, `[ci:android=…]`. **Solange `DEV-07` offen ist:** einzeln pushen (Tags wirken nur im letzten Commit).
- **NUR MIT NUTZER-JA:** Löschen von Assets/Funktionen, neue Abhängigkeiten im Hauptspiel, Architektur-/Planänderungen, Kosten, Lizenzen, Recht, Kurse auf `approved`, Release.
- Keine Nutzer-Fragen in `.md`-Dateien parken. Im Chat nur kurz antworten (Task-ID, Status, Hash, max. 2 Zeilen).
