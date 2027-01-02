# Strategischer Arbeitsvorrat (`BACKLOG.md`)

> **Besitzer:** Antigravity (Strategic Planner, `/gca_agy_ctrl plan`). **Konsument:** Freebuff Operations Manager (`/gca_fb_ops`, Häppchen-Release).
> **WICHTIG:** ChatGPT-Spezialisten-Lanes lesen diese Datei **NICHT**!
> **Release-Regel (Freebuff Ops Manager):** Sinkt `OPEN` einer Lane unter `4`, die obersten **3–5 kollisionsfreien Tasks** aus `## Reserve \`<LANE>\`` unverändert nach `docs/implementation/tasks/<LANE>.md` verschieben und hier entfernen. Fällt die Reserve einer Lane unter `6`, CEO um `/gca_agy_ctrl plan` in Antigravity bitten.

## Reserve `ENGINE`

## `ENG-PLANT-01` · `P1` · `OPEN` — Deterministischer 3D-Pflanzen-Bauplan-Generator (reines Dart, `V7` B3)
- **Ziel-Dateien:** `lib/core/sim/plant/plant_blueprint.dart` (neu), `test/core/sim/plant/plant_blueprint_test.dart` (neu)
- Erzeugt ohne GPU deterministisch Nodien, Triebe, Blätter und Blüten aus Profil (`docs/architecture/plant_3d_profiles_v3_1.json`), Seed, Alter und Eingriffen (Topping/LST/Entlauben).

## `ENG-JOB-01` · `P1` · `OPEN` — 4-stufige Job-Karriere (`JobDef`-Katalog inkl. 4h-Kurier + Regenbonus)
- **Ziel-Dateien:** `lib/core/jobs/job_catalog.dart` (neu), `test/core/jobs/job_catalog_test.dart` (neu)
- Warenlager (`S09`), Lieferfahrrad-Kurier (`4h Flex`, `+15 %` Regenbonus), Growshop-Aushilfe (`S01`, `-5 %` Rabatt) & Gewächshaus-Techniker inkl. Freischaltbedingungen & Tests.

## `ENG-JOB-02` · `P2` · `OPEN` — Optionale Schicht-Pausen-Entscheidung (Überstunde `+25 %` vs. pünktlich heim)
- **Ziel-Dateien:** `lib/core/economy/job_pay_service.dart`, `test/core/economy/job_overtime_test.dart` (neu)
- Deterministische 1×/Schicht-Option für Bonus-Coins bei Überstunde ohne Verletzung der Start-/Endzeit-Invarianten.

## `ENG-QUEST-01` · `P1` · `OPEN` — `SideQuestService` für immer zugängliche Alltags-Sidequests (0 % Weed)
- **Ziel-Dateien:** `lib/core/economy/side_quest_service.dart` (neu), `test/core/economy/side_quest_service_test.dart` (neu)
- Deterministische Auszahlung & Tages-Cap für Pfand-Sortieren, Paket-Tetris, Handwerkerhilfe, Kiosk-Stoßzeit & Hunde-Gassi über `Wallet`.

## `ENG-QUEST-02` · `P1` · `OPEN` — `LuckyEncounterScheduler` für temporäre Glücks-Events (`RealClock` + `SeededRng`)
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

## `WLD-MAP-01` · `P0` · `OPEN` — Alle 15 fertigen `city_map`-Layer live rendern
- **Ziel-Dateien:** `lib/ui/game/city_map_screen.dart`, `test/ui/game/city_map_layers_test.dart` (neu)
- Aktiviert Verkehr, Fußgänger, Radfahrer, Brunnen, Dachdampf, Tag/Nacht & Regen aus `game_assets/runtime/scenes/city_map/` statt nur `city_master.webp`.

## `WLD-UI-01` · `P1` · `OPEN` — `ComicSpeechBubble`-Oneliner (`S01`/`S02`/`S08`) & Tag/Nacht-Licht (`S03`/`S04`)
- **Ziel-Dateien:** `lib/game/world_scene_stages.dart`, `test/game/scene_mood_and_oneliners_test.dart` (neu)
- Kurze humorvolle Oneliner beim Betreten + dezente Tageszeit-/Zeltlicht-Tönung ohne Lesbarkeitsverlust.

## `WLD-UI-02` · `P1` · `OPEN` — `Weedify`-Radio-Mini-Player & Wohnzimmer-Trophäenregal (`S03`)
- **Ziel-Dateien:** `lib/ui/game/grow_room_screen.dart`, `lib/ui/game/world_stage_screen.dart`, `test/ui/game/homebase_props_test.dart` (neu)
- Kleines Radio-Widget (`lib/app/radio_catalog.dart`) und sichtbares Urkunden-/Erfolg-Regal in `S03_wohnzimmer`.

## `WLD-MINI-01` · `P1` · `OPEN` — Minispiel-Overlay + Pfand- & Recycling-Sortier-Run (`S08`/`S10`)
- **Ziel-Dateien:** `lib/ui/minigames/recycling_sort_game.dart` (neu), `test/ui/minigames/recycling_sort_game_test.dart` (neu)
- Wiederverwendbares 30-Sek.-Minispiel-Overlay (immer verfügbar, 0 % Weed, `Coins`-Reward via `SideQuestService`).

## `WLD-MINI-02` · `P1` · `OPEN` — Paket-Tetris (`S09`) & Kiosk-Stoßzeit (`S06`)
- **Ziel-Dateien:** `lib/ui/minigames/packet_stack_game.dart` (neu), `test/ui/minigames/packet_stack_game_test.dart` (neu)
- Kompakte 40–45-Sek.-Alltags-Minispiele für Coins außerhalb der Schicht.

## `WLD-MINI-03` · `P1` · `OPEN` — Temporäre Glücks-Events UI (Hinweis-Pin + Zeitungsrunde / Entlaufener Hund)
- **Ziel-Dateien:** `lib/ui/minigames/lucky_encounter_sheet.dart` (neu), `test/ui/minigames/lucky_encounter_sheet_test.dart` (neu)
- Zeigt den aktiven Szenen-Hinweis-Pin nur im echten Zeit-/Wetterfenster (`LuckyEncounterScheduler`) inkl. Briefkasten-Zielwurf-Minispiel.

## `CHAR-24` · `P0` · `OPEN` — NPC-LOD-Manager & Frame-Cache (`max. 3` gleichzeitige 3D-Figuren/Szene) (`C2`)
- **Ziel-Dateien:** `lib/game/character/npc_lod_manager.dart` (neu), `test/game/character/npc_lod_manager_test.dart` (neu)
- Begrenzt aktive 3D-Figuren pro Szene auf max. `3`, recycelt geladene Modelle sauber und hält Textur-/RAM-Verbrauch stabil.

## `PLANT-01` · `P0` · `OPEN` — Demo- & Diagnose-Sichtprüfung `hero_cannabis_v1.glb` im echten Android-APK (`P1`)
- **Ziel-Dateien:** `test/game/plant_3d_tent_overlay_visibility_test.dart` (neu; lesend `lib/game/plant_3d_tent_overlay.dart`, `lib/game/tent_interior_stage.dart`)
- Verifiziert `demoPlantPreview: true` bei `0/3` Pflanzen sowie echte Render-Pfade für `[ci:android=05_s04_grow_room]`.

## `CHAR-25` · `P1` · `OPEN` — Welle-1-NPC-Batch (`c02` S01, `c06` S02, `c03` S08) (`C3`)
- **Ziel-Dateien:** `.github/workflows/char-kaggle.yml`, `game_assets/runtime/characters/manifest.json` (neu/erweitert)
- Startet nach erfolgreichem `CHAR-15I`-Testrun die Batch-Konvertierung für `c02_handwerker_flanell`, `c06_frau_weste_gartenschere` und `c03_mann_beanie_jeansjacke` (`14–16k` Tris).

## `CHAR-26` · `P1` · `OPEN` — Welle-2-Avatare & Stadt-NPCs (`c04`, `c05`, `c08`, `c09`, `c11`–`c16`; ohne `c10` Katze) (`C3`)
- **Ziel-Dateien:** `docs/implementation/char/CHAR-wave2-batch.md` (neu), `game_assets/runtime/characters/manifest.json`
- Batch-Verarbeitung der restlichen A-Pose-Quellen inkl. Polygon-/Lizenzreport. `c10_katze_orange` bleibt strikt ausgeschlossen vom 22-Bone-Humanoid-Rig.

## `PLANT-02` · `P1` · `OPEN` — 2D-Topf-Anker & Boden-Einbettung für 3 Töpfe im Growzelt (`P3`)
- **Ziel-Dateien:** `lib/game/plant_3d_tent_overlay.dart`, `test/game/plant_pot_anchor_test.dart` (neu)
- Verankert alle 3 Pflanzen-Slots exakt auf den 2D-Töpfen ohne Schweben oder Clipping auf `16:9`-Viewports.

## `PLANT-03` · `P1` · `OPEN` — Stecklings- & Sorten-Morphologie (`Auto` vs. `Photo`, Morph-Targets) (`P3`)
- **Ziel-Dateien:** `lib/game/plant_3d_tent_overlay.dart`, `test/game/plant_morphology_mapping_test.dart` (neu)
- Mappt Wachstumsstadien, `droop`, `taco_curl` und `bud_swell` deterministisch auf `hero_cannabis_v1.glb`-Morph-Targets und Clips.

## `PLANT-04` · `P1` · `OPEN` — 360°-Diagnose-Ansicht & Trichom-Erntecheck im offenen Zelt (`P4`)
- **Ziel-Dateien:** `lib/game/tent_interior_stage.dart`, `test/game/plant_trichome_inspection_test.dart` (neu)
- Ermöglicht Lupen-/360°-Fokus auf die 3D-Pflanze inkl. klarem Reife-Hinweis vor der Ernte.

## `WLD-PLANT-05` · `P0` · `OPEN` — `flutter_scene` 0.25 Android-Technik-Spike für Pflanzen-Baukasten (`V7` B7 / Tor G3)
- **Ziel-Dateien:** `lib/game/plant_3d_tent_overlay.dart`, `docs/architecture/PLANT_3D_TECHNIK_KONZEPT_V7.md`
- Prüft auf Android Instancing/Custom-Shader je Blatt in `flutter_scene: ^0.25.0` vs. Merged-Mesh-Fallback (je Pflanze neu erzeugt bei sichtbaren Änderungen, Wind/Symptome im Shader).

## `CHAR-27` · `P2` · `OPEN` — Gesichts-Blendshapes & Mimik-Trigger für Dialoge (`C4`)
- **Ziel-Dateien:** `lib/game/character/character_expression_controller.dart` (neu), `test/game/character/character_expression_test.dart` (neu)
- Bindet einfache Expressions (`neutral`, `happy`, `thinking`, `warning`) für Shop- & Mentor-Dialoge an das Rig an.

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
- Verifiziert, dass das jeweils freigegebene Charakter-GLB (ohne altes verworfenes `c01_trellis2_v1.glb`) referenziert wird und während des Ladens kein alter Platzhalter blitzt.

## `CHAR-21` · `P2` · `OPEN` — Rig-Pipeline-Doku & Qualitäts-Checkliste für weitere NPCs (`M3`)
- **Ziel-Dateien:** `docs/assets/CHARACTER_PIPELINE_CHECKLIST.md` (neu)
- Kompakte 1-Seiten-Abnahmeliste auf Basis von `CHARACTER_PIPELINE_REVIEW.md`, `CHARACTER_PIPELINE_PARAMETER.md` und `CHARACTER_PIPELINE_ANIMATION_STIL.md` (A-Pose-Input, Polygon-Budget `14–16k` Tris, Video-Abnahme, Lizenz).

## `CHAR-22` · `P2` · `OPEN` — Batch-Report-Formatter für `character_factory` (`M3`)
- **Ziel-Dateien:** `tools/character_factory/format_batch_report.py`, `tools/character_factory/test_format_batch_report.py` (neu)
- Formatiert Multi-Charakter-Pipeline-Läufe als kompakte Markdown-Tabelle inkl. Unit-Tests (ohne GPU).

## Reserve `CONTENT`

## `CNT-QUEST-01` · `P1` · `OPEN` — Datenpaket für 5 immer zugängliche Alltags-Sidequests (DE/EN, `needsReview`)
- **Ziel-Dateien:** `docs/content_review/quests/everyday_sidequests.json` (neu)
- 5 normale Alltags-Sidequests (0 % Weed-Bezug, Texte DE/EN, Minispiel-Typ, Belohnungsbereich, `reviewStatus: needsReview`).

## `CNT-QUEST-02` · `P1` · `OPEN` — Datenpaket für 6 temporäre Glücks-Events (DE/EN, `needsReview`)
- **Ziel-Dateien:** `docs/content_review/quests/lucky_encounters.json` (neu)
- 6 zeit-/orts-/wetterabhängige Glücks-Events (Entlaufener Hund, Regen-Kurier, Straßenmusiker, Flohmarkt, Zeitungsrunde, Einkaufstüten; `needsReview`).

## `CNT-DIALOG-01` · `P2` · `OPEN` — 24 humorvolle Alltags-Oneliner für `S01`/`S02`/`S05`/`S06`/`S08` (DE/EN, `needsReview`)
- **Ziel-Dateien:** `docs/content_review/dialogs/npc_oneliners.json` (neu)
- Kurze, zitierfähige Comic-Sprüche für `ComicSpeechBubble` (DE/EN, `reviewStatus: needsReview`).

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

## Reserve `D3D`

## `D3D-CHAR-02` · `P1` · `OPEN` — `c07_frau_dutt_bomberjacke` mit neuem Vorlagenbild neu bauen & riggen
- **Ziel-Dateien:** `game_assets/runtime/characters/c07/` (neu), `tools/character_factory/rig_image_to_3d_glb.py`
- *Altmodell verworfen (02.01.2027).* Nach `D3D-PIPE-01..03` (`P0`) mit neuem Vorlagenbild neu erzeugen, mit gemessenen Gelenken riggen und als Video abnehmen.

## `D3D-CHAR-03` · `P1` · `OPEN` — Welle-1-NPCs (`c02`, `c06`, `c03`) Cleanup, Face-Projektion & 22-Bone-Rig
- **Ziel-Dateien:** `game_assets/runtime/characters/c02/`, `c06/`, `c03/`
- Roh-GLBs aus Kaggle-Batch lokal in Blender 4.2.21 LTS bereinigen, frontal projizieren (`14–16k` Tris) und Vergleichsblätter für CEO-`REVIEW` erstellen.

## `D3D-PLANT-02` · `P1` · `OPEN` — 3D-Pflanzen-Baukasten Bauteile (100 % CC0, `D-085`: Blätter 3/5/7/9 Finger, 5 Bud-Typen, Atlas)
- **Ziel-Dateien:** `tools/plant_factory/`, `game_assets/runtime/plants/parts/` (neu)
- Nach `PLANT_3D_TECHNIK_KONZEPT_V7.md` (Teil B2): Bauteile inkl. Vertex-Daten & LOD0/LOD1 ausschließlich aus `hemp_bs.blend` (CC0 1.0) + eigener prozeduraler Blender-Geometrie & eigenem Comic-Atlas (**kein CGTrader**, Repo bleibt `PUBLIC`).

## `D3D-CHAR-04` · `P2` · `OPEN` — Welle-2-NPCs (`c04`, `c05`, `c08`, `c09`) Cleanup & Rig-Batch
- **Ziel-Dateien:** `game_assets/runtime/characters/c04/`, `c05/`, `c08/`, `c09/`
- Zweite NPC-Welle nach Abschluss und Abnahme von Welle 1 (neue Vorlagen: `C01` ohne Kopfhörer, `C05` schlichtes Motiv, `C09` ohne Gurte).

## `D3D-PIPE-01` · `P0` · `OPEN` — Kaggle SHA-256- & `request_id`-Prüfung (`F2+F3`)
- **Ziel-Dateien:** `.github/workflows/char-kaggle.yml`, `tools/character_factory/trellis2_infer.py`
- Nach `CHARACTER_PIPELINE_REVIEW.md`: vor Push auf Dataset-Status `ready` warten, `__EXPECTED_SHA__` & `__REQUEST_ID__` injizieren, im Kernel prüfen und in `infer_report.json` beim Abholen verifizieren.

## `D3D-PIPE-02` · `P0` · `OPEN` — Gefährliche Fallbacks entfernen & `targetHeight`/`--yaw-deg` (`F4`)
- **Ziel-Dateien:** `.github/workflows/char-kaggle.yml`, `tools/character_factory/cleanup_and_compare.py`, `tools/character_factory/rig_image_to_3d_glb.py`
- `find_input_image()`-Fallback und Testgesicht-Default ersatzlos streichen (`input_image` Pflicht); `targetHeight` (M ~`1,80 m`, W ~`1,68 m`) und `--yaw-deg` aus der Queue durchreichen.

## `D3D-PIPE-03` · `P0` · `OPEN` — Gesichtsprojektion auf gemeinsamen Maßstab (`F1`) + Unit-Test
- **Ziel-Dateien:** `tools/character_factory/cleanup_and_compare.py`, `tools/character_factory/test_face_projection.py` (neu)
- Crop direkt aus `apose_cutout_rgba.png` über `ppm = (by1 - by0) / (mesh_max_z - mesh_min_z)` und Mesh-Gesichtsgrenzen berechnen; Unit-Test der Koordinatenrechnung.

## `D3D-FACE-02` · `P1` · `OPEN` — Optionales Porträt `faceImage` & Augen-/Mund-Ausrichtung (`2a`)
- **Ziel-Dateien:** `.github/workflows/char-kaggle.yml`, `tools/character_factory/cleanup_and_compare.py`
- Optionales Queue-Feld `faceImage` (mind. 1024 px, frontal); Ausrichtung über Augen-/Mundpunkte statt Körperbox (Rückfall: Cutout-Ausschnitt).

## `D3D-FACE-03` · `P1` · `OPEN` — Kopf-UV-Fläche (2×), weicher Übergang, Dezimier-Schutz & Nahaufnahmen (`2a`)
- **Ziel-Dateien:** `tools/character_factory/cleanup_and_compare.py`, `tools/character_factory/rig_image_to_3d_glb.py`
- Kopf-UV-Inseln vor dem Backen vergrößern (Faktor 2, 1024 vs. 2048 px testen), Rand zu Haaren/Hals ausblenden, Kopf beim Dezimieren schützen, Nahaufnahmen frontal & 3/4 erzeugen.

## `D3D-RIG-01` · `P1` · `OPEN` — Gelenkmessung (2D-Pose), Data-Transfer-Gewichte & starre Teile
- **Ziel-Dateien:** `tools/character_factory/rig_image_to_3d_glb.py`
- Schultern/Hüfte/Masken per 2D-Pose auf dem Cutout messen, UAL-Referenzgewichte per Data Transfer übertragen (Abstandsgewichtung nur Rückfall), Taschen/Brillen (`C02`, `C06`) starr an 1 Knochen binden.

## `D3D-RIG-02` · `P1` · `OPEN` — Workflow-Job `rig-and-validate` mit Gehzyklus-Prüfbildern
- **Ziel-Dateien:** `.github/workflows/char-kaggle.yml`
- Rigging als eigenen Workflow-Job mit automatischen Prüfrenders (Vorderansicht, Seite, Rücken, Hand-Nahaufnahme, Gehzyklus) anhängen.

## `D3D-ANIM-01` · `P1` · `OPEN` — Flüssige Animationen: `make_compatible`, Arm-Twist, Fuß-IK & In-Place-Walk
- **Ziel-Dateien:** `tools/character_factory/rig_image_to_3d_glb.py`
- Quaternion-Vorzeichensprünge mit `make_compatible` beheben, Arm-Verdrehung übertragen, Bodenkontakt per IK backen, Gehen auf der Stelle (`in-place`); Abnahme als **Video** auf dem Gerät.

## `WLD-CHAR-01` · `P1` · `OPEN` — In-Game Übergänge (0,2–0,3 s), Speed-Kopplung & Ruhevarianten
- **Ziel-Dateien:** `lib/game/character/flutter_scene_character_view.dart`
- Clip-Crossfade (`0,2–0,3 s`), Wiedergabetempo an Laufgeschwindigkeit koppeln, 2–3 Ruhevarianten mit versetztem Start, Blinzeln per Texturwechsel.

## `D3D-STYLE-01` · `P1` · `OPEN` — Ganzkörper-Frontprojektion & Farbpaletten-Glättung (`C02`, `C07`)
- **Ziel-Dateien:** `tools/character_factory/cleanup_and_compare.py`
- Saubere Linien der Vorlage per Flächenwinkel auf die ganze Figur projizieren, Rücken farblich angleichen, Doppelprojektion an Armen prüfen, Palette beruhigen.

## `D3D-STYLE-02` · `P1` · `OPEN` — Comic-Shader (`.fmat`), Kontur-Test (`#3B2A20`) & Kontaktschatten
- **Ziel-Dateien:** `game_assets/runtime/characters/`, `lib/game/character/flutter_scene_character_view.dart`
- Comic-Shader analog `plant_comic.fmat` (ohne Glanz, schwache warme Schattenstufe), prüfen ob `flutter_scene` Backface-Culling für Konturhülle erlaubt, FPS/Dreiecke mit 3 Figuren messen.

## `D3D-PARAM-01` · `P2` · `OPEN` — TRELLIS.2 Parameter-Schalter & A/B-Test (`shift=3`, `0.769`/`0.667`, UV-Padding)
- **Ziel-Dateien:** `tools/character_factory/trellis2_infer.py`
- Nach `CHARACTER_PIPELINE_PARAMETER.md`: alle Schalter mit aktuellem Stand als Standard einbauen, A/B-Läufe mit gleichem Bild & Seed durchführen; Wechsel erst nach CEO-Sichtabnahme.

## `D3D-BATCH-01` · `P2` · `OPEN` — 3 Seeds, Batch-Liste, `~/.u2net`-Cache, Version-Pins & Modul-Refactor
- **Ziel-Dateien:** `.github/workflows/char-kaggle.yml`, `tools/character_factory/`
- Mehrere Figuren & 3 Seeds je Kernel-Start, `rembg`-Cache, feste Paketversionen, eingebettete YAML-/`exec()`-Python-Blöcke in testbare Module auslagern; DINOv3-Lizenz prüfen.

## `D3D-QUAD-01` · `P2` · `OPEN` — Queue-Feld `bodyType: "quadruped"` & Abbruch im Humanoid-Rig
- **Ziel-Dateien:** `.github/workflows/char-kaggle.yml`, `tools/character_factory/rig_image_to_3d_glb.py`
- Erlaubt saubere Trennung von Humanoids und Vierbeinern (`C10` Katze); Humanoid-Rig bricht bei `bodyType: "quadruped"` explizit ab.

## `D3D-QUAD-02` · `P2` · `OPEN` — `C10` Katzen-Rig (~25 Knochen, `0,28 m`) & CC0-/Keyframe-Clips
- **Ziel-Dateien:** `tools/character_factory/rig_quadruped.py` (neu), `game_assets/runtime/characters/c10/`
- Wartet auf neues 3/4-Seitenansichts-Vorlagenbild (alle 4 Beine + Schwanz frei); Clips: Atmen, Schwanzschwingen, Ohrzucken, Sitzen, Schlafen, Gehen, Strecken, Putzen.

