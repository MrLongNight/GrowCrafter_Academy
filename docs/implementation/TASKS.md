# Task-Index

> **Gesamtplan:** [`MVP-Implementierungsplan.md`](MVP-Implementierungsplan.md)

| Lane | Datei | Thema |
| --- | --- | --- |
| `DEV` | [`tasks/DEV.md`](tasks/DEV.md) | CI, `flutter_scene`, Build & Release |
| `GAME` | [`tasks/GAME.md`](tasks/GAME.md) | Simulation, Balance & Core-Loop |
| `CONTENT` | [`tasks/CONTENT.md`](tasks/CONTENT.md) | Kurse, Fragenpools & Quellen |
| `WORLD` | [`tasks/WORLD.md`](tasks/WORLD.md) | Szenen, Layout & 3D-Pflanzen im Growzelt |
| `ASSETS` | [`tasks/ASSETS.md`](tasks/ASSETS.md) | Sprites, 3-Dateien-Importer & GLB-Import |
| `AUDIO` | [`tasks/AUDIO.md`](tasks/AUDIO.md) | Sound, Mix & TTS |
| `CHAR` | [`tasks/CHAR.md`](tasks/CHAR.md) | Charakter & Steuerung |

**4 Kurzregeln:**
1. Jeder Spezialist liest **nur seine `tasks/<LANE>.md`** und die betroffenen Code-Dateien.
2. **1 Commit `[<TASK-ID>]` direkt auf `main`** (keine PRs, vor Push `git pull --rebase`), kein `[skip ci]` bei Code. CI prüft (kein lokales Flutter nötig).
3. Bei UI/Szenen-Änderungen passende **CI-Tags** anhängen (`[ci:screenshots=…]`, `[ci:android=…]`).
4. QM löscht bestandene Tasks aus der Lane-Datei. Keine Fragen in `.md`-Dateien; keine Löschungen von Features/Assets ohne Nutzer-`JA`.
