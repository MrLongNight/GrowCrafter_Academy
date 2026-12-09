# MVP Asset-Status – GrowCrafter Academy

Stand: 09.12.2026 · Basis: `main` nach K3-/K10-Assetbereinigung.

Diese Liste ist der aktuelle Asset-Tracker. Der verbindliche Sollwert von ca. 140 Laufzeit-Sprites stammt aus `docs/ASSETS.md` §4. Sie enthält Laufzeit-Sprites sowie Quell-/Masterbilder; beides wird deshalb getrennt gezählt.

## Gesamtfortschritt

| Kennzahl | Stand |
|---|---:|
| Laufzeit-PNGs im Repo (`assets/sprites/**` + `assets/ui/**`) | **76 / ca. 140** |
| Grober Laufzeit-Fortschritt | **54,3 %** |
| Manifest-Einträge gesamt | **83** |
| Quell-/Master-PNGs im Archiv | **6** |
| Manifest-Einträge im Repo | **83 / 83** |
| Final visuell freigegeben | **0** |
| Sichtprüfung offen (`draft`) | **83** |

## Status nach Kategorie

| Kategorie | Manifest-Einträge | Im Repo | Generierungs-/Importstatus | Sichtprüfung |
|---|---:|---:|---|---|
| Equipment | 31 | 31 | Laufzeit-Assets und zugehörige Master vorhanden | Offen |
| Pflanzen | 22 | 22 | Laufzeit-Assets und zugehörige Master vorhanden | Offen |
| UI-Icons | 12 | 12 | Laufzeit-Assets und zugehörige Master vorhanden | Offen |
| Gegenstände | 5 | 5 | Laufzeit-Assets und zugehörige Master vorhanden | Offen |
| Shop-Kategorien | 7 | 7 | 3×3-Master: Ernte-Icon liegt in Zelle 8; Zellen 7 und 9 bleiben leer | Offen |
| Master/Quellbild | 6 | 6 | Originale/Archivdateien vorhanden | Offen |

## Status-Legende

- **Generiert/übernommen:** Quelldatei ist erstellt bzw. eingebracht und im Manifest erfasst.
- **Im Repo:** Datei liegt im aktuell geprüften `main`-Tree.
- **Pipeline erfolgreich:** GitHub Action Nr. 97–100 lief erfolgreich; die Laufzeit-Sprites wurden zugeschnitten/normalisiert und Alpha wird übernommen oder durch den konfigurierten Chroma-Key erzeugt.
- **Sichtprüfung offen:** Technischer Import ist kein Ersatz für die manuelle Kontrolle von Stil, Motiv, Kanten, unerwünschten Schatten und Maßstab. `draft` bleibt bestehen, bis das Asset sichtbar geprüft und ausdrücklich freigegeben wurde.

## Vollständige Einzelübersicht

| Asset-ID | Kategorie | Datei im Repo | Quelle | Generierung/Import | Visuelle Freigabe |
|---|---|---|---|---|---|
| `grow_tent_closed` | Equipment | `assets/sprites/equipment/growzelt_geschlossen_leer.png` | User-Upload | Laufzeit-PNG vorhanden | Offen (draft) |
| `grow_tent_open` | Equipment | `assets/sprites/equipment/growzelt_offen_leer.png` | User-Upload | Laufzeit-PNG vorhanden | Offen (draft) |
| `plant_growth_master_sheet` | Master/Quellbild | `assets/source/generated/plant_growth_master_sheet.png` | ChatGPT | Quellbild/Archiv im Repo | Offen (draft) |
| `game_status_icon_master_sheet` | Master/Quellbild | `assets/source/generated/game_status_icon_master_sheet.png` | ChatGPT | Quellbild/Archiv im Repo | Offen (draft) |
| `thermo_hygrometer_background_removal_test` | Master/Quellbild | `assets/source/generated/thermo_hygrometer_background_removal_test.png` | Game Asset Studio | QA-Testquelle im Archiv; kein Runtime-Import | Nur Testfixture; keine visuelle Freigabe |
| `led_lampe_shop` | Equipment | `assets/sprites/equipment/equip_led_lampe_shop.png` | Game Asset Studio | Laufzeit-PNG vorhanden | Offen (draft) |
| `led_lampe_ingame_off` | Equipment | `assets/sprites/equipment/equip_led_lampe_ingame_off.png` | Game Asset Studio | Laufzeit-PNG vorhanden | Offen (draft) |
| `led_lampe_ingame_on` | Equipment | `assets/sprites/equipment/equip_led_lampe_ingame_on.png` | Game Asset Studio | Laufzeit-PNG vorhanden | Offen (draft) |
| `abluftventilator_shop` | Equipment | `assets/sprites/equipment/equip_abluftventilator_shop.png` | Game Asset Studio | Laufzeit-PNG vorhanden | Offen (draft) |
| `aktivkohlefilter_shop` | Equipment | `assets/sprites/equipment/equip_aktivkohlefilter_shop.png` | Game Asset Studio | Laufzeit-PNG vorhanden | Offen (draft) |
| `umluftventilator_shop` | Equipment | `assets/sprites/equipment/equip_umluftventilator_shop.png` | Game Asset Studio | Laufzeit-PNG vorhanden | Offen (draft) |
| `umluftventilator_ingame_base` | Equipment | `assets/sprites/equipment/equip_umluftventilator_ingame_base.png` | Game Asset Studio | Laufzeit-PNG vorhanden | Offen (draft) |
| `equip_umluftventilator_anim_01` | Equipment | `assets/sprites/equipment/umluftventilator/equip_umluftventilator_anim_01.png` | Game Asset Studio | Laufzeit-PNG vorhanden | Offen (draft) |
| `equip_umluftventilator_anim_02` | Equipment | `assets/sprites/equipment/umluftventilator/equip_umluftventilator_anim_02.png` | Game Asset Studio | Laufzeit-PNG vorhanden | Offen (draft) |
| `equip_umluftventilator_anim_03` | Equipment | `assets/sprites/equipment/umluftventilator/equip_umluftventilator_anim_03.png` | Game Asset Studio | Laufzeit-PNG vorhanden | Offen (draft) |
| `equip_umluftventilator_anim_04` | Equipment | `assets/sprites/equipment/umluftventilator/equip_umluftventilator_anim_04.png` | Game Asset Studio | Laufzeit-PNG vorhanden | Offen (draft) |
| `equip_umluftventilator_anim_05` | Equipment | `assets/sprites/equipment/umluftventilator/equip_umluftventilator_anim_05.png` | Game Asset Studio | Laufzeit-PNG vorhanden | Offen (draft) |
| `equip_umluftventilator_anim_06` | Equipment | `assets/sprites/equipment/umluftventilator/equip_umluftventilator_anim_06.png` | Game Asset Studio | Laufzeit-PNG vorhanden | Offen (draft) |
| `equip_umluftventilator_anim_07` | Equipment | `assets/sprites/equipment/umluftventilator/equip_umluftventilator_anim_07.png` | Game Asset Studio | Laufzeit-PNG vorhanden | Offen (draft) |
| `equip_umluftventilator_anim_08` | Equipment | `assets/sprites/equipment/umluftventilator/equip_umluftventilator_anim_08.png` | Game Asset Studio | Laufzeit-PNG vorhanden | Offen (draft) |
| `flexschlauch_shop` | Equipment | `assets/sprites/equipment/equip_flexschlauch_shop.png` | Game Asset Studio | Laufzeit-PNG vorhanden | Offen (draft) |
| `flexschlauch_ingame` | Equipment | `assets/sprites/equipment/equip_flexschlauch_ingame.png` | Game Asset Studio | Laufzeit-PNG vorhanden | Offen (draft) |
| `gegenstaende_master_sheet` | Gegenstände | `assets/source/generated/gegenstaende/master_sheet.png` | Game Asset Studio | Quellbild/Archiv im Repo | Offen (draft) |
| `gegenstand_buch_lernen` | Gegenstände | `assets/sprites/gegenstaende/gegenstand_buch_lernen.png` | Game Asset Studio | Laufzeit-PNG vorhanden | Offen (draft) |
| `gegenstand_stern_voll` | Gegenstände | `assets/sprites/gegenstaende/gegenstand_stern_voll.png` | Game Asset Studio | Laufzeit-PNG vorhanden | Offen (draft) |
| `gegenstand_stern_leer` | Gegenstände | `assets/sprites/gegenstaende/gegenstand_stern_leer.png` | Game Asset Studio | Laufzeit-PNG vorhanden | Offen (draft) |
| `gegenstand_buero_klemmbrett` | Gegenstände | `assets/sprites/gegenstaende/gegenstand_buero_klemmbrett.png` | Game Asset Studio | Laufzeit-PNG vorhanden | Offen (draft) |
| `ui_status_icons_master_sheet` | Master/Quellbild | `assets/source/generated/ui/status_icons_master_sheet.png` | Game Asset Studio | Quellbild/Archiv im Repo | Offen (draft) |
| `ui_icon_wasser` | UI-Icons | `assets/ui/icons/ui_icon_wasser.png` | Game Asset Studio | Laufzeit-PNG vorhanden | Offen (draft) |
| `ui_icon_naehrstoffe` | UI-Icons | `assets/ui/icons/ui_icon_naehrstoffe.png` | Game Asset Studio | Laufzeit-PNG vorhanden | Offen (draft) |
| `ui_icon_licht` | UI-Icons | `assets/ui/icons/ui_icon_licht.png` | Game Asset Studio | Laufzeit-PNG vorhanden | Offen (draft) |
| `ui_icon_temperatur` | UI-Icons | `assets/ui/icons/ui_icon_temperatur.png` | Game Asset Studio | Laufzeit-PNG vorhanden | Offen (draft) |
| `ui_icon_luftfeuchte` | UI-Icons | `assets/ui/icons/ui_icon_luftfeuchte.png` | Game Asset Studio | Laufzeit-PNG vorhanden | Offen (draft) |
| `ui_icon_gesundheit` | UI-Icons | `assets/ui/icons/ui_icon_gesundheit.png` | Game Asset Studio | Laufzeit-PNG vorhanden | Offen (draft) |
| `ui_icon_stress` | UI-Icons | `assets/ui/icons/ui_icon_stress.png` | Game Asset Studio | Laufzeit-PNG vorhanden | Offen (draft) |
| `ui_icon_coin` | UI-Icons | `assets/ui/icons/ui_icon_coin.png` | Game Asset Studio | Laufzeit-PNG vorhanden | Offen (draft) |
| `ui_icon_pruefung` | UI-Icons | `assets/ui/icons/ui_icon_pruefung.png` | Game Asset Studio | Laufzeit-PNG vorhanden | Offen (draft) |
| `ui_icon_tagebuch` | UI-Icons | `assets/ui/icons/ui_icon_tagebuch.png` | Game Asset Studio | Laufzeit-PNG vorhanden | Offen (draft) |
| `ui_icon_stern_voll` | UI-Icons | `assets/ui/icons/ui_icon_stern_voll.png` | Game Asset Studio | Laufzeit-PNG vorhanden | Offen (draft) |
| `ui_icon_stern_leer` | UI-Icons | `assets/ui/icons/ui_icon_stern_leer.png` | Game Asset Studio | Laufzeit-PNG vorhanden | Offen (draft) |
| `plant_growth_master_sheet_v2` | Master/Quellbild | `assets/source/generated/plant_growth_master_sheet_v2.png` | Game Asset Studio | Quellbild/Archiv im Repo | Offen (draft) |
| `pflanze_keimling_gesund` | Pflanzen | `assets/sprites/pflanzen/pflanze_keimling_gesund.png` | Game Asset Studio | Laufzeit-PNG vorhanden | Offen (draft) |
| `pflanze_saemling_gesund` | Pflanzen | `assets/sprites/pflanzen/pflanze_saemling_gesund.png` | Game Asset Studio | Laufzeit-PNG vorhanden | Offen (draft) |
| `pflanze_veg1_gesund` | Pflanzen | `assets/sprites/pflanzen/pflanze_veg1_gesund.png` | Game Asset Studio | Laufzeit-PNG vorhanden | Offen (draft) |
| `pflanze_veg2_gesund` | Pflanzen | `assets/sprites/pflanzen/pflanze_veg2_gesund.png` | Game Asset Studio | Laufzeit-PNG vorhanden | Offen (draft) |
| `pflanze_bluete2_gesund` | Pflanzen | `assets/sprites/pflanzen/pflanze_bluete2_gesund.png` | Game Asset Studio | Laufzeit-PNG vorhanden | Offen (draft) |
| `pflanze_samen_gesund` | Pflanzen | `assets/sprites/pflanzen/pflanze_samen_gesund.png` | Game Asset Studio | Laufzeit-PNG vorhanden | Offen (draft) |
| `pflanze_vorbluete_gesund` | Pflanzen | `assets/sprites/pflanzen/pflanze_vorbluete_gesund.png` | Game Asset Studio | Laufzeit-PNG vorhanden | Offen (draft) |
| `pflanze_bluete1_gesund` | Pflanzen | `assets/sprites/pflanzen/pflanze_bluete1_gesund.png` | Game Asset Studio | Laufzeit-PNG vorhanden | Offen (draft) |
| `pflanze_bluete3_gesund` | Pflanzen | `assets/sprites/pflanzen/pflanze_bluete3_gesund.png` | Game Asset Studio | Laufzeit-PNG vorhanden | Offen (draft) |
| `pflanze_erntereif_gesund` | Pflanzen | `assets/sprites/pflanzen/pflanze_erntereif_gesund.png` | Game Asset Studio | Laufzeit-PNG vorhanden | Offen (draft) |
| `pflanze_veg2_welk` | Pflanzen | `assets/sprites/pflanzen/pflanze_veg2_welk.png` | Game Asset Studio | Laufzeit-PNG vorhanden | Offen (draft) |
| `pflanze_veg2_ueberwaessert` | Pflanzen | `assets/sprites/pflanzen/pflanze_veg2_ueberwaessert.png` | Game Asset Studio | Laufzeit-PNG vorhanden | Offen (draft) |
| `pflanze_veg2_mangel` | Pflanzen | `assets/sprites/pflanzen/pflanze_veg2_mangel.png` | Game Asset Studio | Laufzeit-PNG vorhanden | Offen (draft) |
| `pflanze_veg2_brand` | Pflanzen | `assets/sprites/pflanzen/pflanze_veg2_brand.png` | Game Asset Studio | Laufzeit-PNG vorhanden | Offen (draft) |
| `pflanze_veg2_hitze` | Pflanzen | `assets/sprites/pflanzen/pflanze_veg2_hitze.png` | Game Asset Studio | Laufzeit-PNG vorhanden | Offen (draft) |
| `pflanze_veg2_schimmel` | Pflanzen | `assets/sprites/pflanzen/pflanze_veg2_schimmel.png` | Game Asset Studio | Laufzeit-PNG vorhanden | Offen (draft) |
| `pflanze_bluete2_welk` | Pflanzen | `assets/sprites/pflanzen/pflanze_bluete2_welk.png` | Game Asset Studio | Laufzeit-PNG vorhanden | Offen (draft) |
| `pflanze_bluete2_ueberwaessert` | Pflanzen | `assets/sprites/pflanzen/pflanze_bluete2_ueberwaessert.png` | Game Asset Studio | Laufzeit-PNG vorhanden | Offen (draft) |
| `pflanze_bluete2_mangel` | Pflanzen | `assets/sprites/pflanzen/pflanze_bluete2_mangel.png` | Game Asset Studio | Laufzeit-PNG vorhanden | Offen (draft) |
| `pflanze_bluete2_brand` | Pflanzen | `assets/sprites/pflanzen/pflanze_bluete2_brand.png` | Game Asset Studio | Laufzeit-PNG vorhanden | Offen (draft) |
| `pflanze_bluete2_hitze` | Pflanzen | `assets/sprites/pflanzen/pflanze_bluete2_hitze.png` | Game Asset Studio | Laufzeit-PNG vorhanden | Offen (draft) |
| `pflanze_bluete2_schimmel` | Pflanzen | `assets/sprites/pflanzen/pflanze_bluete2_schimmel.png` | Game Asset Studio | Laufzeit-PNG vorhanden | Offen (draft) |
| `thermo_hygrometer_shop` | Equipment | `assets/sprites/equipment/equip_thermo_hygrometer_shop.png` | Game Asset Studio | Laufzeit-PNG vorhanden | Offen (draft) |
| `timer_switch_shop` | Equipment | `assets/sprites/equipment/equip_timer_switch_shop.png` | Game Asset Studio | Laufzeit-PNG vorhanden | Offen (draft) |
| `plant_pot_small_shop` | Equipment | `assets/sprites/equipment/equip_plant_pot_small_shop.png` | Game Asset Studio | Laufzeit-PNG vorhanden | Offen (draft) |
| `plant_pot_large_shop` | Equipment | `assets/sprites/equipment/equip_plant_pot_large_shop.png` | Game Asset Studio | Laufzeit-PNG vorhanden | Offen (draft) |
| `watering_can_shop` | Equipment | `assets/sprites/equipment/equip_watering_can_shop.png` | Game Asset Studio | Laufzeit-PNG vorhanden | Offen (draft) |
| `soil_bag_shop` | Equipment | `assets/sprites/equipment/equip_soil_bag_shop.png` | Game Asset Studio | Laufzeit-PNG vorhanden | Offen (draft) |
| `pruning_scissors_shop` | Equipment | `assets/sprites/equipment/equip_pruning_scissors_shop.png` | Game Asset Studio | Laufzeit-PNG vorhanden | Offen (draft) |
| `drying_net_shop` | Equipment | `assets/sprites/equipment/equip_drying_net_shop.png` | Game Asset Studio | Laufzeit-PNG vorhanden | Offen (draft) |
| `nutrient_growth_bottle_shop` | Equipment | `assets/sprites/equipment/equip_nutrient_growth_bottle_shop.png` | Game Asset Studio | Laufzeit-PNG vorhanden | Offen (draft) |
| `nutrient_bloom_bottle_shop` | Equipment | `assets/sprites/equipment/equip_nutrient_bloom_bottle_shop.png` | Game Asset Studio | Laufzeit-PNG vorhanden | Offen (draft) |
| `storage_jar_shop` | Equipment | `assets/sprites/equipment/equip_storage_jar_shop.png` | Game Asset Studio | Laufzeit-PNG vorhanden | Offen (draft) |
| `digital_scale_shop` | Equipment | `assets/sprites/equipment/equip_digital_scale_shop.png` | Game Asset Studio | Laufzeit-PNG vorhanden | Offen (draft) |
| `shop_category_icons_master_sheet` | Master/Quellbild | `assets/source/generated/shop/shop_category_icons_master_sheet.png` | Game Asset Studio | Quellbild/Archiv im Repo | Offen (draft) |
| `shop_kategorie_genetik` | Shop-Kategorien | `assets/sprites/shop/categories/shop_kategorie_genetik.png` | Game Asset Studio | Laufzeit-PNG vorhanden | Offen (draft) |
| `shop_kategorie_substrat` | Shop-Kategorien | `assets/sprites/shop/categories/shop_kategorie_substrat.png` | Game Asset Studio | Laufzeit-PNG vorhanden | Offen (draft) |
| `shop_kategorie_licht` | Shop-Kategorien | `assets/sprites/shop/categories/shop_kategorie_licht.png` | Game Asset Studio | Laufzeit-PNG vorhanden | Offen (draft) |
| `shop_kategorie_klima` | Shop-Kategorien | `assets/sprites/shop/categories/shop_kategorie_klima.png` | Game Asset Studio | Laufzeit-PNG vorhanden | Offen (draft) |
| `shop_kategorie_bewaesserung` | Shop-Kategorien | `assets/sprites/shop/categories/shop_kategorie_bewaesserung.png` | Game Asset Studio | Laufzeit-PNG vorhanden | Offen (draft) |
| `shop_kategorie_naehrstoffe` | Shop-Kategorien | `assets/sprites/shop/categories/shop_kategorie_naehrstoffe.png` | Game Asset Studio | Laufzeit-PNG vorhanden | Offen (draft) |
| `shop_kategorie_ernte` | Shop-Kategorien | `assets/sprites/shop/categories/shop_kategorie_ernte.png` | Game Asset Studio | Laufzeit-PNG vorhanden | Offen (draft) |

## Letzte Asset-Importläufe

| Workflow | Ergebnis |
|---|---|
| [Import Nr. 97](https://github.com/MrLongNight/GrowCrafter_Academy/actions/runs/48226425378) | Erfolgreich – erste vier neue Equipment-Sprites |
| [Import Nr. 98](https://github.com/MrLongNight/GrowCrafter_Academy/actions/runs/48226741050) | Erfolgreich – zweite Vierergruppe |
| [Import Nr. 99](https://github.com/MrLongNight/GrowCrafter_Academy/actions/runs/48228240795) | Erfolgreich – dritte Vierergruppe |
| [Import Nr. 100](https://github.com/MrLongNight/GrowCrafter_Academy/actions/runs/48228466962) | Erfolgreich – sieben Shop-Kategorie-Icons aus einem Master-Sheet |

QA-Artefakt des letzten Laufs: [growcrafter-asset-qa](https://github.com/MrLongNight/GrowCrafter_Academy/actions/runs/48228466962).

**Wichtig:** Die 76 vorhandenen Laufzeit-PNGs sind technisch importiert, aber alle 83 Manifest-Einträge stehen noch auf `draft`. Es gibt daher aktuell noch keine manuell visuell freigegebenen Assets.
