# Task-Steuerung (Index)

> **Gesamtplanung:** [`MVP-Implementierungsplan.md`](MVP-Implementierungsplan.md) · **Spezialisten lesen nur ihre eigene Datei:**

| Lane | Datei | Schwerpunkt |
| --- | --- | --- |
| `DEV` | [`tasks/DEV.md`](tasks/DEV.md) | CI, Build, Release, Store-Technik |
| `GAME` | [`tasks/GAME.md`](tasks/GAME.md) | Simulation, Balance, Onboarding |
| `CONTENT` | [`tasks/CONTENT.md`](tasks/CONTENT.md) | Kurse, Fragenpools, Quellen |
| `WORLD` | [`tasks/WORLD.md`](tasks/WORLD.md) | Szenen, Layout, Animationen |
| `ASSETS` | [`tasks/ASSETS.md`](tasks/ASSETS.md) | Sprites, Pipeline, Import-Gates |
| `AUDIO` | [`tasks/AUDIO.md`](tasks/AUDIO.md) | Sound, Provenienz, Mix |
| `CHAR` | [`tasks/CHAR.md`](tasks/CHAR.md) | Charakter, Steuerung |

**Regeln (kurz & verbindlich):**
- Direkt auf `main`, **keine PRs**, kein Force-Push, **1 Commit pro Task-ID** mit Präfix `[<TASK-ID>]`.
- Reihenfolge: `P0` vor `P1` vor `P2`, Abhängigkeiten beachten. **Max. 2 Tasks `IN_PROGRESS` pro Lane.**
- Kein lokales Flutter/Dart nötig; Tests, Format und Analyze prüft GitHub CI / Antigravity. Roter `main` hat Vorrang vor neuen Tasks.
- Im Chat nur Task-ID, Commit-Hash, 1–2 Zeilen. Details in die Lane-Datei.
- `DONE (QM)` durch Antigravity → Task wird aus der Datei gelöscht.
- Status: `OPEN` → `IN_PROGRESS` → `READY_FOR_QM` → (`REWORK` oder entfernt). Außerdem `BLOCKED`.
- CI-Tags (`[ci:screenshots=…]`, `[ci:viewport=…]`, `[ci:goldens=…]`, `[ci:android=…]`) in die Commit-Message. **Bis `DEV-07` fertig ist:** nur einen Commit pushen, der Tag muss im letzten Commit stehen.
- Keine Nutzer-Fragen in `.md`-Dateien parken.
