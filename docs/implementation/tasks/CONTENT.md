# Lane `CONTENT` — Lerninhalte, Audio & TTS

> Vereint `CONTENT` + `AUDIO`. **Scope:** `lib/data/content/**`, `game_assets/runtime/content/**`, `docs/content_review/**`, `docs/audio/**`, `docs/assets/AUDIO_NEEDS_MATRIX.md`, `game_assets/audio/**`, `game_assets/runtime/audio/**`, `lib/core/audio/**`.
> KI-Entwürfe sind `needsReview`; `approved` setzt nur der Nutzer. `pre-commit.ci - push: error during ci config` ignorieren (keine `.pre-commit-config.yaml`).
> **10-Min.-Takt & Entblockungs-Regel (1 Task/Lauf):** Alle referenzierten `docs/**` sind zum **Lesen** freigegeben. Pro Lauf **genau einen** Task direkt per GitHub-Connector auf `main` umsetzen (1 bis wenige Einzeldatei-Commits `[<TASK-ID>]`, kein lokales Git/Flutter/Rebase nötig; `pre-commit.ci` ignorieren). Läuft `DEV · Build Pipeline` für einen vorigen Task noch, direkt nächsten `OPEN`-Task mit anderen Ziel-Dateien starten; bei echtem Blocker max. 1 Bullet (`BLOCKED`) und sofort nächsten `OPEN`-Task wählen.

## `AUDIO-07` · `P1` · `IN_PROGRESS` — Szenen-Audio-Cue-Router (Szene/Event → Cue-ID)
- **CI-Fix in PR #21:** Vorheriger SHA `65c2d7a` war rot (`52906637846`: Dart-Format + verbotener `lib/game/`-Import in `lib/core/audio/`). Im PR #21 auf kanonische `SceneId.folderName`-Strings entkoppelt, Enum-Doku ergänzt & formatiert (`tool/check.dart` & `dart format` lokal PASS).
- Reines Dart-Mapping von `SceneId.folderName` und Spiel-Aktionen (`plant`, `water`, `harvest`, `purchase`, `examPass`, `alert`) auf die `P0-MVP`-Cue-IDs aus `docs/assets/AUDIO_NEEDS_MATRIX.md` + Unit-Test. Nicht belegte Scene/Action-Kombinationen liefern `null`.

## `CONTENT-11` · `P1` · `OPEN` — `skill_tree.json` Schema- & Referenz-Validator
- **Ziel-Dateien (neu anlegen):** `tool/content/validate_skill_tree.py`, `tool/content/test_validate_skill_tree.py`
- Read-only Prüfer + Unit-Tests für `game_assets/runtime/data/skill_tree.json`: eindeutige Track-/Stage-/Unit-IDs, azyklische `prerequisite_stage_ids`, Abgleich der `unlocks_categories` gegen `growshop_catalog.json`/`seedshop_catalog.json`, sowie konsistente XP-/Quiz-Werte (`+60 XP` / `+250 XP`). Keine Kurstexte ändern.

## `CONTENT-12` · `P1` · `OPEN` — Single-Source Batch-Exporter & Drift-Check (`eBook` / `Weedify` / `WeedTube`)
- **Ziel-Dateien (neu anlegen):** `tool/content/batch_export_courses.py`, `tool/content/test_batch_export_courses.py`
- Nutzt `tool/content/export_course_formats.py` für alle `.md`-Dateien unter `game_assets/runtime/content/` (z. B. `de/indoor_basics/seeds_genetics.md`), unterstützt `--check` (Drift-Erkennung ohne Dateischreibzugriff) und verhindert jede Hochstufung von `reviewStatus` auf `approved`.

## `CONTENT-13` · `P1` · `OPEN` — `ExamEngine`- & `CourseUnlockService`-Edge-Case-Tests
- **Ziel-Dateien (neu anlegen):** `test/core/courses/exam_and_unlock_edge_cases_test.dart`
- Regressionstests (`package:flutter_test/flutter_test.dart`) gegen `lib/core/courses/exam_engine.dart` und `course_unlock_service.dart`: 80-%-Schwelle (4/5 bzw. 8/10), Zeitlimit, `T1_E04` → `seedshop_starter_bridge`, `T1_S1` → `T1_S2`, kein Doppel-XP bei Wiederholung.

## `AUDIO-08` · `P1` · `OPEN` — `AUDIO_NEEDS_MATRIX.md` Lizenz- & Quellen-Auditor
- **Ziel-Dateien (neu anlegen):** `tool/audio/audit_audio_licenses.py`, `tool/audio/test_audit_audio_licenses.py`
- Read-only Prüfer + Unit-Tests für `docs/assets/AUDIO_NEEDS_MATRIX.md`: validiert exaktes 6-Spalten-Format, eindeutige `sound_id`, dokumentierte Quelle/Lizenz bei allen `P0-MVP`-Einträgen und erzeugt JSON-Zusammenfassung offener Hörfreigaben (setzt niemals Freigaben).

## `CONTENT-14` · `P1` · `OPEN` — 2 Fakten-SVGs: KCanG-Leitplanken & Single-Source-Kurs-Pipeline
- **Ziel-Dateien (neu anlegen):** `docs/content_review/svg/kcang_limits_overview.svg`, `docs/content_review/svg/single_source_pipeline.svg`
- Zwei kompakte Übersichts-SVGs ausschließlich aus bestätigten Repo-Fakten (`lib/core/legal/cang_rules.dart`: 25 g unterwegs, 50 g Wohnung, 60 g Strafgrenze, 3 lebende Pflanzen, Stand `2026-12-10`; sowie Single-Source-Pipeline `Basis-MD → eBook / Weedify / WeedTube`, `needsReview → Nutzer-Freigabe`). Keine Kurstexte erfinden.

## `CONTENT-15` · `P1` · `OPEN` — Content-Frontmatter- & Glossar-Prüfer
- **Ziel-Dateien (neu anlegen):** `tool/content/check_content_glossary.py`, `tool/content/test_check_content_glossary.py`
- Read-only Prüfer + Unit-Tests für `game_assets/runtime/content/` & `docs/content_review/CONTENT_MATRIX.md`: validiert Pflichtfelder im Frontmatter, mindestens 3 unabhängige `sources`-URLs und konsistente IDs (`T1_E01–E06`, `seeds_genetics`), ohne Kurstexte oder `reviewStatus` zu ändern.

## `AUDIO-05B` · `P1` · `BLOCKED` *(wartet auf Nutzer-Hörfreigabe der OGG-Cues)* — Freigegebene OGG-Cues anbinden
- Sobald Cues vom Nutzer freigegeben sind, über `OggAudioService` (`AUDIO-05A`, erledigt) und `audio_manifest.json` (`AUDIO-06`, erledigt) einbinden.

## `CONTENT-02` · `P0` · `BLOCKED` — T1 komplett (DE + EN + Fragenpools)
- Wartet auf das **Einzel-Dossier `01_` (T1)** vom Nutzer (`00_Master_Curriculum_SimParams.pdf` und `T2–T5` liegen vor). Keine eigenen Kurstexte/Fragen vorab schreiben!

## `CONTENT-03` · `P1` · `BLOCKED` — T9 (Ernte, Trocknung, Curing)
- Wartet auf das **Einzel-Dossier `09_` (T9)** vom Nutzer — keine Fragen vorab erstellen.

## `CONTENT-04` · `P1` · `BLOCKED` — T8 (Genetik/Samen, ohne Klone in 1.0)
- Wartet auf das **Einzel-Dossier `08_` (T8)** vom Nutzer (`seeds_genetics.md` bereits vorhanden).

## `AUDIO-03` · `P2` · `BLOCKED` — TTS / Voice (`qwen3-tts`)
- Geparkt für Stufe 3/5 (nicht gestrichen).
