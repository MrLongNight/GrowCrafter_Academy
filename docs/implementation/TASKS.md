# Task-Index (3 Spezialisten-Lanes)

> **Gesamtplan:** [`MVP-Implementierungsplan.md`](MVP-Implementierungsplan.md)

| Lane | Datei | Thema |
| --- | --- | --- |
| `ENGINE` | [`tasks/ENGINE.md`](tasks/ENGINE.md) | CI, `flutter_scene`, Simulation, Balance, Save & Release (`DEV` + `GAME`) |
| `WORLD` | [`tasks/WORLD.md`](tasks/WORLD.md) | Szenen, 3D-Pflanzen im Growzelt, Assets & Charakter (`WORLD` + `ASSETS` + `CHAR`) |
| `CONTENT` | [`tasks/CONTENT.md`](tasks/CONTENT.md) | Kurse T1/T8/T9, Fragenpools, Audio & TTS (`CONTENT` + `AUDIO`) |

**4 Kurzregeln:**
1. Jeder Spezialist liest **nur seine `tasks/<LANE>.md`** und die betroffenen Code-Dateien.
2. **1 Commit `[<TASK-ID>]` direkt auf `main`** (keine PRs, vor Push `git pull --rebase`), kein `[skip ci]` bei Code. CI prüft (kein lokales Flutter nötig).
3. Bei UI/Szenen-Änderungen passende **CI-Tags** anhängen (`[ci:screenshots=…]`, `[ci:android=…]`).
4. QM löscht bestandene Tasks aus der Lane-Datei. Keine Fragen in `.md`-Dateien; keine Löschungen von Features/Assets ohne Nutzer-`JA`.
