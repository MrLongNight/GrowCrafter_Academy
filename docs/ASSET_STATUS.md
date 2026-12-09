# MVP Asset-Status – GrowCrafter Academy

Stand: 09.12.2026 · Letzter erfolgreicher Gefäß-Import: [GitHub Actions Run 48330347238](https://github.com/MrLongNight/GrowCrafter_Academy/actions/runs/48330347238); vollständiger 16er-Gefäß-Import: [Run 48328892747](https://github.com/MrLongNight/GrowCrafter_Academy/actions/runs/48328892747).

Dieser Tracker wird anhand des aktuellen GitHub-Repositories und des Asset-Manifests abgeleitet. Technische Verarbeitung und visuelle Freigabe werden getrennt gezählt.

## Gesamtfortschritt

| Kennzahl | Stand |
|---|---:|
| Laufzeit-PNGs in `assets/sprites/**` und `assets/ui/**` | **102** |
| Laufzeit-Fortschritt gegen bisherigen Richtwert von ca. 140 | **72.9 %** |
| Quell-/Master-PNGs in `assets/source/generated/**` | **47** |
| Manifest-Einträge | **181** |
| Manifest-Einträge mit aktueller Datei im Repo | **181 / 181** |
| Visuell final freigegeben | **0** |
| Sichtprüfung offen (`draft`) | **181** |

## Laufzeit-Assets nach Kategorie

| Kategorie | PNG-Dateien | Sichtprüfung |
|---|---:|---|
| Equipment | 33 | Offen |
| Pflanzenkörper aktiv | 0 | Neuaufbau erforderlich; 23 Altbestand-Sprites in assets/draft/pflanzen/altbestand/ |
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
| Wohnung/Zelt | 2 | Offen |
| **Gesamt** | **102** | **Offen** |

## Pflanzen-Neuaufbau

| Asset-Gruppe | Stand |
|---|---:|
| Gesunde Pflanzenphasen | **0 aktiv** – die 11 bisherigen Phasen wurden wegen inkonsistenter Wuchsform in Draft verschoben |
| Referenzbasierte Mangel-/Krankheitszustände | **0 aktiv** – 12 alte Zustandsbilder sind im Draft-Archiv; neue Varianten erst nach Freigabe der Basis-Pflanze |
| Leere In-Game-Gefäße | **4** – Kunststoff/Stoff, jeweils klein/groß |
| Fertige Gefäße mit Medium | **16** – alle vier Gefäßtypen jeweils mit Erde, Kokos, Tonkugeln und Perlit-Erde |
| Nachernte-Props | **4** – Trocknung, leeres/volles Glas, Trockennetz-Rahmen |

**Gefäß-Aufbau:** Pflanzenkörper bleiben vollständig topf- und mediumfrei. Für die Gefäße gibt es vier leere Varianten sowie 16 fertige Gefäß-mit-Medium-Sprites (Kunststoff/Stoff × klein/groß × vier Medien). Im Spiel wird genau ein leeres oder gefülltes Gefäß-Sprite gewählt; das Medium wird nicht als separates Layer gerendert. Die vier früheren isolierten Medium-Sprites und ihr Master-Sheet wurden aus der Git-Historie in assets/draft/legacy/medium/ wiederhergestellt. Sie bleiben Draft-Altlasten und werden nicht als separate Laufzeit-Layer verwendet.

**Charakter-Spike:** Das verworfene Paper-Doll-Set (14 Körperteile plus Master-Sheet) wurde aus der Git-Historie in assets/draft/legacy/characters/ wiederhergestellt. Es gibt weiterhin keine Charakter-Sprites im Laufzeitordner; neue Charaktergenerierung muss zuerst exakt an die bestehenden Adult-Comic-Referenzen angepasst werden.

**Wichtig:** Alle **157** Manifest-Einträge stehen weiterhin auf `draft`. Die technischen Importe und Kontaktbogen-Kontrollen ersetzen nicht die abschließende Sichtfreigabe durch den Projektverantwortlichen.

### Pflanzenzyklus v2 – verworfen

Die vier v2-Testmotive für Vegetation/Vorblüte werden nicht übernommen. Sichtprüfung: Ab der mittleren Vegetationsstufe sind erneut unerwünschte Schatten sichtbar; die Motive erfüllen damit die Freistellungsanforderung nicht. Zusätzlich schlug [GitHub Actions Run 48348544968](https://github.com/MrLongNight/GrowCrafter_Academy/actions/runs/48348544968) beim Motiv `plant_growth_v2_bluete1_early` fehl: Nur 0,2 % der opaken Quellpixel wurden als Hintergrund erkannt; der konfigurierte Key-Farbton passte nicht zum tatsächlich gerenderten Hintergrund. Es wurde kein v2-Sprite importiert.

Die vier v2-Fehlversuche wurden erneut aus den ursprünglichen Quellen abgerufen und unverändert unter assets/draft/pflanzen/altbestand/v2/ gesammelt. Sie bleiben ausschließlich als Draft-Altlasten erhalten; es gibt keine Verarbeitungsregeln dafür und sie dürfen weder als Laufzeitgrafiken noch als Stil-/Größenreferenz verwendet werden. Die Neugenerierung erfolgt später als einzelne, konsistent skalierte Bilder – niemals wieder als ungleich großer Kontaktbogen.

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
| `grow_tent_closed` | Equipment | `assets/sprites/wohnung/wohnung_zelt_geschlossen_final.png` | user_uploaded_transparent_png | Laufzeit-PNG | Offen (`draft`) |
| `grow_tent_open` | Equipment | `assets/sprites/wohnung/wohnung_zelt_offen_final.png` | user_uploaded_transparent_png | Laufzeit-PNG | Offen (`draft`) |
| `game_status_icon_master_sheet` | Master-/Quellbilder | `assets/draft/legacy/game_status_icon_master_sheet_draft.png` | ChatGPT | Quell-/Master-PNG | Offen (`draft`) |
| `thermo_hygrometer_background_removal_test` | Master-/Quellbilder | `assets/draft/legacy/thermo_hygrometer_background_removal_test_draft.png` | Game Asset Studio | Quell-/Master-PNG | Offen (`draft`) |
| `led_lampe_shop` | Equipment | `assets/sprites/equipment/led_lampe/equip_led_lampe_shop_final.png` | Game Asset Studio | Laufzeit-PNG | Offen (`draft`) |
| `led_lampe_ingame_off` | Equipment | `assets/sprites/equipment/led_lampe/equip_led_lampe_ingame_off_final.png` | Game Asset Studio | Laufzeit-PNG | Offen (`draft`) |
| `led_lampe_ingame_on` | Equipment | `assets/sprites/equipment/led_lampe/equip_led_lampe_ingame_on_final.png` | Game Asset Studio | Laufzeit-PNG | Offen (`draft`) |
| `abluftventilator_shop` | Equipment | `assets/sprites/equipment/abluftventilator/equip_abluftventilator_shop_final.png` | Game Asset Studio | Laufzeit-PNG | Offen (`draft`) |
| `aktivkohlefilter_shop` | Equipment | `assets/sprites/equipment/aktivkohlefilter/equip_aktivkohlefilter_shop_final.png` | Game Asset Studio | Laufzeit-PNG | Offen (`draft`) |
| `umluftventilator_shop` | Equipment | `assets/sprites/equipment/umluftventilator/equip_umluftventilator_shop_final.png` | Game Asset Studio | Laufzeit-PNG | Offen (`draft`) |
| `umluftventilator_ingame_base` | Equipment | `assets/sprites/equipment/umluftventilator/equip_umluftventilator_ingame_base_final.png` | Game Asset Studio | Laufzeit-PNG | Offen (`draft`) |
| `equip_umluftventilator_anim_01` | Equipment | `assets/sprites/equipment/umluftventilator/equip_umluftventilator_anim_01_final.png` | Game Asset Studio | Laufzeit-PNG | Offen (`draft`) |
| `equip_umluftventilator_anim_02` | Equipment | `assets/sprites/equipment/umluftventilator/equip_umluftventilator_anim_02_final.png` | Game Asset Studio | Laufzeit-PNG | Offen (`draft`) |
| `equip_umluftventilator_anim_03` | Equipment | `assets/sprites/equipment/umluftventilator/equip_umluftventilator_anim_03_final.png` | Game Asset Studio | Laufzeit-PNG | Offen (`draft`) |
| `equip_umluftventilator_anim_04` | Equipment | `assets/sprites/equipment/umluftventilator/equip_umluftventilator_anim_04_final.png` | Game Asset Studio | Laufzeit-PNG | Offen (`draft`) |
| `equip_umluftventilator_anim_05` | Equipment | `assets/sprites/equipment/umluftventilator/equip_umluftventilator_anim_05_final.png` | Game Asset Studio | Laufzeit-PNG | Offen (`draft`) |
| `equip_umluftventilator_anim_06` | Equipment | `assets/sprites/equipment/umluftventilator/equip_umluftventilator_anim_06_final.png` | Game Asset Studio | Laufzeit-PNG | Offen (`draft`) |
| `equip_umluftventilator_anim_07` | Equipment | `assets/sprites/equipment/umluftventilator/equip_umluftventilator_anim_07_final.png` | Game Asset Studio | Laufzeit-PNG | Offen (`draft`) |
| `equip_umluftventilator_anim_08` | Equipment | `assets/sprites/equipment/umluftventilator/equip_umluftventilator_anim_08_final.png` | Game Asset Studio | Laufzeit-PNG | Offen (`draft`) |
| `flexschlauch_shop` | Equipment | `assets/sprites/equipment/flexschlauch/equip_flexschlauch_shop_final.png` | Game Asset Studio | Laufzeit-PNG | Offen (`draft`) |
| `flexschlauch_ingame` | Equipment | `assets/sprites/equipment/flexschlauch/equip_flexschlauch_ingame_final.png` | Game Asset Studio | Laufzeit-PNG | Offen (`draft`) |
| `gegenstaende_master_sheet` | Master-/Quellbilder | `assets/source/generated/gegenstaende/master_sheet.png` | Game Asset Studio | Quell-/Master-PNG | Offen (`draft`) |
| `gegenstand_buch_lernen` | Gegenstände | `assets/sprites/gegenstaende/gegenstand_buch_lernen_final.png` | Game Asset Studio | Laufzeit-PNG | Offen (`draft`) |
| `gegenstand_stern_voll` | Gegenstände | `assets/sprites/gegenstaende/gegenstand_stern_voll_final.png` | Game Asset Studio | Laufzeit-PNG | Offen (`draft`) |
| `gegenstand_stern_leer` | Gegenstände | `assets/sprites/gegenstaende/gegenstand_stern_leer_final.png` | Game Asset Studio | Laufzeit-PNG | Offen (`draft`) |
| `gegenstand_buero_klemmbrett` | Gegenstände | `assets/sprites/gegenstaende/gegenstand_buero_klemmbrett_final.png` | Game Asset Studio | Laufzeit-PNG | Offen (`draft`) |
| `ui_status_icons_master_sheet` | Master-/Quellbilder | `assets/source/generated/ui/status_icons_master_sheet.png` | Game Asset Studio | Quell-/Master-PNG | Offen (`draft`) |
| `ui_icon_wasser` | UI-Icons | `assets/ui/icons/ui_icon_wasser_final.png` | Game Asset Studio | Laufzeit-PNG | Offen (`draft`) |
| `ui_icon_naehrstoffe` | UI-Icons | `assets/ui/icons/ui_icon_naehrstoffe_final.png` | Game Asset Studio | Laufzeit-PNG | Offen (`draft`) |
| `ui_icon_licht` | UI-Icons | `assets/ui/icons/ui_icon_licht_final.png` | Game Asset Studio | Laufzeit-PNG | Offen (`draft`) |
| `ui_icon_temperatur` | UI-Icons | `assets/ui/icons/ui_icon_temperatur_final.png` | Game Asset Studio | Laufzeit-PNG | Offen (`draft`) |
| `ui_icon_luftfeuchte` | UI-Icons | `assets/ui/icons/ui_icon_luftfeuchte_final.png` | Game Asset Studio | Laufzeit-PNG | Offen (`draft`) |
| `ui_icon_gesundheit` | UI-Icons | `assets/ui/icons/ui_icon_gesundheit_final.png` | Game Asset Studio | Laufzeit-PNG | Offen (`draft`) |
| `ui_icon_stress` | UI-Icons | `assets/ui/icons/ui_icon_stress_final.png` | Game Asset Studio | Laufzeit-PNG | Offen (`draft`) |
| `ui_icon_coin` | UI-Icons | `assets/ui/icons/ui_icon_coin_final.png` | Game Asset Studio | Laufzeit-PNG | Offen (`draft`) |
| `ui_icon_pruefung` | UI-Icons | `assets/ui/icons/ui_icon_pruefung_final.png` | Game Asset Studio | Laufzeit-PNG | Offen (`draft`) |
| `ui_icon_tagebuch` | UI-Icons | `assets/ui/icons/ui_icon_tagebuch_final.png` | Game Asset Studio | Laufzeit-PNG | Offen (`draft`) |
| `ui_icon_stern_voll` | UI-Icons | `assets/ui/icons/ui_icon_stern_voll_final.png` | Game Asset Studio | Laufzeit-PNG | Offen (`draft`) |
| `ui_icon_stern_leer` | UI-Icons | `assets/ui/icons/ui_icon_stern_leer_final.png` | Game Asset Studio | Laufzeit-PNG | Offen (`draft`) |
| `thermo_hygrometer_shop` | Equipment | `assets/sprites/equipment/thermo_hygrometer/equip_thermo_hygrometer_shop_final.png` | Game Asset Studio | Laufzeit-PNG | Offen (`draft`) |
| `timer_switch_shop` | Equipment | `assets/sprites/equipment/timer_switch/equip_timer_switch_shop_final.png` | Game Asset Studio | Laufzeit-PNG | Offen (`draft`) |
| `plant_pot_small_shop` | Equipment | `assets/sprites/equipment/plant_pot_small/equip_plant_pot_small_shop_final.png` | Game Asset Studio | Laufzeit-PNG | Offen (`draft`) |
| `plant_pot_large_shop` | Equipment | `assets/sprites/equipment/plant_pot_large/equip_plant_pot_large_shop_final.png` | Game Asset Studio | Laufzeit-PNG | Offen (`draft`) |
| `watering_can_shop` | Equipment | `assets/sprites/equipment/watering_can/equip_watering_can_shop_final.png` | Game Asset Studio | Laufzeit-PNG | Offen (`draft`) |
| `soil_bag_shop` | Equipment | `assets/sprites/equipment/soil_bag/equip_soil_bag_shop_final.png` | Game Asset Studio | Laufzeit-PNG | Offen (`draft`) |
| `pruning_scissors_shop` | Equipment | `assets/sprites/equipment/pruning_scissors/equip_pruning_scissors_shop_final.png` | Game Asset Studio | Laufzeit-PNG | Offen (`draft`) |
| `drying_net_shop` | Equipment | `assets/sprites/equipment/drying_net/equip_drying_net_shop_final.png` | Game Asset Studio | Laufzeit-PNG | Offen (`draft`) |
| `nutrient_growth_bottle_shop` | Equipment | `assets/sprites/equipment/nutrient_growth_bottle/equip_nutrient_growth_bottle_shop_final.png` | Game Asset Studio | Laufzeit-PNG | Offen (`draft`) |
| `nutrient_bloom_bottle_shop` | Equipment | `assets/sprites/equipment/nutrient_bloom_bottle/equip_nutrient_bloom_bottle_shop_final.png` | Game Asset Studio | Laufzeit-PNG | Offen (`draft`) |
| `storage_jar_shop` | Equipment | `assets/sprites/equipment/storage_jar/equip_storage_jar_shop_final.png` | Game Asset Studio | Laufzeit-PNG | Offen (`draft`) |
| `digital_scale_shop` | Equipment | `assets/sprites/equipment/digital_scale/equip_digital_scale_shop_final.png` | Game Asset Studio | Laufzeit-PNG | Offen (`draft`) |
| `shop_category_icons_master_sheet` | Master-/Quellbilder | `assets/source/generated/shop/shop_category_icons_master_sheet.png` | Game Asset Studio | Quell-/Master-PNG | Offen (`draft`) |
| `shop_kategorie_genetik` | Shop-Kategorien | `assets/sprites/shop/categories/shop_kategorie_genetik_final.png` | Game Asset Studio | Laufzeit-PNG | Offen (`draft`) |
| `shop_kategorie_substrat` | Shop-Kategorien | `assets/sprites/shop/categories/shop_kategorie_substrat_final.png` | Game Asset Studio | Laufzeit-PNG | Offen (`draft`) |
| `shop_kategorie_licht` | Shop-Kategorien | `assets/sprites/shop/categories/shop_kategorie_licht_final.png` | Game Asset Studio | Laufzeit-PNG | Offen (`draft`) |
| `shop_kategorie_klima` | Shop-Kategorien | `assets/sprites/shop/categories/shop_kategorie_klima_final.png` | Game Asset Studio | Laufzeit-PNG | Offen (`draft`) |
| `shop_kategorie_bewaesserung` | Shop-Kategorien | `assets/sprites/shop/categories/shop_kategorie_bewaesserung_final.png` | Game Asset Studio | Laufzeit-PNG | Offen (`draft`) |
| `shop_kategorie_naehrstoffe` | Shop-Kategorien | `assets/sprites/shop/categories/shop_kategorie_naehrstoffe_final.png` | Game Asset Studio | Laufzeit-PNG | Offen (`draft`) |
| `shop_kategorie_ernte` | Shop-Kategorien | `assets/sprites/shop/categories/shop_kategorie_ernte_final.png` | Game Asset Studio | Laufzeit-PNG | Offen (`draft`) |
| `tent_padlock_shop` | Equipment | `assets/sprites/equipment/tent_padlock/equip_tent_padlock_shop_final.png` | Game Asset Studio | Laufzeit-PNG | Offen (`draft`) |
| `lockable_storage_box_shop` | Equipment | `assets/sprites/equipment/lockable_storage_box/equip_lockable_storage_box_shop_final.png` | Game Asset Studio | Laufzeit-PNG | Offen (`draft`) |
| `seed_packet_regular_shop` | Equipment | `assets/sprites/equipment/seed_packet/equip_seed_packet_regular_shop_final.png` | Game Asset Studio | Laufzeit-PNG | Offen (`draft`) |
| `seed_packet_violet_variant_shop` | Equipment | `assets/sprites/equipment/seed_packet/equip_seed_packet_violet_variant_shop_final.png` | Game Asset Studio | Laufzeit-PNG | Offen (`draft`) |
| `shop_npc_portraits_master_sheet` | Master-/Quellbilder | `assets/source/generated/shop/shop_npc_portraits_master_sheet.png` | Game Asset Studio | Quell-/Master-PNG | Offen (`draft`) |
| `shop_npc_neutral` | Shop-Porträts | `assets/sprites/shop/npc/shop_npc_neutral_final.png` | Game Asset Studio | Laufzeit-PNG | Offen (`draft`) |
| `shop_npc_happy` | Shop-Porträts | `assets/sprites/shop/npc/shop_npc_happy_final.png` | Game Asset Studio | Laufzeit-PNG | Offen (`draft`) |
| `shop_npc_surprised` | Shop-Porträts | `assets/sprites/shop/npc/shop_npc_surprised_final.png` | Game Asset Studio | Laufzeit-PNG | Offen (`draft`) |
| `seed_bank_emblems_master_sheet` | Master-/Quellbilder | `assets/source/generated/shop/seed_bank_emblems_master_sheet.png` | Game Asset Studio | Quell-/Master-PNG | Offen (`draft`) |
| `shop_samenbank_01` | Samenbank-Symbole | `assets/sprites/shop/seed_banks/shop_samenbank_01_final.png` | Game Asset Studio | Laufzeit-PNG | Offen (`draft`) |
| `shop_samenbank_02` | Samenbank-Symbole | `assets/sprites/shop/seed_banks/shop_samenbank_02_final.png` | Game Asset Studio | Laufzeit-PNG | Offen (`draft`) |
| `shop_samenbank_03` | Samenbank-Symbole | `assets/sprites/shop/seed_banks/shop_samenbank_03_final.png` | Game Asset Studio | Laufzeit-PNG | Offen (`draft`) |
| `course_indoor_basics_icons_master_sheet` | Master-/Quellbilder | `assets/source/generated/courses/course_indoor_basics_icons_master_sheet.png` | Game Asset Studio | Quell-/Master-PNG | Offen (`draft`) |
| `kurs_cover_indoor_basics` | Kurs-Icons | `assets/sprites/courses/kurs_cover_indoor_basics_final.png` | Game Asset Studio | Laufzeit-PNG | Offen (`draft`) |
| `kurs_teil_1_icon` | Kurs-Icons | `assets/sprites/courses/kurs_teil_1_icon_final.png` | Game Asset Studio | Laufzeit-PNG | Offen (`draft`) |
| `kurs_teil_2_icon` | Kurs-Icons | `assets/sprites/courses/kurs_teil_2_icon_final.png` | Game Asset Studio | Laufzeit-PNG | Offen (`draft`) |
| `kurs_teil_3_icon` | Kurs-Icons | `assets/sprites/courses/kurs_teil_3_icon_final.png` | Game Asset Studio | Laufzeit-PNG | Offen (`draft`) |
| `kurs_teil_4_icon` | Kurs-Icons | `assets/sprites/courses/kurs_teil_4_icon_final.png` | Game Asset Studio | Laufzeit-PNG | Offen (`draft`) |
| `kurs_teil_5_icon` | Kurs-Icons | `assets/sprites/courses/kurs_teil_5_icon_final.png` | Game Asset Studio | Laufzeit-PNG | Offen (`draft`) |
| `kurs_teil_6_icon` | Kurs-Icons | `assets/sprites/courses/kurs_teil_6_icon_final.png` | Game Asset Studio | Laufzeit-PNG | Offen (`draft`) |
| `kurs_teil_7_icon` | Kurs-Icons | `assets/sprites/courses/kurs_teil_7_icon_final.png` | Game Asset Studio | Laufzeit-PNG | Offen (`draft`) |
| `jobs_warehouse_props_master_sheet` | Master-/Quellbilder | `assets/source/generated/jobs/jobs_warehouse_props_master_sheet.png` | Game Asset Studio | Quell-/Master-PNG | Offen (`draft`) |
| `job_lager_prop_kartons` | Job-Props | `assets/sprites/jobs/warehouse/job_lager_prop_kartons_final.png` | Game Asset Studio | Laufzeit-PNG | Offen (`draft`) |
| `job_lager_prop_hubwagen` | Job-Props | `assets/sprites/jobs/warehouse/job_lager_prop_hubwagen_final.png` | Game Asset Studio | Laufzeit-PNG | Offen (`draft`) |
| `job_lager_prop_palette` | Job-Props | `assets/sprites/jobs/warehouse/job_lager_prop_palette_final.png` | Game Asset Studio | Laufzeit-PNG | Offen (`draft`) |
| `disposal_assets_master_sheet` | Master-/Quellbilder | `assets/source/generated/disposal/disposal_assets_master_sheet.png` | Game Asset Studio | Quell-/Master-PNG | Offen (`draft`) |
| `entsorgung_biotonne_offen` | Entsorgung | `assets/sprites/entsorgung/entsorgung_biotonne_offen_final.png` | Game Asset Studio | Laufzeit-PNG | Offen (`draft`) |
| `entsorgung_garten_sack` | Entsorgung | `assets/sprites/entsorgung/entsorgung_garten_sack_final.png` | Game Asset Studio | Laufzeit-PNG | Offen (`draft`) |
| `entsorgung_zerkleinern_icon` | Entsorgung | `assets/sprites/entsorgung/entsorgung_zerkleinern_icon_final.png` | Game Asset Studio | Laufzeit-PNG | Offen (`draft`) |
| `course_lesson_2_tent_icon_source` | Master-/Quellbilder | `assets/source/generated/courses/kurs_teil_2_icon_replacement.png` | Game Asset Studio | Quell-/Master-PNG | Offen (`draft`) |
| `ernte_trocknung_haengend` | Ernte-Props | `assets/sprites/pflanzen/ernte/ernte_trocknung_haengend_final.png` | Game Asset Studio | Laufzeit-PNG | Offen (`draft`) |
| `ernte_glas_leer` | Ernte-Props | `assets/sprites/pflanzen/ernte/ernte_glas_leer_final.png` | Game Asset Studio | Laufzeit-PNG | Offen (`draft`) |
| `ernte_glas_voll` | Ernte-Props | `assets/sprites/pflanzen/ernte/ernte_glas_voll_final.png` | Game Asset Studio | Laufzeit-PNG | Offen (`draft`) |
| `ernte_trockennetz_rahmen` | Ernte-Props | `assets/sprites/pflanzen/ernte/ernte_trockennetz_rahmen_final.png` | Game Asset Studio | Laufzeit-PNG | Offen (`draft`) |
| `plant_growth_vegetative_master_v1` | Master-/Quellbilder | `assets/draft/pflanzen/altbestand/quellen/plant_growth_vegetative_master_v1_draft.png` | Game Asset Studio | Quell-/Master-PNG | Offen (`draft`) |
| `pflanze_veg1_gesund` | Pflanzenkörper | `assets/draft/pflanzen/altbestand/sprites/pflanze_veg1_gesund_draft.png` | Game Asset Studio | Laufzeit-PNG | Offen (`draft`) |
| `pflanze_veg2_gesund` | Pflanzenkörper | `assets/draft/pflanzen/altbestand/sprites/pflanze_veg2_gesund_draft.png` | Game Asset Studio | Laufzeit-PNG | Offen (`draft`) |
| `pflanze_veg3_gesund` | Pflanzenkörper | `assets/draft/pflanzen/altbestand/sprites/pflanze_veg3_gesund_draft.png` | Game Asset Studio | Laufzeit-PNG | Offen (`draft`) |
| `pflanze_vorbluete_gesund` | Pflanzenkörper | `assets/draft/pflanzen/altbestand/sprites/pflanze_vorbluete_gesund_draft.png` | Game Asset Studio | Laufzeit-PNG | Offen (`draft`) |
| `plant_growth_early_master_v1` | Master-/Quellbilder | `assets/draft/pflanzen/altbestand/quellen/plant_growth_early_master_v1_draft.png` | Game Asset Studio | Quell-/Master-PNG | Offen (`draft`) |
| `plant_growth_flowering_master_v1` | Master-/Quellbilder | `assets/draft/pflanzen/altbestand/quellen/plant_growth_flowering_master_v1_draft.png` | Game Asset Studio | Quell-/Master-PNG | Offen (`draft`) |
| `pflanze_samen_gesund` | Pflanzenkörper | `assets/draft/pflanzen/altbestand/sprites/pflanze_samen_gesund_draft.png` | Game Asset Studio | Laufzeit-PNG | Offen (`draft`) |
| `pflanze_keimling_gesund` | Pflanzenkörper | `assets/draft/pflanzen/altbestand/sprites/pflanze_keimling_gesund_draft.png` | Game Asset Studio | Laufzeit-PNG | Offen (`draft`) |
| `pflanze_saemling_gesund` | Pflanzenkörper | `assets/draft/pflanzen/altbestand/sprites/pflanze_saemling_gesund_draft.png` | Game Asset Studio | Laufzeit-PNG | Offen (`draft`) |
| `pflanze_bluete1_gesund` | Pflanzenkörper | `assets/draft/pflanzen/altbestand/sprites/pflanze_bluete1_gesund_draft.png` | Game Asset Studio | Laufzeit-PNG | Offen (`draft`) |
| `pflanze_bluete2_gesund` | Pflanzenkörper | `assets/draft/pflanzen/altbestand/sprites/pflanze_bluete2_gesund_draft.png` | Game Asset Studio | Laufzeit-PNG | Offen (`draft`) |
| `pflanze_bluete3_gesund` | Pflanzenkörper | `assets/draft/pflanzen/altbestand/sprites/pflanze_bluete3_gesund_draft.png` | Game Asset Studio | Laufzeit-PNG | Offen (`draft`) |
| `pflanze_veg2_mangel` | Pflanzenkörper | `assets/draft/pflanzen/altbestand/sprites/pflanze_veg2_mangel_draft.png` | Game Asset Studio | Laufzeit-PNG | Offen (`draft`) |
| `pflanze_veg2_welk` | Pflanzenkörper | `assets/draft/pflanzen/altbestand/sprites/pflanze_veg2_welk_draft.png` | Game Asset Studio | Laufzeit-PNG | Offen (`draft`) |
| `pflanze_veg2_ueberwaessert` | Pflanzenkörper | `assets/draft/pflanzen/altbestand/sprites/pflanze_veg2_ueberwaessert_draft.png` | Game Asset Studio | Laufzeit-PNG | Offen (`draft`) |
| `pflanze_veg2_brand` | Pflanzenkörper | `assets/draft/pflanzen/altbestand/sprites/pflanze_veg2_brand_draft.png` | Game Asset Studio | Laufzeit-PNG | Offen (`draft`) |
| `pflanze_veg2_hitze` | Pflanzenkörper | `assets/draft/pflanzen/altbestand/sprites/pflanze_veg2_hitze_draft.png` | Game Asset Studio | Laufzeit-PNG | Offen (`draft`) |
| `pflanze_veg2_schimmel` | Pflanzenkörper | `assets/draft/pflanzen/altbestand/sprites/pflanze_veg2_schimmel_draft.png` | Game Asset Studio | Laufzeit-PNG | Offen (`draft`) |
| `pflanze_bluete2_welk` | Pflanzenkörper | `assets/draft/pflanzen/altbestand/sprites/pflanze_bluete2_welk_draft.png` | Game Asset Studio | Laufzeit-PNG | Offen (`draft`) |
| `pflanze_bluete2_ueberwaessert` | Pflanzenkörper | `assets/draft/pflanzen/altbestand/sprites/pflanze_bluete2_ueberwaessert_draft.png` | Game Asset Studio | Laufzeit-PNG | Offen (`draft`) |
| `pflanze_bluete2_mangel` | Pflanzenkörper | `assets/draft/pflanzen/altbestand/sprites/pflanze_bluete2_mangel_draft.png` | Game Asset Studio | Laufzeit-PNG | Offen (`draft`) |
| `pflanze_bluete2_brand` | Pflanzenkörper | `assets/draft/pflanzen/altbestand/sprites/pflanze_bluete2_brand_draft.png` | Game Asset Studio | Laufzeit-PNG | Offen (`draft`) |
| `pflanze_bluete2_hitze` | Pflanzenkörper | `assets/draft/pflanzen/altbestand/sprites/pflanze_bluete2_hitze_draft.png` | Game Asset Studio | Laufzeit-PNG | Offen (`draft`) |
| `pflanze_bluete2_schimmel` | Pflanzenkörper | `assets/draft/pflanzen/altbestand/sprites/pflanze_bluete2_schimmel_draft.png` | Game Asset Studio | Laufzeit-PNG | Offen (`draft`) |
| `plant_pots_ingame_master_v1` | Master-/Quellbilder | `assets/source/generated/pflanzen/gefaesse/plant_pots_ingame_master_v1.png` | Game Asset Studio | Quell-/Master-PNG | Offen (`draft`) |
| `topf_kunststoff_klein_medien_master_v1` | Master-/Quellbilder | `assets/source/generated/pflanzen/gefaesse/topf_kunststoff_klein_medien_master_v1.png` | Game Asset Studio | Quell-/Master-PNG | Offen (`draft`) |
| `topf_kunststoff_gross_medien_master_v1` | Master-/Quellbilder | `assets/source/generated/pflanzen/gefaesse/topf_kunststoff_gross_medien_master_v1.png` | Game Asset Studio | Quell-/Master-PNG | Offen (`draft`) |
| `topf_stoff_klein_medien_master_v1` | Master-/Quellbilder | `assets/source/generated/pflanzen/gefaesse/topf_stoff_klein_medien_master_v1.png` | Game Asset Studio | Quell-/Master-PNG | Offen (`draft`) |
| `topf_stoff_gross_medien_master_v1` | Master-/Quellbilder | `assets/source/generated/pflanzen/gefaesse/topf_stoff_gross_medien_master_v1.png` | Game Asset Studio | Quell-/Master-PNG | Offen (`draft`) |
| `topf_stoff_gross_perlit_erde_single_v1` | Master-/Quellbilder | `assets/source/generated/pflanzen/gefaesse/topf_stoff_gross_perlit_erde_single_v1.png` | Game Asset Studio | Quell-/Master-PNG | Offen (`draft`) |
| `pflanze_topf_kunststoff_klein` | Leere Gefäße | `assets/sprites/pflanzen/gefaesse/pflanze_topf_kunststoff_klein_final.png` | Game Asset Studio | Laufzeit-PNG | Offen (`draft`) |
| `pflanze_topf_kunststoff_gross` | Leere Gefäße | `assets/sprites/pflanzen/gefaesse/pflanze_topf_kunststoff_gross_final.png` | Game Asset Studio | Laufzeit-PNG | Offen (`draft`) |
| `pflanze_topf_stoff_klein` | Leere Gefäße | `assets/sprites/pflanzen/gefaesse/pflanze_topf_stoff_klein_final.png` | Game Asset Studio | Laufzeit-PNG | Offen (`draft`) |
| `pflanze_topf_stoff_gross` | Leere Gefäße | `assets/sprites/pflanzen/gefaesse/pflanze_topf_stoff_gross_final.png` | Game Asset Studio | Laufzeit-PNG | Offen (`draft`) |
| `pflanze_topf_kunststoff_klein_erde` | Gefäße mit Medium | `assets/sprites/pflanzen/gefaesse/pflanze_topf_kunststoff_klein_erde_final.png` | Game Asset Studio | Laufzeit-PNG | Offen (`draft`) |
| `pflanze_topf_kunststoff_klein_kokos` | Gefäße mit Medium | `assets/sprites/pflanzen/gefaesse/pflanze_topf_kunststoff_klein_kokos_final.png` | Game Asset Studio | Laufzeit-PNG | Offen (`draft`) |
| `pflanze_topf_kunststoff_klein_tonkugeln` | Gefäße mit Medium | `assets/sprites/pflanzen/gefaesse/pflanze_topf_kunststoff_klein_tonkugeln_final.png` | Game Asset Studio | Laufzeit-PNG | Offen (`draft`) |
| `pflanze_topf_kunststoff_klein_perlit_erde` | Gefäße mit Medium | `assets/sprites/pflanzen/gefaesse/pflanze_topf_kunststoff_klein_perlit_erde_final.png` | Game Asset Studio | Laufzeit-PNG | Offen (`draft`) |
| `pflanze_topf_kunststoff_gross_erde` | Gefäße mit Medium | `assets/sprites/pflanzen/gefaesse/pflanze_topf_kunststoff_gross_erde_final.png` | Game Asset Studio | Laufzeit-PNG | Offen (`draft`) |
| `pflanze_topf_kunststoff_gross_kokos` | Gefäße mit Medium | `assets/sprites/pflanzen/gefaesse/pflanze_topf_kunststoff_gross_kokos_final.png` | Game Asset Studio | Laufzeit-PNG | Offen (`draft`) |
| `pflanze_topf_kunststoff_gross_tonkugeln` | Gefäße mit Medium | `assets/sprites/pflanzen/gefaesse/pflanze_topf_kunststoff_gross_tonkugeln_final.png` | Game Asset Studio | Laufzeit-PNG | Offen (`draft`) |
| `pflanze_topf_kunststoff_gross_perlit_erde` | Gefäße mit Medium | `assets/sprites/pflanzen/gefaesse/pflanze_topf_kunststoff_gross_perlit_erde_final.png` | Game Asset Studio | Laufzeit-PNG | Offen (`draft`) |
| `pflanze_topf_stoff_klein_erde` | Gefäße mit Medium | `assets/sprites/pflanzen/gefaesse/pflanze_topf_stoff_klein_erde_final.png` | Game Asset Studio | Laufzeit-PNG | Offen (`draft`) |
| `pflanze_topf_stoff_klein_kokos` | Gefäße mit Medium | `assets/sprites/pflanzen/gefaesse/pflanze_topf_stoff_klein_kokos_final.png` | Game Asset Studio | Laufzeit-PNG | Offen (`draft`) |
| `pflanze_topf_stoff_klein_tonkugeln` | Gefäße mit Medium | `assets/sprites/pflanzen/gefaesse/pflanze_topf_stoff_klein_tonkugeln_final.png` | Game Asset Studio | Laufzeit-PNG | Offen (`draft`) |
| `pflanze_topf_stoff_klein_perlit_erde` | Gefäße mit Medium | `assets/sprites/pflanzen/gefaesse/pflanze_topf_stoff_klein_perlit_erde_final.png` | Game Asset Studio | Laufzeit-PNG | Offen (`draft`) |
| `pflanze_topf_stoff_gross_erde` | Gefäße mit Medium | `assets/sprites/pflanzen/gefaesse/pflanze_topf_stoff_gross_erde_final.png` | Game Asset Studio | Laufzeit-PNG | Offen (`draft`) |
| `pflanze_topf_stoff_gross_kokos` | Gefäße mit Medium | `assets/sprites/pflanzen/gefaesse/pflanze_topf_stoff_gross_kokos_final.png` | Game Asset Studio | Laufzeit-PNG | Offen (`draft`) |
| `pflanze_topf_stoff_gross_tonkugeln` | Gefäße mit Medium | `assets/sprites/pflanzen/gefaesse/pflanze_topf_stoff_gross_tonkugeln_final.png` | Game Asset Studio | Laufzeit-PNG | Offen (`draft`) |
| `pflanze_topf_stoff_gross_perlit_erde` | Gefäße mit Medium | `assets/sprites/pflanzen/gefaesse/pflanze_topf_stoff_gross_perlit_erde_final.png` | Game Asset Studio | Laufzeit-PNG | Offen (`draft`) |
| `pflanze_erntereif_gesund` | Pflanzenkörper | `assets/draft/pflanzen/altbestand/sprites/pflanze_erntereif_gesund_draft.png` | Game Asset Studio | Laufzeit-PNG | Offen (`draft`) |



## Vollständiger PNG-Audit und Altlasten-Archiv

Der abschließende read-only Audit [GitHub Actions Run 48364313155](https://github.com/MrLongNight/GrowCrafter_Academy/actions/runs/48364313155) hat alle 202 PNG-Dateien geprüft: 102 aktive Laufzeit-Sprites, 47 getrennte Alpha-Quellen und 53 Draft-Altlasten. Kein aktives Laufzeit-PNG hat einen opaken Hintergrund oder nichttransparente Außenkanten. Vier hohe Halbtransparenzanteile wurden anhand der Kontaktbögen visuell als Glas-/Antialias-Details und nicht als Schlagschatten bewertet. Kontaktbögen und maschinenlesbarer Bericht liegen im [Asset-Audit-Artefakt](https://github.com/MrLongNight/GrowCrafter_Academy/actions/runs/48364313155/artifacts/16314103937). Die 12 alten Einzel-Icons, der Status-Masterbogen, die Hygrometer-Testdatei sowie 23 alte Pflanzenkörper-Sprites und 16 Pflanzenquellen liegen im Draft-Archiv. Für die vier erhaltenen Ernte-Props sowie das wiederverwendete Stern-Icon wurden unveränderte transparente Alpha-Quellkopien angelegt, damit jede Quelle getrennt von den Laufzeit-Sprites in der CI verarbeitet wird.

Alle 102 aktiven Laufzeit-PNGs tragen _final.png. Das Suffix bestätigt die technische Einzelbild-Freistellung; der Manifest-Status bleibt bis zur gesonderten visuellen Freigabe draft.
