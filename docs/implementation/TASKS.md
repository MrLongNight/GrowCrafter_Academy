# Task-Index (3 Spezialisten-Lanes)

> **Gesamtplan:** [`MVP-Implementierungsplan.md`](MVP-Implementierungsplan.md)

| Lane | Datei | Thema | Ziel-Vorrat |
| --- | --- | --- | --- |
| `ENGINE` | [`tasks/ENGINE.md`](tasks/ENGINE.md) | CI, `flutter_scene`, Simulation, Balance, Compliance & Release (`DEV` + `GAME`) | **≥ 6 `OPEN`** |
| `WORLD` | [`tasks/WORLD.md`](tasks/WORLD.md) | Szenen, Stadtkarte, S04-Growzelt, 3D-Pflanzen & Assets (`WORLD` + `ASSETS`) | **≥ 6 `OPEN`** |
| `CONTENT` | [`tasks/CONTENT.md`](tasks/CONTENT.md) | Kurs-Tooling, SVGs, Fragenpool-Loader, l10n, Audio-Engine & Kurse (`CONTENT` + `AUDIO`) | **≥ 6 `OPEN`** |
| `CHAR` *(Sub-Lane)* | [`tasks/CHAR.md`](tasks/CHAR.md) | 3D-Charakter-Pipeline Kaggle + TRELLIS.2 + Blender (`CHAR-15A`–`15J`) | nach Pipeline-Stufe |

**6 verbindliche Arbeitsregeln (Stunden-Batch-Workflow, max. 18 Tasks/Std.):**
1. **Batch-Ziel pro Stundenlauf:** Jede Lane arbeitet pro Lauf **bis zu 6 unabhängige `OPEN`-Tasks** ab (beginnend bei `P0`, dann `P1`). Alle in der Lane genannten `docs/**`-Dateien sind ausdrücklich zum **Lesen** freigegeben.
2. **GitHub-Connector ohne lokale Shell:** Spezialisten ohne lokales Git/Flutter committen Code & Tests **direkt per GitHub-API auf `main`** (`[<TASK-ID>]`, keine PRs, kein lokales `git pull --rebase` nötig, kein `[skip ci]` bei Code). Mehrere Einzeldatei-Commits nacheinander sind ausdrücklich erlaubt.
3. **Keine Blocker-Tagebücher & kein Leerlauf:** `pre-commit.ci - push` ignorieren; `.md`/`[skip ci]`-Commits haben bewusst 0 CI-Runs. Nie wegen fehlender lokaler Shell, fehlender Geräte-Session oder Docs-Commits stoppen — ist ein einzelner Task fachlich blockiert, max. **1 Bullet** notieren und **sofort den nächsten `OPEN`-Task derselben Lane umsetzen**.
4. **Kollisionsfreiheit:** Jeder Task nennt seine **Ziel-Dateien** — nur Tasks mit überschneidungsfreien Ziel-Dateien im selben Lauf bündeln. Bei UI/Szenen-Änderungen passende **CI-Tags** anhängen (`[ci:screenshots=…]`, `[ci:android=…]`).
5. **Stündliche Abnahme & Nachfüllen (`/gca_manager`):** Prüft bis zu 18 erledigte Tasks gegen `DEV · Build Pipeline` + Screenshots, löscht bestandene Tasks, setzt bei Fehlern kurzes `REWORK` (1–2 Bullets) und füllt jede der 3 Haupt-Lanes wieder auf **≥ 6 `OPEN`-Tasks** auf.
6. **Grenzen:** Keine Fragen in `.md`-Dateien; keine Feature-/Asset-Löschungen ohne Nutzer-`JA`; KI-Inhalte bleiben `needsReview` (`approved` setzt nur der Nutzer).
