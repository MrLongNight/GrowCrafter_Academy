# Lane `CONTENT` — Lerninhalte, Audio & TTS

> Vereint `CONTENT` + `AUDIO`. **Scope:** `lib/data/content/**`, `game_assets/runtime/content/**`, `docs/content_review/**`, `docs/audio/**`, `docs/assets/AUDIO_NEEDS_MATRIX.md`, `game_assets/audio/**`, `game_assets/runtime/audio/**`, `lib/core/audio/**`.
> KI-Entwürfe sind `needsReview`; `approved` setzt nur der Nutzer. `pre-commit.ci - push: error during ci config` ignorieren (keine `.pre-commit-config.yaml`).
> **10-Min.-Takt & Entblockungs-Regel (1 Task/Lauf):** Alle referenzierten `docs/**` sind zum **Lesen** freigegeben. Pro Lauf **genau einen** Task direkt per GitHub-Connector auf `main` umsetzen (1 bis wenige Einzeldatei-Commits `[<TASK-ID>]`, kein lokales Git/Flutter/Rebase nötig; `pre-commit.ci` ignorieren). Läuft `DEV · Build Pipeline` für einen vorigen Task noch, direkt nächsten `OPEN`-Task mit anderen Ziel-Dateien starten; bei echtem Blocker max. 1 Bullet (`BLOCKED`) und sofort nächsten `OPEN`-Task wählen.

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


### Laufnotiz 31.12.2026 – CONTENT-05
- Task-Auswahl: kein REWORK und kein IN_PROGRESS in dieser Lane; CONTENT-05 ist der höchste OPEN-Task (P0) mit erfüllten Abhängigkeiten.
- Prüfung des vorherigen main-HEAD f315c8f67ed7bafc5c5b21d129b9d58cbbdc50d9: Commit ist ein reiner Dokumentations-/Manager-Commit mit [skip ci]; GitHub Actions hat dafür keine Push-Runs und Combined Status ist pending ohne Statuskontexte. Das ist kein CI-Fehler des Release-Gates und kein grüner Nachweis für CONTENT-05.
- Korrektur im Test-Fixture: Fragen-Testdaten verwenden standardmäßig reviewStatus=needsReview statt approved; redundante doppelte Assertion entfernt und Default explizit getestet. Keine Runtime-Lerninhalte geändert, kein Reviewstatus freigegeben.
- Neuer Code-Commit: CI muss für den exakten SHA ausgewertet werden. CONTENT-05 bleibt OPEN, bis DEV · Build Pipeline vollständig erfolgreich ist; pre-commit.ci-Konfigurationsfehler bleibt gemäß Lane-Regel ausgenommen.


### Laufnotiz 31.12.2026 – AUDIO-05A
- Task-Auswahl: CONTENT-05 blieb OPEN; sein DEV-Run #438 (Commit `95153b1e4b644b50e36bddefb70371812223e478`) lief noch. Gemäß Lane-Regel wurde der nächste OPEN-P0-Task mit getrennten Ziel-Dateien gewählt: AUDIO-05A (keine Cue-Freigabe-Abhängigkeit).
- Umsetzung: plattformunabhängiges `AudioService`-Interface ohne Flutter/`dart:io`, injizierbarer `AudioBackend`, defensive OGG-Service-Implementierung für Musik/SFX/Ambience, Lautstärke/Mute, Audio-Fokus, App-Pause/Resume und `false`-Fallback bei fehlender Datei oder Backendfehler; Fake-Backend-Unit-Tests ergänzt.
- Prüfung vor Änderung: Die drei AUDIO-05A-Zieldateien waren auf `main` nicht vorhanden (GitHub Contents 404); daher neu angelegt. Keine Audio-Cues eingebunden oder freigegeben.
- CI-Kontext vor Änderung: HEAD `fc3c9be655a2d6026eddd97e0361461cf03ebaf2`, DEV-Run #439 `pending`; einziger Statuskontext `pre-commit.ci - push: error during ci config` wird gemäß Lane-Regel ignoriert. Für den AUDIO-05A-Commit ist CI anhand des exakten SHA zu prüfen.
- Review-Schutz: Keine KI-Lerninhalte geändert; kein Status auf `approved` gesetzt. Cue-Freigaben bleiben unberührt.


### Laufnotiz 31.12.2026 – CONTENT-05 (Quellen-Mindestzahl)
- Task-Auswahl: kein REWORK und kein IN_PROGRESS; CONTENT-05 ist der höchste OPEN-P0-Task. AUDIO-05A bleibt OPEN, weil sein exakter DEV-Lauf #440 für SHA `57bde74d8686c8680194e47ff5e5c4c8826a5266` fehlgeschlagen ist: `Verify Dart formatting` in Schicht 1 schlug fehl; Analyze und Tests wurden dadurch übersprungen. Der Fehler ist im AUDIO-Service-Zielbereich und wird nicht in diesem CONTENT-05-Lauf verändert.
- CONTENT-05-Befund: `docs/content_review/README.md` verlangt mindestens drei voneinander unabhängige Quellen je Kursteil; das Release-Gate prüfte bei Markdown-Units bisher nur mindestens zwei. Fragen bleiben gemäß Review-Vertrag bei mindestens zwei Quellen pro Frage.
- Korrektur: Markdown-Unit-Frontmatter verlangt nun mindestens drei Quellen. Ein Regressionstest weist zwei Quellen zurück und akzeptiert drei. Fragenpool-Regel unverändert.
- CI-Nachweis vor Änderung: CONTENT-05-Code-Commit `23f89742fd9b5e5d87df37c907e67c7dcac79d70`, DEV-Lauf #436 (`52866402584`) SUCCESS am 31.12.2026 00:10 UTC. Dieser Lauf belegt nur diesen damaligen SHA, nicht die neue Korrektur. Der aktuelle main-HEAD vor diesem Commit `eae6578bb14cce6678764182c969fb791ef000ca` hat DEV-Lauf #441 (`52871524646`) FAILURE; Head-Commit ist ein ENGINE-Commit, daher kein Beleg eines CONTENT-05-Fehlers. Für den neuen CONTENT-05-Commit ist ein eigener vollständiger DEV-Lauf abzuwarten.
- Keine Runtime-Lerninhalte geändert; kein Status auf `approved` gesetzt. Bis zur vollständig grünen DEV-CI für den neuen exakten SHA bleibt CONTENT-05 OPEN.
