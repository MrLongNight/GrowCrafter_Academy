# ASSET_SPEC.md – Verbindliche Produktions-Bibel (Grafik & Gesamtplan)

**Stand:** 13.12.2026 · **Ersetzt & konsolidiert:** `ASSETS.md`, `ASSET_NAMING.md`, `ASSET-STRUCTURE-AUDIT.md`, `SCENE-GENERATION-INVENTORY-2026-12-10.md` und `STADTPARK-QA-AND-COMPLETION.md`.
**Audio-Detailreferenz:** `docs/assets/AUDIO_SPEC.md` (konsolidiert aus `AUDIO-ASSET-MATRIX.md` & `AUDIO-IMPORT-BACKLOG.md`).

> **Scope-Prinzip:** Der Asset-Katalog darf vollständig vorbereitet werden; Generierung, QA und Runtime-Integration werden jedoch strikt nach MVP-Priorität gesteuert. Das Tageslimit von 100 Generierungs-Calls ist eine Obergrenze, kein Produktionsziel. v1.1+-Assets dürfen den MVP-Laufzyklus und dessen QA nicht blockieren.

---

## 1. Stilbibel (Pflicht-Header vor JEDEN Bild-Prompt)

```text
STYLE BIBLE: 2D adult comic / cartoon game art. Bold, clean dark-brown ink outlines of
consistent medium thickness (#3B2A20). Flat cel shading with exactly one soft shadow tone,
light source from top-left. Friendly warm palette with slightly desaturated greens
(plant green #5FAE4B, dark green #3E7F3A), warm wall beige #F2D9B3, wood #B67B4B,
grow tent black #2B2B33 with silver reflective interior #C9D1D6, accent orange #F28C28,
accent blue #4C9BE8. Rounded friendly shapes, subtle humorous charm, NO photorealism,
NO heavy gradients, NO text, NO letters, NO real brands/logos, NO watermarks, NO signatures.
```

* **Stil-Anker (`game_assets/style_anchors/`):** 2–3 freigegebene Referenzbilder (1 Innenraum, 1 Charakter/Prop). Jede Session referenziert verbindlich diese Ankerbilder.
* **Store- & Jugendschutz-Compliance:** Keine Rauchwolken, keine Joints, keine Konsum- oder Verkaufsszenen, keine echten Markennamen oder geschützten Logos. Beschriftungen werden immer per Flutter/Flame gerendert (Übersetzbarkeit DE/EN).

---

## 2. Perspektiv-, Clean-Plate- & Freistell-Gesetze

1. **Ein-Punkt-Frontalperspektive für Innenräume:** Rückwände, Regale, Tische, Theken und Posterflächen stehen streng frontal/parallel zur Kamera. Vorteil: Jedes Regal- oder Wand-Overlay passt auf **jeden** freien Slot und lässt sich per `flipX` ohne Perspektivfehler spiegeln (= doppelte Vielfalt ohne Extra-Asset).
2. **Clean-Plate-Pflicht (`l1_base`):** Szenenhintergründe werden **100 % leer** von allem Beweglichen, Temporären oder Austauschbaren generiert (keine Regalware, keine Personen, keine Tiere, keine Lichtkegel, keine eingeschalteten Lampen). Fenster-/Türflächen für `l0_behind` einfarbig und klar umrahmt anlegen (leicht ausstanzbar).
3. **16:9-Safe-Area (Schutz gegen 7:4-Beschnitt):** Gemini (Nano Banana) erzeugt die hochauflösenden Roh-Sheets; unabhängig vom Quellformat müssen wichtige Elemente (Regale, Theke, Zelt-Spot, Fenster) mindestens **10 % Abstand zum linken und rechten Bildrand** halten. Die GitHub Action skaliert/croppt verzerrungsfrei auf exakt `1920×1080`.
4. **Schattenfreies Freistellen (`trans` / `crop` / `grid` / `loop`):**
   - Bevorzugt echtes transparentes PNG; alternativ flaches Vollton-Magenta (`#FF00FF`).
   - Pflichtverbot in jedem Sprite-Prompt:
     `Entire background is a completely flat, uniform solid pure magenta (#FF00FF). Strictly NO drop shadows, NO cast shadows, NO floor shadows, NO ground plane, NO grid lines, NO borders, NO boxes. The hex code #FF00FF is a color value only and must not be rendered as text. Do not render any text.`
   - **Keine Schatten-Rettung:** Eingebackene graue/schwarze Außenschatten gelten als Ausschuss (`_FAIL`) und werden nicht durch aggressives Keying „gerettet“.
   - **Automatische Eck-Messung:** Weil Generatoren oft z. B. `RGB(236, 19, 145)` statt exakt `#FF00FF` ausgeben, misst `process_game_assets.py` die tatsächliche Magenta-Key-Farbe robust am Bildrand. Ohne explizite Key-Direktive wird ausschließlich eine als Magenta erkannte Farbe automatisch entfernt; beliebige einfarbige Ecken (z. B. Grün oder Beige) werden nicht als Key interpretiert.
   - **Matte & Farbsäume:** Das Sheet wird zuerst in Zellen zerlegt; jede Zelle erhält eine eigene Matte. Harte Key-Pixel werden transparent, halbtransparente Kanten werden über die jeweils nächste sichere Motivfarbe rekonstruiert (lokale Foreground-Projektion statt globalem Maximal-Kontrast). Verdeckte Key-Farbinseln innerhalb eines Motivs werden ebenfalls entfernt; echte magentafarbene LEDs/Details müssen über `keep_magenta_regions` ausdrücklich geschützt werden.
   - **Texture-Edge-Bleed:** Unter vollständig transparenten Randpixeln wird die RGB-Farbe des nächsten sichtbaren Motivpixels bis zu 2 px erweitert, ohne den Alpha-Kanal zu verändern. Das reduziert Magenta-Säume beim Skalieren und beim Sampling durch die Game-Engine.
   - **Kein aggressives Keying:** Fehlender deklarierter Key, falsche Key-Farbe oder unerwartet leere Ergebnisse bleiben QA-Fehler/Warnungen; Toleranzen werden nicht automatisch erhöht, um mangelhafte Quellen zu erzwingen.

---

## 3. Szenen-Koordinaten und Asset-Canvas-Klassen (kein physischer Maßstab)

Szenenlayouts verwenden derzeit eine virtuelle Referenzfläche von **1920×1080 Koordinaten**. Diese Pixel definieren Positionen und relative Layoutgrößen im Renderer. Sie sind aktuell **nicht** mit Metern verknüpft.

**Wichtig zur bisherigen Dokumentation:** Die frühere Angabe „1920×1080 ≈ 3,0 m Raumhöhe“ und die Klassen-Referenzen „~2,0 m“, „~1,75 m“ usw. waren grobe Designannahmen. Es gibt dafür weder eine gemessene Szenenreferenz noch einen im Code verwendeten `pixels_per_meter`-Wert. Diese Angaben dürfen deshalb nicht zur automatischen Skalierung oder als reale Objektmaße verwendet werden. Insbesondere ist **360 px/m (1080 px ÷ 3,0 m) derzeit kein bestätigter oder implementierter Spielmaßstab**.

Die Größenklassen beschreiben ausschließlich die maximale Ausgabe-Canvas des Asset-Prozessors:

| Klasse | Maximale Ausgabe-Canvas (px) | Typische Assets | Empfohlenes Grid |
| --- | --- | --- | --- |
| `raw` | `1920×1080` | Clean Plates (`full`/`fulltrans`), Vollbild-FX (`l4`), ortsfeste `crop`-Patches | Einzelbild (`1×1`) |
| `xl` | `550×720` | Growzelt (zu/offen), große Schränke, Mutterpflanzen-Cluster | `1×1` oder `2×1` |
| `l` | `360×520` | Stehende Charaktere/NPCs, große Pflanzen | `2×1` oder `3×1` |
| `m` | `420×320` | Theke, Erdsack-Palette, Lieferkartons, Autos/Passanten (`l0`), mittelgroße Pflanzen/Töpfe | `3×2` oder `4×2` |
| `s` | `260×180` | Regalfach-Cluster, Katze, Kasse, Poster, Ventilator, Equipment-Sprites | `4×2` oder `3×3` |
| `xs` | `120×90` | Tasse, pH-/EC-Meter, Schere, Gartenzwerg, Mund-Shapes, UI-/Kurs-Icons | `4×3` oder `4×4` |

**Zwei harte Proportions-Gesetze:**
1. **Kein Größenmix im selben Sheet:** Ein Grid enthält ausschließlich Objekte derselben Größenklasse (niemals ein `xl)-Growzelt neben einer `xs)-Tasse).
2. **Dichtes Raster für kleine Objekte:** `xs)-Objekte (z. B. UI-Icons, Kleinst-Props, isolierte Münder) immer mindestens im `4×3)- oder `4×4)-Grid generieren, damit die `#3B2A20)-Outline-Stärke nach dem Herunterskalieren exakt zum Rest der Szene passt.

**Verbindlicher Maßstabsvertrag für jede Szene (auch für Gemini-Prompts):**
- Eine Größenklasse definiert ausschließlich die Ausgabe-Canvasgröße. Sie ist **kein** realer Objektmaßstab und darf nicht als Ersatz für Objektmaße verwendet werden.
- Jedes freigestellte Motiv bzw. jede Grid-Zelle braucht eine konkrete Maßstabsreferenz: `target_height_cm` und bei breiten/liegenden Objekten zusätzlich `target_width_cm`; alternativ einen ausdrücklich kalibrierten Pixel-Zielwert mit dokumentierter Referenz.
- Jede Szenenproduktion muss `pixels_per_meter` aus einer gemessenen Szenenreferenz ableiten und die Referenz (Objekt/Abmessung/Quelle) dokumentieren. Eine globale Näherung darf nicht stillschweigend für alle Szenen gelten.
- Gemini erhält pro Zelle/Asset die Zielmaße, Canvasmaße, Perspektive, Pivot/Bodenlinie und eine Referenzabbildung. Formulierungen wie „groß“, „XL“, „füllt ungefähr die Zelle“ oder ein Größenklassenname allein sind keine Maßstabsangabe.
- Varianten und alternative Assets, die denselben Layout-Slot belegen, müssen denselben definierten Weltmaßstab und denselben Anker verwenden. Bei Animationen teilen alle Frames dieselbe Zielgeometrie; nur die ausdrücklich animierte Form darf abweichen.
- Der Importer misst die sichtbaren Alpha-Bounds und schreibt das Motiv mit dem deklarierten Anker in die feste Ziel-Canvas. Native Pixelgröße ist Standard: niemals hochskalieren, um eine Canvas zu füllen; nur bei tatsächlichem Überlauf wird mit einem gemeinsamen, proportionalen Faktor verkleinert. Die Gemini-Generierung muss deshalb bereits mit der passenden Zielgröße erfolgen. Überläufe, fehlende Maße und Abweichungen außerhalb der Szenen-Toleranz werden als QA-Fehler gemeldet, nicht durch stilles Verkleinern passend gemacht.
- Unbekannte reale Maße bleiben als fehlende Kalibrierungsdaten markiert. Sie dürfen weder aus `size_class`, Dateinamen, bestehenden Hand-`scale)-Werten noch aus einer visuellen Schätzung erfunden werden.
---

## 4. Minimaler Integrations- & Animationsaufwand im Spiel

1. **Code-Animation schlägt Bildsequenz:**
   - Autos, Passanten, Wolken, fallende Blätter, schwingende Hängelampen → **1 statisches `trans`-Sprite**, im Spiel per Tween / Sinus bewegt.
   - Tag / Dämmerung / Nacht & Regen-Atmosphäre → **1 Clean Plate** + Farb-/Glow-Overlay auf `l4_fx_light` statt 3 separater Raum-Hintergründe.
   - LED-Lampe & Demo-Zelt → nur 2 deckungsgleiche Zustände (`off` / `on`) + optionaler Code-Glow.
2. **Micro-Loops statt Vollanimationen:**
   - `loopCxR`-Sequenzen ausschließlich bei echter Formänderung (Umluft-Propeller 6 Frames, Shop-Katze 6 Frames, Dampftasse / DWC-Eimer 4 Frames, Vogel/Schmetterling 4 Frames, Klon-Schneiden 4 Frames).
   - Maximal **4–6 Frames** bei 4–8 FPS mit zufälligen Pausen im Code.
   - `process_game_assets.py` normiert alle Frames eines `loopCxR` automatisch auf **identische Canvas-Größe mit `bottom_center`-Anker** → 0 px Hüpfen im Spiel.
3. **Schlanke Charakter-Architektur:**
   - **Spieler-Charakter (MVP):** Genau 1 fester Charakter C01 mit vollständigem freigestelltem Front-Sprite. Idle bevorzugt als Code-Tween; für den sichtbaren Laufzyklus 4–6 konsistente Frames aus derselben Referenz. Die vorhandenen modularen Rig-Sheets bleiben als spätere Erweiterung erhalten, bis Gelenke, Pivot und Perspektive vollständig kalibriert und visuell abgenommen sind. Keine m/w-Varianten oder Charaktereditor im MVP.
   - **Neben-NPCs (Growshop-Verkäufer, Nachbar, Job-Kollege):** Kein 40-Teile-Skelett-Rig! Pro Neben-NPC nur 1 stehende Basis-Pose + 2–3 einfache Zustands-/Mimik-Varianten (neutral, winkend/erklärend, sprechend 2-Frame-Loop).
4. **Dynamik & Easter Eggs mit minimalem Aufwand:**
   - Jede besuchbare Szene erhält 4–8 einfache statische Wechsel-Overlays (`on_enter_random` pro Besuch + optional `flipX`), z. B. wechselnde Regalinhalte, Lieferkartons, Poster/Tafel-Motive und den wandernden Gartenzwerg.
   - Low-Animation-Comedy-Gags (1–2 Overlays passend zu `AUDIO_SPEC.md`): Hundehaufen-Stop, Ball-trifft-Fenster (Riss-Overlay), wackelnder Mülleimerdeckel, Karton-Katze, „Bro-Science-Museum“-Glasglocke, 3-Töpfe-Bollerwagen-Passant.

---

## 5. Fachregeln für Pflanzen & Equipment

### A. Pflanzen-Lebenszyklus (`game_assets/sprites/pflanzen/`, `gefaesse/`, `ernte/`)
- **Strikte Topf-Trennung:** Pflanzenkörper werden **immer ohne Topf, Substrat, Untersetzer und Schatten** generiert. Gefäße sind eigene Layer.
- **Einheitliche Pflanzenidentität:** Alle 12 gesunden Wachstumsstufen (`00_samen` bis `11_erntereif`) + 3 Stecklingsstufen (`steckling_00` bis `02`, münden in Jungpflanze) nutzen identische Kamera, Basispunkt und wachsende Anatomie: gesägte Fingerblätter (3/5/7/9 Teilblätter), klare Haupt- und Seitenstämme, kompakte Calyx-/Pistillen-Blütencluster mit Zuckerblättern (keine Hopfen-Zapfen, keine roten Zierblüten).
- **Zustände per Edit am gesunden Master:** Die 6 vegetativen (`05_vegetativ_mittel`) und 6 Blüte-Zustände (`09_bluete_mittel`) — `welk`, `ueberwaessert`, `mangel`, `brand`, `hitze`, `schimmel` — werden per Bild-Bearbeitung direkt aus dem gesunden Master erzeugt (identische Silhouette & Position!).
- **Gefäße (`gefaesse/`):** 4 leere Töpfe (Kunststoff/Stoff × klein/groß) + 16 gefüllte Varianten (Erde, Kokos, Tonkugeln, Perlit-Erde; Substrat bleibt strikt innerhalb des Topfrands).
- **Nachernte (`ernte/`):** Hängende Trocknung, Trockennetz-Rahmen, leeres Vorratsglas, volles Vorratsglas.

### B. Equipment (`game_assets/sprites/equipment/`)
- **Shop- vs. In-Game-Ansicht:** Nur dann doppelt erzeugen, wenn Montageperspektive im Zelt abweicht (z. B. LED-Lampe, Umluftventilator, Flexschlauch, AKF). Messwerte (Temperatur, rH, pH, EC) niemals ins Sprite schreiben – sie werden per Flutter-UI eingeblendet.
- **Animationen nur wo funktional nötig:** LED-Lampe = 2 deckungsgleiche Frames (`off`/`on`); Umluftventilator = 6 Rotorframes (`loop6x1`, Gehäuse bleibt pixelstabil). Restliches Equipment statisch.

---

## 6. Durchlaufender Produktionsplan in Tages-Batches

> **Generierungsweg:** Bild-Sheets werden primär mit Gemini (Nano Banana) erstellt und als `*_NEW.png`, `*_NEW.jpg`, `*_NEW.jpeg` oder `*_NEW.webp` direkt in den jeweiligen Zielordner gepusht. `game_assets/import_queue.json` bleibt ein optionaler Fallback für unterstützte Download-URLs. Generierungs-Batches bleiben nach Szenen und Größenklassen gebündelt; für `_FAIL`-Nachbesserungen wird ein eigener Puffer eingeplant.

| Tag | Schwerpunkt | Geplante Ordner & Kern-Sheets (ca. Calls) |
| --- | --- | --- |
| **Tag 1** | **`S01_growshop` komplett (Startszene), danach nur benötigtes `_shared`-Fundament** | **Zuerst `S01_growshop`:** Clean Plate (`l1`), Theken-Blende (`l3`), 2×8 Regalinhalte (`grid4x2`), Boden-/Theken-Props (`grid3x2`), Poster/Tafel (`grid3x2`), Katze (`loop6x1`), Dampftasse & DWC-Eimer (`loop4x1`), Verkäufer-Zustände, Shop-Kategorie-Icons (`grid3x3`). **Danach `_shared` nur soweit Growshop es benötigt:** Himmel/Außenwelt (`l0`), Licht-/Tageszeit-FX (`l4`), gemeinsame Deko (`l2`). *(~17–22 Calls → >100 fertige Sprites)* |
| **Tag 2** | **Wohnung & kompletter Pflanzenzyklus** | `S03_wohnzimmer`, `S04_schlafzimmer`, `S05_schlafzimmer_growzelt`, `S02_seedshop`: je 1 Clean Plate (`l1`), Zelt zu/offen + Zelt-Innenansicht, Deko/Tablet/Biotonne (`l2`), Lampen-/Tageszeit-FX (`l4`). `sprites/pflanzen/`: 12 Wachstumsstufen, 3 Stecklinge, 12 Zustände (Edit aus Master), 20 Gefäße, 4 Ernte-Props. *(~35–45 Calls)* |
| **Tag 3** | **Equipment, UI/Kurse & Charaktere** | `sprites/equipment/`: ~22 Shop-/In-Game-Items (in sinnvollen `grid3x3`/`grid4x2`-Sheets nach Größenklasse), LED Aus/An, 2–4 Umluftventilator-Modelle (`loop6x1`). `sprites/ui/`: 13 UI-Icons (`grid4x4`), Kurs-Icons & Abzeichen (`grid4x3`), 3 fiktive Samenbank-Symbole. `sprites/charaktere/`: Spieler-Rig (m/w, je 4 Sheets inkl. nasefreier `xs`-Münder) + Portraits + wichtige Neben-NPCs. *(~35–45 Calls)* |
| **Tag 4** | **Outdoor, Stadt, Job & Comedy-Easter-Eggs** | `S08_balkon`, `S09_stadtpark`, `S06_stadtstrasse_01`, `S07_stadtstrasse_02`, `S10_job_lager`, `S11_entsorgung`: je 1 Clean Plate (`l1`) + wenige statische Wechsel-Overlays (`l2`) + Vogel/Schmetterling (`loop4x1`) + Low-Animation-Comedy-Overlays (Fensterriss, Ball, Mülleimer, Hund, Bollerwagen). *(~30–40 Calls)* |
| **Tag 5** | **Audio-Komplettierung & finale `_FAIL`-Nachbesserung** | Bestehende 40 CC0-SFX durch das Audio-QA-Gate ziehen, fehlende P0/P1-Audio-Assets laut `docs/assets/AUDIO_SPEC.md` importieren & normalisieren, eventuelle Grafik-`_FAIL`-Reste bereinigen. |

---

## 7. Eingang, Ausgabeformat & automatisches Pre-QA-Gate

### Drive-Transfer als verpflichtende Eingangs-Stufe

Der manuell gestartete Batch-Workflow (`.github/workflows/assets-process-batch.yml`) lädt den öffentlichen Ordner `1LCEfE12TT5wLepw6aqlqmcrJuBkD3yPb`. Der ebenfalls ausschließlich manuell gestartete One-Scene-Workflow (`.github/workflows/assets-process-one-scene.yml`) lädt dagegen nur den ausgewählten Szenenordner: `S01_growshop` über dessen direkt konfigurierte Drive-Ordner-ID, die übrigen Szenen über den gleichnamigen direkten Unterordner des Hauptordners. Verarbeitet werden nur Dokumente und Assets der ausgewählten Szene. Die Zielauflösung des Batch-Imports ist fest priorisiert: (1) `transfer_mapping.json` mit `source_filename` → `repo_target_path`, (2) bereits strukturierte Dateinamen mit `--` als Trenner, (3) ungemappte Zufallsnamen in `game_assets/_inbox_unmapped/`. Für Inbox-Dateien entstehen ein `UNMAPPED_REPORT.md` sowie ein beschrifteter Kontaktbogen `build/asset-qa/unmapped_contact_sheet.png`. Transfer-Manifeste und Markdown-Guides werden zeitgestempelt in `game_assets/_transfer_logs/` archiviert; zusätzlich werden pro Szene die zugehörigen Dokumentpaare verpflichtend validiert und in `game_assets/scenes/<scene>/` als `ASSET_MANIFEST.json` und `INTEGRATION_GUIDE.md` abgelegt. `ASSET_IMPORT_INDEX.json` stellt die strukturierten Asset-Metadaten (Zielpfad, Layer, Raster/Frames, Größenklasse, Hintergrund, Blend-Mode, Anchor, Beschreibungen und Szenen-Metadaten) maschinenlesbar bereit. JSON und Markdown bleiben als Originale unverändert erhalten. Sobald ein Transfer Manifest-Dateien enthält, müssen Szenenfeld, Asset-Zielzuordnungen und jeweils genau ein passender Markdown-Guide gültig sein; andernfalls schlägt der Dokumentimport fehl und die Bildverarbeitung wird nicht gestartet. Enthält ein Transferlauf keine Manifeste, ist der Dokumentimport ein No-op: vorhandene Szenenindizes bleiben unverändert. Zielpfade außerhalb der jeweiligen Szene und doppelte Ziele werden abgewiesen.

Die Mappingdatei hat die Struktur `{"items":[{"source_filename":"1000013250.jpg","repo_target_path":"game_assets/scenes/S01_growshop/l2_dynamic/shelf_set_a__grid4x2__s_NEW.jpg","detected_content":"Growshop-Regal-Sheet"}]}`. Der Zielname muss dem verbindlichen `*_NEW`-Eingangsschema entsprechen. Bei fehlendem Mapping wird kein Motiv oder Zielpfad erraten. Öffentliche Downloads nutzen `gdown`; konfigurierte API-/Service-Account- oder rclone-Credentials werden bevorzugt.

Für die am 13.12.2026 übertragene Growshop-Charge ordnet `game_assets/transfer_mapping.json` alle 55 numerisch benannten JPG-Originale zu. Die 22 Korrektur-/Zusatz-Assets werden anhand von `growshop_updates_manifest.json` und `growshop_updates_guide.md` gemappt; weitere sichtbare Szenen-, Figuren-, Equipment-, Props-, Katzen- und Layer-4-Bilder erhalten eigene Zielnamen nach ihrer erkennbaren Funktion. Die Original-JPGs bleiben im Zielordner erhalten und dienen als reproduzierbare Quelle.

**Schema v2 für Animations-Sheets:** Das Manifest ist die primäre Quelle für `layout` und `sequences[]`. Zulässige Layouts sind `single_sequence` und `row_groups`; Playback ist `loop`, `ping_pong`, `once` oder `once_reverse`. Bei `row_groups` enthält jede Zeile genau eine Sequenz mit eigener FPS-, Playback-, Trigger- und Frame-Reihenfolge; die Verarbeitung erzeugt getrennte Gruppen `_g01_f01` usw. und richtet jede Zeile separat mit `bottom_center` aus. `frame_count` bleibt die Gesamtzahl `columns × rows`; `frames_per_sequence` ist die abgeleitete Länge je Zeile.

**Priorität der Integrationsdaten:** Manifest-JSON > gekennzeichneter Markdown-Block > Defaults. Maschinenlesbare Ergänzungen stehen im Guide ausschließlich in einem JSON-Codeblock mit dem Info-String `growcrafter-directives`; die restliche Markdown-Prosa bleibt unveränderte Dokumentation. Widersprüchliche explizite Werte werden mit Manifest-/Markdown-Fundstelle als Importfehler gemeldet, sofern keine passende datierte Waiver-Regel existiert. Legacy-Guides ohne Direktivenblock werden nur heuristisch geprüft und können keine Runtime-Werte setzen. `transfer_mapping.json.sequence_layout` bleibt ausschließlich als protokollierter v1-Fallback zulässig und soll in die Manifeste migriert werden.

Der Import kompiliert pro Asset einen normalisierten Schema-v2-Record in `ASSET_IMPORT_INDEX.json`. Unbekannte Manifestfelder und explizite `null`-Werte bleiben erhalten; effektive Werte aus Markdown werden separat in `integration_resolved` abgelegt. Indizes werden batchübergreifend nach normalisiertem Ziel-Stem zusammengeführt. Originale Manifest-/Guide-Paare liegen zusätzlich unverändert unter `scenes/<scene>/_batches/<batch>/`. Nicht zuordenbare Direktiven, Mapping-Waisen und nicht eindeutig auflösbare `replaces_N`-Referenzen werden im `import_report.json` ausgewiesen.

## 8. Automatisches Pre-QA-Gate & Freigabe

Die manuell gestarteten Workflows (`.github/workflows/assets-process-one-scene.yml` und `.github/workflows/assets-process-batch.yml`) verarbeiten `*_NEW.{png,jpg,jpeg,webp}`-Eingänge mit inhaltsbewusster Raster-Gutter-Erkennung (bei verschobenen KI-Sheet-Kanten) und erzeugen WebP-Ausgaben mit Qualität 90 / Methode 5 (`lossless` für `xs`). Die One-Scene-Action veröffentlicht Quellen, verarbeitete Assets und den Inkremental-Ledger (`game_assets/_state/processed_sources.json`) nur bei erfolgreicher Verarbeitung und bestandenem QA-Gate auf `main`; `_OK`-Freigabe und Runtime-Promotion bleiben separate manuelle Schritte. Sie prüft jedes erzeugte Bild vollautomatisch:
- **Leere Zelle:** < 1 % nicht-transparente Pixel → `_FAIL`
- **Fehlende Freistellung:** Sprite-Modi (`fulltrans`, `crop`, `trans`, `grid`, `loop`) ohne transparente Pixel → `_FAIL`, außer das Manifest deklariert ausdrücklich `black`, `black_*`, `opaque` oder `opaque_*`.
- **Key-Reste / Magenta-Halo:** > 0,5 % Randpixel nahe gemessener Key-Farbe → `_FAIL`
- **Abgeschnittenes Motiv:** > 20 % opake Pixel direkt an einer ursprünglichen Zell-Schnittkante → `_FAIL`
- **Außenschatten-Verdacht:** Weiche halbtransparente Grauschleier unterhalb/außerhalb der 2-px-Antialiasing-Kontur → `_FAIL`

Alle Prüfergebnisse landen in `QA_REPORT.md` im jeweiligen Ordner + als Checkerboard-Kontaktbogen (und bei `two-pass` zusätzlich mit Alpha-Diagnose-Bögen) im Action-Artefakt. Erst deine manuelle Umbenennung von `_QA` → `_OK` schaltet ein Asset für den Runtime-Export (`game_assets/runtime/`) frei.


---

## 9. Zwei-Pass-Chroma-Keying (`two_pass_v1`)

Der optimierte `two_pass_v1`-Keyer mit Chroma-Excess-Matting, Transparenz-Wisp-Wiederherstellung (Dampf/Glows) und Kanten-Despill steht sowohl als Standard im Einzelszenen-Workflow (`.github/workflows/assets-process-one-scene.yml`, umschaltbar per `keying_pipeline`) als auch im eigenständigen Workflow `.github/workflows/assets-process-chroma.yml` zur Verfügung.

### Ablauf

1. Drive-Inventar, Szenenmanifest und Summary prüfen; im Dry Run werden keine Bilddateien heruntergeladen.
2. Manifestquellen der ausgewählten Szene auflösen und die Szenengrenze strikt validieren.
3. **Pass A – Außenbereich:** Magenta-Kernpixel werden zunächst nur dann entfernt, wenn sie über zusammenhängende Farbflächen mit dem Bildrand verbunden sind. Ein lokaler weicher Randbereich behandelt Antialiasing und JPEG-Übergänge.
4. **Pass B – Innenbereiche und Kanten:** Ausreichend große, eingeschlossene Magenta-Kernflächen werden separat entfernt. Eine enge lokale Kantenprüfung reduziert verbliebene Magenta-Farbmischungen, ohne die globale Farbtoleranz zu erhöhen.
5. Die automatische Profilwahl bewertet Kantenhärte, Kontur-/Detailgrad und den gemessenen Kontrast des Vordergrunds zu Magenta. Profile: `hard_edge`, `soft_edge`, `fine_detail`, `low_contrast`. Ein Asset kann das Profil über `key_profile` im Manifest bzw. im aufgelösten Integrationsdatensatz überschreiben.
6. Im regulären QA-Lauf entstehen Vergleichsansichten aus Original, Alpha-Maske nach Pass A, Alpha-Maske nach Pass B und finaler Freistellung auf Checkerboard. Profil, Messwerte und entfernte Pixelbereiche werden zusätzlich als JSON protokolliert.
7. Nur bei erfolgreicher Verarbeitung und bestandenem QA-Gate werden die Ergebnisse der ausgewählten Szene nach `main` übernommen. QA-Freigabe (`_OK`) und Runtime-Promotion bleiben manuell.

Der Keyer bleibt ein klassisches, CPU-basiertes Magenta-Verfahren. Es gibt keine KI-Segmentierung und keine GPU-Abhängigkeit. Die Farberkennung bleibt auf den deklarierten bzw. am Bildrand gemessenen Magenta-Key ausgerichtet. Neue Prompts verwenden #FF00FF; vorhandene Manifeste mit #FF00FE bleiben kompatibel. Die wesentliche Änderung ist die räumliche Trennung zwischen äußerem Hintergrund, eingeschlossenen Bereichen und Kantenresten.

Der Workflow startet ausschließlich über `workflow_dispatch`; weder Push- noch Pull-Request-Ereignisse lösen eine Asset-Verarbeitung aus.
