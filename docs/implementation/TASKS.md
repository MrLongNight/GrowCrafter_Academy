# Task-Index (3 Spezialisten-Lanes)

> **Gesamtplan:** [`MVP-Implementierungsplan.md`](MVP-Implementierungsplan.md)

| Lane | Datei | Thema | Ziel-Vorrat |
| --- | --- | --- | --- |
| `ENGINE` | [`tasks/ENGINE.md`](tasks/ENGINE.md) | CI, `flutter_scene`, Simulation, Balance, Compliance & Release (`DEV` + `GAME`) | **≥ 6 `OPEN`** |
| `WORLD` | [`tasks/WORLD.md`](tasks/WORLD.md) | Szenen, Stadtkarte, S04-Growzelt, 3D-Pflanzen & Assets (`WORLD` + `ASSETS`) | **≥ 6 `OPEN`** |
| `CONTENT` | [`tasks/CONTENT.md`](tasks/CONTENT.md) | Kurs-Tooling, SVGs, Fragenpool-Loader, l10n, Audio-Engine & Kurse (`CONTENT` + `AUDIO`) | **≥ 6 `OPEN`** |
| `CHAR` *(Sub-Lane)* | [`tasks/CHAR.md`](tasks/CHAR.md) | 3D-Charakter-Pipeline Kaggle + TRELLIS.2 + Blender (`CHAR-15A`–`15J`) | nach Pipeline-Stufe |

**6 verbindliche Arbeitsregeln (10-Min.-Takt: 1 Task/Lauf = max. 6/Std. je Lane, 18/Std. für `/gca_manager`):**
1. **Ein Task pro 10-Min.-Lauf:** Jede Lane bearbeitet pro Lauf **genau einen** Task (zuerst `REWORK`, dann offenen `IN_PROGRESS`-CI-Check, sonst höchsten `OPEN`-Task mit überschneidungsfreien Ziel-Dateien). Alle im Task genannten `docs/**`-Dateien sind zum **Lesen** freigegeben.
2. **GitHub-Connector ohne lokale Shell:** Spezialisten ohne lokales Git/Flutter committen Code & Tests **direkt per GitHub-API auf `main`** (`[<TASK-ID>]`, 1 bis wenige fokussierte Einzeldatei-Commits erlaubt, keine PRs, kein lokales `git pull --rebase` nötig, kein `[skip ci]` bei Code).
3. **Kein Leerlauf & keine CI-Tagebücher:** `pre-commit.ci - push` ignorieren; `.md`/`[skip ci]`-Commits haben bewusst 0 CI-Runs. Läuft `DEV · Build Pipeline` für einen `IN_PROGRESS`-Task noch, nicht blockieren sondern direkt einen `OPEN`-Task mit anderen Ziel-Dateien bearbeiten. Echte fachliche Blocker in max. **1 Bullet** (`BLOCKED`) notieren und sofort den nächsten `OPEN`-Task wählen.
4. **Kollisionsfreiheit:** Jeder Task nennt seine **Ziel-Dateien** — nur Tasks mit überschneidungsfreien Ziel-Dateien im selben Lauf bündeln. Bei UI/Szenen-Änderungen passende **CI-Tags** anhängen (`[ci:screenshots=…]`, `[ci:android=…]`).
5. **Stündliche Abnahme & Nachfüllen (`/gca_manager`):** Prüft bis zu 18 erledigte Tasks gegen `DEV · Build Pipeline` + Screenshots, löscht bestandene Tasks, setzt bei Fehlern kurzes `REWORK` (1–2 Bullets) und füllt jede der 3 Haupt-Lanes wieder auf **≥ 6 `OPEN`-Tasks** auf.
6. **Grenzen:** Keine Fragen in `.md`-Dateien; keine Feature-/Asset-Löschungen ohne Nutzer-`JA`; KI-Inhalte bleiben `needsReview` (`approved` setzt nur der Nutzer).
