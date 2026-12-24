# MVP Missing Assets – verbindlicher Gemini-Asset-Vertrag

**Stand:** 24.12.2026 · **Status:** Produktionsspezifikation · **Ziel:** Gemini-Generierung und anschließender Import ohne manuelle Dateinamen-, Raster- oder Frame-Korrekturen.

Diese Spezifikation deckt ausschließlich drei offene MVP-Lieferpakete ab: **Pflanzenwachstums-Sprites**, **Top-15-Starter-Equipment-Sheets** sowie die Szenen **S09_job_lager** und **S10_entsorgung**. Sie ist ein Produktionsvertrag, kein Auftrag, bestehende Szenenassets neu zu generieren. Vorhandene S01–S08-Assets bleiben unverändert.

## 1. Verbindliche globale Bild- und Exportregeln

| Eigenschaft | Vertrag |
|---|---|
| Stil | GrowCrafter-Comic-Stil gemäß `docs/assets/ASSET_SPEC.md`: klare dunkelbraune Konturen, warme natürliche Farben, sauberes Cel-Shading, konsistente Lichtquelle und Materiallogik. |
| Perspektive | 2D-Spielwelt, orthografisch/leicht isometrisch nur dort, wo die Szene es verlangt; innerhalb eines Asset-Pakets dieselbe Kamera, Brennweite und Perspektive. |
| Ausgabe | Gemini-Quelle als PNG oder verlustarmes JPG; freigestellte Sprites mit echtem Alpha als PNG. Import-Pipeline erzeugt optimierte Runtime-WebP-Dateien. Keine JPEG-Magenta-Keying-Abhängigkeit für neue transparente Sprites. |
| Transparenz | Sprite-/Equipment-Sheets: transparenter Hintergrund, keine Schlagschatten außerhalb der Sprite-Bounds, keine Beschriftungen, Wasserzeichen, Rahmen oder Kontaktbögen. Szenen-Cleanplates: opak. |
| Canvas | Szenen-Cleanplates 1920×1080 (16:9). Einzel-Sprites und Sprite-Sheets mit festem, im Manifest deklariertem Zellmaß; alle Zellen eines Sheets identisch groß. |
| Ausrichtung | Anchor immer explizit; keine wechselnden Objektpositionen innerhalb eines Sprite-Loops, sofern keine echte Bewegung/Verformung beabsichtigt ist. |
| Konsistenz | Identische Objekt-/Pflanzenidentität, Topologie, Farbgebung, Beleuchtung und Perspektive über alle Phasen/Frames. Keine zufälligen Formwechsel zwischen Frames. |
| Dateinamen | Lowercase snake_case, stabile IDs, keine Leerzeichen/Umlaute. Quelle und Zielpfad eindeutig; niemals nur aus dem Dateinamen auf Raster oder Frame-Anzahl schließen. |
| Umfang | Nur die hier gelisteten Asset-IDs erzeugen. Keine zusätzlichen Varianten, Props oder Szenen erfinden. Fehlende Angaben nicht erraten; Produktionsabweichungen im Summary als Blocker kennzeichnen. |

**Layer-Vertrag:** `l0_behind` = Hintergrund hinter der begehbaren Basis; `l1_base` = opake Cleanplate/Boden-/Raumbasis; `l2_dynamic` = Figuren, Pflanzen, Equipment und bewegte Props; `l3_occlusion` = Vordergrundteile, die Figuren/Objekte korrekt verdecken; `l4_fx_light` = separat steuerbare Licht-/Wettereffekte. Ein Asset darf nicht gleichzeitig mehrere Layer repräsentieren.

## 2. Kanonisches Manifest- und Summary-Format

Jedes Paket liefert genau zwei Textdateien neben den Bildquellen:

- `<package>_manifest.json`: einzige maschinenlesbare Quelle für IDs, Dateinamen, Ziele, Layer, Raster, Frames und Sequenzen.
- `<package>_summary.md`: kurze menschliche Produktions-/Integrationsnotiz. Keine zweite Dateipfad-, Frame- oder Zähltabelle.

### 2.1 Manifest-Schema (verbindlich)

Das folgende Beispiel zeigt die Form eines Eintrags. Die Werte werden pro Asset passend gesetzt; nicht verwendete Sequenzen sind als leeres Array auszugeben.

```json
{
  "schema_version": "1.0.0",
  "project": "GrowCrafter Academy",
  "package_id": "plant_growth_mvp",
  "scope": "explicit_asset_set",
  "reference_resolution": "1920x1080",
  "source_format": "png",
  "output_format": "webp",
  "total_assets": 1,
  "layer_counts": {
    "l0_behind": 0,
    "l1_base": 0,
    "l2_dynamic": 1,
    "l3_occlusion": 0,
    "l4_fx_light": 0
  },
  "assets": [
    {
      "id": "plant_amber_drift_growth",
      "source_filename": "plant_amber_drift_growth__grid3x2__m.png",
      "repo_target_path": "game_assets/sprites/plants/plant_amber_drift_growth__grid3x2__m.png",
      "layer": "l2_dynamic",
      "mode": "grid3x2",
      "columns": 3,
      "rows": 2,
      "frame_count": 6,
      "anchor": "bottom_center",
      "blend_mode": "normal",
      "background": "transparent_alpha",
      "sequences": [
        {"sequence_id": "germination", "row": 1, "frames": [1], "fps": 0, "playback": "state_select"},
        {"sequence_id": "seedling", "row": 1, "frames": [2], "fps": 0, "playback": "state_select"},
        {"sequence_id": "vegetative_early", "row": 1, "frames": [3], "fps": 0, "playback": "state_select"},
        {"sequence_id": "vegetative_late", "row": 2, "frames": [4], "fps": 0, "playback": "state_select"},
        {"sequence_id": "flowering", "row": 2, "frames": [5], "fps": 0, "playback": "state_select"},
        {"sequence_id": "ripe", "row": 2, "frames": [6], "fps": 0, "playback": "state_select"}
      ],
      "description": "Sechs klar getrennte, nicht animierte Wachstumsphasen derselben Pflanze."
    }
  ],
  "superseded_sources": []
}
```

**Harte Regeln für Gemini/Import:**

1. `assets[]` ist die einzige Zählquelle. `total_assets == assets.length`; `layer_counts` wird aus `assets[].layer` abgeleitet. Beides muss exakt stimmen.
2. `id`, `source_filename` und `repo_target_path` sind jeweils eindeutig. Jede Quelle hat genau einen Zielpfad und genau einen Layer.
3. `columns × rows == frame_count` für vollständig belegte Atlanten. Unbenutzte Zellen sind nur zulässig, wenn `frame_count` und die belegten Zellen explizit beschrieben sind; bevorzugt keine Leerzellen.
4. `mode` entspricht dem Raster, z. B. `grid3x2`, `loop4x2` oder `full`. `full` bedeutet 1×1 und ein Bild, kein Sprite-Atlas.
5. `sequences[]` beschreibt Frame-Reihenfolge, Zeile, FPS und Playback. Für statische Zustandsbilder `fps: 0` und `playback: "state_select"`; Loops erhalten positive FPS und `playback: "loop"`; One-shots `playback: "once"`.
6. `anchor`, `blend_mode` und `background` sind Pflichtfelder. Gültige Hintergründe: `transparent_alpha`, `opaque`, oder explizit dokumentiertes Keying nur für Legacy-Quellen.
7. Ersetzungen ausschließlich über `replaces_or_extends` mit einer existierenden Asset-ID modellieren. Entfernte/verworfene Quellen ausschließlich in `superseded_sources[]` mit `source_filename`, `superseded_by` und `reason`; nie gleichzeitig als aktives Asset führen.
8. Keine manuellen Asset-Counts oder Layer-Zahlen im Summary pflegen. Der Importer muss IDs, Targets, Raster, Frame-Kardinalität, Sequenzen, Replacement-Graph und Zielpfade validieren und bei Fehlern abbrechen.
9. Runtime-Einträge müssen auf `asset_id + sequence_id + frame_index` zurückführbar sein. Quell-Asset-Anzahl, expandierte Frame-Anzahl und separat generierte Overlays getrennt ausgeben.
10. Gemini darf keine Dart-/Runtime-Dateien, Produkt-IDs, Preise, Gameplay-Regeln oder vorhandene Assets verändern.

### 2.2 Summary.md-Inhalt

Das Summary enthält nur: Paket-ID und Zweck, Canvas/Perspektive/Stil, Layer-Verteilung als automatisch aus dem Manifest übernommene Kurzangabe, besondere Integrations-/Alpha-Hinweise, bekannte Einschränkungen und den Verweis auf das Manifest. Keine duplizierte Pfad-/Frame-Tabelle, keine zweite manuell gepflegte Zählquelle und keine alten/ersetzten Dateinamen in einer aktiven Asset-Liste.

## 3. Paket A – Pflanzenwachstums-Sprites

**Zielpfad:** `game_assets/sprites/plants/`  
**Status bei Task-Erstellung:** Pflanzenwachstums-Spritebestand = 0. Vorhandene Szenenpflanzen/-deko sind keine Wachstumsphasen und dürfen nicht als solche umetikettiert werden.

### 3.1 Umfang

Die sechs freigegebenen fiktionalen Sorten aus `game_assets/runtime/data/strains.json` erhalten je eine konsistente Serie aus sechs Zustandsbildern:

| Asset-ID | Sorten-ID | Darzustellende Identität |
|---|---|---|
| `plant_amber_drift_growth` | `amber_drift` | kompakte, ausgewogene Pflanze; citrus/erdige visuelle Farbwelt nur subtil |
| `plant_cloudberry_fable_growth` | `cloudberry_fable` | kompakter Auto-Wuchs, rundere Silhouette |
| `plant_copper_comet_growth` | `copper_comet` | höherer, kräftigerer Wuchs |
| `plant_velvet_orbit_growth` | `velvet_orbit` | kompakt und buschig |
| `plant_silver_meadow_growth` | `silver_meadow` | mittlere, ausgewogene Silhouette |
| `plant_night_market_growth` | `night_market` | kompakte bis mittlere Silhouette |

Je Serie exakt sechs Einzelzellen in einem `grid3x2`-Sheet:

1. `germination`: gekeimter Samen mit sichtbarer Keimwurzel/Keimblättern.
2. `seedling`: kleiner Sämling mit erstem echten Blattpaar.
3. `vegetative_early`: frühe Wachstumsphase mit mehreren Nodien.
4. `vegetative_late`: ausgewachsene, buschige Vegetationsphase.
5. `flowering`: beginnende Blüten-/Fruchtstandsbildung, sortentypische Silhouette.
6. `ripe`: reife, erntereife Pflanze; visuell klar von Phase 5 unterscheidbar.

**Menge:** 6 Sheets × 6 Zellen = 36 Wachstumszustände. Eine Zelle pro Zustand, keine zusätzlichen Idle-Frames und keine separaten Animationen für jedes Blatt. Es sind diskrete Zustandsbilder, kein automatisch abgespielter Loop.

### 3.2 Bildregeln

- Einheitliche frontale 3/4-Ansicht, Kamera auf Pflanzenmitte, Topf vollständig sichtbar; `bottom_center`-Anchor.
- Gleiche Topfgröße, Bodenlinie, Kameradistanz und Lichtquelle über alle sechs Phasen einer Sorte. Pflanzenhöhe/-breite darf organisch wachsen; der Topf bleibt pixelgenau unverändert.
- Pro Sorte ein wiedererkennbares Blatt-/Wuchsprofil, aber keine Beschriftung, Logos oder eingeblendeten Werte.
- Transparentes Alpha; saubere Kanten ohne weißen/magenta Saum. Kein Bodenschatten außerhalb der Sprite-Bounds.
- Phasen unterscheiden sich botanisch sichtbar, aber ohne plötzliche Sprünge bei Topf, Stammposition, Blattfarbe oder Kamerawinkel.
- Keine Fotorealismus-Mischung: gleicher Comic-Lineart-/Cel-Shading-Look wie die Spielwelt.
- Keine gesundheits-/pflegeabhängigen Schadensvarianten in diesem Paket; Stress, Mangel, Schädlinge und Krankheiten sind nicht Teil des ersten MVP-Wachstumssatzes.

### 3.3 Manifest-Ziele

| Feld | Wert |
|---|---|
| Layer | `l2_dynamic` |
| Raster / Mode | `grid3x2` |
| Zellmaß | einheitlich quadratisch, mindestens 512×512 px pro Zelle |
| Gesamtbild | 1536×1024 px bei 512er Zellen (oder größere ganzzahlige Zellmaße mit identischem Seitenverhältnis) |
| Frame-Anzahl | 6 |
| Anchor | `bottom_center` |
| Hintergrund | `transparent_alpha` |
| Blend | `normal` |
| Playback | `state_select`, FPS 0 |

Jede Sorte ist ein eigener Manifest-Eintrag mit stabiler Asset-ID. Die Reihenfolge der Phasen ist in `sequences[]` explizit zu benennen und darf nicht nur aus Dateinamen abgeleitet werden.

## 4. Paket B – Top-15-Starter-Equipment

**Zielpfad:** `game_assets/sprites/equipment/`  
**Bestand:** Derzeit zwei QA-Equipment-Frames aus dem Growzelt-Motiv; das ist kein vollständiger Produktkatalog. Das existierende Zelt-Motiv nicht neu generieren oder überschreiben.

### 4.1 Verbindliche Produktliste

Die IDs entsprechen `game_assets/runtime/data/growshop_catalog.json` und `starter_setup.json`. Die Starterliste umfasst die neun vorhandenen Startpaket-Produkte; sechs weitere Tier-1-Kernprodukte ergänzen die wichtigsten Einbau-/Pflegeobjekte. Produktname, Produkt-ID, Slots und Gameplay-Werte bleiben unverändert.

| Prio | Produkt-ID | Motiv / Darstellung | Präsentation |
|---:|---|---|---|
| 1 | `tent_t1_01` | StartBox 80 – vollständiges Growzelt, Frontansicht leicht geöffnet | Raumobjekt |
| 2 | `led_t1_01` | FunzelBoard 120W – LED-Panel mit sichtbarer Diodenfläche | Raumobjekt |
| 3 | `vent_t1_01` | Röhre 180 – Abluftrohr, Aktivkohlefilter und Clip-Fan als klar erkennbare Komponenten | Bundle-/Raumobjekt |
| 4 | `met_t1_01` | KlimaMini – digitales Thermo-/Hygrometer | Raumobjekt |
| 5 | `led_acc_t1_01` | KlickUhr – mechanische Zeitschaltuhr plus Seilzug-Paar | Bundle-/Raumobjekt |
| 6 | `sec_t1_01` | KlippSchloss 30 – Zahlenschloss am Zeltzipper | Raumobjekt |
| 7 | `soil_t1_01` | 3× 11-L-Topf + Universal-Erde – Bundle als klar getrennte Komponenten | Bundle-/Inventarobjekt |
| 8 | `nut_t1_01` | Grün&Blüte Duo – zwei Flaschen als Produktpack | Inventar-Icon |
| 9 | `ph_t1_01` | Ernte-Startpack – Schere, Trockennetz und Lupe als getrennte Packbestandteile | Inventar-Icon |
| 10 | `led_t1_02` | FuchsStart 150W – alternatives LED-Panel mit drei klaren Dimmstufen | Raumobjekt |
| 11 | `vent_t1_02` | CleanAir 220 – Abluft-Komplettset, zwei Stufen, Filter | Bundle-/Raumobjekt |
| 12 | `met_t1_02` | DualCheck Digital – Messgerät mit Min/Max-Anzeige und pH-Teststreifen | Raumobjekt |
| 13 | `met_t2_01` | GelbStift – pH/EC-Kombimessgerät | Raumobjekt |
| 14 | `soil_t1_02` | 3× Vierkanttopf + LightMix + Mini-Gewächshaus | Bundle-/Inventarobjekt |
| 15 | `ph_t1_03` | Bügelgläser, Mini-Hygrometer und Feinwaage als Curing-/Messset | Bundle-/Inventarobjekt |

### 4.2 Sheets und Varianten

- Ein Produkt pro Manifest-Asset-ID `equipment_<product_id>`; 15 Produkt-Assets insgesamt.
- Raumobjekte: `grid3x2` nur wenn tatsächlich 2–6 unterschiedliche, sinnvolle Ansichten/Zustände nötig sind; ansonsten `full` (1×1). Keine künstlichen Frame-Duplikate.
- Bundles: Komponenten in einer geordneten `grid3x2`-Darstellung, wenn sie einzeln im Inventar verwendbar sind; zusammengehörige Bundle-Komponenten zusätzlich als eine saubere Gruppenansicht. Die Asset-IDs für Einzelkomponenten und Bundle müssen getrennt sein, falls Runtime sie separat referenziert.
- Inventar-Icons: `full` (1×1), quadratisch, zentriert, transparenter Hintergrund, ohne Text oder Preis.
- Einheitliche 3/4-Ansicht, identische Licht-/Schattenrichtung und Outline-Stärke; Objekt vollständig innerhalb der Zelle, mindestens 8 % Innenabstand.
- Das vorhandene `grow_tent_01_trans_QA.webp` / `grow_tent_02_trans_QA.webp` bleibt Bestand und wird im Manifest nicht als neue Quelle erneut aufgeführt. Für `tent_t1_01` muss zuerst geprüft werden, ob die bestehende QA-Art bereits das Motiv abdeckt; bei Match nur referenzieren statt Duplikat erzeugen.

### 4.3 Mapping- und Runtime-Regeln

- `product_id` ist der unveränderliche Join-Key zu `growshop_catalog.json` und `growshop_equipment_mapping.json`; niemals Produktnamen als IDs verwenden.
- `runtime_asset_id` darf erst nach Import auf die tatsächlich erzeugte Manifest-ID gesetzt werden. Bis dahin bleibt `asset_pending` unverändert.
- Nur Produkte mit `visualization_status: asset_ready` und validierter `runtime_asset_id` dürfen als echte Einbau-Grafik gerendert werden. `inventory_only` bleibt Inventar-/Shop-Art und darf keine Einbau-Slots vortäuschen.
- Produktbundles behalten ihre bestehenden Slots und Gameplay-Eigenschaften. Ein Asset-Paket ändert weder Preise noch Startbudget, Menge, Slot-Zuordnung oder Produktfreischaltung.
- Die fünfzehn Produkt-IDs müssen vor Export automatisiert gegen Katalog und Mapping geprüft werden; unbekannte oder nicht MVP-aktive IDs sind Fehler, keine stillen Fallbacks.

## 5. Paket C – S09_job_lager

**Zielpfad:** `game_assets/scenes/S09_job_lager/`  
**Ausgangslage:** Szenenordner und Layer-Unterordner sind vorhanden, aber enthalten derzeit keine produktiven Szenenassets/kein Manifest. S09 ist als Job-/Lagerbereich vorgesehen; es darf nicht mit S08_stadtpark oder einer neuen Szene-ID vermischt werden.

### 5.1 Szenenbild und Layer-Inhalt

| Layer | Pflichtmotiv |
|---|---|
| `l0_behind` | Ruhiger urbaner Gewerbehof / Hinterhof mit Lagerzufahrt, Tages-/Abendvariante nur falls als eigener Spielzustand benötigt. |
| `l1_base` | Vollständiger 1920×1080-Cleanplate des Lagerinnenraums: Boden, Wände, feste Regale, Anlieferungs-/Ausgabetresen; ohne dynamische Gegenstände/Figuren. |
| `l2_dynamic` | Lagerkisten, neutrale Kartons, beschriftungsfreie Regalfächer, Rollwagen, Sackkarre, Arbeitsmaterial, Jobbrett, einzelne Lager-NPCs/Spieler-Props nur wenn durch existierende Interaktionen belegt. |
| `l3_occlusion` | Vorderkante des Tresens, Regalpfosten und andere echte Vordergrundteile, die Walker/Props verdecken müssen. Keine dekorative zweite Cleanplate. |
| `l4_fx_light` | Nur separat schaltbare Licht-/Staub-/Fensterlicht-Effekte; optional, nicht erforderlich für MVP-Spielbarkeit. |

**Bildaufbau:** Lesbarer, übersichtlicher Lagerraum mit klarer Laufzone vom Eingang zum Tresen/Jobbrett. Keine unleserlichen Textflächen, keine generierten UI-Screens, keine Marken/Logos, keine zufälligen Artikeltexte oder realen Adressen. Kartons ohne lesbare Gefahrgut-/Versandlabels.

### 5.2 MVP-Asset-Set

- 1 Cleanplate `s09_job_lager_base` (1920×1080, `l1_base`, opak).
- 1 Hinterhof-/Zufahrtsbild `s09_job_lager_exterior` (`l0_behind`, 1×1).
- 1 Lagerkisten-/Karton-Atlas `s09_storage_crates` (`l2_dynamic`, `grid3x2`).
- 1 Rollwagen/Sackkarre-Atlas `s09_handcart_props` (`l2_dynamic`, `grid3x2`).
- 1 Jobbrett/Tresen-Props-Atlas `s09_job_counter_props` (`l2_dynamic`, `grid3x2`).
- 1 Regalfach-/Lagerbestand-Atlas `s09_shelf_stock` (`l2_dynamic`, `grid3x2`).
- 1 vordere Tresen-/Regal-Occlusion `s09_counter_occlusion` (`l3_occlusion`, transparent).
- Optionale 1–2 Licht-FX (`l4_fx_light`) nur falls der visuelle Zustand im Spiel schaltbar ist.

**Interaktionslesbarkeit:** Eingang, Jobbrett und Lager-/Ausgabetresen müssen als getrennte Ziele visuell eindeutig sein. Hotspot-Koordinaten, IDs, Laufwege, Animationen und Localization-Keys werden nicht von Gemini erfunden; sie kommen später aus dem Layout-/Gameplay-Vertrag.

## 6. Paket D – S10_entsorgung

**Zielpfad:** `game_assets/scenes/S10_entsorgung/`  
**Ausgangslage:** Szenenordner und Layer-Unterordner sind vorhanden, aber enthalten derzeit keine produktiven Szenenassets/kein Manifest. Die Szene ist ein neutraler Entsorgungs-/Recycling-Arbeitsbereich.

### 6.1 Szenenbild und Layer-Inhalt

| Layer | Pflichtmotiv |
|---|---|
| `l0_behind` | Neutraler kommunaler Betriebs-/Recyclinghof als Hintergrund; keine realen Orts-/Firmenkennzeichen. |
| `l1_base` | 1920×1080-Cleanplate des Arbeitsbereichs mit befestigtem Boden, Wand/Zaun, klarer Arbeitszone und getrennten Sammelbereichen. |
| `l2_dynamic` | Neutrale, geschlossene Sammelbehälter, Bio-/Grünschnitt-Tonne, Papier-/Karton-Recycling, Reststoffbehälter, Besen/Schaufel, Waage/Arbeitswagen und neutrale Schutz-/Reinigungs-Props. |
| `l3_occlusion` | Vorderkanten der Behälter, Tresen/Arbeitsfläche oder Zaunpfosten nur soweit sie Figuren/Objekte wirklich überdecken. |
| `l4_fx_light` | Optionales neutrales Außenlicht oder Regen-/Dampf-FX nur als separat steuerbarer Effekt. |

**Bildaufbau:** Sofort erkennbare, getrennte Behälter und eine freie Interaktionszone. Alle Behälter geschlossen oder neutral dargestellt; keine konkreten Anleitungen zur Verarbeitung, Extraktion, Verwertung oder Verdeckung kontrollierter Substanzen. Keine lesbaren Marken-/Gefahrstofflabels und keine generierten UI-Elemente.

### 6.2 MVP-Asset-Set

- 1 Cleanplate `s10_disposal_base` (1920×1080, `l1_base`, opak).
- 1 Außen-/Hof-Hintergrund `s10_disposal_exterior` (`l0_behind`, 1×1).
- 1 Sammelbehälter-Atlas `s10_collection_bins` (`l2_dynamic`, `grid3x2`).
- 1 neutrale Recycling-/Grünschnitt-Props-Atlas `s10_recycling_props` (`l2_dynamic`, `grid3x2`).
- 1 Reinigungs-/Arbeitsgeräte-Atlas `s10_cleaning_tools` (`l2_dynamic`, `grid3x2`).
- 1 vordere Behälter-/Arbeitsflächen-Occlusion `s10_workarea_occlusion` (`l3_occlusion`, transparent).
- Optionale Licht-/Wetter-FX nur bei belegtem Gameplay-Zustand.

**Interaktionslesbarkeit:** Mindestens drei visuell unterscheidbare Sammelbereiche und eine zentrale Arbeits-/Abgabefläche. Konkrete Interaktions-IDs, Hotspots und Zustandslogik werden aus dem späteren Gameplay-/Layout-Vertrag übernommen, nicht von Gemini erfunden.

## 7. Lieferstruktur und Dateinamen

Jedes Paket wird separat geliefert, damit es unabhängig geprüft/importiert werden kann:

```text
game_assets/
  sprites/
    plants/
      plant_growth_mvp_manifest.json
      plant_growth_mvp_summary.md
      plant_amber_drift_growth__grid3x2__m.png
      ...
    equipment/
      starter_equipment_top15_manifest.json
      starter_equipment_top15_summary.md
      equipment_tent_t1_01__full__m.png
      ...
  scenes/
    S09_job_lager/
      S09_job_lager_manifest.json
      S09_job_lager_summary.md
      l0_behind/
      l1_base/
      l2_dynamic/
      l3_occlusion/
      l4_fx_light/
    S10_entsorgung/
      S10_entsorgung_manifest.json
      S10_entsorgung_summary.md
      l0_behind/
      l1_base/
      l2_dynamic/
      l3_occlusion/
      l4_fx_light/
```

Der endgültige `repo_target_path` jedes Eintrags muss exakt auf den jeweiligen Lieferpfad zeigen. Die Verzeichnisnamen sind keine implizite Layer-Angabe; der Layer steht zusätzlich explizit im Manifest.

## 8. Abnahme- und Import-Gates

Ein Paket ist erst lieferfähig, wenn alle folgenden Gates bestanden sind:

- [ ] Manifest ist valides JSON und erfüllt das Schema aus Abschnitt 2.
- [ ] `total_assets` entspricht exakt `assets.length`; Layer-Zahlen entsprechen exakt den gezählten Asset-Einträgen.
- [ ] IDs, Quellnamen und Zielpfade sind eindeutig; alle Quelldateien existieren und sind lesbar.
- [ ] Rastermaße passen zu `columns × rows`; Frame-Anzahl und belegte Zellen stimmen; keine unerklärten Leerzellen.
- [ ] Sequenz-IDs, Zeilen, Frame-Reihenfolge, FPS und Playback sind gültig; jede Runtime-Frame-Referenz ist auflösbar.
- [ ] Alpha-Kanal ist tatsächlich transparent und sauber; keine magenta/weißen Säume, keine abgeschnittenen Bounds, keine Wasserzeichen.
- [ ] Einheitlicher Stil, Kamera, Skalierung und Identität über die jeweilige Serie; keine Duplikate oder unbeabsichtigten Varianten.
- [ ] `superseded_sources[]` enthält alle verworfenen Varianten mit gültigem `superseded_by`; Replacement-Graph ist zyklusfrei.
- [ ] Equipment: 15 Produkt-IDs existieren im Growshop-Katalog und Mapping; MVP-Aktivität/Visualisierungsstatus passt; keine Änderungen an Produkt-/Slotdaten.
- [ ] S09/S10: Layer und Szenen-ID stimmen; Cleanplate ist opak, dynamische Assets sind freigestellt, Occlusion deckt nur echte Vordergrundteile ab.
- [ ] Summary wiederholt keine maschinenlesbaren Pfad-/Frame-Listen und widerspricht dem Manifest nicht.
- [ ] Import-Dry-Run zeigt Quell-Assets, expandierte Runtime-Frames und Overlays getrennt; null ungelöste IDs/Targets/Clips/Sequenzen.
- [ ] Visuelle Kontaktbogen-QA je Paket: alle Zellen einzeln lesbar, keine abgeschnittenen Objekte, konsistente Silhouette und Transparenz.

**Ablehnung ohne Import:** falsche Counts, fehlende IDs/Pfade, unklare Frame-Reihenfolge, falscher Layer, undurchsichtiger Hintergrund bei Sprites, doppelte/ersetzte aktive Quellen, erfundene Produkt-IDs oder manuelle Nachbearbeitungsabhängigkeit.

## 9. Gemini-Arbeitsauftrag (direkt kopierbar)

Erzeuge ausschließlich die vier in dieser Spezifikation definierten Pakete: (A) sechs Pflanzen-Wachstumssheets mit je sechs Zuständen, (B) genau die 15 gelisteten Starter-Equipment-Produktassets, (C) das MVP-Szenenpaket S09_job_lager und (D) das MVP-Szenenpaket S10_entsorgung. Halte Stil, Kamera, Layer, Transparenz, Dateinamen, Raster und IDs exakt nach diesem Vertrag ein. Liefere pro Paket Manifest.json und Summary.md. Verwende das Manifest-Schema aus Abschnitt 2; zähle Assets und Layer ausschließlich aus assets[]. Führe keine bestehenden Dateien zusammen, überschreibe keine vorhandenen QA-Assets und ändere keine Produkt-/Gameplay-Daten. Erfinde keine Hotspots, UI-Texte oder Runtime-IDs. Liefere Quelldateien und Manifeste so, dass ein Import-Dry-Run ohne manuelle Pfad-, Raster- oder Frame-Korrektur möglich ist.
