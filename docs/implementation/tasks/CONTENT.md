# Lane `CONTENT` — Lerninhalte, Audio & TTS

> Vereint `CONTENT` + `AUDIO`. **Scope:** `lib/data/content/**`, `game_assets/runtime/content/**`, `docs/content_review/**`, `docs/audio/**`, `docs/assets/AUDIO_NEEDS_MATRIX.md`, `game_assets/audio/**`, `game_assets/runtime/audio/**`, `lib/core/audio/**`, `tool/content/**`, `tool/audio/**`.
> KI-Entwürfe sind `needsReview`; `approved` setzt nur der Nutzer. `pre-commit.ci - push: error during ci config` ignorieren (keine `.pre-commit-config.yaml`).
> **10-Min.-Takt & Entblockungs-Regel (1 Task/Lauf):** Alle referenzierten `docs/**` sind zum **Lesen** freigegeben. Pro Lauf **genau einen** Task direkt per GitHub-Connector auf `main` umsetzen (1 bis wenige Einzeldatei-Commits `[<TASK-ID>]`, kein lokales Git/Flutter/Rebase nötig; `pre-commit.ci` ignorieren). Läuft `DEV · Build Pipeline` für einen vorigen Task noch, direkt nächsten `OPEN`-Task mit anderen Ziel-Dateien starten; bei echtem Blocker max. 1 Bullet (`BLOCKED`) und sofort nächsten `OPEN`-Task wählen.

## `CONTENT-12` · `P0` · `IN_PROGRESS` — SVG-Validator & A11y-Check für `docs/content_review/svg/`
- **Ziel-Dateien:** `tool/content/validate_svgs.py`, `tool/content/test_validate_svgs.py`
- Deterministischer Python-Check + Unit-Tests: XML-Wohlgeformtheit, positives vierteiliges `viewBox`, nichtleere `<title>`/`<desc>`, keine `<script>`-Elemente oder externen URL-Referenzen sowie UTF-8 mit LF-Zeilenenden und finalem LF.
- Code-SHA: `ff869c5001f5c4b65264401115466e4075522fff` (Validator: `be95f3ff18d80ba9572585bcc10195a9d3a6bcab`; Tests: `ff869c5001f5c4b65264401115466e4075522fff`).
- DEV · Build Pipeline: Run-ID `52932722662` — FAILURE; der Analyzer bricht wegen zahlreicher bereits bestehender Fehler in `test/game/walker_and_world_stage_test.dart` (u. a. mehrdeutige Flutter-/material_ui-Imports) ab; CONTENT-12-Dateien sind nicht betroffen.
- **BLOCKED:** Grünes DEV-Gate wird durch Flutter-Analysefehler außerhalb der CONTENT-12-Zieldateien verhindert; Behebung gehört in die zuständige Test-/UI-Lane.

## `CONTENT-13` · `P1` · `READY_FOR_QM` — Export-Schema-Validator (`eBook` / `Weedify` / `WeedTube`)
- **Ziel-Dateien:** `tool/content/validate_exported_formats.py`, `tool/content/test_validate_exported_formats.py`
- Prüft die JSON-Ausgaben von `tool/content/export_course_formats.py` auf Pflichtfelder, übereinstimmende Metadaten, deterministische Kapitel-/Szenen-Reihenfolge und verbietet `reviewStatus: approved`.
- Code-SHA: `980f8059c73d499b23036d4902525ff1781d4c3f` (Validator: `b3750f61ba18d88f08d0110c95b70cf0a187e374`; Tests: `980f8059c73d499b23036d4902525ff1781d4c3f`).
- DEV · Build Pipeline: Run-ID `52935849684` — SUCCESS (Run #534; Format, Analyze, Unit/Widget/UI-Tests, Core-Coverage und Guardrails erfolgreich).

## `CONTENT-14` · `P1` · `IN_PROGRESS` — Katalog- & Skill-Tree-Integritätscheck
- **Ziel-Dateien:** `tool/content/check_catalog_integrity.py`, `tool/content/test_check_catalog_integrity.py`
- Cross-checkt eindeutige Produkt-/Brand-/Breeder-/Stage-/Unit-/Seminar-IDs, positive Preise, gültige Prerequisites und Unlock-Referenzen sowie vollständige Growshop-Equipment-Zuordnungen und Slot-Abhängigkeiten.
- Code-SHA: `cb123b7b973815cebdeae2b9c1bc2759f04885b4` (Validator: `cb123b7b973815cebdeae2b9c1bc2759f04885b4`; Tests: `3a794100d845bcb0302153ce3b3e1ac8a2798093`).
- DEV · Build Pipeline: Für den finalen Code-SHA wurde unmittelbar nach dem Push noch kein Run angelegt.

## `CONTENT-14` · `P1` · `OPEN` — Katalog- & Skill-Tree-Integritätscheck (historischer Task-Eintrag ersetzt durch IN_PROGRESS oben)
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

## `CONTENT-16` · `P2` · `OPEN` — Review-Frontmatter- & `needsReview`-Batch-Report
- **Ziel-Dateien (neu anlegen):** `tool/content/report_review_status.py`, `tool/content/test_report_review_status.py`
- Read-only Python-Report + Unit-Tests über `docs/content_review/**`: zählt `reviewStatus`-Werte (`needsReview`, `approved`, fehlend) je Track und meldet fehlende Pflicht-Frontmatter-Felder ohne Dateien zu ändern.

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
