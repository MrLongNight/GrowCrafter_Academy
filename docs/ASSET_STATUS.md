# MVP Asset-Status – GrowCrafter Academy

Stand: 09.12.2026 · Letzter erfolgreicher Asset-Import: [GitHub Actions Run 48265823948](https://github.com/MrLongNight/GrowCrafter_Academy/actions/runs/48265823948); erzeugter Import-Commit: [02d19ec](https://github.com/MrLongNight/GrowCrafter_Academy/commit/02d19ec30c75a9eb005cc28e2c8a173c2ca2bca7).

Dieser Tracker wird anhand des aktuellen GitHub-Repositories und des Asset-Manifests geführt. Er trennt Laufzeit-PNGs von den Quell-/Masterbildern und unterscheidet technische Verarbeitung von visueller Freigabe.

## Gesamtfortschritt

| Kennzahl | Stand |
|---|---:|
| Laufzeit-PNGs in `assets/sprites/**` und `assets/ui/**` | **100 / ca. 140** |
| Grober Laufzeit-Fortschritt | **71,4 %** |
| Quell-/Master-PNGs in `assets/source/generated/**` | **71 im Repo (+1 im Import vorgemerkt)** |
| Manifest-Einträge | **120** |
| Manifest-Einträge mit Datei im Repo | **113 / 120** |
| Visuell final freigegeben | **0** |
| Sichtprüfung offen (`draft`) | **120** |

## Laufzeit-Assets nach Kategorie

| Kategorie | PNG-Dateien im Repo | Sichtprüfung |
|---|---:|---|
| Equipment | 35 | Offen |
| Pflanzen | 22 (+2 vorgemerkt) | Offen |
| UI-Icons | 12 | Offen |
| Gegenstände | 4 | Offen |
| Shop-Kategorien | 7 | Offen |
| Shop-Porträts | 3 | Offen |
| Samenbank-Symbole | 3 | Offen |
| Kurs-Icons | 8 | Offen |
| Job-Props | 3 | Offen |
| Ernte | 0 (+4 vorgemerkt) | Offen |
| Entsorgung | 3 | Offen |
| **Gesamt** | **100 (+6 vorgemerkt)** | **Offen** |

> **Neuer Asset-Satz vorgemerkt:** Das Master-Sheet `plant_harvest_assets_master_sheet` (Game Asset Studio, `cmxfwnwv70001k708f0q6vrx3`) ist für den nächsten GitHub-Actions-Import registriert. Zwei tote Pflanzen-Sprites und vier Nachernte-Sprites sind noch nicht als Laufzeitdateien im Repo gezählt. Der Importstatus der sieben neuen Manifest-Einträge steht bis zum erfolgreichen Workflow auf `pending_github_action`.

## Technischer Status

| Bereich | Status | Nachweis |
|---|---|---|
| GitHub-Asset-Pipeline | Erfolgreich | [Run 48265823948](https://github.com/MrLongNight/GrowCrafter_Academy/actions/runs/48265823948); Ergebnis-Commit [a361b28](https://github.com/MrLongNight/GrowCrafter_Academy/commit/a361b28c9cdca053366757ae3695e128c69f95f8) |
| Unit-Tests der Asset-Pipeline | Erfolgreich | Im Workflow-Run 48265823948 |
| Download der Originalquellen | Erfolgreich | Alle konfigurierten Quellen für Run 48265823948 geladen |
| Freistellung, Zuschnitt, Normalisierung | Erfolgreich | Pipeline-Schritt in Run 48265823948 erfolgreich |
| QA-Kontaktbogen | Hochgeladen | Workflow-Artefakt im Run 48265823948 |
| Transparenz-Sichtprüfung | Teilweise durchgeführt | Zuvor magentafarbene Problemgruppen stichprobenartig direkt aus `main` geöffnet; große Magenta-Flächen in den geprüften Beispielen entfernt |
| Visuelle Endfreigabe | Offen | Kleine Kanten-/Pixelartefakte einzelner Portraits noch prüfen; alle Manifest-Assets bleiben `draft` |

## Was der Transparenz-Fix geändert hat

- Die Key-Farbe wird anhand des real gerenderten Hintergrunds am Master-Rand geschätzt; der im Prompt verlangte RGB-Wert wird nicht blind vorausgesetzt.
- Raster-Sheets verwenden einen gemeinsamen Master-Key; enge Zellen werden nicht eigenständig anhand ihrer Motivkante kalibriert.
- Für bestätigte Magenta-Flächen innerhalb transparenter/gerahmter Zellen ist die Innenflächen-Entfernung mit enger Farbklassifizierung konfiguriert.
- Pflanzen-Sprites behalten randverbundene Freistellung, damit ähnliche braune Samen-/Topffarben nicht als Hintergrund entfernt werden.
- Shop-Kategorie „Ernte“ ist korrekt Zelle 8 zugeordnet; Zellen 7 und 9 bleiben leer. Für `shop_kategorie_ernte` ist die zusätzliche Innenflächen-Key-Entfernung aus der Verarbeitungskonfiguration entfernt, damit Innenmotiv und Details erhalten bleiben.
- Der Download-Schritt wiederholt vorübergehende Netzwerkfehler automatisch.

## Status-Legende

- **Generiert/übernommen:** Quelldatei ist erstellt bzw. eingebracht und im Manifest erfasst.
- **Im Repo:** Die referenzierte Datei ist im aktuellen `main`-Tree vorhanden.
- **Technisch verarbeitet:** Die konfigurierte Pipeline hat Hintergrundbehandlung, Zuschnitt und Normalisierung erfolgreich ausgeführt.
- **Sichtprüfung offen:** Technischer Erfolg ersetzt nicht die Kontrolle von Motiv, Kanten, unerwünschten Schatten, Maßstab und Stil. `draft` bleibt bestehen, bis das Asset sichtbar geprüft und ausdrücklich freigegeben wurde.

## Letzter geprüfter Commit

- Main-Commit mit den durch Run 48265823948 importierten Dateien: `ddb8e1081dc7afee5a3aa11c743607093b0ba39c`
- Lauf: [Import and crop game assets – Nr. 120](https://github.com/MrLongNight/GrowCrafter_Academy/actions/runs/48234067088)

## Vollständige Einzelübersicht

| Asset-ID | Kategorie | Datei im Repo | Quelle | Importstatus | Sichtprüfung |
|---|---|---|---|---|---|
| `grow_tent_closed` | Equipment | `assets/sprites/equipment/growzelt_geschlossen_leer.png` | User-Upload | Laufzeit-PNG im Repo | Offen (draft) |
| `grow_tent_open` | Equipment | `assets/sprites/equipment/growzelt_offen_leer.png` | User-Upload | Laufzeit-PNG im Repo | Offen (draft) |
| `plant_growth_master_sheet` | Master-/Quellbilder | `assets/source/generated/plant_growth_master_sheet.png` | ChatGPT | Quelle im Archiv | Offen (draft) |
| `game_status_icon_master_sheet` | Master-/Quellbilder | `assets/source/generated/game_status_icon_master_sheet.png` | ChatGPT | Quelle im Archiv | Offen (draft) |
| `thermo_hygrometer_background_removal_test` | Master-/Quellbilder | `assets/source/generated/thermo_hygrometer_background_removal_test.png` | Game Asset Studio | Quelle im Archiv | Offen (draft) |
| `led_lampe_shop` | Equipment | `assets/sprites/equipment/equip_led_lampe_shop.png` | Game Asset Studio | Laufzeit-PNG im Repo | Offen (draft) |
| `led_lampe_ingame_off` | Equipment | `assets/sprites/equipment/equip_led_lampe_ingame_off.png` | Game Asset Studio | Laufzeit-PNG im Repo | Offen (draft) |
| `led_lampe_ingame_on` | Equipment | `assets/sprites/equipment/equip_led_lampe_ingame_on.png` | Game Asset Studio | Laufzeit-PNG im Repo | Offen (draft) |
| `abluftventilator_shop` | Equipment | `assets/sprites/equipment/equip_abluftventilator_shop.png` | Game Asset Studio | Laufzeit-PNG im Repo | Offen (draft) |
| `aktivkohlefilter_shop` | Equipment | `assets/sprites/equipment/equip_aktivkohlefilter_shop.png` | Game Asset Studio | Laufzeit-PNG im Repo | Offen (draft) |
| `umluftventilator_shop` | Equipment | `assets/sprites/equipment/equip_umluftventilator_shop.png` | Game Asset Studio | Laufzeit-PNG im Repo | Offen (draft) |
| `umluftventilator_ingame_base` | Equipment | `assets/sprites/equipment/equip_umluftventilator_ingame_base.png` | Game Asset Studio | Laufzeit-PNG im Repo | Offen (draft) |
| `equip_umluftventilator_anim_01` | Equipment | `assets/sprites/equipment/umluftventilator/equip_umluftventilator_anim_01.png` | Game Asset Studio | Laufzeit-PNG im Repo | Offen (draft) |
| `equip_umluftventilator_anim_02` | Equipment | `assets/sprites/equipment/umluftventilator/equip_umluftventilator_anim_02.png` | Game Asset Studio | Laufzeit-PNG im Repo | Offen (draft) |
| `equip_umluftventilator_anim_03` | Equipment | `assets/sprites/equipment/umluftventilator/equip_umluftventilator_anim_03.png` | Game Asset Studio | Laufzeit-PNG im Repo | Offen (draft) |
| `equip_umluftventilator_anim_04` | Equipment | `assets/sprites/equipment/umluftventilator/equip_umluftventilator_anim_04.png` | Game Asset Studio | Laufzeit-PNG im Repo | Offen (draft) |
| `equip_umluftventilator_anim_05` | Equipment | `assets/sprites/equipment/umluftventilator/equip_umluftventilator_anim_05.png` | Game Asset Studio | Laufzeit-PNG im Repo | Offen (draft) |
| `equip_umluftventilator_anim_06` | Equipment | `assets/sprites/equipment/umluftventilator/equip_umluftventilator_anim_06.png` | Game Asset Studio | Laufzeit-PNG im Repo | Offen (draft) |
| `equip_umluftventilator_anim_07` | Equipment | `assets/sprites/equipment/umluftventilator/equip_umluftventilator_anim_07.png` | Game Asset Studio | Laufzeit-PNG im Repo | Offen (draft) |
| `equip_umluftventilator_anim_08` | Equipment | `assets/sprites/equipment/umluftventilator/equip_umluftventilator_anim_08.png` | Game Asset Studio | Laufzeit-PNG im Repo | Offen (draft) |
| `flexschlauch_shop` | Equipment | `assets/sprites/equipment/equip_flexschlauch_shop.png` | Game Asset Studio | Laufzeit-PNG im Repo | Offen (draft) |
| `flexschlauch_ingame` | Equipment | `assets/sprites/equipment/equip_flexschlauch_ingame.png` | Game Asset Studio | Laufzeit-PNG im Repo | Offen (draft) |
| `gegenstaende_master_sheet` | Gegenstände | `assets/source/generated/gegenstaende/master_sheet.png` | Game Asset Studio | Quelle im Archiv | Offen (draft) |
| `gegenstand_buch_lernen` | Gegenstände | `assets/sprites/gegenstaende/gegenstand_buch_lernen.png` | Game Asset Studio | Laufzeit-PNG im Repo | Offen (draft) |
| `gegenstand_stern_voll` | Gegenstände | `assets/sprites/gegenstaende/gegenstand_stern_voll.png` | Game Asset Studio | Laufzeit-PNG im Repo | Offen (draft) |
| `gegenstand_stern_leer` | Gegenstände | `assets/sprites/gegenstaende/gegenstand_stern_leer.png` | Game Asset Studio | Laufzeit-PNG im Repo | Offen (draft) |
| `gegenstand_buero_klemmbrett` | Gegenstände | `assets/sprites/gegenstaende/gegenstand_buero_klemmbrett.png` | Game Asset Studio | Laufzeit-PNG im Repo | Offen (draft) |
| `ui_status_icons_master_sheet` | Master-/Quellbilder | `assets/source/generated/ui/status_icons_master_sheet.png` | Game Asset Studio | Quelle im Archiv | Offen (draft) |
| `ui_icon_wasser` | UI-Icons | `assets/ui/icons/ui_icon_wasser.png` | Game Asset Studio | Laufzeit-PNG im Repo | Offen (draft) |
| `ui_icon_naehrstoffe` | UI-Icons | `assets/ui/icons/ui_icon_naehrstoffe.png` | Game Asset Studio | Laufzeit-PNG im Repo | Offen (draft) |
| `ui_icon_licht` | UI-Icons | `assets/ui/icons/ui_icon_licht.png` | Game Asset Studio | Laufzeit-PNG im Repo | Offen (draft) |
| `ui_icon_temperatur` | UI-Icons | `assets/ui/icons/ui_icon_temperatur.png` | Game Asset Studio | Laufzeit-PNG im Repo | Offen (draft) |
| `ui_icon_luftfeuchte` | UI-Icons | `assets/ui/icons/ui_icon_luftfeuchte.png` | Game Asset Studio | Laufzeit-PNG im Repo | Offen (draft) |
| `ui_icon_gesundheit` | UI-Icons | `assets/ui/icons/ui_icon_gesundheit.png` | Game Asset Studio | Laufzeit-PNG im Repo | Offen (draft) |
| `ui_icon_stress` | UI-Icons | `assets/ui/icons/ui_icon_stress.png` | Game Asset Studio | Laufzeit-PNG im Repo | Offen (draft) |
| `ui_icon_coin` | UI-Icons | `assets/ui/icons/ui_icon_coin.png` | Game Asset Studio | Laufzeit-PNG im Repo | Offen (draft) |
| `ui_icon_pruefung` | UI-Icons | `assets/ui/icons/ui_icon_pruefung.png` | Game Asset Studio | Laufzeit-PNG im Repo | Offen (draft) |
| `ui_icon_tagebuch` | UI-Icons | `assets/ui/icons/ui_icon_tagebuch.png` | Game Asset Studio | Laufzeit-PNG im Repo | Offen (draft) |
| `ui_icon_stern_voll` | UI-Icons | `assets/ui/icons/ui_icon_stern_voll.png` | Game Asset Studio | Laufzeit-PNG im Repo | Offen (draft) |
| `ui_icon_stern_leer` | UI-Icons | `assets/ui/icons/ui_icon_stern_leer.png` | Game Asset Studio | Laufzeit-PNG im Repo | Offen (draft) |
| `plant_growth_master_sheet_v2` | Master-/Quellbilder | `assets/source/generated/plant_growth_master_sheet_v2.png` | Game Asset Studio | Quelle im Archiv | Offen (draft) |
| `pflanze_keimling_gesund` | Pflanzen | `assets/sprites/pflanzen/pflanze_keimling_gesund.png` | Game Asset Studio | Laufzeit-PNG im Repo | Offen (draft) |
| `pflanze_saemling_gesund` | Pflanzen | `assets/sprites/pflanzen/pflanze_saemling_gesund.png` | Game Asset Studio | Laufzeit-PNG im Repo | Offen (draft) |
| `pflanze_veg1_gesund` | Pflanzen | `assets/sprites/pflanzen/pflanze_veg1_gesund.png` | Game Asset Studio | Laufzeit-PNG im Repo | Offen (draft) |
| `pflanze_veg2_gesund` | Pflanzen | `assets/sprites/pflanzen/pflanze_veg2_gesund.png` | Game Asset Studio | Laufzeit-PNG im Repo | Offen (draft) |
| `pflanze_bluete2_gesund` | Pflanzen | `assets/sprites/pflanzen/pflanze_bluete2_gesund.png` | Game Asset Studio | Laufzeit-PNG im Repo | Offen (draft) |
| `pflanze_samen_gesund` | Pflanzen | `assets/sprites/pflanzen/pflanze_samen_gesund.png` | Game Asset Studio | Laufzeit-PNG im Repo | Offen (draft) |
| `pflanze_vorbluete_gesund` | Pflanzen | `assets/sprites/pflanzen/pflanze_vorbluete_gesund.png` | Game Asset Studio | Laufzeit-PNG im Repo | Offen (draft) |
| `pflanze_bluete1_gesund` | Pflanzen | `assets/sprites/pflanzen/pflanze_bluete1_gesund.png` | Game Asset Studio | Laufzeit-PNG im Repo | Offen (draft) |
| `pflanze_bluete3_gesund` | Pflanzen | `assets/sprites/pflanzen/pflanze_bluete3_gesund.png` | Game Asset Studio | Laufzeit-PNG im Repo | Offen (draft) |
| `pflanze_erntereif_gesund` | Pflanzen | `assets/sprites/pflanzen/pflanze_erntereif_gesund.png` | Game Asset Studio | Laufzeit-PNG im Repo | Offen (draft) |
| `pflanze_veg2_welk` | Pflanzen | `assets/sprites/pflanzen/pflanze_veg2_welk.png` | Game Asset Studio | Laufzeit-PNG im Repo | Offen (draft) |
| `pflanze_veg2_ueberwaessert` | Pflanzen | `assets/sprites/pflanzen/pflanze_veg2_ueberwaessert.png` | Game Asset Studio | Laufzeit-PNG im Repo | Offen (draft) |
| `pflanze_veg2_mangel` | Pflanzen | `assets/sprites/pflanzen/pflanze_veg2_mangel.png` | Game Asset Studio | Laufzeit-PNG im Repo | Offen (draft) |
| `pflanze_veg2_brand` | Pflanzen | `assets/sprites/pflanzen/pflanze_veg2_brand.png` | Game Asset Studio | Laufzeit-PNG im Repo | Offen (draft) |
| `pflanze_veg2_hitze` | Pflanzen | `assets/sprites/pflanzen/pflanze_veg2_hitze.png` | Game Asset Studio | Laufzeit-PNG im Repo | Offen (draft) |
| `pflanze_veg2_schimmel` | Pflanzen | `assets/sprites/pflanzen/pflanze_veg2_schimmel.png` | Game Asset Studio | Laufzeit-PNG im Repo | Offen (draft) |
| `pflanze_bluete2_welk` | Pflanzen | `assets/sprites/pflanzen/pflanze_bluete2_welk.png` | Game Asset Studio | Laufzeit-PNG im Repo | Offen (draft) |
| `pflanze_bluete2_ueberwaessert` | Pflanzen | `assets/sprites/pflanzen/pflanze_bluete2_ueberwaessert.png` | Game Asset Studio | Laufzeit-PNG im Repo | Offen (draft) |
| `pflanze_bluete2_mangel` | Pflanzen | `assets/sprites/pflanzen/pflanze_bluete2_mangel.png` | Game Asset Studio | Laufzeit-PNG im Repo | Offen (draft) |
| `pflanze_bluete2_brand` | Pflanzen | `assets/sprites/pflanzen/pflanze_bluete2_brand.png` | Game Asset Studio | Laufzeit-PNG im Repo | Offen (draft) |
| `pflanze_bluete2_hitze` | Pflanzen | `assets/sprites/pflanzen/pflanze_bluete2_hitze.png` | Game Asset Studio | Laufzeit-PNG im Repo | Offen (draft) |
| `pflanze_bluete2_schimmel` | Pflanzen | `assets/sprites/pflanzen/pflanze_bluete2_schimmel.png` | Game Asset Studio | Laufzeit-PNG im Repo | Offen (draft) |
| `thermo_hygrometer_shop` | Equipment | `assets/sprites/equipment/equip_thermo_hygrometer_shop.png` | Game Asset Studio | Laufzeit-PNG im Repo | Offen (draft) |
| `timer_switch_shop` | Equipment | `assets/sprites/equipment/equip_timer_switch_shop.png` | Game Asset Studio | Laufzeit-PNG im Repo | Offen (draft) |
| `plant_pot_small_shop` | Equipment | `assets/sprites/equipment/equip_plant_pot_small_shop.png` | Game Asset Studio | Laufzeit-PNG im Repo | Offen (draft) |
| `plant_pot_large_shop` | Equipment | `assets/sprites/equipment/equip_plant_pot_large_shop.png` | Game Asset Studio | Laufzeit-PNG im Repo | Offen (draft) |
| `watering_can_shop` | Equipment | `assets/sprites/equipment/equip_watering_can_shop.png` | Game Asset Studio | Laufzeit-PNG im Repo | Offen (draft) |
| `soil_bag_shop` | Equipment | `assets/sprites/equipment/equip_soil_bag_shop.png` | Game Asset Studio | Laufzeit-PNG im Repo | Offen (draft) |
| `pruning_scissors_shop` | Equipment | `assets/sprites/equipment/equip_pruning_scissors_shop.png` | Game Asset Studio | Laufzeit-PNG im Repo | Offen (draft) |
| `drying_net_shop` | Equipment | `assets/sprites/equipment/equip_drying_net_shop.png` | Game Asset Studio | Laufzeit-PNG im Repo | Offen (draft) |
| `nutrient_growth_bottle_shop` | Equipment | `assets/sprites/equipment/equip_nutrient_growth_bottle_shop.png` | Game Asset Studio | Laufzeit-PNG im Repo | Offen (draft) |
| `nutrient_bloom_bottle_shop` | Equipment | `assets/sprites/equipment/equip_nutrient_bloom_bottle_shop.png` | Game Asset Studio | Laufzeit-PNG im Repo | Offen (draft) |
| `storage_jar_shop` | Equipment | `assets/sprites/equipment/equip_storage_jar_shop.png` | Game Asset Studio | Laufzeit-PNG im Repo | Offen (draft) |
| `digital_scale_shop` | Equipment | `assets/sprites/equipment/equip_digital_scale_shop.png` | Game Asset Studio | Laufzeit-PNG im Repo | Offen (draft) |
| `shop_category_icons_master_sheet` | Master-/Quellbilder | `assets/source/generated/shop/shop_category_icons_master_sheet.png` | Game Asset Studio | Quelle im Archiv | Offen (draft) |
| `shop_kategorie_genetik` | Shop-Kategorien | `assets/sprites/shop/categories/shop_kategorie_genetik.png` | Game Asset Studio | Laufzeit-PNG im Repo | Offen (draft) |
| `shop_kategorie_substrat` | Shop-Kategorien | `assets/sprites/shop/categories/shop_kategorie_substrat.png` | Game Asset Studio | Laufzeit-PNG im Repo | Offen (draft) |
| `shop_kategorie_licht` | Shop-Kategorien | `assets/sprites/shop/categories/shop_kategorie_licht.png` | Game Asset Studio | Laufzeit-PNG im Repo | Offen (draft) |
| `shop_kategorie_klima` | Shop-Kategorien | `assets/sprites/shop/categories/shop_kategorie_klima.png` | Game Asset Studio | Laufzeit-PNG im Repo | Offen (draft) |
| `shop_kategorie_bewaesserung` | Shop-Kategorien | `assets/sprites/shop/categories/shop_kategorie_bewaesserung.png` | Game Asset Studio | Laufzeit-PNG im Repo | Offen (draft) |
| `shop_kategorie_naehrstoffe` | Shop-Kategorien | `assets/sprites/shop/categories/shop_kategorie_naehrstoffe.png` | Game Asset Studio | Laufzeit-PNG im Repo | Offen (draft) |
| `shop_kategorie_ernte` | Shop-Kategorien | `assets/sprites/shop/categories/shop_kategorie_ernte.png` | Game Asset Studio | Laufzeit-PNG im Repo | Offen (draft) |
| `tent_padlock_shop` | Equipment | `assets/sprites/equipment/equip_tent_padlock_shop.png` | Game Asset Studio | Laufzeit-PNG im Repo | Offen (draft) |
| `lockable_storage_box_shop` | Equipment | `assets/sprites/equipment/equip_lockable_storage_box_shop.png` | Game Asset Studio | Laufzeit-PNG im Repo | Offen (draft) |
| `seed_packet_regular_shop` | Equipment | `assets/sprites/equipment/equip_seed_packet_regular_shop.png` | Game Asset Studio | Laufzeit-PNG im Repo | Offen (draft) |
| `seed_packet_violet_variant_shop` | Equipment | `assets/sprites/equipment/equip_seed_packet_violet_variant_shop.png` | Game Asset Studio | Laufzeit-PNG im Repo | Offen (draft) |
| `shop_npc_portraits_master_sheet` | Master-/Quellbilder | `assets/source/generated/shop/shop_npc_portraits_master_sheet.png` | Game Asset Studio | Quelle im Archiv | Offen (draft) |
| `shop_npc_neutral` | Shop-Porträts | `assets/sprites/shop/npc/shop_npc_neutral.png` | Game Asset Studio | Laufzeit-PNG im Repo | Offen (draft) |
| `shop_npc_happy` | Shop-Porträts | `assets/sprites/shop/npc/shop_npc_happy.png` | Game Asset Studio | Laufzeit-PNG im Repo | Offen (draft) |
| `shop_npc_surprised` | Shop-Porträts | `assets/sprites/shop/npc/shop_npc_surprised.png` | Game Asset Studio | Laufzeit-PNG im Repo | Offen (draft) |
| `seed_bank_emblems_master_sheet` | Master-/Quellbilder | `assets/source/generated/shop/seed_bank_emblems_master_sheet.png` | Game Asset Studio | Quelle im Archiv | Offen (draft) |
| `shop_samenbank_01` | Samenbank-Symbole | `assets/sprites/shop/seed_banks/shop_samenbank_01.png` | Game Asset Studio | Laufzeit-PNG im Repo | Offen (draft) |
| `shop_samenbank_02` | Samenbank-Symbole | `assets/sprites/shop/seed_banks/shop_samenbank_02.png` | Game Asset Studio | Laufzeit-PNG im Repo | Offen (draft) |
| `shop_samenbank_03` | Samenbank-Symbole | `assets/sprites/shop/seed_banks/shop_samenbank_03.png` | Game Asset Studio | Laufzeit-PNG im Repo | Offen (draft) |
| `course_indoor_basics_icons_master_sheet` | Kurs-Icons | `assets/source/generated/courses/course_indoor_basics_icons_master_sheet.png` | Game Asset Studio | Quelle im Archiv | Offen (draft) |
| `kurs_cover_indoor_basics` | Kurs-Icons | `assets/sprites/courses/kurs_cover_indoor_basics.png` | Game Asset Studio | Laufzeit-PNG im Repo | Offen (draft) |
| `kurs_teil_1_icon` | Kurs-Icons | `assets/sprites/courses/kurs_teil_1_icon.png` | Game Asset Studio | Laufzeit-PNG im Repo | Offen (draft) |
| `kurs_teil_2_icon` | Kurs-Icons | `assets/sprites/courses/kurs_teil_2_icon.png` | Game Asset Studio | Laufzeit-PNG im Repo | Offen (draft) |
| `kurs_teil_3_icon` | Kurs-Icons | `assets/sprites/courses/kurs_teil_3_icon.png` | Game Asset Studio | Laufzeit-PNG im Repo | Offen (draft) |
| `kurs_teil_4_icon` | Kurs-Icons | `assets/sprites/courses/kurs_teil_4_icon.png` | Game Asset Studio | Laufzeit-PNG im Repo | Offen (draft) |
| `kurs_teil_5_icon` | Kurs-Icons | `assets/sprites/courses/kurs_teil_5_icon.png` | Game Asset Studio | Laufzeit-PNG im Repo | Offen (draft) |
| `kurs_teil_6_icon` | Kurs-Icons | `assets/sprites/courses/kurs_teil_6_icon.png` | Game Asset Studio | Laufzeit-PNG im Repo | Offen (draft) |
| `kurs_teil_7_icon` | Kurs-Icons | `assets/sprites/courses/kurs_teil_7_icon.png` | Game Asset Studio | Laufzeit-PNG im Repo | Offen (draft) |
| `jobs_warehouse_props_master_sheet` | Job-Props | `assets/source/generated/jobs/jobs_warehouse_props_master_sheet.png` | Game Asset Studio | Quelle im Archiv | Offen (draft) |
| `job_lager_prop_kartons` | Job-Props | `assets/sprites/jobs/warehouse/job_lager_prop_kartons.png` | Game Asset Studio | Laufzeit-PNG im Repo | Offen (draft) |
| `job_lager_prop_hubwagen` | Job-Props | `assets/sprites/jobs/warehouse/job_lager_prop_hubwagen.png` | Game Asset Studio | Laufzeit-PNG im Repo | Offen (draft) |
| `job_lager_prop_palette` | Job-Props | `assets/sprites/jobs/warehouse/job_lager_prop_palette.png` | Game Asset Studio | Laufzeit-PNG im Repo | Offen (draft) |
| `disposal_assets_master_sheet` | Master-/Quellbilder | `assets/source/generated/disposal/disposal_assets_master_sheet.png` | Game Asset Studio | Quelle im Archiv | Offen (draft) |
| `entsorgung_biotonne_offen` | Entsorgung | `assets/sprites/entsorgung/entsorgung_biotonne_offen.png` | Game Asset Studio | Laufzeit-PNG im Repo | Offen (draft) |
| `entsorgung_garten_sack` | Entsorgung | `assets/sprites/entsorgung/entsorgung_garten_sack.png` | Game Asset Studio | Laufzeit-PNG im Repo | Offen (draft) |
| `entsorgung_zerkleinern_icon` | Entsorgung | `assets/sprites/entsorgung/entsorgung_zerkleinern_icon.png` | Game Asset Studio | Laufzeit-PNG im Repo | Offen (draft) |
| `plant_harvest_assets_master_sheet` | Master-/Quellbilder | `assets/source/generated/pflanzen/plant_harvest_assets_master_sheet.png` | Game Asset Studio | Für GitHub-Actions-Import vorgemerkt | Offen (draft) |
| `pflanze_tot_veg` | Pflanzen | `assets/sprites/pflanzen/pflanze_tot_veg.png` | Game Asset Studio | Für GitHub-Actions-Import vorgemerkt | Offen (draft) |
| `pflanze_tot_bluete` | Pflanzen | `assets/sprites/pflanzen/pflanze_tot_bluete.png` | Game Asset Studio | Für GitHub-Actions-Import vorgemerkt | Offen (draft) |
| `ernte_trocknung_haengend` | Ernte | `assets/sprites/pflanzen/ernte_trocknung_haengend.png` | Game Asset Studio | Für GitHub-Actions-Import vorgemerkt | Offen (draft) |
| `ernte_glas_leer` | Ernte | `assets/sprites/pflanzen/ernte_glas_leer.png` | Game Asset Studio | Für GitHub-Actions-Import vorgemerkt | Offen (draft) |
| `ernte_glas_voll` | Ernte | `assets/sprites/pflanzen/ernte_glas_voll.png` | Game Asset Studio | Für GitHub-Actions-Import vorgemerkt | Offen (draft) |
| `ernte_trockennetz` | Ernte | `assets/sprites/pflanzen/ernte_trockennetz.png` | Game Asset Studio | Für GitHub-Actions-Import vorgemerkt | Offen (draft) |

**Wichtig:** 100 Laufzeit-PNGs sind technisch im Repo vorhanden. Der grobe Zielwert liegt bei ca. 140. Noch keine Asset-Grafik ist im Manifest visuell endgültig freigegeben; alle 120 Einträge stehen weiterhin auf `draft`.
