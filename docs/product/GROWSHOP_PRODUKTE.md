# GrowCrafter Academy – Growshop Produktkatalog (`S01_growshop`)

- **Datenquelle:** `game_assets/runtime/data/growshop_catalog.json` (Schema `1.0.0`)
- **Umfang:** **28 fiktive Hersteller** · **148 Produkte** in 13 Kategorien
- **Verteilung nach Preisklasse:** Tier 1 (Einsteiger): **48** · Tier 2 (Standard): **55** · Tier 3 (Premium): **45**
- **Abgrenzung:** Enthält ausschließlich Equipment, Substrate, Dünger, Sensorik, Post-Harvest und Seminar-Geräte. Saatgut & Stecklinge liegen separat in `S02_seedshop` (`docs/SEEDSHOP_PRODUKTE.md`).

## Fiktive Hersteller im Growshop (28 Marken)

| Brand-ID | Herstellername | Positionierung | Spezialgebiet |
| :--- | :--- | :--- | :--- |
| `gluehwurm` | **GlühWurm Basics** | Budget (Sparklasse) | Beleuchtung & Timer |
| `photonenfuchs` | **PhotonenFuchs** | Mittelklasse | LED-Beleuchtung & Lichtmessung |
| `helioscraft` | **HeliosCraft Lab** | Premium / Spezial | Hocheffizienz-ePAR-Beleuchtung |
| `spektrawerk` | **SpektraWerk** | Premium / Spezial | Dual-Channel- & Spektral-LEDs |
| `zeltfalter` | **ZeltFalter** | Budget (Sparklasse) | Einsteiger-Zelte, Schlösser & Schutz |
| `dunkelkammer` | **DunkelKammer GmbH** | Mittelklasse | Lichtdichte Growzelte & Trockenboxen |
| `klimabunker` | **KlimaBunker Pro** | Premium / Spezial | Isolierte Kabinen & Gewächshäuser |
| `sturmkiste` | **SturmKiste** | Budget (Sparklasse) | Günstige Abluft- & Umluft-Sets |
| `brummfrei` | **BrummFrei Klima AG** | Mittelklasse | Leise EC-Lüftung & Heizung |
| `kohlekopf` | **KohleKopf Filtertechnik** | Mittelklasse | Aktivkohle- & Geruchsfilter |
| `aerovortex` | **AeroVortex Engineering** | Premium / Spezial | Premium-HVAC, HEPA & CO2-Technik |
| `topftruppe` | **TopfTruppe** | Budget (Sparklasse) | Standard-Töpfe, Wannen & Basis-Substrat |
| `wurzelwerkstatt` | **WurzelWerkstatt** | Mittelklasse | Air-Prune-Töpfe, Erden & Training |
| `humusheld` | **HumusHeld Organik** | Premium / Spezial | Living Soil, No-Till-Beete & Kompost |
| `faserfluss` | **FaserFluss Substrate** | Mittelklasse | Kokos, Steinwolle & Drain-Tische |
| `hydrowelle` | **HydroWelle Systems** | Mittelklasse | Blähton, Ebbe-Flut, DWC, RDWC & NFT |
| `nebelkraft` | **NebelKraft Tech** | Premium / Spezial | Niederdruck- & Hochdruck-Aeroponik |
| `giessfix` | **GießFix** | Budget (Sparklasse) | Einfache Basis-Flüssig- & Langzeitdünger |
| `ionenmeister` | **IonenMeister** | Mittelklasse | Phasen-Dünger, CalMag & Chelate |
| `stoechiolab` | **StöchioLab** | Premium / Spezial | Hochreine Einzelsalze & Silizium |
| `mikrobionik` | **MikroBionik** | Premium / Spezial | AMF, PGPR, Nützlinge & Biokontrolle |
| `pimaldaumen` | **PiMalDaumen Tools** | Budget (Sparklasse) | Günstige Mess- & Test-Stifte |
| `messenmachtsinn` | **MessenMachtSinn** | Mittelklasse | Kalibrierbare pH/EC- & Klima-Meter |
| `praezisonde` | **PräziSonde Instruments** | Premium / Spezial | Labor-Sonden, TDR, aw-Meter & Spektrometer |
| `klimahirn` | **KlimaHirn Automation** | Premium / Spezial | Smart-Controller & Dosier-Automaten |
| `scherestein` | **SchereStein Ernte** | Budget (Sparklasse) | Erntescheren, Trockennetze & Trimmer |
| `klimaglas` | **KlimaGlas** | Mittelklasse | Curing-Gläser, Violettglas & Puffer-Packs |
| `curingtresor` | **CuringTresor** | Premium / Spezial | Trockenschränke, MAP & Lager-Safes |

## Startkapital-Check (500 Coins Einstieg)

- **Spar-Setup (Tier 1 Budget, ohne Saatgut):** `317 Coins` (inkl. Schloss, Zelt, 120W-LED, Timer, Abluft/AKF, Töpfe/Erde, Dünger, Klima-Meter, Ernte-Startpack) → **183 Coins Puffer** für Saatgut & Strom.
- **Komfort-Setup (Tier 1 Best-in-Tier, ohne Saatgut):** `594 Coins` → belohnt ein paar Schichten in `S09_job_lager` mit leiserem Betrieb, stufenloser LED-Dimmung und besserer Haltbarkeit.

## Vollständige Produktübersicht nach Kategorien

### 1. Sicherheit & KCanG-Zugriffsschutz (6 Produkte)

| ID | Tier / Slot | Hersteller | Produkt | Preis | Verbrauch / Haltbarkeit | Unlock (`any_of`) | Trade-off & Simulations-Nutzen |
| :--- | :--- | :--- | :--- | :---: | :---: | :--- | :--- |
| `sec_t1_01` | T1 (Budget) | ZeltFalter | **KlippSchloss 30** | 9 € | Gerät (6 Grows) | `T1_E01` | Günstigstes Zahlenschloss für Zelt-Reißverschlüsse; Lagerbox separat nötig. |
| `sec_t1_02` | T1 (Mitte) | DunkelKammer GmbH | **SafeZip Doppel-Set** | 22 € | Gerät (12 Grows) | `T1_E01` | Sichert Growzelt und eine abschließbare 50-g-Erntebox in einem Paket. |
| `sec_t1_03` | T1 (Top) | KlimaBunker Pro | **BioRiegel Stahl-Set** | 36 € | Gerät (25 Grows) | `T1_E01` | Extrem robustes Zahlenschloss + geruchsdichte Metall-Lagerkassette. |
| `sec_t1_out_01` | T1 (Budget) | ZeltFalter | **Balkon-Sichtschutz & Gitter-Riegel** | 35 € | Gerät (4 Grows) | `T2_E01` | Erfüllt § 10 KCanG auf dem Balkon; kein Regenschutz im Herbst. |
| `sec_t1_out_02` | T1 (Mitte) | DunkelKammer GmbH | **Balkon-Kleingewächshaus Lock** | 68 € | Gerät (6 Grows) | `T2_E01` | Abschließbare Folien-Haube mit Reißverschluss-Schloss und Regenschutz. |
| `sec_t1_out_03` | T1 (Top) | WurzelWerkstatt | **SafeBalcony Alurahmen-Gitter** | 94 € | Gerät (15 Grows) | `T2_E01` | Abschließbares Aluminium-Sicherheitsgitter ohne Hitzestau im Sommer. |

### 2. Growzelte & Outdoor-Strukturen (14 Produkte)

| ID | Tier / Slot | Hersteller | Produkt | Preis | Verbrauch / Haltbarkeit | Unlock (`any_of`) | Trade-off & Simulations-Nutzen |
| :--- | :--- | :--- | :--- | :---: | :---: | :--- | :--- |
| `tent_t1_01` | T1 (Budget) | ZeltFalter | **StartBox 80 (80x80x160 cm)** | 69 € | Gerät (3 Grows) | `T1_E02` | Sehr günstig, aber dünne 210D-Folie mit leichtem Störlichtrisiko nach 3 Grows. |
| `tent_t1_02` | T1 (Mitte) | DunkelKammer GmbH | **EcoGrow 80 (80x80x180 cm)** | 95 € | Gerät (8 Grows) | `T1_E02` | Lichtdichtes 600D-Mylar und 20 cm mehr Höhe für den Blüte-Stretch. |
| `tent_t1_03` | T1 (Top) | WurzelWerkstatt | **HomeTent 90 (90x90x180 cm)** | 119 € | Gerät (10 Grows) | `T1_E02` | Bequem Platz für 3 große Töpfe und verstärkte Ecken für stabilen Unterdruck. |
| `tent_t2_01` | T2 (Budget) | DunkelKammer GmbH | **ProLine 100 (100x100x200 cm)** | 159 € | Gerät (12 Grows) | `T1_S06` | 1680D-Gewebe, doppelte Lichtfallen, 22-mm-Gestänge für schwere LEDs/AKF. |
| `tent_t2_02` | T2 (Mitte) | KlimaBunker Pro | **AeroShell 100 (inkl. Anti-Unterdruck-Stangen)** | 189 € | Gerät (16 Grows) | `T1_S06` | Seitenwände ziehen sich bei starker Abluft nicht zusammen; stabileres Klima. |
| `tent_t2_03` | T2 (Top) | WurzelWerkstatt | **DualBay 120x60 Panorama** | 215 € | Gerät (16 Grows) | `T1_S06` | Perfekt für 3 Pflanzen in Reihe (wie in S04_schlafzimmer_growzelt) mit direktem Zugriff. |
| `tent_t3_01` | T3 (Budget) | KlimaBunker Pro | **IsoVault 120 (Akustik- & Thermowand)** | 329 € | Gerät (25 Grows) | `T1_X03`, `T1_X07` | Spart spürbar Heiz-/Kühlenergie und dämpft Lüftergeräusche im Schlafzimmer. |
| `tent_t3_02` | T3 (Mitte) | AeroVortex Engineering | **LabChamber S3 (Cleanroom-Dichtlippen)** | 419 € | Gerät (30 Grows) | `T1_X03`, `T1_X07` | Gasdicht für effiziente CO2-Begasung (SEM_06) und minimalen Sporeneintrag. |
| `tent_t3_03` | T3 (Top) | KlimaBunker Pro | **StealthSchrank Eiche (Möbel-Growkabine)** | 589 € | Gerät (40 Grows) | `T1_X07` | Vollisolierte Design-Kabine mit integriertem Schloss — flüsterleise und wohnzimmertauglich. |
| `out_sh_t2_01` | T2 (Budget) | ZeltFalter | **RegenSchirm UV-Dach (Balkon-Haube)** | 59 € | Gerät (4 Grows) | `T2_S04` | Hält herbstlichen Regen von den Blüten fern; seitlich offen gegen Hitzestau. |
| `out_sh_t2_02` | T2 (Mitte) | DunkelKammer GmbH | **PolyCarb Mini-Gewächshaus Lock** | 115 € | Gerät (10 Grows) | `T2_S04` | Schlagfeste Doppelstegplatten + abschließbare Tür für Balkon/Terrasse. |
| `out_sh_t2_03` | T2 (Top) | WurzelWerkstatt | **Schattier- & Hagelschutz-Set (35 %)** | 44 € | Gerät (8 Grows) | `T2_S05` | Verhindert Hitzestress (>35 °C) an Südbalkon-Hitzetagen und schützt vor Hagel. |
| `out_sh_t3_01` | T3 (Mitte) | KlimaBunker Pro | **Alu-Glas-Balkonhaus mit Firstlüftung** | 349 € | Gerät (25 Grows) | `T2_X04` | Automatischer Fensteröffner verhindert Überhitzung bei vollem Regenschutz. |
| `out_sh_t3_02` | T3 (Top) | AeroVortex Engineering | **PollenSchutz-Vlies & Filter-Lüftermodul** | 149 € | Gerät (8 Grows) | `T2_X05` | Blockiert windbürtigen Nutzhanf- und Zwitterpollen im Freiland zuverlässig. |

### 3. Beleuchtung, Timer & Aufhängung (11 Produkte)

| ID | Tier / Slot | Hersteller | Produkt | Preis | Verbrauch / Haltbarkeit | Unlock (`any_of`) | Trade-off & Simulations-Nutzen |
| :--- | :--- | :--- | :--- | :---: | :---: | :--- | :--- |
| `led_t1_01` | T1 (Budget) | GlühWurm Basics | **FunzelBoard 120W (fix)** | 69 € | Gerät (6 Grows) | `T1_E03` | Unschlagbar günstig, aber kein Dimmer (Steuerung nur über Aufhängehöhe) und zentraler Hotspot. |
| `led_t1_02` | T1 (Mitte) | PhotonenFuchs | **FuchsStart 150W (3-Stufen)** | 99 € | Gerät (10 Grows) | `T1_E03` | 3 Leistungsstufen für Sämling, Vegetation und Blüte; solide Effizienz. |
| `led_t1_03` | T1 (Top) | PhotonenFuchs | **MiniSun 150W Stufenlos** | 129 € | Gerät (12 Grows) | `T1_E03` | Stufenloser Dimmer spart Strom in der Anzucht und schont junge Blätter. |
| `led_acc_t1_01` | T1 (Budget) | GlühWurm Basics | **KlickUhr Mechanisch + Seilzug-Paar** | 14 € | Gerät (6 Grows) | `T1_E03` | Standard-Zeitschaltuhr im 15-Min.-Raster; verstellt sich bei Stromausfall. |
| `led_acc_t1_02` | T1 (Top) | MessenMachtSinn | **DigiTakt Zeitschaltuhr + Ratschen-Pro** | 26 € | Gerät (15 Grows) | `T1_E03` | Minutengenau mit Gangreserve-Akku — schützt sicher vor Störlicht-Aussetzern. |
| `led_t2_01` | T2 (Budget) | GlühWurm Basics | **QuadPanel 240W Dim** | 189 € | Gerät (10 Grows) | `T1_S04` | Günstigster Einstieg in echte Blüte-PPFD (>750 µmol/m²/s), etwas höhere Abwärme. |
| `led_t2_02` | T2 (Mitte) | PhotonenFuchs | **RasterBar 260W (4-Bar)** | 259 € | Gerät (16 Grows) | `T1_S04` | 4-Balken-Verteilung eliminiert Randabfälle und spart ~20 % Strom vs. Tier 1. |
| `led_t2_03` | T2 (Top) | SpektraWerk | **EvoGrid 300W (0-10V Ready)** | 319 € | Gerät (20 Grows) | `T1_S04` | Hohe Flächen-Gleichmäßigkeit und direkt steuerbar durch Smart-Controller (SEM_01). |
| `led_t3_01` | T3 (Budget) | PhotonenFuchs | **ApexBar 320W (10 % Blau-Optimum)** | 419 € | Gerät (22 Grows) | `T1_X04` | Vermeidet Blau-Ertragsverluste (−0,77 % je +1 % Blau) bei hoher Effizienz. |
| `led_t3_02` | T3 (Mitte) | HeliosCraft Lab | **ePAR-Matrix 360W (inkl. 6 % Far-Red)** | 549 € | Gerät (28 Grows) | `T1_X04` | Herausragende Effizienz und Emerson-ePAR-Spektrum mit minimaler Abwärme. |
| `led_t3_03` | T3 (Top) | SpektraWerk | **PhotonLab 420W Dual-Channel** | 689 € | Gerät (35 Grows) | `T1_X04` | Getrennt steuerbarer Vegetations- und Blütekanal; Spitzenwert für High-PPFD & CO2. |

### 4. Abluft, Aktivkohlefilter (AKF) & Umluft (12 Produkte)

| ID | Tier / Slot | Hersteller | Produkt | Preis | Verbrauch / Haltbarkeit | Unlock (`any_of`) | Trade-off & Simulations-Nutzen |
| :--- | :--- | :--- | :--- | :---: | :---: | :--- | :--- |
| `vent_t1_01` | T1 (Budget) | SturmKiste | **Röhre 180 Basis-Set (AC + AKF + Clip-Fan)** | 79 € | Gerät (4 Grows) | `T1_E02` | Günstiges Komplett-Set; hörbar laut (44 dB) und AKF nach 1 Grow erschöpft. |
| `vent_t1_02` | T1 (Mitte) | KohleKopf Filtertechnik | **CleanAir 220 Komplett (2-Stufen + AKF)** | 105 € | Gerät (8 Grows) | `T1_E02` | 2-Stufen-Schalter, doppelte AKF-Standzeit und inkl. Ersatz-Vorfiltervlies. |
| `vent_t1_03` | T1 (Top) | BrummFrei Klima AG | **QuietStart 250 (gedämmt + Clip-Fan)** | 135 € | Gerät (10 Grows) | `T1_E02` | Schallgedämmter Schlauch macht das Schlafzimmer (S04) spürbar ruhiger. |
| `vent_t2_01` | T2 (Budget) | SturmKiste | **EC-Boost 350 (Thermo-Fühler + 2x Oszillations-Fan)** | 169 € | Gerät (12 Grows) | `T1_S03` | Regelt Drehzahl automatisch nach Temperatur und spart Strom gegenüber AC-Lüftern. |
| `vent_t2_02` | T2 (Mitte) | BrummFrei Klima AG | **WhisperEC 420 + 2x Schwenk-Umluft** | 229 € | Gerät (18 Grows) | `T1_S03` | Sehr leiser EC-Motor mit Temperatur- und rH-Zielwert-Regelung. |
| `vent_t2_03` | T2 (Top) | AeroVortex Engineering | **VPD-Inline 480 (EC + Klima-Sonde)** | 279 € | Gerät (22 Grows) | `T1_S03` | Hält Ziel-VPD selbstständig stabil und reduziert Schimmelrisiko in der Spätblüte. |
| `akf_t2_01` | T2 (Budget) | KohleKopf Filtertechnik | **EcoCarbon 400 + Vorfilter-3er-Pack** | 54 € | Verbrauch (2 Grows) | `T1_S07` | Günstiger Ersatz-AKF mit Vorfiltern und gelben/blauen Klebetafeln im Hygiene-Set. |
| `akf_t2_02` | T2 (Mitte) | KohleKopf Filtertechnik | **ProPellet CTC75 (500 m³/h) + Hygiene-Set** | 89 € | Verbrauch (3 Grows) | `T1_S07` | Hochaktive Kohle-Pellets gegen Kapillarkondensation bei hoher Blüte-Luftfeuchte. |
| `akf_t2_03` | T2 (Top) | AeroVortex Engineering | **Nachfüll-AKF HydroShield 600** | 129 € | Verbrauch (5 Grows) | `T1_S07` | Nachfüllbares Aluminiumgehäuse mit hydrophobem Vorfilter für 5 Grows Standzeit. |
| `vent_t3_01` | T3 (Budget) | BrummFrei Klima AG | **SilentMax EC 680 (Schallgedämmt)** | 349 € | Gerät (28 Grows) | `T1_X03` | Flüsterleise 19 dB bei riesiger Leistungsreserve für warme Sommertage. |
| `vent_t3_02` | T3 (Mitte) | AeroVortex Engineering | **LaminarFlow Pro Set (EC-Turbine + 2x EC-Balken)** | 439 € | Gerät (30 Grows) | `T1_X03` | Optimale 0,3-0,5 m/s Grenzschicht-Umluft im gesamten Bestand ohne Windbrand. |
| `vent_t3_03` | T3 (Top) | KohleKopf Filtertechnik | **CTC80 Industrie-Set + AeroVortex EC** | 499 € | Gerät (35 Grows) | `T1_X03` | Maximale Geruchs- und Klimasicherheit — auch bei 3 großen Pflanzen in Spätblüte. |

### 5. Töpfe, Erde & Outdoor-Basis (11 Produkte)

| ID | Tier / Slot | Hersteller | Produkt | Preis | Verbrauch / Haltbarkeit | Unlock (`any_of`) | Trade-off & Simulations-Nutzen |
| :--- | :--- | :--- | :--- | :---: | :---: | :--- | :--- |
| `soil_t1_01` | T1 (Budget) | TopfTruppe | **3x 11-L-Plastiktopf + Universal-Erde 40 L** | 24 € | Verbrauch (1 Grows) | `T1_E04` | Günstiger Start; Erde verdichtet schneller — vorsichtig gießen! |
| `soil_t1_02` | T1 (Mitte) | WurzelWerkstatt | **3x 14-L-Vierkant + LightMix 50 L + Mini-Gewächshaus** | 34 € | Verbrauch (1 Grows) | `T1_E04` | Strukturstabile Anzucht- und Pflanzerde inkl. Untersetzer und Keimhaube. |
| `soil_t1_03` | T1 (Top) | WurzelWerkstatt | **3x 15-L-DrainTopf + AllMix Struktur-Erde 50 L** | 44 € | Verbrauch (1 Grows) | `T1_E04` | Vorgedüngt für die ersten 4 Wochen mit Perlit-Anteil für entspannten Start. |
| `soil_t2_01` | T2 (Budget) | TopfTruppe | **3x 15-L-Stofftopf Basic + Perlit 10 L** | 22 € | Gerät (4 Grows) | `T1_S06` | Verhindert Ringwurzeln und senkt Staunässe-Risiko; trocknet etwas schneller ab. |
| `soil_t2_02` | T2 (Mitte) | WurzelWerkstatt | **3x 15-L-AirPrune Lochtopf + Bims-Strukturmix** | 39 € | Gerät (12 Grows) | `T1_S06` | Hochstabile wiederverwendbare Air-Prune-Töpfe mit optimaler Wurzelbelüftung. |
| `soil_t2_03` | T2 (Top) | HumusHeld Organik | **3x 20-L-Atmungs-Gewebetopf Pro + Untersetzer-Rost** | 54 € | Gerät (10 Grows) | `T1_S06`, `T2_S05` | Erhöhter Gitter-Untersetzer verhindert Staunässe am Topfboden komplett. |
| `out_soil_t1_01` | T1 (Budget) | TopfTruppe | **3x 20-L-Outdoor-Kübel + Balkon-Erde 60 L** | 32 € | Verbrauch (1 Grows) | `T2_E03` | Dunkle Kübel heizen sich im Hochsommer stärker auf; solide Drainage. |
| `out_soil_t1_02` | T1 (Mitte) | WurzelWerkstatt | **3x 25-L-Helltöpfe auf Füßen + Blähton-Drainage + Erde** | 49 € | Verbrauch (1 Grows) | `T2_E03` | Helle Topfwände halten Wurzeln in der Sonne kühl; Füße verhindern Staunässe. |
| `out_soil_t1_03` | T1 (Mitte) | WurzelWerkstatt | **Vorzucht-Töpfe + Vlies-Frostschutzhauben (3er) + Stützstäbe** | 26 € | Gerät (5 Grows) | `T2_E02`, `T2_E04` | Schützt vorgezogene Pflanzen im Mai vor Bodenfrost und sommerlichen Böen. |
| `out_care_t2_01` | T2 (Mitte) | WurzelWerkstatt | **Regenwasser-Tonne 120 L mit Filter + Schneckenkragen + Netz** | 64 € | Gerät (12 Grows) | `T2_S02`, `T2_S06` | Weiches Regenwasser + mechanische 3-Schichten-Barriere gegen Schnecken & Falter. |
| `out_care_t3_01` | T3 (Top) | WurzelWerkstatt | **Profi-Spalier & Doppel-Trellis-Rahmen (Outdoor)** | 89 € | Gerät (20 Grows) | `T2_X06` | Öffnet Luftkorridore bei großen Outdoor-Pflanzen gegen Herbst-Botrytis. |

### 6. Living Soil, No-Till & Hochbeete (12 Produkte)

| ID | Tier / Slot | Hersteller | Produkt | Preis | Verbrauch / Haltbarkeit | Unlock (`any_of`) | Trade-off & Simulations-Nutzen |
| :--- | :--- | :--- | :--- | :---: | :---: | :--- | :--- |
| `ls_t1_01` | T1 (Budget) | WurzelWerkstatt | **BioBett Living-Start 50 L** | 32 € | Verbrauch (1 Grows) | `T3_E01` | Gebrauchsfertige Living-Soil-Mischung für einen einfachen organischen Erst-Grow. |
| `ls_t1_02` | T1 (Mitte) | HumusHeld Organik | **LebendErde Vollkompost 60 L + Wurmhumus** | 44 € | Verbrauch (2 Grows) | `T3_E01`, `T3_E02` | Hohe KAK und aktives Bodenleben; ideal für 20-30-L-Stofftöpfe. |
| `ls_t1_03` | T1 (Mitte) | HumusHeld Organik | **3x 30-L-Stofftopf + Hanf-Mulchmatten + Chlor-Aktivkohlebrause** | 48 € | Gerät (6 Grows) | `T3_E02`, `T3_E03` | Senkt Verdunstung um ~35 % und entfernt Chlor/Chloramin zum Schutz der Mikroben. |
| `ls_t1_out_01` | T1 (Budget) | TopfTruppe | **Balkon-Hochbeet 120 L + Sicherungsgitter + Stroh-Mulch** | 89 € | Gerät (8 Grows) | `T4_E01`, `T4_E02` | Zugriffssicheres Balkon-Hochbeet inkl. Basis-Mulch und Kompoststarter. |
| `ls_t1_out_02` | T1 (Top) | HumusHeld Organik | **Lärche-Hochbeet Lock 180 L + Komposter + Hand-Grabegabel** | 149 € | Gerät (15 Grows) | `T4_E01`, `T4_E03`, `T4_E04` | Witterungsbeständiges Holz-Hochbeet mit schonender Bodenlockerungs-Gabel. |
| `ls_t2_01` | T2 (Budget) | WurzelWerkstatt | **No-Till Stoffbeet 100 L + Lavagranulat** | 69 € | Gerät (10 Grows) | `T3_S06` | Gemeinsames Beet für bis zu 3 Pflanzen; stabilisiert Feuchte und Bodenleben. |
| `ls_t2_02` | T2 (Mitte) | HumusHeld Organik | **No-Till Pro-Beet 150 L + Analog-Tensiometer** | 109 € | Gerät (15 Grows) | `T3_S06` | Inklusive Tensiometer zur exakten Feuchteführung gegen Trauermücken. |
| `ls_t2_03` | T2 (Mitte) | HumusHeld Organik | **Gründüngung (Weißklee/Phacelia) + Bentonit/Lava + Dolomitkalk** | 39 € | Verbrauch (2 Grows) | `T4_S01`, `T4_S02`, `T4_S03` | Optimiert Bodentextur, pH und biologische Stickstoff-Fixierung im Freiland. |
| `ls_t2_04` | T2 (Mitte) | HumusHeld Organik | **Aktiv-Kompost & Pflanzenkohle-Mix 40 L + Starter-Frass** | 46 € | Verbrauch (2 Grows) | `T4_S04`, `T4_S06` | Verhindert Nitrat-Auswaschung bei Starkregen und beschleunigt Frühjahrsstart. |
| `ls_t3_01` | T3 (Mitte) | HumusHeld Organik | **Ko-Kompostierte Pflanzenkohle (Biochar) 20 L + Rein-Mineralmehle** | 79 € | Verbrauch (4 Grows) | `T3_X03`, `T3_X04` | Vorbeladene Biochar ohne Nährstoffraub + Einzelmineralien für SLAN-Rezyklierung. |
| `ls_t3_02` | T3 (Mitte) | MikroBionik | **AeroExtrakt DO-Überwachter Komposttee-Brauer 20 L** | 149 € | Gerät (15 Grows) | `T3_X07` | Hält aerobe Sauerstoff-Sättigung beim Brauen von Bodenextrakten sicher stabil. |
| `ls_t3_03` | T3 (Top) | HumusHeld Organik | **Modulares Premium-No-Till-Hochbeet + Thermokomposter + Sensorik** | 279 € | Gerät (25 Grows) | `T4_X01`, `T4_X06`, `T4_X07` | Geschlossenes Mehrjahres-Ökosystem mit Tiefenlockerer und integrierter Bodensonde. |

### 7. Wasserhaltende Substrate (Kokos & Steinwolle) (8 Produkte)

| ID | Tier / Slot | Hersteller | Produkt | Preis | Verbrauch / Haltbarkeit | Unlock (`any_of`) | Trade-off & Simulations-Nutzen |
| :--- | :--- | :--- | :--- | :---: | :---: | :--- | :--- |
| `sl_t1_01` | T1 (Budget) | FaserFluss Substrate | **Kokos-Ziegel Unbuffered (70 L) + 12x Steinwollewürfel** | 15 € | Verbrauch (1 Grows) | `T5_E01` | Sehr günstig, muss aber vor Nutzung zwingend ausgewaschen und mit CalMag gepuffert werden. |
| `sl_t1_02` | T1 (Mitte) | FaserFluss Substrate | **Buffered-Kokos Sack 50 L (EC < 0,4) + Anzucht-Würfel** | 26 € | Verbrauch (1 Grows) | `T5_E01` | Direkt einsatzbereit, vorgewaschen und Ca/Mg-vorbeladen. |
| `sl_t1_03` | T1 (Mitte) | TopfTruppe | **Drain-Auffangwanne 80x80 + Perlit 20 L + CalMag-Pufferbad** | 38 € | Gerät (8 Grows) | `T5_E02`, `T5_E04` | Ermöglicht sauberes 10-20 %-Runoff-Gießen ohne Staunässe im Zelt. |
| `sl_t2_01` | T2 (Budget) | FaserFluss Substrate | **Kokos-Perlit 70/30 Klassiert (50 L)** | 29 € | Verbrauch (1 Grows) | `T5_S01` | Hohe Luftporosität erlaubt mehrfache tägliche Fertigation ohne Sauerstoffmangel. |
| `sl_t2_02` | T2 (Mitte) | FaserFluss Substrate | **Steinwolle-Block-Set 15x15 (6er) + Tropf-Spieße** | 49 € | Verbrauch (1 Grows) | `T5_S01`, `T5_S05` | Extrem hohes leicht verfügbares Wasser (RAW); darf nie unter 25 % VWC austrocknen. |
| `sl_t2_03` | T2 (Top) | FaserFluss Substrate | **Drain-to-Waste Fluttisch 100x60 + Plattformwaage + Extraktor** | 119 € | Gerät (18 Grows) | `T5_S05`, `T5_S06` | Komfortabler Ablauf-Tisch zur präzisen Dryback- und Runoff-EC/pH-Kontrolle. |
| `sl_t3_01` | T3 (Mitte) | FaserFluss Substrate | **High-Density Steinwolle-Slabs (3er) + Crop-Steering-Tisch** | 189 € | Gerät (15 Grows) | `T5_X07` | Maximale Steuerbarkeit für vegetative und generative P0-P3 Bewässerungssignale. |
| `sl_t3_02` | T3 (Top) | FaserFluss Substrate | **EcoCert Kokos-Slabs (3er, mehrfach nutzbar) + Lysimeter-Plattform** | 289 € | Gerät (15 Grows) | `T5_X02`, `T5_X07` | Nachhaltige Kokos-Slabs mit gravimetrischer Wägezelle für Live-Transpiration. |

### 8. Durchfluss-Substrate & Tank-Systeme (Blähton / Ebbe-Flut) (9 Produkte)

| ID | Tier / Slot | Hersteller | Produkt | Preis | Verbrauch / Haltbarkeit | Unlock (`any_of`) | Trade-off & Simulations-Nutzen |
| :--- | :--- | :--- | :--- | :---: | :---: | :--- | :--- |
| `hr_t1_01` | T1 (Budget) | TopfTruppe | **Flutwanne DIY 60 L + Blähton 45 L + Wasch-Sieb** | 95 € | Gerät (6 Grows) | `T6_E01`, `T6_E02` | Günstigster Ebbe-Flut-Einstieg; ohne Notüberlauf und mit einfacher Tauchpumpe. |
| `hr_t1_02` | T1 (Mitte) | HydroWelle Systems | **EbbeFlut StartSet 60 L + Digital-Minutentimer + Blähton** | 139 € | Gerät (12 Grows) | `T6_E01`, `T6_E03` | Lichtdichter Tank gegen Algen + minutengenaue Flutzyklen. |
| `hr_t1_03` | T1 (Top) | HydroWelle Systems | **Wohnraum-Auslaufschutz-Set (Notüberlauf + Rückschlag + Wanne)** | 49 € | Gerät (20 Grows) | `T6_E04` | Schützt Wohnung und Parkett vor Pumpenausfall und überlaufenden Flutwannen. |
| `hr_t2_01` | T2 (Budget) | HydroWelle Systems | **3er-Durchfluss-Eimer Rezirkulation (90-L-Tank)** | 189 € | Gerät (12 Grows) | `T6_S01`, `T6_S02` | Konstante Tropffrequenz verhindert Blähton-Trockenstress (4x Ertrag vs. seltenes Fluten). |
| `hr_t2_02` | T2 (Mitte) | HydroWelle Systems | **IsoTank 120 L Rezirkulations-System + Scheibenfilter + Reiniger** | 249 € | Gerät (16 Grows) | `T6_S01`, `T6_S02`, `T6_S06` | Großes Tankvolumen puffert pH/EC-Drift; Inline-Filter hält Tropfer frei. |
| `hr_t2_03` | T2 (Top) | FaserFluss Substrate | **Hybrid-Substrat Blähton-Kokos 1:1 (50 L) + Filtervlies** | 42 € | Verbrauch (2 Grows) | `T6_S05` | Kombiniert maximale Blähton-Drainage mit der Speicherleistung von Kokos. |
| `hr_t3_01` | T3 (Budget) | HydroWelle Systems | **MagnetKreisel-Pumpe Extern + Sekundentakt-Ventile** | 169 € | Gerät (20 Grows) | `T6_X03`, `T6_X06` | Externe Pumpe gibt kaum Abwärme ans Wasser ab — schützt DO-Sättigung. |
| `hr_t3_02` | T3 (Mitte) | HydroWelle Systems | **Zero-Discharge Dual-Tank-Anlage + Inline-UV-C Entkeimer** | 489 € | Gerät (25 Grows) | `T6_X01`, `T6_X04` | Massenbilanz-Nachspeisung minimiert Wasserwechsel; UV-C stoppt Pythium/Fusarium im Tank. |
| `hr_t3_03` | T3 (Top) | HydroWelle Systems | **Profi-Hybrid-Tisch (Umschaltbar Rezirkulation / Drain-to-Waste)** | 579 € | Gerät (30 Grows) | `T6_X01`, `T6_X07` | Freie Umschaltung zwischen geschlossener Rezirkulation und Drain-to-Waste bei Ballast-Ionen. |

### 9. Substratfreie Hydro- & Aero-Technik (DWC, NFT, Aeroponik) (8 Produkte)

| ID | Tier / Slot | Hersteller | Produkt | Preis | Verbrauch / Haltbarkeit | Unlock (`any_of`) | Trade-off & Simulations-Nutzen |
| :--- | :--- | :--- | :--- | :---: | :---: | :--- | :--- |
| `ha_t1_01` | T1 (Budget) | TopfTruppe | **3x Einzel-DWC-Eimer Basis (Membranpumpe + Luftsteine)** | 99 € | Gerät (6 Grows) | `T7_E01`, `T7_E02` | Günstiger Einstieg in echte Wasserkultur; jeder Eimer muss einzeln gemessen werden. |
| `ha_t1_02` | T1 (Mitte) | HydroWelle Systems | **3x DWC-Pro Eimer (Silent-Pumpe + Isolierhülle + Reserve-Steine)** | 149 € | Gerät (12 Grows) | `T7_E01`, `T7_E02`, `T7_E04` | Isolierte Eimer halten Lösung kühler (<22 °C) und reduzieren Pythium-Gefahr. |
| `ha_t2_01` | T2 (Budget) | HydroWelle Systems | **NFT-Fließrinnen-Set (3 Pflanzen, 1 % Gefälle)** | 239 € | Gerät (14 Grows) | `T7_S03` | Minimaler Wasserverbrauch und starkes Wurzelwachstum; empfindlich bei Pumpenausfall. |
| `ha_t2_02` | T2 (Mitte) | HydroWelle Systems | **RDWC-3er-System + Externer Kontrolltank + Keramik-Diffusoren** | 279 € | Gerät (18 Grows) | `T7_S01`, `T7_S02` | Zentraler Kontrolltank vereinfacht pH/EC-Pflege und hält hohe DO-Werte. |
| `ha_t2_03` | T2 (Top) | NebelKraft Tech | **LPA Niederdruck-Aeroponik-Anlage (inkl. Feinfilter & Ersatzdüsen)** | 309 € | Gerät (15 Grows) | `T7_S04` | Explosives Wurzelwachstum durch feinen Sprühnebel; regelmäßige Düsenkontrolle nötig. |
| `ha_t3_01` | T3 (Budget) | NebelKraft Tech | **OxyInject Mikroblasen-Generator + Optische DO-Sonde** | 289 € | Gerät (20 Grows) | `T7_X03` | Sauerstoff-Übersättigung (Oxy-Fertigation) verhindert Wurzelhypoxie zuverlässig. |
| `ha_t3_02` | T3 (Mitte) | HydroWelle Systems | **Mini-USV Notstrom + Blasentank + Durchfluss-Alarm** | 229 € | Gerät (20 Grows) | `T7_X05` | Rettet HPA- und NFT-Wurzeln bei Strom- oder Pumpenausfall über 6 Stunden. |
| `ha_t3_03` | T3 (Top) | NebelKraft Tech | **HPA Hochdruck-Aeroponik 50 µm (Impuls-Controller + Blasentank)** | 649 € | Gerät (25 Grows) | `T7_X01`, `T7_X02` | Königsklasse der Aeroponik mit idealen 50-µm-Nebeltröpfchen und Sekundentakt-Steuerung. |

### 10. Dünger, Organik & Bodenbiologie (16 Produkte)

| ID | Tier / Slot | Hersteller | Produkt | Preis | Verbrauch / Haltbarkeit | Unlock (`any_of`) | Trade-off & Simulations-Nutzen |
| :--- | :--- | :--- | :--- | :---: | :---: | :--- | :--- |
| `nut_t1_01` | T1 (Budget) | GießFix | **Grün&Blüte Duo (2x 500 ml)** | 16 € | Verbrauch (2 Grows) | `T1_E05` | Günstiger Basis-Dünger; bei zu hoher Dosis schneller Versalzungs-Stress. |
| `nut_t1_02` | T1 (Mitte) | IonenMeister | **StartKomplett A+B (2x 1 L)** | 25 € | Verbrauch (3 Grows) | `T1_E05` | Gutmütige Rezeptur mit breitem Dosierfenster — ideal für die ersten Grows. |
| `nut_t1_03` | T1 (Mitte) | GießFix | **Outdoor-Langzeit-Pellets (2 kg)** | 19 € | Verbrauch (2 Grows) | `T2_E04` | Einmal einarbeiten, 8 Wochen Grundversorgung auf dem Balkon. |
| `nut_t1_ls_01` | T1 (Mitte) | HumusHeld Organik | **TopDress Bio-Mix (Wurmhumus + Urgesteinsmehl 3 kg)** | 22 € | Verbrauch (2 Grows) | `T3_E04` | Muss 1 Woche vor Spitzenbedarf eingearbeitet werden; nährt das Bodenleben. |
| `nut_t1_ls_02` | T1 (Top) | HumusHeld Organik | **Flüssig-Organik Sanft (Veg + Blüte, 2x 1 L)** | 29 € | Verbrauch (3 Grows) | `T3_E04` | Schnellere organische Verfügbarkeit ohne Verbrennungsgefahr. |
| `nut_t1_sl_01` | T1 (Mitte) | IonenMeister | **Kokos & Hydro A+B Basis (2x 1 L) + Pipetten-Set** | 28 € | Verbrauch (3 Grows) | `T5_E03`, `T6_E03`, `T7_E03` | Vollständig wasserlöslicher A+B-Dünger für Kokos, Steinwolle, Blähton und DWC. |
| `nut_t2_01` | T2 (Budget) | GießFix | **Phasen-3-Part + CalMag Basis** | 38 € | Verbrauch (3 Grows) | `T1_S05`, `T5_S02`, `T5_S04` | Trennt Wachstum, Blüte und Mikroelemente; gut gegen Ca/Mg-Mangel in Kokos & LED. |
| `nut_t2_02` | T2 (Mitte) | IonenMeister | **PhasenProfil 3-Part + Einzel-CalMag + Mikro-Fix** | 52 € | Verbrauch (4 Grows) | `T1_S05`, `T5_S02`, `T5_S04`, `T6_S04` | Exakte NPK-Steuerung nach Wachstumsphase; reduziert Salzakkumulation. |
| `nut_t2_03` | T2 (Top) | IonenMeister | **HydroChelat Pro (Fe-DTPA & pH-Stabilisator)** | 58 € | Verbrauch (4 Grows) | `T7_S06`, `T6_S04` | Verhindert Eisen- und Mangan-Ausfällung in reiner Wasserkultur und Rezirkulation. |
| `nut_t2_out_01` | T2 (Mitte) | IonenMeister | **Outdoor-CRF Kontrollierte Freisetzung (2,5 kg)** | 34 € | Verbrauch (3 Grows) | `T2_S03` | Minimiert Nitrat-Auswaschung bei sommerlichem Starkregen im Freiland. |
| `nut_t2_org_01` | T2 (Mitte) | HumusHeld Organik | **Organik-Duo Veg/Blüte + Algenkalk + Pflanzenmehle** | 46 € | Verbrauch (3 Grows) | `T3_S01`, `T3_S02`, `T3_S03` | Abgestimmt auf experimentelle organische Stickstoff-Optima inkl. KAK-Puffer. |
| `nut_t2_bio_01` | T2 (Mitte) | MikroBionik | **MykoPlus AMF (Rhizophagus) + PGPR/Trichoderma-Kit** | 39 € | Verbrauch (3 Grows) | `T3_S04`, `T3_S05`, `T4_S05` | Stärkt Wurzelvolumen, Nährstoffaufnahme und Trockenheits-Pufferung. |
| `nut_t2_bio_02` | T2 (Mitte) | MikroBionik | **HydroGuard Bacillus-Stämme (Pythium-Schutz)** | 36 € | Verbrauch (3 Grows) | `T7_S05` | Biologische Wurzelzone-Absicherung für DWC, RDWC, NFT und Blähton-Tanks. |
| `nut_t3_01` | T3 (Mitte) | StöchioLab | **Massenbilanz Einzelsalz-Koffer (NO3-/NH4+ getrennt)** | 95 € | Verbrauch (6 Grows) | `T1_X01`, `T5_X03`, `T5_X05` | Maximale Nährstoffeffizienz (P bei 30 mg/L), aktive Rhizosphären-pH-Steuerung und minimale Folgekosten. |
| `nut_t3_02` | T3 (Mitte) | StöchioLab | **Mono-Silizium K2SiO3 Hochrein + Kalium-Supplement** | 64 € | Verbrauch (5 Grows) | `T5_X06`, `T7_X07` | Stärkt Zellwände gegen Mehltau und kompensiert K-Defizite in Hydro/Aquaponik. |
| `nut_t3_03` | T3 (Top) | MikroBionik | **Sekundär-Konsortium (AMF-Trockenstress + Endophyten + ISR)** | 89 € | Verbrauch (4 Grows) | `T3_X02`, `T3_X05`, `T4_X02`, `T4_X03`, `T4_X04` | Fördert nachweislich Sekundärmetabolite und biologische Pathogensuppression. |

### 11. Messgeräte, Sensorik & Analytik (11 Produkte)

| ID | Tier / Slot | Hersteller | Produkt | Preis | Verbrauch / Haltbarkeit | Unlock (`any_of`) | Trade-off & Simulations-Nutzen |
| :--- | :--- | :--- | :--- | :---: | :---: | :--- | :--- |
| `met_t1_01` | T1 (Budget) | PiMalDaumen Tools | **KlimaMini Thermo-Hygrometer** | 9 € | Gerät (6 Grows) | `T1_E05` | Günstig, aber ungenau (±6 % rH) und zeigt keine Nacht-Spitzenwerte an. |
| `met_t1_02` | T1 (Mitte) | MessenMachtSinn | **DualCheck Digital (Min/Max + pH-Teststreifen)** | 19 € | Gerät (12 Grows) | `T1_E05`, `T5_E02` | Erkennt feuchte Nacht-Peaks zuverlässig; inkl. pH-Indikatorstreifen. |
| `met_t1_03` | T1 (Top) | MessenMachtSinn | **KlimaFunksensor Duo (2 Zonen + Alarm)** | 34 € | Gerät (15 Grows) | `T1_E05` | Misst Blätterdach und Zeltboden getrennt und warnt bei kritischer Luftfeuchte. |
| `met_t2_01` | T2 (Budget) | PiMalDaumen Tools | **GelbStift pH/EC Kombi (1-Punkt)** | 39 € | Gerät (4 Grows) | `T1_S01`, `T1_S02`, `T5_S03` | Günstiger Digital-Start, aber starke Elektroden-Drift — häufiges Kalibrieren nötig. |
| `met_t2_02` | T2 (Mitte) | MessenMachtSinn | **ProPen pH & EC Set (2-Punkt, ATC, KCl & Puffer)** | 89 € | Gerät (14 Grows) | `T1_S01`, `T1_S02`, `T5_S03` | Temperaturkompensiert, präzise und inkl. KCl-Lagerlösung und pH-Minus/Plus. |
| `met_t2_03` | T2 (Mitte) | PhotonenFuchs | **Lux2PAR Basis-Quantenmeter + Outdoor-Logger** | 129 € | Gerät (18 Grows) | `T1_S04`, `T2_S01` | Schaltet die 9-Punkt-PPFD-Heatmap im Growzelt und DLI-Anzeige frei. |
| `met_t2_04` | T2 (Mitte) | MessenMachtSinn | **Dauer-Tankmonitor (pH/EC/Temp) + Boden-Slurry-Kit** | 119 € | Gerät (15 Grows) | `T6_S02`, `T6_S03`, `T3_S03`, `T4_S02` | Dauerhafte Tank-Überwachung für Hydro/Blähton sowie Slurry-pH für Living Soil. |
| `met_t3_01` | T3 (Budget) | PräziSonde Instruments | **LabBench pH/EC/Temp + Präzisions-Salzwaage** | 189 € | Gerät (25 Grows) | `T1_X02` | Wechselbare Glaselektrode auf Labor-Niveau für exakte Einzelsalz-Rezepturen. |
| `met_t3_02` | T3 (Mitte) | PräziSonde Instruments | **IR-LeafTemp + TDR-Substratsonde (VWC/Poren-EC/Temp)** | 269 € | Gerät (25 Grows) | `T1_X03`, `T1_X05`, `T5_X01`, `T3_X06` | Zeigt echtes Blatt-VPD (ΔT) und Live-Drybacks für präzises Crop Steering. |
| `met_t3_03` | T3 (Top) | PräziSonde Instruments | **Ionen-Photometer + Inline-Sonde (pH/EC/DO/ORP) + Strommesser** | 399 € | Gerät (30 Grows) | `T1_X06`, `T1_X07`, `T5_X04`, `T6_X02`, `T6_X05`, `T7_X06` | Misst einzelne Ionen (NO3-/P/Na+/Cl-), ORP und die komplette Strom-/Wasserbilanz. |
| `met_t3_04` | T3 (Spezial) | PräziSonde Instruments | **Outdoor-Wetterstation + Boden- & Schwermetall-Labor-Kit** | 249 € | Gerät (20 Grows) | `T2_X01`, `T2_X02`, `T2_X07`, `T3_X01`, `T4_X05` | Prognostiziert Outdoor-Erntefenster und schließt Schwermetall-Risiken analytisch aus. |

### 12. Ernte, Trocknung & Lagerung / Curing (9 Produkte)

| ID | Tier / Slot | Hersteller | Produkt | Preis | Verbrauch / Haltbarkeit | Unlock (`any_of`) | Trade-off & Simulations-Nutzen |
| :--- | :--- | :--- | :--- | :---: | :---: | :--- | :--- |
| `ph_t1_01` | T1 (Budget) | SchereStein Ernte | **Ernte-Startpack (Schere + Trockennetz + 30x Lupe)** | 28 € | Gerät (6 Grows) | `T1_E06`, `T9_E02`, `T9_E03`, `T9_E04` | Enthält alles für die erste einfache Ernte und Dunkeltrocknung im Zelt. |
| `ph_t1_02` | T1 (Mitte) | SchereStein Ernte | **SauberSchnitt Comfort (gebogene Schere + Handschuhe + 60x LED-Lupe)** | 39 € | Gerät (10 Grows) | `T9_E02`, `T9_E03` | LED-Juwelierlupe erkennt milchige vs. bernsteinfarbene Trichome deutlich klarer. |
| `ph_t1_03` | T1 (Mitte) | KlimaGlas | **3x Bügelglas + Mini-Hygrometer + Feinwaage (0,1 g)** | 36 € | Gerät (15 Grows) | `T1_E06`, `T9_E01`, `T9_E05` | Ermöglicht exaktes Abwiegen an der 50-g-KCanG-Grenze und kontrolliertes Glas-Curing. |
| `ph_t2_01` | T2 (Mitte) | PräziSonde Instruments | **USB-Standmikroskop 200x + Antihaft-Präzisionsschere & Trimmschale** | 74 € | Gerät (16 Grows) | `T9_S01`, `T9_S02` | Exaktes Erntefenster und maximale Terpen-Retention beim Trockentrimmen. |
| `ph_t2_02` | T2 (Mitte) | DunkelKammer GmbH | **DryBox 60 (Separates Trockenzelt + Mini-EC-Abluft)** | 129 € | Gerät (15 Grows) | `T9_S03` | Entkoppelt Trocknung vom Hauptzelt — nächster Grow kann sofort starten. |
| `ph_t2_03` | T2 (Top) | KlimaGlas | **Violettglas-Set + 2-Wege-Feuchtepuffer (62 %) + Isolierbox-Logger** | 78 € | Gerät (12 Grows) | `T9_S04`, `T9_S05`, `T9_S06` | Hält Gleichgewichtsfeuchte konstant bei 62 % rH und schützt vor Lichtabbau. |
| `ph_t3_01` | T3 (Budget) | PräziSonde Instruments | **AquaActiv aw-Meter (Wasseraktivität 0,55-0,65) + Steril-Arbeitskit** | 289 € | Gerät (25 Grows) | `T9_X01`, `T9_X02` | Präzise Endpunkt-Bestimmung nach ASTM D8197 — eliminiert Lagerschimmel komplett. |
| `ph_t3_02` | T3 (Mitte) | CuringTresor | **Horden-Präzisions-Trockenregal + VPD-/Taupunkt-Logger** | 219 € | Gerät (25 Grows) | `T9_X03`, `T9_X05` | Gleichmäßige Stufentrocknung bei Raumtemperatur erhält empfindliche Monoterpene. |
| `ph_t3_03` | T3 (Top) | CuringTresor | **BioLock Temperier-Safe + MAP-Stickstoff-Versiegler + 0,01-g-Feuchtewaage** | 449 € | Gerät (30 Grows) | `T9_X04`, `T9_X06`, `T9_X07` | Gekühlte, licht- und sauerstofffreie Langzeitlagerung mit maximaler Qualitätsstabilität. |

### 13. Spezial-Seminar-Technik (SEM_01 – SEM_08) (21 Produkte)

| ID | Tier / Slot | Hersteller | Produkt | Preis | Verbrauch / Haltbarkeit | Unlock (`any_of`) | Trade-off & Simulations-Nutzen |
| :--- | :--- | :--- | :--- | :---: | :---: | :--- | :--- |
| `sem01_01` | T2 (Budget) | KlimaHirn Automation | **VPD-Mini Smart-Controller (2-Kanal)** | 119 € | Gerät (20 Grows) | `SEM_01` | Regelt Abluft und Licht-Dimmer automatisch nach Ziel-VPD. |
| `sem01_02` | T3 (Mitte) | KlimaHirn Automation | **ProHub 4-Kanal Klimacomputer (PID)** | 249 € | Gerät (25 Grows) | `SEM_01` | Schwingungsfreie PID-Kopplung von Licht, Abluft, Entfeuchter und Heizung. |
| `sem01_03` | T3 (Top) | KlimaHirn Automation | **AI-Master Hub + Funk-TDR- & IR-Knoten** | 429 € | Gerät (30 Grows) | `SEM_01` | Vollvernetztes Sensor-Ökosystem mit automatischer Drift-Erkennung. |
| `sem02_01` | T2 (Budget) | BrummFrei Klima AG | **ZeltHeizmatte 50W + Ultraschall-Befeuchter (RO-Ready)** | 79 € | Gerät (12 Grows) | `SEM_02` | Verhindert Kältestress im Winter und zu trockene Keimlings-Luft. |
| `sem02_02` | T2 (Mitte) | AeroVortex Engineering | **DryMax Kondensations-Entfeuchter 12 L (Dauerablauf)** | 199 € | Gerät (18 Grows) | `SEM_02` | Fängt den nächtlichen rH-Anstieg bei Licht-Aus sicher ab; erzeugt leichte Abwärme. |
| `sem02_03` | T3 (Top) | AeroVortex Engineering | **Compact-Split Raum-HVAC (Kühlen/Heizen/Entfeuchten)** | 599 € | Gerät (30 Grows) | `SEM_02` | Vollständige Raumklimatisierung für ganzjährig perfekte Zielwerte. |
| `sem03_01` | T2 (Budget) | WurzelWerkstatt | **Docht- & Schwerkraft-Autotank (3er-Set)** | 69 € | Gerät (15 Grows) | `SEM_03` | Stromlose Kapillar-Bewässerung — ideal für Erde & Living Soil im Zeitraffer. |
| `sem03_02` | T2 (Mitte) | HydroWelle Systems | **Druckkomp.-Tropfset + Umkehrosmose-Anlage (RO 190 L/d)** | 189 € | Gerät (18 Grows) | `SEM_03`, `T2_X03` | Entfernt hohe Wasserhärte/Na+/Cl- und bewässert präzise nach Zeitplan. |
| `sem03_03` | T3 (Top) | KlimaHirn Automation | **Peristaltik pH/EC-Dosierstation + Hydro-Chiller (18-20 °C)** | 499 € | Gerät (25 Grows) | `SEM_03`, `T7_X04` | Vollautomatische Nährlösungs-Regelung plus aktive Tankkühlung für DWC/HPA. |
| `sem04_01` | T2 (Budget) | SchereStein Ernte | **Kurbel-Schüsseltrimmer 40 cm** | 129 € | Gerät (15 Grows) | `SEM_04` | Spart massiv Erntezeit, reibt aber spürbar mehr Trichome ab als Handschnitt. |
| `sem04_02` | T3 (Top) | SchereStein Ernte | **SoftTumbler Elektrisch (Nass/Trocken + Trockensieb)** | 389 € | Gerät (25 Grows) | `SEM_04` | Schonende Trommel-Mechanik mit minimalem Trichom-Abrieb und blitzschnellem Durchsatz. |
| `sem05_01` | T3 (Budget) | CuringTresor | **DryCube Compact (Taupunkt-Trockenschrank + Vakuumierer)** | 449 € | Gerät (22 Grows) | `SEM_05` | Trocknet und reift die komplette 50-g-Ernte vollautomatisch ohne Handarbeit. |
| `sem05_02` | T3 (Top) | CuringTresor | **DewPoint Master-Schrank + Kammer-MAP-Versiegler** | 1190 € | Gerät (35 Grows) | `SEM_05` | Spitzenklasse für verkrustungsfreie Trocknung, perfektes 0,60-aw-Curing und Langzeit-Versiegelung. |
| `sem06_01` | T3 (Budget) | SpektraWerk | **Far-Red Zusatzbar 40W (730 nm Emerson-Boost)** | 119 € | Gerät (20 Grows) | `SEM_06` | Aktiviert den Emerson-Effekt und steuert Blattexpansion bei moderatem Strombedarf. |
| `sem06_02` | T3 (Mitte) | SpektraWerk | **UV-A/UV-B Forschungs-Bar 30W (Zeitgesteuert)** | 149 € | Gerät (15 Grows) | `SEM_06` | Experimentelle Zusatzbar — Vorsicht: Überdosierung senkt Ertrag und Fv/Fm (Evidenz-Audit!). |
| `sem06_03` | T3 (Top) | AeroVortex Engineering | **CO2-Druckgas-Set + NDIR-Controller (TRGS-900-Stopp)** | 369 € | Gerät (25 Grows) | `SEM_06` | Schaltet High-PPFD (>1000 µmol/m²/s) wirtschaftlich frei; automatische Sicherheitsabschaltung. |
| `sem07_01` | T2 (Budget) | WurzelWerkstatt | **LST-Clips + Pflanzendraht + SCROG-Netz** | 29 € | Gerät (10 Grows) | `SEM_07` | Bricht apikale Dominanz für ein ebenes Blätterdach und homogenere Blüten. |
| `sem07_02` | T3 (Top) | PräziSonde Instruments | **ePAR-Quantenmeter (400-750 nm) + Hand-Spektrometer** | 329 € | Gerät (25 Grows) | `SEM_07` | Misst exakt inkl. Far-Red ohne Kosinus- oder Spektralfehler. |
| `sem08_01` | T2 (Budget) | MikroBionik | **Nützlings-Abo (Raubmilben, Nematoden) + Kaliumbicarbonat** | 34 € | Verbrauch (1 Grows) | `SEM_08` | Biologische Bekämpfung ohne Rückstände — Klima-Fenster (Persimilis <29 °C) beachten! |
| `sem08_02` | T2 (Mitte) | AeroVortex Engineering | **HEPA-Zuluft-Filterbox (H13)** | 119 € | Gerät (15 Grows) | `SEM_08` | Stoppt Mehltau-Sporen, Pollen und Thripse bereits am Zelteingang. |
| `sem08_03` | T3 (Top) | PräziSonde Instruments | **Kurzzeit-UV-C Hygiene-Modul (3-5 s Mehltau-Protokoll)** | 179 € | Gerät (20 Grows) | `SEM_08` | Rückstandsfreie physikalische Mehltau-Kontrolle auch in sensiblen Blütewochen. |
