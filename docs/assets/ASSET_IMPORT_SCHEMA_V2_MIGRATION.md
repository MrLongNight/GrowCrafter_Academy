# Asset-Import Schema-v2 / Key-Migration – 14.12.2026

## Umfang

- Direkter Commit auf `main`; kein Pull Request.
- Keine Bild-, Audio- oder sonstigen Binärdateien geändert.
- Keine lokale Testausführung und kein GitHub-Actions-Workflow gestartet.
- Die vorhandenen Growshop- und Wohnzimmer-Manifeste sowie ihre Guides enthalten bereits Schema-v2-Daten und gekennzeichnete `growcrafter-directives`-Blöcke.
- Geprüfter Datenbestand: 23 Growshop- und 35 Wohnzimmer-Assets; alle 3 Growshop- und 12 Wohnzimmer-Row-Group-Loops haben ein passendes Layout und die erwartete Sequenzanzahl. Alle vorhandenen Markdown-Direktiven konnten einem Manifest-Asset zugeordnet werden; im geprüften Bestand wurden keine JSON/Markdown-Wertkonflikte festgestellt.

## Geänderte Bereiche

- `tool/assets/scene_spec.py`: Manifest/Markdown-Auflösung, Feldpriorität, Konflikterkennung, Waiver-Validierung, Sequenz-Kardinalität, Legacy-Mapping-Konflikte und Warnungen für nicht zugeordnete Direktiven.
- `tool/assets/import_scene_documents.py`: Mapping-Audit, Batch-Merge, Replacement-Lineage und Importreport mit ungenutzten Manifest-Einträgen, verwaisten Mapping-Quellen und ungelösten `replaces_N`-Referenzen.
- `tool/assets/process_game_assets.py`: effektive aufgelöste Metadaten, Layer-Prüfung, sichere Metadata-only-Aktualisierung und strengere Key-/QA-Behandlung.
- `tool/assets/plan_game_assets.py`: inkrementelle Hashes für Render- und Integrationsdaten; Custom-Directives fließen in den Integrationshash ein. Processor-Version: `2.2.0`.
- `tool/assets/approve.py`: Asset-Selektor findet auch gruppierte Loop-Frames.
- `tool/assets/process_audio.py`: Audio-Processing mit eigenem SHA-/Parameterledger, selektiven Asset-Selektoren und strukturiertem QA-Ergebnis.
- `tool/assets/sync_ok_to_runtime.py`: Runtime-Manifest übernimmt effektive Sequenz-, Blend-, Layer-, Background- und Anchor-Werte auch bei expliziten Manifest-Nullwerten.
- `tool/assets/asset_selection.py`: mehrdeutige reine Assetnamen über mehrere Szenen werden abgewiesen.
- `tool/assets/requirements.txt`: Python-3.12-Abhängigkeiten fest gepinnt.
- `.github/workflows/process-game-assets.yml`: getrennte Jobs `plan`, `process` und `publish` mit Artefaktübergabe und abschließendem Gate.
- Regressionstests in `tool/assets/test_*.py`; Dokumentation in `docs/assets/ASSET_SPEC.md`.

## Chroma-Key-Migration

Die Manifest- und Indexwerte wurden nach Ergänzung der Kompatibilitätsprüfung auf `magenta_#FF00FE` vereinheitlicht. Der Keyer unterstützt weiterhin `magenta_#FF00FF`; beide Werte werden explizit getestet. Der erkannte Quell-Key wird gegen den deklarierten Key geprüft. Fehlender erwarteter Key führt zum Fehler.

## Assets, die beim nächsten Plan-Lauf neu gerendert werden müssen

Im Repository liegen derzeit **91** Bildquellen mit `_NEW`-Suffix, aber noch kein `game_assets/_state/processed_sources.json`. Nach einem erfolgreichen Validator-Lauf behandelt der erste Plan alle diese Quellen als unledgered. Davon haben **39** zusätzlich eine geänderte Manifest-Hintergrundfarbe; die übrigen **52** sind Ledger-Erstbaseline. **Der aktuelle Validator blockiert jedoch noch vor dem Plan:** `growshop_equipment_catalog__grid3x3` und `growshop_equipment_catalog__grid4x4` kollidieren beim Ausgabestamm mit unterschiedlichen Rastermaßen; im aktuell committed Repository-Mapping fehlt außerdem ein Eintrag für die 4×4-Quelle (der Drive-Sidecar kann diesen beim Lauf ergänzen). Bis diese fachliche Kollision ausdrücklich aufgelöst ist, startet keine Bildverarbeitung. Die Bildverarbeitung wurde in dieser Migration nicht ausgeführt.

- `game_assets/scenes/_shared/l2_dynamic/bicycle_courier__loop2x2__l_NEW.jpg` — Ledger-Erstbaseline
- `game_assets/scenes/_shared/l2_dynamic/car_green__loop2x2__m_NEW.jpg` — Ledger-Erstbaseline
- `game_assets/scenes/_shared/l2_dynamic/delivery_van__loop2x2__m_NEW.jpg` — Ledger-Erstbaseline
- `game_assets/scenes/_shared/l2_dynamic/dog_walker__loop3x2__l_NEW.jpg` — Ledger-Erstbaseline
- `game_assets/scenes/_shared/l2_dynamic/pedestrian_shopping_bag__loop3x2__l_NEW.jpg` — Ledger-Erstbaseline
- `game_assets/scenes/_shared/l2_dynamic/plant_cart_pedestrian__loop3x2__l_NEW.jpg` — Ledger-Erstbaseline
- `game_assets/scenes/_shared/l2_dynamic/scooter_rider__loop2x2__l_NEW.jpg` — Ledger-Erstbaseline
- `game_assets/scenes/_shared/l2_dynamic/skateboarder__loop3x2__l_NEW.jpg` — Ledger-Erstbaseline
- `game_assets/scenes/S01_growshop/l1_base/cleanplate__full__raw_NEW.jpg` — Ledger-Erstbaseline
- `game_assets/scenes/S01_growshop/l2_dynamic/animated_props__loop4x4__s_NEW.jpg` — **Key-Farbmigration #FF00FE**
- `game_assets/scenes/S01_growshop/l2_dynamic/customer_hoodie_browse__loop4x1__l_NEW.jpg` — **Key-Farbmigration #FF00FE**
- `game_assets/scenes/S01_growshop/l2_dynamic/customer_tote_browse__loop4x1__l_NEW.jpg` — **Key-Farbmigration #FF00FE**
- `game_assets/scenes/S01_growshop/l2_dynamic/growshop_counter_props__grid4x3__s_NEW.jpg` — Ledger-Erstbaseline
- `game_assets/scenes/S01_growshop/l2_dynamic/growshop_drinks__grid5x4__xs_NEW.jpg` — Ledger-Erstbaseline
- `game_assets/scenes/S01_growshop/l2_dynamic/growshop_equipment_action_loops__loop4x3__s_NEW.jpg` — **Key-Farbmigration #FF00FE**
- `game_assets/scenes/S01_growshop/l2_dynamic/growshop_equipment_catalog__grid3x3__s_NEW.jpg` — Ledger-Erstbaseline
- `game_assets/scenes/S01_growshop/l2_dynamic/growshop_equipment_catalog__grid4x4__s_NEW.jpg` — Ledger-Erstbaseline
- `game_assets/scenes/S01_growshop/l2_dynamic/growshop_equipment_props__grid4x4__s_NEW.jpg` — Ledger-Erstbaseline
- `game_assets/scenes/S01_growshop/l2_dynamic/growshop_knowledge_posters__grid4x3__m_NEW.jpg` — Ledger-Erstbaseline
- `game_assets/scenes/S01_growshop/l2_dynamic/growshop_small_props__grid5x4__s_NEW.jpg` — Ledger-Erstbaseline
- `game_assets/scenes/S01_growshop/l2_dynamic/growshop_supply_props__grid3x2__m_NEW.jpg` — Ledger-Erstbaseline
- `game_assets/scenes/S01_growshop/l2_dynamic/shop_cat_action_variants__grid4x4__s_NEW.jpg` — Ledger-Erstbaseline
- `game_assets/scenes/S01_growshop/l2_dynamic/shop_cat_poses__grid4x3__s_NEW.jpg` — Ledger-Erstbaseline
- `game_assets/scenes/S01_growshop/l2_dynamic/shop_cat_sleep_variants__grid4x4__s_NEW.jpg` — Ledger-Erstbaseline
- `game_assets/scenes/S01_growshop/l2_dynamic/shop_customers_interactions__grid3x1__l_NEW.jpg` — Ledger-Erstbaseline
- `game_assets/scenes/S01_growshop/l2_dynamic/shop_customers_variants__grid3x1__l_NEW.jpg` — Ledger-Erstbaseline
- `game_assets/scenes/S01_growshop/l2_dynamic/shopkeeper_clipboard__loop4x1__l_NEW.jpg` — **Key-Farbmigration #FF00FE**
- `game_assets/scenes/S01_growshop/l2_dynamic/shopkeeper_gesture_variants__grid3x1__l_NEW.jpg` — Ledger-Erstbaseline
- `game_assets/scenes/S01_growshop/l2_dynamic/shopkeeper_idle__loop4x1__l_NEW.jpg` — **Key-Farbmigration #FF00FE**
- `game_assets/scenes/S01_growshop/l2_dynamic/shopkeeper_pose_variants__grid3x1__l_NEW.jpg` — Ledger-Erstbaseline
- `game_assets/scenes/S01_growshop/l2_dynamic/shopkeeper_talk__loop4x1__l_NEW.jpg` — **Key-Farbmigration #FF00FE**
- `game_assets/scenes/S01_growshop/l2_dynamic/shopkeeper_upper_explain__loop4x2__l_NEW.jpg` — **Key-Farbmigration #FF00FE**
- `game_assets/scenes/S01_growshop/l2_dynamic/shopkeeper_upper_idle__loop4x2__l_NEW.jpg` — **Key-Farbmigration #FF00FE**
- `game_assets/scenes/S01_growshop/l2_dynamic/shopkeeper_upper_react__loop4x2__l_NEW.jpg` — **Key-Farbmigration #FF00FE**
- `game_assets/scenes/S01_growshop/l2_dynamic/shopkeeper_upper_talk__loop4x2__l_NEW.jpg` — **Key-Farbmigration #FF00FE**
- `game_assets/scenes/S01_growshop/l2_dynamic/shopkeeper_wave__loop4x1__l_NEW.jpg` — **Key-Farbmigration #FF00FE**
- `game_assets/scenes/S01_growshop/l3_occlusion/door_security__loop4x3__xl_NEW.jpg` — **Key-Farbmigration #FF00FE**
- `game_assets/scenes/S01_growshop/l4_fx_light/lights_ceiling_disco_a__full__raw_NEW.jpg` — Ledger-Erstbaseline
- `game_assets/scenes/S01_growshop/l4_fx_light/lights_ceiling_disco_b__full__raw_NEW.jpg` — Ledger-Erstbaseline
- `game_assets/scenes/S01_growshop/l4_fx_light/lights_ceiling_white__full__raw_NEW.jpg` — Ledger-Erstbaseline
- `game_assets/scenes/S01_growshop/l4_fx_light/tent_magenta_flare_a__full__raw_NEW.jpg` — Ledger-Erstbaseline
- `game_assets/scenes/S01_growshop/l4_fx_light/tent_magenta_flare_b__full__raw_NEW.jpg` — Ledger-Erstbaseline
- `game_assets/scenes/S01_growshop/l4_fx_light/tent_magenta_glow__full__raw_NEW.jpg` — Ledger-Erstbaseline
- `game_assets/scenes/S01_growshop/l4_fx_light/window_rain_streaks__full__raw_NEW.jpg` — Ledger-Erstbaseline
- `game_assets/scenes/S01_growshop/l4_fx_light/window_rain_streaks_b__full__raw_NEW.jpg` — Ledger-Erstbaseline
- `game_assets/scenes/S01_growshop/l4_fx_light/window_rain_streaks_c__full__raw_NEW.jpg` — Ledger-Erstbaseline
- `game_assets/scenes/S01_growshop/l4_fx_light/window_snow_a__full__raw_NEW.jpg` — Ledger-Erstbaseline
- `game_assets/scenes/S01_growshop/l4_fx_light/window_snow_b__full__raw_NEW.jpg` — Ledger-Erstbaseline
- `game_assets/scenes/S01_growshop/l4_fx_light/window_sunbeams__full__raw_NEW.jpg` — Ledger-Erstbaseline
- `game_assets/scenes/S01_growshop/l4_fx_light/window_sunbeams_b__full__raw_NEW.jpg` — Ledger-Erstbaseline
- `game_assets/scenes/S01_growshop/l4_fx_light/window_sunbeams_c__full__raw_NEW.jpg` — Ledger-Erstbaseline
- `game_assets/scenes/S06_stadtstrasse_01/l1_base/S06_stadtstrasse_01__full__raw_NEW.jpg` — Ledger-Erstbaseline
- `game_assets/scenes/S06_stadtstrasse_01/l1_base/S06_stadtstrasse_01_abend__full__raw_NEW.jpg` — Ledger-Erstbaseline
- `game_assets/scenes/S06_stadtstrasse_01/l1_base/S06_stadtstrasse_01_nacht__full__raw_NEW.jpg` — Ledger-Erstbaseline
- `game_assets/scenes/S06_stadtstrasse_01/l1_base/S06_stadtstrasse_01_regen__full__raw_NEW.jpg` — Ledger-Erstbaseline
- `game_assets/scenes/S03_wohnzimmer/l0_behind/window_view_day__full__raw_NEW.jpg` — Ledger-Erstbaseline
- `game_assets/scenes/S03_wohnzimmer/l0_behind/window_view_night__full__raw_NEW.jpg` — Ledger-Erstbaseline
- `game_assets/scenes/S03_wohnzimmer/l1_base/cleanplate__full__raw_NEW.jpg` — Ledger-Erstbaseline
- `game_assets/scenes/S03_wohnzimmer/l1_base/opposite_view__full__raw_NEW.jpg` — Ledger-Erstbaseline
- `game_assets/scenes/S03_wohnzimmer/l2_dynamic/ai_robot_actions_a__loop5x2__l_NEW.jpg` — **Key-Farbmigration #FF00FE**
- `game_assets/scenes/S03_wohnzimmer/l2_dynamic/ai_robot_actions_b__loop5x2__l_NEW.jpg` — **Key-Farbmigration #FF00FE**
- `game_assets/scenes/S03_wohnzimmer/l2_dynamic/anim_curtains_tea__loop4x2__s_NEW.jpg` — **Key-Farbmigration #FF00FE**
- `game_assets/scenes/S03_wohnzimmer/l2_dynamic/anim_fan_ceiling__loop4x2__m_NEW.jpg` — **Key-Farbmigration #FF00FE**
- `game_assets/scenes/S03_wohnzimmer/l2_dynamic/anim_plant_clock__loop4x2__s_NEW.jpg` — **Key-Farbmigration #FF00FE**
- `game_assets/scenes/S03_wohnzimmer/l2_dynamic/anim_window_street__loop4x2__m_NEW.jpg` — **Key-Farbmigration #FF00FE**
- `game_assets/scenes/S03_wohnzimmer/l2_dynamic/battery_phone_notif__loop5x4__xs_NEW.jpg` — **Key-Farbmigration #FF00FE**
- `game_assets/scenes/S03_wohnzimmer/l2_dynamic/decor_posters_s__grid3x2__s_NEW.jpg` — **Key-Farbmigration #FF00FE**
- `game_assets/scenes/S03_wohnzimmer/l2_dynamic/designer_ceiling_lamps__grid2x2__m_NEW.jpg` — **Key-Farbmigration #FF00FE**
- `game_assets/scenes/S03_wohnzimmer/l2_dynamic/designer_ceiling_lamps_colors__grid2x2__m_NEW.jpg` — **Key-Farbmigration #FF00FE**
- `game_assets/scenes/S03_wohnzimmer/l2_dynamic/designer_floor_lamps__grid6x2__l_NEW.jpg` — **Key-Farbmigration #FF00FE**
- `game_assets/scenes/S03_wohnzimmer/l2_dynamic/furniture_main__grid2x2__xl_NEW.jpg` — **Key-Farbmigration #FF00FE**
- `game_assets/scenes/S03_wohnzimmer/l2_dynamic/home_swap_props__grid4x3__xs_NEW.jpg` — **Key-Farbmigration #FF00FE**
- `game_assets/scenes/S03_wohnzimmer/l2_dynamic/houseplants_set__grid3x2__m_NEW.jpg` — **Key-Farbmigration #FF00FE**
- `game_assets/scenes/S03_wohnzimmer/l2_dynamic/robot_humidifier_zombie__loop5x3__m_NEW.jpg` — **Key-Farbmigration #FF00FE**
- `game_assets/scenes/S03_wohnzimmer/l2_dynamic/room_props_m__grid4x4__m_NEW.jpg` — **Key-Farbmigration #FF00FE**
- `game_assets/scenes/S03_wohnzimmer/l2_dynamic/tech_clock_props__grid4x3__xs_NEW.jpg` — **Key-Farbmigration #FF00FE**
- `game_assets/scenes/S03_wohnzimmer/l2_dynamic/tv_boot_langdumm__loop4x3__m_NEW.jpg` — **Key-Farbmigration #FF00FE**
- `game_assets/scenes/S03_wohnzimmer/l2_dynamic/tv_content_loops__loop4x3__m_NEW.jpg` — **Key-Farbmigration #FF00FE**
- `game_assets/scenes/S03_wohnzimmer/l2_dynamic/tv_content_loops_b__loop4x3__m_NEW.jpg` — **Key-Farbmigration #FF00FE**
- `game_assets/scenes/S03_wohnzimmer/l2_dynamic/tv_content_loops_c__loop4x3__m_NEW.jpg` — **Key-Farbmigration #FF00FE**
- `game_assets/scenes/S03_wohnzimmer/l2_dynamic/tv_content_loops_d__loop4x3__m_NEW.jpg` — **Key-Farbmigration #FF00FE**
- `game_assets/scenes/S03_wohnzimmer/l2_dynamic/tv_fireplace_caribbean__loop4x3__m_NEW.jpg` — **Key-Farbmigration #FF00FE**
- `game_assets/scenes/S03_wohnzimmer/l2_dynamic/tv_motorized__grid2x1__l_NEW.jpg` — **Key-Farbmigration #FF00FE**
- `game_assets/scenes/S03_wohnzimmer/l2_dynamic/tv_news_weather__loop4x3__m_NEW.jpg` — **Key-Farbmigration #FF00FE**
- `game_assets/scenes/S03_wohnzimmer/l2_dynamic/tv_ring_jumpscare__loop4x3__m_NEW.jpg` — **Key-Farbmigration #FF00FE**
- `game_assets/scenes/S03_wohnzimmer/l4_fx_light/ambient_lila_blau_pink__full__raw_NEW.jpg` — Ledger-Erstbaseline
- `game_assets/scenes/S03_wohnzimmer/l4_fx_light/lights_room_on__full__raw_NEW.jpg` — Ledger-Erstbaseline
- `game_assets/scenes/S03_wohnzimmer/l4_fx_light/sunbeams_day__full__raw_NEW.jpg` — Ledger-Erstbaseline
- `game_assets/scenes/S03_wohnzimmer/l4_fx_light/sunbeams_golden_hour__full__raw_NEW.jpg` — Ledger-Erstbaseline
- `game_assets/scenes/S03_wohnzimmer/l4_fx_light/tv_and_window_glow__full__raw_NEW.jpg` — Ledger-Erstbaseline
- `game_assets/sprites/equipment/grow_tent__grid2x1__xl_NEW.jpg` — Ledger-Erstbaseline

**Gesamt: 91 Bildquellen; davon 39 mit Key-Farbmigration und 52 Ledger-Erstbaseline.**

Für 45 vorhandene Audioquellen liegen QA-Ausgabedateien und Audio-Metadatensätze vor. Der neue Audio-Ledger übernimmt einen Datensatz nur dann als Legacy-Baseline, wenn die gespeicherte Ausgabe-SHA-256 mit der tatsächlichen QA/OK-Datei übereinstimmt; dabei wird ausdrücklich vermerkt, dass die historische Quell-Provenienz nicht rückwirkend beweisbar ist.

## Bekannte Restrisiken / nächste Prüfpunkte

1. Die Unit-Tests wurden ergänzt, aber in dieser Arbeitsphase nicht ausgeführt. Vor Freigabe ist der vollständige Befehl `python -m unittest discover -s tool/assets -p 'test_*.py'` erforderlich.
2. Die drei Workflow-Jobs und die Artefaktübergabe sind implementiert, aber nicht durch einen Actions-Lauf validiert.
3. Bei `replaces_N` kann `superseded_by` nur gesetzt werden, wenn der referenzierte alte Index-Datensatz tatsächlich im Szenenindex existiert. Andernfalls bleibt die Referenz erhalten und wird im Importreport als ungelöst ausgewiesen; es wird kein alter Assetname geraten.
4. Bei Rebase-Konflikten ausschließlich in generierten QA-/Metadaten-Dateien werden die nicht-generierten Quelländerungen auf den neuesten `main`-Stand angewendet, anschließend werden Tests, Validator, Plan und Processing erneut ausgeführt. Es gibt noch keinen unabhängigen vollständigen Rebuild sämtlicher `assets_meta.json`-/`QA_REPORT.md`-Dateien ausschließlich aus Ledger und Per-Asset-Records; unbekannte Konflikte werden sicher abgebrochen.
5. Die Audioverarbeitung nutzt ebenfalls `game_assets/_state/processed_sources.json` mit eigenem `audio-*`-Processor-Tag, SHA-256, Parameterhash und Output-Prüfung. Audio-QA-FAILs werden bei unveränderter Quelle erneut versucht und über `audio_process_result.json` in das abschließende Publish-Gate eingespeist. Bild- und Audioprozessor teilen denselben Ledger; getrennte Processor-Tags verhindern gegenseitige Invalidierung.
6. Die geänderten Manifeste/Indizes sind bereits auf `#FF00FE` umgestellt; bestehende `assets_meta.json`-Einträge und QA-Ausgaben werden erst durch die oben gelistete selektive Neuverarbeitung aktualisiert.
7. Blockierender Repo-Befund: `growshop_equipment_catalog__grid3x3` und `growshop_equipment_catalog__grid4x4` erzeugen denselben Asset-Ausgabestamm bei unterschiedlichen Grid-Spezifikationen; für die 4×4-Quelle fehlt im committed Repository-Mapping derzeit ein Eintrag; der Drive-Sidecar kann ihn zur Laufzeit ergänzen. Das wird absichtlich nicht automatisch umbenannt oder überschrieben. Vor dem nächsten erfolgreichen Plan-Lauf ist eine explizite Entscheidung über Zielname/Zuordnung nötig.
