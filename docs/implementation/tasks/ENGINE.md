# Lane `ENGINE` — CI, `flutter_scene`, Simulation & Release

> Vereint `DEV` + `GAME`. **Scope:** `.github/workflows/**`, `tool/ci/**`, `android/**`, `pubspec.yaml`, `lib/core/**`, `test/**`. **Lese-Quelle:** `docs/architecture/SIM_PARAMS_REFERENCE.md`, `docs/architecture/PLANT_3D_TIMELAPSE_SPEC.md` (explizit freigegeben).
> **Hinweis:** `pre-commit.ci - push: error during ci config` ignorieren (keine `.pre-commit-config.yaml` im Repo) — maßgeblich ist nur `DEV · Build Pipeline`. **Mehrere aufeinanderfolgende Einzeldatei-Commits sind ausdrücklich erlaubt** (kein atomarer Multi-File-Commit nötig).
> **10-Min.-Takt & Entblockungs-Regel (1 Task/Lauf):** Alle referenzierten `docs/**` sind zum **Lesen** freigegeben. Pro Lauf **genau einen** Task direkt per GitHub-Connector auf `main` umsetzen (1 bis wenige Einzeldatei-Commits `[<TASK-ID>]`, kein lokales Git/Flutter/Rebase nötig; `pre-commit.ci` ignorieren). Läuft `DEV · Build Pipeline` für einen vorigen Task noch, direkt nächsten `OPEN`-Task mit anderen Ziel-Dateien starten; bei echtem Blocker max. 1 Bullet (`BLOCKED`) und sofort nächsten `OPEN`-Task wählen.

## `DEV-13` · `P0` · `BLOCKED` — `DEV · Build Pipeline` beschleunigen & Gemini-ZIP integrieren (ohne Funktionsverlust)
- BLOCKED: DEV · Build Pipeline #454 (Run-ID 52886716551, SHA `50015cdd6470a5773274fb01276b317f697f3b04`) scheiterte im Pflichtjob „Schicht 1 · QA“ bei fünf bestehenden Core-Tests (`plant_simulation_test.dart` ×3, `plant_visual_params_test.dart` ×1, `game_state_test.dart` ×1); CI-Log nennt die Tests, aber für eine belastbare Ursachenbehebung müssen deren betroffene Implementierungen und Assertions separat untersucht werden. `READY_FOR_QM` bleibt gesperrt.
- **Ziel-Dateien:** `.github/workflows/dev-build-pipeline.yml`, `.github/workflows/dev-quality-checks.yml`, `.github/workflows/dev-build-android-apk.yml`, `.github/workflows/gemini-drive-context-sync.yml`, `tool/ci/parse_scope.py`, `tool/ci/test_parse_scope.py`
- 7 funktionsneutrale Speedup-Hebel umsetzen: (1) `concurrency.cancel-in-progress: true` in `dev-build-pipeline.yml` (ersetzt `queue: max`); (2) Gradle-Cache (`gradle/actions/setup-gradle@v4`) in `dev-build-android-apk.yml`; (3) `golden-diff` parallel zu `android-build` (beide nach Schicht 1 statt seriell hintereinander); (4) doppelte `tool/assets`-Python-Tests aus `dev-quality-checks.yml` entfernen (laufen bereits parallel in `Schicht 1 · Asset Tooling`); (5) `flutter test` aufteilen in schnelles paralleles `test/core/ test/data/` (`--concurrency=4 --coverage`) + `test/ui/ test/game/ test/app/` (`--concurrency=2`); (6) `run_android_build` in `parse_scope.py` nur bei App-Runtime-Pfaden (`lib/`, `android/`, `assets/`, `game_assets/runtime/`, `pubspec.*`) + `workflow_dispatch` aktivieren (nicht bei reinen `tool/`-/`test/`-Commits) und `test_parse_scope.py` aktualisieren; (7) Gemini-Kontext-ZIP (`python3 tool/ci/sync_gemini_drive.py` ohne Drive-Upload, ohne `pip install google-auth`) direkt in `Schicht 0 · Scope` von `dev-build-pipeline.yml` bauen und als Artifact `growcrafter-gemini-context-zip` hochladen (~2 s statt separatem 40 s Runner), und `gemini-drive-context-sync.yml` auf reines `workflow_dispatch` umstellen (kein automatischer `workflow_run`/`push`-Trigger mehr).

## `GAME-03` · `P0` · `OPEN` — Guided First Grow (automatische Checkliste)
- BLOCKED: Die im Task benannte `lib/app/game_session_notifier.dart` existiert auf dem aktuellen main nicht; die vorhandene Session heißt `lib/app/game_session.dart` und bietet nur einen allgemeinen Pending-Event-Puffer. Der Task benennt keinen verifizierten Auslöser-/Service-Pfad für Kursabschluss, Equipment-Kauf, Saat und Pflegeaktion; ohne diese Zuordnung wäre Event-Emission spekulativ. Vor Umsetzung müssen die vier tatsächlichen Action-Einstiegspunkte und die Checklisten-Anbindung anhand ihrer zuständigen Dateien eindeutig bestimmt werden.
- **Ziel-Dateien:** `lib/core/events/game_event.dart`, `lib/app/game_session_notifier.dart`, `lib/app/my_app.dart`, `test/core/events/*`
- Fehlende 4 `GameEvent`-Typen (`Kurs-Abschluss`, `Equipment-Kauf`, `Samen-Saat`, `Pflegeaktion`) in `game_event.dart` ergänzen, im zuständigen Session-Notifier / Service-Aufruf emittieren und mit den 5 Checklisten-Schritten + Unit-Test verbinden (`[ci:screenshots=city_map,s04_grow_room]`).

## `GAME-08` · `P1` · `BLOCKED` — Feature-Flag `kEnableCosmeticIap`
- BLOCKED: DEV · Build Pipeline #507 / Run-ID `52915512587` für Code-SHA `913616e5e862b9e2ad59bf0e038b3204a5b23ac3` scheitert in „Analyze Flutter project“ an `Vector2` (`undefined_function`) in `lib/game/plant_3d_inspector_modal.dart:138:15`; diese Datei liegt außerhalb des freigegebenen ENGINE-Scope (`lib/core/**`, `test/**` usw.), daher keine Änderung ohne Scope-Freigabe.
- **Ziel-Dateien:** `lib/core/config/feature_flags.dart`, `lib/ui/settings/settings_screen.dart`, `test/ui/settings/settings_screen_test.dart`
- `const bool kEnableCosmeticIap = false;` anlegen; in `SettingsScreen` eine optionale Kosmetik-Sektion (`Key('settings-cosmetic-iap-section')`, per Konstruktor-Flag überschreibbar für Tests, Default `kEnableCosmeticIap`) nur rendern wenn `true` (im Release 1.0 unsichtbar); Widget-Test für `false` und `true`.

## `GAME-02` · `P1` · `OPEN` — Economy-Balance
- BLOCKED: Es gibt keine kanonische Warehouse-Jobdefinition bzw. keinen verbindlichen Schichtlohn in `lib/core/config/`: `job_config.dart` enthält nur Jobwechsel-Payout und Cooldown; `JobDef.payPerShift` wird injiziert. Ohne autoritativen Warehouse-Lohn wäre die ≤2-Schichten-Balance-Assertion erfunden.
- **Ziel-Dateien:** `test/core/economy/economy_balance_test.dart`
- Neue Testdatei anlegen (nutzt `package:flutter_test/flutter_test.dart` und die echten Katalog-JSONs `growshop_catalog.json`/`seedshop_catalog.json` + Lager-Schicht-Lohn aus `lib/core/config/`): verifiziert Startset + erste Samen ≤ 500 Coins sowie zweiter Grow (günstigster Samen + Substrat-Nachkauf) erreichbar aus ≤ 2 Lager-Schichten.

## `GAME-04` · `P1` · `BLOCKED` — Smart-Grow-Alarme
- BLOCKED: Beide festgelegten Ziel-Dateien `lib/core/sim/smart_monitor_evaluator.dart` und `test/ui/game/grow_link_alerts_test.dart` existieren auf dem aktuellen main nicht; ohne bestätigte bestehende Implementierungs-/UI-Einstiegspunkte wäre das Anlegen eines neuen Alarmflusses spekulativ.
- **Ziel-Dateien:** `lib/core/sim/smart_monitor_evaluator.dart`, `test/ui/game/grow_link_alerts_test.dart`
- Remote-Alarme aus `remoteTelemetry`; Zeitschaltuhr-Feedback & `GrowLink`-Feed per Unit-/Widget-Test + `[ci:screenshots=s04_grow_room]` absichern.

## `DEV-11` · `P1` · `OPEN` — App-Größen- & Runtime-Asset-Budget-Check
- **Ziel-Dateien (neu anlegen):** `tool/ci/check_bundle_budget.py`, `tool/ci/test_check_bundle_budget.py`
- Read-only Python-Check + Unit-Tests für `game_assets/runtime/`: prüft Gesamtgröße (Budget < 120 MB Runtime-Assets für < 150 MB AAB), Einzeldatei-Limit und verbotene Nicht-Runtime-Formate (`.png`/`.jpg`/`.wav` außerhalb erlaubter Ausnahmen); klare JSON-/CLI-Ausgabe.

## `DEV-12` · `P1` · `OPEN` — Compliance- & Store-Metadaten-Check
- **Ziel-Dateien (neu anlegen):** `tool/ci/check_store_compliance.py`, `tool/ci/test_check_store_compliance.py`
- Read-only Python-Check + Unit-Tests gegen `docs/legal/COMPLIANCE.md`: prüft `AndroidManifest.xml` (keine verbotenen Tracking-/Location-Permissions), zentrale KCanG-Grenzwerte in `lib/core/legal/cang_rules.dart` und verbotene Händler-/Verkaufsbegriffe in `lib/l10n/*.arb`.

## `DEV-04` · `P2` · `OPEN` — E2E-Report-Helfer
- **Ziel-Dateien:** `tool/ci/*e2e*`, `.github/workflows/dev-e2e-android.yml`
- Code und Unit-Tests vorhanden; verifizieren, dass der Report-Helper sauber in `dev-e2e-android.yml` aufgerufen wird.

## `DEV-05` · `P0` · `REVIEW` *(wartet auf Nutzer-Sichtprüfung am Android-Gerät)* — `flutter_scene`-Android-GPU-Abnahme
- `EnableFlutterGPU=true`, `flutter_scene: 0.25.1`, `hero_cannabis_v1.glb`, `PlantVisualParams` und `Plant3DTentOverlay` sind grün in `52599987400` & `52851352989`. Kein weiterer Code-Task nötig.

## `DEV-09` · `P1` · `BLOCKED` *(wartet auf Upload-Keystore-Secrets vom Nutzer)* — Release-Signing & `.aab`-Workflow
- `android/app/build.gradle.kts` + Release-Workflow (Upload-Key aus CI-Secrets, R8, `versionCode`, 16-KB-Page-Size) — erst umsetzen, sobald Upload-Keystore & Secret-Namen bereitstehen.

## Laufnotiz 31.12.2026 — DEV-13 CI-Fix
- Frisch ermittelter main-HEAD vor diesem Fix: dc2d1a796c3f043fe4f8535fd58c59fcdd315711.
- DEV · Build Pipeline #452 (Run-ID 52885652822) für exakt daf9f121e4ca21a6301642f8d213183d8fdef4b8 endete FAILURE. Schicht 0: Parser-Unit-Tests (20) erfolgreich, Gemini-ZIP gebaut und Artifact 18296852412 hochgeladen; Schritt „Evaluate changed paths and Commit-Tags“ scheiterte mit „fatal: Invalid symmetric difference expression f06368bf0f8593a7a1f3bc7030aa808c3df0a513...HEAD“. Der Push-Basis-Commit war im Checkout nicht vorhanden.
- Korrektur: fehlenden BASE_SHA-Commit zuerst gezielt fetchen; wenn er weiterhin nicht verfügbar ist, Warnung ausgeben und für Scope/Commit-Tags auf die Dateien bzw. Nachricht des HEAD-Commits zurückfallen. Keine CI-Umgehung und kein READY_FOR_QM.
- Für den Korrektur-SHA müssen Push-Runs, alle Jobs und Combined Status erneut exakt geprüft werden; pre-commit.ci bleibt nicht maßgeblich.

## Laufnotiz 31.12.2026 — DEV-13 Pflicht-Gate #454
- Aktueller main-HEAD zu Laufbeginn: `caea8c0a51d578df2c63585b27c883186d5b623f` (Commit `[CONTENT-06] Add T1 learning path infographics`, Parent `50015cdd6470a5773274fb01276b317f697f3b04`).
- Für den exakten DEV-13-SHA `50015cdd6470a5773274fb01276b317f697f3b04`: DEV · Build Pipeline #454 / Run-ID `52886716551` endete `failure`. Schicht 0 erfolgreich; Pflichtjob „Schicht 1 · QA“ scheiterte im Schritt „Run unit and widget tests with coverage“. Formatting und Analyze waren erfolgreich. Fünf Tests schlugen fehl: `plant_simulation_test.dart` („cold and insufficient light are reported as contributing factors“, „death events expose multiple contributing factors“, „substrate pH outside the target reduces growth and adds stress“), `plant_visual_params_test.dart` („continuous symptom intensities provide early warning and scale“) und `game_state_test.dart` („GameState JSON round-trip preserves every save section“). Nachgelagerte Jobs wurden übersprungen.
- Combined Status desselben SHA: `failure` ausschließlich durch `pre-commit.ci - push` mit Beschreibung `error during ci config`; laut ENGINE-Regel nicht maßgeblich. GitHub Actions DEV-Lauf ist maßgeblich und rot.
- Keine Flutter-Ausführung lokal. Kein READY_FOR_QM.

## Laufnotiz 31.12.2026 — ENGINE-Fortsetzung
- Frisch ermittelter `main`-HEAD zu Laufbeginn: `d8dabf601fec16bddd6bf79d64b9a56c34cba319`.
- Für exakt diesen SHA: Push-Workflow-Runs (`event=push`) = 0. Combined Status = `failure` ausschließlich durch `pre-commit.ci - push` (`error during ci config`); laut ENGINE-Regel nicht maßgeblich. Es liegt kein DEV · Build Pipeline-Lauf und damit kein maßgeblicher grüner Nachweis vor.
- GAME-03 ist P0/OPEN und wurde ausgewählt. `lib/app/game_session_notifier.dart` fehlt; vorhanden ist `lib/app/game_session.dart` mit generischem Event-Puffer. Die vier konkreten Event-Auslöser und die Checklisten-Integration sind anhand der ausdrücklich betroffenen Dateien noch nicht eindeutig zuordenbar. Deshalb keine spekulative Codeänderung; GAME-03 wird mit der unmittelbar darunterstehenden einzelnen BLOCKED-Zeile übersprungen.
- Kein lokales Flutter ausgeführt; `READY_FOR_QM` nicht gesetzt.
