# Lane `CONTENT` — Lerninhalte, Audio & TTS

> Vereint `CONTENT` + `AUDIO`. **Scope:** `lib/data/content/**`, `game_assets/runtime/content/**`, `docs/content_review/**`, `docs/audio/**`, `docs/assets/AUDIO_NEEDS_MATRIX.md`, `game_assets/audio/**`, `game_assets/runtime/audio/**`, `lib/core/audio/**`, `tool/content/**`, `tool/audio/**`.
> KI-Entwürfe sind `needsReview`; `approved` setzt nur der Nutzer. `pre-commit.ci - push: error during ci config` ignorieren (keine `.pre-commit-config.yaml`).
> **10-Min.-Takt & Entblockungs-Regel (1 Task/Lauf):** Alle referenzierten `docs/**` sind zum **Lesen** freigegeben. Pro Lauf **genau einen** Task direkt per GitHub-Connector auf `main` umsetzen (1 bis wenige Einzeldatei-Commits `[<TASK-ID>]`, kein lokales Git/Flutter/Rebase nötig; `pre-commit.ci` ignorieren). Läuft `DEV · Build Pipeline` für einen vorigen Task noch, direkt nächsten `OPEN`-Task mit anderen Ziel-Dateien starten; bei echtem Blocker max. 1 Bullet (`BLOCKED`) und sofort nächsten `OPEN`-Task wählen.

## `CONTENT-14` · `P1` · `READY_FOR_QM` — Katalog- & Skill-Tree-Integritätscheck
- **Ziel-Dateien:** `tool/content/check_catalog_integrity.py`, `tool/content/test_check_catalog_integrity.py`
- Entfernt den unzulässigen 1:1-Abgleich zwischen Skill-Tree-Unlock-Tags und Growshop-Produktkategorien. `unlock_any_of` wird weiterhin gegen Stage-/Unit-/Seminar-IDs geprüft.
- Regressionstest ergänzt; Code-SHA: `9117b254970af3316775678e1fc0920f71a3f2bb`; DEV · Build Pipeline #564 (Run-ID `52947034144`) SUCCESS.

## `AUDIO-09` · `P2` · `IN_PROGRESS` — Szenen-Audio-Cue-Dispatcher (Vorbereitung `AUDIO-05B`)
- **Ziel-Dateien:** `lib/core/audio/audio_cue_dispatcher.dart`, `test/core/audio/audio_cue_dispatcher_test.dart`
- Code-SHA: `8922382676697ab366e7f67dbc816e6d7378797c` (Regressionstest zur defensiven Allowlist-Kopie; `dispose()`-Analyzerfehler im Test korrigiert; Task bleibt bis zu einer vollständig grünen DEV-Pipeline `IN_PROGRESS`).

## `CONTENT-16` · `P2` · `READY_FOR_QM` — Review-Frontmatter- & `needsReview`-Batch-Report
- **Ziel-Dateien (neu anlegen):** `tool/content/report_review_status.py`, `tool/content/test_report_review_status.py`
- Read-only Python-Report + Unit-Tests über `docs/content_review/**`: zählt `reviewStatus`-Werte (`needsReview`, `approved`, fehlend) je Track und meldet fehlende Pflicht-Frontmatter-Felder ohne Dateien zu ändern.
- Code-SHA: `1a8a8bacda8f5c4ddebfbaf91a3b0a87fd72b8b2`; DEV · Build Pipeline #582 (Run-ID `52955350622`) SUCCESS.

## `CONTENT-17` · `P1` · `IN_PROGRESS` — SVG-Hygiene & `skill_tree.json`-XP-Abgleich
- **Ziel-Dateien:** `docs/content_review/svg/t8_seed_track_overview.svg`, `docs/content_review/svg/t9_harvest_curing_overview.svg`, `tool/content/check_svg_xp_parity.py`, `tool/content/test_check_svg_xp_parity.py`
- Fehlenden finalen LF-Zeilenumbruch in beiden SVGs ergänzen (von `validate_svgs.py` gemeldet), damit `python3 tool/content/validate_svgs.py` Exit 0 liefert.
- Read-only Python-Check + Unit-Tests gleichen XP-Werte in den SVGs gegen `game_assets/runtime/data/skill_tree.json` ab; doppelte Stage-IDs über mehrere SVGs werden ebenfalls erkannt. Code-SHA: `b2678e7fcd10b5eab9836c1a9f24e18645850477` (Validator); Test-SHA: `c4408995d20ddb4703feb841dce7fd151bc7b249`.

## `CONTENT-18` · `P1` · `READY_FOR_QM` — Laufzeit-Content-Bundle-Validator
- **Ziel-Dateien:** `tool/content/check_runtime_content_bundle.py`, `tool/content/test_check_runtime_content_bundle.py`
- Read-only Validator prüft UTF-8/LF, erforderliche Frontmatter-Felder, eindeutige Feldnamen, Dateiname/ID-Parität, verbietet `reviewStatus: approved` und meldet fehlende EN-Spiegelungen. Vorhandenes DE-Dossier `seeds_genetics.md` bleibt unverändert und `needsReview`.
- Code-SHA: `731f44561af99337048f93db332827b4c0d0d042`; DEV · Build Pipeline #577 (Run-ID `52950399050`) SUCCESS.

## `CONTENT-19` · `P1` · `READY_FOR_QM` — Exam-Pool-Schema- & Quellen-Audit
- **Ziel-Dateien (neu anlegen):** `tool/content/audit_exam_pools.py`, `tool/content/test_audit_exam_pools.py`
- Read-only Python-Audit + Unit-Tests passend zu `lib/data/content/exam_pool_loader.dart`: prüft Pflichtfelder, eindeutige Fragen-IDs und Antwortoptionen, ≥ 3 unabhängige Quellen-Hosts und Default `needsReview`. Die Runtime-JSON-Struktur enthält keine separaten Antwort-IDs; daher werden Antworttexte auf Eindeutigkeit geprüft.
- Code-SHA: `df35048b0fa50ae83ae7527dfcd58a10fcc6020f`; DEV · Build Pipeline #580 (Run-ID `52952401779`) SUCCESS.

## `CONTENT-20` · `P2` · `IN_PROGRESS` — `CourseContentLoader`-Randfall-Tests
- **Ziel-Dateien:** `test/data/content/course_content_loader_edge_cases_test.dart`
- Ergänzt fünf gezielte Tests für fehlendes Frontmatter, ungültige Struktur, fehlende Asset-Pfade, DE/EN-Fallback und Normalisierung nicht unterstützter Sprachen; Runtime-Loader unverändert.
- Code-SHA: `57e64ae959b4c011c7e526378c0d6c28289de2cb` (Formatkorrektur nach DEV #585; neuer DEV-Lauf #586 queued, Run-ID `52958560938`).

## `AUDIO-10` · `P2` · `IN_PROGRESS` — Audio-Matrix-Validator
- **Ziel-Dateien (neu angelegt):** `tool/audio/validate_audio_matrix.py`, `tool/audio/test_validate_audio_matrix.py`
- Read-only Python-Validator + Unit-Tests für `docs/assets/AUDIO_NEEDS_MATRIX.md`: prüft eindeutige Cue-IDs, gültige Prioritäten (`P0-MVP`/`P1-Polish`/`P2-Nice`), OGG-Dateinamen ohne Leerzeichen und sechs konsistente Tabellenspalten.
- Code-SHA (letzter Commit): `20d67b5de031d714d2df2058f1c8d1cd8256c02b` (Validator: `9e0ede11acdda7091804c936e0293bf6f3e2b22a`; Tests: `301a758471553c185033c05921b671b646458864`; abschließende Testdatei-Korrektur: `20d67b5de031d714d2df2058f1c8d1cd8256c02b`).

## `AUDIO-11` · `P2` · `IN_PROGRESS` — Audio-Manifest-zu-Dispatcher-Bridge
- **Ziel-Dateien (neu anlegen):** `lib/core/audio/audio_cue_manifest_bridge.dart`, `test/core/audio/audio_cue_manifest_bridge_test.dart`
- Extrahiert aus dem generierten `audio_manifest.json` ausschließlich Einträge mit exakt `status: approved` als unveränderliche Allowlist; fehlende/fehlerhafte Einträge und `pending_approval` bleiben ausgeschlossen. Unit-Tests ohne Audio-Hardware.
- Code-SHAs: Bridge `4fc842507503051ab3d77ad2b6ca027604e3b7cf`; Tests `fbd045bc20b432c271b5d8dcafd43974061d9867`.

## `AUDIO-05B` · `P1` · `BLOCKED` *(wartet auf Nutzer-Hörfreigabe der OGG-Cues)* — Freigegebene OGG-Cues anbinden
- Sobald Cues vom Nutzer freigegeben sind, über `OggAudioService` (`AUDIO-05A`, erledigt), `audio_manifest.json` (`AUDIO-06`, erledigt) und `AudioCueDispatcher` (`AUDIO-09`) einbinden.

## `CONTENT-02` · `P0` · `BLOCKED` — T1 Basis-Textdateien (Single Source of Truth, DE + EN + Fragenpools)
- **Quellen (im Repo):** `docs/content_review/deepsearch/00_Master_Curriculum_SimParams.md`, `docs/content_review/deepsearch/01_Recherche_Track1_Erde_Indoor.md`, `docs/content_review/part_template.md`
- **BLOCKED:** Für die rechtsverbindlichen T1_E01-Aussagen fehlen verifizierbare Primärquellen (amtlicher Gesetzestext in der maßgeblichen Fassung und zitierte Gerichtsentscheidungen); die Dossiers enthalten hierzu nur Zusammenfassungen und Fundstellen.
- **Ziel-Dateien:** `docs/content_review/t1/**` (kanonische Markdown-eBook-Basis je Einheit `T1_E01–E06` inkl. DE/EN & Fragenpool, `reviewStatus: needsReview` — dient per Code als eBook und via Drive-Transfer als Vorlage für Gemini Podcast/Video).

## `CONTENT-03` · `P1` · `IN_PROGRESS` — T9 Basis-Textdateien (Ernte, Trocknung, Curing — DE + EN + Fragenpools)
- **Quellen (im Repo):** `docs/content_review/deepsearch/00_Master_Curriculum_SimParams.md`, `docs/content_review/deepsearch/09_Recherche_Track9_Ernte_Trocknung_Curing_und_Lagerung.md`, `docs/content_review/part_template.md`
- **Ziel-Dateien:** `docs/content_review/t9/**` (kanonische Markdown-eBook-Basis + Fragenpools, `reviewStatus: needsReview`).
- Erster dossierbasierter Review-Entwurf: `docs/content_review/t9/T9_E01.md`; Commit-SHA: `45190db40f3a1c90d69bbbf8562fab555a96e090`. Rechtsaussagen explizit zur fachjuristischen QM-Prüfung markiert.
- Zweiter dossierbasierter Review-Entwurf: `docs/content_review/t9/T9_E02.md`; Commit-SHA: `04fc23a72de9bbaf3986778d19c1e190701d724d`. Trichom-Reifeindikatoren und Genotyp-/Positionsvariabilität; bleibt `needsReview`.

## `CONTENT-04` · `P1` · `IN_PROGRESS` — T8 Basis-Textdateien (Genetik/Samen ohne Klone in 1.0 — DE + EN + Fragenpools)
- **Quellen (im Repo):** `docs/content_review/deepsearch/00_Master_Curriculum_SimParams.md`, `docs/content_review/deepsearch/08_Recherche_Track8_Genetiker_Samen_und_Stecklinge.md`, `docs/content_review/part_template.md`
- **Ziel-Dateien:** `docs/content_review/t8/**` (kanonische Markdown-eBook-Basis ohne Klon-Freischaltung in 1.0 + Fragenpools, `reviewStatus: needsReview`).
- Erster dossierbasierter Review-Entwurf: `docs/content_review/t8/T8_E01.md`; Code-/Inhalts-Commit-SHA: `17d7e46bf8af3dbdbcd24f5e6ea80a3a23bb68fd`. Rechtsaussagen bleiben bis zur Prüfung der Originalentscheidungen `needsReview`.

## `AUDIO-03` · `P2` · `BLOCKED` — TTS / Voice (`qwen3-tts`)
- Geparkt für Stufe 3/5 (nicht gestrichen).
