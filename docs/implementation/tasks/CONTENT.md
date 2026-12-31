# Lane `CONTENT` — Lerninhalte, Audio & TTS

> Vereint `CONTENT` + `AUDIO`. **Scope:** `lib/data/content/**`, `game_assets/runtime/content/**`, `docs/content_review/**`, `docs/audio/**`, `docs/assets/AUDIO_NEEDS_MATRIX.md`, `game_assets/audio/**`, `game_assets/runtime/audio/**`, `lib/core/audio/**`, `tool/content/**`, `tool/audio/**`.
> KI-Entwürfe sind `needsReview`; `approved` setzt nur der Nutzer. `pre-commit.ci - push: error during ci config` ignorieren (keine `.pre-commit-config.yaml`).
> **10-Min.-Takt & Entblockungs-Regel (1 Task/Lauf):** Alle referenzierten `docs/**` sind zum **Lesen** freigegeben. Pro Lauf **genau einen** Task direkt per GitHub-Connector auf `main` umsetzen (1 bis wenige Einzeldatei-Commits `[<TASK-ID>]`, kein lokales Git/Flutter/Rebase nötig; `pre-commit.ci` ignorieren). Läuft `DEV · Build Pipeline` für einen vorigen Task noch, direkt nächsten `OPEN`-Task mit anderen Ziel-Dateien starten; bei echtem Blocker max. 1 Bullet (`BLOCKED`) und sofort nächsten `OPEN`-Task wählen.

## `CONTENT-11` · `P0` · `IN_PROGRESS` — 2 Struktur-SVGs für `T8` (Samen/Genetik) & `T9` (Ernte/Curing)
- **Ziel-Dateien (neu anlegen, 1 Commit je SVG erlaubt):** `docs/content_review/svg/t8_seed_track_overview.svg`, `docs/content_review/svg/t9_harvest_curing_overview.svg`
- Nur Struktur, IDs, Voraussetzungen, XP-Werte und KCanG-Leitplanken direkt aus `game_assets/runtime/data/skill_tree.json` und `lib/core/legal/cang_rules.dart` darstellen (T8 ohne Klone in 1.0). Keine eigenen Kurstexte erfinden; wartet nicht auf Dossiers `08_`/`09_`.
- Code-SHA: `f5656e9cea9dd47c9b68e9835ee45e434a2e32d9` (zweiter SVG-Commit; erster SVG-Commit: `f5cdf5ca3ea47be901579c7444c235a65c96a39f`).

## `CONTENT-12` · `P0` · `OPEN` — SVG-Validator & A11y-Check für `docs/content_review/svg/`
- **Ziel-Dateien (neu anlegen):** `tool/content/validate_svgs.py`, `tool/content/test_validate_svgs.py`
- Deterministischer Python-Check + Unit-Tests: prüft XML-Wohlgeformtheit, `viewBox`, `<title>`/`<desc>`-Barrierefreiheit, keine `<script>`-Tags oder externen URLs, sowie konsistente UTF-8-Zeilenenden.

## `CONTENT-12` · `P0` · `IN_PROGRESS` — SVG-Validator & A11y-Check für `docs/content_review/svg/`
- **Ziel-Dateien:** `tool/content/validate_svgs.py`, `tool/content/test_validate_svgs.py`
- Deterministischer Python-Check + Unit-Tests: XML-Wohlgeformtheit, positives vierteiliges `viewBox`, nichtleere `<title>`/`<desc>`, keine `<script>`-Elemente oder externen URL-Referenzen sowie UTF-8 mit LF-Zeilenenden und finalem LF.
- Code-SHA: `ff869c5001f5c4b65264401115466e4075522fff` (Validator: `be95f3ff18d80ba9572585bcc10195a9d3a6bcab`; Tests: `ff869c5001f5c4b65264401115466e4075522fff`).
- DEV · Build Pipeline: Run-ID `52932722662` — `queued`; keine QM-Freigabe bis zum grünen Abschluss.

## `CONTENT-13` · `P1` · `OPEN` — Export-Schema-Validator (`eBook` / `Weedify` / `WeedTube`)
- **Ziel-Dateien (neu anlegen):** `tool/content/validate_exported_formats.py`, `tool/content/test_validate_exported_formats.py`
- Prüft die JSON-Ausgaben von `tool/content/export_course_formats.py` auf Pflichtfelder, deterministische Kapitel-/Szenen-Reihenfolge und stellt sicher, dass `reviewStatus` niemals automatisch auf `approved` gesetzt wird.

## `CONTENT-14` · `P1` · `OPEN` — Katalog- & Skill-Tree-Integritätscheck
- **Ziel-Dateien (neu anlegen):** `tool/content/check_catalog_integrity.py`, `tool/content/test_check_catalog_integrity.py`
- Cross-checkt `game_assets/runtime/data/skill_tree.json`, `growshop_catalog.json`, `seedshop_catalog.json` und `growshop_equipment_mapping.json` auf eindeutige IDs, positive Preise, gültige Prerequisites und konsistente Slot-/Kategorie-Referenzen.

## `CONTENT-15` · `P1` · `OPEN` — Curriculum-Fortschritts-Resolver (Runtime-Adapter)
- **Ziel-Dateien (neu anlegen):** `lib/data/content/curriculum_progress_resolver.dart`, `test/data/content/curriculum_progress_resolver_test.dart`
- Reines Dart-Mapping über die `skill_tree.json`-Struktur (`Track`/`Stage`/`Unit`/`prerequisite_stage_ids`/`unlocks_categories`): berechnet freigeschaltete Kursteile und Shop-Kategorien aus bestandenen IDs; Unit-Tests nutzen `package:flutter_test/flutter_test.dart`.

## `AUDIO-08` · `P1` · `OPEN` — Audio-Cue-Abdeckungsreport (Matrix vs. Router vs. Runtime)
- **Ziel-Dateien (neu anlegen):** `tool/audio/report_audio_coverage.py`, `tool/audio/test_report_audio_coverage.py`
- Read-only Report + Unit-Tests: gleicht `docs/assets/AUDIO_NEEDS_MATRIX.md` gegen `lib/core/audio/scene_audio_router.dart` und `game_assets/runtime/audio/` ab; listet fehlende P0-Cues und ungeroutete Aktionen ohne Audio zu erfinden oder freizugeben.

## `AUDIO-09` · `P2` · `OPEN` — Szenen-Audio-Cue-Dispatcher (Vorbereitung `AUDIO-05B`)
- **Ziel-Dateien (neu anlegen):** `lib/core/audio/audio_cue_dispatcher.dart`, `test/core/audio/audio_cue_dispatcher_test.dart`
- Koppelt `SceneAudioRouter` an `AudioService`: spielt nur explizit freigegebene Cue-IDs aus einer injizierten Allowlist ab (`pending_approval` bleibt stumm), mit Unit-Tests ohne Audio-Hardware.

## `AUDIO-05B` · `P1` · `BLOCKED` *(wartet auf Nutzer-Hörfreigabe der OGG-Cues)* — Freigegebene OGG-Cues anbinden
- Sobald Cues vom Nutzer freigegeben sind, über `OggAudioService` (`AUDIO-05A`, erledigt), `audio_manifest.json` (`AUDIO-06`, erledigt) und `AudioCueDispatcher` (`AUDIO-09`) einbinden.

## `CONTENT-02` · `P0` · `BLOCKED` — T1 komplett (DE + EN + Fragenpools)
- Wartet auf das **Einzel-Dossier `01_` (T1)** vom Nutzer (`00_Master_Curriculum_SimParams.pdf` und `T2–T5` liegen vor). Keine eigenen Kurstexte/Fragen vorab schreiben!

## `CONTENT-03` · `P1` · `BLOCKED` — T9 (Ernte, Trocknung, Curing)
- Wartet auf das **Einzel-Dossier `09_` (T9)** vom Nutzer — keine Fragen vorab erstellen.

## `CONTENT-04` · `P1` · `BLOCKED` — T8 (Genetik/Samen, ohne Klone in 1.0)
- Wartet auf das **Einzel-Dossier `08_` (T8)** vom Nutzer (`seeds_genetics.md` bereits vorhanden).

## `AUDIO-03` · `P2` · `BLOCKED` — TTS / Voice (`qwen3-tts`)
- Geparkt für Stufe 3/5 (nicht gestrichen).
