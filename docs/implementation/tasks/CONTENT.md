# Lane `CONTENT` — Lerninhalte, Audio & TTS

> Vereint `CONTENT` + `AUDIO`. **Scope:** `lib/data/content/**`, `game_assets/runtime/content/**`, `docs/content_review/**`, `docs/audio/**`, `docs/assets/AUDIO_NEEDS_MATRIX.md`, `game_assets/audio/**`, `game_assets/runtime/audio/**`, `lib/core/audio/**`.
> KI-Entwürfe sind `needsReview`; `approved` setzt nur der Nutzer. `pre-commit.ci - push: error during ci config` ignorieren (keine `.pre-commit-config.yaml`).
> **Batch- & Entblockungs-Regel (Ziel: bis zu 6 Tasks/Stundenlauf):** Alle referenzierten `docs/**` sind zum **Lesen** freigegeben. Pro Stundenlauf **bis zu 6 unabhängige `OPEN`-Tasks** (überschneidungsfreie Ziel-Dateien) direkt als Code/Tests auf `main` committen. Ist ein Task blockiert, max. 1 Bullet notieren und sofort mit dem nächsten `OPEN`-Task fortfahren. **GitHub-Connector:** Kein lokales Git/Flutter/Rebase nötig — direkt per GitHub-API auf `main` committen (CI prüft automatisch; nie wegen Docs/`[skip ci]`-Commits blocken).

## `CONTENT-05` · `P0` · `OPEN` — Release-Gate Inhalte (Prüfskript + Tests)
- **Ziel-Dateien:** `tool/content/validate_content_release_gate.py`, `tool/content/test_validate_content_release_gate.py`
- Read-only & fail-closed Prüfskript + Unit-Tests für DE+EN-Units (`game_assets/runtime/content/<lang>/<courseId>/<partId>.md`), Frontmatter, `approved`-Status und Fragenpools (exakt **20 Fragen/Unit** unter `<partId>_pool.json`, **35 Fragen/Stufen-Exam** unter `<courseId>_exam_pool.json`, Schema `ExamPool`/`ExamQuestion` in `lib/core/courses/exam_question.dart`). Offline-Default prüft `https://`-Syntax; Flag `--check-urls` prüft HTTP live (10 s Timeout). Setzt niemals `approved`.

## `AUDIO-05A` · `P0` · `OPEN` — Audio-Engine-Service & OGG-Playback-Interface (ohne Cue-Freigabe-Abhängigkeit)
- **Ziel-Dateien:** `lib/core/audio/audio_service.dart`, `lib/data/audio/ogg_audio_service.dart`, `test/data/audio/ogg_audio_service_test.dart`
- Reines Dart-Interface (`AudioService` in `lib/core/audio/`, ohne Flutter/dart:io) + Implementierung in `lib/data/audio/` für Musik/SFX/Ambience-Kanäle, Lautstärke/Mute, Audio-Fokus, App-Pause/Resume und fehlersicheren Fallback bei fehlender `.ogg`-Datei (vollständig per Mock-/Fake-Backend testbar — wartet **nicht** auf Nutzer-Hörfreigabe!).

## `CONTENT-06` · `P0` · `OPEN` — 2 SVG-Infografiken für `T1`-Einsteiger-Übersicht
- **Ziel-Dateien:** `docs/content_review/svg/t1_learning_path.svg`, `docs/content_review/svg/t1_three_tier_unlock.svg`
- Beide fehlenden Übersichts-Infografiken sauber als **SVG** mit exakten deutschen Labels anlegen: (1) Lernpfad `T1_E01–E06` inkl. `T1_E04` (`seedshop_starter_bridge`), (2) 3-Stufen-/Freischalt-Ablauf mit XP-Werten direkt aus `game_assets/runtime/data/skill_tree.json` (**`+60 XP`** / **`+250 XP`**). Keine eigenen Kurstexte erfinden; wartet **nicht** auf Dossier `01_`.

## `CONTENT-07` · `P1` · `OPEN` — Single-Source-of-Truth Kurs-Exporter (eBook / Weedify / WeedTube)
- **Ziel-Dateien:** `tool/content/export_course_formats.py`, `tool/content/test_export_course_formats.py`
- Deterministischer Python-Konverter + Unit-Tests: liest eine kanonische Kurs-Markdown-Datei nach `docs/content_review/part_template.md` und erzeugt strukturierte JSON-Ableitungen für **eBook** (Abschnitte/Metadaten), **Podcast „Weedify“** (Sprecherskript + Kapitelmarker) und **Video „WeedTube“** (Storyboard-Szenen). Ändert niemals `reviewStatus`.

## `CONTENT-08` · `P1` · `OPEN` — Runtime-Fragenpool-Loader & deterministischer Fragen-Zieher
- **Ziel-Dateien:** `lib/data/content/exam_pool_loader.dart`, `test/data/content/exam_pool_loader_test.dart`
- Lädt `<partId>_pool.json` und `<courseId>_exam_pool.json` über `AssetBundle`, parst via `ExamPool.fromJson`, zieht deterministisch mit `SeededRng` 5 Fragen (Tier 1/2) bzw. 6 Fragen (Tier 3) ohne Duplikate und liefert bei fehlendem/unvollständigem Pool ein sauberes Fehler-Ergebnis.

## `CONTENT-09` · `P1` · `OPEN` — ARB- & l10n-Konsistenzprüfer (DE ↔ EN + Compliance)
- **Ziel-Dateien:** `tool/content/check_l10n_parity.py`, `tool/content/test_check_l10n_parity.py`
- Prüft `lib/l10n/app_de.arb` gegen `lib/l10n/app_en.arb` auf Key-Parität, identische ICU-Platzhalter, nicht-leere Texte und verbotene Händler-/Verkaufsbegriffe (`docs/legal/COMPLIANCE.md` §5).

## `AUDIO-06` · `P1` · `OPEN` — Audio-Manifest-Builder & OGG-Budget-Validator
- **Ziel-Dateien:** `tool/audio/build_audio_manifest.py`, `tool/audio/test_build_audio_manifest.py`
- Prüft `docs/assets/AUDIO_NEEDS_MATRIX.md` gegen `game_assets/runtime/audio/` (Cue-IDs, OGG-Format, Dateigrößen-Budget) und generiert ein deterministisches Manifest (`pending_approval` für nicht freigegebene Cues; setzt niemals Freigaben).

## `AUDIO-05B` · `P1` · `BLOCKED` *(wartet auf Nutzer-Hörfreigabe der OGG-Cues)* — Freigegebene OGG-Cues anbinden
- Sobald Cues vom Nutzer freigegeben sind, über `OggAudioService` (`AUDIO-05A`) und `audio_manifest.json` (`AUDIO-06`) einbinden.

## `CONTENT-02` · `P0` · `BLOCKED` — T1 komplett (DE + EN + Fragenpools)
- Wartet auf das **Einzel-Dossier `01_` (T1)** vom Nutzer (`00_Master_Curriculum_SimParams.pdf` und `T2–T5` liegen vor). Keine eigenen Kurstexte/Fragen vorab schreiben!

## `CONTENT-03` · `P1` · `BLOCKED` — T9 (Ernte, Trocknung, Curing)
- Wartet auf das **Einzel-Dossier `09_` (T9)** vom Nutzer — keine Fragen vorab erstellen.

## `CONTENT-04` · `P1` · `BLOCKED` — T8 (Genetik/Samen, ohne Klone in 1.0)
- Wartet auf das **Einzel-Dossier `08_` (T8)** vom Nutzer (`seeds_genetics.md` bereits vorhanden).

## `AUDIO-03` · `P2` · `BLOCKED` — TTS / Voice (`qwen3-tts`)
- Geparkt für Stufe 3/5 (nicht gestrichen).


### Laufnotiz 31.12.2026 – CONTENT-05
- Befund: Das Release-Gate verlangte bisher `approved` für Markdown und Fragen, obwohl die verbindliche Lane-Regel KI-Lerninhalte dauerhaft auf `needsReview` belässt. Das ist ein Sicherheits-/Freigabewiderspruch.
- Korrektur: Gate akzeptiert ausschließlich `needsReview` und weist jeden anderen Reviewstatus zurück; es ändert keine Inhalte und setzt niemals `approved`. Tests decken gültiges `needsReview` sowie Zurückweisung von `approved` ab.
- CI-Befund vor Änderung für `08e470735ecb209771c46e73d0830ad55d7f86c0`: keine GitHub-Actions-Push-Runs; Combined Status enthält nur `pre-commit.ci - push: error during ci config` (laut Lane-Regel ignoriert). Dieser Befund ist kein grüner CI-Nachweis.
- CI des neuen Commits muss für dessen exakten SHA geprüft werden. Bis vollständig grüner maßgeblicher CI: Task bleibt OPEN, kein READY_FOR_QM.
