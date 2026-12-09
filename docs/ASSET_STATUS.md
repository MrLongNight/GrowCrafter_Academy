# MVP Asset-Status – GrowCrafter Academy

Stand: 09.12.2026 · Letzter erfolgreicher Gefäß-Import: [GitHub Actions Run 48330347238](https://github.com/MrLongNight/GrowCrafter_Academy/actions/runs/48330347238); vollständiger 16er-Gefäß-Import: [Run 48328892747](https://github.com/MrLongNight/GrowCrafter_Academy/actions/runs/48328892747).

Dieser Tracker wird anhand des aktuellen GitHub-Repositories und des Asset-Manifests abgeleitet. Technische Verarbeitung und visuelle Freigabe werden getrennt gezählt.

## Gesamtfortschritt

| Kennzahl | Stand |
|---|---:|
| Laufzeit-PNGs in `assets/sprites/**` und `assets/ui/**` | **125** |
| Laufzeit-Fortschritt gegen bisherigen Richtwert von ca. 140 | **89.3 %** |
| Quell-/Master-PNGs in `assets/source/generated/**` | **74** |
| Manifest-Einträge | **145** |
| Manifest-Einträge mit aktueller Datei im Repo | **145 / 145** |
| Visuell final freigegeben | **0** |
| Sichtprüfung offen (`draft`) | **145** |

## Laufzeit-Assets nach Kategorie

| Kategorie | PNG-Dateien | Sichtprüfung |
|---|---:|---|
| Equipment | 35 | Offen |
| Pflanzenkörper | 23 | Offen |
| Leere Gefäße | 4 | Offen |
| Gefäße mit Medium | 16 | Offen |
| Ernte-Props | 4 | Offen |
| UI-Icons | 12 | Offen |
| Gegenstände | 4 | Offen |
| Shop-Kategorien | 7 | Offen |
| Shop-Porträts | 3 | Offen |
| Samenbank-Symbole | 3 | Offen |
| Kurs-Icons | 8 | Offen |
| Job-Props | 3 | Offen |
| Entsorgung | 3 | Offen |
| **Gesamt** | **125** | **Offen** |

## Pflanzen-Neuaufbau

| Asset-Gruppe | Stand |
|---|---:|
| Gesunde Pflanzenphasen | **11** – Samen, Keimling, Sämling, vier vegetative Größen, drei Blühstadien, Erntereife |
| Referenzbasierte Mangel-/Krankheitszustände | **12** – sechs Zustände für `veg2` und dieselben sechs für `bluete2` |
| Leere In-Game-Gefäße | **4** – Kunststoff/Stoff, jeweils klein/groß |
| Fertige Gefäße mit Medium | **16** – alle vier Gefäßtypen jeweils mit Erde, Kokos, Tonkugeln und Perlit-Erde |
| Nachernte-Props | **4** – Trocknung, leeres/volles Glas, Trockennetz-Rahmen |

**Gefäß-Aufbau:** Pflanzenkörper bleiben vollständig topf- und mediumfrei. Für die Gefäße gibt es vier leere Varianten sowie 16 fertige Gefäß-mit-Medium-Sprites (Kunststoff/Stoff × klein/groß × vier Medien). Im Spiel wird genau ein leeres oder gefülltes Gefäß-Sprite gewählt; das Medium wird nicht als separates Layer gerendert. Die früheren vier isolierten Medium-Sprites und ihr Master-Sheet wurden aus Repo und Manifest gelöscht. Keine Archivkopien dieser verworfenen Laufzeit-Assets.

**Charakter-Spike:** Das am 09.12. erzeugte Paper-Doll-Set wurde wegen des beanstandeten Stil-Mismatches vollständig aus Repo und Manifest entfernt. Es gibt derzeit keine Charakter-Sprites im Laufzeitordner; neue Charaktergenerierung muss zuerst exakt an die bestehenden Adult-Comic-Referenzen angepasst werden.

**Wichtig:** Alle **145** Manifest-Einträge stehen weiterhin auf `draft`. Die technischen Importe und Kontaktbogen-Kontrollen ersetzen nicht die abschließende Sichtfreigabe durch den Projektverantwortlichen.

### Pflanzenzyklus v2 – verworfen

Die vier v2-Testmotive für Vegetation/Vorblüte werden nicht übernommen. Sichtprüfung: Ab der mittleren Vegetationsstufe sind erneut unerwünschte Schatten sichtbar; die Motive erfüllen damit die Freistellungsanforderung nicht. Zusätzlich schlug [GitHub Actions Run 48348544968](https://github.com/MrLongNight/GrowCrafter_Academy/actions/runs/48348544968) beim Motiv `plant_growth_v2_bluete1_early` fehl: Nur 0,2 % der opaken Quellpixel wurden als Hintergrund erkannt; der konfigurierte Key-Farbton passte nicht zum tatsächlich gerenderten Hintergrund. Es wurde kein v2-Sprite importiert.

Die vier v2-Fehlversuche wurden aus Downloadliste, Verarbeitungsregeln und Manifest entfernt. Sie dürfen weder als Laufzeitgrafiken noch als Master-Referenzen verwendet werden. Die Neugenerierung startet erst wieder mit verfügbarer Game-Asset-Studio-Kapazität und verwendet die verbindliche Ordner-/Namenskonvention aus [ASSET_NAMING.md](ASSET_NAMING.md). Alle bestehenden Pflanzenbilder bleiben bis zum vollständigen Ersatz Altbestand und ungeprüft.

## Technische Verifikation der Pflanzen-Pipeline

| Bereich | Status | Nachweis |
|---|---|---|
| Blauer Hintergrund | Erfolgreich getestet | Real gerenderte Blautöne wurden gemessen; zwei getrennte Schlüssel entfernen Außen- und Innenflächen |
| Schwarzer Hintergrund | Erfolgreich getestet | Enge RGB-Abstandsprüfung mit Regressionstest; randverbundene Flächen werden entfernt, dunkelbraune Comic-Konturen bleiben erhalten |
| Vegetative Master | Erfolgreich | [Run 48301750830](https://github.com/MrLongNight/GrowCrafter_Academy/actions/runs/48301750830) |
| Frühe und Blüte-Master | Erfolgreich | [Run 48303095764](https://github.com/MrLongNight/GrowCrafter_Academy/actions/runs/48303095764) |
| Vegetative Zustände | Erfolgreich | [Runs 48304430107](https://github.com/MrLongNight/GrowCrafter_Academy/actions/runs/48304430107), [48305550413](https://github.com/MrLongNight/GrowCrafter_Academy/actions/runs/48305550413), [48305961698](https://github.com/MrLongNight/GrowCrafter_Academy/actions/runs/48305961698) |
| Blüte-Zustände | Erfolgreich | [Run 48306638162](https://github.com/MrLongNight/GrowCrafter_Academy/actions/runs/48306638162) |
| Leere Gefäße | Erfolgreich | Vier leere Gefäße Kunststoff/Stoff × klein/groß; [Run 48327713996](https://github.com/MrLongNight/GrowCrafter_Academy/actions/runs/48327713996) |
| Gefäße mit Medium | Erfolgreich | 16 freigestellte 512×512-RGBA-Sprites; pro Gefäßtyp alle vier Medien; Ersatz der großen Stofftopf-Perlit-Variante in [Run 48330347238](https://github.com/MrLongNight/GrowCrafter_Academy/actions/runs/48330347238) |
| Erntereife Pflanze | Erfolgreich | [Run 48308673368](https://github.com/MrLongNight/GrowCrafter_Academy/actions/runs/48308673368) |
| Einheitliche Laufzeitgröße | Erfolgreich | Alle importierten Pflanzen-/Layer-Sprites werden auf 512×512 RGBA normiert |
| Visuelle Endfreigabe | Offen | Die Kontaktbögen sind für die Sichtkontrolle vorbereitet; alle Einträge bleiben `draft` |

## Kontaktbögen zur Sichtprüfung

- Vegetative Wachstumsstufen: [Run 48301750830](https://github.com/MrLongNight/GrowCrafter_Academy/actions/runs/48301750830)
- Frühe Stadien und gesunde Blüte: [Run 48303095764](https://github.com/MrLongNight/GrowCrafter_Academy/actions/runs/48303095764)
- Vegetative Zustandsvarianten: [Runs 48304430107](https://github.com/MrLongNight/GrowCrafter_Academy/actions/runs/48304430107), [48305550413](https://github.com/MrLongNight/GrowCrafter_Academy/actions/runs/48305550413), [48305961698](https://github.com/MrLongNight/GrowCrafter_Academy/actions/runs/48305961698)
- Blüte-Zustände: [Run 48306638162](https://github.com/MrLongNight/GrowCrafter_Academy/actions/runs/48306638162)
- Gefäßvarianten leer/gefüllt: [Run 48328892747](https://github.com/MrLongNight/GrowCrafter_Academy/actions/runs/48328892747); korrigierte große Stofftopf-Perlit-Variante: [Run 48330347238](https://github.com/MrLongNight/GrowCrafter_Academy/actions/runs/48330347238)
- Erntereife Pflanzenstufe: [Run 48308673368](https://github.com/MrLongNight/GrowCrafter_Academy/actions/runs/48308673368)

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
| `pflanze_veg2_mangel` | Pflanzenkörper | `assets/sprites/pflanzen/pflanze_veg2_mangel.png` | Game Asset Studio | Laufzeit-PNG | Offen (`draft`) |
| `pflanze_veg2_welk` | Pflanzenkörper | `assets/sprites/pflanzen/pflanze_veg2_welk.png` | Game Asset Studio | Laufzeit-PNG | Offen (`draft`) |
| `pflanze_veg2_ueberwaessert` | Pflanzenkörper | `assets/sprites/pflanzen/pflanze_veg2_ueberwaessert.png` | Game Asset Studio | Laufzeit-PNG | Offen (`draft`) |
| `pflanze_veg2_brand` | Pflanzenkörper | `assets/sprites/pflanzen/pflanze_veg2_brand.png` | Game Asset Studio | Laufzeit-PNG | Offen (`draft`) |
| `pflanze_veg2_hitze` | Pflanzenkörper | `assets/sprites/pflanzen/pflanze_veg2_hitze.png` | Game Asset Studio | Laufzeit-PNG | Offen (`draft`) |
| `pflanze_veg2_schimmel` | Pflanzenkörper | `assets/sprites/pflanzen/pflanze_veg2_schimmel.png` | Game Asset Studio | Laufzeit-PNG | Offen (`draft`) |
| `pflanze_bluete2_welk` | Pflanzenkörper | `assets/sprites/pflanzen/pflanze_bluete2_welk.png` | Game Asset Studio | Laufzeit-PNG | Offen (`draft`) |
| `pflanze_bluete2_ueberwaessert` | Pflanzenkörper | `assets/sprites/pflanzen/pflanze_bluete2_ueberwaessert.png` | Game Asset Studio | Laufzeit-PNG | Offen (`draft`) |
| `pflanze_bluete2_mangel` | Pflanzenkörper | `assets/sprites/pflanzen/pflanze_bluete2_mangel.png` | Game Asset Studio | Laufzeit-PNG | Offen (`draft`) |
| `pflanze_bluete2_brand` | Pflanzenkörper | `assets/sprites/pflanzen/pflanze_bluete2_brand.png` | Game Asset Studio | Laufzeit-PNG | Offen (`draft`) |
| `pflanze_bluete2_hitze` | Pflanzenkörper | `assets/sprites/pflanzen/pflanze_bluete2_hitze.png` | Game Asset Studio | Laufzeit-PNG | Offen (`draft`) |
| `pflanze_bluete2_schimmel` | Pflanzenkörper | `assets/sprites/pflanzen/pflanze_bluete2_schimmel.png` | Game Asset Studio | Laufzeit-PNG | Offen (`draft`) |
| `plant_pots_ingame_master_v1` | Master-/Quellbilder | `assets/source/generated/pflanzen/plant_pots_ingame_master_v1.png` | Game Asset Studio | Quell-/Master-PNG | Offen (`draft`) |
| `topf_kunststoff_klein_medien_master_v1` | Master-/Quellbilder | `assets/source/generated/pflanzen/topf_kunststoff_klein_medien_master_v1.png` | Game Asset Studio | Quell-/Master-PNG | Offen (`draft`) |
| `topf_kunststoff_gross_medien_master_v1` | Master-/Quellbilder | `assets/source/generated/pflanzen/topf_kunststoff_gross_medien_master_v1.png` | Game Asset Studio | Quell-/Master-PNG | Offen (`draft`) |
| `topf_stoff_klein_medien_master_v1` | Master-/Quellbilder | `assets/source/generated/pflanzen/topf_stoff_klein_medien_master_v1.png` | Game Asset Studio | Quell-/Master-PNG | Offen (`draft`) |
| `topf_stoff_gross_medien_master_v1` | Master-/Quellbilder | `assets/source/generated/pflanzen/topf_stoff_gross_medien_master_v1.png` | Game Asset Studio | Quell-/Master-PNG | Offen (`draft`) |
| `topf_stoff_gross_perlit_erde_single_v1` | Master-/Quellbilder | `assets/source/generated/pflanzen/topf_stoff_gross_perlit_erde_single_v1.png` | Game Asset Studio | Quell-/Master-PNG | Offen (`draft`) |
| `pflanze_topf_kunststoff_klein` | Leere Gefäße | `assets/sprites/pflanzen/pflanze_topf_kunststoff_klein.png` | Game Asset Studio | Laufzeit-PNG | Offen (`draft`) |
| `pflanze_topf_kunststoff_gross` | Leere Gefäße | `assets/sprites/pflanzen/pflanze_topf_kunststoff_gross.png` | Game Asset Studio | Laufzeit-PNG | Offen (`draft`) |
| `pflanze_topf_stoff_klein` | Leere Gefäße | `assets/sprites/pflanzen/pflanze_topf_stoff_klein.png` | Game Asset Studio | Laufzeit-PNG | Offen (`draft`) |
| `pflanze_topf_stoff_gross` | Leere Gefäße | `assets/sprites/pflanzen/pflanze_topf_stoff_gross.png` | Game Asset Studio | Laufzeit-PNG | Offen (`draft`) |
| `pflanze_topf_kunststoff_klein_erde` | Gefäße mit Medium | `assets/sprites/pflanzen/pflanze_topf_kunststoff_klein_erde.png` | Game Asset Studio | Laufzeit-PNG | Offen (`draft`) |
| `pflanze_topf_kunststoff_klein_kokos` | Gefäße mit Medium | `assets/sprites/pflanzen/pflanze_topf_kunststoff_klein_kokos.png` | Game Asset Studio | Laufzeit-PNG | Offen (`draft`) |
| `pflanze_topf_kunststoff_klein_tonkugeln` | Gefäße mit Medium | `assets/sprites/pflanzen/pflanze_topf_kunststoff_klein_tonkugeln.png` | Game Asset Studio | Laufzeit-PNG | Offen (`draft`) |
| `pflanze_topf_kunststoff_klein_perlit_erde` | Gefäße mit Medium | `assets/sprites/pflanzen/pflanze_topf_kunststoff_klein_perlit_erde.png` | Game Asset Studio | Laufzeit-PNG | Offen (`draft`) |
| `pflanze_topf_kunststoff_gross_erde` | Gefäße mit Medium | `assets/sprites/pflanzen/pflanze_topf_kunststoff_gross_erde.png` | Game Asset Studio | Laufzeit-PNG | Offen (`draft`) |
| `pflanze_topf_kunststoff_gross_kokos` | Gefäße mit Medium | `assets/sprites/pflanzen/pflanze_topf_kunststoff_gross_kokos.png` | Game Asset Studio | Laufzeit-PNG | Offen (`draft`) |
| `pflanze_topf_kunststoff_gross_tonkugeln` | Gefäße mit Medium | `assets/sprites/pflanzen/pflanze_topf_kunststoff_gross_tonkugeln.png` | Game Asset Studio | Laufzeit-PNG | Offen (`draft`) |
| `pflanze_topf_kunststoff_gross_perlit_erde` | Gefäße mit Medium | `assets/sprites/pflanzen/pflanze_topf_kunststoff_gross_perlit_erde.png` | Game Asset Studio | Laufzeit-PNG | Offen (`draft`) |
| `pflanze_topf_stoff_klein_erde` | Gefäße mit Medium | `assets/sprites/pflanzen/pflanze_topf_stoff_klein_erde.png` | Game Asset Studio | Laufzeit-PNG | Offen (`draft`) |
| `pflanze_topf_stoff_klein_kokos` | Gefäße mit Medium | `assets/sprites/pflanzen/pflanze_topf_stoff_klein_kokos.png` | Game Asset Studio | Laufzeit-PNG | Offen (`draft`) |
| `pflanze_topf_stoff_klein_tonkugeln` | Gefäße mit Medium | `assets/sprites/pflanzen/pflanze_topf_stoff_klein_tonkugeln.png` | Game Asset Studio | Laufzeit-PNG | Offen (`draft`) |
| `pflanze_topf_stoff_klein_perlit_erde` | Gefäße mit Medium | `assets/sprites/pflanzen/pflanze_topf_stoff_klein_perlit_erde.png` | Game Asset Studio | Laufzeit-PNG | Offen (`draft`) |
| `pflanze_topf_stoff_gross_erde` | Gefäße mit Medium | `assets/sprites/pflanzen/pflanze_topf_stoff_gross_erde.png` | Game Asset Studio | Laufzeit-PNG | Offen (`draft`) |
| `pflanze_topf_stoff_gross_kokos` | Gefäße mit Medium | `assets/sprites/pflanzen/pflanze_topf_stoff_gross_kokos.png` | Game Asset Studio | Laufzeit-PNG | Offen (`draft`) |
| `pflanze_topf_stoff_gross_tonkugeln` | Gefäße mit Medium | `assets/sprites/pflanzen/pflanze_topf_stoff_gross_tonkugeln.png` | Game Asset Studio | Laufzeit-PNG | Offen (`draft`) |
| `pflanze_topf_stoff_gross_perlit_erde` | Gefäße mit Medium | `assets/sprites/pflanzen/pflanze_topf_stoff_gross_perlit_erde.png` | Game Asset Studio | Laufzeit-PNG | Offen (`draft`) |
| `pflanze_erntereif_gesund` | Pflanzenkörper | `assets/sprites/pflanzen/pflanze_erntereif_gesund.png` | Game Asset Studio | Laufzeit-PNG | Offen (`draft`) |

