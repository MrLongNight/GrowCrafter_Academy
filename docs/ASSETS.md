# ASSETS.md – Assets, Generierung mit ChatGPT, Qualitätssicherung

Stand 07.12.2026 · Ziel: konsistenter 2D-Comic-Stil, keine Highend-Grafik, Fehler in Bildern minimieren, Ergebnisse reproduzierbar.

## 1. Grundlagen

| Punkt | Festlegung |
|---|---|
| Format | PNG mit Alpha, sRGB, keine eingebetteten Profile |
| Referenz-Canvas | **1920×1080 (Querformat, 16:9)** |
| Hintergründe | Szenen-Hintergründe im Querformat mit Ziel-Seitenverhältnis 16:9 generieren; Wohnung, Zelt und Möbel horizontal komponieren, HUD-/Touch-Bereiche freihalten und bei abweichenden Geräte-Seitenverhältnissen adaptiv skalieren oder beschneiden |
| Sprites/Items | als Sheets (Raster) erzeugen, danach automatisch ausschneiden, Zielhöhe: Pflanzen 512 px, Items/Icons 256 px, Charakterteile 512 px (Spiel skaliert) |
| Namensschema | `szene_objekt_variante.png`, kleingeschrieben, ohne Umlaute (z. B. `wohnung_zelt_offen.png`, `pflanze_veg2_gesund.png`, `shop_item_zelt.png`) |
| Ordner | `assets/images/<szene>/…` + `assets/images/_source/` (Rohbilder, nicht im Build) |
| Manifest | `assets/manifest.json`: je Asset `id`, `file`, `phase (MVP/2/3)`, `status (placeholder|draft|approved)`, `promptId`, `source (chatgpt|manual)`, `date`, `notes` |
| Keine Texte im Bild | Beschriftungen immer per Flutter/Flame (Übersetzbarkeit). Ausnahme: bewusst gestaltete Easter-Egg-Poster, die zentral in der `brand_registry.json` stehen |
| Keine Marken | keine echten Logos/Hersteller/Plattformen in Prompts oder Bildern |

## 2. Stilbibel (vor JEDEN Prompt kopieren)

```
STYLE BIBLE: 2D comic / cartoon game art. Bold, clean dark-brown outlines of consistent
medium thickness (#3B2A20). Flat cel shading with exactly one soft shadow tone, light
source from the top-left. Friendly warm palette with slightly desaturated greens
(plant green #5FAE4B, dark green #3E7F3A), warm wall beige #F2D9B3, wood #B67B4B,
grow tent black #2B2B33 with silver reflective interior #C9D1D6, accent orange #F28C28,
accent blue #4C9BE8. Rounded friendly shapes, light humorous exaggeration, no photorealism,
no gradients (except very subtle), NO text, NO letters, NO logos, NO brand names,
NO watermark, NO signature. Side view or slight 3/4 view, consistent camera angle for the whole set.
```

**Hintergrund für freigestellte Objekte:** Wenn kein echtes Alpha geliefert wird, kann ein einfarbiger Chroma-Key-Hintergrund als Notlösung verwendet werden. Die Import-Pipeline entfernt ausschließlich randverbundene Pixel der explizit konfigurierten Key-Farbe. **Eingebackene Objekt-/Kontaktschatten sind damit nicht zuverlässig entfernbar** (insbesondere graue/schwarze Schatten oder Schatten mit anderer Farbe). Solche Bilder gelten als Ausschuss und werden nicht importiert. Keine nachträgliche Schattenentfernung versprechen oder durch bloßes Chroma-Keying vortäuschen. Bevorzugt werden echte transparente PNGs ohne äußere Schatten.

## 3. Workflow mit ChatGPT (damit Ergebnisse konsistent und fehlerarm werden)

1. **Ein Projekt, ein Stil.** Lege in ChatGPT ein „Projekt“ (oder eine feste Konversation) an und hinterlege die Stilbibel als Anweisung. Beginne jede Session mit dem Hochladen von 1–2 freigegebenen Referenzbildern („Master Sheets“).
2. **Master Sheets zuerst.** Erzeuge je Kategorie zuerst ein *Master Sheet* (z. B. Pflanze Phase „veg2 gesund“, Zelt, Charakter-Referenz) und gib es frei. Alle weiteren Bilder werden **aus dem Master abgeleitet** („Use the attached image as exact style and proportion reference“).
3. **Generierungsgröße nach tatsächlicher Spielgröße.** Große, komplexe, charakterkritische oder detailreiche Assets einzeln generieren. Mittlere, zusammengehörige Motive als 2er-Sheet. Sehr kleine UI-Icons und Gegenstände (z. B. Sterne, Klemmbrett, Buch, Statussymbole) als 2er- oder 4er-Sheet; bei gleicher Größe und Stil auch größere Raster-Sheets. Maßgeblich sind die geplante Darstellung im Spiel und die Lesbarkeit bei Zielgröße, nicht die bloße Motivart. WICHTIG: Im Game Asset Studio erzeugt jeder Eintrag im Feld `items` ein eigenes Bild. Mehrere Einträge sparen daher keine Ausgaben. Für ein gemeinsames Sheet genau EINEN `items`-Eintrag verwenden und darin alle Rasterzellen beschreiben. Zellen mit klaren Grenzen, gleichmäßiger Größe und ausreichendem Abstand anlegen; anschließend automatisiert per `mode: grid` ausschneiden.
4. **Varianten per Bild-Bearbeitung.** Pflanzenzustände (welk, Brand, Schimmel …) nicht neu erzeugen, sondern am gesunden Sprite editieren („Same plant, same pose, same size and outline; change only: …“). Dadurch bleibt die Silhouette gleich und Frames passen.
5. **Ein Ziel pro Prompt.** Kein „und außerdem“. Maximal ein Thema (z. B. 9 Equipment-Icons).
6. **Qualitätstor:** Jedes Ergebnis wird mit der QA-Checkliste (Abschnitt 6) bewertet; nur `approved` kommt ins Spiel (Manifest-Status). Maximal 3 Versuche pro Sheet, dann Prompt vereinfachen oder manuell korrigieren.
7. **Dokumentation:** Prompt-ID, Datum und Ergebnis im Manifest, Rohbild in `_source/`.
8. **Import:** Das Skript (Abschnitt 7) verarbeitet Einzelbilder und vorhandene Rasterzellen, entfernt nur bei expliziter Konfiguration randverbundene Chroma-Key-Hintergründe und normiert anschließend die Größe. Es entfernt keine zuverlässig erkennbaren, bereits ins Bild gerenderten Objekt- oder Kontaktschatten. Bei sichtbaren Außenschatten: Quelle verwerfen, nicht importieren.

## 4. Asset-Übersicht

Phase: **MVP** = M-Plan, **P2** = Features F1–F8, **P3** = Features F9–F16.

### 4.1 Charakter (MVP)

**Asset-Spike A1 (1 Tag):** Zwei Varianten testen und entscheiden (Ergebnis in DECISIONS.md):
- **Option A (empfohlen): Teile-Puppe.** Körperteile als getrennte Bilder (Kopf, Rumpf, Oberarm/Unterarm L/R, Oberschenkel/Unterschenkel L/R, Hände, Füße), **Haare** (4 Stile, Layer), **Kleidung** (3 Oberteile, 3 Hosen, 2 Schuhe) und Gesichtsausdrücke (3). Skalierung/Rotation in Flame ergibt Stehen/Laufen/Interagieren mit wenigen Teilen; Hautfarbe/Haarfarbe per Tint. Vorteil: Anpassbarkeit und Konsistenz (KI muss nur Einzelteile liefern).
- **Option B: Frame-Sets.** 8 Frames (Stehen 2, Laufen 4, Interagieren 2) für 3 feste Charaktervarianten (3×8 = 24 Bilder). Nachteil: Konsistenz zwischen Frames schwierig, kaum Anpassung.

| ID (Option A) | Inhalt | Anzahl |
|---|---|---|
| `char_teil_<name>` | Kopf, Rumpf, Arm-/Beinsegmente, Hände, Füße (Basis in neutralem Hellgrau für Tint) | ca. 12 |
| `char_haare_<stil>` | 4 Frisuren, ebenfalls hellgrau für Tint | 4 |
| `char_kleidung_<typ>` | Oberteile 3, Hosen 3, Schuhe 2 | 8 |
| `char_gesicht_<emotion>` | neutral, froh, besorgt | 3 |
| `portrait_spieler_<emotion>` | Dialog-Portraits | 3 |

### 4.2 Wohnung (MVP)

| ID | Inhalt |
|---|---|
| `wohnung_bg_tag`, `_abend`, `_nacht` | Wohnraum, drei Tageszeiten (alternativ 1× Tag + Farb-Overlay im Code) |
| `wohnung_zelt_geschlossen`, `_offen` | Growzelt außen und mit geöffneter Tür |
| `wohnung_zelt_innen_bg` | Zelt-Innenansicht für Pflanzenpflege (Slots für 3 Töpfe) |
| `wohnung_tablet_aus` | Tablet/Smartphone für „Lernen“ |
| `wohnung_biotonne_zu`, `_offen` | Biotonne |
| `wohnung_deko_<name>` | 4–6 Deko-Objekte (Sofa, Regal, Pflanze, Poster-Rahmen leer, Teppich) |

### 4.3 Pflanzen (MVP, fertige Gefäß-Kombinationen)

**Verbindliche Grundregel:** Pflanzenkörper werden immer ohne Topf, Untersetzer, Substrat/Medium, Boden und Kontaktschatten erzeugt. Gefäße werden dagegen als fertige Einzel-Sprites erzeugt: vier leere Gefäße und für jeden Gefäßtyp alle vier Medien als direkt eingefüllte Kombination. Es gibt keine isolierten Medium-Textur-Sprites mehr.

| Asset-Gruppe | Inhalt | Anzahl |
|---|---|---:|
| Samen und frühe Phasen | `pflanze_samen_gesund`, `pflanze_keimling_gesund`, `pflanze_saemling_gesund` | 3 |
| Vegetatives Wachstum | `pflanze_veg1_gesund`, `pflanze_veg2_gesund`, `pflanze_veg3_gesund`, `pflanze_vorbluete_gesund` – vier Größen derselben Pflanze vom Jungpflanzenstadium bis unmittelbar vor Blüteeinleitung | 4 |
| Blüte | `pflanze_bluete1_gesund`, `pflanze_bluete2_gesund`, `pflanze_bluete3_gesund` – Hauptstamm und getrennte tragende Seitentriebe bleiben sichtbar; einzelne Bud-/Cola-Strukturen sitzen direkt an den Triebspitzen | 3 |
| Erntereife | `pflanze_erntereif_gesund` – reife, verdichtete Colas mit dezent bernsteinfarbenen Pistillen | 1 |
| Vegetative Mangel-/Krankheitszustände | `pflanze_veg2_<zustand>` | 6 |
| Blüte-Mangel-/Krankheitszustände | `pflanze_bluete2_<zustand>` | 6 |
| Leere Gefäße | `pflanze_topf_kunststoff_klein`, `pflanze_topf_kunststoff_gross`, `pflanze_topf_stoff_klein`, `pflanze_topf_stoff_gross` | 4 |
| Gefäße mit Medium | Je Gefäßtyp je eine fertige Variante mit `erde`, `kokos`, `tonkugeln`, `perlit_erde`; IDs nach Muster `pflanze_topf_<typ>_<medium>` | 16 |
| Nachernte-Props | `ernte_trocknung_haengend`, `ernte_glas_leer`, `ernte_glas_voll`, `ernte_trockennetz_rahmen` | 4 |

**Zustände:** Für jede der beiden Referenzphasen `veg2` und `bluete2` gibt es dieselben sechs Zustände: `welk`, `ueberwaessert`, `mangel`, `brand`, `hitze`, `schimmel`. Alle Varianten werden aus dem passenden gesunden Sprite bearbeitet. Stamm, Seitenäste, Kamera, Größe und Basispunkt bleiben stabil; nur das definierte Symptom verändert sich. Bei Blüte-Zuständen bleiben die einzelnen Colas und Pistillen erhalten; nur Schimmel darf einzelne Bud-Oberflächen gezielt verändern.

**Botanik und Lesbarkeit:** Cannabis-Blätter sind handförmig/palmat mit schmalen, gezähnten Einzelblättchen. Der zentrale Hauptstamm muss vom Pflanzenansatz bis zur Spitze lesbar bleiben. Seitentriebe müssen getrennt sein und erkennbare Zwischenräume haben. Blütenstände müssen als einzelne längliche, dichte Bud-/Cola-Stränge direkt an Haupt- und Seitentrieben erkennbar sein. Keine roten Zierblüten und keine undifferenzierte runde Buschkrone.

**Gefäß-Auswahl im Spiel:** Pro Gefäßtyp stehen das leere Gefäß und vier fertige Füllvarianten bereit. Die 16 Kombinationen decken Kunststoff/Stoff × klein/groß × Erde/Kokos/Tonkugeln/Perlit-Erde vollständig ab. Medium liegt sichtbar innerhalb des Topfrands; es gibt keine separate Medium-Fläche, kein Laufzeit-Clipping und keine nachträgliche Skalierung einzelner Texturen.

**Render-Reihenfolge:** ausgewähltes leeres oder gefülltes Gefäß-Sprite → Pflanzenkörper. Der Pflanzenkörper bleibt unabhängig und wird je nach Wachstumsphase skaliert. Alle Bestandteile verwenden dieselbe 3/4-Kameraperspektive und denselben Comic-Stil. Die vier vegetativen Stufen behalten einen gemeinsamen Basispunkt, damit das Wachstum im Spiel ohne Positionssprung animiert werden kann. Nur freigestellte RGBA-PNGs ohne Außenhintergrundschatten kommen in den Laufzeitordner.

### 4.4 Equipment und Shop-Items (MVP)

`shop_item_<name>`: zelt, lampe_led, abluft, akf, umluft, thermohygro, zeitschaltuhr, zeltschloss, topf_klein, topf_gross, erde, giesskanne, duenger_wuchs, duenger_bluete, schere, trockennetz, glas, waage, box_abschliessbar, samen_packung_regulaer, samen_packung_feminisiert, samen_packung_auto (zusammen ca. 22). Shop-Ansicht und In-Game-Ansicht sind getrennte Asset-Rollen; nicht jedes Produkt kann mit demselben Sprite glaubwürdig beide Rollen erfüllen.

**Verbindliche Varianten- und Animationsplanung für Equipment (MVP):**

Der MVP bekommt nur Animationen, die für die Kerninteraktion sichtbar etwas bringen:
- **LED-Lampe:** zwei deckungsgleiche In-Game-Zustände AUS/EIN. Gleiche Kamera, Canvas-Größe, Silhouette und Position; nur die aktive Lichtfläche ändert sich. Ein zusätzlicher Glow wird – falls gewünscht – als einfacher Laufzeit-Effekt umgesetzt, nicht in den Sprite-Schatten eingebrannt.
- **Umluftventilator:** 6–8 gleichmäßige Rotorframes. Die Abspielgeschwindigkeit bildet die gewählte Drehzahl ab; Stufe 0 stoppt die Animation. Das Gehäuse bleibt stehen. Eine separate Schwenkanimation ist kein MVP-Muss.
- **Alle übrigen MVP-Equipment-Assets:** zunächst statisch. Keine vorsorglichen Frame-Serien oder Zustandsbilder ohne konkrete, sichtbare Gameplay-Anforderung.

**Perspektiven/Formvarianten werden pro Gegenstand begründet – nicht pauschal vervielfacht:**

| Gegenstand | MVP-Ansichten/Formen | Begründung |
|---|---|---|
| LED-Lampe | Shop-Produktansicht + montierte In-Game-Ansicht | Die Shop-Ansicht soll das Produkt verständlich zeigen; im Zelt muss die Montageperspektive stimmen. Die zwei EIN/AUS-Frames gelten nur für die In-Game-Ansicht. |
| Abluftventilator | Shop-Ansicht; In-Game-Ansicht nur dann separat, wenn die Montageperspektive nicht passt | Kein Animationsset im MVP, sofern kein sichtbarer Rotor gebraucht wird. |
| Aktivkohlefilter | Shop-Ansicht; bei Bedarf eine passende montierte Ansicht | Anschlüsse und Schlauchverbindung müssen im Zelt plausibel sein. |
| Umluftventilator | Shop-Produktansicht + montierte In-Game-Ansicht | Clip-/Wand-/Stangenmontage ist eine andere Darstellung. Rotorframes gehören nur zur In-Game-Ansicht. |
| Flexschlauch | Shop-Ansicht (z. B. gerollt) + benötigte Einbauform(en) | Gerollte Ware ist nicht als installierter Schlauchverlauf verwendbar. Nur tatsächlich benötigte Verläufe anlegen. |
| Thermo-Hygrometer | Shop-Ansicht + montierte In-Game-Ansicht, falls Perspektive/Größe abweichen | Messwerte werden dynamisch als UI-Overlay gerendert; sie werden nicht in die Textur geschrieben. |
| Zeitschaltuhr | Eine Shop-Ansicht; In-Game-Sprite nur falls im Szenenbild sichtbar und abweichend | Schaltlogik/Anzeige möglichst über UI statt zusätzliche Bildzustände. |
| Zeltschloss | Eine Ansicht; zweite nur wenn die sichtbare Interaktion „offen/geschlossen“ sie erfordert | Keine vorsorglichen Varianten. |
| Stromkabel | Shop-Ansicht (aufgerollt) + tatsächlich benötigter Anschluss-/Verlauf im Zelt | Keine beliebige Sammlung von Längen; nur die im MVP verwendete Verlegung abbilden. |

Ein Shop-Sprite darf für die In-Game-Ansicht wiederverwendet werden, wenn Perspektive, Maßstab, Silhouette und Montage plausibel übereinstimmen. Bei Schläuchen und Kabeln ist eine passende Form wichtiger als künstlich viele Drehwinkel.

**Einheitliche Ablage, Produkt-IDs und Dateinamen:**

- Quell-Master: `assets/source/generated/equipment/<product_id>/`
- Freigegebene Laufzeit-Sprites: `assets/sprites/equipment/<product_id>/`
- Statische Produkt-/Einbauansicht: `equip_<product_id>_shop.png` und `equip_<product_id>_ingame.png`
- Schaltzustände: `equip_<product_id>_state_off.png`, `equip_<product_id>_state_on.png`
- Animationsframes: `equip_<product_id>_anim_01.png` … `_08.png`
- `product_id` ist eindeutig, kleingeschrieben, ASCII, snake_case und bleibt stabil. Keine Dateinamen mit wechselnden Anzeigenamen, Preisen oder Hersteller-Marketingnamen.
- Quelldateien und Laufzeitdateien bleiben getrennt. Nur freigegebene, geprüfte Laufzeitdateien werden importiert; keine losen Dateien direkt in Sammelordnern ablegen.


**QA- und Konsistenzregeln für Varianten:**
- Alle Zustands-/Animationsframes eines Sets haben identische Canvas-Größe, Pivot-/Ankerposition, Perspektive und Objekt-Skalierung.
- Nur das beabsichtigte Merkmal ändert sich. Gehäuse, Anschlüsse, Montage und Außenkontur bleiben stabil.
- Keine Animation durch Rotation des gesamten Ventilator-Sprites, wenn dadurch Gehäuse oder Halterung mitrotieren würden.
- Keine zusätzlichen Perspektiven, Formen oder Animationen erstellen, solange sie keinen klaren Zweck im MVP oder finalen Shop erfüllen.
### 4.5 Growshop (MVP)

| ID | Inhalt |
|---|---|
| `shop_bg_innen` | Ladeninnenraum mit Regalen (Hotspots für 7 Kategorien) |
| `shop_theke` | Theke |
| `shop_kategorie_<name>` | 7 Kategorie-Icons (genetik, substrat, licht, klima, bewaesserung, naehrstoffe, ernte) |
| `shop_npc_<emotion>` | Verkäufer-Portrait (neutral, froh, überrascht) |
| `shop_samenbank_<id>` | 3 **fiktive** Samenbank-Logos (nur Symbole, kein Text) |

P2: `shop_mutterraum_bg`, `shop_klon_schneiden_<frame>` (Mutterpflanzenraum mit Schneide-Animation, 4–6 Frames), `shop_baumarkt_bg`.

### 4.6 UI (MVP)

Mit Material Icons beginnen, nur eigene Icons für Spielspezifisches: `ui_icon_wasser`, `ui_icon_naehrstoffe`, `ui_icon_licht`, `ui_icon_temperatur`, `ui_icon_luftfeuchte`, `ui_icon_gesundheit`, `ui_icon_stress`, `ui_icon_coin`, `ui_icon_pruefung`, `ui_icon_tagebuch`, `ui_icon_sterne` (voll/leer) (ca. 13). Rahmen/Buttons per Flutter-Widgets (kein Asset nötig).

### 4.7 Kurse und Lernen (MVP)

`kurs_cover_indoor_basics`, `kurs_teil_<1..7>_icon`, `kurs_stempel_bestanden`, `kurs_abzeichen_<name>` (je Kursteil-Abzeichen, optional). (ca. 10)

### 4.8 Job und Entsorgung (MVP)

`job_lager_bg`, `job_lager_prop_<name>` (3), `entsorgung_biotonne_offen`, `entsorgung_garten_sack`, `entsorgung_zerkleinern_icon` (ca. 7).

### 4.9 Store-Marketing (vor Release)

`app_icon` (1024×1024, ohne Text, neutral, kein Blatt-Klischee), Feature Graphic 1024×500, Screenshots aus der App (ohne Konsum/Verkauf).

### 4.10 Phase 2/3 (Auswahl)

| Bereich | Assets (Größenordnung) |
|---|---|
| Outdoor | Balkon/Garten-Szene, Wetter-Overlays (Regen, Sonne, Nacht), Outdoor-Pflanzen, Sichtschutz/Zaun, Pflanzsäcke (ca. 25) |
| Jobs | 4–5 Job-Szenen + Props (je 3–4) (ca. 25) |
| Tablet-UI (GrowTube/Podcast) | Tablet-Rahmen, Listen-Cover (generisch), Player-Icons (ca. 12) |
| Seminare/Controller | Softbags, Tropfsystem, Netz (Scrog), Controller-Gerät (ca. 10) |
| Charakter erweitert | weitere Kleidung/Haare, Aktionsposen (ca. 40) |
| Illegaler Pfad (nur Flavor `full`) | Freunde-Szene (abstrakt), Polizei-/Amts-Szenen, Anwalt, Knast-Szene (ca. 12) |
| Endziel | Hersteller-Anlage (Gewächshaus-Halle, tausende Pflanzen), Angebotsbrief, Endszene (ca. 8) |
| Sortenbuch | Kartenrahmen, Sterne, Silhouetten je Wuchsform (ca. 15) |

**Gesamtmenge MVP:** ca. 140 Laufzeit-Sprites; durch sinnvolle Sheets deutlich weniger Bildgenerierungen. Ein Sheet zählt als eine Ausgabe, sofern es als ein einzelner Bildauftrag erzeugt wird.

## 5. Prompt-Vorlagen (Englisch für beste Ergebnisse)

Jede Vorlage beginnt mit der **Stilbibel (Abschnitt 2)**. Platzhalter in `[…]`.

**T1 – Pflanzen-Master ohne Topf**

```
[STYLE BIBLE]
Create a same-plant cannabis sprite sheet in distinct growth stages. Plant body only:
no pot, container, substrate, soil, roots-in-soil, ground, floor or cast shadow.
Preserve one clearly visible central main stem and separated lateral stems with open gaps.
Cannabis leaf anatomy must be unmistakable: palmate compound leaves with narrow serrated leaflets.
For flowering stages, attach separate elongated cannabis bud/cola clusters directly to the ends
of the main stem and each lateral stem; show fine cream-white pistils, no red ornamental flowers.
All cells equal size, same camera, base anchor and line weight. Use a real alpha channel when
available. If a chroma background is needed, run the real-image color test before importing.
No text, labels or watermark.
```

**T2 – Pflanzenzustand aus Referenz**

```
[STYLE BIBLE]
Use the approved healthy pot-free plant sprite as the exact reference. Preserve the same
central stem, branch positions, leaf anatomy, camera, scale, canvas, outline and base anchor.
Change only the specified symptom, with clear, botanically plausible visual cues:
[wilting: leaves visibly droop; overwatering: heavy droop and slightly darker foliage;
nutrient deficiency: distinct interveinal paling or yellowing on older/lower leaves;
nutrient burn: crisp brown tips and margins only; heat stress: upward-curled leaf edges;
mold: localized grey-white fuzzy growth on selected affected tissue].
Keep healthy parts green and unchanged. Do not invent extra branches, buds, flowers, pots,
soil or background objects. Use a real alpha channel when available; otherwise test the
actual rendered background color before pipeline import. No text or labels.
```

**T3 – Equipment-Icon-Sheet (3×3)**
```
[STYLE BIBLE]
Create a 3x3 grid of simple game item icons, each centered in its own cell with equal size and generous spacing, all in the same style and angle:
[1 grow tent, 2 LED grow lamp, 3 inline exhaust fan, 4 carbon filter, 5 clip-on fan, 6 thermometer-hygrometer,
7 timer plug, 8 watering can, 9 plant pot]. Generic unbranded objects, no logos, no text.
Transparent background with a real alpha channel; no checkerboard pattern.
```

**T4 – Innenraum-Hintergrund**
```
[STYLE BIBLE]
Landscape 16:9 background illustration of a cozy small apartment living room in cross-section view, a free spot on the wall/floor area for a
grow tent, window on the left showing [daylight / dusk / night], simple furniture, readable empty floor area in the lower middle,
no characters, no text, no logos. Compose the room horizontally for a 1920×1080 game viewport; keep the tent, window and furniture
fully readable and leave enough uncluttered space for the HUD and touch interaction overlays.
```

**T5 – Charakter-Teile-Sheet (Option A)**
```
[STYLE BIBLE]
Create a paper-doll cut-out sheet for a friendly adult cartoon character (neutral light-gray skin tone for later tinting,
simple rounded proportions). Separate body parts arranged on a grid with space between them, no overlaps:
head with neutral face (no hair), torso, upper arm, lower arm, hand, upper leg, lower leg, foot (left and right variants where they differ).
Front/side view consistent, joints designed to overlap smoothly. Transparent background with a real alpha channel; no checkerboard pattern, no text.
```

**T6 – Portrait-Emotionen**
```
[STYLE BIBLE]
Use the attached character as exact reference. Create 3 head-and-shoulder portrait variants in one row:
neutral, happy, worried. Same outfit, same outline, same proportions. Transparent background with a real alpha channel; no checkerboard pattern.
```

**T7 – UI-Icon-Sheet**
```
[STYLE BIBLE]
Create a sheet of 12 small, very simple game UI icons in a 4x3 grid: water drop, nutrient bottle, sun/lamp, thermometer, humidity droplets,
heart (health), stress lightning bolt, coin, exam checklist, journal book, star (filled), star (empty). Thick outlines, readable at 64 px,
same style, no text. Transparent background with a real alpha channel; no checkerboard pattern.
```

**T8 – Szene Klon-Schneiden (P2)**
```
[STYLE BIBLE]
Use the attached shopkeeper reference. A mother-plant room with 3 large bushy mother plants under lamps; the shopkeeper cuts a small cutting from
a branch with scissors. Create 4 sequential animation frames in a 2x2 grid, same camera and same background in every frame, only the hand/scissors and
the cutting change. No text.
```

## 6. QA-Checkliste (vor jeder Freigabe)

**Allgemein**
- [ ] Stil passt zur Stilbibel (Linienstärke, Palette, Schattenton, Lichtrichtung)
- [ ] Keine Texte, Buchstaben, Logos, Marken, Wasserzeichen
- [ ] Gleiche Perspektive/Skalierung im Set; nichts am Rand abgeschnitten
- [ ] Saubere Alpha-Kanten, keine Löcher im Objekt und keine abgeschnittenen Bildteile
- [ ] Keine verzerrten Hände/Finger, keine doppelten/fehlenden Teile, Symmetrie plausibel
- [ ] Inhalte sind jugendschutz- und store-konform (keine Rauchwolken, Joints, Konsumszenen, Verkaufsszenen)

**Pflanzen (Cannabis-Anatomie)**
- [ ] Fingerblätter (handförmig zusammengesetzt) mit ungerader Anzahl gesägter Teilblätter (3/5/7/9)
- [ ] Keimlinge: zwei runde Keimblätter, danach einzelne Blätter, später Fächerblätter
- [ ] In der Wachstumsphase gegenständige Blätter, in der Blüte dichtere Blütenstände mit Pistillen
- [ ] Zustandssprites verändern **nur** den Zustand, nicht Silhouette/Pose/Topf
- [ ] Skalierung zwischen Phasen plausibel (Sämling klein, Blüte groß)

**Equipment**
- [ ] Gegenstände klar erkennbar (Lüfter vs. Filter), generisch, ohne Hersteller

**Hintergründe**
- [ ] Safe Area frei, Ränder dehnbar, Tageszeitvarianten gleiche Geometrie

Bei Fehlschlag: Prompt vereinfachen, weniger Objekte, Referenz erneut hochladen; sonst manuell korrigieren oder neu zeichnen lassen.

## 7. Verarbeitungs-Pipeline (mit optionaler Hintergrundentfernung)

Der Import-Workflow liegt unter `.github/workflows/import-game-assets.yml`. Unveränderte Original-PNGs bleiben unter `assets/source/generated/`. `tool/assets/process.py` kann vorhandene Alpha-Transparenz übernehmen oder bei ausdrücklich konfigurierten Quellen vor dem Zuschnitt einen Chroma-Key-Hintergrund entfernen.

### 7.1 Transparenz und Chroma-Key

- Bereits vorhandene Alpha-Transparenz wird unverändert übernommen; Alpha-Kanten werden beim Skalieren interpoliert.
- Opaque Quellen werden standardmäßig abgelehnt. Eine Hintergrundfarbe wird nur entfernt, wenn die jeweilige Quelle in `assets/processing.json` explizit `background_removal` konfiguriert hat.
- Der Chroma-Key vergleicht normalisierte Farbkanal-Verhältnisse statt nur einen exakten RGB-Wert. Dadurch können auch abgedunkelte, farblich passende Schatten erkannt werden.
- Entfernt werden nur passende Pixel, die mit dem Bildrand verbunden sind. Eingeschlossene gleichfarbige Details im Objekt bleiben erhalten.
- Die Quell-Masterdatei bleibt unverändert; die Freistellung landet im verarbeiteten Sprite.
- Die Testquelle `thermo_hygrometer_background_removal_test` hat im generierten Bild den gemessenen Hintergrundfarbton RGB `(236, 19, 145)`, nicht den im Prompt verlangten Wert `#FF00FF`. Die Konfiguration und QA prüfen den resultierenden Alpha-Kanal.

### 7.2 Master-Sheets trennen

Der Processor schneidet Rasterzellen in Leserichtung links→rechts und oben→unten aus. Die Rasterdefinitionen und Dateinamen stehen in `assets/processing.json`.

| Master-Sheet | Raster | Ausgabe |
|---|---:|---:|
| Pflanzen-Wachstumsphasen | 1 × 5 | 5 Pflanzensprites |
| Core-Equipment | 3 × 3 | 9 Equipment-Sprites |
| Grow-Zubehör | 3 × 3 | 9 Zubehör-Sprites |
| Status-Icons | 3 × 4 | 12 UI-Icons |

Die Zeltvarianten sind Einzelbilder. Einzelbilder und Rasterzellen werden auf PNG-Quadrate normiert; vorhandene Quelltransparenz bleibt erhalten. Die fünf Pflanzenzellen werden mit einer gemeinsamen Skalierung normiert. Für einzelne Motive kann `content_scale` (Werte größer 0 bis maximal 1) in `assets/processing.json` gesetzt werden. Damit bleibt die PNG-Canvas-Größe gleich, aber das sichtbare Objekt wird innerhalb der transparenten Fläche gezielt kleiner gesetzt. Standard ist `1.0`; es wird nur nach Sichtprüfung für tatsächlich überdimensionierte Einzelmotive reduziert.

### 7.3 QA und Freigabe

- Für jede Gruppe wird ein beschrifteter Kontaktbogen als GitHub-Actions-Artefakt `growcrafter-asset-qa` für 14 Tage bereitgestellt.
- Jede erzeugte Datei bleibt zunächst `status: draft`; kein Asset wird automatisch freigegeben.
- Original-Master bleiben als Archiv und zur erneuten Rasterteilung erhalten. Sie werden nicht in das Spiel eingebunden.
- Vor der Freigabe ist zu prüfen, ob die Quelldatei echte Transparenz besitzt und ob Zuschnitt, Kanten und Objektvollständigkeit stimmen.

### 7.4 Tests und Ausführung

Der Workflow führt vor dem Zuschnitt `python -m unittest discover -s tool/assets -p 'test_*.py' -v` aus. Die Tests prüfen Rasterteilung, Erhalt opaker Pixel, vorhandene Alpha-Transparenz, Chroma-Key-Freistellung einschließlich abgedunkelter Schatten, Erhalt eingeschlossener Objektpixel, unveränderte Quell-Master, Normierung und Manifest-Ausgaben.

**A1 Asset-Spike Charakter** (siehe 4.1), Entscheidung in DECISIONS.md.
**A2 Asset-Check in `tool/check.dart`:** Namensschema, Manifest-Konsistenz, Alpha-Kanal vorhanden, keine unerwünschten opaken Hintergrundflächen bei Sprite-Assets, maximale Dateigröße (z. B. 500 KB pro Sprite).
**A3 Atlas-Erzeugung:** Sprites zu Atlanten bündeln (Flame-kompatibel) für Pflanzen, UI, Items (Speicher/Performance).

## 8. Platzhalter-Strategie

- Der Agent erzeugt für **jedes** benötigte Asset sofort ein Platzhalter-PNG nach Namensschema (farbige Fläche mit Dateiname als Text, Größe wie Ziel) und setzt im Manifest `status: placeholder`.
- Echte Assets ersetzen Dateien 1:1 (gleicher Name); Code ändert sich nicht.
- Commit-Hinweis bei Platzhaltern: `[M9] M9.2: Wohnung (Platzhalter-Assets für pflanze_*)`.

## 9. Empfohlene Reihenfolge

1. Stilbibel testen: ein Pflanzen-Master (T1) und ein Zelt, Entscheidung „Look passt“.
2. A1 Charakter-Spike (T5/T6), Option festlegen.
3. Pflanzen (T1, T2) komplett → größter Spielwert.
4. Equipment-Icons (T3) und UI-Icons (T7).
5. Hintergründe (T4): Wohnung (3 Zeiten), Growshop.
6. Rest MVP (Job, Entsorgung, Kurs-Icons), App-Icon.
7. Phase 2/3 nach den jeweiligen Features.

## 10. Audio und Fonts (kurz)

- SFX/Musik nur aus Quellen mit kommerziell erlaubter Lizenz (bevorzugt CC0), jede Quelle und Lizenz in `docs/licenses.md`.
- Importierte CC0-SFX-Kandidaten liegen in `assets/audio/sfx/`; Dateiliste, Zweck und technische Metadaten: `assets/audio/README.md`. Sie sind noch nicht final mix-freigegeben.
- MVP-SFX-Abdeckung: UI-Klick, Bestätigen, Abbrechen, Fehler, Popup/Menu, Level-up/Kursabschluss und mechanische Interaktion. Wasser-/Gießgeräusche sind als CC0-Kandidaten importiert; Growroom-Lüfter-Ambience wird im MVP bewusst weggelassen; die Musik wird separat als Eigenproduktion geführt.
- Musikrichtung: Deep House / Dub Techno / Slow House, ruhig und smooth, bevorzugt 95–110 BPM, warmer Subbass, zurückhaltender Kick und Percussion, Dub-Chords mit Delay/Echo, analoge Pads, instrumental ohne Vocals oder harte Drops. Ziel: 3–5 Minuten, sauberer Loop.
- Ein eigener, prozedural erzeugter Instrumental-Track (100 BPM, 3:50 min, Dm9–Bbmaj7–Fmaj9–Cadd9, ohne externe Samples) wird unter `assets/audio/music/` abgelegt; reproduzierbare Generierung: `tools/audio/generate_growcrafter_music.py`. Er bleibt bis zur Hör- und Loop-Abnahme ein Kandidat.
- Musik und SFX müssen getrennt abschaltbar sein. Musik leise unter dem Gameplay; UI-Sounds nicht bei jeder wiederholten Animation erneut auslösen.
- Vor Integration: auf Smartphone-Lautsprechern und Kopfhörern abhören, Lautheit angleichen, Loop-Naht prüfen, Lifecycle/Pause/Resume testen.
- Fonts: lizenzfreie Schrift (z. B. OFL), mit guter Lesbarkeit auch in kleinen Größen.

## 11. Alternativen, falls ChatGPT nicht reicht

- Kontingentgrenzen: Generierungen über mehrere Tage verteilen, Sheets verwenden.
- Konsistenz schlecht: Prompt auf weniger Objekte reduzieren, mehr Referenzbilder, Pflanzenzustände per Bearbeitung statt Neu-Erzeugung.
- Weiterhin schlecht: Einzelne Kernassets (Charakter, Pflanzen) von einer Illustratorin/einem Illustrator anfertigen lassen und den Rest per KI ergänzen (Stilvorlage = freigegebene Master).
- Rechtlich: KI-Bilder sind in der Regel nicht urheberrechtlich geschützt (siehe COMPLIANCE §4); eigene Nachbearbeitung und Zusammenstellung dokumentieren.


## 9. Verworfenes Material

- `grow_supplies_master_sheet` (3×3, 07.12.2026) wurde wegen sichtbarer, in die Bildpixel eingebrannter Außenschatten verworfen und aus Manifest, Downloadliste und Repository-Quelle entfernt. Die enthaltenen Objekte werden nicht als Runtime-Sprites verwendet.
