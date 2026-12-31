# Lane `CONTENT` — Lerninhalte, Audio & TTS

> Vereint `CONTENT` + `AUDIO`. **Scope:** `lib/data/content/**`, `game_assets/runtime/content/**`, `docs/content_review/**`, `docs/audio/**`, `docs/assets/AUDIO_NEEDS_MATRIX.md`, `game_assets/audio/**`, `game_assets/runtime/audio/**`, `lib/core/audio/**`.
> KI-Entwürfe sind `needsReview`; `approved` setzt nur der Nutzer. `pre-commit.ci - push: error during ci config` ignorieren (keine `.pre-commit-config.yaml`).
> **10-Min.-Takt & Entblockungs-Regel (1 Task/Lauf):** Alle referenzierten `docs/**` sind zum **Lesen** freigegeben. Pro Lauf **genau einen** Task direkt per GitHub-Connector auf `main` umsetzen (1 bis wenige Einzeldatei-Commits `[<TASK-ID>]`, kein lokales Git/Flutter/Rebase nötig; `pre-commit.ci` ignorieren). Läuft `DEV · Build Pipeline` für einen vorigen Task noch, direkt nächsten `OPEN`-Task mit anderen Ziel-Dateien starten; bei echtem Blocker max. 1 Bullet (`BLOCKED`) und sofort nächsten `OPEN`-Task wählen.

## `CONTENT-06` · `P0` · `IN_PROGRESS` — 2 SVG-Infografiken für `T1`-Einsteiger-Übersicht
- **Ziel-Dateien (neu anlegen, Einzeldatei-Commits erlaubt — 1 Commit je SVG):** `docs/content_review/svg/t1_learning_path.svg`, `docs/content_review/svg/t1_three_tier_unlock.svg`
- **Aktueller Code-SHA:** `12d346a6b776e53f5d30004b9cbd81bafaa8173a` (letzter SVG-Commit auf `main`; DEV-Nachweis steht aus).
- Beide fehlenden Übersichts-Infografiken sauber als **SVG** mit exakten deutschen Labels anlegen: (1) Lernpfad `T1_E01–E06` inkl. `T1_E04` (`seedshop_starter_bridge`), (2) 3-Stufen-/Freischalt-Ablauf mit XP-Werten direkt aus `game_assets/runtime/data/skill_tree.json` (**`+60 XP`** / **`+250 XP`**). Keine eigenen Kurstexte erfinden; wartet **nicht** auf Dossier `01_`.

## `CONTENT-07` · `P0` · `IN_PROGRESS` — Single-Source-of-Truth Kurs-Exporter (eBook / Weedify / WeedTube)
- **Ziel-Dateien (neu anlegen):** `tool/content/export_course_formats.py`, `tool/content/test_export_course_formats.py`
- Deterministischer Python-Konverter + Unit-Tests: liest eine kanonische Kurs-Markdown-Datei nach `docs/content_review/part_template.md` und erzeugt strukturierte JSON-Ableitungen für **eBook** (Abschnitte/Metadaten), **Podcast „Weedify“** (Sprecherskript + Kapitelmarker) und **Video „WeedTube“** (Storyboard-Szenen). Ändert niemals `reviewStatus`.

## `CONTENT-08` · `P1` · `IN_PROGRESS` — Runtime-Fragenpool-Loader & deterministischer Fragen-Zieher
- **Ziel-Dateien (neu anlegen):** `lib/data/content/exam_pool_loader.dart`, `test/data/content/exam_pool_loader_test.dart`
- Lädt `<partId>_pool.json` und `<courseId>_exam_pool.json` über `AssetBundle`, parst via `ExamPool.fromJson`, zieht deterministisch mit `SeededRng` 5 Fragen (Tier 1/2) bzw. 6 Fragen (Tier 3) ohne Duplikate (Test nutzt `package:flutter_test/flutter_test.dart`) und liefert bei fehlendem/unvollständigem Pool ein sauberes Fehler-Ergebnis.
- **Aktueller Code-SHA:** `6c813b1e097c5b0fd779cb9642cc6595f3b44f58` (Regressionstest: doppelte Fragen-IDs werden als `invalidPool` ohne Teilergebnis zurückgewiesen; DEV-Nachweis ausstehend).

## `CONTENT-09` · `P1` · `READY_FOR_QM` — ARB- & l10n-Konsistenzprüfer (DE ↔ EN + Compliance)
- **Ziel-Dateien (neu anlegen):** `tool/content/check_l10n_parity.py`, `tool/content/test_check_l10n_parity.py`
- Prüft `lib/l10n/app_de.arb` gegen `lib/l10n/app_en.arb` auf Key-Parität, identische ICU-Platzhalter, nicht-leere Texte und verbotene Händler-/Verkaufsbegriffe (`docs/legal/COMPLIANCE.md` §5).
- **QM-Nachweis:** Code-SHA `710a6b4e9aa531a3a15d09240c4cb77d2bad1b57`; DEV · Build Pipeline #489, Run-ID `52902889041` — `success`.
- ARB-Keys werden ebenso wie Übersetzungswerte gegen COMPLIANCE.md §5 geprüft; Regressionstest ergänzt.

## `AUDIO-06` · `P1` · `IN_PROGRESS` — Audio-Manifest-Builder & OGG-Budget-Validator
- **Ziel-Dateien (neu anlegen):** `tool/audio/build_audio_manifest.py`, `tool/audio/test_build_audio_manifest.py`
- Prüft `docs/assets/AUDIO_NEEDS_MATRIX.md` gegen `game_assets/runtime/audio/` (Cue-IDs, OGG-Format, Dateigrößen-Budget) und generiert ein deterministisches Manifest (`pending_approval` für nicht freigegebene Cues; setzt niemals Freigaben).
- **Aktueller Code-SHA:** `fb8b4ee218868eaf8a28be5039b197fe25d80430` (CI-Fix für den fehlenden `coverage: declaration-only`-Marker in `lib/core/config/feature_flags.dart`; DEV-Lauf #486 / `52899888131` war für den vorherigen SHA fehlgeschlagen).

## `CONTENT-10` · `P1` · `READY_FOR_QM` — Content-Loader-Tests & Markdown-Parser-Hardening
- **Ziel-Dateien:** `lib/data/content/course_content_loader.dart`, `test/data/content/course_content_loader_test.dart`
- Unit-Tests (`package:flutter_test/flutter_test.dart`) für DE/EN-Auflösung, Frontmatter-Parsing (`id`, `title`, `reviewStatus`, ≥ 3 unabhängige `sources`), Ablehnung unvollständiger Units und sauberes Fehler-Result bei fehlender Datei.

## `AUDIO-07` · `P1` · `READY_FOR_QM` — Szenen-Audio-Cue-Router (Szene/Event → Cue-ID)
- **QM-Nachweis:** Code-SHA `def818bd1f70d57464b4428ac491653fb6d5e1e7`; DEV · Build Pipeline #500, Run-ID `52911049229` — `success`.
- **Ziel-Dateien (neu anlegen):** `lib/core/audio/scene_audio_router.dart`, `test/core/audio/scene_audio_router_test.dart`
- Reines Dart-Mapping von `SceneId` und Spiel-Aktionen (`plant`, `water`, `harvest`, `purchase`, `examPass`, `alert`) auf die P0-Cue-IDs aus `docs/assets/AUDIO_NEEDS_MATRIX.md` + Unit-Test (`package:flutter_test/flutter_test.dart`). Nicht belegte Scene/Action-Kombinationen liefern `null`; keine semantisch unpassenden Ersatz-Cues.

## `AUDIO-05B` · `P1` · `BLOCKED` *(wartet auf Nutzer-Hörfreigabe der OGG-Cues)* — Freigegebene OGG-Cues anbinden
- Sobald Cues vom Nutzer freigegeben sind, über `OggAudioService` (`AUDIO-05A`, erledigt) und `audio_manifest.json` (`AUDIO-06`) einbinden.

## `CONTENT-02` · `P0` · `BLOCKED` — T1 komplett (DE + EN + Fragenpools)
- Wartet auf das **Einzel-Dossier `01_` (T1)** vom Nutzer (`00_Master_Curriculum_SimParams.pdf` und `T2–T5` liegen vor). Keine eigenen Kurstexte/Fragen vorab schreiben!

## `CONTENT-03` · `P1` · `BLOCKED` — T9 (Ernte, Trocknung, Curing)
- Wartet auf das **Einzel-Dossier `09_` (T9)** vom Nutzer — keine Fragen vorab erstellen.

## `CONTENT-04` · `P1` · `BLOCKED` — T8 (Genetik/Samen, ohne Klone in 1.0)
- Wartet auf das **Einzel-Dossier `08_` (T8)** vom Nutzer (`seeds_genetics.md` bereits vorhanden).

## `AUDIO-03` · `P2` · `BLOCKED` — TTS / Voice (`qwen3-tts`)
- Geparkt für Stufe 3/5 (nicht gestrichen).


## Laufnotiz 31.12.2026 — CONTENT-06
- Task-Auswahl: kein REWORK- und kein IN_PROGRESS-Task; CONTENT-06 ist der höchste OPEN-Task mit erfüllten Abhängigkeiten (P0).
- Aktueller main-HEAD vor Umsetzung: `50015cdd6470a5773274fb01276b317f697f3b04`; zugehöriger Base-Tree: `572c9eafc95ed4ea287249d0dc2d524ff0e3b205`. Der zuvor dokumentierte Blocker ist damit behoben: Git-Ref und Git-Commit-Tree wurden über die Git-Data-API gelesen; der bestehende Tree kann sicher als Basis verwendet werden.
- `game_assets/runtime/data/skill_tree.json` frisch auf main geprüft. T1_S1 enthält T1_E01–T1_E06; T1_E04 schaltet `seedshop_starter_bridge` frei; Tier-1-Quiz = 5 Fragen, 80 % Bestehensgrenze, 60 XP; T1_S1-Abschlussprüfung = 10 Fragen, 80 % Bestehensgrenze, 250 XP; T1_S2 benötigt T1_S1.
- Beide Ziel-SVGs waren auf main nicht vorhanden (HTTP 404). In diesem Commit werden beide Infografiken neu angelegt. Es werden ausschließlich IDs, Titel, Voraussetzungen und XP-/Prüfungswerte aus dem Skill-Tree verwendet; keine Lerninhalte oder Reviewstatus werden geändert.
- CI für den neuen Commit-SHA wird nach dem Push exakt über GitHub Actions (event=push) und Combined Status geprüft. Der Lane-Status bleibt bis zum vollständig grünen DEV-Gate `IN_PROGRESS`; `READY_FOR_QM` wird nicht vorweggenommen.
- KI-Lerninhalte bleiben `needsReview`; kein `approved` gesetzt.

## Laufnotiz 31.12.2026 — CONTENT-06 CI-Nachprüfung
- Task-Auswahl: CONTENT-06 ist bereits `IN_PROGRESS` und hat Vorrang vor OPEN-Tasks. Die beiden Ziel-SVGs sowie `game_assets/runtime/data/skill_tree.json` wurden auf main geprüft; beide SVGs sind vorhanden. Keine inhaltliche Nachbesserung der SVGs wurde in diesem Lauf vorgenommen.
- Exakter Implementierungs-Commit: `caea8c0a51d578df2c63585b27c883186d5b623f` (main HEAD zum Prüfzeitpunkt).
- GitHub Actions Push-Abfrage für diesen SHA am 31.12.2026 ergab `workflow_runs=[]`; es existiert somit kein DEV-Build-Lauf für diesen Commit.
- Combined Status für denselben SHA enthält ausschließlich `pre-commit.ci - push` mit `error` / Beschreibung `error during ci config` (Status erstellt 2026-12-31T02:34:17Z). Dieser Check ist gemäß Lane-Kopfnotiz ausdrücklich zu ignorieren, da keine `.pre-commit-config.yaml` vorhanden ist. Ein grüner DEV-CI-Nachweis liegt nicht vor.
- Konsequenz: CONTENT-06 bleibt `IN_PROGRESS`; `READY_FOR_QM` wird nicht gesetzt. Fehlender Nachweis ist ein ausstehender DEV-Workflow-Lauf, nicht ein Fehler der beiden SVG-Dateien. Keine Änderung an Lerninhalten oder Reviewstatus; KI-Lerninhalte bleiben `needsReview`, kein `approved` gesetzt.


## Laufnotiz 31.12.2026 03:49 CET — CONTENT-06 erneute CI-Prüfung
- Task-Auswahl: CONTENT-06 bleibt der einzige `IN_PROGRESS`-Task und hat daher Vorrang; gemäß Nutzerregel wird genau dieser Task bearbeitet. Ziel-SVGs und Skill-Tree wurden in diesem Lauf erneut frisch gelesen.
- Für den Implementierungs-SHA `caea8c0a51d578df2c63585b27c883186d5b623f` ergab die GitHub-Actions-Abfrage mit `event=push` erneut `workflow_runs=[]`.
- Combined Status desselben SHA: ausschließlich `pre-commit.ci - push` = `error`, Ziel `https://results.pre-commit.ci/run/github/1486432070/1798684439.W-Tsei-UTSOhuwgZMBofOw`. Dieser Check ist gemäß Lane-Kopfnotiz zu ignorieren (`error during ci config`, keine `.pre-commit-config.yaml`).
- Die zwei SVG-Dateien sind auf main vorhanden; die Skill-Tree-Werte stimmen weiterhin mit den Labels überein (T1_E01–T1_E06, E04-Freischaltung `seedshop_starter_bridge`, +60 XP Tier-1-Quiz, +250 XP T1_S1-Abschlussprüfung). Keine Änderung an SVGs oder Lerninhalten erforderlich.
- Konsequenz: Kein maßgeblicher DEV-Workflow-Lauf und kein vollständig grüner CI-Nachweis für den Implementierungs-SHA. CONTENT-06 bleibt `IN_PROGRESS`; `READY_FOR_QM` wird nicht gesetzt. KI-Lerninhalte bleiben `needsReview`; kein `approved` gesetzt.


## Laufnotiz 31.12.2026 04:02 CET — CONTENT-06 CI-Nachprüfung
- Task-Auswahl: CONTENT-06 ist laut aktuellem Lane-Stand der einzige `IN_PROGRESS`-Task; kein REWORK-Eintrag vorhanden. Daher bleibt CONTENT-06 ausgewählt. Die beiden SVG-Zieldateien und `game_assets/runtime/data/skill_tree.json` wurden auf main erneut gelesen; beide SVGs sind vorhanden und die dargestellten T1-IDs, Freischaltung sowie XP-Werte stimmen mit den Skill-Tree-Daten überein. Keine inhaltliche Code-/SVG-Änderung erforderlich.
- GitHub Actions Push-Abfragen (`event=push`) wurden frisch für die relevanten CONTENT-06-Dokumentations-/Implementierungs-SHAs durchgeführt: `caea8c0a51d578df2c63585b27c883186d5b623f`, `c6a89e3e86471f851045bcc293c38779da704d48` und `d8dabf601fec16bddd6bf79d64b9a56c34cba319`. Für alle drei SHAs ist `workflow_runs=[]`; es gibt keinen DEV-Build-Lauf.
- Combined Status für alle drei SHAs enthält ausschließlich `pre-commit.ci - push` mit `error`. Die Ziel-URLs lauten: caea8c0: https://results.pre-commit.ci/run/github/1486432070/1798684439.W-Tsei-UTSOhuwgZMBofOw ; c6a89e3: https://results.pre-commit.ci/run/github/1486432070/1798684839.RS8iPg7TRkiM9o_c03hoHA ; d8dabf6: https://results.pre-commit.ci/run/github/1486432070/1798685414.lNBvfUhdQamHRQ2aeNqB6g . Gemäß Lane-Kopfnotiz ist dieser Check wegen fehlender `.pre-commit-config.yaml` ausdrücklich zu ignorieren.
- Aktueller main-HEAD zum Prüfzeitpunkt: `95e3c4bd6272c12dded0ffb3fc6bcbaca38f2f9a` (Commit `[GAME-03] Document missing session notifier and event entry points`, 31.12.2026 02:59:02Z). Auch für diesen SHA ergab die Push-Abfrage `workflow_runs=[]`; Combined Status enthält nur den ignorierbaren `pre-commit.ci - push`-Fehler unter https://results.pre-commit.ci/run/github/1486432070/1798685944.1-jKJpEOTfOqCksswuAU5Q . Damit liegt für keinen der geprüften SHAs ein DEV-CI-Erfolg vor.
- Konsequenz: CONTENT-06 bleibt `IN_PROGRESS`; `READY_FOR_QM` wird nicht gesetzt. Fehlender Nachweis ist ein nicht gestarteter DEV-Push-Workflow, kein belegter SVG-/Skill-Tree-Fehler. KI-Lerninhalte bleiben `needsReview`; kein `approved` gesetzt.


## Laufnotiz 31.12.2026 04:16 CET — CONTENT-07 gestartet
- Task-Auswahl: CONTENT-06 war IN_PROGRESS; DEV · Build Pipeline Run #463 (Run-ID 52892587483, SHA 7f149ad4a7fd6f244bd85384bdf6399257a47e6e) lief bei der Prüfung noch. Daher wurde gemäß Lane-Regel der höchste OPEN-Task mit anderen Ziel-Dateien gewählt: CONTENT-07.
- Referenz gelesen: docs/content_review/part_template.md. Der Exporter nimmt eine vom Nutzer/Repository bereitgestellte kanonische Markdown-Datei entgegen; es wurden keine Kursinhalte erfunden.
- Implementierung: tool/content/export_course_formats.py erzeugt deterministische JSON-Ausgaben für eBook, Weedify und WeedTube. reviewStatus wird unverändert durchgereicht und standardmäßig nur bei fehlendem Frontmatter als needsReview abgebildet; es wird niemals approved gesetzt.
- Tests: tool/content/test_export_course_formats.py deckt deterministische Ausgabe, drei Zielformate, Kapitel/Szenen, Reviewstatus und ungültige Eingaben ab.
- Code-Commits auf main: eb147d1b85cc13e9937088f551950d64ca46c797 (Exporter), db3babbf69dc0e39a105b00adbf8eb030c843251 (Tests), c6009c140658109da58e9320cf300e96ec594682 (Heading-only Sections-Korrektur). Task CONTENT-07 bleibt IN_PROGRESS; Code-SHA: c6009c140658109da58e9320cf300e96ec594682.
- Kein lokaler Testlauf ausgeführt; DEV-CI wird für die gepushten SHAs über GitHub Actions geprüft. Keine Freigabe und keine KI-Lerninhalte geändert.


## Laufnotiz 31.12.2026 04:23 CET — CONTENT-07 DEV-CI-Prüfung
- CONTENT-07 bleibt `IN_PROGRESS`, Code-SHA `c6009c140658109da58e9320cf300e96ec594682`. DEV · Build Pipeline #468 (Run-ID `52892709500`) ist `FAILURE`: Job „Schicht 1 · QA …“ fehlgeschlagen; Formatierung, Analyse und Unit/Widget-Coverage erfolgreich, danach UI/Game/App-Tests fehlgeschlagen. Drei Fehler liegen außerhalb der CONTENT-07-Zieldateien: `test/ui/game/city_map_screen_test.dart: an assets-missing override disables an otherwise playable scene`; `test/app/my_app_navigation_test.dart: world HUD opens backpack inventory and GrowLink directly` (fehlender Key `city-map-artwork`, Zeile 214); `test/app/my_app_navigation_test.dart: wires default warehouse job and UTC offset from MyApp to GrowRoomScreen` (erwarteter Sperrtext fehlt, Zeile 383). Die Fehler betreffen City-Map-/Navigation-Verhalten, nicht den Exporter oder dessen Unit-Tests; deshalb keine Änderung an fremden Task-Zieldateien in diesem CONTENT-Lauf. Der Exporter, seine vier Unit-Tests und `docs/content_review/part_template.md` wurden geprüft; keine belegte CONTENT-07-Codekorrektur erforderlich. 
- DEV-Lauf: https://github.com/MrLongNight/GrowCrafter_Academy/actions/runs/52892709500 . `pre-commit.ci` bleibt gemäß Lane-Kopfnotiz ignoriert. CONTENT-07 bleibt `IN_PROGRESS`; kein `READY_FOR_QM` ohne grünen DEV-Gate-Nachweis. KI-Lerninhalte bleiben `needsReview`; kein `approved` gesetzt.


## Laufnotiz 31.12.2026 04:50 CET — CONTENT-08 gestartet
- Implementierung auf `main`: `lib/data/content/exam_pool_loader.dart` lädt Unit- und Kurs-Prüfungspools über `AssetBundle`, validiert mit `ExamPool.fromJson` und zieht reproduzierbar 5 Fragen für Tier 1/2 bzw. 6 für Tier 3 mit `SeededRng`; fehlende, ungültige oder unvollständige Pools liefern typisierte Fehler ohne Teilresultate.
- Regressionstests in `test/data/content/exam_pool_loader_test.dart` decken deterministische Auswahl, eindeutige Fragen, Tier-Größen, Kursprüfung, fehlende Assets, ungültiges JSON, unvollständige und gemischte Pools ab. Testdaten verwenden ausschließlich synthetische Fragen mit `reviewStatus: needsReview`; keine Kursinhalte wurden erstellt oder freigegeben.
- Code-SHA (letzter Code-Commit auf main): `4a80e5e739e8afec194d7ed8cea1dbacc60573a5`. CONTENT-08 bleibt `IN_PROGRESS`, bis DEV · Build Pipeline für genau diesen SHA vollständig erfolgreich ist.


## Laufnotiz 31.12.2026 04:58 CET — CONTENT-09 gestartet
- CONTENT-06/07/08 bleiben IN_PROGRESS; für CONTENT-08 Code-SHA `4a80e5e739e8afec194d7ed8cea1dbacc60573a5` liefert GitHub Actions `workflow_runs=[]`. Der einzige Combined-Status ist der ausdrücklich zu ignorierende `pre-commit.ci - push`-Konfigurationsfehler. Daher wurde gemäß Entblockungs-Regel der höchste OPEN-Task mit anderen Zieldateien gewählt: CONTENT-09.
- Referenz `docs/legal/COMPLIANCE.md` §5 sowie `lib/l10n/app_de.arb` und `lib/l10n/app_en.arb` gelesen. Beide ARB-Dateien enthalten je 514 Übersetzungsschlüssel; Key-Parität, ICU-Platzhalter und nicht-leere Werte sind im aktuellen Bestand konsistent. Die in §5 gelisteten verbotenen Begriffe wurden in den aktuellen Übersetzungswerten nicht gefunden.
- Implementiert: `tool/content/check_l10n_parity.py` prüft JSON/ARB-Lesbarkeit, DE↔EN-Key-Parität, nicht-leere Stringwerte, ICU-Platzhalter-Multimengen sowie die §5-Wortliste. Tests: `tool/content/test_check_l10n_parity.py` deckt Parität, fehlende Keys, leere Werte, Platzhalterabweichungen, verbotene Wortwahl und ARB-Metadaten ab.
- Code-Commits auf main: `8ba6ac865da9c4ee72daef70cd2afe7fb1349122` (Checker), `62b42722acaf6627634fecd2712028b3b8f0d13b` (Tests), `edf3ac0aae36988261e47f6bd86db303dfdadf89` (Test-Erwartung präzisiert). CONTENT-09 Status: IN_PROGRESS; letzter Code-SHA: `edf3ac0aae36988261e47f6bd86db303dfdadf89`. DEV-CI-Nachweis für diesen SHA steht aus; kein READY_FOR_QM.
- Keine KI-Lerninhalte oder Reviewstatus geändert; kein `approved` gesetzt. Lokale Ausführung war nicht Teil dieses Connector-only-Laufs.

- Nach dem Code-Push wurde DEV · Build Pipeline #481 (Run-ID `52897764642`) für exakt den Code-SHA `edf3ac0aae36988261e47f6bd86db303dfdadf89` gefunden; Event `push`, Branch `main`, Status bei Prüfung `in_progress`. Der Lauf ist noch nicht terminal: CONTENT-09 bleibt `IN_PROGRESS`, keine QM-Freigabe. [DEV Build Pipeline #481](https://github.com/MrLongNight/GrowCrafter_Academy/actions/runs/52897764642).


## Laufnotiz 31.12.2026 05:12 CET — AUDIO-06 gestartet
- CONTENT-09 DEV · Build Pipeline #481 (Run-ID `52897764642`) für den exakten Code-SHA `edf3ac0aae36988261e47f6bd86db303dfdadf89` ist inzwischen `failure`; Formatierung, Analyse, Unit-/Widget-Tests und UI/Game/App-Tests waren erfolgreich, fehlgeschlagen ist ausschließlich der nachgelagerte Schritt `Enforce per-file and aggregate Core coverage`. Der Fehler liegt im Core-Coverage-Gate und nicht in den AUDIO-06-Zieldateien; CONTENT-09 bleibt daher `IN_PROGRESS`, kein `READY_FOR_QM`.
- AUDIO-06 gewählt, da seine Ziel-Dateien unabhängig von CONTENT-09 sind. `docs/assets/AUDIO_NEEDS_MATRIX.md` und der Runtime-Audio-Bestand wurden gelesen: 139 Cue-Zeilen; `game_assets/runtime/audio/{sfx,equipment,music}` enthält aktuell nur `.gitkeep`, keine Runtime-OGGs.
- Implementiert: `tool/audio/build_audio_manifest.py` liest die Cue-Tabelle, prüft eindeutige IDs, OGG-Endungen und ein pro Datei vorgegebenes Größenbudget; der Größenwert ist als verpflichtender `--budget-bytes`-Parameter ausgelegt, da die Matrix keinen numerischen Grenzwert festlegt. Jeder Eintrag bleibt ausdrücklich `pending_approval`; technische Prüfung bewirkt keine Freigabe.
- Tests: `tool/audio/test_build_audio_manifest.py` deckt Matrix-Parsing, exakte Dateizuordnung, OGG-/Budget-Prüfung, positive Budgetwerte, doppelte IDs und den unveränderten `pending_approval`-Status ab.
- Code-Commits auf `main`: `f4ae6c0a7102fe32794a8d0d777dd24f8874cb6b` (Builder), `e89562acee150a9e68db748d22768ebda9e07c94` (Parser-/Newline-Korrektur), `bdaaf665b27f09ce638d7de34857df53eb68a641` (Tests), `2796318297108bdd458e57f6f77bb2c47c079557` (wiederholbare Manifest-Erzeugung), `8dd944581d6ff5405acc28a35cd55be0ab707719` (Regressionstest). AUDIO-06 bleibt `IN_PROGRESS`; letzter Code-SHA: `8dd944581d6ff5405acc28a35cd55be0ab707719`.
- Keine Audio-Datei wurde als QA, Nutzer-Hörfreigabe oder Runtime-Freigabe deklariert; keine KI-Lerninhalte geändert, kein `approved` gesetzt.

- DEV · Build Pipeline #484 (Run-ID `52899726979`) wurde für den exakten AUDIO-06-Code-SHA `bdaaf665b27f09ce638d7de34857df53eb68a641` mit Event `push` auf `main` gefunden; Status bei Prüfung `queued`. AUDIO-06 bleibt `IN_PROGRESS`, bis dieser Lauf vollständig grün abgeschlossen ist. [DEV Build Pipeline #484](https://github.com/MrLongNight/GrowCrafter_Academy/actions/runs/52899726979).

- Für den aktualisierten exakten Code-SHA `8dd944581d6ff5405acc28a35cd55be0ab707719` ergab die Push-Abfrage unmittelbar nach dem Push noch keinen DEV-Run (`workflow_runs=[]`). Der zuvor gestartete DEV-Lauf #484 / Run-ID `52899726979` gehört ausschließlich zum älteren SHA `bdaaf665b27f09ce638d7de34857df53eb68a641` (Status zuletzt `in_progress`) und ist kein CI-Nachweis für den aktuellen SHA. AUDIO-06 bleibt `IN_PROGRESS`; erneute Prüfung für den aktuellen SHA erforderlich.

- DEV · Build Pipeline #486 (Run-ID `52899888131`) wurde für den exakten AUDIO-06-Code-SHA `8dd944581d6ff5405acc28a35cd55be0ab707719` mit Event `push` auf `main` gestartet; Status bei letzter Prüfung `in_progress`. Kein `READY_FOR_QM`, solange der Lauf nicht vollständig grün ist. [DEV Build Pipeline #486](https://github.com/MrLongNight/GrowCrafter_Academy/actions/runs/52899888131).


## Laufnotiz 31.12.2026 05:50 CET — CONTENT-10 gestartet
- CONTENT-09 wurde nach vollständig grüner DEV · Build Pipeline #489 (Run-ID 52902889041) für den exakten Code-SHA 710a6b4e9aa531a3a15d09240c4cb77d2bad1b57 auf READY_FOR_QM gesetzt.
- CONTENT-10 gewählt. Bestehende Loader-Implementierung, Tests und docs/content_review/part_template.md gelesen. Parser akzeptierte zuvor drei gleiche Quellen als drei Quellen; Validierung auf mindestens drei unterschiedliche Quellen-URLs verschärft.
- Tests ergänzt: stabile ID-Prüfung, drei unabhängige Quellen, Zurückweisung duplizierter Quellen und klares Fehlerresultat bei fehlendem Asset. Test-Fixtures nutzen weiterhin ausschließlich synthetische Metadaten; keine Kurstexte ergänzt.
- Code-Commits auf main: aec96b450407680e5213bbeec3ba20ce883ef87f (Loader), ed37ca63fa7cf22959f9cf0807c528aca0325ba8 (Tests). CONTENT-10 bleibt IN_PROGRESS; DEV Push-CI für den letzten Code-SHA wird separat geprüft.
- KI-Lerninhalte bleiben needsReview; kein approved gesetzt.


## Laufnotiz 31.12.2026 06:01 CET — CONTENT-10 CI-Fix
- DEV · Build Pipeline #491 (Run-ID `52904296341`) für den vorherigen Code-SHA `ed37ca63fa7cf22959f9cf0807c528aca0325ba8` ist fehlgeschlagen ausschließlich bei `dart format --set-exit-if-changed`: `test/data/content/course_content_loader_test.dart` enthielt eine überzählige Leerzeile. Format-Diff wurde aus den GitHub-Job-Logs geprüft.
- Minimal korrigiert nur die Testdatei; Code-Commit auf main: `bc391efa5709c03c9f264d61012769715f6011ef` (`[CONTENT-10] Format loader regression tests`).
- Push-Abfrage für den exakten neuen SHA mit event `push` ergab unmittelbar nach Commit noch `workflow_runs=[]`; CONTENT-10 bleibt `IN_PROGRESS`, kein QM-Nachweis. KI-Lerninhalte bleiben `needsReview`; kein `approved` gesetzt.


## Laufnotiz 31.12.2026 06:09 CET — CONTENT-10 QM-Nachweis / AUDIO-07 gestartet
- CONTENT-10: DEV · Build Pipeline #492, Run-ID `52905462519`, Event `push`, exakter Code-SHA `bc391efa5709c03c9f264d61012769715f6011ef` = `success`. Schicht 0 Scope/Commit-Tag und Schicht 1 QA inkl. Formatierung, Analyse, Unit-/Widget-/UI-/Game-/App-Tests, Core-Coverage-Gate und Guardrails erfolgreich; optionale Build-/Visual-Jobs wurden übersprungen. CONTENT-10 auf `READY_FOR_QM` gesetzt.
- AUDIO-07 als höchster OPEN-Task gewählt. `docs/assets/AUDIO_NEEDS_MATRIX.md`, `docs/gameplay/INTERACTION_MATRIX.md`, `lib/game/scene_manager.dart`, `lib/game/gameplay_interaction.dart`, `lib/core/audio/audio_service.dart` und `lib/data/audio/ogg_audio_service.dart` gelesen.
- Router `lib/core/audio/scene_audio_router.dart` und Tests `test/core/audio/scene_audio_router_test.dart` angelegt. Abgebildet sind nur semantisch belegte P0-Paare (Growshop-Kauf, Seedshop-Kauf, Zelt-Pflanzen, Zelt-Gießen und globaler Fehler); nicht belegte Paare bleiben null. Keine erfundenen P1-zu-P0-Ersatz-Cues.
- Code-Commits auf main: `5a89a94eafb98ba9fd5315d1f63d2c7ac806213b` (Router), `c9d96d722d1bc18d3f0422cd901079012cd75621` (Tests), `65c2d7aad1a6515e86d499fbbedfa8177af783cc` (Entfernung semantisch unpassender Zuordnungen). AUDIO-07 bleibt `IN_PROGRESS`; DEV-CI für den letzten Code-SHA ist nach Push zu prüfen.
- KI-Lerninhalte bleiben `needsReview`; kein `approved` gesetzt.


## Laufnotiz 31.12.2026 06:19 CET — AUDIO-07 Format-Fix
- DEV · Build Pipeline #495 (Run-ID `52906637846`) für Code-SHA `65c2d7aad1a6515e86d499fbbedfa8177af783cc` schlug ausschließlich bei `dart format --set-exit-if-changed` fehl. Der Job-Log weist `lib/core/audio/scene_audio_router.dart` als einzige geänderte Dart-Datei aus; die Formatter-Diff betraf nur Enum-Zeilenumbruch, Map-Formatierung und Getter-Zeilenumbruch.
- Ausschließlich den Router mit dem vom Formatter erwarteten Layout korrigiert. Code-Commit auf main: `86f84a1e2e913e93976830359e70e8b53a19e068`. AUDIO-07 bleibt `IN_PROGRESS`, bis DEV · Build Pipeline für genau diesen SHA vollständig erfolgreich ist.
- Routing-Semantik und Cue-IDs unverändert; nicht belegte Kombinationen bleiben null. Keine Audiofreigabe und keine KI-Lerninhalte geändert; Lerninhalte bleiben `needsReview`, kein `approved` gesetzt.


## Laufnotiz 31.12.2026 06:30 CET — AUDIO-07 Guardrail-Fix
- DEV · Build Pipeline #496 (Run-ID `52907772136`) für SHA `86f84a1e2e913e93976830359e70e8b53a19e068` schlug im Guardrail `tool/check.dart` fehl: Core-Datei importierte `game/scene_manager.dart`. Formatierung, Analyse, Tests und Coverage waren erfolgreich.
- Core-Router entkoppelt: Lookup verwendet nun den kanonischen Scene-Folder-Namen als String; Testadapter übergibt `SceneId.folderName`. Code-Commits auf main: `bd86d48fc5b0d9af4d784600a5979301df612fa5` (Router), `deed1c595bff531b7082a3ca85b00609e30628cb` (Tests). AUDIO-07 bleibt `IN_PROGRESS`, bis DEV-CI für den letzten SHA grün ist.


## Laufnotiz 31.12.2026 06:37 CET — AUDIO-07 CI-Fix
- DEV · Build Pipeline #498 (Run-ID `52909140656`) für SHA `deed1c595bff531b7082a3ca85b00609e30628cb` war `failure`: ausschließlich `Verify Dart formatting` schlug in `test/core/audio/scene_audio_router_test.dart` fehl; der Formatter zeigte zusätzlich die zuvor übersehene Übergabe von `SceneId` statt `scene.folderName` an den String-Parameter. Der Router-Vertrag bleibt unverändert.
- Testdatei minimal korrigiert und formatiert; neuer Code-SHA `40f13f3a5526c71573a8f1e1849d172570d12548`. AUDIO-07 bleibt `IN_PROGRESS`, bis DEV · Build Pipeline für genau diesen SHA vollständig `success` meldet. `pre-commit.ci` wird ignoriert.
- `docs/assets/AUDIO_NEEDS_MATRIX.md` und `lib/core/audio/scene_audio_router.dart` geprüft; Cue-Zuordnungen stimmen mit der Matrix überein. KI-Lerninhalte bleiben `needsReview`; kein `approved` gesetzt.


## Laufnotiz 31.12.2026 06:46 CET — AUDIO-07 Formatter-Fix
- DEV · Build Pipeline #499 (Run-ID `52909865252`) für den Code-SHA `40f13f3a5526c71573a8f1e1849d172570d12548` schlug ausschließlich bei `Verify Dart formatting` fehl. Der Job-Log zeigte genau eine betroffene Datei: `test/core/audio/scene_audio_router_test.dart`; ein mehrzeiliger `cueFor`-Aufruf wurde vom Formatter auf eine Zeile reduziert. Analyse, Tests und nachgelagerte Gates wurden dadurch übersprungen.
- Ausschließlich die Formatter-Abweichung in der Testdatei korrigiert. Code-Commit auf `main`: `def818bd1f70d57464b4428ac491653fb6d5e1e7`. AUDIO-07 bleibt `IN_PROGRESS`, bis DEV · Build Pipeline für genau diesen SHA vollständig `success` meldet.
- `docs/assets/AUDIO_NEEDS_MATRIX.md`, `docs/gameplay/INTERACTION_MATRIX.md` und den Router geprüft; die belegten P0-Zuordnungen bleiben unverändert. Keine Audiofreigabe und keine KI-Lerninhalte geändert; Lerninhalte bleiben `needsReview`, kein `approved` gesetzt.


## Laufnotiz 31.12.2026 06:57 CET — AUDIO-07 QM-Nachweis
- DEV · Build Pipeline #500 (Run-ID `52911049229`) für den exakten Code-SHA `def818bd1f70d57464b4428ac491653fb6d5e1e7`, Event `push`, Branch `main`: `success`. AUDIO-07 auf `READY_FOR_QM` gesetzt; kein Nutzer-/Audio-Cue-Approval behauptet.
- Weitere offene Status geprüft: CONTENT-06 (`caea8c0a51d578df2c63585b27c883186d5b623f`) und CONTENT-08 (`4a80e5e739e8afec194d7ed8cea1dbacc60573a5`) haben keine DEV-Push-Runs; CONTENT-07 (`c6009c140658109da58e9320cf300e96ec594682`) DEV #468 / Run-ID `52892709500` ist `failure`; AUDIO-06 (`fb8b4ee218868eaf8a28be5039b197fe25d80430`) DEV #487 / Run-ID `52901668154` ist `cancelled`. Diese Tasks bleiben unverändert.
- KI-Lerninhalte bleiben `needsReview`; kein `approved` gesetzt.
