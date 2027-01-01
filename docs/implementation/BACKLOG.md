# Strategischer Arbeitsvorrat (`BACKLOG.md`)

> **Besitzer:** Antigravity (Strategic Planner, `/gca plan`). **Konsument:** Freebuff Operations Manager (Häppchen-Release).
> **WICHTIG:** ChatGPT-Spezialisten-Lanes lesen diese Datei **NICHT**!
> **Release-Regel (Freebuff Ops Manager):** Sinkt `OPEN` einer Lane unter `4`, die obersten **3–5 kollisionsfreien Tasks** aus `## Reserve \`<LANE>\`` unverändert nach `docs/implementation/tasks/<LANE>.md` verschieben und hier entfernen. Fällt die Reserve einer Lane unter `6`, CEO um `/gca plan` in Antigravity bitten.

## Reserve `ENGINE`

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

## `DEV-33` · `P1` · `OPEN` — `SaveMigration` Versions-Sprung- & Fallback-Tests
- **Ziel-Dateien:** `test/data/save/save_migration_edge_cases_test.dart` (neu; lesend `lib/data/save/`)
- Prüft Migration älterer Save-Schemata, unbekannte Felder und sichere Wiederherstellung ohne Datenverlust.

## `DEV-34` · `P1` · `OPEN` — `BackupService` Export/Import Roundtrip- & Korruptions-Tests
- **Ziel-Dateien:** `test/data/save/backup_roundtrip_edge_cases_test.dart` (neu; lesend `lib/data/save/`)
- Testet vollständigen JSON-Export/Import, abgeschnittene Dateien, falsche Checksummen und leere Backups.

## `DEV-35` · `P1` · `OPEN` — `TimeAcceleration` & `TimeBoost` Grenzfall-Tests
- **Ziel-Dateien:** `test/core/time/time_boost_edge_cases_test.dart` (neu; lesend `lib/core/time/`)
- Prüft Ablaufzeitpunkt, doppelte Aktivierung, Persistenz über Reload und Neutralität für Wachstum/Ertrag.

## `DEV-36` · `P2` · `OPEN` — `Wallet` & `Ledger` Überlauf-/Negativwert-Tests
- **Ziel-Dateien:** `test/core/economy/wallet_invariants_test.dart` (neu; lesend `lib/core/economy/`)
- Verifiziert, dass Coins nie negativ werden, atomare Buchungen sauber fehlschlagen und Rundungsfehler ausbleiben.

## `DEV-37` · `P2` · `OPEN` — `Inventory` Stapel-, Limit- & Lösch-Invarianten-Tests
- **Ziel-Dateien:** `test/core/economy/inventory_invariants_test.dart` (neu; lesend `lib/core/economy/inventory.dart`)
- Prüft Hinzufügen/Entfernen von Mengen `0`/negativ, unbekannte Item-IDs und deterministische Sortierung.

## `DEV-38` · `P2` · `OPEN` — `EquipmentSetup` Abhängigkeits- & Slot-Konflikt-Tests
- **Ziel-Dateien:** `test/core/sim/equipment_setup_edge_cases_test.dart` (neu; lesend `lib/core/sim/equipment_setup.dart`)
- Testet abhängige Slots (z. B. Abluft + AKF), Mehrfach-Bundles und Deinstallation ohne verwaiste Zustände.

## `DEV-39` · `P2` · `OPEN` — `AudioCueDispatcher` Rate-Limit- & Mute-Tests
- **Ziel-Dateien:** `test/core/audio/audio_cue_dispatcher_edge_cases_test.dart` (neu; lesend `lib/core/audio/`)
- Prüft Stummschaltung, Spam-Schutz bei schnellen Fußschritt-Events und sichere Behandlung fehlender Cues.

## `DEV-40` · `P2` · `OPEN` — `SeededRng` Determinismus- & Verteilungstests
- **Ziel-Dateien:** `test/core/random/seeded_rng_determinism_test.dart` (neu; lesend `lib/core/random/seeded_rng.dart`)
- Bestätigt identische Sequenzen bei gleichem Seed, Bounds-Einhaltung und saubere Serialize/Restore-Fortsetzung.

## `GAME-21` · `P1` · `OPEN` — `WateringAction` Über-/Untergieß-Grenzfall-Tests
- **Ziel-Dateien:** `test/core/sim/actions/watering_edge_cases_test.dart` (neu; lesend `lib/core/sim/actions/player_actions.dart`)
- Testet Gießen bei `0 %`, `50 %`, `100 %` Feuchte, fehlende Gießkanne und deterministische Stress-Auswirkung.

## `GAME-22` · `P1` · `OPEN` — `NutrientAction` Dosierungs- & Lockout-Tests
- **Ziel-Dateien:** `test/core/sim/actions/nutrient_edge_cases_test.dart` (neu; lesend `lib/core/sim/actions/player_actions.dart`)
- Prüft Überdüngung, pH-Lockout, fehlendes Dünger-Item im Inventar und Abbau über Zeitschritte.

## `GAME-23` · `P1` · `OPEN` — `LightingSchedule` Photoperiode & Blüte-Trigger-Tests
- **Ziel-Dateien:** `test/core/sim/climate/lighting_schedule_edge_cases_test.dart` (neu; lesend `lib/core/sim/climate/`)
- Testet 18/6 → 12/12 Umschaltung, Mitternachts-Überlauf und Wirkung auf Auto- vs. Photo-Strains.

## `GAME-24` · `P1` · `OPEN` — `TentClimate` Temperatur-/LF-/VPD-Rechner-Tests
- **Ziel-Dateien:** `test/core/sim/climate/tent_climate_vpd_test.dart` (neu; lesend `lib/core/sim/climate/tent_climate.dart`)
- Verifiziert VPD-/Luftaustausch-Berechnung an Extremwerten (`10 °C`–`40 °C`, `20 %`–`95 %` LF) ohne `NaN`.

## `GAME-25` · `P2` · `OPEN` — `PlantDeathReport` Ursachen-Klassifikations-Tests
- **Ziel-Dateien:** `test/core/sim/plant/death_report_edge_cases_test.dart` (neu; lesend `lib/core/sim/plant/`)
- Prüft eindeutige Primärursache bei Mehrfach-Stress (Trockenheit, Wurzelfäule, Hitze, Schimmel).

## `GAME-26` · `P2` · `OPEN` — `FirstGrowChecklistReducer` Idempotenz- & Reihenfolge-Tests
- **Ziel-Dateien:** `test/core/events/first_grow_checklist_edge_cases_test.dart` (neu; lesend `lib/core/events/first_grow_checklist_reducer.dart`)
- Testet übersprungene Schritte, doppelte Events und Reset-Verhalten beim Neustart.

## `GAME-27` · `P2` · `OPEN` — `HarvestYield` Qualitäts- & KCanG-50g-Split-Tests
- **Ziel-Dateien:** `test/core/sim/harvest/harvest_yield_kcang_test.dart` (neu; lesend `lib/core/sim/harvest/`, `lib/core/legal/cang_rules.dart`)
- Prüft exakte Ertragsberechnung und automatische Überschuss-Markierung ab `> 50 g` Trockengewicht.

## Reserve `WORLD`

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

## `WORLD-33` · `P0` · `OPEN` — `S03_wohnzimmer_layout.json` datengetriebenes Layout-Schema (`M2`)
- **Ziel-Dateien:** `game_assets/scenes/S03_wohnzimmer/S03_wohnzimmer_layout.json` (neu), `test/game/s03_layout_config_test.dart` (neu)
- Überführt Sofa, Pflanze, Poster und Türen aus `world_scene_stages.dart` in ein valides `SceneLayoutConfig`-JSON.

## `WORLD-34` · `P0` · `OPEN` — `S04_schlafzimmer_layout.json` datengetriebenes Layout-Schema (`M2`)
- **Ziel-Dateien:** `game_assets/scenes/S04_schlafzimmer_growzelt/S04_schlafzimmer_layout.json` (neu), `test/game/s04_layout_config_test.dart` (neu)
- Überführt Bett, Growzelt-Außenansicht und Innen-Slots in ein valides `SceneLayoutConfig`-JSON.

## `WORLD-35` · `P1` · `OPEN` — `S05` & `S06` Straßen-Assets Feinschliff & Bodenerdung-Tests (`M2`)
- **Ziel-Dateien:** `test/game/street_scenes_grounding_test.dart` (neu; lesend `lib/game/world_scene_stages.dart`)
- Verifiziert, dass Fahrzeuge, Fußgänger und Vordergrund-Props in `S05`/`S06` innerhalb des sichtbaren 16:9-Bodens liegen.

## `WORLD-36` · `P1` · `OPEN` — `SceneInspectorDrawer` Links/Rechts-Docking & Touch-Ziel-Tests
- **Ziel-Dateien:** `test/ui/game/scene_inspector_docking_test.dart` (neu; lesend `lib/ui/game/scene_inspector_drawer.dart`)
- Prüft Docking-Wechsel, einklappbares `Szene ▾`-Menü und Mindest-Touchgröße der D-Pad-/Größen-Buttons.

## `WORLD-37` · `P1` · `OPEN` — `WalkerCharacter` `editorModeActive`-Isolation & CTA-Pill-Tests
- **Ziel-Dateien:** `test/game/walker_editor_mode_test.dart` (neu; lesend `lib/game/walker_character.dart`)
- Bestätigt, dass im Editor-Modus Floor-Taps/Hotspots aus sind und im Spielmodus sichtbare CTA-Pills rendern.

## `WORLD-38` · `P1` · `OPEN` — `LegalNoticeScreen` Landscape-Fit-Tests (`640×360` & `800×360`)
- **Ziel-Dateien:** `test/ui/onboarding/legal_notice_landscape_test.dart` (neu; lesend `lib/ui/onboarding/legal_notice_screen.dart`)
- Prüft, dass der Weiter-Button und die Checkbox auf Querformat-Handys ohne Scrollen vollständig sichtbar sind.

## `WORLD-39` · `P1` · `OPEN` — `TentInteriorStage` Demo-3D-Pflanze & Rand-Zonen-Layout-Tests
- **Ziel-Dateien:** `test/game/tent_interior_demo_plant_test.dart` (neu; lesend `lib/game/tent_interior_stage.dart`)
- Prüft `demoPlantPreview: true` bei `0/3` Pflanzen, 3D-Charakter im Schlafzimmer und freie Bildmitte im offenen Zelt.

## `WORLD-40` · `P2` · `OPEN` — `SceneTransitionScreen` Clipping- & Bounds-Tests
- **Ziel-Dateien:** `test/ui/game/scene_transition_clip_test.dart` (neu; lesend `lib/ui/game/scene_transition_screen.dart`)
- Verifiziert, dass `ClipRect` aktiv ist und der Walker auf allen Viewports bodennah bleibt.

## `CHAR-19` · `P1` · `OPEN` — `CharacterSelectionScreen` 3D-Preview & Landscape-No-Scroll-Tests (`M3`)
- **Ziel-Dateien:** `test/ui/onboarding/character_selection_landscape_test.dart` (neu; lesend `lib/ui/onboarding/character_selection_screen.dart`)
- Prüft sichtbaren `WEITER`-Button und unbeschnittene Charakter-Ansicht auf `800×360` und `960×540`.

## `CHAR-20` · `P2` · `OPEN` — `FlutterSceneCharacterView` Fehler-Fallback- & Loading-Tests (`M3`)
- **Ziel-Dateien:** `test/game/character/flutter_scene_character_loading_test.dart` (neu; lesend `lib/game/character/flutter_scene_character_view.dart`)
- Verifiziert, dass `c01_trellis2_v1.glb` referenziert wird und während des Ladens kein alter Platzhalter blitzt.

## `CHAR-21` · `P2` · `OPEN` — Rig-Pipeline-Doku & Qualitäts-Checkliste für weitere NPCs (`M3`)
- **Ziel-Dateien:** `docs/assets/CHARACTER_PIPELINE_CHECKLIST.md` (neu)
- Kompakte 1-Seiten-Abnahmeliste für A-Pose-Input, Polygon-Budget (`14–16k` Tris), Texturgröße, Lizenz & Animations-Clips.

## `CHAR-22` · `P2` · `OPEN` — Batch-Report-Formatter für `character_factory` (`M3`)
- **Ziel-Dateien:** `tools/character_factory/format_batch_report.py`, `tools/character_factory/test_format_batch_report.py` (neu)
- Formatiert Multi-Charakter-Pipeline-Läufe als kompakte Markdown-Tabelle inkl. Unit-Tests (ohne GPU).

## Reserve `CONTENT`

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

## `CONTENT-56` · `P1` · `OPEN` — EN-Spiegel `T8_E01` (`needsReview`)
- **Ziel-Dateien:** `docs/content_review/en/t8/T8_E01.md` (neu; Basis: `docs/content_review/t8/T8_E01.md`)
- Strukturgleiche englische Übersetzung inkl. Frontmatter (`reviewStatus: needsReview`); Nachweis: `report_review_status.py` Exit 0.

## `CONTENT-57` · `P1` · `OPEN` — EN-Spiegel `T8_E02` (`needsReview`)
- **Ziel-Dateien:** `docs/content_review/en/t8/T8_E02.md` (neu; Basis: `docs/content_review/t8/T8_E02.md`)
- Strukturgleiche englische Übersetzung inkl. Frontmatter (`reviewStatus: needsReview`); Nachweis: `report_review_status.py` Exit 0.

## `CONTENT-58` · `P1` · `OPEN` — EN-Spiegel `T8_E03` (`needsReview`)
- **Ziel-Dateien:** `docs/content_review/en/t8/T8_E03.md` (neu; Basis: `docs/content_review/t8/T8_E03.md`)
- Strukturgleiche englische Übersetzung inkl. Frontmatter (`reviewStatus: needsReview`); Nachweis: `report_review_status.py` Exit 0.

## `CONTENT-59` · `P2` · `OPEN` — EN-Spiegel `T8_E04` (`needsReview`)
- **Ziel-Dateien:** `docs/content_review/en/t8/T8_E04.md` (neu; Basis: `docs/content_review/t8/T8_E04.md`)
- Strukturgleiche englische Übersetzung inkl. Frontmatter (`reviewStatus: needsReview`); Nachweis: `report_review_status.py` Exit 0.

## `CONTENT-60` · `P1` · `OPEN` — EN-Spiegel `T9_E01` (`needsReview`)
- **Ziel-Dateien:** `docs/content_review/en/t9/T9_E01.md` (neu; Basis: `docs/content_review/t9/T9_E01.md`)
- Strukturgleiche englische Übersetzung inkl. Frontmatter (`reviewStatus: needsReview`); Nachweis: `report_review_status.py` Exit 0.

## `CONTENT-61` · `P1` · `OPEN` — EN-Spiegel `T9_E02` (`needsReview`)
- **Ziel-Dateien:** `docs/content_review/en/t9/T9_E02.md` (neu; Basis: `docs/content_review/t9/T9_E02.md`)
- Strukturgleiche englische Übersetzung inkl. Frontmatter (`reviewStatus: needsReview`); Nachweis: `report_review_status.py` Exit 0.

## `CONTENT-62` · `P2` · `OPEN` — EN-Spiegel `T9_E03` (`needsReview`)
- **Ziel-Dateien:** `docs/content_review/en/t9/T9_E03.md` (neu; Basis: `docs/content_review/t9/T9_E03.md`)
- Strukturgleiche englische Übersetzung inkl. Frontmatter (`reviewStatus: needsReview`); Nachweis: `report_review_status.py` Exit 0.

## `CONTENT-63` · `P2` · `OPEN` — EN-Spiegel `T9_E04` (`needsReview`)
- **Ziel-Dateien:** `docs/content_review/en/t9/T9_E04.md` (neu; Basis: `docs/content_review/t9/T9_E04.md`)
- Strukturgleiche englische Übersetzung inkl. Frontmatter (`reviewStatus: needsReview`); Nachweis: `report_review_status.py` Exit 0.

## `CONTENT-64` · `P2` · `OPEN` — EN-Spiegel `T9_E05` (`needsReview`)
- **Ziel-Dateien:** `docs/content_review/en/t9/T9_E05.md` (neu; Basis: `docs/content_review/t9/T9_E05.md`)
- Strukturgleiche englische Übersetzung inkl. Frontmatter (`reviewStatus: needsReview`); Nachweis: `report_review_status.py` Exit 0.

## `CONTENT-65` · `P2` · `OPEN` — Glossar- & Quellen-Host-Konsistenzprüfung (`T1/T8/T9`)
- **Ziel-Dateien:** `docs/content_review/QUALITY_AUDIT_T1_T8_T9.md` (neu)
- Kompakter Bericht über doppelte Begriffe, fehlende EN-Spiegel und Quellen-Abdeckung (`needsReview`).

## Welle 5+ Ausblick (noch nicht als Tasks aufgeschlüsselt)
- EN-Spiegel für `T8_E01..04` und `T9_E01..05` (`docs/content_review/en/t8|t9/`).
- Tier-2 Standard DE-Einheiten aus den vorhandenen DeepResearch-Dossiers (`T1_S01..07`, `T8_S01..06`, `T9_S01..06`).
- Drive-Transfer der freigegebenen Kursdateien für Gemini Podcast („Weedify“) & Video („WeedTube“).
