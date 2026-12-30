# Lane `CONTENT` — Lerninhalte, Audio & TTS

> Vereint `CONTENT` + `AUDIO`. **Scope:** `lib/data/content/**`, `game_assets/runtime/content/**`, `docs/content_review/**`, `docs/audio/**`, `docs/assets/AUDIO_NEEDS_MATRIX.md`, `game_assets/audio/**`, `game_assets/runtime/audio/**`, `lib/core/audio/**`.
> KI-Entwürfe sind `needsReview`; `approved` setzt nur der Nutzer. `pre-commit.ci - push: error during ci config` ignorieren (keine `.pre-commit-config.yaml`).
> **Batch- & Entblockungs-Regel:** Alle in dieser Lane referenzierten Docs/Specs unter `docs/` sind ausdrücklich zum **Lesen** freigegeben. Pro Stundenlauf **möglichst mehrere unabhängige `OPEN`-Tasks** abarbeiten — ist ein Task blockiert, Blocker in 1 Bullet dokumentieren und **sofort mit dem nächsten unblockierten `OPEN`-Task fortfahren** (nie den Lauf still beenden). **GitHub-Connector:** Kein lokales Git/Flutter/Rebase nötig — direkt per GitHub-Connector auf `main` committen (CI prüft automatisch nach Code-Push; nie wegen fehlender CI-Läufe auf Docs/`[skip ci]`-Commits blocken).

## `AUDIO-05` · `P1` · `OPEN` — Runtime-Integration (OGG)
- Freigegebene Cues als OGG einbinden inkl. Lautstärke/Mute, Audio-Fokus, Pause/Resume & fehlende-Datei-Test.

## `CONTENT-05` · `P1` · `OPEN` — Release-Gate Inhalte
- Read-only & fail-closed Prüfskript (Dart oder Python unter `tool/`) + Unit-Tests für DE+EN-Units (`game_assets/runtime/content/<lang>/<courseId>/<partId>.md`), Frontmatter, `approved`-Status und Fragenpools (exakt **20 Fragen/Unit**, **35 Fragen/Stufen-Exam**; Schema gemäß `ExamPool`/`ExamQuestion` in `lib/core/courses/exam_question.dart`; setzt niemals `approved`).
- **Verbindliche QM-Vorgaben (entblockt 30.12.2026):** (1) Kanonischer Pfad für Unit-Fragenpools: `game_assets/runtime/content/<lang>/<courseId>/<partId>_pool.json` (Stufen-Exams: `<courseId>_exam_pool.json`); (2) Quellen-Prüfung: im Offline-Default `https://`-Syntaxprüfung (deterministisch für CI), mit optionalem Flag `--check-urls` Live-HTTP-Prüfung (10 s Timeout, Redirects folgen).
- `docs/content_review/README.md`, `CONTENT_MATRIX.md` & `skill_tree.json` sind bereits auf 20 Fragen/Unit vereinheitlicht (`f7bc152a`). Jetzt Prüfskript + Tests direkt implementieren und pushen.

## `CONTENT-06` · `P1` · `OPEN` — `T1`-Einsteiger-Übersicht + 2 SVG-Infografiken (Single Source of Truth)
- **Eine Basisdatei pro Kursbaustein** als Source of Truth für **eBook**, **Podcast „Weedify“** und **Video „WeedTube“** (gleiche Fakten/Regeln; XP fest aus `skill_tree.json`: **`+60 XP`** / **`+250 XP`**; `T1_E04` inkl. `seedshop_starter_bridge`).
- Gemini-PDF-Export wird nicht weiter verfolgt: die 2 fehlenden Infografiken (1. Lernpfad `T1_E01–E06`, 2. 3-Stufen-/Freischalt-Ablauf) sauber als **SVG** mit exakten deutschen Labels in `docs/content_review/` anlegen (optional später HTML/SVG→PDF per Workflow).

## `CONTENT-02` · `P0` · `BLOCKED` — T1 komplett (DE + EN + Fragenpools)
- **GESTOPPT:** Vorzeitige `t1_e01_*`-Entwürfe aus `7ecff7d2` wurden gelöscht. `00_Master_Curriculum_SimParams.pdf` (1:1-Match, 157/157 Einheiten) und `T2–T5` (v1.1+) liegen vor; es fehlt noch das **Einzel-Dossier `01_` (T1)** vom Nutzer. Keine eigenen Kurstexte/Fragen schreiben!

## `CONTENT-03` · `P1` · `BLOCKED` — T9 (Ernte, Trocknung, Curing)
- Wartet auf das **Einzel-Dossier `09_` (T9)** vom Nutzer — keine Fragen vorab erstellen.

## `CONTENT-04` · `P1` · `BLOCKED` — T8 (Genetik/Samen, ohne Klone in 1.0)
- Wartet auf das **Einzel-Dossier `08_` (T8)** vom Nutzer (`seeds_genetics.md` bereits vorhanden).

## `AUDIO-03` · `P2` · `BLOCKED` — TTS / Voice (`qwen3-tts`)
- Geparkt für Stufe 3/5 (nicht gestrichen).
- **Folgeprüfung 30.12.2026, 19:49 CET:** Aktueller `main`-HEAD: `d6a5257afc5d043187de31d3b53543ef1169ac19` ([Commit](https://github.com/MrLongNight/GrowCrafter_Academy/commit/d6a5257afc5d043187de31d3b53543ef1169ac19)). Für exakt diesen SHA liefert die GitHub-Actions-Push-Abfrage keine Workflow-Runs. Der einzige gemeldete Commit-Status ist `pre-commit.ci - push: error` ([Status](https://results.pre-commit.ci/run/github/1486432070/1798656433.JGB8fy06StClVyusmfEytw)); dieser wird gemäß Lane-Regel wegen fehlender `.pre-commit-config.yaml` nicht als fachlicher Gate-Run gewertet. Es liegt somit kein vollständig grüner CI-Nachweis vor. `READY_FOR_QM` ist ausgeschlossen. Die zuvor dokumentierten drei fachlichen Eingaben für `CONTENT-05` fehlen weiterhin; es gibt deshalb keine belastbare Implementierung des Poolvalidators/Quellenchecks. `AUDIO-05` wartet auf Cue-Freigaben, `CONTENT-06` auf das T1-Einzeldossier `01_`. Kein Inhaltsartefakt wurde erzeugt oder freigegeben; KI-Inhalte bleiben `needsReview`.
