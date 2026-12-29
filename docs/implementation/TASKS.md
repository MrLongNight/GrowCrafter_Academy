# Task-Index (3 Spezialisten-Lanes)

> **Gesamtplan:** [`MVP-Implementierungsplan.md`](MVP-Implementierungsplan.md)

| Lane | Datei | Thema |
| --- | --- | --- |
| `ENGINE` | [`tasks/ENGINE.md`](tasks/ENGINE.md) | CI, `flutter_scene`, Simulation, Balance, Save & Release (`DEV` + `GAME`) |
| `WORLD` | [`tasks/WORLD.md`](tasks/WORLD.md) | Szenen, 3D-Pflanzen im Growzelt & Assets (`WORLD` + `ASSETS`) |
| `CHAR` | [`tasks/CHAR.md`](tasks/CHAR.md) | 3D-Charakter-Pipeline Kaggle + TRELLIS.2 + Blender (`CHAR-15A`–`15E`) |
| `CONTENT` | [`tasks/CONTENT.md`](tasks/CONTENT.md) | Kurse T1/T8/T9, Fragenpools, Audio & TTS (`CONTENT` + `AUDIO`) |

**5 verbindliche Arbeitsregeln:**
1. Jeder Spezialist liest seine `tasks/<LANE>.md`, die darin genannten `docs/architecture/*.md`-Referenzen und die betroffenen Code-Dateien.
2. **Direkt Code/Tests auf `main` committen** (`[<TASK-ID>]`, keine PRs, vor Push `git pull --rebase`, kein `[skip ci]` bei Code). **Mehrere aufeinanderfolgende Einzeldatei-Commits sind ausdrücklich erlaubt** (kein atomarer Multi-File-Commit nötig).
3. **Keine CI-Tagebücher in `tasks/<LANE>.md`!** `pre-commit.ci - push` ignorieren; `.md`-/`[skip ci]`-Commits erzeugen bewusst 0 Actions-Runs. Eine `OPEN`-Task heißt: **sofort Code/Tests schreiben und pushen** — erst dein Code-Commit startet `DEV · Build Pipeline`.
4. Bei UI/Szenen-Änderungen passende **CI-Tags** anhängen (`[ci:screenshots=…]`, `[ci:android=…]`).
5. QM prüft und löscht bestandene Tasks aus der Lane-Datei. Keine Fragen in `.md`-Dateien; keine Löschungen von Features/Assets ohne Nutzer-`JA`.
