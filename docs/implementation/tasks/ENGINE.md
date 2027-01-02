# Lane `ENGINE` — CI, `flutter_scene`, Simulation & Release

> **Scope:** `.github/workflows/**`, `tool/ci/**`, `android/**`, `pubspec.yaml`, `lib/core/**`, `test/**` (ohne `test/game/**`, `test/ui/game/**`).
> **Regeln:** [`TASKS.md`](../TASKS.md). Ein Task/Lauf (`REWORK` > `IN_PROGRESS`-Check > höchster `OPEN`, P0→P2). `pre-commit.ci` ignorieren; maßgeblich ist `DEV · Build Pipeline`.

## `DEV-23` · `P0` · `BLOCKED` — `check_workflows.py`, `check_workstock.py` & `check_arb_keys_in_code.py` im Quality-Workflow aktivieren
- **Code-SHA:** `678e8f5799319e526a22b14da37df260cbb1fb9a`
- **Ziel-Dateien:** `.github/workflows/dev-quality-checks.yml`, `tool/ci/requirements.txt`
- PyYAML aus `tool/ci/requirements.txt` im Quality-Job installieren und `check_workflows.py`, `check_workstock.py` sowie `check_arb_keys_in_code.py` (`missingKeys == []`) als blockierende Prüfungen ausführen (`D-078`).
- Nachweis: `python3 -m unittest discover -s tool/ci -p 'test_*.py' -v` + grüner Quality-Job auf `main`.
- **BLOCKED:** Quality-Job #678 scheitert an `timeout_missing` in 13 weiteren Workflow-Dateien außerhalb des DEV-23-Ziel-Scope; deren globale Timeout-Policy muss als eigener, abgestimmter Scope behoben werden.

## `DEV-24` · `P1` · `BLOCKED` — KCanG-Grenzwerte & Besitzregeln Randfalltests
- **Status:** `BLOCKED`
- **Code-SHA:** `9df749139dee860efc192df40c4425442636c4d3`
- **BLOCKED:** Zugriffsschutz-Randfall ist derzeit nicht testbar: Im legalen Core existiert kein Modell/API für abschließbare Aufbewahrung oder Zugriff durch Dritte; zusätzlich blockiert die DEV-Pipeline den grünen Nachweis durch fehlende `timeout-minutes` in 13 bestehenden Workflow-Jobs außerhalb dieses Test-Tasks.
- **Ziel-Dateien:** `test/core/legal/cang_rules_boundary_test.dart` (neu; lesend `lib/core/legal/cang_rules.dart`, `lib/core/legal/possession_policy.dart`)
- Deterministische Unit-Tests für 0/3/4 Pflanzen, 49,9/50,0/50,1 g Wohnsitz, 25,0/25,1 g unterwegs und Zugriffsschutz.
- Nachweis: `flutter test test/core/legal/cang_rules_boundary_test.dart` grün.

## `DEV-25` · `P1` · `BLOCKED` — `GameEvent`-Vollständigkeits- & Lokalisierungstests
- **Status:** `BLOCKED`
- **Code-SHA:** `4ea2338359588b5c2b4b33958dd9232170d4f7de`
- **BLOCKED:** DEV Pipeline #690 scheitert an einem Analyzer-Fehler in `lib/ui/shop/seedshop_screen.dart`, außerhalb des ENGINE-Lane-Scope; UI-Datei darf in dieser Lane nicht geändert werden.
- **Ziel-Dateien:** `test/core/events/game_event_exhaustiveness_test.dart` (neu; lesend `lib/core/events/game_event.dart`, `lib/ui/events/game_event_mapper.dart`)
- Prüft, dass alle Event-Subtypen (inkl. `CourseCompleted`, `EquipmentPurchased`, `SeedPlanted`, `PlantCarePerformed`, `GrowModeUnlocked`, `SaveRecovered`) nicht-leere DE/EN-Texte liefern.
- Nachweis: `flutter test test/core/events/game_event_exhaustiveness_test.dart` grün.

## `DEV-26` · `P2` · `READY_FOR_QM` — `AcademyProgressService` & `CurriculumProgressResolver` OR-Unlock-Randfälle
- **Code-SHA:** `e09bf07e2f56831d3b26df72e4481b0d4e32d933`
- **CI-RUN:** [DEV · Build Pipeline #773 (53319349054)](https://github.com/MrLongNight/GrowCrafter_Academy/actions/runs/53319349054) — SUCCESS
- **Ziel-Dateien:** `test/core/academy/academy_unlock_edge_cases_test.dart` (neu; lesend `lib/core/academy/academy_progress_service.dart`, `lib/data/content/curriculum_progress_resolver.dart`)
- Randfälle zu `D-061`/`D-062`: OR-Semantik auf `unlock_any_of`, leere Listen, unbekannte IDs, Tier-1-Abschluss schaltet Grow-Modus frei.
- Nachweis: `flutter test test/core/academy/academy_unlock_edge_cases_test.dart` grün.

## `DEV-05` · `P0` · `REVIEW` — `flutter_scene`-Android-GPU-Abnahme
- Wartet auf Nutzer-Sichtprüfung am Android-Gerät; `EnableFlutterGPU=true`, `flutter_scene: 0.25.1` und `hero_cannabis_v1.glb` sind grün. Sichtbare 3D-Prüfung im APK läuft über `WORLD-20`.

## `DEV-09` · `P1` · `BLOCKED` — Release-Signing & `.aab`-Workflow
- Wartet auf Upload-Keystore-Secrets vom Nutzer. Danach `android/app/build.gradle.kts` + Release-Workflow (Upload-Key aus CI-Secrets, R8, `versionCode`, 16-KB-Page-Size).

## `ENG-PLANT-01` · `P1` · `BLOCKED` — Deterministischer 3D-Pflanzen-Bauplan-Generator (reines Dart, `V7` B3)
- **Code-SHA:** `5b624fc4bbc86a9b6b6fad41e7893d8b1dfbb8f1`
- **BLOCKED:** DEV Build Pipeline #766 scheitert am bestehenden Core-Coverage-Gate (`lib/core/audio/audio_cue_dispatcher.dart` 7/14 = 50 %); diese Datei gehört nicht zu den Ziel-Dateien dieses Tasks. Die Pflanzen-Implementierung selbst erreicht 139/141 = 98,6 %.
- **Ziel-Dateien:** `lib/core/sim/plant/plant_blueprint.dart` (neu), `test/core/sim/plant/plant_blueprint_test.dart` (neu)
- Erzeugt ohne GPU deterministisch Nodien, Triebe, Blätter und Blüten aus Profil (`docs/architecture/plant_3d_profiles_v3_1.json`), Seed, Alter und Eingriffen (Topping/LST/Entlauben).

## `ENG-JOB-01` · `P1` · `BLOCKED` — 4-stufige Job-Karriere (`JobDef`-Katalog inkl. 4h-Kurier + Regenbonus)
- **BLOCKED:** Die bestehende `JobDef`-API modelliert ausschließlich feste Wochentagsschichten und Festlohn; fachliche Verträge für 4h-Flex-Zeitfenster, Regenbonus, Rabatt und die konkreten Karriere-Freischaltbedingungen fehlen. Ein Katalog allein könnte diese geforderten Regeln nicht korrekt an `JobSchedule`/`JobPayService` anbinden.
- **Ziel-Dateien:** `lib/core/jobs/job_catalog.dart` (neu), `test/core/jobs/job_catalog_test.dart` (neu)
- Warenlager (`S09`), Lieferfahrrad-Kurier (`4h Flex`, `+15 %` Regenbonus), Growshop-Aushilfe (`S01`, `-5 %` Rabatt) & Gewächshaus-Techniker inkl. Freischaltbedingungen & Tests.

## `ENG-JOB-02` · `P2` · `BLOCKED` — Optionale Schicht-Pausen-Entscheidung (Überstunde `+25 %` vs. pünktlich heim)
- **BLOCKED:** `JobPayService.settle` zahlt abgeschlossene Schichten derzeit automatisch aus; `GameState`/Savegame enthalten weder eine persistierte Pausenentscheidung noch eine eindeutige bereits genutzte Überstunden-Schicht. Die geforderten Ziel-Dateien können diese 1×/Schicht-Entscheidung daher nicht crash- und offline-sicher abbilden; dafür muss zuerst der persistierte Job-/Save-Vertrag erweitert und fachlich freigegeben werden.
- **Ziel-Dateien:** `lib/core/economy/job_pay_service.dart`, `test/core/economy/job_overtime_test.dart` (neu)
- Deterministische 1×/Schicht-Option für Bonus-Coins bei Überstunde ohne Verletzung der Start-/Endzeit-Invarianten.

## `ENG-QUEST-01` · `P1` · `BLOCKED` — `SideQuestService` für immer zugängliche Alltags-Sidequests (0 % Weed)
- **BLOCKED:** Für die fünf Sidequests sind weder Auszahlungswerte noch das Tages-Cap fachlich festgelegt; diese Ökonomieparameter lassen sich aus den vorhandenen `Wallet`-Verträgen nicht ableiten, ohne Spielbalance zu erfinden.
- **Ziel-Dateien:** `lib/core/economy/side_quest_service.dart` (neu), `test/core/economy/side_quest_service_test.dart` (neu)
- Deterministische Auszahlung & Tages-Cap für Pfand-Sortieren, Paket-Tetris, Handwerkerhilfe, Kiosk-Stoßzeit & Hunde-Gassi über `Wallet`.

## `ENG-QUEST-02` · `P1` · `BLOCKED` — `LuckyEncounterScheduler` für temporäre Glücks-Events (`RealClock` + `SeededRng`)
- **BLOCKED:** Für die Glücks-Events fehlen fachlich verbindliche Event-Definitionen sowie Häufigkeits-/Gewichtungsregeln je Uhrzeit, Wochentag, Szene und Regen; ohne diese Verträge würde der Scheduler Spielbalance und Event-Auswahl erfinden.
- **Ziel-Dateien:** `lib/core/events/lucky_encounter_scheduler.dart` (neu), `test/core/events/lucky_encounter_scheduler_test.dart` (neu)
- Berechnet offline-fähig deterministische 10–20-Min.-Zeitfenster nach Uhrzeit, Wochentag, Szene & Regen (`isRaining`) für seltene Alltags-Events.

## `GAME-18` · `P2` · `OPEN` — `GrowshopService` & `SeedshopService` Atomaritäts-Tests
- **Ziel-Dateien:** `test/core/economy/shop_atomicity_edge_cases_test.dart` (neu; lesend `lib/core/economy/growshop_service.dart`, `lib/core/economy/seedshop_service.dart`)
- Prüft, dass fehlende Coins, gesperrte Kategorie oder volles 3-Topf-Limit keinen Teilzustand verändern.

## `DEV-31` · `P2` · `OPEN` — `SaveRepository` & `DebouncedSaveTrigger` Fehler-/Retry-Tests
- **Ziel-Dateien:** `test/data/save/save_trigger_edge_cases_test.dart` (neu; lesend `lib/data/save/save_trigger.dart`, `lib/data/save/save_repository.dart`)
- Prüft Debounce-Zusammenführung, sauberes `dispose()` ohne Datenverlust und sichere Fehlerbehandlung bei Schreibfehlern.

## `GAME-19` · `P2` · `OPEN` — `CatchUpService` Langzeit-Offline-Segmentierung (30 Tage)
- **Ziel-Dateien:** `test/core/time/catch_up_long_offline_test.dart` (neu; lesend `lib/core/time/catch_up_service.dart`)
- Verifiziert Performance, Determinismus und korrekte Boost-Segmentierung über 30 Tage Offline-Zeit.

## `GAME-20` · `P2` · `OPEN` — `PlantState` & `RoomEnvironment` Invarianten-Tests
- **Ziel-Dateien:** `test/core/sim/plant_state_invariants_test.dart` (neu; lesend `lib/core/sim/plant_state.dart`, `lib/core/sim/room_environment.dart`)
- Prüft `0..100`-Clamping, keine `NaN`/`Infinity`-Werte und konsistente JSON-Serialisierung/Deserialisierung.

## `DEV-32` · `P2` · `OPEN` — `SimClock` & `LocalTimeView` Zeitzonen-/DST-Tests
- **Ziel-Dateien:** `test/core/time/local_time_dst_test.dart` (neu; lesend `lib/core/time/local_time_view.dart`, `lib/core/time/sim_clock.dart`)
- Testet Sommer-/Winterzeit-Übergänge (Europe/Berlin) ohne negative Dauern oder verschobene Tagesgrenzen.

## `DEV-33` · `P1` · `IN_PROGRESS` — `SaveMigration` Versions-Sprung- & Fallback-Tests
- **Code-SHA:** `aaecfdb8c217878eaccc6905c3b8ccbaf05baf8b`
- **Ziel-Dateien:** `test/data/save/save_migration_edge_cases_test.dart` (neu; lesend `lib/core/state/save_migrator.dart`, `lib/data/save/save_repository.dart`)
- Prüft den Migrationspfad v1→v10 und v9-Fallbacks, unbekannte Felder, unveränderte Eingabedaten sowie die sichere Ablehnung ungültiger und zukünftiger Save-Schemata.
