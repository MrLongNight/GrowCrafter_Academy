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
- DEV · Build Pipeline: Run-ID `52936774985` — CANCELLED (Run #538; Schicht 0 erfolgreich, Analyze in Schicht 1 abgebrochen, Tests/Coverage übersprungen). Kein grüner Nachweis für diesen SHA.

## `CONTENT-15` · `P1` · `IN_PROGRESS` — Curriculum-Fortschritts-Resolver (Runtime-Adapter)
- **Ziel-Dateien (neu anlegen):** `lib/data/content/curriculum_progress_resolver.dart`, `test/data/content/curriculum_progress_resolver_test.dart`
- Reines Dart-Mapping über die `skill_tree.json`-Struktur (`Track`/`Stage`/`Unit`/`prerequisite_stage_ids`/`unlocks_categories`): berechnet freigeschaltete Kursteile und Shop-Kategorien aus bestandenen IDs; Unit-Tests nutzen `package:flutter_test/flutter_test.dart`.
- Code-SHA: `f79c367f03a799f88332b872619625592f3efbe6` (Resolver inkl. transitiver Prerequisite-Auflösung; Tests: `7c4a735146a50b7ceb008e65863bd680c9989248`).
- DEV · Build Pipeline: Run-ID `52944398360` — FAILURE (Run #557); Format, Analyze und Unit/Widget-Tests erfolgreich, zwei unabhängige UI-Tests (`test/ui/game/disposal_screen_test.dart`, `test/ui/shop/seedshop_screen_test.dart`) fehlgeschlagen. Kein grünes Gate für diesen SHA.

## `AUDIO-08` · `P1` · `IN_PROGRESS` — Audio-Cue-Abdeckungsreport (Matrix vs. Router vs. Runtime)
- **Ziel-Dateien:** `tool/audio/report_audio_coverage.py`, `tool/audio/test_report_audio_coverage.py`
- Read-only Report + Unit-Tests vergleichen Cue-IDs/P0-Prioritäten der Matrix mit Router-Zuordnungen und vorhandenen Runtime-OGGs; melden fehlende P0-Cues, ungeroutete P0-Cues und Router-Verweise ohne Matrixeintrag. Es werden keine Audiodateien erzeugt, verändert oder freigegeben.
- Code-SHA: `9dda5943fff1d02f1d58884542bdf06875c86d24` (Report); Tests-Commit: `8886caf36c4bb06a0460bb176c1e29b7c3d4971b`.
- DEV · Build Pipeline: Run-ID `52939601991` — QUEUED für den exakten Code-SHA.

## `AUDIO-09` · `P2` · `IN_PROGRESS` — Szenen-Audio-Cue-Dispatcher (Vorbereitung `AUDIO-05B`)
- **Ziel-Dateien (neu angelegt):** `lib/core/audio/audio_cue_dispatcher.dart`, `test/core/audio/audio_cue_dispatcher_test.dart`
- Koppelt `SceneAudioRouter` an `AudioService`: spielt nur explizit freigegebene Cue-IDs aus einer injizierten Allowlist ab; nicht freigegebene bzw. `pending_approval`-Cues bleiben stumm. Vier Unit-Tests ohne Audio-Hardware.
- Code-SHA: `23a4491643212bc90dc310cabacb325452692c9e` (Tests; Dispatcher: `e362ca3796130698d8a057229b3a77a67ace3ce`).

## `CONTENT-16` · `P2` · `OPEN` — Review-Frontmatter- & `needsReview`-Batch-Report
- **Ziel-Dateien (neu anlegen):** `tool/content/report_review_status.py`, `tool/content/test_report_review_status.py`
- Read-only Python-Report + Unit-Tests über `docs/content_review/**`: zählt `reviewStatus`-Werte (`needsReview`, `approved`, fehlend) je Track und meldet fehlende Pflicht-Frontmatter-Felder ohne Dateien zu ändern.

## `AUDIO-05B` · `P1` · `BLOCKED` *(wartet auf Nutzer-Hörfreigabe der OGG-Cues)* — Freigegebene OGG-Cues anbinden
- Sobald Cues vom Nutzer freigegeben sind, über `OggAudioService` (`AUDIO-05A`, erledigt), `audio_manifest.json` (`AUDIO-06`, erledigt) und `AudioCueDispatcher` (`AUDIO-09`) einbinden.

## `CONTENT-02` · `P0` · `OPEN` — T1 Basis-Textdateien (Single Source of Truth, DE + EN + Fragenpools)
- **Quellen (im Repo):** `docs/content_review/deepsearch/00_Master_Curriculum_SimParams.md`, `docs/content_review/deepsearch/01_Recherche_Track1_Erde_Indoor.md`, `docs/content_review/part_template.md`
- **Ziel-Dateien:** `docs/content_review/t1/**` (kanonische Markdown-eBook-Basis je Einheit `T1_E01–E06` inkl. DE/EN & Fragenpool, `reviewStatus: needsReview` — dient per Code als eBook und via Drive-Transfer als Vorlage für Gemini Podcast/Video).

## `CONTENT-03` · `P1` · `OPEN` — T9 Basis-Textdateien (Ernte, Trocknung, Curing — DE + EN + Fragenpools)
- **Quellen (im Repo):** `docs/content_review/deepsearch/00_Master_Curriculum_SimParams.md`, `docs/content_review/deepsearch/09_Recherche_Track9_Ernte_Trocknung_Curing_und_Lagerung.md`, `docs/content_review/part_template.md`
- **Ziel-Dateien:** `docs/content_review/t9/**` (kanonische Markdown-eBook-Basis + Fragenpools, `reviewStatus: needsReview`).

## `CONTENT-04` · `P1` · `OPEN` — T8 Basis-Textdateien (Genetik/Samen ohne Klone in 1.0 — DE + EN + Fragenpools)
- **Quellen (im Repo):** `docs/content_review/deepsearch/00_Master_Curriculum_SimParams.md`, `docs/content_review/deepsearch/08_Recherche_Track8_Genetiker_Samen_und_Stecklinge.md`, `docs/content_review/part_template.md`
- **Ziel-Dateien:** `docs/content_review/t8/**` (kanonische Markdown-eBook-Basis ohne Klon-Freischaltung in 1.0 + Fragenpools, `reviewStatus: needsReview`).

## `AUDIO-03` · `P2` · `BLOCKED` — TTS / Voice (`qwen3-tts`)
- Geparkt für Stufe 3/5 (nicht gestrichen).
