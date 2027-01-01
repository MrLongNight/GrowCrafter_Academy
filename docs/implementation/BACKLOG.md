# Strategischer Arbeitsvorrat (`BACKLOG.md`)

> **Besitzer:** Antigravity (Strategic Planner, `/gca plan`). **Konsument:** Freebuff Operations Manager (Häppchen-Release).
> **WICHTIG:** ChatGPT-Spezialisten-Lanes lesen diese Datei **NICHT**!
> **Release-Regel (Freebuff Ops Manager):** Sinkt `OPEN` einer Lane unter `4`, die obersten **3–5 kollisionsfreien Tasks** aus `## Reserve \`<LANE>\`` unverändert nach `docs/implementation/tasks/<LANE>.md` verschieben und hier entfernen. Fällt die Reserve einer Lane unter `6`, CEO um `/gca plan` in Antigravity bitten.

## Reserve `ENGINE`

## `DEV-28` · `P1` · `OPEN` — `ExamPoolLoader` & `ExamEngine` Randfall-Tests
- **Ziel-Dateien:** `test/core/courses/exam_pool_edge_cases_test.dart` (neu; lesend `lib/data/content/exam_pool_loader.dart`, `lib/core/courses/exam_engine.dart`)
- Deterministische Tests für fehlendes Asset, ungültiges JSON, zu wenig Fragen, doppelte IDs und reproduzierbare Ziehung per `SeededRng`.

## `DEV-29` · `P1` · `OPEN` — `JobChangePolicy` & `JobSchedule` Schicht-/Mitternacht-Tests
- **Ziel-Dateien:** `test/core/jobs/job_shift_edge_cases_test.dart` (neu; lesend `lib/core/jobs/job_change_policy.dart`, `lib/core/jobs/job_schedule.dart`)
- Testet Schichtwechsel während/außerhalb der Arbeitszeit, Mitternachtsschichten, Wochenenden und 48h-Sperrlogik.

## `GAME-14` · `P1` · `OPEN` — `SmartMonitorEvaluator` Hysterese & Schwellwert-Tests
- **Ziel-Dateien:** `test/core/automation/smart_monitor_evaluator_edge_cases_test.dart` (neu; lesend `lib/core/automation/smart_monitor_evaluator.dart`)
- Prüft Alarmauslösung an exakten Temperatur-/Luftfeuchte-Grenzen, Deaktivierung bei `isEnabled=false` und fehlender Telemetrie.

## `GAME-15` · `P1` · `OPEN` — `DryingCure` Langzeit- & Über-/Untertrocknungs-Tests
- **Ziel-Dateien:** `test/core/sim/harvest/drying_cure_edge_cases_test.dart` (neu; lesend `lib/core/sim/harvest/harvest_process.dart`, `lib/core/config/harvest_config.dart`)
- Verifiziert Schimmelrisiko bei hoher Feuchte, Qualitätsverlust bei Übertrocknung und deterministisches Curing-Ende.

## `GAME-16` · `P1` · `OPEN` — `Diagnosis` Symptom-Priorisierung & Konflikt-Tests
- **Ziel-Dateien:** `test/core/sim/diagnosis/diagnosis_priority_test.dart` (neu; lesend `lib/core/sim/diagnosis/diagnosis.dart`)
- Prüft kombinierte Stresszustände (Hitze + Trockenheit + Nährstoffmangel) auf stabile, reproduzierbare Befundreihenfolge.

## `DEV-30` · `P2` · `OPEN` — `CourseUnlockService` Mehrstufen- & Seminar-Tests
- **Ziel-Dateien:** `test/core/courses/course_unlock_edge_cases_test.dart` (neu; lesend `lib/core/courses/course_unlock_service.dart`)
- Prüft Vorbedingungen über mehrere Stufen, parallele Freischaltpfade und Ablehnung bei nicht bestandener Prüfung.

## `GAME-17` · `P2` · `OPEN` — `SeedGermination` Grenztemperatur- & Fehlerfall-Tests
- **Ziel-Dateien:** `test/core/sim/genetics/seed_germination_edge_cases_test.dart` (neu; lesend `lib/core/sim/genetics/strain_def.dart`)
- Deterministische Keimtests für Extremtemperaturen, alte Samen/geringe Vitalität und Reproduzierbarkeit über Seed.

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

## Reserve `WORLD`

## `WORLD-23` · `P1` · `OPEN` — `SeedshopScreen` Subscene-Übergänge & A11y-Tests
- **Ziel-Dateien:** `test/ui/shop/seedshop_navigation_test.dart` (neu; lesend `lib/ui/shop/seedshop_screen.dart`, `lib/game/seedshop_scene_stage.dart`)
- Prüft Wechsel zwischen Tresen, Showroom/Schleuse und Mutterpflanzenraum sowie Semantics-Labels ≥ 48 dp.

## `WORLD-24` · `P1` · `OPEN` — `DmiGrowshopScreen` Kategorien-Filter & Scroll-Tests
- **Ziel-Dateien:** `test/ui/shop/dmi_growshop_filter_test.dart` (neu; lesend `lib/ui/shop/dmi_growshop_screen.dart`)
- Testet Kategorie-Umschaltung, gesperrte Kategorien und overflow-freies Layout auf 16:9 & 20:9.

## `WORLD-25` · `P1` · `OPEN` — `DisposalScreen` Legal-Flow & Abbruch-Tests
- **Ziel-Dateien:** `test/ui/game/disposal_flow_test.dart` (neu; lesend `lib/ui/game/disposal_screen.dart`)
- Prüft Entsorgungsbestätigung, Abbruch ohne Inventaränderung und Rückkehr in die Stadtkarte.

## `WORLD-26` · `P1` · `OPEN` — `HarvestScreen` Trocknen/Curing-Zustandswechsel-Tests
- **Ziel-Dateien:** `test/ui/harvest/harvest_workflow_test.dart` (neu; lesend `lib/ui/harvest/harvest_screen.dart`)
- Prüft leeren Zustand, aktiven Trockenvorgang, Überschuss-Warnung (> 50 g) und Rücknavigation.

## `WORLD-27` · `P1` · `OPEN` — `AcademyScreen` Pending-Content & Track-Filter-Tests
- **Ziel-Dateien:** `test/ui/academy/academy_tracks_test.dart` (neu; lesend `lib/ui/academy/academy_screen.dart`)
- Prüft Anzeige der Kerntracks `T1`/`T8`/`T9`, expliziten Pending-Hinweis ohne Dummy-Texte und Zurück-Navigation.

## `WORLD-28` · `P2` · `OPEN` — `SceneManager` & `AssetRegistry` Cache- & Fallback-Tests
- **Ziel-Dateien:** `test/game/scene_manager_cache_test.dart` (neu; lesend `lib/game/scene_manager.dart`, `lib/game/asset_registry.dart`)
- Prüft sicheren Fallback bei fehlender Szenen-Variante und deterministisches Cache-Verhalten.

## `WORLD-29` · `P2` · `OPEN` — `EquipmentFramesCatalog` Slot-/Varianten-Lookup-Tests
- **Ziel-Dateien:** `test/game/equipment_frames_lookup_test.dart` (neu; lesend `lib/game/equipment_frames_catalog.dart`)
- Prüft leeren Katalog, unbekannte Produkt-ID und korrekte Auflösung von off/on/open-Frames.

## `WORLD-30` · `P2` · `OPEN` — `InteractionController` Walk-to-Action Abbruch- & Race-Tests
- **Ziel-Dateien:** `test/game/interaction_race_test.dart` (neu; lesend `lib/game/interaction/interaction_controller.dart`)
- Prüft schnelles Umtippen von Hotspots: nur das letzte Ziel wird ausgeführt, `dispose()` bricht sauber ab.

## `WORLD-31` · `P2` · `OPEN` — `GrowLinkPhoneSheet` Responsive & Telemetrie-Randfall-Tests
- **Ziel-Dateien:** `test/ui/phone/growlink_edge_cases_test.dart` (neu; lesend `lib/ui/phone/growlink_phone_sheet.dart`)
- Prüft fehlende Telemetrie, ungültige Zahlen (`NaN`/`Infinity`) und kompaktes Layout auf `1000×450`.

## `WORLD-32` · `P2` · `OPEN` — `CityMapScreen` Gesperrte Ziele & Zurück-Flow-Tests
- **Ziel-Dateien:** `test/ui/game/city_map_locked_targets_test.dart` (neu; lesend `lib/ui/game/city_map_screen.dart`)
- Prüft, dass nur erlaubte Ziele (`S03`, `S01`, `S02`, `S08`) aktiv sind und `S04`/`S07` nicht als Stadtkarten-Gebäude erscheinen.

## `CHAR-17` · `P2` · `OPEN` — `GlbCharacterModel` Clip-Auflösung & Fehlerpfad-Tests
- **Ziel-Dateien:** `test/game/character/glb_character_clip_test.dart` (neu; lesend `lib/game/character/glb_character_model.dart`)
- Prüft Clip-Namen-Mapping (`idle`, `walk`, Fallback) und sicheres Cache-Aufräumen bei Ladefehler.

## `CHAR-18` · `P2` · `OPEN` — `CharacterWardrobeModels` Serialisierung & Default-Profil-Tests
- **Ziel-Dateien:** `test/game/character/wardrobe_models_test.dart` (neu; lesend `lib/game/character/character_wardrobe_models.dart`)
- Prüft JSON-Rundlauf, unbekannte Outfit-IDs und unveränderte Standardwerte bei korrupten Eingaben.

## Reserve `CONTENT`

## `CONTENT-38` · `P0` · `OPEN` — 20-Fragen-Unit-Pool `T8_E01`
- **Ziel-Dateien:** `docs/content_review/pools/t8/T8_E01_pool.json` (neu; Basis: `docs/content_review/t8/T8_E01.md`)
- 20 Fragen gemäß Pool-Schema (`needsReview`, ≥ 3 unabhängige HTTPS-Quellen-Hosts). Nachweis: `audit_exam_pools.py` Exit 0.

## `CONTENT-39` · `P0` · `OPEN` — 20-Fragen-Unit-Pool `T8_E02`
- **Ziel-Dateien:** `docs/content_review/pools/t8/T8_E02_pool.json` (neu; Basis: `docs/content_review/t8/T8_E02.md`)
- 20 Fragen gemäß Pool-Schema (`needsReview`, ≥ 3 unabhängige HTTPS-Quellen-Hosts). Nachweis: `audit_exam_pools.py` Exit 0.

## `CONTENT-40` · `P1` · `OPEN` — 20-Fragen-Unit-Pool `T8_E03`
- **Ziel-Dateien:** `docs/content_review/pools/t8/T8_E03_pool.json` (neu; Basis: `docs/content_review/t8/T8_E03.md`)
- 20 Fragen gemäß Pool-Schema (`needsReview`, ≥ 3 unabhängige HTTPS-Quellen-Hosts). Nachweis: `audit_exam_pools.py` Exit 0.

## `CONTENT-41` · `P1` · `OPEN` — 20-Fragen-Unit-Pool `T8_E04`
- **Ziel-Dateien:** `docs/content_review/pools/t8/T8_E04_pool.json` (neu; Basis: `docs/content_review/t8/T8_E04.md`)
- 20 Fragen gemäß Pool-Schema (`needsReview`, ≥ 3 unabhängige HTTPS-Quellen-Hosts). Nachweis: `audit_exam_pools.py` Exit 0.

## `CONTENT-42` · `P0` · `OPEN` — 20-Fragen-Unit-Pool `T9_E01`
- **Ziel-Dateien:** `docs/content_review/pools/t9/T9_E01_pool.json` (neu; Basis: `docs/content_review/t9/T9_E01.md`)
- 20 Fragen gemäß Pool-Schema (`needsReview`, ≥ 3 unabhängige HTTPS-Quellen-Hosts). Nachweis: `audit_exam_pools.py` Exit 0.

## `CONTENT-43` · `P0` · `OPEN` — 20-Fragen-Unit-Pool `T9_E02`
- **Ziel-Dateien:** `docs/content_review/pools/t9/T9_E02_pool.json` (neu; Basis: `docs/content_review/t9/T9_E02.md`)
- 20 Fragen gemäß Pool-Schema (`needsReview`, ≥ 3 unabhängige HTTPS-Quellen-Hosts). Nachweis: `audit_exam_pools.py` Exit 0.

## `CONTENT-44` · `P1` · `OPEN` — 20-Fragen-Unit-Pool `T9_E03`
- **Ziel-Dateien:** `docs/content_review/pools/t9/T9_E03_pool.json` (neu; Basis: `docs/content_review/t9/T9_E03.md`)
- 20 Fragen gemäß Pool-Schema (`needsReview`, ≥ 3 unabhängige HTTPS-Quellen-Hosts). Nachweis: `audit_exam_pools.py` Exit 0.

## `CONTENT-45` · `P1` · `OPEN` — 20-Fragen-Unit-Pool `T9_E04`
- **Ziel-Dateien:** `docs/content_review/pools/t9/T9_E04_pool.json` (neu; Basis: `docs/content_review/t9/T9_E04.md`)
- 20 Fragen gemäß Pool-Schema (`needsReview`, ≥ 3 unabhängige HTTPS-Quellen-Hosts). Nachweis: `audit_exam_pools.py` Exit 0.

## `CONTENT-46` · `P1` · `OPEN` — 20-Fragen-Unit-Pool `T9_E05`
- **Ziel-Dateien:** `docs/content_review/pools/t9/T9_E05_pool.json` (neu; Basis: `docs/content_review/t9/T9_E05.md`)
- 20 Fragen gemäß Pool-Schema (`needsReview`, ≥ 3 unabhängige HTTPS-Quellen-Hosts). Nachweis: `audit_exam_pools.py` Exit 0.

## `CONTENT-47` · `P0` · `OPEN` — 35-Fragen-Stufenexam-Pool `T1_S1`
- **Ziel-Dateien:** `docs/content_review/pools/exams/T1_S1_exam_pool.json` (neu; Basis: `docs/content_review/t1/T1_E01..06.md`)
- 35 eindeutige Fragen quer über `T1_E01`–`T1_E06` (`needsReview`, ≥ 3 unabhängige HTTPS-Quellen-Hosts). Nachweis: `audit_exam_pools.py` Exit 0.

## `CONTENT-48` · `P1` · `OPEN` — 35-Fragen-Stufenexam-Pool `T8_S1`
- **Ziel-Dateien:** `docs/content_review/pools/exams/T8_S1_exam_pool.json` (neu; Basis: `docs/content_review/t8/T8_E01..04.md`)
- 35 eindeutige Fragen quer über `T8_E01`–`T8_E04` ohne Klon-Freischaltung in 1.0 (`needsReview`). Nachweis: `audit_exam_pools.py` Exit 0.

## `CONTENT-49` · `P1` · `OPEN` — 35-Fragen-Stufenexam-Pool `T9_S1`
- **Ziel-Dateien:** `docs/content_review/pools/exams/T9_S1_exam_pool.json` (neu; Basis: `docs/content_review/t9/T9_E01..05.md`)
- 35 eindeutige Fragen quer über `T9_E01`–`T9_E05` (`needsReview`). Nachweis: `audit_exam_pools.py` Exit 0.

## `CONTENT-50` · `P1` · `OPEN` — EN-Spiegel `T1_E01` (`needsReview`)
- **Ziel-Dateien:** `docs/content_review/en/t1/T1_E01.md` (neu; Basis: `docs/content_review/t1/T1_E01.md`)
- Strukturgleiche englische Übersetzung inkl. Frontmatter (`reviewStatus: needsReview`); Nachweis: `report_review_status.py` Exit 0.

## `CONTENT-51` · `P1` · `OPEN` — EN-Spiegel `T1_E02` (`needsReview`)
- **Ziel-Dateien:** `docs/content_review/en/t1/T1_E02.md` (neu; Basis: `docs/content_review/t1/T1_E02.md`)
- Strukturgleiche englische Übersetzung inkl. Frontmatter (`reviewStatus: needsReview`); Nachweis: `report_review_status.py` Exit 0.

## `CONTENT-52` · `P1` · `OPEN` — EN-Spiegel `T1_E03` (`needsReview`)
- **Ziel-Dateien:** `docs/content_review/en/t1/T1_E03.md` (neu; Basis: `docs/content_review/t1/T1_E03.md`)
- Strukturgleiche englische Übersetzung inkl. Frontmatter (`reviewStatus: needsReview`); Nachweis: `report_review_status.py` Exit 0.

## `CONTENT-53` · `P2` · `OPEN` — EN-Spiegel `T1_E04` (`needsReview`)
- **Ziel-Dateien:** `docs/content_review/en/t1/T1_E04.md` (neu; Basis: `docs/content_review/t1/T1_E04.md`)
- Strukturgleiche englische Übersetzung inkl. Frontmatter (`reviewStatus: needsReview`); Nachweis: `report_review_status.py` Exit 0.

## `CONTENT-54` · `P2` · `OPEN` — EN-Spiegel `T1_E05` (`needsReview`)
- **Ziel-Dateien:** `docs/content_review/en/t1/T1_E05.md` (neu; Basis: `docs/content_review/t1/T1_E05.md`)
- Strukturgleiche englische Übersetzung inkl. Frontmatter (`reviewStatus: needsReview`); Nachweis: `report_review_status.py` Exit 0.

## `CONTENT-55` · `P2` · `OPEN` — EN-Spiegel `T1_E06` (`needsReview`)
- **Ziel-Dateien:** `docs/content_review/en/t1/T1_E06.md` (neu; Basis: `docs/content_review/t1/T1_E06.md`)
- Strukturgleiche englische Übersetzung inkl. Frontmatter (`reviewStatus: needsReview`); Nachweis: `report_review_status.py` Exit 0.

## Welle 5+ Ausblick (noch nicht als Tasks aufgeschlüsselt)
- EN-Spiegel für `T8_E01..04` und `T9_E01..05` (`docs/content_review/en/t8|t9/`).
- Tier-2 Standard DE-Einheiten aus den vorhandenen DeepResearch-Dossiers (`T1_S01..07`, `T8_S01..06`, `T9_S01..06`).
- Drive-Transfer der freigegebenen Kursdateien für Gemini Podcast („Weedify“) & Video („WeedTube“).
