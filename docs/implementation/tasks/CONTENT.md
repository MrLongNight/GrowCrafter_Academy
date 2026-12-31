# Lane `CONTENT` — Lerninhalte, Audio & TTS

> Vereint `CONTENT` + `AUDIO`. **Scope:** `lib/data/content/**`, `game_assets/runtime/content/**`, `docs/content_review/**`, `docs/audio/**`, `docs/assets/AUDIO_NEEDS_MATRIX.md`, `game_assets/audio/**`, `game_assets/runtime/audio/**`, `lib/core/audio/**`, `tool/content/**`, `tool/audio/**`.
> KI-Entwürfe sind `needsReview`; `approved` setzt nur der Nutzer. `pre-commit.ci - push: error during ci config` ignorieren (keine `.pre-commit-config.yaml`).
> **10-Min.-Takt & Entblockungs-Regel (1 Task/Lauf):** Alle referenzierten `docs/**` sind zum **Lesen** freigegeben. Pro Lauf **genau einen** Task direkt per GitHub-Connector auf `main` umsetzen (1 bis wenige Einzeldatei-Commits `[<TASK-ID>]`, kein lokales Git/Flutter/Rebase nötig; `pre-commit.ci` ignorieren). Läuft `DEV · Build Pipeline` für einen vorigen Task noch, direkt nächsten `OPEN`-Task mit anderen Ziel-Dateien starten; bei echtem Blocker max. 1 Bullet (`BLOCKED`) und sofort nächsten `OPEN`-Task wählen.

## `CONTENT-14` · `P1` · `REWORK` — Katalog- & Skill-Tree-Integritätscheck
- **Ziel-Dateien:** `tool/content/check_catalog_integrity.py`, `tool/content/test_check_catalog_integrity.py`
- `validate_catalogs` vergleicht aktuell `unit.unlocks_categories` (feingranulare Tags wie `tents_indoor_t1`, `seedshop_tier1_auto_photo`) 1:1 mit `growshop_catalog.json` `product.category` (`tents_structures`, `lighting`) und meldet deshalb auf den echten Daten ~100 Fehlalarme.
- Abgleich auf das reale Schema in `game_assets/runtime/data/` umstellen (`unlock_any_of` gegen Stage-/Unit-/Seminar-IDs statt falscher Kategorie-Gleichheit) und Regressionstest ergänzen, sodass `python3 tool/content/check_catalog_integrity.py game_assets/runtime/data` Exit 0 liefert.

## `AUDIO-09` · `P2` · `IN_PROGRESS` — Szenen-Audio-Cue-Dispatcher (Vorbereitung `AUDIO-05B`)
- **Ziel-Dateien:** `lib/core/audio/audio_cue_dispatcher.dart`, `test/core/audio/audio_cue_dispatcher_test.dart`
- Code-SHA: `23a4491643212bc90dc310cabacb325452692c9e` (Dispatcher + Unit-Tests auf `main`; Vorgänger-Run abgebrochen, wartet auf Ergebnis von `DEV · Build Pipeline` `52945312782`).

## `CONTENT-16` · `P2` · `OPEN` — Review-Frontmatter- & `needsReview`-Batch-Report
- **Ziel-Dateien (neu anlegen):** `tool/content/report_review_status.py`, `tool/content/test_report_review_status.py`
- Read-only Python-Report + Unit-Tests über `docs/content_review/**`: zählt `reviewStatus`-Werte (`needsReview`, `approved`, fehlend) je Track und meldet fehlende Pflicht-Frontmatter-Felder ohne Dateien zu ändern.

## `CONTENT-17` · `P1` · `OPEN` — SVG-Hygiene & `skill_tree.json`-XP-Abgleich
- **Ziel-Dateien:** `docs/content_review/svg/t8_seed_track_overview.svg`, `docs/content_review/svg/t9_harvest_curing_overview.svg`, `tool/content/check_svg_xp_parity.py`, `tool/content/test_check_svg_xp_parity.py`
- Fehlenden finalen LF-Zeilenumbruch in beiden SVGs ergänzen (von `validate_svgs.py` gemeldet), damit `python3 tool/content/validate_svgs.py` Exit 0 liefert.
- Read-only Python-Check + Unit-Tests ergänzen, der XP-Werte in den SVGs gegen `game_assets/runtime/data/skill_tree.json` abgleicht und Abweichungen meldet (keine Kurs-/XP-Werte blind umschreiben).

## `CONTENT-18` · `P1` · `OPEN` — Laufzeit-Content-Bundle-Validator
- **Ziel-Dateien (neu anlegen):** `tool/content/check_runtime_content_bundle.py`, `tool/content/test_check_runtime_content_bundle.py`
- Read-only Python-Validator + Unit-Tests für `game_assets/runtime/content/{de,en}/**`: prüft UTF-8/LF, gültiges Frontmatter, verbietet ungeprüftes `reviewStatus: approved` und listet fehlende EN-Spiegelungen (aktuell z. B. `seeds_genetics.md`).

## `CONTENT-19` · `P1` · `OPEN` — Exam-Pool-Schema- & Quellen-Audit
- **Ziel-Dateien (neu anlegen):** `tool/content/audit_exam_pools.py`, `tool/content/test_audit_exam_pools.py`
- Read-only Python-Audit + Unit-Tests passend zu `lib/data/content/exam_pool_loader.dart`: prüft Pflichtfelder, eindeutige Fragen-/Antwort-IDs, ≥ 3 unabhängige Quellen und Default `needsReview`.

## `CONTENT-20` · `P2` · `OPEN` — `CourseContentLoader`-Randfall-Tests
- **Ziel-Dateien (neu anlegen):** `test/data/content/course_content_loader_edge_cases_test.dart`
- Unit-Tests für fehlendes Frontmatter, ungültige Struktur, fehlende Asset-Pfade und DE/EN-Fallback ohne Änderung an `lib/data/content/course_content_loader.dart`.

## `AUDIO-10` · `P2` · `OPEN` — Audio-Matrix-Validator
- **Ziel-Dateien (neu anlegen):** `tool/audio/validate_audio_matrix.py`, `tool/audio/test_validate_audio_matrix.py`
- Read-only Python-Validator + Unit-Tests für `docs/assets/AUDIO_NEEDS_MATRIX.md`: prüft eindeutige Cue-IDs, gültige Prioritäten (`P0`/`P1`/`P2`), `.ogg`-Dateinamen ohne Leerzeichen und konsistente Tabellenspalten.

## `AUDIO-11` · `P2` · `OPEN` — Audio-Manifest-zu-Dispatcher-Bridge
- **Ziel-Dateien (neu anlegen):** `lib/core/audio/audio_cue_manifest_bridge.dart`, `test/core/audio/audio_cue_manifest_bridge_test.dart`
- Extrahiert aus `audio_manifest.json` ausschließlich explizit als `approved` markierte Cue-IDs als unveränderliche Allowlist für `AudioCueDispatcher` (`pending_approval` bleibt immer ausgeschlossen); mit Unit-Tests ohne Audio-Hardware.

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
