# Lane `ENGINE` — CI, `flutter_scene`, Simulation & Release

> Vereint `DEV` + `GAME`. **Scope:** `.github/workflows/**`, `tool/ci/**`, `android/**`, `pubspec.yaml`, `lib/core/**`, `test/**`. **Lese-Quelle:** `docs/architecture/SIM_PARAMS_REFERENCE.md`, `docs/architecture/PLANT_3D_TIMELAPSE_SPEC.md` (explizit freigegeben).
> **Hinweis:** `pre-commit.ci - push: error during ci config` ignorieren (keine `.pre-commit-config.yaml` im Repo) — maßgeblich ist nur `DEV · Build Pipeline`. **Mehrere aufeinanderfolgende Einzeldatei-Commits sind ausdrücklich erlaubt** (kein atomarer Multi-File-Commit nötig).
> **10-Min.-Takt & Entblockungs-Regel (1 Task/Lauf):** Alle referenzierten `docs/**` sind zum **Lesen** freigegeben. Pro Lauf **genau einen** Task direkt per GitHub-Connector auf `main` umsetzen (1 bis wenige Einzeldatei-Commits `[<TASK-ID>]`, kein lokales Git/Flutter/Rebase nötig; `pre-commit.ci` ignorieren). Läuft `DEV · Build Pipeline` für einen vorigen Task noch, direkt nächsten `OPEN`-Task mit anderen Ziel-Dateien starten; bei echtem Blocker max. 1 Bullet (`BLOCKED`) und sofort nächsten `OPEN`-Task wählen.

## `GAME-03B` · `P0` · `READY_FOR_QM` — Guided First Grow Runtime-Verdrahtung
- **Code-SHA:** `a9f815b2859fa070697f4a364e3e7616561329c1`
- **DEV · Build Pipeline:** SUCCESS · Run-ID `53046711986` (#642)
- **Ziel-Dateien:** `lib/core/events/game_event.dart`, `lib/core/events/first_grow_checklist_reducer.dart`, `lib/ui/events/game_event_mapper.dart`, `lib/app/game_session.dart`, `test/app/first_grow_checklist_session_test.dart`
- Fehlendes Ereignis für `FirstGrowStepId.openGrowTent` ergänzen (inkl. l10n-Mapper-Abdeckung, falls neuer Event-Typ) und `applyFirstGrowEvent` in `GameSession` anbinden, sodass abgeschlossene Checklisten-Schritte automatisch persistiert werden.
- Unit-/Session-Test weist nach, dass Ereignisse alle Schritte idempotent setzen, ohne manuell abgehakte Flags zu löschen.

## `GAME-04` · `P1` · `READY_FOR_QM` — Smart-Grow-Alarme
- **Code-SHA:** `880f97dabf9ee0f76e669dfef558c069c56416be`
- **DEV · Build Pipeline:** SUCCESS · Run-ID `53029447665` (#627)
- **Ziel-Dateien:** `lib/core/automation/smart_monitor_evaluator.dart`, `test/ui/game/grow_link_alerts_test.dart`
- Pfad korrigiert (`lib/core/automation/`, nicht `lib/core/sim/`): Remote-Alarme aus `remoteTelemetry`, Zeitschaltuhr-Feedback & `GrowLinkPhoneSheet`-Feed per Unit-/Widget-Test + `[ci:screenshots=s04_grow_room]` absichern.

## `DEV-12` · `P1` · `READY_FOR_QM` — Compliance- & Store-Metadaten-Check
- **Code-SHA:** `2c04cc1ffd8bd588e2ff5bf71e2a18c3d30b22af`
- **DEV · Build Pipeline:** SUCCESS · Run-ID `53029447665` (#627)
- **Ziel-Dateien:** `tool/ci/check_store_compliance.py`, `tool/ci/test_check_store_compliance.py`
- Read-only Python-Check + Unit-Tests gegen `docs/legal/COMPLIANCE.md`: prüft `AndroidManifest.xml` (keine verbotenen Tracking-/Location-Permissions), zentrale KCanG-Grenzwerte in `lib/core/legal/cang_rules.dart` und verbotene Händler-/Verkaufsbegriffe in `lib/l10n/*.arb`.

## `DEV-14` · `P1` · `READY_FOR_QM` — Offline-Catch-Up-Randfälle & Determinismus
- **Code-SHA:** `2aa55881d602beba95183fb58cac0b5ad9788acf`
- **DEV · Build Pipeline:** SUCCESS · Run-ID `53033230988` (#628)
- **Ziel-Datei:** `test/core/sim/offline_catchup_edge_cases_test.dart`
- Regressionstests für Rückwärts-Uhr (`ClockMovedBackwards`), Catch-Up-Deckel (`CatchUpCapped`) und wiederholte Catch-Up-Aufrufe ohne Zustandsdrift.

## `DEV-15` · `P2` · `READY_FOR_QM` — l10n-Referenz-Check (`AppLocalizations` in `lib/`)
- **Code-SHA:** `4488b6210bda9fb737d337ee30fbde1c1751758e`
- **DEV · Build Pipeline:** SUCCESS · Run-ID `53040841847` (#637)
- **Ziel-Dateien:** `tool/ci/check_arb_keys_in_code.py`, `tool/ci/test_check_arb_keys_in_code.py`
- Read-only Python-Check + Unit-Tests: gleicht genutzte `l10n.<key>`-Referenzen in `lib/` gegen `lib/l10n/app_de.arb` ab (meldet fehlende oder ungenutzte Keys als JSON-/CLI-Bericht).

## `DEV-16` · `P2` · `READY_FOR_QM` — GitHub-Workflow-Sanity-Check
- **Code-SHA:** `365e692b0f2277fe4650372bda735d38b75eeae1`
- **DEV · Build Pipeline:** SUCCESS · Run-ID `53036057563` (#631)
- **Ziel-Dateien:** `tool/ci/check_workflows.py`, `tool/ci/test_check_workflows.py`
- Read-only Python-Check + Unit-Tests über `.github/workflows/*.yml`: prüft gültiges YAML, gesetzte `permissions`, `timeout-minutes` bei Jobs und keine versehentlich hartcodierten Secrets.

## `DEV-17` · `P2` · `READY_FOR_QM` — Save-Migration- & Restore-Randfalltests
- **Code-SHA:** `123dd755639cf2f32ce8e0257ccabd30bd35499e`
- **DEV · Build Pipeline:** SUCCESS · Run-ID `53038043176` (#635)
- **Ziel-Datei:** `test/core/state/save_migrator_edge_cases_test.dart`
- Deterministische Regressionstests für `save_migrator.dart` und `save_restore_validator.dart` (unbekannte Schema-Version, korrupte JSON-Struktur, negativer Wallet-Stand, ungültige Besitzmengen).

## `DEV-05` · `P0` · `REVIEW` *(wartet auf Nutzer-Sichtprüfung am Android-Gerät)* — `flutter_scene`-Android-GPU-Abnahme
- `EnableFlutterGPU=true`, `flutter_scene: 0.25.1`, `hero_cannabis_v1.glb`, `PlantVisualParams` und `Plant3DTentOverlay` sind grün in `52599987400` & `52851352989`. Kein weiterer Code-Task nötig.

## `DEV-09` · `P1` · `BLOCKED` *(wartet auf Upload-Keystore-Secrets vom Nutzer)* — Release-Signing & `.aab`-Workflow
- `android/app/build.gradle.kts` + Release-Workflow (Upload-Key aus CI-Secrets, R8, `versionCode`, 16-KB-Page-Size) — erst umsetzen, sobald Upload-Keystore & Secret-Namen bereitstehen.
