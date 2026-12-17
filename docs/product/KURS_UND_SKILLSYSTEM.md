# GrowCrafter Academy – Kurs- und Skillsystem

- **Schema-Version:** `1.1.0`
- **Rechtsstand (KCanG):** `2026-12-09`
- **Spielwährung:** `Coins` (1 € = 1 Coin · Startkapital: 500 Coins)
- **Verknüpfte Kataloge:** `S01_growshop` (`game_assets/runtime/data/growshop_catalog.json`) & `S02_seedshop` (`game_assets/runtime/data/seedshop_catalog.json`)

## 1. Kernprinzip des Skillsystems

Das Fortschrittssystem trennt gezielt zwischen **Fachwissen** (Freischaltung im Shop) und **Budget** (Auswahl innerhalb einer Preisklasse):

1. **Fach-Lizenzen (Harte Unlocks):** Jeder bestandene Zwischentest einer Kurseinheit (`T1_E01`–`T9_X07`) bzw. jedes bestandene Spezial-Seminar (`SEM_01`–`SEM_08`) schaltet sofort die zugehörigen Produktkategorien in `S01_growshop` oder `S02_seedshop` frei.
2. **Stufen-Zertifikate & Praxis-XP (Weiche Progression):** Bestandene Stufen-Abschlusstests schalten die nächste Kompetenzstufe frei (`Einsteiger → Standard → Experte`). Zusätzlich steigt der Spieler über Kurs- und Praxis-XP im Grower-Rang (`Level 1–30`) auf und erhält Komfort-Perks (Shop-Rabatt, geringerer Geräteverschleiß, präzisere Blick-Diagnose, mehr Angebots-Slots).
3. **3-Angebote-Trade-off-Prinzip:** Pro freigeschalteter Kategorie und Preisklasse stehen in der Regel mehrere fiktive Hersteller-Angebote (`budget_pick`, `balanced`, `best_in_tier`) mit realistischen Vor- und Nachteilen zur Auswahl.

## 2. Kompetenzstufen & Prüfungsregeln

| Stufe / Typ | Fragen pro Versuch | Pool-Größe | Bestehensgrenze | Zeitlimit | XP (Erstbestehen) | Shop-Tier |
| :--- | :---: | :---: | :---: | :---: | :---: | :--- |
| Zwischentest – Stufe 1 (Einsteiger) | 5 | 20 | 80 % | 3 Min. | +60 XP | Tier 1 (Einsteiger) |
| Zwischentest – Stufe 2 (Standard) | 5 | 25 | 80 % | 3 Min. | +100 XP | Tier 2 (Standard) |
| Zwischentest – Stufe 3 (Experte) | 6 | 25 | 80 % | 3 Min. | +150 XP | Tier 3 (Premium) |
| Abschlusstest – Stufe 1 (Einsteiger) | 10 | 35 Transfer + Einzelpools | 80 % | 5 Min. | +200–250 XP | Schaltet Stufe 2 frei |
| Abschlusstest – Stufe 2 (Standard) | 12 | 35 Transfer + Einzelpools | 80 % | 6 Min. | +400–450 XP | Schaltet Stufe 3 frei |
| Abschlusstest – Stufe 3 (Experte) | 12 | 35 Transfer + Einzelpools | 80 % | 6 Min. | +650–700 XP | Track-Meisterschaft |
| Spezial-Seminar (`SEM_01`–`SEM_08`) | 6 | 20 | 80 % | 3 Min. | +350–450 XP | Komfort- & Spezialtechnik |

### Weitere Praxis-XP-Quellen

- **KCanG-konforme Ernte:** `+180 XP`
- **Stressfreie Grow-Woche:** `+40 XP`
- **Korrekte Mangel-/Lockout-Diagnose:** `+25 XP`

## 3. Grower-Ränge & Perks (Level 1–30)

| Level | Rang-Titel | Benötigte XP | Shop-Rabatt | Verschleiß-Reduktion | Blick-Diagnose | Wochen-Deals |
| :---: | :--- | :---: | :---: | :---: | :---: | :---: |
| 1 | **Fensterbank-Neuling** | 0 | −0 % | −0 % | 40 % | 1 Slots |
| 3 | **Zelt-Einrichter** | 400 | −2 % | −5 % | 55 % | 1 Slots |
| 5 | **KCanG-Musterschüler** | 1000 | −3 % | −8 % | 65 % | 2 Slots |
| 10 | **VPD-Regeltechniker** | 2800 | −5 % | −12 % | 78 % | 2 Slots |
| 15 | **Substrat-Alchemist** | 5500 | −7 % | −18 % | 86 % | 3 Slots |
| 20 | **CEA-Agraringenieur** | 9500 | −9 % | −24 % | 93 % | 3 Slots |
| 25 | **Phytochemie-Meister** | 14500 | −11 % | −30 % | 97 % | 4 Slots |
| 30 | **GrowCrafter-Koryphäe** | 21000 | −12 % | −35 % | 100 % | 4 Slots |

## 4. Spielszenen-Referenz (kanonische Szenen-IDs)

| Szenen-ID | Bezeichnung |
| :--- | :--- |
| `S01_growshop` | Growshop (Innenraum) |
| `S02_seedshop` | Seedshop / Mutterpflanzen-Growraum |
| `S03_wohnzimmer` | Wohnzimmer |
| `S04_schlafzimmer` | Schlafzimmer |
| `S05_schlafzimmer_growzelt` | Growzelt-Innenansicht |
| `S06_stadtstrasse_01` | Wohnstraße (Heimat-Kiez) |
| `S07_stadtstrasse_02` | Einkaufsstraße (Growshop-Meile) |
| `S08_balkon` | Balkon (2. OG) |
| `S09_stadtpark` | Stadtpark |
| `S10_job_lager` | Nebenjob – Warenlager / Logistik |
| `S11_entsorgung` | Entsorgungs-Station (Innenhof) |

## 5. Die 9 Haupt-Tracks (27 Kurse · 157 Lerneinheiten)

### T1: Erde und Indoor-Bedarf (20 Einheiten · `S01_growshop`) *(MVP-Kern)*

#### T1_S1 – Stufe 1: Einsteiger (Voraussetzung: Keine · Abschluss-XP: +250)

| Einheit-ID | Titel | Freigeschaltete Shop-Kategorien |
| :--- | :--- | :--- |
| `T1_E01` | Rechtsrahmen KCanG im privaten Eigenanbau | `security_kcang_t1` |
| `T1_E02` | Basis-Setup: Growzelt, Abluft und Geruchsfilterung | `tents_indoor_t1`, `ventilation_akf_t1` |
| `T1_E03` | Grundprinzipien der LED-Beleuchtung und Lichtzyklen | `lighting_t1`, `lighting_accessories_t1` |
| `T1_E04` | Pflanzsubstrat, Topfwahl und Keimung auf Erde | `soil_pots_indoor_t1`, `seedshop_starter_bridge` |
| `T1_E05` | Richtig Gießen, Klima-Leitplanken und Basis-Düngung | `meters_climate_t1`, `nutrients_soil_t1` |
| `T1_E06` | Vom Blütenansatz bis zur rechtskonformen Basis-Ernte | `post_harvest_basic_t1` |

#### T1_S2 – Stufe 2: Standard (Voraussetzung: T1_S1 · Abschluss-XP: +450)

| Einheit-ID | Titel | Freigeschaltete Shop-Kategorien |
| :--- | :--- | :--- |
| `T1_S01` | Substrat-pH, Wasseralkalinität und Säure-Pufferung | `meters_ph_t2` |
| `T1_S02` | EC-Messung, Salzakkumulation und Drain-Management | `meters_ec_t2` |
| `T1_S03` | Sättigungsdampfdruckdefizit (VPD) und Mikroklima-Führung | `ventilation_ec_t2` |
| `T1_S04` | PPFD, DLI und räumliche Lichtverteilung optimieren | `lighting_t2`, `meters_par_t2` |
| `T1_S05` | Systematische Diagnose: Echter Mangel vs. Nährstoff-Lockout | `nutrients_soil_t2` |
| `T1_S06` | Gefäßgeometrie, Wurzelbelüftung und Umtopf-Strategie | `tents_indoor_t2`, `soil_pots_t2` |
| `T1_S07` | AKF-Feuchtephysik und prophylaktische Raumhygiene | `akf_hygiene_t2` |

#### T1_S3 – Stufe 3: Experte (Voraussetzung: T1_S2 · Abschluss-XP: +700)

| Einheit-ID | Titel | Freigeschaltete Shop-Kategorien |
| :--- | :--- | :--- |
| `T1_X01` | Stoffbilanz-Fertigation und phasenabhängige Nährstoff-Allokation | `nutrients_salts_t3` |
| `T1_X02` | Stickstoff-Formen (NH4+/NO3-), Phosphor-Effizienz und Ionome | `meters_lab_phec_t3` |
| `T1_X03` | Blatttemperatur-Energiebilanz, DIF und Transpirations-Kopplung | `ventilation_pro_t3`, `meters_ir_leaf_t3` |
| `T1_X04` | Photobiologie am Limit: ePAR, Blau-Anteil und Photoinhibition | `lighting_t3` |
| `T1_X05` | Kontrollierter Trocken- und Salzstress: Potenziale und Grenzen | `meters_substrate_tdr_t3` |
| `T1_X06` | Evidenz-Audit: Flushing und Dunkelphasen vor der Ernte | `meters_extraction_t3` |
| `T1_X07` | Energie-, Wasser- und Klimabilanz im geschlossenen Indoor-Anbau | `tents_indoor_t3`, `meters_power_t3` |

### T2: Erde und Outdoor-Bedarf (17 Einheiten · `S01_growshop`)

#### T2_S1 – Stufe 1: Einsteiger (Voraussetzung: Keine · Abschluss-XP: +200)

| Einheit-ID | Titel | Freigeschaltete Shop-Kategorien |
| :--- | :--- | :--- |
| `T2_E01` | KCanG-konformer Outdoor-Standort: Licht, Schutz und Sicherung | `security_outdoor_t1` |
| `T2_E02` | Aussaatfenster, Frostgrenze und Vorzucht | `outdoor_frost_t1` |
| `T2_E03` | Outdoor-Gefäße, Erdvolumen und Drainage bei Regen | `outdoor_pots_soil_t1` |
| `T2_E04` | Bewässerung, Windschutz und Basis-Düngung im Freien | `outdoor_care_t1` |

#### T2_S2 – Stufe 2: Standard (Voraussetzung: T2_S1 · Abschluss-XP: +400)

| Einheit-ID | Titel | Freigeschaltete Shop-Kategorien |
| :--- | :--- | :--- |
| `T2_S01` | Europäische Photoperiode und kritische Tageslänge (47°-55° N) | `outdoor_logger_t2` |
| `T2_S02` | Evapotranspiration, Kulturfaktor (Kc) und Wasserhaushalt | `outdoor_water_t2` |
| `T2_S03` | Nährstoffauswaschung und standortangepasste Nachdüngung | `outdoor_nutrients_t2` |
| `T2_S04` | Regen-, Hagel- und Herbstfeuchte-Schutz gegen Botrytis | `outdoor_shelter_t2` |
| `T2_S05` | Thermischer Stress und Strahlungshaushalt unter Freiland-Sonne | `outdoor_shade_t2` |
| `T2_S06` | Freiland-Schädlingskomplex erkennen und mechanisch abwehren | `outdoor_pest_barrier_t2` |

#### T2_S3 – Stufe 3: Experte (Voraussetzung: T2_S2 · Abschluss-XP: +650)

| Einheit-ID | Titel | Freigeschaltete Shop-Kategorien |
| :--- | :--- | :--- |
| `T2_X01` | Phänologische Entwicklungsmodellierung (Temperatur und Photoperiode) | `outdoor_weather_station_t3` |
| `T2_X02` | Freiland-Bodenphysik, Kalkung und pH-Korrektur im gewachsenen Boden | `outdoor_soil_lab_t3` |
| `T2_X03` | Wasserproduktivität (WP) und regulierte Defizitbewässerung | `outdoor_sdi_t3` |
| `T2_X04` | Mikroklima-Physik, Wind-Grenzschicht und Verdunstungskälte | `outdoor_greenhouse_t3` |
| `T2_X05` | Windbestäubung, Pollenflug-Risiko und Samenfreiheit im Freiland | `outdoor_pollen_shield_t3` |
| `T2_X06` | Genotyp-x-Umwelt-Interaktion (GxE) und Pathogen-Resilienz | `outdoor_trellis_t3` |
| `T2_X07` | Outdoor-Ökobilanz, Schwermetall-Aufnahme und Boden-Nachhaltigkeit | `outdoor_heavy_metal_test_t3` |

### T3: Indoor Living Soil und Organik (17 Einheiten · `S01_growshop`)

#### T3_S1 – Stufe 1: Einsteiger (Voraussetzung: Keine · Abschluss-XP: +200)

| Einheit-ID | Titel | Freigeschaltete Shop-Kategorien |
| :--- | :--- | :--- |
| `T3_E01` | Grundprinzip Living Soil: Bodenleben statt Nährsalze | `living_soil_media_t1` |
| `T3_E02` | Mindest-Topfvolumen, Kompost-Basis und Mulchschicht | `living_soil_pots_mulch_t1` |
| `T3_E03` | Feuchtigkeits-Konstanz und Wasserqualität für Mikroorganismen | `living_soil_water_t1` |
| `T3_E04` | Einfache organische Nachdüngung (Top-Dressing und Flüssig-Organik) | `living_soil_nutrients_t1` |

#### T3_S2 – Stufe 2: Standard (Voraussetzung: T3_S1 · Abschluss-XP: +400)

| Einheit-ID | Titel | Freigeschaltete Shop-Kategorien |
| :--- | :--- | :--- |
| `T3_S01` | C:N-Verhältnis, Mineralisation und Stickstoff-Immobilisation | `living_soil_amendments_t2` |
| `T3_S02` | Organische Stickstoff-Raten in Vegetation und Blüte | `living_soil_nutrients_t2` |
| `T3_S03` | Kationenaustauschkapazität (KAK) und natürliche pH-Pufferung | `living_soil_ph_buffer_t2` |
| `T3_S04` | Arbuskuläre Mykorrhizapilze (AMF) gezielt inokulieren | `living_soil_amf_t2` |
| `T3_S05` | Pflanzenwachstumsfördernde Rhizobakterien (PGPR) und Trichoderma | `living_soil_pgpr_t2` |
| `T3_S06` | Großbehälter-Feuchteführung und No-Till-Einstieg (Living-Soil-Beete) | `living_soil_notill_beds_t2` |

#### T3_S3 – Stufe 3: Experte (Voraussetzung: T3_S2 · Abschluss-XP: +650)

| Einheit-ID | Titel | Freigeschaltete Shop-Kategorien |
| :--- | :--- | :--- |
| `T3_X01` | Rhizosphären-Biochemie, Wurzelexsudate und mikrobielles Nahrungsnetz | `living_soil_microscopy_t3` |
| `T3_X02` | Mikrobielle Modulation von Sekundärmetaboliten | `living_soil_pro_inoculants_t3` |
| `T3_X03` | Huminstoffe, Pflanzenkohle (Biochar) und KAK-Langzeitarchitektur | `living_soil_biochar_t3` |
| `T3_X04` | Mehrzyklus-Rezyklierung (No-Till) und Basensättigungs-Analytik | `living_soil_re_amend_t3` |
| `T3_X05` | Induzierte Systemische Resistenz (ISR) und biologische Bodensuppression | `living_soil_biocontrol_t3` |
| `T3_X06` | Nitrifikations-Kinetik, Bodentemperatur und Belüftung in Living Soil | `living_soil_probes_t3` |
| `T3_X07` | Evidenz-Audit organischer Zusätze: Kohlenhydrat-Gaben und aerobe Extrakte | `living_soil_brewer_t3` |

### T4: Outdoor Living Soil und Bodenleben (17 Einheiten · `S01_growshop`)

#### T4_S1 – Stufe 1: Einsteiger (Voraussetzung: Keine · Abschluss-XP: +200)

| Einheit-ID | Titel | Freigeschaltete Shop-Kategorien |
| :--- | :--- | :--- |
| `T4_E01` | Lebendiger Gartenboden vs. gesichertes Outdoor-Hochbeet | `outdoor_raised_bed_t1` |
| `T4_E02` | Mulchschicht, Bodenfeuchte und Schutz vor Bodenerosion | `outdoor_mulch_t1` |
| `T4_E03` | Kompost, Wurmhumus und einfache Freiland-Basisversorgung | `outdoor_compost_t1` |
| `T4_E04` | Schonende Pflege des Bodenlebens im Saisonverlauf | `outdoor_soil_tools_t1` |

#### T4_S2 – Stufe 2: Standard (Voraussetzung: T4_S1 · Abschluss-XP: +400)

| Einheit-ID | Titel | Freigeschaltete Shop-Kategorien |
| :--- | :--- | :--- |
| `T4_S01` | Bodentextur (Sand, Schluff, Ton) und Aggregatstabilität | `outdoor_texture_t2` |
| `T4_S02` | Boden-pH, Kalkung und Spurenelement-Verfügbarkeit im Freiland | `outdoor_lime_ph_t2` |
| `T4_S03` | Gründüngung, lebender Mulch und Leguminosen-Symbiose | `outdoor_covercrop_t2` |
| `T4_S04` | Jahreszeitliche Bodentemperatur und Mineralisations-Timing | `outdoor_soil_starter_t2` |
| `T4_S05` | Outdoor-Mykorrhiza und mikrobielle Trockenheits-Pufferung | `living_soil_amf_t2` |
| `T4_S06` | Starkregen-Resilienz und organische Auswaschungs-Kontrolle | `outdoor_biochar_mix_t2` |

#### T4_S3 – Stufe 3: Experte (Voraussetzung: T4_S2 · Abschluss-XP: +650)

| Einheit-ID | Titel | Freigeschaltete Shop-Kategorien |
| :--- | :--- | :--- |
| `T4_X01` | Humusbilanzierung, Bodenorganische Substanz (SOM) und C-Dynamik | `outdoor_thermocompost_t3` |
| `T4_X02` | Mikrobielle Trockenstress-Genregulation durch AMF im Freiland | `living_soil_pro_inoculants_t3` |
| `T4_X03` | Endophytische Pilze und mikrobielle Konsortien mit Gesteinsmehl | `outdoor_rockdust_endophytes_t3` |
| `T4_X04` | Bodenbürtige Freiland-Pathogene biologisch unterdrücken | `living_soil_biocontrol_t3` |
| `T4_X05` | Schwermetall-Risikomanagement und Boden-Schadstoffanalytik | `outdoor_heavy_metal_test_t3` |
| `T4_X06` | Urease- und Nitrifikationsdynamik sowie Stickstoffverluste | `outdoor_redox_broadfork_t3` |
| `T4_X07` | Mehrjährige regenerative Fruchtfolge und No-Till-Freiland-Ökosysteme | `outdoor_raised_bed_t3` |

### T5: Wasserhaltende Substrate (Kokos & Steinwolle) (17 Einheiten · `S01_growshop`)

#### T5_S1 – Stufe 1: Einsteiger (Voraussetzung: Keine · Abschluss-XP: +200)

| Einheit-ID | Titel | Freigeschaltete Shop-Kategorien |
| :--- | :--- | :--- |
| `T5_E01` | Einführung in Kokosfaser und Steinwolle | `soilless_media_t1` |
| `T5_E02` | Substrat-Vorbereitung: Kokos puffern und Steinwolle konditionieren | `soilless_buffer_t1` |
| `T5_E03` | Voll-Fertigation: Warum jeder Gießgang Nährstoffe braucht | `soilless_nutrients_t1` |
| `T5_E04` | Richtig Bewässern mit Drain (Runoff) in Kokos und Steinwolle | `soilless_drain_t1` |

#### T5_S2 – Stufe 2: Standard (Voraussetzung: T5_S1 · Abschluss-XP: +400)

| Einheit-ID | Titel | Freigeschaltete Shop-Kategorien |
| :--- | :--- | :--- |
| `T5_S01` | Substratphysik: Porosität, AFP, WHC und leicht verfügbares Wasser | `soilless_media_t2` |
| `T5_S02` | KAK-Dynamik in Kokos: Kationen-Tausch und Ca/Mg-Bedarf | `soilless_nutrients_t2` |
| `T5_S03` | pH-Steuerung im erdlosen Wurzelraum (5,5-6,0) und Alkalinität | `meters_ph_t2` |
| `T5_S04` | Phasenoptimierte NPK- und Mg-Konzentrationen in Soilless-Kultur | `soilless_nutrients_t2` |
| `T5_S05` | Steinwolle-Hydraulik, Schwerkraft-Gradient und Hydrophobizität | `soilless_dryback_t2` |
| `T5_S06` | Drain-Analyse (Runoff-EC, Runoff-pH und Leaching Fraction) | `soilless_drain_table_t2` |

#### T5_S3 – Stufe 3: Experte (Voraussetzung: T5_S2 · Abschluss-XP: +650)

| Einheit-ID | Titel | Freigeschaltete Shop-Kategorien |
| :--- | :--- | :--- |
| `T5_X01` | Crop Steering: Vegetative vs. generative Bewässerungs- und EC-Signale | `meters_substrate_tdr_t3` |
| `T5_X02` | Osmotisches Potenzial vs. Matrixpotenzial | `soilless_lysimeter_t3` |
| `T5_X03` | Transpirationsgetriebene Massenbilanz-Fertigation | `nutrients_salts_t3` |
| `T5_X04` | Phosphor-Nachhaltigkeit und Vermeidung von Leachate-Überschüssen | `meters_photometer_t3` |
| `T5_X05` | Ammonium-Nitrat-Steuerung zur Rhizosphären-pH-Regelung | `nutrients_salts_t3` |
| `T5_X06` | Natrium- und Chlorid-Toleranz sowie Silizium-Ergänzung in Soilless | `nutrients_silicon_t3` |
| `T5_X07` | Substrat-x-Genotyp-Interaktion und Kreislauf-Bewertung | `soilless_slabs_t3` |

### T6: Durchfluss-Substrate und Tank-Systeme (Blähton, Ebbe-Flut) (17 Einheiten · `S01_growshop`)

#### T6_S1 – Stufe 1: Einsteiger (Voraussetzung: Keine · Abschluss-XP: +200)

| Einheit-ID | Titel | Freigeschaltete Shop-Kategorien |
| :--- | :--- | :--- |
| `T6_E01` | Funktionsprinzip von Durchfluss-Substraten und Tank-Systemen | `hydro_recirc_t1` |
| `T6_E02` | Blähton reinigen und pH-stabilisieren | `hydro_recirc_prep_t1` |
| `T6_E03` | Zeitschaltuhr-Zyklen und Basis-Tankmanagement | `hydro_recirc_tank_t1` |
| `T6_E04` | Ausfallsicherheit und Überlaufschutz im Wohnraum | `hydro_safety_t1` |

#### T6_S2 – Stufe 2: Standard (Voraussetzung: T6_S1 · Abschluss-XP: +400)

| Einheit-ID | Titel | Freigeschaltete Shop-Kategorien |
| :--- | :--- | :--- |
| `T6_S01` | Geschlossene Poren in Blähton: Bewässerungsfrequenz | `hydro_recirc_t2` |
| `T6_S02` | Rezirkulations-Chemie: pH-Drift und EC-Verschiebung im Tank | `hydro_recirc_monitor_t2` |
| `T6_S03` | Gelöster Sauerstoff (DO) und Tanktemperatur im Kreislauf | `hydro_aeration_t2` |
| `T6_S04` | Wasserhärte, Bicarbonat-Akkumulation und Mischwasser | `hydro_recirc_nutrients_t2` |
| `T6_S05` | Substrat-Mischungen (Blähton-Kokos 1:1) als Hybrid-Puffer | `hydro_hybrid_media_t2` |
| `T6_S06` | Biofilm-, Algen- und Wurzelpathogen-Prävention in Leitungen | `hydro_hygiene_t2` |

#### T6_S3 – Stufe 3: Experte (Voraussetzung: T6_S2 · Abschluss-XP: +650)

| Einheit-ID | Titel | Freigeschaltete Shop-Kategorien |
| :--- | :--- | :--- |
| `T6_X01` | Geschlossene Massenbilanz-Nachdosierung (Zero-Discharge) | `hydro_recirc_t3` |
| `T6_X02` | Ballast-Ionen-Akkumulation und Teil-Entleerung | `meters_photometer_t3` |
| `T6_X03` | Flutzyklus-Optimierung nach Wurzelrespiration und LAI | `hydro_valves_t3` |
| `T6_X04` | Epidemiologie und Entkeimung in rezirkulierenden Tanks | `hydro_uvc_t3` |
| `T6_X05` | Ionenselektive Sensorik (ISE) und Temperaturkompensation | `meters_inline_pro_t3` |
| `T6_X06` | Hydraulische Druckverluste, Pumpenkennlinien und Wärmeeintrag | `hydro_mag_pumps_t3` |
| `T6_X07` | Systemvergleich: Geschlossene Rezirkulation vs. Drain-to-Waste | `hydro_recirc_t3` |

### T7: Substratfreie Hydro- und Aero-Technik (DWC, NFT, Aeroponik) (17 Einheiten · `S01_growshop`)

#### T7_S1 – Stufe 1: Einsteiger (Voraussetzung: Keine · Abschluss-XP: +220)

| Einheit-ID | Titel | Freigeschaltete Shop-Kategorien |
| :--- | :--- | :--- |
| `T7_E01` | DWC, NFT und Aeroponik im Vergleich | `hydro_dwc_t1` |
| `T7_E02` | Inbetriebnahme eines DWC-Systems | `hydro_dwc_air_t1` |
| `T7_E03` | Nährlösung ohne Substratpuffer: Tägliche Kontrollen | `hydro_nutrients_t1` |
| `T7_E04` | Wurzelgesundheit erkennen und Notfallmaßnahmen | `hydro_dwc_safety_t1` |

#### T7_S2 – Stufe 2: Standard (Voraussetzung: T7_S1 · Abschluss-XP: +450)

| Einheit-ID | Titel | Freigeschaltete Shop-Kategorien |
| :--- | :--- | :--- |
| `T7_S01` | Sauerstoff-Löslichkeit, Wurzelrespiration und Hypoxie | `hydro_aeration_t2` |
| `T7_S02` | RDWC (Rezirkulierende DWC) und thermische Tank-Stabilität | `hydro_rdwc_t2` |
| `T7_S03` | NFT-Technik: Gefälle und Sauerstoffabfall | `hydro_nft_t2` |
| `T7_S04` | Einstieg in die Aeroponik (Niederdruck-LPA) | `hydro_lpa_t2` |
| `T7_S05` | Pythium-Wurzelfäule in Hydroponik: Prävention | `hydro_biocontrol_t2` |
| `T7_S06` | Chelatisierte Mikronährstoffe und pH-Fenster in Wasserkultur | `hydro_nutrients_t2` |

#### T7_S3 – Stufe 3: Experte (Voraussetzung: T7_S2 · Abschluss-XP: +700)

| Einheit-ID | Titel | Freigeschaltete Shop-Kategorien |
| :--- | :--- | :--- |
| `T7_X01` | Hochdruck-Aeroponik (HPA): Tröpfchengröße und Fluidphysik | `hydro_hpa_t3` |
| `T7_X02` | Wurzel-Spross-Allokation und Impulssteuerung in Aero | `hydro_hpa_t3` |
| `T7_X03` | Sauerstoff-Übersättigung (Oxy-Fertigation) | `hydro_oxy_t3` |
| `T7_X04` | Aktives Wurzel-Thermomanagement und Chiller | `hydro_chiller_t3` |
| `T7_X05` | Hochverfügbarkeits-Engineering und USV-Redundanz | `hydro_redundancy_t3` |
| `T7_X06` | Sterile vs. biologische Hydro-Protokolle und ORP | `meters_orp_t3` |
| `T7_X07` | Aquaponik-Schnittstelle, NaCl-Modulation und Kalium | `hydro_k_supplement_t3` |

### T8: Genetik, Samen und Stecklinge (17 Einheiten · `S02_seedshop`) *(MVP-Kern)*

#### T8_S1 – Stufe 1: Einsteiger (Voraussetzung: Keine · Abschluss-XP: +200)

| Einheit-ID | Titel | Freigeschaltete Shop-Kategorien |
| :--- | :--- | :--- |
| `T8_E01` | Rechtsstand Saatgut und Stecklinge in Deutschland | `seedshop_tier1_legal`, `seedshop_tier1_clones` |
| `T8_E02` | Geschlechtsausprägung: Weiblich, männlich, regulär und feminisiert | `seedshop_tier1_reg_fem` |
| `T8_E03` | Photoperiodische vs. Autoflowering-Genetik | `seedshop_tier1_auto_photo`, `seedshop_tier1_clones` |
| `T8_E04` | Saatgut-Lagerung, Keimphysiologie und frühe Sämlings-Sicherheit | `seedshop_tier1_germination` |

#### T8_S2 – Stufe 2: Standard (Voraussetzung: T8_S1 · Abschluss-XP: +400)

| Einheit-ID | Titel | Freigeschaltete Shop-Kategorien |
| :--- | :--- | :--- |
| `T8_S01` | Chemotypen (I-V) statt Indica/Sativa-Mythen | `seedshop_tier2_chemotypes`, `seedshop_tier2_clones` |
| `T8_S02` | Genetik der Blüteinduktion: Kritische Tageslänge und Autoflower1 | `seedshop_tier2_photoperiod` |
| `T8_S03` | Stecklings-Physiologie und vegetative Bewurzelung | `seedshop_tier2_clones` |
| `T8_S04` | Phänotyp-Streuung, Heterosis (F1) und GxE | `seedshop_tier2_f1` |
| `T8_S05` | Intersexualität (Zwitter): Genetik, Stress und Ertragsfolgen | `seedshop_tier2_stability` |
| `T8_S06` | Agronomische Trait-Selektion: Blütezeit, Stretch und Schimmelresistenz | `seedshop_tier2_outdoor_traits`, `seedshop_tier2_clones` |

#### T8_S3 – Stufe 3: Experte (Voraussetzung: T8_S2 · Abschluss-XP: +650)

| Einheit-ID | Titel | Freigeschaltete Shop-Kategorien |
| :--- | :--- | :--- |
| `T8_X01` | Populationsgenetik, Inzuchtlinien (IBL) und Backcross | `seedshop_tier3_ibl` |
| `T8_X02` | Polyploidie: Diploide (2n), Triploide (3n) und Tetraploide (4n) | `seedshop_tier3_triploid`, `seedshop_tier3_hlvd_cuts` |
| `T8_X03` | Chemische Geschlechtsumkehr (STS) und Feminisierungs-Physiologie | `seedshop_tier3_breeding` |
| `T8_X04` | Somatische Mutationen, Mosaizismus und Clonal Decay | `seedshop_tier3_mothercare`, `seedshop_tier3_hlvd_cuts` |
| `T8_X05` | Molekulare Marker-Diagnostik (SCAR, SNP/PACE) | `seedshop_tier3_marker`, `seedshop_tier3_hlvd_cuts` |
| `T8_X06` | Genetische Krankheitsresistenzen und Pathogen-Freiheit (HLVd) | `seedshop_tier3_hlvd_cuts` |
| `T8_X07` | Biochemische Genetik: Trichom-Entwicklung und Biosynthesewege | `seedshop_tier3_elite_resin`, `seedshop_tier3_hlvd_cuts` |

### T9: Ernte, Trocknung und Lagerung / Curing (18 Einheiten · `S01_growshop`) *(MVP-Kern)*

#### T9_S1 – Stufe 1: Einsteiger (Voraussetzung: Keine · Abschluss-XP: +220)

| Einheit-ID | Titel | Freigeschaltete Shop-Kategorien |
| :--- | :--- | :--- |
| `T9_E01` | KCanG-Pflichten bei Ernte, Trockengewicht und Entsorgung | `post_harvest_scales_t1` |
| `T9_E02` | Erntezeitpunkt bestimmen: Blütenreife und Trichom-Inspektion | `post_harvest_loupes_t1` |
| `T9_E03` | Sauberes Ernten, Grob-Trimmen und Masseverlust-Kalkulation | `post_harvest_basic_t1` |
| `T9_E04` | Sicheres Trocknen im Dunkeln (Klima und Luftbewegung) | `post_harvest_drying_t1` |
| `T9_E05` | Einstieg in das Curing und sichere Lagerung im Glas | `post_harvest_jars_t1` |

#### T9_S2 – Stufe 2: Standard (Voraussetzung: T9_S1 · Abschluss-XP: +420)

| Einheit-ID | Titel | Freigeschaltete Shop-Kategorien |
| :--- | :--- | :--- |
| `T9_S01` | Quantitative Reifekinetik: Masse- vs. Cannabinoid-Verlauf | `post_harvest_microscope_t2` |
| `T9_S02` | Nass- vs. Trockentrimmen: Cannabinoid- und Terpen-Trade-offs | `post_harvest_trim_t2` |
| `T9_S03` | Trocknungsphysik: Konstante vs. fallende Trocknungsrate | `post_harvest_drytent_t2` |
| `T9_S04` | Biochemie des Curings: Chlorophyll-, Stärke- und Zuckerabbau | `post_harvest_violet_t2` |
| `T9_S05` | Zwei-Wege-Feuchtigkeitsregulierung und Gleichgewichtsfeuchte | `post_harvest_humidity_packs_t2` |
| `T9_S06` | Lagerfaktoren: Licht, Temperatur und Zerkleinerungsgrad | `post_harvest_storage_t2` |

#### T9_S3 – Stufe 3: Experte (Voraussetzung: T9_S2 · Abschluss-XP: +680)

| Einheit-ID | Titel | Freigeschaltete Shop-Kategorien |
| :--- | :--- | :--- |
| `T9_X01` | Wasseraktivität (aw) vs. Feuchtegehalt und Sorptionsisothermen | `post_harvest_aw_meter_t3` |
| `T9_X02` | Mikrobiologische Kontamination, TYM-Schwellen und Hygiene | `post_harvest_sterile_t3` |
| `T9_X03` | Terpen-Verflüchtigungskinetik: Monoterpene vs. Sesquiterpene | `post_harvest_dewpoint_t3` |
| `T9_X04` | Reaktionskinetik 1. Ordnung: Decarboxylierung und Oxidation | `post_harvest_lab_monitor_t3` |
| `T9_X05` | Fortschrittliche Trocknungstechnologien im Vergleich | `post_harvest_racks_t3` |
| `T9_X06` | Langzeit-Konservierung: Schutzgas (MAP / N2) und Tieftemperatur | `post_harvest_map_storage_t3` |
| `T9_X07` | Zerstörungsfreie Endpunkt-Kontrolle und Standardisierung | `post_harvest_precision_scale_t3` |

## 6. Die 8 optionalen Spezial-Seminare (24 Einheiten)

| Seminar-ID | Titel | Empf. Voraussetzung | Einheiten | Abschluss-XP | Freigeschaltete Kategorie |
| :--- | :--- | :---: | :---: | :---: | :--- |
| `SEM_01` | **Smart Grow-Controller und Sensorik** | `T1_S2` | 3 | +350 XP | `sem_01_controller` |
| `SEM_02` | **Aktive Klimatisierung (HVAC)** | `T1_S2` | 3 | +350 XP | `sem_02_hvac` |
| `SEM_03` | **Automatisierte Bewässerung, Fertigation und Wasseraufbereitung** | `T1_S1` | 3 | +350 XP | `sem_03_irrigation_ro` |
| `SEM_04` | **Automatisierte Erntetechnik und Trimmer** | `T9_S1` | 3 | +350 XP | `sem_04_trimmer` |
| `SEM_05` | **Automatische Trocknungs- und Curing-Geräte** | `T9_S2` | 3 | +400 XP | `sem_05_dry_cabinet` |
| `SEM_06` | **CO2-Supplementierung und Spektral-Tuning** | `T1_S3` | 3 | +450 XP | `sem_06_co2_spectral` |
| `SEM_07` | **Pflanzentraining und Lichtmessung** | `T1_S2` | 3 | +350 XP | `sem_07_training_par` |
| `SEM_08` | **Integrierter Pflanzenschutz (IPM) und Hygiene** | `T1_S2` | 3 | +350 XP | `sem_08_ipm_hygiene` |
