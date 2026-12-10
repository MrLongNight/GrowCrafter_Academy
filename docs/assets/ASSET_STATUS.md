# MVP Asset-Status – GrowCrafter Academy

Stand: 10.12.2026 · Inventar aus dem aktuellen Repository-Baum und Manifest.

Dieser Tracker unterscheidet Datei-Vollständigkeit, technische Verarbeitung, rechtliche Prüfung und visuelle Freigabe. Ein Dateiname mit `_final.png` bedeutet ausschließlich das vorgesehene Runtime-Exportformat. Es ist **keine** rechtliche, technische oder visuelle Endfreigabe.

## Gesamtfortschritt

| Kennzahl | Stand |
|---|---:|
| Laufzeit-PNGs in `assets/sprites/**` und `assets/ui/**` | **134** |
| Quell-/Master-PNGs in `assets/source/generated/**` | **47** |
| Draft-PNGs in `assets/draft/**` | **77** |
| PNG-Dateien im gesamten Repository | **263** (258 Spielgrafiken + 5 Android-Launcher-Icons) |
| Manifest-Einträge | **220** |
| Manifest-Dateipfade mit vorhandener Datei | **218 / 220** |
| Absichtlich fehlende verworfene Dateien | **2** |
| Manifest-Status `draft` | **218** |
| Manifest-Status `rejected` | **2** |
| Manifest-Status `approved` | **0** |
| `licenseVerified: true` | **0 / 220** |
| Visuell final freigegeben | **0** |
| Aktive Pflanzenkörper | **0** |

## Laufzeit-Assets nach Kategorie

| Kategorie | PNG-Dateien | Sichtprüfung |
|---|---:|---|
| Equipment | 65 | Offen |
| Pflanzenkörper aktiv | 0 | Offen |
| Pflanzengefäße (leer/gefüllt) | 20 | Offen |
| Ernte-Props | 4 | Offen |
| UI-Icons | 12 | Offen |
| Gegenstände | 4 | Offen |
| Shop-Kategorien | 7 | Offen |
| Shop-Porträts | 3 | Offen |
| Samenbank-Symbole | 3 | Offen |
| Kurs-Icons | 8 | Offen |
| Job-Props | 3 | Offen |
| Entsorgung | 3 | Offen |
| Wohnung/Zelt | 2 | Offen |
| **Gesamt** | **134** | **Offen** |

### Pflanzen-Neuaufbau

| Asset-Gruppe | Stand |
|---|---:|
| Gesunde Pflanzenphasen im Runtime-Ordner | **0** |
| Referenzbasierte Mangel-/Krankheitszustände im Runtime-Ordner | **0** |
| Leere und mit Medium gefüllte Gefäße | **20** |
| Nachernte-Props | **4** |

Die früheren Pflanzenphasen und Zustandsvarianten liegen als Draft-Altbestand unter `assets/draft/pflanzen/altbestand/`. Sie sind keine aktiven Spielgrafiken. Die Gefäße sind separat vorhanden; sie ersetzen keine Pflanzenkörper.

### Lizenz- und Freigabe-Gate

Alle 220 Manifest-Einträge sind explizit mit `licenseVerified: false` markiert. Das bleibt so, bis Herkunft und Lizenzbeleg geprüft und dokumentiert sind. Für Game Asset Studio/NebulaCafe ist die Rechtebestätigung durch den Projektverantwortlichen zusätzlich offen. Visuelle Freigabe bleibt eine separate Aufgabe; aktuell sind **0** Assets als `approved` eingetragen.

## Status-Legende

- **Laufzeit-PNG:** Datei unter `assets/sprites/` oder `assets/ui/`.
- **Quell-/Master-PNG:** Original/Arbeitsquelle unter `assets/source/generated/`.
- **Draft-PNG:** noch nicht für Runtime vorgesehener oder verworfener Bildbestand unter `assets/draft/`.
- **Technisch verarbeitet:** Pipeline-/Alpha-Prüfung wurde für genau diese Datei nachgewiesen.
- **Lizenz bestätigt:** `licenseVerified: true` mit nachvollziehbarem Lizenzbeleg.
- **Visuell freigegeben:** Manifest-Status `approved` nach Sichtprüfung. Nicht automatisch aus `_final.png` ableiten.

## Vollständige Einzelübersicht

| Asset-ID | Kategorie | Datei im Repo | Quelle | Dateityp | Datei-Status | Manifest-Status | Lizenz bestätigt |
|---|---|---|---|---|---|---|---|
| `grow_tent_closed` | Wohnung/Zelt | `assets/sprites/wohnung/wohnung_zelt_geschlossen_final.png` | user_uploaded_transparent_png | Laufzeit-PNG | im Repo | draft | Nein |
| `grow_tent_open` | Wohnung/Zelt | `assets/sprites/wohnung/wohnung_zelt_offen_final.png` | user_uploaded_transparent_png | Laufzeit-PNG | im Repo | draft | Nein |
| `game_status_icon_master_sheet` | Draft-Altbestand | `assets/draft/legacy/game_status_icon_master_sheet_draft.png` | chatgpt | Draft-PNG | im Repo | draft | Nein |
| `thermo_hygrometer_background_removal_test` | Draft-Altbestand | `assets/draft/legacy/thermo_hygrometer_background_removal_test_draft.png` | game_asset_studio | Draft-PNG | im Repo | draft | Nein |
| `led_lampe_shop` | Equipment | `assets/sprites/equipment/led_lampe/equip_led_lampe_shop_final.png` | game_asset_studio | Laufzeit-PNG | im Repo | draft | Nein |
| `led_lampe_ingame_off` | Equipment | `assets/sprites/equipment/led_lampe/equip_led_lampe_ingame_off_final.png` | game_asset_studio | Laufzeit-PNG | im Repo | draft | Nein |
| `led_lampe_ingame_on` | Equipment | `assets/sprites/equipment/led_lampe/equip_led_lampe_ingame_on_final.png` | game_asset_studio | Laufzeit-PNG | im Repo | draft | Nein |
| `abluftventilator_shop` | Equipment | `assets/sprites/equipment/abluftventilator/equip_abluftventilator_shop_final.png` | game_asset_studio | Laufzeit-PNG | im Repo | draft | Nein |
| `aktivkohlefilter_shop` | Equipment | `assets/sprites/equipment/aktivkohlefilter/equip_aktivkohlefilter_shop_final.png` | game_asset_studio | Laufzeit-PNG | im Repo | draft | Nein |
| `umluftventilator_shop` | Equipment | `assets/sprites/equipment/umluftventilator/equip_umluftventilator_shop_final.png` | game_asset_studio | Laufzeit-PNG | im Repo | draft | Nein |
| `umluftventilator_ingame_base` | Equipment | `assets/sprites/equipment/umluftventilator/equip_umluftventilator_ingame_base_final.png` | game_asset_studio | Laufzeit-PNG | im Repo | draft | Nein |
| `equip_umluftventilator_anim_01` | Equipment | `assets/sprites/equipment/umluftventilator/equip_umluftventilator_anim_01_final.png` | game_asset_studio | Laufzeit-PNG | im Repo | draft | Nein |
| `equip_umluftventilator_anim_02` | Equipment | `assets/sprites/equipment/umluftventilator/equip_umluftventilator_anim_02_final.png` | game_asset_studio | Laufzeit-PNG | im Repo | draft | Nein |
| `equip_umluftventilator_anim_03` | Equipment | `assets/sprites/equipment/umluftventilator/equip_umluftventilator_anim_03_final.png` | game_asset_studio | Laufzeit-PNG | im Repo | draft | Nein |
| `equip_umluftventilator_anim_04` | Equipment | `assets/sprites/equipment/umluftventilator/equip_umluftventilator_anim_04_final.png` | game_asset_studio | Laufzeit-PNG | im Repo | draft | Nein |
| `equip_umluftventilator_anim_05` | Equipment | `assets/sprites/equipment/umluftventilator/equip_umluftventilator_anim_05_final.png` | game_asset_studio | Laufzeit-PNG | im Repo | draft | Nein |
| `equip_umluftventilator_anim_06` | Equipment | `assets/sprites/equipment/umluftventilator/equip_umluftventilator_anim_06_final.png` | game_asset_studio | Laufzeit-PNG | im Repo | draft | Nein |
| `equip_umluftventilator_anim_07` | Equipment | `assets/sprites/equipment/umluftventilator/equip_umluftventilator_anim_07_final.png` | game_asset_studio | Laufzeit-PNG | entfernt (verworfen) | rejected | Nein |
| `equip_umluftventilator_anim_08` | Equipment | `assets/sprites/equipment/umluftventilator/equip_umluftventilator_anim_08_final.png` | game_asset_studio | Laufzeit-PNG | entfernt (verworfen) | rejected | Nein |
| `flexschlauch_shop` | Equipment | `assets/sprites/equipment/flexschlauch/equip_flexschlauch_shop_final.png` | game_asset_studio | Laufzeit-PNG | im Repo | draft | Nein |
| `flexschlauch_ingame` | Equipment | `assets/sprites/equipment/flexschlauch/equip_flexschlauch_ingame_final.png` | game_asset_studio | Laufzeit-PNG | im Repo | draft | Nein |
| `gegenstaende_master_sheet` | Quell-/Masterbilder | `assets/source/generated/gegenstaende/master_sheet.png` | game_asset_studio | Quell-/Master-PNG | im Repo | draft | Nein |
| `gegenstand_buch_lernen` | Gegenstände | `assets/sprites/gegenstaende/gegenstand_buch_lernen_final.png` | game_asset_studio | Laufzeit-PNG | im Repo | draft | Nein |
| `gegenstand_stern_voll` | Gegenstände | `assets/sprites/gegenstaende/gegenstand_stern_voll_final.png` | game_asset_studio | Laufzeit-PNG | im Repo | draft | Nein |
| `gegenstand_stern_leer` | Gegenstände | `assets/sprites/gegenstaende/gegenstand_stern_leer_final.png` | game_asset_studio | Laufzeit-PNG | im Repo | draft | Nein |
| `gegenstand_buero_klemmbrett` | Gegenstände | `assets/sprites/gegenstaende/gegenstand_buero_klemmbrett_final.png` | game_asset_studio | Laufzeit-PNG | im Repo | draft | Nein |
| `ui_status_icons_master_sheet` | Quell-/Masterbilder | `assets/source/generated/ui/status_icons_master_sheet.png` | game_asset_studio | Quell-/Master-PNG | im Repo | draft | Nein |
| `ui_icon_wasser` | UI-Icons | `assets/ui/icons/ui_icon_wasser_final.png` | game_asset_studio | Laufzeit-PNG | im Repo | draft | Nein |
| `ui_icon_naehrstoffe` | UI-Icons | `assets/ui/icons/ui_icon_naehrstoffe_final.png` | game_asset_studio | Laufzeit-PNG | im Repo | draft | Nein |
| `ui_icon_licht` | UI-Icons | `assets/ui/icons/ui_icon_licht_final.png` | game_asset_studio | Laufzeit-PNG | im Repo | draft | Nein |
| `ui_icon_temperatur` | UI-Icons | `assets/ui/icons/ui_icon_temperatur_final.png` | game_asset_studio | Laufzeit-PNG | im Repo | draft | Nein |
| `ui_icon_luftfeuchte` | UI-Icons | `assets/ui/icons/ui_icon_luftfeuchte_final.png` | game_asset_studio | Laufzeit-PNG | im Repo | draft | Nein |
| `ui_icon_gesundheit` | UI-Icons | `assets/ui/icons/ui_icon_gesundheit_final.png` | game_asset_studio | Laufzeit-PNG | im Repo | draft | Nein |
| `ui_icon_stress` | UI-Icons | `assets/ui/icons/ui_icon_stress_final.png` | game_asset_studio | Laufzeit-PNG | im Repo | draft | Nein |
| `ui_icon_coin` | UI-Icons | `assets/ui/icons/ui_icon_coin_final.png` | game_asset_studio | Laufzeit-PNG | im Repo | draft | Nein |
| `ui_icon_pruefung` | UI-Icons | `assets/ui/icons/ui_icon_pruefung_final.png` | game_asset_studio | Laufzeit-PNG | im Repo | draft | Nein |
| `ui_icon_tagebuch` | UI-Icons | `assets/ui/icons/ui_icon_tagebuch_final.png` | game_asset_studio | Laufzeit-PNG | im Repo | draft | Nein |
| `ui_icon_stern_voll` | UI-Icons | `assets/ui/icons/ui_icon_stern_voll_final.png` | game_asset_studio | Laufzeit-PNG | im Repo | draft | Nein |
| `ui_icon_stern_leer` | UI-Icons | `assets/ui/icons/ui_icon_stern_leer_final.png` | game_asset_studio | Laufzeit-PNG | im Repo | draft | Nein |
| `thermo_hygrometer_shop` | Equipment | `assets/sprites/equipment/thermo_hygrometer/equip_thermo_hygrometer_shop_final.png` | game_asset_studio | Laufzeit-PNG | im Repo | draft | Nein |
| `timer_switch_shop` | Equipment | `assets/sprites/equipment/timer_switch/equip_timer_switch_shop_final.png` | game_asset_studio | Laufzeit-PNG | im Repo | draft | Nein |
| `plant_pot_small_shop` | Equipment | `assets/sprites/equipment/plant_pot_small/equip_plant_pot_small_shop_final.png` | game_asset_studio | Laufzeit-PNG | im Repo | draft | Nein |
| `plant_pot_large_shop` | Equipment | `assets/sprites/equipment/plant_pot_large/equip_plant_pot_large_shop_final.png` | game_asset_studio | Laufzeit-PNG | im Repo | draft | Nein |
| `watering_can_shop` | Equipment | `assets/sprites/equipment/watering_can/equip_watering_can_shop_final.png` | game_asset_studio | Laufzeit-PNG | im Repo | draft | Nein |
| `soil_bag_shop` | Equipment | `assets/sprites/equipment/soil_bag/equip_soil_bag_shop_final.png` | game_asset_studio | Laufzeit-PNG | im Repo | draft | Nein |
| `pruning_scissors_shop` | Equipment | `assets/sprites/equipment/pruning_scissors/equip_pruning_scissors_shop_final.png` | game_asset_studio | Laufzeit-PNG | im Repo | draft | Nein |
| `drying_net_shop` | Equipment | `assets/sprites/equipment/drying_net/equip_drying_net_shop_final.png` | game_asset_studio | Laufzeit-PNG | im Repo | draft | Nein |
| `nutrient_growth_bottle_shop` | Equipment | `assets/sprites/equipment/nutrient_growth_bottle/equip_nutrient_growth_bottle_shop_final.png` | game_asset_studio | Laufzeit-PNG | im Repo | draft | Nein |
| `nutrient_bloom_bottle_shop` | Equipment | `assets/sprites/equipment/nutrient_bloom_bottle/equip_nutrient_bloom_bottle_shop_final.png` | game_asset_studio | Laufzeit-PNG | im Repo | draft | Nein |
| `storage_jar_shop` | Equipment | `assets/sprites/equipment/storage_jar/equip_storage_jar_shop_final.png` | game_asset_studio | Laufzeit-PNG | im Repo | draft | Nein |
| `digital_scale_shop` | Equipment | `assets/sprites/equipment/digital_scale/equip_digital_scale_shop_final.png` | game_asset_studio | Laufzeit-PNG | im Repo | draft | Nein |
| `shop_category_icons_master_sheet` | Quell-/Masterbilder | `assets/source/generated/shop/shop_category_icons_master_sheet.png` | game_asset_studio | Quell-/Master-PNG | im Repo | draft | Nein |
| `shop_kategorie_genetik` | Shop-Kategorien | `assets/sprites/shop/categories/shop_kategorie_genetik_final.png` | game_asset_studio | Laufzeit-PNG | im Repo | draft | Nein |
| `shop_kategorie_substrat` | Shop-Kategorien | `assets/sprites/shop/categories/shop_kategorie_substrat_final.png` | game_asset_studio | Laufzeit-PNG | im Repo | draft | Nein |
| `shop_kategorie_licht` | Shop-Kategorien | `assets/sprites/shop/categories/shop_kategorie_licht_final.png` | game_asset_studio | Laufzeit-PNG | im Repo | draft | Nein |
| `shop_kategorie_klima` | Shop-Kategorien | `assets/sprites/shop/categories/shop_kategorie_klima_final.png` | game_asset_studio | Laufzeit-PNG | im Repo | draft | Nein |
| `shop_kategorie_bewaesserung` | Shop-Kategorien | `assets/sprites/shop/categories/shop_kategorie_bewaesserung_final.png` | game_asset_studio | Laufzeit-PNG | im Repo | draft | Nein |
| `shop_kategorie_naehrstoffe` | Shop-Kategorien | `assets/sprites/shop/categories/shop_kategorie_naehrstoffe_final.png` | game_asset_studio | Laufzeit-PNG | im Repo | draft | Nein |
| `shop_kategorie_ernte` | Shop-Kategorien | `assets/sprites/shop/categories/shop_kategorie_ernte_final.png` | game_asset_studio | Laufzeit-PNG | im Repo | draft | Nein |
| `tent_padlock_shop` | Equipment | `assets/sprites/equipment/tent_padlock/equip_tent_padlock_shop_final.png` | game_asset_studio | Laufzeit-PNG | im Repo | draft | Nein |
| `lockable_storage_box_shop` | Equipment | `assets/sprites/equipment/lockable_storage_box/equip_lockable_storage_box_shop_final.png` | game_asset_studio | Laufzeit-PNG | im Repo | draft | Nein |
| `seed_packet_regular_shop` | Equipment | `assets/sprites/equipment/seed_packet/equip_seed_packet_regular_shop_final.png` | game_asset_studio | Laufzeit-PNG | im Repo | draft | Nein |
| `seed_packet_violet_variant_shop` | Equipment | `assets/sprites/equipment/seed_packet/equip_seed_packet_violet_variant_shop_final.png` | game_asset_studio | Laufzeit-PNG | im Repo | draft | Nein |
| `shop_npc_portraits_master_sheet` | Quell-/Masterbilder | `assets/source/generated/shop/shop_npc_portraits_master_sheet.png` | game_asset_studio | Quell-/Master-PNG | im Repo | draft | Nein |
| `shop_npc_neutral` | Shop-Porträts | `assets/sprites/shop/npc/shop_npc_neutral_final.png` | game_asset_studio | Laufzeit-PNG | im Repo | draft | Nein |
| `shop_npc_happy` | Shop-Porträts | `assets/sprites/shop/npc/shop_npc_happy_final.png` | game_asset_studio | Laufzeit-PNG | im Repo | draft | Nein |
| `shop_npc_surprised` | Shop-Porträts | `assets/sprites/shop/npc/shop_npc_surprised_final.png` | game_asset_studio | Laufzeit-PNG | im Repo | draft | Nein |
| `seed_bank_emblems_master_sheet` | Quell-/Masterbilder | `assets/source/generated/shop/seed_bank_emblems_master_sheet.png` | game_asset_studio | Quell-/Master-PNG | im Repo | draft | Nein |
| `shop_samenbank_01` | Samenbank-Symbole | `assets/sprites/shop/seed_banks/shop_samenbank_01_final.png` | game_asset_studio | Laufzeit-PNG | im Repo | draft | Nein |
| `shop_samenbank_02` | Samenbank-Symbole | `assets/sprites/shop/seed_banks/shop_samenbank_02_final.png` | game_asset_studio | Laufzeit-PNG | im Repo | draft | Nein |
| `shop_samenbank_03` | Samenbank-Symbole | `assets/sprites/shop/seed_banks/shop_samenbank_03_final.png` | game_asset_studio | Laufzeit-PNG | im Repo | draft | Nein |
| `course_indoor_basics_icons_master_sheet` | Quell-/Masterbilder | `assets/source/generated/courses/course_indoor_basics_icons_master_sheet.png` | game_asset_studio | Quell-/Master-PNG | im Repo | draft | Nein |
| `kurs_cover_indoor_basics` | Kurs-Icons | `assets/sprites/courses/kurs_cover_indoor_basics_final.png` | game_asset_studio | Laufzeit-PNG | im Repo | draft | Nein |
| `kurs_teil_1_icon` | Kurs-Icons | `assets/sprites/courses/kurs_teil_1_icon_final.png` | game_asset_studio | Laufzeit-PNG | im Repo | draft | Nein |
| `kurs_teil_2_icon` | Kurs-Icons | `assets/sprites/courses/kurs_teil_2_icon_final.png` | game_asset_studio | Laufzeit-PNG | im Repo | draft | Nein |
| `kurs_teil_3_icon` | Kurs-Icons | `assets/sprites/courses/kurs_teil_3_icon_final.png` | game_asset_studio | Laufzeit-PNG | im Repo | draft | Nein |
| `kurs_teil_4_icon` | Kurs-Icons | `assets/sprites/courses/kurs_teil_4_icon_final.png` | game_asset_studio | Laufzeit-PNG | im Repo | draft | Nein |
| `kurs_teil_5_icon` | Kurs-Icons | `assets/sprites/courses/kurs_teil_5_icon_final.png` | game_asset_studio | Laufzeit-PNG | im Repo | draft | Nein |
| `kurs_teil_6_icon` | Kurs-Icons | `assets/sprites/courses/kurs_teil_6_icon_final.png` | game_asset_studio | Laufzeit-PNG | im Repo | draft | Nein |
| `kurs_teil_7_icon` | Kurs-Icons | `assets/sprites/courses/kurs_teil_7_icon_final.png` | game_asset_studio | Laufzeit-PNG | im Repo | draft | Nein |
| `jobs_warehouse_props_master_sheet` | Quell-/Masterbilder | `assets/source/generated/jobs/jobs_warehouse_props_master_sheet.png` | game_asset_studio | Quell-/Master-PNG | im Repo | draft | Nein |
| `job_lager_prop_kartons` | Job-Props | `assets/sprites/jobs/warehouse/job_lager_prop_kartons_final.png` | game_asset_studio | Laufzeit-PNG | im Repo | draft | Nein |
| `job_lager_prop_hubwagen` | Job-Props | `assets/sprites/jobs/warehouse/job_lager_prop_hubwagen_final.png` | game_asset_studio | Laufzeit-PNG | im Repo | draft | Nein |
| `job_lager_prop_palette` | Job-Props | `assets/sprites/jobs/warehouse/job_lager_prop_palette_final.png` | game_asset_studio | Laufzeit-PNG | im Repo | draft | Nein |
| `disposal_assets_master_sheet` | Quell-/Masterbilder | `assets/source/generated/disposal/disposal_assets_master_sheet.png` | game_asset_studio | Quell-/Master-PNG | im Repo | draft | Nein |
| `entsorgung_biotonne_offen` | Entsorgung | `assets/sprites/entsorgung/entsorgung_biotonne_offen_final.png` | game_asset_studio | Laufzeit-PNG | im Repo | draft | Nein |
| `entsorgung_garten_sack` | Entsorgung | `assets/sprites/entsorgung/entsorgung_garten_sack_final.png` | game_asset_studio | Laufzeit-PNG | im Repo | draft | Nein |
| `entsorgung_zerkleinern_icon` | Entsorgung | `assets/sprites/entsorgung/entsorgung_zerkleinern_icon_final.png` | game_asset_studio | Laufzeit-PNG | im Repo | draft | Nein |
| `course_lesson_2_tent_icon_source` | Quell-/Masterbilder | `assets/source/generated/courses/kurs_teil_2_icon_replacement.png` | game_asset_studio | Quell-/Master-PNG | im Repo | draft | Nein |
| `ernte_trocknung_haengend` | Ernte-Props | `assets/sprites/pflanzen/ernte/ernte_trocknung_haengend_final.png` | game_asset_studio | Laufzeit-PNG | im Repo | draft | Nein |
| `ernte_glas_leer` | Ernte-Props | `assets/sprites/pflanzen/ernte/ernte_glas_leer_final.png` | game_asset_studio | Laufzeit-PNG | im Repo | draft | Nein |
| `ernte_glas_voll` | Ernte-Props | `assets/sprites/pflanzen/ernte/ernte_glas_voll_final.png` | game_asset_studio | Laufzeit-PNG | im Repo | draft | Nein |
| `ernte_trockennetz_rahmen` | Ernte-Props | `assets/sprites/pflanzen/ernte/ernte_trockennetz_rahmen_final.png` | game_asset_studio | Laufzeit-PNG | im Repo | draft | Nein |
| `plant_growth_vegetative_master_v1` | Draft-Altbestand | `assets/draft/pflanzen/altbestand/quellen/plant_growth_vegetative_master_v1_draft.png` | game_asset_studio | Draft-PNG | im Repo | draft | Nein |
| `pflanze_veg1_gesund` | Draft-Altbestand | `assets/draft/pflanzen/altbestand/sprites/pflanze_veg1_gesund_draft.png` | game_asset_studio | Draft-PNG | im Repo | draft | Nein |
| `pflanze_veg2_gesund` | Draft-Altbestand | `assets/draft/pflanzen/altbestand/sprites/pflanze_veg2_gesund_draft.png` | game_asset_studio | Draft-PNG | im Repo | draft | Nein |
| `pflanze_veg3_gesund` | Draft-Altbestand | `assets/draft/pflanzen/altbestand/sprites/pflanze_veg3_gesund_draft.png` | game_asset_studio | Draft-PNG | im Repo | draft | Nein |
| `pflanze_vorbluete_gesund` | Draft-Altbestand | `assets/draft/pflanzen/altbestand/sprites/pflanze_vorbluete_gesund_draft.png` | game_asset_studio | Draft-PNG | im Repo | draft | Nein |
| `plant_growth_early_master_v1` | Draft-Altbestand | `assets/draft/pflanzen/altbestand/quellen/plant_growth_early_master_v1_draft.png` | game_asset_studio | Draft-PNG | im Repo | draft | Nein |
| `plant_growth_flowering_master_v1` | Draft-Altbestand | `assets/draft/pflanzen/altbestand/quellen/plant_growth_flowering_master_v1_draft.png` | game_asset_studio | Draft-PNG | im Repo | draft | Nein |
| `pflanze_samen_gesund` | Draft-Altbestand | `assets/draft/pflanzen/altbestand/sprites/pflanze_samen_gesund_draft.png` | game_asset_studio | Draft-PNG | im Repo | draft | Nein |
| `pflanze_keimling_gesund` | Draft-Altbestand | `assets/draft/pflanzen/altbestand/sprites/pflanze_keimling_gesund_draft.png` | game_asset_studio | Draft-PNG | im Repo | draft | Nein |
| `pflanze_saemling_gesund` | Draft-Altbestand | `assets/draft/pflanzen/altbestand/sprites/pflanze_saemling_gesund_draft.png` | game_asset_studio | Draft-PNG | im Repo | draft | Nein |
| `pflanze_bluete1_gesund` | Draft-Altbestand | `assets/draft/pflanzen/altbestand/sprites/pflanze_bluete1_gesund_draft.png` | game_asset_studio | Draft-PNG | im Repo | draft | Nein |
| `pflanze_bluete2_gesund` | Draft-Altbestand | `assets/draft/pflanzen/altbestand/sprites/pflanze_bluete2_gesund_draft.png` | game_asset_studio | Draft-PNG | im Repo | draft | Nein |
| `pflanze_bluete3_gesund` | Draft-Altbestand | `assets/draft/pflanzen/altbestand/sprites/pflanze_bluete3_gesund_draft.png` | game_asset_studio | Draft-PNG | im Repo | draft | Nein |
| `pflanze_veg2_mangel` | Draft-Altbestand | `assets/draft/pflanzen/altbestand/sprites/pflanze_veg2_mangel_draft.png` | game_asset_studio | Draft-PNG | im Repo | draft | Nein |
| `pflanze_veg2_welk` | Draft-Altbestand | `assets/draft/pflanzen/altbestand/sprites/pflanze_veg2_welk_draft.png` | game_asset_studio | Draft-PNG | im Repo | draft | Nein |
| `pflanze_veg2_ueberwaessert` | Draft-Altbestand | `assets/draft/pflanzen/altbestand/sprites/pflanze_veg2_ueberwaessert_draft.png` | game_asset_studio | Draft-PNG | im Repo | draft | Nein |
| `pflanze_veg2_brand` | Draft-Altbestand | `assets/draft/pflanzen/altbestand/sprites/pflanze_veg2_brand_draft.png` | game_asset_studio | Draft-PNG | im Repo | draft | Nein |
| `pflanze_veg2_hitze` | Draft-Altbestand | `assets/draft/pflanzen/altbestand/sprites/pflanze_veg2_hitze_draft.png` | game_asset_studio | Draft-PNG | im Repo | draft | Nein |
| `pflanze_veg2_schimmel` | Draft-Altbestand | `assets/draft/pflanzen/altbestand/sprites/pflanze_veg2_schimmel_draft.png` | game_asset_studio | Draft-PNG | im Repo | draft | Nein |
| `pflanze_bluete2_welk` | Draft-Altbestand | `assets/draft/pflanzen/altbestand/sprites/pflanze_bluete2_welk_draft.png` | game_asset_studio | Draft-PNG | im Repo | draft | Nein |
| `pflanze_bluete2_ueberwaessert` | Draft-Altbestand | `assets/draft/pflanzen/altbestand/sprites/pflanze_bluete2_ueberwaessert_draft.png` | game_asset_studio | Draft-PNG | im Repo | draft | Nein |
| `pflanze_bluete2_mangel` | Draft-Altbestand | `assets/draft/pflanzen/altbestand/sprites/pflanze_bluete2_mangel_draft.png` | game_asset_studio | Draft-PNG | im Repo | draft | Nein |
| `pflanze_bluete2_brand` | Draft-Altbestand | `assets/draft/pflanzen/altbestand/sprites/pflanze_bluete2_brand_draft.png` | game_asset_studio | Draft-PNG | im Repo | draft | Nein |
| `pflanze_bluete2_hitze` | Draft-Altbestand | `assets/draft/pflanzen/altbestand/sprites/pflanze_bluete2_hitze_draft.png` | game_asset_studio | Draft-PNG | im Repo | draft | Nein |
| `pflanze_bluete2_schimmel` | Draft-Altbestand | `assets/draft/pflanzen/altbestand/sprites/pflanze_bluete2_schimmel_draft.png` | game_asset_studio | Draft-PNG | im Repo | draft | Nein |
| `plant_pots_ingame_master_v1` | Quell-/Masterbilder | `assets/source/generated/pflanzen/gefaesse/plant_pots_ingame_master_v1.png` | game_asset_studio | Quell-/Master-PNG | im Repo | draft | Nein |
| `pflanze_topf_kunststoff_klein` | Pflanzengefäße (leer/gefüllt) | `assets/sprites/pflanzen/gefaesse/pflanze_topf_kunststoff_klein_final.png` | game_asset_studio | Laufzeit-PNG | im Repo | draft | Nein |
| `pflanze_topf_kunststoff_gross` | Pflanzengefäße (leer/gefüllt) | `assets/sprites/pflanzen/gefaesse/pflanze_topf_kunststoff_gross_final.png` | game_asset_studio | Laufzeit-PNG | im Repo | draft | Nein |
| `pflanze_topf_stoff_klein` | Pflanzengefäße (leer/gefüllt) | `assets/sprites/pflanzen/gefaesse/pflanze_topf_stoff_klein_final.png` | game_asset_studio | Laufzeit-PNG | im Repo | draft | Nein |
| `pflanze_topf_stoff_gross` | Pflanzengefäße (leer/gefüllt) | `assets/sprites/pflanzen/gefaesse/pflanze_topf_stoff_gross_final.png` | game_asset_studio | Laufzeit-PNG | im Repo | draft | Nein |
| `pflanze_erntereif_gesund` | Draft-Altbestand | `assets/draft/pflanzen/altbestand/sprites/pflanze_erntereif_gesund_draft.png` | game_asset_studio | Draft-PNG | im Repo | draft | Nein |
| `topf_kunststoff_klein_medien_master_v1` | Quell-/Masterbilder | `assets/source/generated/pflanzen/gefaesse/topf_kunststoff_klein_medien_master_v1.png` | game_asset_studio | Quell-/Master-PNG | im Repo | draft | Nein |
| `topf_kunststoff_gross_medien_master_v1` | Quell-/Masterbilder | `assets/source/generated/pflanzen/gefaesse/topf_kunststoff_gross_medien_master_v1.png` | game_asset_studio | Quell-/Master-PNG | im Repo | draft | Nein |
| `topf_stoff_klein_medien_master_v1` | Quell-/Masterbilder | `assets/source/generated/pflanzen/gefaesse/topf_stoff_klein_medien_master_v1.png` | game_asset_studio | Quell-/Master-PNG | im Repo | draft | Nein |
| `topf_stoff_gross_medien_master_v1` | Quell-/Masterbilder | `assets/source/generated/pflanzen/gefaesse/topf_stoff_gross_medien_master_v1.png` | game_asset_studio | Quell-/Master-PNG | im Repo | draft | Nein |
| `pflanze_topf_kunststoff_klein_erde` | Pflanzengefäße (leer/gefüllt) | `assets/sprites/pflanzen/gefaesse/pflanze_topf_kunststoff_klein_erde_final.png` | game_asset_studio | Laufzeit-PNG | im Repo | draft | Nein |
| `pflanze_topf_kunststoff_klein_kokos` | Pflanzengefäße (leer/gefüllt) | `assets/sprites/pflanzen/gefaesse/pflanze_topf_kunststoff_klein_kokos_final.png` | game_asset_studio | Laufzeit-PNG | im Repo | draft | Nein |
| `pflanze_topf_kunststoff_klein_tonkugeln` | Pflanzengefäße (leer/gefüllt) | `assets/sprites/pflanzen/gefaesse/pflanze_topf_kunststoff_klein_tonkugeln_final.png` | game_asset_studio | Laufzeit-PNG | im Repo | draft | Nein |
| `pflanze_topf_kunststoff_klein_perlit_erde` | Pflanzengefäße (leer/gefüllt) | `assets/sprites/pflanzen/gefaesse/pflanze_topf_kunststoff_klein_perlit_erde_final.png` | game_asset_studio | Laufzeit-PNG | im Repo | draft | Nein |
| `pflanze_topf_kunststoff_gross_erde` | Pflanzengefäße (leer/gefüllt) | `assets/sprites/pflanzen/gefaesse/pflanze_topf_kunststoff_gross_erde_final.png` | game_asset_studio | Laufzeit-PNG | im Repo | draft | Nein |
| `pflanze_topf_kunststoff_gross_kokos` | Pflanzengefäße (leer/gefüllt) | `assets/sprites/pflanzen/gefaesse/pflanze_topf_kunststoff_gross_kokos_final.png` | game_asset_studio | Laufzeit-PNG | im Repo | draft | Nein |
| `pflanze_topf_kunststoff_gross_tonkugeln` | Pflanzengefäße (leer/gefüllt) | `assets/sprites/pflanzen/gefaesse/pflanze_topf_kunststoff_gross_tonkugeln_final.png` | game_asset_studio | Laufzeit-PNG | im Repo | draft | Nein |
| `pflanze_topf_kunststoff_gross_perlit_erde` | Pflanzengefäße (leer/gefüllt) | `assets/sprites/pflanzen/gefaesse/pflanze_topf_kunststoff_gross_perlit_erde_final.png` | game_asset_studio | Laufzeit-PNG | im Repo | draft | Nein |
| `pflanze_topf_stoff_klein_erde` | Pflanzengefäße (leer/gefüllt) | `assets/sprites/pflanzen/gefaesse/pflanze_topf_stoff_klein_erde_final.png` | game_asset_studio | Laufzeit-PNG | im Repo | draft | Nein |
| `pflanze_topf_stoff_klein_kokos` | Pflanzengefäße (leer/gefüllt) | `assets/sprites/pflanzen/gefaesse/pflanze_topf_stoff_klein_kokos_final.png` | game_asset_studio | Laufzeit-PNG | im Repo | draft | Nein |
| `pflanze_topf_stoff_klein_tonkugeln` | Pflanzengefäße (leer/gefüllt) | `assets/sprites/pflanzen/gefaesse/pflanze_topf_stoff_klein_tonkugeln_final.png` | game_asset_studio | Laufzeit-PNG | im Repo | draft | Nein |
| `pflanze_topf_stoff_klein_perlit_erde` | Pflanzengefäße (leer/gefüllt) | `assets/sprites/pflanzen/gefaesse/pflanze_topf_stoff_klein_perlit_erde_final.png` | game_asset_studio | Laufzeit-PNG | im Repo | draft | Nein |
| `pflanze_topf_stoff_gross_erde` | Pflanzengefäße (leer/gefüllt) | `assets/sprites/pflanzen/gefaesse/pflanze_topf_stoff_gross_erde_final.png` | game_asset_studio | Laufzeit-PNG | im Repo | draft | Nein |
| `pflanze_topf_stoff_gross_kokos` | Pflanzengefäße (leer/gefüllt) | `assets/sprites/pflanzen/gefaesse/pflanze_topf_stoff_gross_kokos_final.png` | game_asset_studio | Laufzeit-PNG | im Repo | draft | Nein |
| `pflanze_topf_stoff_gross_tonkugeln` | Pflanzengefäße (leer/gefüllt) | `assets/sprites/pflanzen/gefaesse/pflanze_topf_stoff_gross_tonkugeln_final.png` | game_asset_studio | Laufzeit-PNG | im Repo | draft | Nein |
| `pflanze_topf_stoff_gross_perlit_erde` | Pflanzengefäße (leer/gefüllt) | `assets/sprites/pflanzen/gefaesse/pflanze_topf_stoff_gross_perlit_erde_final.png` | game_asset_studio | Laufzeit-PNG | im Repo | draft | Nein |
| `topf_stoff_gross_perlit_erde_single_v1` | Quell-/Masterbilder | `assets/source/generated/pflanzen/gefaesse/topf_stoff_gross_perlit_erde_single_v1.png` | game_asset_studio | Quell-/Master-PNG | im Repo | draft | Nein |
| `legacy_icon_coins` | Draft-Altbestand | `assets/draft/legacy/icon_coins_draft.png` | legacy_archive | Draft-PNG | im Repo | draft | Nein |
| `legacy_icon_gesundheit` | Draft-Altbestand | `assets/draft/legacy/icon_gesundheit_draft.png` | legacy_archive | Draft-PNG | im Repo | draft | Nein |
| `legacy_icon_licht` | Draft-Altbestand | `assets/draft/legacy/icon_licht_draft.png` | legacy_archive | Draft-PNG | im Repo | draft | Nein |
| `legacy_icon_luftfeuchte` | Draft-Altbestand | `assets/draft/legacy/icon_luftfeuchte_draft.png` | legacy_archive | Draft-PNG | im Repo | draft | Nein |
| `legacy_icon_naehrstoffe` | Draft-Altbestand | `assets/draft/legacy/icon_naehrstoffe_draft.png` | legacy_archive | Draft-PNG | im Repo | draft | Nein |
| `legacy_icon_pruefung` | Draft-Altbestand | `assets/draft/legacy/icon_pruefung_draft.png` | legacy_archive | Draft-PNG | im Repo | draft | Nein |
| `legacy_icon_stern_leer` | Draft-Altbestand | `assets/draft/legacy/icon_stern_leer_draft.png` | legacy_archive | Draft-PNG | im Repo | draft | Nein |
| `legacy_icon_stern_voll` | Draft-Altbestand | `assets/draft/legacy/icon_stern_voll_draft.png` | legacy_archive | Draft-PNG | im Repo | draft | Nein |
| `legacy_icon_stress` | Draft-Altbestand | `assets/draft/legacy/icon_stress_draft.png` | legacy_archive | Draft-PNG | im Repo | draft | Nein |
| `legacy_icon_tagebuch` | Draft-Altbestand | `assets/draft/legacy/icon_tagebuch_draft.png` | legacy_archive | Draft-PNG | im Repo | draft | Nein |
| `legacy_icon_temperatur` | Draft-Altbestand | `assets/draft/legacy/icon_temperatur_draft.png` | legacy_archive | Draft-PNG | im Repo | draft | Nein |
| `legacy_icon_wasser` | Draft-Altbestand | `assets/draft/legacy/icon_wasser_draft.png` | legacy_archive | Draft-PNG | im Repo | draft | Nein |
| `plant_growth_v2_veg1_early_draft` | Draft-Altbestand | `assets/draft/pflanzen/altbestand/v2/plant_growth_v2_veg1_early_draft.png` | game_asset_studio | Draft-PNG | im Repo | draft | Nein |
| `plant_growth_v2_veg2_mid_draft` | Draft-Altbestand | `assets/draft/pflanzen/altbestand/v2/plant_growth_v2_veg2_mid_draft.png` | game_asset_studio | Draft-PNG | im Repo | draft | Nein |
| `plant_growth_v2_veg3_late_draft` | Draft-Altbestand | `assets/draft/pflanzen/altbestand/v2/plant_growth_v2_veg3_late_draft.png` | game_asset_studio | Draft-PNG | im Repo | draft | Nein |
| `plant_growth_v2_bluete1_early_draft` | Draft-Altbestand | `assets/draft/pflanzen/altbestand/v2/plant_growth_v2_bluete1_early_draft.png` | game_asset_studio | Draft-PNG | im Repo | draft | Nein |
| `plant_medium_surface_master_v1` | Draft-Altbestand | `assets/draft/legacy/medium/plant_medium_surface_master_v1_draft.png` | game_asset_studio | Draft-PNG | im Repo | draft | Nein |
| `pflanze_medium_erde` | Draft-Altbestand | `assets/draft/legacy/medium/pflanze_medium_erde_draft.png` | game_asset_studio | Draft-PNG | im Repo | draft | Nein |
| `pflanze_medium_kokos` | Draft-Altbestand | `assets/draft/legacy/medium/pflanze_medium_kokos_draft.png` | game_asset_studio | Draft-PNG | im Repo | draft | Nein |
| `pflanze_medium_tonkugeln` | Draft-Altbestand | `assets/draft/legacy/medium/pflanze_medium_tonkugeln_draft.png` | game_asset_studio | Draft-PNG | im Repo | draft | Nein |
| `pflanze_medium_perlit_erde` | Draft-Altbestand | `assets/draft/legacy/medium/pflanze_medium_perlit_erde_draft.png` | game_asset_studio | Draft-PNG | im Repo | draft | Nein |
| `char_body_parts_master` | Draft-Altbestand | `assets/draft/legacy/characters/char_body_parts_master_sheet_v1_draft.png` | game_asset_studio | Draft-PNG | im Repo | draft | Nein |
| `char_teil_kopf` | Draft-Altbestand | `assets/draft/legacy/characters/char_teil_kopf_draft.png` | game_asset_studio | Draft-PNG | im Repo | draft | Nein |
| `char_teil_rumpf` | Draft-Altbestand | `assets/draft/legacy/characters/char_teil_rumpf_draft.png` | game_asset_studio | Draft-PNG | im Repo | draft | Nein |
| `char_teil_oberarm_links` | Draft-Altbestand | `assets/draft/legacy/characters/char_teil_oberarm_links_draft.png` | game_asset_studio | Draft-PNG | im Repo | draft | Nein |
| `char_teil_oberarm_rechts` | Draft-Altbestand | `assets/draft/legacy/characters/char_teil_oberarm_rechts_draft.png` | game_asset_studio | Draft-PNG | im Repo | draft | Nein |
| `char_teil_unterarm_links` | Draft-Altbestand | `assets/draft/legacy/characters/char_teil_unterarm_links_draft.png` | game_asset_studio | Draft-PNG | im Repo | draft | Nein |
| `char_teil_unterarm_rechts` | Draft-Altbestand | `assets/draft/legacy/characters/char_teil_unterarm_rechts_draft.png` | game_asset_studio | Draft-PNG | im Repo | draft | Nein |
| `char_teil_hand_links` | Draft-Altbestand | `assets/draft/legacy/characters/char_teil_hand_links_draft.png` | game_asset_studio | Draft-PNG | im Repo | draft | Nein |
| `char_teil_hand_rechts` | Draft-Altbestand | `assets/draft/legacy/characters/char_teil_hand_rechts_draft.png` | game_asset_studio | Draft-PNG | im Repo | draft | Nein |
| `char_teil_oberschenkel_links` | Draft-Altbestand | `assets/draft/legacy/characters/char_teil_oberschenkel_links_draft.png` | game_asset_studio | Draft-PNG | im Repo | draft | Nein |
| `char_teil_oberschenkel_rechts` | Draft-Altbestand | `assets/draft/legacy/characters/char_teil_oberschenkel_rechts_draft.png` | game_asset_studio | Draft-PNG | im Repo | draft | Nein |
| `char_teil_unterschenkel_links` | Draft-Altbestand | `assets/draft/legacy/characters/char_teil_unterschenkel_links_draft.png` | game_asset_studio | Draft-PNG | im Repo | draft | Nein |
| `char_teil_unterschenkel_rechts` | Draft-Altbestand | `assets/draft/legacy/characters/char_teil_unterschenkel_rechts_draft.png` | game_asset_studio | Draft-PNG | im Repo | draft | Nein |
| `char_teil_fuss_links` | Draft-Altbestand | `assets/draft/legacy/characters/char_teil_fuss_links_draft.png` | game_asset_studio | Draft-PNG | im Repo | draft | Nein |
| `char_teil_fuss_rechts` | Draft-Altbestand | `assets/draft/legacy/characters/char_teil_fuss_rechts_draft.png` | game_asset_studio | Draft-PNG | im Repo | draft | Nein |
| `umluftventilator_variante_01` | Quell-/Masterbilder | `assets/source/generated/equipment/umluftventilator/1796838088674.jpg` | game_asset_studio | Quell-/Master-PNG | im Repo | draft | Nein |
| `umluftventilator_variante_01_shop` | Equipment | `assets/sprites/equipment/umluftventilator/umluftventilator_variante_01_shop_final.png` | game_asset_studio | Laufzeit-PNG | im Repo | draft | Nein |
| `umluftventilator_variante_01_ingame_icon` | Equipment | `assets/sprites/equipment/umluftventilator/umluftventilator_variante_01_ingame_icon_final.png` | game_asset_studio | Laufzeit-PNG | im Repo | draft | Nein |
| `umluftventilator_variante_01_anim_01` | Equipment | `assets/sprites/equipment/umluftventilator/umluftventilator_variante_01_anim_01_final.png` | game_asset_studio | Laufzeit-PNG | im Repo | draft | Nein |
| `umluftventilator_variante_01_anim_02` | Equipment | `assets/sprites/equipment/umluftventilator/umluftventilator_variante_01_anim_02_final.png` | game_asset_studio | Laufzeit-PNG | im Repo | draft | Nein |
| `umluftventilator_variante_01_anim_03` | Equipment | `assets/sprites/equipment/umluftventilator/umluftventilator_variante_01_anim_03_final.png` | game_asset_studio | Laufzeit-PNG | im Repo | draft | Nein |
| `umluftventilator_variante_01_anim_04` | Equipment | `assets/sprites/equipment/umluftventilator/umluftventilator_variante_01_anim_04_final.png` | game_asset_studio | Laufzeit-PNG | im Repo | draft | Nein |
| `umluftventilator_variante_01_anim_05` | Equipment | `assets/sprites/equipment/umluftventilator/umluftventilator_variante_01_anim_05_final.png` | game_asset_studio | Laufzeit-PNG | im Repo | draft | Nein |
| `umluftventilator_variante_01_anim_06` | Equipment | `assets/sprites/equipment/umluftventilator/umluftventilator_variante_01_anim_06_final.png` | game_asset_studio | Laufzeit-PNG | im Repo | draft | Nein |
| `umluftventilator_variante_02` | Quell-/Masterbilder | `assets/source/generated/equipment/umluftventilator/1796838744030.jpg` | game_asset_studio | Quell-/Master-PNG | im Repo | draft | Nein |
| `umluftventilator_variante_02_shop` | Equipment | `assets/sprites/equipment/umluftventilator/umluftventilator_variante_02_shop_final.png` | game_asset_studio | Laufzeit-PNG | im Repo | draft | Nein |
| `umluftventilator_variante_02_ingame_icon` | Equipment | `assets/sprites/equipment/umluftventilator/umluftventilator_variante_02_ingame_icon_final.png` | game_asset_studio | Laufzeit-PNG | im Repo | draft | Nein |
| `umluftventilator_variante_02_anim_01` | Equipment | `assets/sprites/equipment/umluftventilator/umluftventilator_variante_02_anim_01_final.png` | game_asset_studio | Laufzeit-PNG | im Repo | draft | Nein |
| `umluftventilator_variante_02_anim_02` | Equipment | `assets/sprites/equipment/umluftventilator/umluftventilator_variante_02_anim_02_final.png` | game_asset_studio | Laufzeit-PNG | im Repo | draft | Nein |
| `umluftventilator_variante_02_anim_03` | Equipment | `assets/sprites/equipment/umluftventilator/umluftventilator_variante_02_anim_03_final.png` | game_asset_studio | Laufzeit-PNG | im Repo | draft | Nein |
| `umluftventilator_variante_02_anim_04` | Equipment | `assets/sprites/equipment/umluftventilator/umluftventilator_variante_02_anim_04_final.png` | game_asset_studio | Laufzeit-PNG | im Repo | draft | Nein |
| `umluftventilator_variante_02_anim_05` | Equipment | `assets/sprites/equipment/umluftventilator/umluftventilator_variante_02_anim_05_final.png` | game_asset_studio | Laufzeit-PNG | im Repo | draft | Nein |
| `umluftventilator_variante_02_anim_06` | Equipment | `assets/sprites/equipment/umluftventilator/umluftventilator_variante_02_anim_06_final.png` | game_asset_studio | Laufzeit-PNG | im Repo | draft | Nein |
| `umluftventilator_variante_03` | Quell-/Masterbilder | `assets/source/generated/equipment/umluftventilator/1796838752251.jpg` | game_asset_studio | Quell-/Master-PNG | im Repo | draft | Nein |
| `umluftventilator_variante_03_shop` | Equipment | `assets/sprites/equipment/umluftventilator/umluftventilator_variante_03_shop_final.png` | game_asset_studio | Laufzeit-PNG | im Repo | draft | Nein |
| `umluftventilator_variante_03_ingame_icon` | Equipment | `assets/sprites/equipment/umluftventilator/umluftventilator_variante_03_ingame_icon_final.png` | game_asset_studio | Laufzeit-PNG | im Repo | draft | Nein |
| `umluftventilator_variante_03_anim_01` | Equipment | `assets/sprites/equipment/umluftventilator/umluftventilator_variante_03_anim_01_final.png` | game_asset_studio | Laufzeit-PNG | im Repo | draft | Nein |
| `umluftventilator_variante_03_anim_02` | Equipment | `assets/sprites/equipment/umluftventilator/umluftventilator_variante_03_anim_02_final.png` | game_asset_studio | Laufzeit-PNG | im Repo | draft | Nein |
| `umluftventilator_variante_03_anim_03` | Equipment | `assets/sprites/equipment/umluftventilator/umluftventilator_variante_03_anim_03_final.png` | game_asset_studio | Laufzeit-PNG | im Repo | draft | Nein |
| `umluftventilator_variante_03_anim_04` | Equipment | `assets/sprites/equipment/umluftventilator/umluftventilator_variante_03_anim_04_final.png` | game_asset_studio | Laufzeit-PNG | im Repo | draft | Nein |
| `umluftventilator_variante_03_anim_05` | Equipment | `assets/sprites/equipment/umluftventilator/umluftventilator_variante_03_anim_05_final.png` | game_asset_studio | Laufzeit-PNG | im Repo | draft | Nein |
| `umluftventilator_variante_03_anim_06` | Equipment | `assets/sprites/equipment/umluftventilator/umluftventilator_variante_03_anim_06_final.png` | game_asset_studio | Laufzeit-PNG | im Repo | draft | Nein |
| `umluftventilator_variante_04` | Quell-/Masterbilder | `assets/source/generated/equipment/umluftventilator/1796838895051.jpg` | game_asset_studio | Quell-/Master-PNG | im Repo | draft | Nein |
| `umluftventilator_variante_04_shop` | Equipment | `assets/sprites/equipment/umluftventilator/umluftventilator_variante_04_shop_final.png` | game_asset_studio | Laufzeit-PNG | im Repo | draft | Nein |
| `umluftventilator_variante_04_ingame_icon` | Equipment | `assets/sprites/equipment/umluftventilator/umluftventilator_variante_04_ingame_icon_final.png` | game_asset_studio | Laufzeit-PNG | im Repo | draft | Nein |
| `umluftventilator_variante_04_anim_01` | Equipment | `assets/sprites/equipment/umluftventilator/umluftventilator_variante_04_anim_01_final.png` | game_asset_studio | Laufzeit-PNG | im Repo | draft | Nein |
| `umluftventilator_variante_04_anim_02` | Equipment | `assets/sprites/equipment/umluftventilator/umluftventilator_variante_04_anim_02_final.png` | game_asset_studio | Laufzeit-PNG | im Repo | draft | Nein |
| `umluftventilator_variante_04_anim_03` | Equipment | `assets/sprites/equipment/umluftventilator/umluftventilator_variante_04_anim_03_final.png` | game_asset_studio | Laufzeit-PNG | im Repo | draft | Nein |
| `umluftventilator_variante_04_anim_04` | Equipment | `assets/sprites/equipment/umluftventilator/umluftventilator_variante_04_anim_04_final.png` | game_asset_studio | Laufzeit-PNG | im Repo | draft | Nein |
| `umluftventilator_variante_04_anim_05` | Equipment | `assets/sprites/equipment/umluftventilator/umluftventilator_variante_04_anim_05_final.png` | game_asset_studio | Laufzeit-PNG | im Repo | draft | Nein |
| `umluftventilator_variante_04_anim_06` | Equipment | `assets/sprites/equipment/umluftventilator/umluftventilator_variante_04_anim_06_final.png` | game_asset_studio | Laufzeit-PNG | im Repo | draft | Nein |
| `umluftventilator_variante_05` | Quell-/Masterbilder | `assets/source/generated/equipment/umluftventilator/1796839603162.jpg` | game_asset_studio | Quell-/Master-PNG | im Repo | draft | Nein |
| `equip_umluftventilator_einsteiger_shop` | Equipment | `assets/sprites/equipment/umluftventilator/equip_umluftventilator_einsteiger_shop_final.png` | game_asset_studio | Laufzeit-PNG | im Repo | draft | Nein |
| `equip_umluftventilator_einsteiger_ingame_icon` | Equipment | `assets/sprites/equipment/umluftventilator/equip_umluftventilator_einsteiger_ingame_icon_final.png` | game_asset_studio | Laufzeit-PNG | im Repo | draft | Nein |

## Transparenz-Audit

Der letzte abgeschlossene vollständige Audit [GitHub Actions Run 48367369765](https://github.com/MrLongNight/GrowCrafter_Academy/actions/runs/48367369765) erfasste einen früheren Bestand von 226 PNG-Dateien mit 102 Runtime-PNGs, 47 Quellen und 77 Draft-PNGs. Dieser Nachweis deckt die aktuellen 134 Runtime-PNGs nicht vollständig ab.

Der Workflow-Trigger wurde auf den realen Dokumentationspfad `docs/assets/ASSET_STATUS.md` korrigiert. Der Audit für den aktuellen Bestand ist abgeschlossen. 34 Halbtransparenz-Treffer brauchen noch eine abschließende Einzel-Sichtfreigabe; sie werden nicht automatisch als Fehler oder als freigegeben bewertet.


### Alpha-/Transparenz-Ergebnis vom 10.12.2026

| Prüfkriterium | Ergebnis |
|---|---:|
| Runtime-PNGs geprüft | **134** |
| Vollständig opaker Hintergrund | **0** |
| Nichttransparente Pixel an der Außenkante | **0** |
| Dateien mit hohem Halbtransparenz-Anteil (manuelle Sichtprüfung) | **34** |

Der Audit meldet 34 Halbtransparenz-Kandidaten, hauptsächlich bei Ventilator-Rotoren/-Gittern, Trockennetz, Glas und transparent dargestellten Oberflächen. Die Kontaktbögen wurden visuell auf offensichtliche Außen-Schatten und magenta Reste geprüft; in den geprüften Bögen ist kein solcher Außenrand erkennbar. Die 34 Einträge bleiben trotzdem als manuelle QA-Kandidaten gekennzeichnet, weil der maschinelle Schwellenwert keine Materialabsicht beurteilt. Der JSON-Bericht und die Kontaktbögen liegen im [Audit-Artefakt](https://github.com/MrLongNight/GrowCrafter_Academy/actions/runs/48498157832/artifacts/16378396597).

