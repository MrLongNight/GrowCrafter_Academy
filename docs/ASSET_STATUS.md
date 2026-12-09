# MVP Asset-Status – GrowCrafter Academy

Stand: 09.12.2026 · Letzter erfolgreicher Pflanzen-Import: [GitHub Actions Run 48303095764](https://github.com/MrLongNight/GrowCrafter_Academy/actions/runs/48303095764); Import-Commit: [005be0a](https://github.com/MrLongNight/GrowCrafter_Academy/commit/005be0a04ee4b961da769d6167c198750dcfda6c).

Der Tracker wird aus aktuellem Repository-Tree und Manifest abgeleitet. Technische Verarbeitung und visuelle Freigabe werden getrennt gezählt.

## Gesamtfortschritt

| Kennzahl | Stand |
|---|---:|
| Laufzeit-PNGs in `assets/sprites/**` und `assets/ui/**` | **92** |
| Laufzeit-Fortschritt gegen bisherigen Richtwert von ca. 140 | **65.7 %** |
| Quell-/Master-PNGs in `assets/source/generated/**` | **55** |
| Manifest-Einträge | **106** |
| Manifest-Einträge mit aktueller Datei im Repo | **106 / 106** |
| Visuell final freigegeben | **0** |
| Sichtprüfung offen (`draft`) | **106** |

## Laufzeit-Assets nach Kategorie

| Kategorie | PNG-Dateien | Sichtprüfung |
|---|---:|---|
| Equipment | 35 | Offen |
| Pflanzenkörper | 10 | Offen |
| Ernte-Props | 4 | Offen |
| UI-Icons | 12 | Offen |
| Gegenstände | 4 | Offen |
| Shop-Kategorien | 7 | Offen |
| Shop-Porträts | 3 | Offen |
| Samenbank-Symbole | 3 | Offen |
| Kurs-Icons | 8 | Offen |
| Job-Props | 3 | Offen |
| Entsorgung | 3 | Offen |
| **Gesamt** | **92** | **Offen** |

## Pflanzen-Neuaufbau

| Asset-Gruppe | Aktueller Stand |
|---|---|
| Samen / Keimung / Sämling | 3 topflose Sprites im Repo |
| Vegetatives Wachstum | 4 topflose Sprites derselben Pflanzenfamilie im Repo |
| Blüte | 3 topflose Sprites im Repo; einzelne Colas sitzen sichtbar an Haupt- und Seitentrieben |
| Erntereife | Noch offen |
| Krankheiten / Mängel | Altbestand gelöscht; präzise Varianten aus gesunden Referenzbildern noch offen |
| Topf-Layer | Bestehende Shop-Topfobjekte bleiben getrennt; passende In-Game-Topf-Sprites noch offen |
| Medium-Layer | Separate Medium-Oberflächen noch offen |
| Ernte-Props | 4 eigenständige `ernte_*` Sprites erhalten |

**Wichtig:** Der frühere Pflanzenbestand wurde vollständig gelöscht und nicht archiviert. Es gibt keine alten Pflanzenkörper mehr im Repository. Die zehn neuen Pflanzensprites sind technisch freigestellt und zugeschnitten, bleiben aber `draft`, bis die visuelle Freigabe erfolgt.

## Technische Verifikation

| Bereich | Status | Nachweis |
|---|---|---|
| Hintergrundtest | Erfolgreich | Der Renderer lieferte zwei tatsächliche Blautöne; beide wurden anhand der Quell-PNGs gemessen und entfernt |
| Mehrstufige Hintergrundentfernung | Erfolgreich | Zwei-Key-Verarbeitung mit Innenflächen-Entfernung; Regressionstests bestanden |
| Vegetative Master | Erfolgreich | [Run 48301750830](https://github.com/MrLongNight/GrowCrafter_Academy/actions/runs/48301750830) |
| Frühe und Blüte-Master | Erfolgreich | [Run 48303095764](https://github.com/MrLongNight/GrowCrafter_Academy/actions/runs/48303095764) |
| Zuschnitt / Normalisierung | Erfolgreich | 10 einzelne 512×512 RGBA-PNGs erzeugt |
| Alpha-Transparenz | Erfolgreich | Alle zehn Bilder haben transparente Ecken; gemessene Hintergrund-Key-Farben haben 0 verbleibende deckende Pixel |
| Visuelle Endfreigabe | Offen | Sichtprüfung durch Projektverantwortlichen steht aus |

## QA-Kontaktbögen

Der aktuelle Kontaktbogen liegt als Artifact `growcrafter-asset-qa` im [erfolgreichen Import-Run 48303095764](https://github.com/MrLongNight/GrowCrafter_Academy/actions/runs/48303095764). Er enthält die korrigiert zugeschnittenen Samen-, Keimungs-, Sämlings- und Blüte-Sprites. Der vegetative Kontaktbogen liegt im [Run 48301750830](https://github.com/MrLongNight/GrowCrafter_Academy/actions/runs/48301750830).

## Status-Legende

- **Quell-/Master-PNG:** unveränderte generierte Originaldatei unter `assets/source/generated/`.
- **Laufzeit-PNG:** zugeschnittenes und normiertes Asset unter `assets/sprites/` oder `assets/ui/`.
- **Technisch verarbeitet:** Pipeline und Alpha-Prüfung sind erfolgreich; dies ersetzt keine visuelle Freigabe.
- **Draft:** sichtbar zu prüfen; wird nicht als final freigegeben gezählt.

## Vollständige Einzelübersicht

| Asset-ID | Kategorie | Datei im Repo | Quelle | Dateityp | Sichtprüfung |
|---|---|---|---|---|---|
| `grow_tent_closed` | Equipment | `assets/sprites/equipment/growzelt_geschlossen_leer.png` | user_uploaded_transparent_png | Laufzeit-PNG | Offen (`draft`) |
| `grow_tent_open` | Equipment | `assets/sprites/equipment/growzelt_offen_leer.png` | user_uploaded_transparent_png | Laufzeit-PNG | Offen (`draft`) |
| `game_status_icon_master_sheet` | Master-/Quellbilder | `assets/source/generated/game_status_icon_master_sheet.png` | ChatGPT | Quell-/Master-PNG | Offen (`draft`) |
| `thermo_hygrometer_background_removal_test` | Master-/Quellbilder | `assets/source/generated/thermo_hygrometer_background_removal_test.png` | Game Asset Studio | Quell-/Master-PNG | Offen (`draft`) |
| `led_lampe_shop` | Equipment | `assets/sprites/equipment/equip_led_lampe_shop.png` | Game Asset Studio | Laufzeit-PNG | Offen (`draft`) |
| `led_lampe_ingame_off` | Equipment | `assets/sprites/equipment/equip_led_lampe_ingame_off.png` | Game Asset Studio | Laufzeit-PNG | Offen (`draft`) |
| `led_lampe_ingame_on` | Equipment | `assets/sprites/equipment/equip_led_lampe_ingame_on.png` | Game Asset Studio | Laufzeit-PNG | Offen (`draft`) |
| `abluftventilator_shop` | Equipment | `assets/sprites/equipment/equip_abluftventilator_shop.png` | Game Asset Studio | Laufzeit-PNG | Offen (`draft`) |
| `aktivkohlefilter_shop` | Equipment | `assets/sprites/equipment/equip_aktivkohlefilter_shop.png` | Game Asset Studio | Laufzeit-PNG | Offen (`draft`) |
| `umluftventilator_shop` | Equipment | `assets/sprites/equipment/equip_umluftventilator_shop.png` | Game Asset Studio | Laufzeit-PNG | Offen (`draft`) |
| `umluftventilator_ingame_base` | Equipment | `assets/sprites/equipment/equip_umluftventilator_ingame_base.png` | Game Asset Studio | Laufzeit-PNG | Offen (`draft`) |
| `equip_umluftventilator_anim_01` | Equipment | `assets/sprites/equipment/umluftventilator/equip_umluftventilator_anim_01.png` | Game Asset Studio | Laufzeit-PNG | Offen (`draft`) |
| `equip_umluftventilator_anim_02` | Equipment | `assets/sprites/equipment/umluftventilator/equip_umluftventilator_anim_02.png` | Game Asset Studio | Laufzeit-PNG | Offen (`draft`) |
| `equip_umluftventilator_anim_03` | Equipment | `assets/sprites/equipment/umluftventilator/equip_umluftventilator_anim_03.png` | Game Asset Studio | Laufzeit-PNG | Offen (`draft`) |
| `equip_umluftventilator_anim_04` | Equipment | `assets/sprites/equipment/umluftventilator/equip_umluftventilator_anim_04.png` | Game Asset Studio | Laufzeit-PNG | Offen (`draft`) |
| `equip_umluftventilator_anim_05` | Equipment | `assets/sprites/equipment/umluftventilator/equip_umluftventilator_anim_05.png` | Game Asset Studio | Laufzeit-PNG | Offen (`draft`) |
| `equip_umluftventilator_anim_06` | Equipment | `assets/sprites/equipment/umluftventilator/equip_umluftventilator_anim_06.png` | Game Asset Studio | Laufzeit-PNG | Offen (`draft`) |
| `equip_umluftventilator_anim_07` | Equipment | `assets/sprites/equipment/umluftventilator/equip_umluftventilator_anim_07.png` | Game Asset Studio | Laufzeit-PNG | Offen (`draft`) |
| `equip_umluftventilator_anim_08` | Equipment | `assets/sprites/equipment/umluftventilator/equip_umluftventilator_anim_08.png` | Game Asset Studio | Laufzeit-PNG | Offen (`draft`) |
| `flexschlauch_shop` | Equipment | `assets/sprites/equipment/equip_flexschlauch_shop.png` | Game Asset Studio | Laufzeit-PNG | Offen (`draft`) |
| `flexschlauch_ingame` | Equipment | `assets/sprites/equipment/equip_flexschlauch_ingame.png` | Game Asset Studio | Laufzeit-PNG | Offen (`draft`) |
| `gegenstaende_master_sheet` | Master-/Quellbilder | `assets/source/generated/gegenstaende/master_sheet.png` | Game Asset Studio | Quell-/Master-PNG | Offen (`draft`) |
| `gegenstand_buch_lernen` | Gegenstände | `assets/sprites/gegenstaende/gegenstand_buch_lernen.png` | Game Asset Studio | Laufzeit-PNG | Offen (`draft`) |
| `gegenstand_stern_voll` | Gegenstände | `assets/sprites/gegenstaende/gegenstand_stern_voll.png` | Game Asset Studio | Laufzeit-PNG | Offen (`draft`) |
| `gegenstand_stern_leer` | Gegenstände | `assets/sprites/gegenstaende/gegenstand_stern_leer.png` | Game Asset Studio | Laufzeit-PNG | Offen (`draft`) |
| `gegenstand_buero_klemmbrett` | Gegenstände | `assets/sprites/gegenstaende/gegenstand_buero_klemmbrett.png` | Game Asset Studio | Laufzeit-PNG | Offen (`draft`) |
| `ui_status_icons_master_sheet` | Master-/Quellbilder | `assets/source/generated/ui/status_icons_master_sheet.png` | Game Asset Studio | Quell-/Master-PNG | Offen (`draft`) |
| `ui_icon_wasser` | UI-Icons | `assets/ui/icons/ui_icon_wasser.png` | Game Asset Studio | Laufzeit-PNG | Offen (`draft`) |
| `ui_icon_naehrstoffe` | UI-Icons | `assets/ui/icons/ui_icon_naehrstoffe.png` | Game Asset Studio | Laufzeit-PNG | Offen (`draft`) |
| `ui_icon_licht` | UI-Icons | `assets/ui/icons/ui_icon_licht.png` | Game Asset Studio | Laufzeit-PNG | Offen (`draft`) |
| `ui_icon_temperatur` | UI-Icons | `assets/ui/icons/ui_icon_temperatur.png` | Game Asset Studio | Laufzeit-PNG | Offen (`draft`) |
| `ui_icon_luftfeuchte` | UI-Icons | `assets/ui/icons/ui_icon_luftfeuchte.png` | Game Asset Studio | Laufzeit-PNG | Offen (`draft`) |
| `ui_icon_gesundheit` | UI-Icons | `assets/ui/icons/ui_icon_gesundheit.png` | Game Asset Studio | Laufzeit-PNG | Offen (`draft`) |
| `ui_icon_stress` | UI-Icons | `assets/ui/icons/ui_icon_stress.png` | Game Asset Studio | Laufzeit-PNG | Offen (`draft`) |
| `ui_icon_coin` | UI-Icons | `assets/ui/icons/ui_icon_coin.png` | Game Asset Studio | Laufzeit-PNG | Offen (`draft`) |
| `ui_icon_pruefung` | UI-Icons | `assets/ui/icons/ui_icon_pruefung.png` | Game Asset Studio | Laufzeit-PNG | Offen (`draft`) |
| `ui_icon_tagebuch` | UI-Icons | `assets/ui/icons/ui_icon_tagebuch.png` | Game Asset Studio | Laufzeit-PNG | Offen (`draft`) |
| `ui_icon_stern_voll` | UI-Icons | `assets/ui/icons/ui_icon_stern_voll.png` | Game Asset Studio | Laufzeit-PNG | Offen (`draft`) |
| `ui_icon_stern_leer` | UI-Icons | `assets/ui/icons/ui_icon_stern_leer.png` | Game Asset Studio | Laufzeit-PNG | Offen (`draft`) |
| `thermo_hygrometer_shop` | Equipment | `assets/sprites/equipment/equip_thermo_hygrometer_shop.png` | Game Asset Studio | Laufzeit-PNG | Offen (`draft`) |
| `timer_switch_shop` | Equipment | `assets/sprites/equipment/equip_timer_switch_shop.png` | Game Asset Studio | Laufzeit-PNG | Offen (`draft`) |
| `plant_pot_small_shop` | Equipment | `assets/sprites/equipment/equip_plant_pot_small_shop.png` | Game Asset Studio | Laufzeit-PNG | Offen (`draft`) |
| `plant_pot_large_shop` | Equipment | `assets/sprites/equipment/equip_plant_pot_large_shop.png` | Game Asset Studio | Laufzeit-PNG | Offen (`draft`) |
| `watering_can_shop` | Equipment | `assets/sprites/equipment/equip_watering_can_shop.png` | Game Asset Studio | Laufzeit-PNG | Offen (`draft`) |
| `soil_bag_shop` | Equipment | `assets/sprites/equipment/equip_soil_bag_shop.png` | Game Asset Studio | Laufzeit-PNG | Offen (`draft`) |
| `pruning_scissors_shop` | Equipment | `assets/sprites/equipment/equip_pruning_scissors_shop.png` | Game Asset Studio | Laufzeit-PNG | Offen (`draft`) |
| `drying_net_shop` | Equipment | `assets/sprites/equipment/equip_drying_net_shop.png` | Game Asset Studio | Laufzeit-PNG | Offen (`draft`) |
| `nutrient_growth_bottle_shop` | Equipment | `assets/sprites/equipment/equip_nutrient_growth_bottle_shop.png` | Game Asset Studio | Laufzeit-PNG | Offen (`draft`) |
| `nutrient_bloom_bottle_shop` | Equipment | `assets/sprites/equipment/equip_nutrient_bloom_bottle_shop.png` | Game Asset Studio | Laufzeit-PNG | Offen (`draft`) |
| `storage_jar_shop` | Equipment | `assets/sprites/equipment/equip_storage_jar_shop.png` | Game Asset Studio | Laufzeit-PNG | Offen (`draft`) |
| `digital_scale_shop` | Equipment | `assets/sprites/equipment/equip_digital_scale_shop.png` | Game Asset Studio | Laufzeit-PNG | Offen (`draft`) |
| `shop_category_icons_master_sheet` | Master-/Quellbilder | `assets/source/generated/shop/shop_category_icons_master_sheet.png` | Game Asset Studio | Quell-/Master-PNG | Offen (`draft`) |
| `shop_kategorie_genetik` | Shop-Kategorien | `assets/sprites/shop/categories/shop_kategorie_genetik.png` | Game Asset Studio | Laufzeit-PNG | Offen (`draft`) |
| `shop_kategorie_substrat` | Shop-Kategorien | `assets/sprites/shop/categories/shop_kategorie_substrat.png` | Game Asset Studio | Laufzeit-PNG | Offen (`draft`) |
| `shop_kategorie_licht` | Shop-Kategorien | `assets/sprites/shop/categories/shop_kategorie_licht.png` | Game Asset Studio | Laufzeit-PNG | Offen (`draft`) |
| `shop_kategorie_klima` | Shop-Kategorien | `assets/sprites/shop/categories/shop_kategorie_klima.png` | Game Asset Studio | Laufzeit-PNG | Offen (`draft`) |
| `shop_kategorie_bewaesserung` | Shop-Kategorien | `assets/sprites/shop/categories/shop_kategorie_bewaesserung.png` | Game Asset Studio | Laufzeit-PNG | Offen (`draft`) |
| `shop_kategorie_naehrstoffe` | Shop-Kategorien | `assets/sprites/shop/categories/shop_kategorie_naehrstoffe.png` | Game Asset Studio | Laufzeit-PNG | Offen (`draft`) |
| `shop_kategorie_ernte` | Shop-Kategorien | `assets/sprites/shop/categories/shop_kategorie_ernte.png` | Game Asset Studio | Laufzeit-PNG | Offen (`draft`) |
| `tent_padlock_shop` | Equipment | `assets/sprites/equipment/equip_tent_padlock_shop.png` | Game Asset Studio | Laufzeit-PNG | Offen (`draft`) |
| `lockable_storage_box_shop` | Equipment | `assets/sprites/equipment/equip_lockable_storage_box_shop.png` | Game Asset Studio | Laufzeit-PNG | Offen (`draft`) |
| `seed_packet_regular_shop` | Equipment | `assets/sprites/equipment/equip_seed_packet_regular_shop.png` | Game Asset Studio | Laufzeit-PNG | Offen (`draft`) |
| `seed_packet_violet_variant_shop` | Equipment | `assets/sprites/equipment/equip_seed_packet_violet_variant_shop.png` | Game Asset Studio | Laufzeit-PNG | Offen (`draft`) |
| `shop_npc_portraits_master_sheet` | Master-/Quellbilder | `assets/source/generated/shop/shop_npc_portraits_master_sheet.png` | Game Asset Studio | Quell-/Master-PNG | Offen (`draft`) |
| `shop_npc_neutral` | Shop-Porträts | `assets/sprites/shop/npc/shop_npc_neutral.png` | Game Asset Studio | Laufzeit-PNG | Offen (`draft`) |
| `shop_npc_happy` | Shop-Porträts | `assets/sprites/shop/npc/shop_npc_happy.png` | Game Asset Studio | Laufzeit-PNG | Offen (`draft`) |
| `shop_npc_surprised` | Shop-Porträts | `assets/sprites/shop/npc/shop_npc_surprised.png` | Game Asset Studio | Laufzeit-PNG | Offen (`draft`) |
| `seed_bank_emblems_master_sheet` | Master-/Quellbilder | `assets/source/generated/shop/seed_bank_emblems_master_sheet.png` | Game Asset Studio | Quell-/Master-PNG | Offen (`draft`) |
| `shop_samenbank_01` | Samenbank-Symbole | `assets/sprites/shop/seed_banks/shop_samenbank_01.png` | Game Asset Studio | Laufzeit-PNG | Offen (`draft`) |
| `shop_samenbank_02` | Samenbank-Symbole | `assets/sprites/shop/seed_banks/shop_samenbank_02.png` | Game Asset Studio | Laufzeit-PNG | Offen (`draft`) |
| `shop_samenbank_03` | Samenbank-Symbole | `assets/sprites/shop/seed_banks/shop_samenbank_03.png` | Game Asset Studio | Laufzeit-PNG | Offen (`draft`) |
| `course_indoor_basics_icons_master_sheet` | Master-/Quellbilder | `assets/source/generated/courses/course_indoor_basics_icons_master_sheet.png` | Game Asset Studio | Quell-/Master-PNG | Offen (`draft`) |
| `kurs_cover_indoor_basics` | Kurs-Icons | `assets/sprites/courses/kurs_cover_indoor_basics.png` | Game Asset Studio | Laufzeit-PNG | Offen (`draft`) |
| `kurs_teil_1_icon` | Kurs-Icons | `assets/sprites/courses/kurs_teil_1_icon.png` | Game Asset Studio | Laufzeit-PNG | Offen (`draft`) |
| `kurs_teil_2_icon` | Kurs-Icons | `assets/sprites/courses/kurs_teil_2_icon.png` | Game Asset Studio | Laufzeit-PNG | Offen (`draft`) |
| `kurs_teil_3_icon` | Kurs-Icons | `assets/sprites/courses/kurs_teil_3_icon.png` | Game Asset Studio | Laufzeit-PNG | Offen (`draft`) |
| `kurs_teil_4_icon` | Kurs-Icons | `assets/sprites/courses/kurs_teil_4_icon.png` | Game Asset Studio | Laufzeit-PNG | Offen (`draft`) |
| `kurs_teil_5_icon` | Kurs-Icons | `assets/sprites/courses/kurs_teil_5_icon.png` | Game Asset Studio | Laufzeit-PNG | Offen (`draft`) |
| `kurs_teil_6_icon` | Kurs-Icons | `assets/sprites/courses/kurs_teil_6_icon.png` | Game Asset Studio | Laufzeit-PNG | Offen (`draft`) |
| `kurs_teil_7_icon` | Kurs-Icons | `assets/sprites/courses/kurs_teil_7_icon.png` | Game Asset Studio | Laufzeit-PNG | Offen (`draft`) |
| `jobs_warehouse_props_master_sheet` | Master-/Quellbilder | `assets/source/generated/jobs/jobs_warehouse_props_master_sheet.png` | Game Asset Studio | Quell-/Master-PNG | Offen (`draft`) |
| `job_lager_prop_kartons` | Job-Props | `assets/sprites/jobs/warehouse/job_lager_prop_kartons.png` | Game Asset Studio | Laufzeit-PNG | Offen (`draft`) |
| `job_lager_prop_hubwagen` | Job-Props | `assets/sprites/jobs/warehouse/job_lager_prop_hubwagen.png` | Game Asset Studio | Laufzeit-PNG | Offen (`draft`) |
| `job_lager_prop_palette` | Job-Props | `assets/sprites/jobs/warehouse/job_lager_prop_palette.png` | Game Asset Studio | Laufzeit-PNG | Offen (`draft`) |
| `disposal_assets_master_sheet` | Master-/Quellbilder | `assets/source/generated/disposal/disposal_assets_master_sheet.png` | Game Asset Studio | Quell-/Master-PNG | Offen (`draft`) |
| `entsorgung_biotonne_offen` | Entsorgung | `assets/sprites/entsorgung/entsorgung_biotonne_offen.png` | Game Asset Studio | Laufzeit-PNG | Offen (`draft`) |
| `entsorgung_garten_sack` | Entsorgung | `assets/sprites/entsorgung/entsorgung_garten_sack.png` | Game Asset Studio | Laufzeit-PNG | Offen (`draft`) |
| `entsorgung_zerkleinern_icon` | Entsorgung | `assets/sprites/entsorgung/entsorgung_zerkleinern_icon.png` | Game Asset Studio | Laufzeit-PNG | Offen (`draft`) |
| `course_lesson_2_tent_icon_source` | Master-/Quellbilder | `assets/source/generated/courses/kurs_teil_2_icon_replacement.png` | Game Asset Studio | Quell-/Master-PNG | Offen (`draft`) |
| `ernte_trocknung_haengend` | Ernte-Props | `assets/sprites/pflanzen/ernte_trocknung_haengend.png` | Game Asset Studio | Laufzeit-PNG | Offen (`draft`) |
| `ernte_glas_leer` | Ernte-Props | `assets/sprites/pflanzen/ernte_glas_leer.png` | Game Asset Studio | Laufzeit-PNG | Offen (`draft`) |
| `ernte_glas_voll` | Ernte-Props | `assets/sprites/pflanzen/ernte_glas_voll.png` | Game Asset Studio | Laufzeit-PNG | Offen (`draft`) |
| `ernte_trockennetz_rahmen` | Ernte-Props | `assets/sprites/pflanzen/ernte_trockennetz_rahmen.png` | Game Asset Studio | Laufzeit-PNG | Offen (`draft`) |
| `plant_growth_vegetative_master_v1` | Master-/Quellbilder | `assets/source/generated/pflanzen/plant_growth_vegetative_master_v1.png` | Game Asset Studio | Quell-/Master-PNG | Offen (`draft`) |
| `pflanze_veg1_gesund` | Pflanzenkörper | `assets/sprites/pflanzen/pflanze_veg1_gesund.png` | Game Asset Studio | Laufzeit-PNG | Offen (`draft`) |
| `pflanze_veg2_gesund` | Pflanzenkörper | `assets/sprites/pflanzen/pflanze_veg2_gesund.png` | Game Asset Studio | Laufzeit-PNG | Offen (`draft`) |
| `pflanze_veg3_gesund` | Pflanzenkörper | `assets/sprites/pflanzen/pflanze_veg3_gesund.png` | Game Asset Studio | Laufzeit-PNG | Offen (`draft`) |
| `pflanze_vorbluete_gesund` | Pflanzenkörper | `assets/sprites/pflanzen/pflanze_vorbluete_gesund.png` | Game Asset Studio | Laufzeit-PNG | Offen (`draft`) |
| `plant_growth_early_master_v1` | Master-/Quellbilder | `assets/source/generated/pflanzen/plant_growth_early_master_v1.png` | Game Asset Studio | Quell-/Master-PNG | Offen (`draft`) |
| `plant_growth_flowering_master_v1` | Master-/Quellbilder | `assets/source/generated/pflanzen/plant_growth_flowering_master_v1.png` | Game Asset Studio | Quell-/Master-PNG | Offen (`draft`) |
| `pflanze_samen_gesund` | Pflanzenkörper | `assets/sprites/pflanzen/pflanze_samen_gesund.png` | Game Asset Studio | Laufzeit-PNG | Offen (`draft`) |
| `pflanze_keimling_gesund` | Pflanzenkörper | `assets/sprites/pflanzen/pflanze_keimling_gesund.png` | Game Asset Studio | Laufzeit-PNG | Offen (`draft`) |
| `pflanze_saemling_gesund` | Pflanzenkörper | `assets/sprites/pflanzen/pflanze_saemling_gesund.png` | Game Asset Studio | Laufzeit-PNG | Offen (`draft`) |
| `pflanze_bluete1_gesund` | Pflanzenkörper | `assets/sprites/pflanzen/pflanze_bluete1_gesund.png` | Game Asset Studio | Laufzeit-PNG | Offen (`draft`) |
| `pflanze_bluete2_gesund` | Pflanzenkörper | `assets/sprites/pflanzen/pflanze_bluete2_gesund.png` | Game Asset Studio | Laufzeit-PNG | Offen (`draft`) |
| `pflanze_bluete3_gesund` | Pflanzenkörper | `assets/sprites/pflanzen/pflanze_bluete3_gesund.png` | Game Asset Studio | Laufzeit-PNG | Offen (`draft`) |

