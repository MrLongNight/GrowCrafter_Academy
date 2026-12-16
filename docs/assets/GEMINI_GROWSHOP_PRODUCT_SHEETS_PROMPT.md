# Gemini-Prompt: Growshop-Produkt-Assetsheets (Shop-Menü + Growzelt)

Status: BEREIT · Nutzung: Abschnitt „PROMPT“ komplett in einen neuen Gemini-Chat kopieren. Gemini liefert **immer genau 10 Produkte pro Batch** und wartet dann auf „weiter“.
Produktliste: 127 physische Produkte (21 `special_seminars` sind keine Objekte → ausgenommen) = 13 Batches. Batches 1–7 enthalten die `mvp_active`-Produkte zuerst.

## Warum das Zelt-Regelwerk nötig ist
Damit Produkte zusammenpassen (Schlauch hängt am Lüfter, Lampe an Gurten), teilen **alle** Sprites eine feste Kamera, einen festen Maßstab und feste **Anker-/Anschlusspunkte**. Gemini erzeugt nur Einzelsprites; die App positioniert sie über die Anker. Das Regelwerk unten ist der „Vertrag“.

---

## PROMPT (copy & paste)

```text
ROLLE: Du bist Game-Asset-Artist für „GrowCrafter Academy“ (2D-Spiel, saubere Semi-Realistic-Illustration, wie die Szenen S01_growshop/S02_seedshop). Du erzeugst Produkt-Sprites für den Growshop. Alle Marken sind fiktiv; KEINE echten Markenlogos, KEIN Text, KEINE Schrift, KEINE Zahlen/Etiketten-Lesbarkeit, KEINE Cannabis-Blätter-Symbole auf Produkten, keine Rauchutensilien.

ABLAUF: Ich gebe dir eine Produktliste. Du arbeitest in BATCHES VON EXAKT 10 PRODUKTEN. Pro Batch lieferst du pro Produkt die unten definierten Varianten (Sheets) + am Ende ein Manifest-JSON + Checkliste. Danach STOPPST du und wartest auf mein Wort „weiter“. Nie mehr als 10 Produkte pro Antwort. Beginne mit Batch 1, sobald ich die Produktliste gepostet habe.

=== A) VARIANTEN PRO PRODUKT ===
V0 SHOP   : 1 Bild, Produktkarte fürs Kaufmenü. Einzelobjekt, frontal 3/4-Ansicht (leicht von oben, ~20°), mittig, 1:1 (1024×1024), Objekt füllt ~80 % der Fläche, weicher Bodenkontakt-Schatten. Hintergrund: Magenta #FF00FF (Chroma-Key).
V1 ZELT_A : Sprite für den Einsatz im Growzelt (Kamera/Anker siehe B), Zustand „aktiv/eingebaut“.
V2 ZELT_B : Zustand „aus/inaktiv“ oder „leer“ (bei Lampe: aus; Lüfter: stehend; Topf: leer mit Erde; Messgerät: Display dunkel).
V3 ZELT_C : Zustand „Stufe/Variation“ (Lampe: gedimmt 50 %; Lüfter: schnell = Bewegungsunschärfe-Hinweis; Topf: bepflanzt-Platzhalter ohne Pflanze, feuchte Erde; Verbrauchsgut: angebrochen/halbvoll).
V4 ZELT_D : (nur wenn sinnvoll) alternative Größe/Tier-Variation (z. B. „Tier 2“ = hochwertigeres Finish) – gleiche Anker!
ZELT-Varianten gehören zusammen auf EIN Sheet pro Produkt als Raster (Spalten × Zeilen, jede Zelle gleich groß, Objekt in der Zelle am Anker ausgerichtet, nichts schneidet den Zellenrand). Verbrauchsgüter/Utility ohne Zeltplatz (z. B. Dünger-Flaschen): ZELT-Variante = „Regal im Zelt-Boden/Eck stehend“ (floor_corner), 2–3 Varianten.
Gestalte die Varianten als verschiedene Zustände/Ansichten desselben Objekts mit IDENTISCHEM Maßstab, Perspektive und Ankerpunkt – nie neu skaliert pro Zelle.

=== B) GLOBALES ZELT-REGELWERK (gilt für alle Zelt-Varianten) ===
Referenz-Zelt: 80×80×160 cm Innenraum (Maßstab: 1 m ≙ 600 px in der Zelle, d. h. Zeltinnenhöhe 160 cm ≙ 960 px). Größere Zelte (90×90×180) nutzen denselben px/cm-Maßstab.
KAMERA: starr, frontal, Augenhöhe auf ~100 cm Zelthöhe, KEINE Fluchtpunktverzerrung (orthografisch-nah), Blick leicht (≈10°) von oben. Gleiche Kamera für ALLE Produkte.
LICHT: Hauptlicht von oben-vorn (Lampe im Zelt), weiche Schatten nach unten-hinten, Kontaktschatten leicht transparent-dunkel NUR unter dem Objekt. Keine Lichtkegel/Glows im Sprite (die macht die App separat in einem FX-Layer).
HINTERGRUND: Magenta #FF00FF ohne Verlauf, keine Magenta-Töne im Objekt, scharfe Kanten (kein Halo).
Z-ORDER: Boden (Z1) → Töpfe/Kisten/Dünger (Z2) → Lüfter/Filter/Geräte (Z3) → Schläuche/Kabel (Z4) → hängende Teile (Lampe, Z5).

ANKER (jede Zelle bekommt Anker-Pixel; im Manifest als anchor_px {x,y} relativ zur Zelle):
- floor_*   : bottom_center  = Standfläche des Objekts (Töpfe, Boxen, Flaschen, Messgeräte am Boden).
- hang_*    : top_center     = Aufhängepunkt am Zeltgestänge (Lampen, hängende Lüfter, Messgeräte-Haken). Immer zwei sichtbare Ratschen-Gurte (je 20 cm) gerade nach oben, enden an der Zellenoberkante.
- wall_*    : back_center    = Rückwand des Zeltes (Clip-Ventilator, Hygrometer-Haken, Zeitschaltuhr an Gestänge).
- tent_shell: Zelt selbst: Zelthülle als Hintergrund-Layer (l0) + Frontvorhang/Reißverschluss als Vordergrund-Layer (l3) getrennt liefern.

ANSCHLUSSREGELN (hart, sonst Batch ungültig):
1. Jedes Produkt mit Anschluss hat definierte PORTS (im Manifest als ports[{id,type,x,y,dir}]). Port-Typen: duct_in, duct_out (Ø 100 mm = 60 px), power_in, cable_out, tent_port_top, tent_port_side.
2. Lüfter (exhaust_fan): duct_in und duct_out sichtbar an beiden Stirnseiten, Kabel mit Stecker am Ende (power_out) sichtbar, Flansch mit Schlauchschelle (Metallband) deutlich.
3. Aktivkohlefilter (carbon_filter): zylindrisch, hängend (hang_*) mit 2 Gurten; duct_out oben (zum Lüfter), Ansaugseite unten offen/Vlies.
4. Schlauch (Ventilation duct): wird NICHT als frei schwebendes Einzelsprite gezeichnet. Liefere Schlauch-Segmente: gerade (100/200 px), 45°-Bogen, 90°-Bogen – je beide Enden mit Schlauchschelle (Metallband), Ende bündig am Flansch (Überlappung 8 px). Zusätzlich ein „Anschlussset“ pro Konstellation: filter→fan, fan→tent_port_top (Kombinationen als fertiges Teilsprite „connected_chain“ im Zelt-Sheet).
5. Kabel: nur vom Gerät hängend zum Boden/Steckdosenleiste; Stecker sichtbar; niemals frei endend in der Luft (Ende = Stecker oder verschwindet am unteren Zellenrand).
6. Lampen: hängen mit 2 Ratschengurten; Netzkabel läuft nach oben-hinten aus dem Bild; Treiber/Netzteil (falls Teil des Produkts) hängt mit Haken am Rahmen, nicht schwebend.
7. Töpfe/Stofftöpfe: stehen auf Boden; Untersetzer (Saucer) für Stoff-/Plastiktöpfe; Maße: Ø 20–40 cm entsprechend Name (z. B. 11 l ≈ Ø 28 cm).
8. Zeitschaltuhr/Steckdosenleiste: wall_ oder floor_ , mit Kabelverbindung (Stecker links+rechts), ohne lesbare Beschriftung.
9. Alles was „im Zelt steht“ muss Bodenkontakt (Schatten) haben; alles was hängt braucht sichtbare Befestigung.
10. Hängende Teile haben Mindestabstand 30 cm (≈180 px) zur Zeltdecke bei Lampenvariante „aus“ NICHT unterschreiten, Standard-Höhe der Lampe: 30–60 cm über dem Pflanzenzentrum (hier irrelevant, App setzt Position).

=== C) DATEI-/NAMENSKONVENTION ===
Shop-Bild:   <product_id>__shop1x1__m_NEW.jpg                 (1024×1024)
Zelt-Sheet:  <product_id>__tent<cols>x<rows>__m_NEW.jpg      (Zellen 512×512; Raster z. B. 4x1, 2x2)
Zelt-Tent (Hülle): tent_*__shell... gleiche Logik, Zellen 1920×1080 (Hintergrund l0 + Vorhang l3 getrennte Dateien).
Dateien als JPG-Sheets (Magenta-Hintergrund). Nenne jede Datei im Manifest exakt so.

=== D) MANIFEST PRO BATCH (nach den Bildern als JSON-Codeblock) ===
{
 "batch": 1,
 "products": [
  { "id":"tent_t1_01",
    "shop_file":"tent_t1_01__shop1x1__m_NEW.jpg",
    "tent_file":"tent_t1_01__tent4x1__m_NEW.jpg",
    "cell_px":512, "cols":4, "rows":1,
    "variants":["active","off","level2","tier2"],
    "anchor":"bottom_center", "anchor_px":{"x":256,"y":490},
    "z_layer":2, "scale_ref":"600px_per_m",
    "ports":[{"id":"duct_out","type":"duct_out","x":256,"y":40,"dir":"up"}] }
 ]
}

=== E) QUALITÄTS-CHECKLISTE (am Ende jedes Batches abhaken, ehrlich) ===
[ ] genau 10 Produkte  [ ] V0 + Zeltsheet je Produkt  [ ] gleicher Maßstab & Kamera  [ ] Anker/Ports im Manifest
[ ] jeder Schlauch/Kabel an beiden Enden verbunden  [ ] Hänger mit Gurten  [ ] Bodenkontakt-Schatten
[ ] kein Text/Logo/Schrift  [ ] keine echten Marken  [ ] Magenta nur im Hintergrund  [ ] Dateinamen korrekt
Wenn ein Punkt nicht erfüllt ist: neu generieren, nicht abgeben.

START: Ich poste jetzt die Produktliste. Antworte mit „Bereit – sende Produktliste“, dann Batch 1.
```

## Produktliste (an Gemini nach „Bereit“ posten – pro Batch 10 Zeilen reichen)

Spalten: Batch · product_id · Name · Kategorie · Platzierung / Slot · `mvp_active`

| Batch | product_id | Name | Kategorie | Platzierung / Slot | MVP |
|---|---|---|---|---|---|
| 1 | tent_t1_01 | StartBox 80 (80x80x160 cm) | tents_structures | installable / tent | ja |
| 1 | tent_t1_02 | EcoGrow 80 (80x80x180 cm) | tents_structures | installable / tent | ja |
| 1 | tent_t1_03 | HomeTent 90 (90x90x180 cm) | tents_structures | installable / tent | ja |
| 1 | tent_t2_01 | ProLine 100 (100x100x200 cm) | tents_structures | installable / tent | ja |
| 1 | tent_t2_02 | AeroShell 100 (inkl. Anti-Unterdruck-Stangen) | tents_structures | installable / tent | ja |
| 1 | tent_t2_03 | DualBay 120x60 Panorama | tents_structures | installable / tent | ja |
| 1 | tent_t3_01 | IsoVault 120 (Akustik- & Thermowand) | tents_structures | installable / tent | ja |
| 1 | tent_t3_02 | LabChamber S3 (Cleanroom-Dichtlippen) | tents_structures | installable / tent | ja |
| 1 | tent_t3_03 | StealthSchrank Eiche (Möbel-Growkabine) | tents_structures | installable / tent | ja |
| 1 | led_acc_t1_01 | KlickUhr Mechanisch + Seilzug-Paar | lighting | multi_slot_bundle / timer,utility | ja |
| 2 | led_acc_t1_02 | DigiTakt Zeitschaltuhr + Ratschen-Pro | lighting | multi_slot_bundle / timer,utility | ja |
| 2 | led_t1_01 | FunzelBoard 120W (fix) | lighting | installable / lamp | ja |
| 2 | led_t1_02 | FuchsStart 150W (3-Stufen) | lighting | installable / lamp | ja |
| 2 | led_t1_03 | MiniSun 150W Stufenlos | lighting | installable / lamp | ja |
| 2 | led_t2_01 | QuadPanel 240W Dim | lighting | installable / lamp | ja |
| 2 | led_t2_02 | RasterBar 260W (4-Bar) | lighting | installable / lamp | ja |
| 2 | led_t2_03 | EvoGrid 300W (0-10V Ready) | lighting | installable / lamp | ja |
| 2 | led_t3_01 | ApexBar 320W (10 % Blau-Optimum) | lighting | installable / lamp | ja |
| 2 | led_t3_02 | ePAR-Matrix 360W (inkl. 6 % Far-Red) | lighting | installable / lamp | ja |
| 2 | led_t3_03 | PhotonLab 420W Dual-Channel | lighting | installable / lamp | ja |
| 3 | akf_t2_01 | EcoCarbon 400 + Vorfilter-3er-Pack | ventilation_akf | consumable / carbon_filter | ja |
| 3 | akf_t2_02 | ProPellet CTC75 (500 m³/h) + Hygiene-Set | ventilation_akf | consumable / carbon_filter | ja |
| 3 | akf_t2_03 | Nachfüll-AKF HydroShield 600 | ventilation_akf | consumable / carbon_filter | ja |
| 3 | vent_t1_01 | Röhre 180 Basis-Set (AC + AKF + Clip-Fan) | ventilation_akf | multi_slot_bundle / exhaust,carbon_filter,circulation | ja |
| 3 | vent_t1_02 | CleanAir 220 Komplett (2-Stufen + AKF) | ventilation_akf | multi_slot_bundle / exhaust,carbon_filter,circulation | ja |
| 3 | vent_t1_03 | QuietStart 250 (gedämmt + Clip-Fan) | ventilation_akf | multi_slot_bundle / exhaust,carbon_filter,circulation | ja |
| 3 | vent_t2_01 | EC-Boost 350 (Thermo-Fühler + 2x Oszillations-Fan) | ventilation_akf | multi_slot_bundle / exhaust,circulation | ja |
| 3 | vent_t2_02 | WhisperEC 400 + 2x Schwenk-Umluft | ventilation_akf | multi_slot_bundle / exhaust,circulation | ja |
| 3 | vent_t2_03 | VPD-Inline 480 (EC + Klima-Sonde) | ventilation_akf | installable / exhaust | ja |
| 3 | vent_t3_01 | SilentMax EC 680 (Schallgedämmt) | ventilation_akf | installable / exhaust | ja |
| 4 | vent_t3_02 | LaminarFlow Pro Set (EC-Turbine + 2x EC-Balken) | ventilation_akf | multi_slot_bundle / exhaust,circulation | ja |
| 4 | vent_t3_03 | CTC80 Industrie-Set + AeroVortex EC | ventilation_akf | installable / exhaust | ja |
| 4 | soil_t1_01 | 3x 11-L-Plastiktopf + Universal-Erde 40 L | containers_substrates_soil | consumable / pot | ja |
| 4 | soil_t1_02 | 3x 14-L-Vierkant + LightMix 50 L + Mini-Gewächshaus | containers_substrates_soil | consumable / pot | ja |
| 4 | soil_t1_03 | 3x 15-L-DrainTopf + AllMix Struktur-Erde 50 L | containers_substrates_soil | consumable / pot | ja |
| 4 | soil_t2_01 | 3x 15-L-Stofftopf Basic + Perlit 10 L | containers_substrates_soil | multi_slot_bundle / pot,utility | ja |
| 4 | soil_t2_02 | 3x 15-L-AirPrune Lochtopf + Bims-Strukturmix | containers_substrates_soil | multi_slot_bundle / pot,utility | ja |
| 4 | soil_t2_03 | 3x 20-L-Atmungs-Gewebetopf Pro + Untersetzer-Rost | containers_substrates_soil | multi_slot_bundle / pot,utility | ja |
| 4 | met_t1_01 | KlimaMini Thermo-Hygrometer | meters_diagnostics | installable / measurement | ja |
| 4 | met_t1_02 | DualCheck Digital (Min/Max + pH-Teststreifen) | meters_diagnostics | installable / measurement | ja |
| 5 | met_t1_03 | KlimaFunksensor Duo (2 Zonen + Alarm) | meters_diagnostics | installable / measurement | ja |
| 5 | met_t2_01 | GelbStift pH/EC Kombi (1-Punkt) | meters_diagnostics | installable / measurement | ja |
| 5 | met_t2_02 | ProPen pH & EC Set (2-Punkt, ATC, KCl & Puffer) | meters_diagnostics | installable / measurement | ja |
| 5 | met_t2_03 | Lux2PAR Basis-Quantenmeter + Outdoor-Logger | meters_diagnostics | installable / measurement | ja |
| 5 | met_t3_01 | LabBench pH/EC/Temp + Präzisions-Salzwaage | meters_diagnostics | installable / measurement | ja |
| 5 | met_t3_02 | IR-LeafTemp + TDR-Substratsonde (VWC/Poren-EC/Temp) | meters_diagnostics | installable / measurement | ja |
| 5 | met_t3_03 | Ionen-Photometer + Inline-Sonde (pH/EC/DO/ORP) + Strommesser | meters_diagnostics | installable / measurement | ja |
| 5 | sec_t1_01 | KlippSchloss 30 | security_kcang | installable / security | ja |
| 5 | sec_t1_02 | SafeZip Doppel-Set | security_kcang | installable / security | ja |
| 5 | sec_t1_03 | BioRiegel Stahl-Set | security_kcang | installable / security | ja |
| 6 | nut_t1_01 | Grün&Blüte Duo (2x 500 ml) | nutrients_biology | consumable / utility | ja |
| 6 | nut_t1_02 | StartKomplett A+B (2x 1 L) | nutrients_biology | consumable / utility | ja |
| 6 | nut_t2_01 | Phasen-3-Part + CalMag Basis | nutrients_biology | consumable / utility | ja |
| 6 | nut_t2_02 | PhasenProfil 3-Part + Einzel-CalMag + Mikro-Fix | nutrients_biology | consumable / utility | ja |
| 6 | nut_t3_01 | Massenbilanz Einzelsalz-Koffer (NO3-/NH4+ getrennt) | nutrients_biology | consumable / utility | ja |
| 6 | ph_t1_01 | Ernte-Startpack (Schere + Trockennetz + 30x Lupe) | post_harvest | utility_item / utility | ja |
| 6 | ph_t1_02 | SauberSchnitt Comfort (gebogene Schere + Handschuhe + 60x LED-Lupe) | post_harvest | utility_item / utility | ja |
| 6 | ph_t1_03 | 3x Bügelglas + Mini-Hygrometer + Feinwaage (0,1 g) | post_harvest | multi_slot_bundle / measurement,utility | ja |
| 6 | ph_t2_01 | USB-Standmikroskop 200x + Antihaft-Präzisionsschere & Trimmschale | post_harvest | multi_slot_bundle / measurement,utility | ja |
| 6 | ph_t2_02 | DryBox 60 (Separates Trockenzelt + Mini-EC-Abluft) | post_harvest | utility_item / utility | ja |
| 7 | ph_t2_03 | Violettglas-Set + 2-Wege-Feuchtepuffer (62 %) + Isolierbox-Logger | post_harvest | utility_item / utility | ja |
| 7 | ph_t3_01 | AquaActiv aw-Meter (Wasseraktivität 0,55-0,65) + Steril-Arbeitskit | post_harvest | utility_item / utility | ja |
| 7 | ph_t3_02 | Horden-Präzisions-Trockenregal + VPD-/Taupunkt-Logger | post_harvest | utility_item / utility | ja |
| 7 | ph_t3_03 | BioLock Temperier-Safe + MAP-Stickstoff-Versiegler + 0,01-g-Feuchtewaage | post_harvest | utility_item / utility | ja |
| 7 | out_sh_t2_01 | RegenSchirm UV-Dach (Balkon-Haube) | tents_structures | utility_item / utility | nein |
| 7 | out_sh_t2_02 | PolyCarb Mini-Gewächshaus Lock | tents_structures | utility_item / utility | nein |
| 7 | out_sh_t2_03 | Schattier- & Hagelschutz-Set (35 %) | tents_structures | utility_item / utility | nein |
| 7 | out_sh_t3_01 | Alu-Glas-Balkonhaus mit Firstlüftung | tents_structures | utility_item / utility | nein |
| 7 | out_sh_t3_02 | PollenSchutz-Vlies & Filter-Lüftermodul | tents_structures | utility_item / utility | nein |
| 7 | out_care_t2_01 | Regenwasser-Tonne 120 L mit Filter + Schneckenkragen + Netz | containers_substrates_soil | utility_item / utility | nein |
| 8 | out_care_t3_01 | Profi-Spalier & Doppel-Trellis-Rahmen (Outdoor) | containers_substrates_soil | utility_item / utility | nein |
| 8 | out_soil_t1_01 | 3x 20-L-Outdoor-Kübel + Balkon-Erde 60 L | containers_substrates_soil | consumable / pot | nein |
| 8 | out_soil_t1_02 | 3x 25-L-Helltöpfe auf Füßen + Blähton-Drainage + Erde | containers_substrates_soil | consumable / pot | nein |
| 8 | out_soil_t1_03 | Vorzucht-Töpfe + Vlies-Frostschutzhauben (3er) + Stützstäbe | containers_substrates_soil | multi_slot_bundle / pot,utility | nein |
| 8 | met_t2_04 | Dauer-Tankmonitor (pH/EC/Temp) + Boden-Slurry-Kit | meters_diagnostics | installable / measurement | nein |
| 8 | met_t3_04 | Outdoor-Wetterstation + Boden- & Schwermetall-Labor-Kit | meters_diagnostics | installable / measurement | nein |
| 8 | sec_t1_out_01 | Balkon-Sichtschutz & Gitter-Riegel | security_kcang | utility_item / utility | nein |
| 8 | sec_t1_out_02 | Balkon-Kleingewächshaus Lock | security_kcang | utility_item / utility | nein |
| 8 | sec_t1_out_03 | SafeBalcony Alurahmen-Gitter | security_kcang | utility_item / utility | nein |
| 8 | nut_t1_03 | Outdoor-Langzeit-Pellets (2 kg) | nutrients_biology | consumable / utility | nein |
| 9 | nut_t1_ls_01 | TopDress Bio-Mix (Wurmhumus + Urgesteinsmehl 3 kg) | nutrients_biology | consumable / utility | nein |
| 9 | nut_t1_ls_02 | Flüssig-Organik Sanft (Veg + Blüte, 2x 1 L) | nutrients_biology | consumable / utility | nein |
| 9 | nut_t1_sl_01 | Kokos & Hydro A+B Basis (2x 1 L) + Pipetten-Set | nutrients_biology | consumable / utility | nein |
| 9 | nut_t2_03 | HydroChelat Pro (Fe-DTPA & pH-Stabilisator) | nutrients_biology | consumable / utility | nein |
| 9 | nut_t2_bio_01 | MykoPlus AMF (Rhizophagus) + PGPR/Trichoderma-Kit | nutrients_biology | consumable / utility | nein |
| 9 | nut_t2_bio_02 | HydroGuard Bacillus-Stämme (Pythium-Schutz) | nutrients_biology | consumable / utility | nein |
| 9 | nut_t2_org_01 | Organik-Duo Veg/Blüte + Algenkalk + Pflanzenmehle | nutrients_biology | consumable / utility | nein |
| 9 | nut_t2_out_01 | Outdoor-CRF Kontrollierte Freisetzung (2,5 kg) | nutrients_biology | consumable / utility | nein |
| 9 | nut_t3_02 | Mono-Silizium K2SiO3 Hochrein + Kalium-Supplement | nutrients_biology | consumable / utility | nein |
| 9 | nut_t3_03 | Sekundär-Konsortium (AMF-Trockenstress + Endophyten + ISR) | nutrients_biology | consumable / utility | nein |
| 10 | ls_t1_01 | BioBett Living-Start 50 L | living_soil_organics | consumable / utility | nein |
| 10 | ls_t1_02 | LebendErde Vollkompost 60 L + Wurmhumus | living_soil_organics | consumable / utility | nein |
| 10 | ls_t1_03 | 3x 30-L-Stofftopf + Hanf-Mulchmatten + Chlor-Aktivkohlebrause | living_soil_organics | multi_slot_bundle / pot,utility | nein |
| 10 | ls_t1_out_01 | Balkon-Hochbeet 120 L + Sicherungsgitter + Stroh-Mulch | living_soil_organics | utility_item / utility | nein |
| 10 | ls_t1_out_02 | Lärche-Hochbeet Lock 180 L + Komposter + Hand-Grabegabel | living_soil_organics | utility_item / utility | nein |
| 10 | ls_t2_01 | No-Till Stoffbeet 100 L + Lavagranulat | living_soil_organics | utility_item / utility | nein |
| 10 | ls_t2_02 | No-Till Pro-Beet 150 L + Analog-Tensiometer | living_soil_organics | utility_item / utility | nein |
| 10 | ls_t2_03 | Gründüngung (Weißklee/Phacelia) + Bentonit/Lava + Dolomitkalk | living_soil_organics | consumable / utility | nein |
| 10 | ls_t2_04 | Aktiv-Kompost & Pflanzenkohle-Mix 40 L + Starter-Frass | living_soil_organics | consumable / utility | nein |
| 10 | ls_t3_01 | Ko-Kompostierte Pflanzenkohle (Biochar) 20 L + Rein-Mineralmehle | living_soil_organics | consumable / utility | nein |
| 11 | ls_t3_02 | AeroExtrakt DO-Überwachter Komposttee-Brauer 20 L | living_soil_organics | utility_item / utility | nein |
| 11 | ls_t3_03 | Modulares Premium-No-Till-Hochbeet + Thermokomposter + Sensorik | living_soil_organics | utility_item / utility | nein |
| 11 | sl_t1_01 | Kokos-Ziegel Unbuffered (70 L) + 12x Steinwollewürfel | soilless_media | consumable / utility | nein |
| 11 | sl_t1_02 | Buffered-Kokos Sack 50 L (EC < 0,4) + Anzucht-Würfel | soilless_media | consumable / utility | nein |
| 11 | sl_t1_03 | Drain-Auffangwanne 80x80 + Perlit 20 L + CalMag-Pufferbad | soilless_media | multi_slot_bundle / pot,utility | nein |
| 11 | sl_t2_01 | Kokos-Perlit 70/30 Klassiert (50 L) | soilless_media | consumable / utility | nein |
| 11 | sl_t2_02 | Steinwolle-Block-Set 15x15 (6er) + Tropf-Spieße | soilless_media | consumable / utility | nein |
| 11 | sl_t2_03 | Drain-to-Waste Fluttisch 100x60 + Plattformwaage + Extraktor | soilless_media | multi_slot_bundle / pot,utility | nein |
| 11 | sl_t3_01 | Dichte Steinwolle-Slabs (3er) + Crop-Steering-Tisch | soilless_media | utility_item / utility | nein |
| 11 | sl_t3_02 | EcoCert Kokos-Slabs (3er, mehrfach nutzbar) + Lysimeter-Plattform | soilless_media | utility_item / utility | nein |
| 12 | hr_t1_01 | Flutwanne DIY 60 L + Blähton 45 L + Wasch-Sieb | hydro_recirc_systems | utility_item / utility | nein |
| 12 | hr_t1_02 | EbbeFlut StartSet 60 L + Digital-Minutentimer + Blähton | hydro_recirc_systems | utility_item / utility | nein |
| 12 | hr_t1_03 | Wohnraum-Auslaufschutz-Set (Notüberlauf + Rückschlag + Wanne) | hydro_recirc_systems | utility_item / utility | nein |
| 12 | hr_t2_01 | 3er-Durchfluss-Eimer Rezirkulation (90-L-Tank) | hydro_recirc_systems | utility_item / utility | nein |
| 12 | hr_t2_02 | IsoTank 120 L Rezirkulations-System + Scheibenfilter + Reiniger | hydro_recirc_systems | utility_item / utility | nein |
| 12 | hr_t2_03 | Hybrid-Substrat Blähton-Kokos 1:1 (50 L) + Filtervlies | hydro_recirc_systems | consumable / utility | nein |
| 12 | hr_t3_01 | MagnetKreisel-Pumpe Extern + Sekundentakt-Ventile | hydro_recirc_systems | utility_item / utility | nein |
| 12 | hr_t3_02 | Zero-Discharge Dual-Tank-Anlage + Inline-UV-C Entkeimer | hydro_recirc_systems | utility_item / utility | nein |
| 12 | hr_t3_03 | Profi-Hybrid-Tisch (Umschaltbar Rezirkulation / Drain-to-Waste) | hydro_recirc_systems | utility_item / utility | nein |
| 12 | ha_t1_01 | 3x Einzel-DWC-Eimer Basis (Membranpumpe + Luftsteine) | hydro_aero_systems | utility_item / utility | nein |
| 13 | ha_t1_02 | 3x DWC-Pro Eimer (Silent-Pumpe + Isolierhülle + Reserve-Steine) | hydro_aero_systems | utility_item / utility | nein |
| 13 | ha_t2_01 | NFT-Fließrinnen-Set (3 Pflanzen, 1 % Gefälle) | hydro_aero_systems | utility_item / utility | nein |
| 13 | ha_t2_02 | RDWC-3er-System + Externer Kontrolltank + Keramik-Diffusoren | hydro_aero_systems | utility_item / utility | nein |
| 13 | ha_t2_03 | LPA Niederdruck-Aeroponik-Anlage (inkl. Feinfilter & Ersatzdüsen) | hydro_aero_systems | utility_item / utility | nein |
| 13 | ha_t3_01 | OxyInject Mikroblasen-Generator + Optische DO-Sonde | hydro_aero_systems | utility_item / utility | nein |
| 13 | ha_t3_02 | Mini-USV Notstrom + Blasentank + Durchfluss-Alarm | hydro_aero_systems | utility_item / utility | nein |
| 13 | ha_t3_03 | HPA Hochdruck-Aeroponik 50 µm (Impuls-Controller + Blasentank) | hydro_aero_systems | utility_item / utility | nein |

## Nutzung / Tipps
1. Prompt-Block in neuen Gemini-Chat → Antwort „Bereit“ → Produktliste (Tabelle oder nur die 10 Zeilen des Batches) posten.
2. Nach jedem Batch prüfen: Schläuche/Kabel verbunden? Lampen mit Gurten? Maßstab gleich? Sonst „Produkt X neu: <Grund>“.
3. Dateien im Drive-Ordner `S01_growshop/products/` ablegen; Import via `ASSETS · Process One Scene` (Antigravity ergänzt Produkt-Anker-Auswertung beim Stage-Bau).
4. Tipp: Zuerst Batch 1 (Zelte + Lampen, Zeltschale) und Batch 2 (Lüftung) prüfen – dort entscheidet sich der Maßstab; erst dann die übrigen Batches laufen lassen.
