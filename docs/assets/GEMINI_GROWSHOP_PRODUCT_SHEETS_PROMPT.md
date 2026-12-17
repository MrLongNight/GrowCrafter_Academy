# Gemini-Prompt: Growshop-Produkt-Assetsheets (Shop-Menü + Growzelt-Baukasten)

**Status:** BEREIT · **Pipeline-Konformität:** `ASSET_SPEC.md`, `SCENE_REGISTRY.md`, `tool/assets/process_game_assets.py`  
**Umfang:** 127 physische Produkte (21 `special_seminars` sind reine Lernkurse → ausgenommen) + `shared_duct_kit` = **128 Bild-Sheets** in **13 Batches à max. 10 Bilder**. Batches 1–7 enthalten zuerst alle `mvp_active`-Produkte.

---

## Warum dieses Zelt-Regelwerk nötig ist (Anti-Schweben-Vertrag)

Damit Schläuche am Lüfter einrasten, Lampen nicht schief schweben und Töpfe zur Raumtiefe passen, teilen alle Sprites **eine starre Ein-Punkt-Frontalperspektive**, **normierte Zelt-Zonen** und **feste Anschlussflansche** passend zur kanonischen Szene `S04_schlafzimmer_growzelt` (`1920×1080`).  
- **Keine eingebackenen Schatten:** Laut `ASSET_SPEC.md §2.4` und `tool/assets/process_game_assets.py` gilt ein grauer oder schwarzer Außenschatten auf `#FF00FF` automatisch als Ausschuss (`_FAIL`). Bodenschatten werden erst in Flutter/Flame gezeichnet.  
- **Dynamische Seile & Kabel:** Lampen werden *ohne* lange Ratschenseile und Geräte *ohne* lose herunterhängende Kabel gezeichnet – die Engine zeichnet Seile und Kabel exakt zwischen Möbel-Öse, Stange und Port, damit nichts abknickt oder in der Luft endet.

---

## PROMPT (komplett kopieren & in neuen Gemini-Chat einfügen)

```text
ROLLE: Du bist 2D-Game-Asset-Artist für „GrowCrafter Academy“. Du erzeugst Produkt-Sprite-Sheets für den Growshop (S01_growshop) und das einbaubare Indoor-Equipment für das Growzelt (S04_schlafzimmer_growzelt, 1920×1080).

STYLE BIBLE (VERBINDLICH FÜR JEDES EINZELBILD):
2D adult comic / cartoon game art. Bold, clean dark-brown ink outlines of consistent medium thickness (#3B2A20). Flat cel shading with exactly one soft shadow tone, light source from top-left. Friendly warm palette with slightly desaturated greens (plant green #5FAE4B, dark green #3E7F3A), warm wall beige #F2D9B3, wood #B67B4B, grow tent black #2B2B33 with silver reflective interior #C9D1D6, accent orange #F28C28, accent blue #4C9BE8. Rounded friendly shapes, subtle humorous charm, NO photorealism, NO heavy gradients, NO text, NO letters, NO numbers, NO readable labels, NO real brands/logos, NO cannabis leaf icons, NO smoking paraphernalia, NO watermarks, NO signatures.

SCHATTEN- & HINTERGRUND-GESETZ (STRIKT):
Entire background is a completely flat, uniform solid pure magenta (#FF00FF). Strictly NO drop shadows, NO cast shadows, NO floor shadows, NO ground plane, NO grid lines, NO borders, NO boxes. The hex code #FF00FF is a color value only and must not be rendered as text. Do not render any text.
(Hinweis: Echte Displays/Messgeräte bleiben leere dunkle/leuchtende Glasflächen; Zahlen zeigt die App selbst. Keine Magenta-Töne am Objekt selbst verwenden.)

ARBEITSABLAUF & HARTES 10-BILDER-LIMIT:
Ich poste dir nach diesem Prompt Produkt-Zeilen.
- Arbeite STRIKT in Batches von EXAKT 10 GENERIERTEN BILDERN (bei Restmengen im letzten Batch entsprechend weniger).
- Standard ist EXAKT 1 BILD PRO PRODUKT (ein 2x2-Grid-Sheet). Falls für ein Produkt ein separates Rotor-Animationsblatt nötig ist, zählt es als 1 weiteres Bild auf das 10-Bilder-Limit dieses Batches.
- Liefere am Ende jedes 10-Bilder-Batches: (1) den JSON-Manifest-Block, (2) die abgehakte Qualitäts-Checkliste.
- STOPPE danach SOFORT und warte auf mein Wort „weiter“, bevor du das nächste Bild generierst!

=== A) STANDARD-LAYOUT PRO PRODUKT (`grid2x2`, 1 Bild = 4 gleiche Zellen ohne Trennlinien) ===
Alle 4 Zellen teilen denselben Maßstab innerhalb derselben Größenklasse:
- Zelle 1 (oben-links)  `shop_card`   : Kaufmenü-Ansicht. Isoliertes Einzelobjekt in sauberer 3/4-Frontansicht (~20° leicht von oben), zentriert, füllt ~78 % der Zelle, komplett auf #FF00FF ohne Schatten.
- Zelle 2 (oben-rechts) `tent_active` : Zustand „im Zelt eingebaut / aktiv“ nach dem globalen Zelt-Regelwerk (Abschnitt B).
- Zelle 3 (unten-links) `tent_off`    : Zustand „im Zelt eingebaut / aus / leer“ (Lampe aus, Lüfter stehend, Topf mit trockener Erde ohne Pflanze, Tank leer). IDENTISCHE Kamera, Größe und Anker wie Zelle 2!
- Zelle 4 (unten-rechts)`tent_alt`    : Sekundärvariante im Zelt:
  - Bei Lampen: gedimmte/höhere Leistungsstufe oder alternative Ausrichtung.
  - Bei Kombi-Lüftungssets (`vent_t1_*`, `vent_t2_01/02`, `vent_t3_02`): KOMPLETT VORMONTIERTE DECKEN-KETTE (AKF links → Metallschelle → Rohrventilator mittig/rechts → 90°-Schlauchbogen zum Zeltauslass rechts) als EIN nahtloses Bauteil!
  - Bei Einzellüftern/Umluft-Fans: Schnell-Stufe (subtile Rotationslinien) oder gespiegelte Klemm-Ausrichtung.
  - Bei Töpfen/Medien: feuchtes/vorbereitetes Substrat mit Untersetzer.
  - Bei Dünger/Pflege/Ernte: geöffnet/angebrochen bzw. betriebsbereit im Regal/Zeltboden.

SONDERFÄLLE:
1) `tent_*` (Zelte, Klasse `xl`): `grid2x2`: Zelle 1 = geschlossenes Zelt (Shop-Karte), Zelle 2 = offene Zelt-Innenansicht (leer, silberne Rückwand #C9D1D6, sichtbare horizontale Deckenstangen, runde Port-Manschette oben-rechts & Kabel-Port unten-rechts), Zelle 3 = geschlossene Zeltfront, Zelle 4 = hochgerollte Reißverschluss-Türklappen (Vordergrund-Layer).
2) `shared_duct_kit` (Batch 3, Klasse `s`): `grid3x2` mit 6 modularen Abluft-Bauteilen im EXAKT selben Ø-125-mm-Maßstab: [1] gerades Flexrohr kurz, [2] gerades Flexrohr lang, [3] 45°-Bogen, [4] 90°-Bogen, [5] Edelstahl-Schlauchschelle, [6] Zeltwand-Anschlussflansch.
3) Optionaler Clip-Ventilator-Rotor (`*_rotor`, Klasse `s`): separates `loop6x1` (6 Drehphasen des Rotors, Gehäuse bleibt statisch oder transparent). Zählt als 1 Bild im 10-Bilder-Budget.

=== B) GLOBALES ZELT-REGELWERK (`S04_schlafzimmer_growzelt`, Anti-Schweben-Vertrag) ===
1. KAMERA: Strikte 1-Punkt-Frontalperspektive (orthografisch-nah). Rückwand, Deckenstangen und Flansche liegen absolut waagerecht (0°), Zeltstangen absolut senkrecht (90°). Augenhöhe ~55 % der Zelthöhe, KEINE schräge isometrische Kippung! Dadurch sind horizontale Spiegelung (`flipX`) und freie Y-Positionierung verlustfrei möglich.
2. NORM-ZONEN & ANKER (bezogen auf offenen Zeltinnenraum 0.0–1.0):
   - `zone_ceiling`       (y = 0.08..0.22, anchor `top_center` / Flanschmitte y = 0.50): Abluftkomponenten horizontal ausgerichtet.
   - `zone_lamp`          (y = 0.22..0.52, anchor `top_center`): Lampen strikt horizontal, oben nur 2 kurze Metall-Karabinerösen (bei 25 % und 75 % Breite). ZEICHNE KEINE LANGEN HÄNGESEILE! (Die App zeichnet dynamische Ratschenseile bis zur Deckenstange.)
   - `zone_pole_wall`     (links x = 0.06..0.18 / rechts x = 0.82..0.94, anchor `center_left`/`center_right`): Clip-Ventilatoren haben die runde Stangenklemme exakt an der Außenkante; Sensoren/Timer hängen flach an Stange oder Rückwand.
   - `zone_floor_pots`    (y = 0.78..0.94, anchor `bottom_center`): Töpfe, Trays, Hydro-Eimer; Standfläche liegt exakt waagerecht im unteren Zellenbereich ohne perspektivische Bodenplatte.
   - `zone_floor_utility` (y = 0.82..0.96, anchor `bottom_center`): Flaschen, Messkoffer, Erntegläser, Outdoor-Schutzboxen.
   - `zone_shell`         (Außenzelt & Reißverschluss): Zelthüllen und Reißverschluss-Schlösser (`sec_*`).
3. ANTI-SCHWEBEN-ANSCHLÜSSE (PORTS):
   - Jeder AKF (`akf_*`) und Inline-Lüfter (`vent_*`) ist waagerecht (0°) ausgerichtet; linke und rechte Metallflansche sitzen zentriert auf Höhe `y = 0.50` mit einheitlichem Rohr-Durchmesser passend zu `shared_duct_kit`.
   - Schläuche niemals frei im Raum endend zeichnen! Im `shared_duct_kit` und in Kombi-Ketten besitzt jedes Rohrende eine Metallschelle.
   - Stromkabel NIEMALS als lose baumelnde Leitung in der Luft malen! Zeige am Gerät nur eine kurze, saubere Zugentlastung / Gerätesteckerbuchse nach hinten/unten; Kabelverbindungen bis zur Steckerleiste rendert die App.

=== C) DATEINAMENS- & GRÖSSEN-KONVENTION (PFLICHT FÜR PIPELINE-REGEX!) ===
Jeder Dateiname MUSS exakt diesem Muster folgen:
- Standardprodukt : `<product_id>__grid2x2__<size>_NEW.jpg`
- Schlauch-Kit    : `shared_duct_kit__grid3x2__s_NEW.jpg`
- Rotor-Loop opt. : `<product_id>_rotor__loop6x1__s_NEW.jpg`
Größenklassen `<size>`: `xl` (550×720), `m` (420×320), `s` (260×180), `xs` (120×90). Nie zwei Größenklassen im selben Sheet mischen!

=== D) MANIFEST-JSON PRO 10-BILDER-BATCH ===
Nach den 10 Bildern dieses Batches exakt dieses JSON ausgeben:
```json
{
  "batch": 1,
  "images_count": 10,
  "items": [
    {
      "product_id": "tent_t1_01",
      "file": "tent_t1_01__grid2x2__xl_NEW.jpg",
      "mode": "grid2x2",
      "size_class": "xl",
      "cell_order": ["shop_card", "tent_active", "tent_off", "tent_alt"],
      "zone": "zone_shell",
      "anchor": "bottom_center",
      "anchor_norm": {"x": 0.5, "y": 0.94},
      "z_layer": "l2_dynamic",
      "flip_x_allowed": false,
      "ports": [
        {"id": "exhaust_port_top_right", "type": "duct_out", "x_norm": 0.84, "y_norm": 0.16, "dir": "right"},
        {"id": "cable_port_bottom_right", "type": "cable_out", "x_norm": 0.86, "y_norm": 0.88, "dir": "down"}
      ]
    }
  ]
}
```

=== E) SELBSTPRÜFUNG VOR ABGABE ===
[ ] Exakt <= 10 Bilder erzeugt (bei Voll-Batch genau 10)  [ ] Dateinamen passen 100 % zur Konvention
[ ] Flaches #FF00FF ohne Verlauf, keine Trennlinien, NULL Schatten  [ ] Kein Text/Zahlen/echte Marken
[ ] 1-Punkt-Frontalperspektive (keine Isometrie)  [ ] Lampen ohne lange Seile, Geräte ohne lose Kabel
[ ] Flansche horizontal auf y=0.50  [ ] Manifest-JSON + Checkliste ausgegeben → STOPP & auf „weiter“ warten!

Antworte jetzt NUR mit: „Bereit – sende Batch 1 (max. 10 Produkte).“
```

---

## Komplette Produkt- & Batch-Liste (128 Bild-Sheets in 13 Batches)

> Kopiere nach „Bereit“ immer **einen Batch (10 Zeilen)** in Gemini. Sobald alle 10 Bilder + JSON da sind, Sichtprüfung machen, ggf. Einzelsheet korrigieren lassen und danach **„weiter“** + nächsten Batch schicken.

| Batch | `product_id` | Produktname | Klasse | Zelt-Zone | Zieldateiname (`*_NEW.jpg`) | MVP |
|---:|---|---|---|---|---|---|
| 1 | `tent_t1_01` | StartBox 80 (80x80x160 cm) | `xl` | `zone_shell` | `tent_t1_01__grid2x2__xl_NEW.jpg` | ja |
| 1 | `tent_t1_02` | EcoGrow 80 (80x80x180 cm) | `xl` | `zone_shell` | `tent_t1_02__grid2x2__xl_NEW.jpg` | ja |
| 1 | `tent_t1_03` | HomeTent 90 (90x90x180 cm) | `xl` | `zone_shell` | `tent_t1_03__grid2x2__xl_NEW.jpg` | ja |
| 1 | `tent_t2_01` | ProLine 100 (100x100x200 cm) | `xl` | `zone_shell` | `tent_t2_01__grid2x2__xl_NEW.jpg` | ja |
| 1 | `tent_t2_02` | AeroShell 100 (inkl. Anti-Unterdruck-Stangen) | `xl` | `zone_shell` | `tent_t2_02__grid2x2__xl_NEW.jpg` | ja |
| 1 | `tent_t2_03` | DualBay 120x60 Panorama | `xl` | `zone_shell` | `tent_t2_03__grid2x2__xl_NEW.jpg` | ja |
| 1 | `tent_t3_01` | IsoVault 120 (Akustik- & Thermowand) | `xl` | `zone_shell` | `tent_t3_01__grid2x2__xl_NEW.jpg` | ja |
| 1 | `tent_t3_02` | LabChamber S3 (Cleanroom-Dichtlippen) | `xl` | `zone_shell` | `tent_t3_02__grid2x2__xl_NEW.jpg` | ja |
| 1 | `tent_t3_03` | StealthSchrank Eiche (Möbel-Growkabine) | `xl` | `zone_shell` | `tent_t3_03__grid2x2__xl_NEW.jpg` | ja |
| 1 | `led_acc_t1_01` | KlickUhr Mechanisch + Seilzug-Paar | `s` | `zone_pole_wall` | `led_acc_t1_01__grid2x2__s_NEW.jpg` | ja |
| 2 | `led_acc_t1_02` | DigiTakt Zeitschaltuhr + Ratschen-Pro | `s` | `zone_pole_wall` | `led_acc_t1_02__grid2x2__s_NEW.jpg` | ja |
| 2 | `led_t1_01` | FunzelBoard 120W (fix) | `m` | `zone_lamp` | `led_t1_01__grid2x2__m_NEW.jpg` | ja |
| 2 | `led_t1_02` | FuchsStart 150W (3-Stufen) | `m` | `zone_lamp` | `led_t1_02__grid2x2__m_NEW.jpg` | ja |
| 2 | `led_t1_03` | MiniSun 150W Stufenlos | `m` | `zone_lamp` | `led_t1_03__grid2x2__m_NEW.jpg` | ja |
| 2 | `led_t2_01` | QuadPanel 240W Dim | `m` | `zone_lamp` | `led_t2_01__grid2x2__m_NEW.jpg` | ja |
| 2 | `led_t2_02` | RasterBar 260W (4-Bar) | `m` | `zone_lamp` | `led_t2_02__grid2x2__m_NEW.jpg` | ja |
| 2 | `led_t2_03` | EvoGrid 300W (0-10V Ready) | `m` | `zone_lamp` | `led_t2_03__grid2x2__m_NEW.jpg` | ja |
| 2 | `led_t3_01` | ApexBar 320W (10 % Blau-Optimum) | `m` | `zone_lamp` | `led_t3_01__grid2x2__m_NEW.jpg` | ja |
| 2 | `led_t3_02` | ePAR-Matrix 360W (inkl. 6 % Far-Red) | `m` | `zone_lamp` | `led_t3_02__grid2x2__m_NEW.jpg` | ja |
| 2 | `led_t3_03` | PhotonLab 420W Dual-Channel | `m` | `zone_lamp` | `led_t3_03__grid2x2__m_NEW.jpg` | ja |
| 3 | `shared_duct_kit` | Modularer Abluftschlauch- & Schellen-Baukasten (6 Teile) | `s` | `zone_ceiling` | `shared_duct_kit__grid3x2__s_NEW.jpg` | ja |
| 3 | `akf_t2_01` | EcoCarbon 400 + Vorfilter-3er-Pack | `s` | `zone_ceiling` | `akf_t2_01__grid2x2__s_NEW.jpg` | ja |
| 3 | `akf_t2_02` | ProPellet CTC75 (500 m³/h) + Hygiene-Set | `s` | `zone_ceiling` | `akf_t2_02__grid2x2__s_NEW.jpg` | ja |
| 3 | `akf_t2_03` | Nachfüll-AKF HydroShield 600 | `s` | `zone_ceiling` | `akf_t2_03__grid2x2__s_NEW.jpg` | ja |
| 3 | `vent_t1_01` | Röhre 180 Basis-Set (AC + AKF + Clip-Fan) | `m` | `zone_ceiling (+ pole_wall)` | `vent_t1_01__grid2x2__m_NEW.jpg` | ja |
| 3 | `vent_t1_02` | CleanAir 220 Komplett (2-Stufen + AKF) | `m` | `zone_ceiling (+ pole_wall)` | `vent_t1_02__grid2x2__m_NEW.jpg` | ja |
| 3 | `vent_t1_03` | QuietStart 250 (gedämmt + Clip-Fan) | `m` | `zone_ceiling (+ pole_wall)` | `vent_t1_03__grid2x2__m_NEW.jpg` | ja |
| 3 | `vent_t2_01` | EC-Boost 350 (Thermo-Fühler + 2x Oszillations-Fan) | `m` | `zone_ceiling (+ pole_wall)` | `vent_t2_01__grid2x2__m_NEW.jpg` | ja |
| 3 | `vent_t2_02` | WhisperEC 400 + 2x Schwenk-Umluft | `m` | `zone_ceiling (+ pole_wall)` | `vent_t2_02__grid2x2__m_NEW.jpg` | ja |
| 3 | `vent_t2_03` | VPD-Inline 480 (EC + Klima-Sonde) | `s` | `zone_ceiling` | `vent_t2_03__grid2x2__s_NEW.jpg` | ja |
| 4 | `vent_t3_01` | SilentMax EC 680 (Schallgedämmt) | `s` | `zone_ceiling` | `vent_t3_01__grid2x2__s_NEW.jpg` | ja |
| 4 | `vent_t3_02` | LaminarFlow Pro Set (EC-Turbine + 2x EC-Balken) | `m` | `zone_ceiling (+ pole_wall)` | `vent_t3_02__grid2x2__m_NEW.jpg` | ja |
| 4 | `vent_t3_03` | CTC80 Industrie-Set + AeroVortex EC | `s` | `zone_ceiling` | `vent_t3_03__grid2x2__s_NEW.jpg` | ja |
| 4 | `soil_t1_01` | 3x 11-L-Plastiktopf + Universal-Erde 40 L | `m` | `zone_floor_pots` | `soil_t1_01__grid2x2__m_NEW.jpg` | ja |
| 4 | `soil_t1_02` | 3x 14-L-Vierkant + LightMix 50 L + Mini-Gewächshaus | `m` | `zone_floor_pots` | `soil_t1_02__grid2x2__m_NEW.jpg` | ja |
| 4 | `soil_t1_03` | 3x 15-L-DrainTopf + AllMix Struktur-Erde 50 L | `m` | `zone_floor_pots` | `soil_t1_03__grid2x2__m_NEW.jpg` | ja |
| 4 | `soil_t2_01` | 3x 15-L-Stofftopf Basic + Perlit 10 L | `m` | `zone_floor_pots` | `soil_t2_01__grid2x2__m_NEW.jpg` | ja |
| 4 | `soil_t2_02` | 3x 15-L-AirPrune Lochtopf + Bims-Strukturmix | `m` | `zone_floor_pots` | `soil_t2_02__grid2x2__m_NEW.jpg` | ja |
| 4 | `soil_t2_03` | 3x 20-L-Atmungs-Gewebetopf Pro + Untersetzer-Rost | `m` | `zone_floor_pots` | `soil_t2_03__grid2x2__m_NEW.jpg` | ja |
| 4 | `met_t1_01` | KlimaMini Thermo-Hygrometer | `s` | `zone_pole_wall` | `met_t1_01__grid2x2__s_NEW.jpg` | ja |
| 5 | `met_t1_02` | DualCheck Digital (Min/Max + pH-Teststreifen) | `s` | `zone_pole_wall` | `met_t1_02__grid2x2__s_NEW.jpg` | ja |
| 5 | `met_t1_03` | KlimaFunksensor Duo (2 Zonen + Alarm) | `s` | `zone_pole_wall` | `met_t1_03__grid2x2__s_NEW.jpg` | ja |
| 5 | `met_t2_01` | GelbStift pH/EC Kombi (1-Punkt) | `s` | `zone_floor_utility` | `met_t2_01__grid2x2__s_NEW.jpg` | ja |
| 5 | `met_t2_02` | ProPen pH & EC Set (2-Punkt, ATC, KCl & Puffer) | `s` | `zone_floor_utility` | `met_t2_02__grid2x2__s_NEW.jpg` | ja |
| 5 | `met_t2_03` | Lux2PAR Basis-Quantenmeter + Outdoor-Logger | `s` | `zone_pole_wall` | `met_t2_03__grid2x2__s_NEW.jpg` | ja |
| 5 | `met_t3_01` | LabBench pH/EC/Temp + Präzisions-Salzwaage | `s` | `zone_floor_utility` | `met_t3_01__grid2x2__s_NEW.jpg` | ja |
| 5 | `met_t3_02` | IR-LeafTemp + TDR-Substratsonde (VWC/Poren-EC/Temp) | `s` | `zone_pole_wall` | `met_t3_02__grid2x2__s_NEW.jpg` | ja |
| 5 | `met_t3_03` | Ionen-Photometer + Inline-Sonde (pH/EC/DO/ORP) + Strommesser | `s` | `zone_pole_wall` | `met_t3_03__grid2x2__s_NEW.jpg` | ja |
| 5 | `sec_t1_01` | KlippSchloss 30 | `s` | `zone_shell` | `sec_t1_01__grid2x2__s_NEW.jpg` | ja |
| 5 | `sec_t1_02` | SafeZip Doppel-Set | `s` | `zone_shell` | `sec_t1_02__grid2x2__s_NEW.jpg` | ja |
| 6 | `sec_t1_03` | BioRiegel Stahl-Set | `s` | `zone_shell` | `sec_t1_03__grid2x2__s_NEW.jpg` | ja |
| 6 | `nut_t1_01` | Grün&Blüte Duo (2x 500 ml) | `s` | `zone_floor_utility` | `nut_t1_01__grid2x2__s_NEW.jpg` | ja |
| 6 | `nut_t1_02` | StartKomplett A+B (2x 1 L) | `s` | `zone_floor_utility` | `nut_t1_02__grid2x2__s_NEW.jpg` | ja |
| 6 | `nut_t2_01` | Phasen-3-Part + CalMag Basis | `s` | `zone_floor_utility` | `nut_t2_01__grid2x2__s_NEW.jpg` | ja |
| 6 | `nut_t2_02` | PhasenProfil 3-Part + Einzel-CalMag + Mikro-Fix | `s` | `zone_floor_utility` | `nut_t2_02__grid2x2__s_NEW.jpg` | ja |
| 6 | `nut_t3_01` | Massenbilanz Einzelsalz-Koffer (NO3-/NH4+ getrennt) | `s` | `zone_floor_utility` | `nut_t3_01__grid2x2__s_NEW.jpg` | ja |
| 6 | `ph_t1_01` | Ernte-Startpack (Schere + Trockennetz + 30x Lupe) | `s` | `zone_floor_utility` | `ph_t1_01__grid2x2__s_NEW.jpg` | ja |
| 6 | `ph_t1_02` | SauberSchnitt Comfort (gebogene Schere + Handschuhe + 60x LED-Lupe) | `s` | `zone_floor_utility` | `ph_t1_02__grid2x2__s_NEW.jpg` | ja |
| 6 | `ph_t1_03` | 3x Bügelglas + Mini-Hygrometer + Feinwaage (0,1 g) | `s` | `zone_floor_utility` | `ph_t1_03__grid2x2__s_NEW.jpg` | ja |
| 6 | `ph_t2_01` | USB-Standmikroskop 200x + Antihaft-Präzisionsschere & Trimmschale | `s` | `zone_floor_utility` | `ph_t2_01__grid2x2__s_NEW.jpg` | ja |
| 7 | `ph_t2_02` | DryBox 60 (Separates Trockenzelt + Mini-EC-Abluft) | `m` | `zone_floor_utility` | `ph_t2_02__grid2x2__m_NEW.jpg` | ja |
| 7 | `ph_t2_03` | Violettglas-Set + 2-Wege-Feuchtepuffer (62 %) + Isolierbox-Logger | `s` | `zone_floor_utility` | `ph_t2_03__grid2x2__s_NEW.jpg` | ja |
| 7 | `ph_t3_01` | AquaActiv aw-Meter (Wasseraktivität 0,55-0,65) + Steril-Arbeitskit | `s` | `zone_floor_utility` | `ph_t3_01__grid2x2__s_NEW.jpg` | ja |
| 7 | `ph_t3_02` | Horden-Präzisions-Trockenregal + VPD-/Taupunkt-Logger | `m` | `zone_floor_utility` | `ph_t3_02__grid2x2__m_NEW.jpg` | ja |
| 7 | `ph_t3_03` | BioLock Temperier-Safe + MAP-Stickstoff-Versiegler + 0,01-g-Feuchtewaage | `m` | `zone_floor_utility` | `ph_t3_03__grid2x2__m_NEW.jpg` | ja |
| 7 | `out_sh_t2_01` | RegenSchirm UV-Dach (Balkon-Haube) | `m` | `zone_floor_utility` | `out_sh_t2_01__grid2x2__m_NEW.jpg` | nein |
| 7 | `out_sh_t2_02` | PolyCarb Mini-Gewächshaus Lock | `m` | `zone_floor_utility` | `out_sh_t2_02__grid2x2__m_NEW.jpg` | nein |
| 7 | `out_sh_t2_03` | Schattier- & Hagelschutz-Set (35 %) | `m` | `zone_floor_utility` | `out_sh_t2_03__grid2x2__m_NEW.jpg` | nein |
| 7 | `out_sh_t3_01` | Alu-Glas-Balkonhaus mit Firstlüftung | `m` | `zone_floor_utility` | `out_sh_t3_01__grid2x2__m_NEW.jpg` | nein |
| 7 | `out_sh_t3_02` | PollenSchutz-Vlies & Filter-Lüftermodul | `m` | `zone_floor_utility` | `out_sh_t3_02__grid2x2__m_NEW.jpg` | nein |
| 8 | `out_care_t2_01` | Regenwasser-Tonne 120 L mit Filter + Schneckenkragen + Netz | `m` | `zone_floor_utility` | `out_care_t2_01__grid2x2__m_NEW.jpg` | nein |
| 8 | `out_care_t3_01` | Profi-Spalier & Doppel-Trellis-Rahmen (Outdoor) | `m` | `zone_floor_utility` | `out_care_t3_01__grid2x2__m_NEW.jpg` | nein |
| 8 | `out_soil_t1_01` | 3x 20-L-Outdoor-Kübel + Balkon-Erde 60 L | `m` | `zone_floor_pots` | `out_soil_t1_01__grid2x2__m_NEW.jpg` | nein |
| 8 | `out_soil_t1_02` | 3x 25-L-Helltöpfe auf Füßen + Blähton-Drainage + Erde | `m` | `zone_floor_pots` | `out_soil_t1_02__grid2x2__m_NEW.jpg` | nein |
| 8 | `out_soil_t1_03` | Vorzucht-Töpfe + Vlies-Frostschutzhauben (3er) + Stützstäbe | `m` | `zone_floor_pots` | `out_soil_t1_03__grid2x2__m_NEW.jpg` | nein |
| 8 | `met_t2_04` | Dauer-Tankmonitor (pH/EC/Temp) + Boden-Slurry-Kit | `s` | `zone_floor_utility` | `met_t2_04__grid2x2__s_NEW.jpg` | nein |
| 8 | `met_t3_04` | Outdoor-Wetterstation + Boden- & Schwermetall-Labor-Kit | `s` | `zone_pole_wall` | `met_t3_04__grid2x2__s_NEW.jpg` | nein |
| 8 | `sec_t1_out_01` | Balkon-Sichtschutz & Gitter-Riegel | `s` | `zone_floor_utility` | `sec_t1_out_01__grid2x2__s_NEW.jpg` | nein |
| 8 | `sec_t1_out_02` | Balkon-Kleingewächshaus Lock | `s` | `zone_floor_utility` | `sec_t1_out_02__grid2x2__s_NEW.jpg` | nein |
| 8 | `sec_t1_out_03` | SafeBalcony Alurahmen-Gitter | `s` | `zone_floor_utility` | `sec_t1_out_03__grid2x2__s_NEW.jpg` | nein |
| 9 | `nut_t1_03` | Outdoor-Langzeit-Pellets (2 kg) | `s` | `zone_floor_utility` | `nut_t1_03__grid2x2__s_NEW.jpg` | nein |
| 9 | `nut_t1_ls_01` | TopDress Bio-Mix (Wurmhumus + Urgesteinsmehl 3 kg) | `s` | `zone_floor_utility` | `nut_t1_ls_01__grid2x2__s_NEW.jpg` | nein |
| 9 | `nut_t1_ls_02` | Flüssig-Organik Sanft (Veg + Blüte, 2x 1 L) | `s` | `zone_floor_utility` | `nut_t1_ls_02__grid2x2__s_NEW.jpg` | nein |
| 9 | `nut_t1_sl_01` | Kokos & Hydro A+B Basis (2x 1 L) + Pipetten-Set | `s` | `zone_floor_utility` | `nut_t1_sl_01__grid2x2__s_NEW.jpg` | nein |
| 9 | `nut_t2_03` | HydroChelat Pro (Fe-DTPA & pH-Stabilisator) | `s` | `zone_floor_utility` | `nut_t2_03__grid2x2__s_NEW.jpg` | nein |
| 9 | `nut_t2_bio_01` | MykoPlus AMF (Rhizophagus) + PGPR/Trichoderma-Kit | `s` | `zone_floor_utility` | `nut_t2_bio_01__grid2x2__s_NEW.jpg` | nein |
| 9 | `nut_t2_bio_02` | HydroGuard Bacillus-Stämme (Pythium-Schutz) | `s` | `zone_floor_utility` | `nut_t2_bio_02__grid2x2__s_NEW.jpg` | nein |
| 9 | `nut_t2_org_01` | Organik-Duo Veg/Blüte + Algenkalk + Pflanzenmehle | `s` | `zone_floor_utility` | `nut_t2_org_01__grid2x2__s_NEW.jpg` | nein |
| 9 | `nut_t2_out_01` | Outdoor-CRF Kontrollierte Freisetzung (2,5 kg) | `s` | `zone_floor_utility` | `nut_t2_out_01__grid2x2__s_NEW.jpg` | nein |
| 9 | `nut_t3_02` | Mono-Silizium K2SiO3 Hochrein + Kalium-Supplement | `s` | `zone_floor_utility` | `nut_t3_02__grid2x2__s_NEW.jpg` | nein |
| 10 | `nut_t3_03` | Sekundär-Konsortium (AMF-Trockenstress + Endophyten + ISR) | `s` | `zone_floor_utility` | `nut_t3_03__grid2x2__s_NEW.jpg` | nein |
| 10 | `ls_t1_01` | BioBett Living-Start 50 L | `m` | `zone_floor_pots` | `ls_t1_01__grid2x2__m_NEW.jpg` | nein |
| 10 | `ls_t1_02` | LebendErde Vollkompost 60 L + Wurmhumus | `m` | `zone_floor_pots` | `ls_t1_02__grid2x2__m_NEW.jpg` | nein |
| 10 | `ls_t1_03` | 3x 30-L-Stofftopf + Hanf-Mulchmatten + Chlor-Aktivkohlebrause | `m` | `zone_floor_pots` | `ls_t1_03__grid2x2__m_NEW.jpg` | nein |
| 10 | `ls_t1_out_01` | Balkon-Hochbeet 120 L + Sicherungsgitter + Stroh-Mulch | `m` | `zone_floor_pots` | `ls_t1_out_01__grid2x2__m_NEW.jpg` | nein |
| 10 | `ls_t1_out_02` | Lärche-Hochbeet Lock 180 L + Komposter + Hand-Grabegabel | `m` | `zone_floor_pots` | `ls_t1_out_02__grid2x2__m_NEW.jpg` | nein |
| 10 | `ls_t2_01` | No-Till Stoffbeet 100 L + Lavagranulat | `m` | `zone_floor_pots` | `ls_t2_01__grid2x2__m_NEW.jpg` | nein |
| 10 | `ls_t2_02` | No-Till Pro-Beet 150 L + Analog-Tensiometer | `m` | `zone_floor_pots` | `ls_t2_02__grid2x2__m_NEW.jpg` | nein |
| 10 | `ls_t2_03` | Gründüngung (Weißklee/Phacelia) + Bentonit/Lava + Dolomitkalk | `m` | `zone_floor_pots` | `ls_t2_03__grid2x2__m_NEW.jpg` | nein |
| 10 | `ls_t2_04` | Aktiv-Kompost & Pflanzenkohle-Mix 40 L + Starter-Frass | `m` | `zone_floor_pots` | `ls_t2_04__grid2x2__m_NEW.jpg` | nein |
| 11 | `ls_t3_01` | Ko-Kompostierte Pflanzenkohle (Biochar) 20 L + Rein-Mineralmehle | `m` | `zone_floor_pots` | `ls_t3_01__grid2x2__m_NEW.jpg` | nein |
| 11 | `ls_t3_02` | AeroExtrakt DO-Überwachter Komposttee-Brauer 20 L | `m` | `zone_floor_pots` | `ls_t3_02__grid2x2__m_NEW.jpg` | nein |
| 11 | `ls_t3_03` | Modulares Premium-No-Till-Hochbeet + Thermokomposter + Sensorik | `m` | `zone_floor_pots` | `ls_t3_03__grid2x2__m_NEW.jpg` | nein |
| 11 | `sl_t1_01` | Kokos-Ziegel Unbuffered (70 L) + 12x Steinwollewürfel | `m` | `zone_floor_pots` | `sl_t1_01__grid2x2__m_NEW.jpg` | nein |
| 11 | `sl_t1_02` | Buffered-Kokos Sack 50 L (EC < 0,4) + Anzucht-Würfel | `m` | `zone_floor_pots` | `sl_t1_02__grid2x2__m_NEW.jpg` | nein |
| 11 | `sl_t1_03` | Drain-Auffangwanne 80x80 + Perlit 20 L + CalMag-Pufferbad | `m` | `zone_floor_pots` | `sl_t1_03__grid2x2__m_NEW.jpg` | nein |
| 11 | `sl_t2_01` | Kokos-Perlit 70/30 Klassiert (50 L) | `m` | `zone_floor_pots` | `sl_t2_01__grid2x2__m_NEW.jpg` | nein |
| 11 | `sl_t2_02` | Steinwolle-Block-Set 15x15 (6er) + Tropf-Spieße | `m` | `zone_floor_pots` | `sl_t2_02__grid2x2__m_NEW.jpg` | nein |
| 11 | `sl_t2_03` | Drain-to-Waste Fluttisch 100x60 + Plattformwaage + Extraktor | `m` | `zone_floor_pots` | `sl_t2_03__grid2x2__m_NEW.jpg` | nein |
| 11 | `sl_t3_01` | Dichte Steinwolle-Slabs (3er) + Crop-Steering-Tisch | `m` | `zone_floor_pots` | `sl_t3_01__grid2x2__m_NEW.jpg` | nein |
| 12 | `sl_t3_02` | EcoCert Kokos-Slabs (3er, mehrfach nutzbar) + Lysimeter-Plattform | `m` | `zone_floor_pots` | `sl_t3_02__grid2x2__m_NEW.jpg` | nein |
| 12 | `hr_t1_01` | Flutwanne DIY 60 L + Blähton 45 L + Wasch-Sieb | `m` | `zone_floor_pots` | `hr_t1_01__grid2x2__m_NEW.jpg` | nein |
| 12 | `hr_t1_02` | EbbeFlut StartSet 60 L + Digital-Minutentimer + Blähton | `m` | `zone_floor_pots` | `hr_t1_02__grid2x2__m_NEW.jpg` | nein |
| 12 | `hr_t1_03` | Wohnraum-Auslaufschutz-Set (Notüberlauf + Rückschlag + Wanne) | `m` | `zone_floor_pots` | `hr_t1_03__grid2x2__m_NEW.jpg` | nein |
| 12 | `hr_t2_01` | 3er-Durchfluss-Eimer Rezirkulation (90-L-Tank) | `m` | `zone_floor_pots` | `hr_t2_01__grid2x2__m_NEW.jpg` | nein |
| 12 | `hr_t2_02` | IsoTank 120 L Rezirkulations-System + Scheibenfilter + Reiniger | `m` | `zone_floor_pots` | `hr_t2_02__grid2x2__m_NEW.jpg` | nein |
| 12 | `hr_t2_03` | Hybrid-Substrat Blähton-Kokos 1:1 (50 L) + Filtervlies | `m` | `zone_floor_pots` | `hr_t2_03__grid2x2__m_NEW.jpg` | nein |
| 12 | `hr_t3_01` | MagnetKreisel-Pumpe Extern + Sekundentakt-Ventile | `m` | `zone_floor_pots` | `hr_t3_01__grid2x2__m_NEW.jpg` | nein |
| 12 | `hr_t3_02` | Zero-Discharge Dual-Tank-Anlage + Inline-UV-C Entkeimer | `m` | `zone_floor_pots` | `hr_t3_02__grid2x2__m_NEW.jpg` | nein |
| 12 | `hr_t3_03` | Profi-Hybrid-Tisch (Umschaltbar Rezirkulation / Drain-to-Waste) | `m` | `zone_floor_pots` | `hr_t3_03__grid2x2__m_NEW.jpg` | nein |
| 13 | `ha_t1_01` | 3x Einzel-DWC-Eimer Basis (Membranpumpe + Luftsteine) | `m` | `zone_floor_pots` | `ha_t1_01__grid2x2__m_NEW.jpg` | nein |
| 13 | `ha_t1_02` | 3x DWC-Pro Eimer (Silent-Pumpe + Isolierhülle + Reserve-Steine) | `m` | `zone_floor_pots` | `ha_t1_02__grid2x2__m_NEW.jpg` | nein |
| 13 | `ha_t2_01` | NFT-Fließrinnen-Set (3 Pflanzen, 1 % Gefälle) | `m` | `zone_floor_pots` | `ha_t2_01__grid2x2__m_NEW.jpg` | nein |
| 13 | `ha_t2_02` | RDWC-3er-System + Externer Kontrolltank + Keramik-Diffusoren | `m` | `zone_floor_pots` | `ha_t2_02__grid2x2__m_NEW.jpg` | nein |
| 13 | `ha_t2_03` | LPA Niederdruck-Aeroponik-Anlage (inkl. Feinfilter & Ersatzdüsen) | `m` | `zone_floor_pots` | `ha_t2_03__grid2x2__m_NEW.jpg` | nein |
| 13 | `ha_t3_01` | OxyInject Mikroblasen-Generator + Optische DO-Sonde | `m` | `zone_floor_pots` | `ha_t3_01__grid2x2__m_NEW.jpg` | nein |
| 13 | `ha_t3_02` | Mini-USV Notstrom + Blasentank + Durchfluss-Alarm | `m` | `zone_floor_pots` | `ha_t3_02__grid2x2__m_NEW.jpg` | nein |
| 13 | `ha_t3_03` | HPA Hochdruck-Aeroponik 50 µm (Impuls-Controller + Blasentank) | `m` | `zone_floor_pots` | `ha_t3_03__grid2x2__m_NEW.jpg` | nein |

---

## Import- & Abnahme-Workflow im Projekt

1. Generierte JPGs nach Sichtprüfung in den Google-Drive-Ordner der Produktcharge legen (z. B. `S01_growshop/products/` oder eigenes `S04_schlafzimmer_growzelt`-Equipment-Transfer-Manifest) mit exakt den oben gelisteten Dateinamen.
2. **GitHub Action `ASSETS · Process One Scene`** ausführen (`tool/assets/process_game_assets.py` schneidet die `grid2x2`/`grid3x2`/`loop6x1`-Zellen automatisch ohne Rasterlinien zu transparenten WebP-Einzelframes).
3. Im QA-Kontaktbogen prüfen (`_QA` → `_OK` via `tool/assets/approve.py`) und mit `sync_ok_to_runtime.py` nach `game_assets/runtime/` übernehmen.
4. Empfehlung: **Zuerst Batch 1–3 komplett durchprüfen** (Zelte, Lampen, `shared_duct_kit` + Lüftungsketten) – erst wenn deren Proportionen und Flansche nahtlos ineinander greifen, Batches 4–13 durchlaufen lassen.
