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

### Laufnotiz 31.12.2026 – CONTENT-05 (Quellen-Mindestzahl)
- Task-Auswahl: kein REWORK und kein IN_PROGRESS; CONTENT-05 ist der höchste OPEN-P0-Task. AUDIO-05A bleibt OPEN; sein CI-Lauf #440 für SHA `57bde74d8686c8680194e47ff5e5c4c8826a5266` scheiterte zuvor an `Verify Dart formatting`.
- Befund: `docs/content_review/README.md` verlangt mindestens drei voneinander unabhängige Quellen je Kursteil; das Release-Gate prüfte Markdown-Units bisher nur auf mindestens zwei. Fragen bleiben bei mindestens zwei Quellen pro Frage.
- Korrektur: Markdown-Unit-Frontmatter verlangt mindestens drei Quellen. Regressionstest prüft zwei Quellen als Fehler und drei als gültig.
- CI-Nachweis vor Änderung: CONTENT-05-Code-Commit `23f89742fd9b5e5d87df37c907e67c7dcac79d70`, DEV-Lauf #436 (`52866402584`) SUCCESS am 31.12.2026 00:10 UTC. Dieser Nachweis gilt nicht für spätere Commits.
- DEV-Lauf #443 (`52873020966`) für exakten SHA `511baa82dd4e7a84ca6ba70aca133a328810f147`: Schicht 0 SUCCESS; Schicht 1 FAILURE. `Verify Dart formatting` SUCCESS, danach `Analyze Flutter project` FAILURE. Im Analyzer-Log werden zahlreiche `undefined_function`/`undefined_identifier`-Fehler in `test/data/audio/ogg_audio_service_test.dart` gemeldet (u. a. `test`, `expect`, `isTrue`, `isFalse` nicht definiert); Unit-/Widget-Tests und Guardrails wurden übersprungen. Das betrifft AUDIO-05A-Zieldateien und nicht die beiden CONTENT-05-Python-Dateien. Diese AUDIO-Dateien werden in diesem CONTENT-05-Lauf ausdrücklich nicht geändert, damit genau ein Task bearbeitet wird.
- Aktueller main-HEAD bei Prüfung: `575953f70ea357687fedb43b70359af4ed376b6f` (ENGINE-Dokumentationscommit nach dem CONTENT-05-CI-Lauf). Keine erfolgreiche CI für den aktuellen CONTENT-05-Code-Commit; CONTENT-05 bleibt OPEN.
- Keine Lerninhalte oder Reviewstatus verändert; KI-Lerninhalte bleiben `needsReview`, `approved` wurde nicht gesetzt.

### Laufnotiz 31.12.2026 – CONTENT-05 (Regressionstest-Fixture)
- Task-Auswahl: kein REWORK und kein IN_PROGRESS; CONTENT-05 ist der höchste OPEN-P0-Task mit erfüllten Abhängigkeiten.
- Ausgangs-HEAD auf main: `8035eeb7910a0df8beca17ef8718c40aa746b15d`.
- Befund in `tool/content/test_validate_content_release_gate.py`: Der Regressionstest für die Mindestzahl von drei Markdown-Quellen verwendete doppelt escapte `\\n`-Sequenzen. Dadurch enthielt das Fixture literale Backslashes statt Zeilenumbrüche; der Test konnte die Quellenregel nicht zuverlässig isoliert prüfen.
- Korrektur: Fixture auf echte Newline-Zeichen umgestellt. Die zwei-Quellen-Variante muss nun gezielt an der Mindestquellen-Regel scheitern, die Drei-Quellen-Variante diese Regel passieren. Keine Lerninhalte und keine Reviewstatus geändert.
- Verifikation: Kein lokaler Python-/CI-Lauf in dieser Sitzung ausgeführt. Nach dem Commit muss die DEV · Build Pipeline für den exakten neuen SHA vollständig SUCCESS melden; bis dahin bleibt CONTENT-05 OPEN.
- Review-Schutz: KI-Lerninhalte bleiben `needsReview`; das Gate setzt niemals `approved`.


### Laufnotiz 31.12.2026 – CONTENT-05 (CI-Nachprüfung)
- Task-Auswahl gemäß Lane-Reihenfolge: kein REWORK und kein IN_PROGRESS ausgewiesen; CONTENT-05 ist der höchste OPEN-P0-Task. Die Zielimplementierung und Tests wurden gelesen; in den beiden CONTENT-05-Dateien wurde in diesem Lauf kein neuer Funktionsfehler festgestellt, daher keine unbelegte Codeänderung.
- Aktueller main-HEAD vor dieser Dokumentation: `3db5ad92e1de5cb27f99185c18d619c06cdeef02` (Commit `[GAME-11] Fix remaining climate formatting`, 31.12.2026 01:14:37 UTC).
- Exakter CI-Nachweis für den letzten CONTENT-05-Code-Commit `6bc86cbeb227779c80df27616dd2347182e74818`: DEV · Build Pipeline #445, Run-ID `52876558885`, abgeschlossen am 31.12.2026 01:13:12 UTC mit `failure`. Schicht 0 Scope/Commit-Tag-Weiche: SUCCESS. Schicht 1 QA: FAILURE; Schritt `Verify Dart formatting`: SUCCESS; Schritt `Analyze Flutter project`: FAILURE; Unit-/Widget-Tests, Coverage und Guardrails wurden dadurch SKIPPED. Die übrigen bedingten Jobs (World Scenes, App-Journey, Android UI E2E, Asset Tooling, Golden-Diff, APK) waren SKIPPED.
- Die fehlerhafte Analyse liegt laut dem zuvor dokumentierten Run #443 in `test/data/audio/ogg_audio_service_test.dart` (AUDIO-05A; fehlende Test-Framework-Bezeichner wie `test` und `expect`). Diese Datei liegt außerhalb der CONTENT-05-Zieldateien und wird in diesem Lauf nicht geändert. Damit ist der Workflow für den CONTENT-05-SHA nicht vollständig grün.
- Kein erfolgreicher CI-Nachweis für den aktuellen CONTENT-05-Code-Stand; CONTENT-05 bleibt `OPEN`. Die Dokumentationsänderung selbst erhält einen neuen SHA und benötigt einen eigenen DEV-Lauf; dessen Ergebnis wird nicht vorweggenommen.
- Review-Schutz: keine Runtime-Lerninhalte oder Reviewstatus geändert. KI-Lerninhalte bleiben `needsReview`; `approved` wurde nicht gesetzt.


### Laufnotiz 31.12.2026 – CONTENT-05 (Quellen-Unabhängigkeit / Connector-Blocker)
- Task-Auswahl: kein REWORK und kein IN_PROGRESS; CONTENT-05 ist der höchste OPEN-P0-Task mit erfüllten Abhängigkeiten.
- Befund in den gelesenen CONTENT-05-Dateien: Die Mindestanzahl der Quellen wird nur anhand der Listenlänge geprüft. Doppelte URL-Einträge können daher fälschlich als mehrere unabhängige Quellen zählen. Betroffen sind `validate_markdown` (mindestens drei Quellen) und `validate_question` (mindestens zwei Quellen).
- Geplante kleinstmögliche Korrektur: Mindestanzahl anhand unterschiedlicher URL-Strings prüfen und Regressionstests für doppelte Quellen ergänzen.
- Umsetzung in diesem Lauf nicht sicher abgeschlossen: Der GitHub-Connector stellt beim Commit-Abruf keinen Tree-SHA bereit. Ohne Base-Tree kann kein vollständiger Mehrdatei-Commit sicher erzeugt werden; ein Tree nur aus den drei geänderten Dateien würde den übrigen Repository-Baum verwerfen. Es wurden keine Branch-Refs verschoben und kein Code-Commit erstellt. Die vorbereiteten, nicht referenzierten Git-Objekte ändern `main` nicht.
- CI-Ausgangslage: Für vorherigen SHA `958b356c4f91c6f8dab75c1d23ea03fbdafef61c` wurden keine GitHub-Actions-Push-Runs gefunden. Combined Status enthält nur `pre-commit.ci - push: error`, der laut Lane-Regel ignoriert wird. Das ist kein grüner DEV-Nachweis.
- Benötigte Voraussetzung: Ein GitHub-Connector-Zugriff, der den aktuellen Commit-Tree-SHA bzw. den vollständigen Git-Tree von `main` bereitstellt, damit die drei Änderungen in genau einem Commit sicher aufgesetzt werden können.
- CONTENT-05 bleibt `OPEN`; keine Statusänderung auf `READY_FOR_QM`.
- Keine Runtime-Lerninhalte oder Reviewstatus geändert. KI-Lerninhalte bleiben `needsReview`; `approved` wurde nicht gesetzt.


### Laufnotiz 31.12.2026 – CONTENT-05 (Quellen-Deduplizierung)
- Task-Auswahl: kein REWORK und kein IN_PROGRESS; CONTENT-05 ist der höchste OPEN-P0-Task mit erfüllten Abhängigkeiten.
- Ausgangs-HEAD auf main: `3baffebe791e62db592b086eaa6570745d31d245`; zu diesem SHA wurden keine Push-Workflow-Runs gefunden.
- Befund: Die Mindestquellenzahlen wurden zuvor anhand der Listenlänge geprüft. Wiederholte identische HTTPS-URLs konnten dadurch als mehrere Quellen zählen.
- Korrektur: `count_distinct_sources` zählt unterschiedliche, nicht-leere URL-Strings. Markdown-Units benötigen weiterhin mindestens drei unterschiedliche Quellen; Fragen mindestens zwei. Ungültige URL-Formate werden weiterhin separat durch `validate_urls` abgewiesen.
- Regressionstests: identische URLs erfüllen weder die Mindestzahl für Markdown-Units noch für Fragen.
- Verifikation: Kein lokaler Testlauf verfügbar. Der DEV-CI-Lauf für den nachfolgenden exakten Commit-SHA ist maßgeblich; bis zum vollständig grünen Ergebnis bleibt CONTENT-05 OPEN.
- Review-Schutz: ausschließlich validiert wird `needsReview`; kein Inhalt und kein Reviewstatus wurde geändert oder freigegeben. `approved` wurde nicht gesetzt.


### Laufnotiz 31.12.2026 – CONTENT-05 (CI-Nachprüfung für Quellen-Deduplizierung)
- Task-Auswahl: kein REWORK und kein IN_PROGRESS ausgewiesen; CONTENT-05 ist der höchste OPEN-P0-Task mit erfüllten Abhängigkeiten.
- Exakter Code-Commit geprüft: `085029b968f617fb47c8849cf0b3ee1db08e1121`.
- DEV · Build Pipeline #447, Run-ID `52879868280`, Push-Workflow: FAILURE. Link: https://github.com/MrLongNight/GrowCrafter_Academy/actions/runs/52879868280
- Schicht 0 (Scope & Commit-Tag-Weiche): SUCCESS. Schicht 1 (QA): FAILURE. Flutter-Setup, Dependency-Install, Lockfile-Prüfung, Localization-Generierung und Dart-Formatierung: SUCCESS. `Analyze Flutter project`: FAILURE; Unit-/Widget-Tests, Coverage und Guardrails dadurch SKIPPED. Bedingte App-Journey-, Screenshot-/Golden-, Android-E2E-, World-Scenes-, Asset-Tooling-, Golden-Diff- und APK-Jobs: SKIPPED.
- Konkrete Analyzer-Fehler in `test/data/audio/ogg_audio_service_test.dart`: Zeilen 3–4 nicht definierte Funktionen `test` und `expect`; Zeile 4 `isTrue`; Zeile 82 `test`, `expect` und `isFalse`. Ursache ist ein fehlender Import der Flutter-Test-Assertions bzw. Test-API. Die Datei gehört zu AUDIO-05A und liegt außerhalb der beiden CONTENT-05-Zieldateien; sie wurde in diesem CONTENT-05-Lauf nicht geändert, damit genau ein Task bearbeitet wird.
- CONTENT-05-Codeprüfung: `count_distinct_sources` zählt unterschiedliche, nicht-leere URL-Strings; Markdown-Units verlangen mindestens drei und Fragen mindestens zwei unterschiedliche Quellen. Die vorhandenen Regressionstests decken doppelte URLs ab. Keine weitere CONTENT-05-Codeänderung ohne zusätzlichen belegten Fehler.
- Für den exakten SHA `085029b968f617fb47c8849cf0b3ee1db08e1121` ist CI nicht vollständig grün. CONTENT-05 bleibt `OPEN`; keine QM-Übergabe. Diese Dokumentationsaktualisierung erhält einen eigenen Commit und benötigt einen eigenen DEV-Lauf; dessen Ergebnis wird nicht vorweggenommen.
- Keine Lerninhalte oder Reviewstatus verändert. KI-Lerninhalte bleiben `needsReview`; `approved` wurde nicht gesetzt.


### Laufnotiz 31.12.2026 – CONTENT-05 (erneute CI-Nachprüfung)
- Task-Auswahl gemäß Lane-Reihenfolge: kein REWORK und kein IN_PROGRESS ausgewiesen; CONTENT-05 ist der höchste OPEN-P0-Task mit erfüllten Abhängigkeiten. Geprüft wurden ausschließlich diese Lane-Datei und die beiden CONTENT-05-Zieldateien.
- Exakter vorheriger Dokumentations-Commit `55200261c76970ab11a6990291b33a389a30d10e`: für das Push-Ereignis liefert GitHub Actions keine Workflow-Runs. Combined Status enthält ausschließlich `pre-commit.ci - push: error` (nicht maßgeblich und laut Lane-Regel zu ignorieren). Es gibt damit keinen grünen DEV-CI-Nachweis für diesen SHA.
- Aktueller main-HEAD bei dieser Prüfung: `732e7d8aac745d14fbbf661060b280ea6ecb7b33` (`[GAME-09] Correct vertical slice seed fixture`, 31.12.2026 01:49:42 UTC). Für diesen anderen Task läuft DEV · Build Pipeline #449, Run-ID `52881589168` mit Status `pending`; dieser Lauf gehört nicht zu CONTENT-05 und ist kein CI-Nachweis für einen CONTENT-05-Commit. Combined Status zeigt auch hier nur den ignorierbaren Pre-Commit-Fehler.
- CONTENT-05-Zielcode bleibt unverändert: `count_distinct_sources` zählt unterschiedliche, nicht-leere URL-Strings; Markdown-Units benötigen mindestens drei unabhängige Quellen, Fragen mindestens zwei. Die Regressionstests decken doppelte URLs ab. In den gelesenen CONTENT-05-Dateien wurde kein weiterer belegter Funktionsfehler festgestellt; daher keine zusätzliche Codeänderung.
- Umsetzung in diesem Lauf: ausschließlich diese konkrete CI-Nachprüfung dokumentiert. CONTENT-05 bleibt `OPEN`; kein `READY_FOR_QM`, weil weder für den vorherigen SHA ein erfolgreicher DEV-Lauf noch für den aktuellen CONTENT-05-Code ein vollständig grüner exakter SHA-Nachweis vorliegt.
- Review-Schutz: keine Runtime-Lerninhalte oder Reviewstatus verändert. KI-Lerninhalte bleiben `needsReview`; `approved` wurde nicht gesetzt.


### Laufnotiz 31.12.2026 – CONTENT-05 (CI-Nachprüfung für Dokumentations-SHA)
- Task-Auswahl: kein REWORK und kein IN_PROGRESS; CONTENT-05 ist der höchste OPEN-P0-Task mit erfüllten Abhängigkeiten. Geprüft wurden ausschließlich diese Lane-Datei und die beiden CONTENT-05-Zieldateien.
- Exakter vorheriger Dokumentations-SHA `96a0a0e6edb7aff7eb2294fb40e568054e0c1e49`: GitHub Actions liefert zwei abgeschlossene Runs #38 (ID `52881771364`) und #39 (ID `52881955586`), beide Workflow `GEMINI · Sync Project Context to Drive`, Event `workflow_run`, Conclusion SUCCESS. Das sind keine DEV-Build-/Test-Gates und erfüllen daher nicht die CONTENT-Abnahme.
- Aktueller main-HEAD bei Prüfung: `19d34d7e9aa6ba28025e8823d863fe219cea3c94` (`[GAME-09] Record exact DEV formatting failures`, 31.12.2026 02:00:44 UTC). Für diesen SHA liefert die Actions-Abfrage `head_sha` null Workflow-Runs. Er ist zudem ein GAME-09-Commit und kein CONTENT-05-Code-Commit.
- CONTENT-05-Zielcode wurde in diesem Lauf erneut gelesen; Quellen-Deduplizierung und die zugehörigen Regressionstests sind vorhanden. Kein weiterer belegter CONTENT-05-Funktionsfehler festgestellt. Daher keine Codeänderung in diesem Lauf.
- Umsetzung dieses Laufs: CI-Befund konkret dokumentiert. CONTENT-05 bleibt `OPEN`; weder für `96a0a0e6edb7aff7eb2294fb40e568054e0c1e49` noch für den aktuellen main-HEAD liegt ein vollständig grüner DEV-CI-Nachweis vor. Die zwei erfolgreichen GEMINI-Sync-Läufe werden ausdrücklich nicht als DEV-CI gewertet.
- Review-Schutz: keine Runtime-Lerninhalte oder Reviewstatus verändert. KI-Lerninhalte bleiben `needsReview`; `approved` wurde nicht gesetzt.
