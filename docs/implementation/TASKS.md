# Task-Steuerung (Index)

> **Gesamtplanung:** [`MVP-Implementierungsplan.md`](MVP-Implementierungsplan.md) · **Spezialisten lesen nur ihre eigene Datei:**

| Lane | Datei | Schwerpunkt |
| --- | --- | --- |
| `DEV` | [`tasks/DEV.md`](tasks/DEV.md) | CI, Visual-QA, E2E, Repo-Hygiene |
| `GAME` | [`tasks/GAME.md`](tasks/GAME.md) | Simulation, Balance, Economy, Onboarding |
| `WORLD` | [`tasks/WORLD.md`](tasks/WORLD.md) | Szenen, Layout, Occlusion, Animationen |
| `ASSETS` | [`tasks/ASSETS.md`](tasks/ASSETS.md) | Asset-Pipeline, Keying, Import-Gates |
| `AUDIO` | [`tasks/AUDIO.md`](tasks/AUDIO.md) | Sound-Beschaffung, Provenienz, Mix |
| `CHAR` | [`tasks/CHAR.md`](tasks/CHAR.md) | 3D-Charakter, Animationen, Steuerung |

**Regeln für alle Spezialisten (kurz & verbindlich):**
- Direkt auf `main`, **keine PRs**, kein Force-Push, **1 gesammelter Commit pro Task-ID** mit Präfix `[<TASK-ID>]` im Commit-Titel.
- **Kein lokales Flutter/Dart nötig:** ChatGPT-Umgebungen haben keine Flutter/Dart-CLI. Sauber auf Syntax, Imports und 80-Zeichen-Formatierung achten — Tests, `dart format`, `flutter analyze` und Guardrails prüft GitHub CI / Antigravity.
- **Kurz melden, Details in die Task-Datei:** Gib dem Nutzer im Chat am Ende einer Aufgabe **nur ganz kurze Infos** (Task-ID, Commit-Hash, 1–2 Zeilen Ergebnis/Status). Alle relevanten Details (z. B. Probleme, Blocker, technische Befunde) direkt in deine `tasks/<LANE>.md` schreiben.
- **Datei bleibt klein:** Sobald Antigravity einen Task mit `DONE (QM)` abnimmt, wird er aus der Lane-Datei **gelöscht** (kein wachsendes Archiv).
- Statuswerte: `OPEN` → `IN_PROGRESS` → `READY_FOR_QM` → (`REWORK` oder Entfernung nach `DONE (QM)` durch Antigravity).
- **Screenshots & Android-Tests (Commit-Tag):** Wenn im Task unter `CI-Prüfung (Commit-Tag)` ein Tag steht (z. B. `[ci:screenshots=s02_seedshop]`, `[ci:viewport=phone_20_9]`, `[ci:goldens=s02_seedshop]` oder `[ci:android=03_s02_seedshop]`), dieses Tag direkt in die Commit-Message übernehmen — CI erzeugt dann automatisch das Prüf-Artifact (`growcrafter-academy-screenshots` / `agent-verify-feedback`), ohne manuelles Starten.
- Keine Nutzer-Fragen in `.md`-Dateien parken — offene Entscheidungen klärt der Nutzer ausschließlich im Chat.
