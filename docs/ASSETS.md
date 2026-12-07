# ASSETS.md – Assets, Generierung mit ChatGPT, Qualitätssicherung

Stand 07.12.2026 · Ziel: konsistenter 2D-Comic-Stil, keine Highend-Grafik, Fehler in Bildern minimieren, Ergebnisse reproduzierbar.

## 1. Grundlagen

| Punkt | Festlegung |
|---|---|
| Format | PNG mit Alpha, sRGB, keine eingebetteten Profile |
| Referenz-Canvas | **1080×1920 (Hochformat)** ❓ (bei Querformat-Entscheidung anpassen) |
| Hintergründe | in ChatGPT als 1024×1536 (2:3) erzeugen, Wichtiges in die mittlere „Safe Area“, oben/unten dehnbare Randzonen (Wand/Boden), im Spiel per Skalierung/Fortsetzung gefüllt |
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

**Hintergrund für freigestellte Objekte:** Immer `solid flat magenta background #FF00FF, no shadow on the background, object fully inside the frame with margin` verlangen. ChatGPT liefert meist keine echte Transparenz (Schachbrett-Muster sind echte Pixel, keine Transparenz). Magenta wird per Skript entfernt (Abschnitt 7). Bei pinken/magentafarbenen Objekten (z. B. Blüten-Details) vorher Hintergrundfarbe auf `#00B7FF` wechseln und Skript-Parameter anpassen.

## 3. Workflow mit ChatGPT (damit Ergebnisse konsistent und fehlerarm werden)

1. **Ein Projekt, ein Stil.** Lege in ChatGPT ein „Projekt“ (oder eine feste Konversation) an und hinterlege die Stilbibel als Anweisung. Beginne jede Session mit dem Hochladen von 1–2 freigegebenen Referenzbildern („Master Sheets“).
2. **Master Sheets zuerst.** Erzeuge je Kategorie zuerst ein *Master Sheet* (z. B. Pflanze Phase „veg2 gesund“, Zelt, Charakter-Referenz) und gib es frei. Alle weiteren Bilder werden **aus dem Master abgeleitet** („Use the attached image as exact style and proportion reference“).
3. **Sheets statt Einzelbilder.** Mehrere Objekte pro Bild (3×3 oder 2×4 Raster), gleiche Größe, genug Abstand. Spart Kontingent (das Gratis-Kontingent für Bilder ist begrenzt und ändert sich, Limits vorab prüfen) und hält den Stil gleich.
4. **Varianten per Bild-Bearbeitung.** Pflanzenzustände (welk, Brand, Schimmel …) nicht neu erzeugen, sondern am gesunden Sprite editieren („Same plant, same pose, same size and outline; change only: …“). Dadurch bleibt die Silhouette gleich und Frames passen.
5. **Ein Ziel pro Prompt.** Kein „und außerdem“. Maximal ein Thema (z. B. 9 Equipment-Icons).
6. **Qualitätstor:** Jedes Ergebnis wird mit der QA-Checkliste (Abschnitt 6) bewertet; nur `approved` kommt ins Spiel (Manifest-Status). Maximal 3 Versuche pro Sheet, dann Prompt vereinfachen oder manuell korrigieren.
7. **Dokumentation:** Prompt-ID, Datum und Ergebnis im Manifest, Rohbild in `_source/`.
8. **Automatik:** Skript (Abschnitt 7) schneidet aus, entfernt Hintergrund, normiert Größe und prüft Kanten.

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

### 4.3 Pflanzen (MVP, größter Posten)

Alle Sprites im selben Topf (Referenzgröße), gleiche Kameraperspektive, gleiche Linienstärke.

| ID | Inhalt | Anzahl |
|---|---|---|
| `pflanze_<phase>_gesund` | Phasen: `samen`, `keimling`, `saemling`, `veg1`, `veg2`, `vorbluete`, `bluete1`, `bluete2`, `bluete3`, `erntereif` | 10 |
| `pflanze_veg2_<zustand>`, `pflanze_bluete2_<zustand>` | Zustände: `welk`, `ueberwaessert`, `mangel`, `brand`, `hitze`, `schimmel` (je 2 Phasen) | 12 |
| `pflanze_tot_<phase>` | tote Pflanze (veg, bluete) | 2 |
| `ernte_trocknung_haengend`, `ernte_glas_leer`, `ernte_glas_voll`, `ernte_trockennetz` | Nachernte | 4 |
| `pflanze_topf_<variante>` | Töpfe (Plastik, Stoff) | 2 |

Spätere Varianten (P2): Auto-Wuchsform (kompakt), Sativa-Wuchsform (hoch), Indica-Wuchsform (buschig); Stecklinge (`steckling_<zustand>`), Mutterpflanze, Männchen (F5), Schädlinge (F13).

### 4.4 Equipment und Shop-Items (MVP)

`shop_item_<name>`: zelt, lampe_led, abluft, akf, umluft, thermohygro, zeitschaltuhr, zeltschloss, topf_klein, topf_gross, erde, giesskanne, duenger_wuchs, duenger_bluete, schere, trockennetz, glas, waage, box_abschliessbar, samen_packung_regulaer, samen_packung_feminisiert, samen_packung_auto (zusammen ca. 22). In-Zelt-Sprites (`equip_<name>_ingame`) für Lampe, Lüfter, AKF, Umluft, Thermohygro (5).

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

`job_lager_bg`, `job_lager_prop_<name>` (3), `entsorgung_biotonne_offen`, `entsorgung_sack`, `entsorgung_zerkleinern_icon` (ca. 7).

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

**Gesamtmenge MVP:** ca. 140 Einzelbilder, entspricht rund 25–35 ChatGPT-Generierungen (Sheets) plus Nacharbeit.

## 5. Prompt-Vorlagen (Englisch für beste Ergebnisse)

Jede Vorlage beginnt mit der **Stilbibel (Abschnitt 2)**. Platzhalter in `[…]`.

**T1 – Pflanzen-Phasen-Sheet (Master)**
```
[STYLE BIBLE]
Create a sprite sheet of ONE cannabis seedling-to-harvest plant in 5 growth stages shown side by side,
all planted in the SAME simple terracotta pot, same camera angle (front view), same pot size,
stage heights scaled realistically relative to each other. Stages from left to right: [seedling, early vegetative,
late vegetative, early flowering, late flowering with swollen buds]. Cannabis leaf anatomy: palmate compound leaves,
odd number of serrated leaflets (3, 5, 7 or 9), opposite leaf pairs on the stem during vegetation, thin white pistils on flower buds.
Solid flat magenta background #FF00FF, no shadow on the background, each stage fully inside its own cell with margin,
no text, no labels.
```

**T2 – Pflanzenzustand aus Referenz**
```
[STYLE BIBLE]
Use the attached plant image as exact reference (same pose, same size, same pot, same outline).
Change ONLY the plant condition to: [wilting with drooping leaves / overwatered with drooping heavy leaves and dark soil /
nutrient deficiency with yellowing lower leaves / nutrient burn with brown crispy leaf tips / heat stress with upward curled leaf edges /
mold with grey-white fuzzy patches on buds]. Keep everything else identical.
Solid flat magenta background #FF00FF.
```

**T3 – Equipment-Icon-Sheet (3×3)**
```
[STYLE BIBLE]
Create a 3x3 grid of simple game item icons, each centered in its own cell with equal size and generous spacing, all in the same style and angle:
[1 grow tent, 2 LED grow lamp, 3 inline exhaust fan, 4 carbon filter, 5 clip-on fan, 6 thermometer-hygrometer,
7 timer plug, 8 watering can, 9 plant pot]. Generic unbranded objects, no logos, no text.
Solid flat magenta background #FF00FF.
```

**T4 – Innenraum-Hintergrund**
```
[STYLE BIBLE]
Portrait 2:3 background illustration of a cozy small apartment living room in cross-section view, a free spot on the wall/floor area for a
grow tent, window on the left showing [daylight / dusk / night], simple furniture, readable empty floor area in the lower middle,
no characters, no text, no logos. Important content inside the central area, top and bottom 15% of the image contain only plain wall
and floor so they can be extended.
```

**T5 – Charakter-Teile-Sheet (Option A)**
```
[STYLE BIBLE]
Create a paper-doll cut-out sheet for a friendly adult cartoon character (neutral light-gray skin tone for later tinting,
simple rounded proportions). Separate body parts arranged on a grid with space between them, no overlaps:
head with neutral face (no hair), torso, upper arm, lower arm, hand, upper leg, lower leg, foot (left and right variants where they differ).
Front/side view consistent, joints designed to overlap smoothly. Solid flat magenta background #FF00FF, no text.
```

**T6 – Portrait-Emotionen**
```
[STYLE BIBLE]
Use the attached character as exact reference. Create 3 head-and-shoulder portrait variants in one row:
neutral, happy, worried. Same outfit, same outline, same proportions. Solid flat magenta background #FF00FF.
```

**T7 – UI-Icon-Sheet**
```
[STYLE BIBLE]
Create a sheet of 12 small, very simple game UI icons in a 4x3 grid: water drop, nutrient bottle, sun/lamp, thermometer, humidity droplets,
heart (health), stress lightning bolt, coin, exam checklist, journal book, star (filled), star (empty). Thick outlines, readable at 64 px,
same style, no text. Solid flat magenta background #FF00FF.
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
- [ ] Sauberer Rand nach Freistellung (kein Magenta-Saum), keine Löcher im Objekt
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

## 7. Verarbeitungs-Pipeline (implementiert)

Der Import läuft über `.github/workflows/import-game-assets.yml`. Die Original-PNGs werden unverändert unter `assets/source/generated/` archiviert. Anschließend verarbeitet `tool/assets/process.py` die Master-Sheets. Die Raster und Dateinamen stehen zentral in `assets/processing.json`.

### 7.1 Hintergrund entfernen

Die Generierungen halten sich nicht immer an die im Prompt gewünschte Magenta-Farbe. Die aktuelle Verarbeitung erkennt deshalb **pro Einzelbild bzw. Rasterzelle** die dominanten, flächigen Hintergrundfarben automatisch (z. B. Mintgrün, Hellgrün, Rosa oder Beige).

- Entfernt werden große, gleichmäßige Farbflächen, die bis an den äußeren Rand der jeweiligen Einzelbild-/Rasterzelle reichen, sowie klar rechteckige, flächige Hintergrundkarten innerhalb einer Zelle.
- Halbtransparente Antialias-Kanten werden farblich vom erkannten Hintergrund entmischt, damit kein sichtbarer Farbsaum bleibt.
- Die Erkennung arbeitet auf einzelnen Rasterzellen. Ein Hintergrund in Zelle 1 kann daher eine andere Farbe haben als in Zelle 2. Eingeschlossene Farbflächen innerhalb einer Zelle werden bewusst nicht automatisch entfernt, damit keine großen Objektteile versehentlich verschwinden.
- Szene-Hintergründe werden **nicht** freigestellt. Nur einzelne Sprites und Items verwenden diese Verarbeitung.
- Eingeschlossene Farbdetails im Objekt bleiben erhalten. Bei Objekten, die selbst große Flächen in derselben Farbe wie der Hintergrund enthalten, ist weiterhin eine visuelle QA nötig.

### 7.2 Master-Sheets trennen

Die aktuellen Sheets haben definierte Raster. Der Processor schneidet jede Zelle in Leserichtung links→rechts und oben→unten aus. Das ist bei gleichmäßigen Sheets zuverlässiger als Connected Components: Ein Icon kann aus mehreren voneinander getrennten Bildteilen bestehen, die sonst fälschlich als separate Assets erkannt würden.

| Master-Sheet | Raster | Ausgabe |
|---|---:|---:|
| Pflanzen-Wachstumsphasen | 1 × 5 | 5 Pflanzensprites |
| Core-Equipment | 3 × 3 | 9 Equipment-Sprites |
| Grow-Zubehör | 3 × 3 | 9 Zubehör-Sprites |
| Status-Icons | 3 × 4 | 12 UI-Icons |

Die Zeltvarianten sind Einzelbilder und werden nur freigestellt, nicht aufgeteilt. Die einzelnen Rasterfelder werden auf transparente PNG-Quadrate normiert. Die fünf Pflanzenzellen werden mit einer gemeinsamen Skalierung normiert, damit Größenunterschiede zwischen Wachstumsphasen erhalten bleiben.

### 7.3 QA und Freigabe

- Für jede Gruppe wird ein beschrifteter Kontaktbogen erstellt und als GitHub-Actions-Artefakt `growcrafter-asset-qa` für 14 Tage bereitgestellt.
- Jede erzeugte Datei wird im Manifest einzeln eingetragen und bleibt zunächst `status: draft`.
- **Kein Asset wird automatisch freigegeben.** Erst nach Sichtprüfung (Kanten, fehlende Teile, falsche Zellzuordnung, Stil) wird der Manifest-Status manuell auf `approved` gesetzt.
- Die Original-Master bleiben unter `assets/source/generated/` erhalten, damit Zuschnitt oder Keyfarbe später ohne Neugenerierung korrigiert werden können.

### 7.4 Tests und Ausführung

Der Workflow führt vor der Verarbeitung `python -m unittest discover -s tool/assets -p 'test_*.py' -v` aus. Getestet werden Chroma-Key, Kantenentmischung, Rasterteilung, ungültige Rastergrößen und das Schreiben abgeleiteter Manifest-Einträge. Ein unerwartetes Raster oder eine leere Zelle stoppt den Import, statt fehlerhafte Sprites stillschweigend einzuchecken.

**A1 Asset-Spike Charakter** (siehe 4.1), Entscheidung in DECISIONS.md.
**A2 Asset-Check in `tool/check.dart`:** Namensschema, Manifest-Konsistenz, Alpha-Kanal vorhanden, keine Magenta-Pixel am Rand (Toleranz), maximale Dateigröße (z. B. 500 KB pro Sprite).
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

- SFX/Musik nur aus Quellen mit kommerziell erlaubter Lizenz (CC0, CC-BY mit Attribution), Liste in `docs/licenses.md`. Wenige, kurze Effekte (Wasser, Klick, Erfolg, Level-Up), leise Hintergrundmusik, immer abschaltbar.
- Fonts: lizenzfreie Schrift (z. B. OFL), mit guter Lesbarkeit auch in kleinen Größen.

## 11. Alternativen, falls ChatGPT nicht reicht

- Kontingentgrenzen: Generierungen über mehrere Tage verteilen, Sheets verwenden.
- Konsistenz schlecht: Prompt auf weniger Objekte reduzieren, mehr Referenzbilder, Pflanzenzustände per Bearbeitung statt Neu-Erzeugung.
- Weiterhin schlecht: Einzelne Kernassets (Charakter, Pflanzen) von einer Illustratorin/einem Illustrator anfertigen lassen und den Rest per KI ergänzen (Stilvorlage = freigegebene Master).
- Rechtlich: KI-Bilder sind in der Regel nicht urheberrechtlich geschützt (siehe COMPLIANCE §4); eigene Nachbearbeitung und Zusammenstellung dokumentieren.
