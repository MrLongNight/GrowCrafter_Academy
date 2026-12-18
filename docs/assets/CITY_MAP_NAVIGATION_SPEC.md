# Stadtkarte – Navigations-Artwork & MVP-Implementierung

**Task:** MAP-01  
**Stand:** 2026-12-18  
**Status:** CityMapScreen und Master-Artwork sind eingebunden; die City Map ist der primäre Startscreen und zentrale Hub der App. S08 ist als Spielort auswählbar; S07/S09/S10 bleiben bis zur jeweiligen Runtime-/Gameplay-Freigabe gesperrt. S05/S06 sind ausschließlich kurze Übergangssequenzen und keine Karten-Ziele. Visuelle Hotspot-Kalibrierung bleibt offen. Der Map-Header verbindet zusätzlich Academy, Journal, Inventar, GrowLink, Arbeitsbereich und Einstellungen.

## Produktziel

Die Stadtkarte ist ein eigenständiger Navigationsscreen der Game-First-2D-Spielwelt. Sie ergänzt die WorldStageScreen, ersetzt sie nicht. Der Spieler wählt reale Spielorte direkt auf einer zusammenhängenden Stadtillustration aus.

## Kanonische Orte und Zuordnung

Die Szenen-IDs aus docs/assets/SCENE_REGISTRY.md bleiben unverändert. Die Stadtkarte erfindet keine zusätzlichen Szenen-IDs.

| Karte / Landmarke | Kanonische Szene | Funktion |
|---|---|---|
| Wohnblock mit sichtbarer Wohnung | S03_wohnzimmer | Hauptbasis; Balkonzugang zu S07_balkon |
| Growshop an der Einkaufsstraße | S01_growshop | Shop-Route |
| Seedshop / Pflanzenladen | S02_seedshop | Seedshop-Route |
| Wohnungseingang / Wohnstraße | S05_stadtstrasse_01 | Übergang Wohnviertel |
| Einkaufsstraße / Growshop-Meile | S06_stadtstrasse_02 | Übergang Einkaufsviertel |
| Balkon am Wohnblock | S07_balkon | Outdoor-Anbau |
| Stadtpark | S08_stadtpark | Erholung / Lauf-Szene |
| Warenlager am Gewerberand | S09_job_lager | Nebenjob |
| Entsorgungsstation im Innenhof | S10_entsorgung | Entsorgungs-Flow |

S04_schlafzimmer_growzelt ist ein Innenraum der Wohnung und wird über die Wohnungs-/Home-Landmarke oder aus S03 erreicht, nicht als separates Gebäude auf der Stadtkarte dargestellt. S05_stadtstrasse_01 (Wohnstraße) und S06_stadtstrasse_02 (Einkaufsstraße) sind reine Übergangsszenen: Beim Ortswechsel läuft der Charakter jeweils kurz durch das Bild; danach wird direkt der gewählte Zielort geladen. Sie sind weder begehbare Orte noch Hotspots oder eigenständige Ziele auf der City Map.

## Interaktions- und Runtime-Regeln

- Das Kartenbild ist ausschließlich die statische, dekorative Basisebene. Es enthält keine UI-Texte, Szenen-IDs, Pins, Buttons, Wegweiser-Labels oder Statussymbole.
- Alle Hotspots, Ortsnamen, Schloss-/Freischaltzustände, aktuelle Position und Touch-Ziele werden als Flutter-UI über dem Bild gerendert. So bleiben Beschriftungen lokalisiert, barrierefrei, testbar und später verschiebbar.
- Jeder Hotspot verwendet eine stabile Szenen-ID aus dem kanonischen Register; niemals Koordinaten oder Labels als Szenenidentität speichern.
- Hotspots müssen mindestens 48 dp Touchfläche haben und auch bei 1,3× Textskalierung nutzbar bleiben.
- Gesperrte Orte bleiben sichtbar, sind nicht navigierbar und zeigen den echten Freischaltgrund. Keine Freischaltung allein aufgrund der Kartenillustration.
- Aktueller Ort wird mit einer dezenten Spieler-Markierung angezeigt; Karte öffnet sich ohne Veränderung des Spielstands.
- Zurück führt zum vorherigen Screen / zur vorherigen Szene; Auswahl von S01/S02 nutzt die vorhandenen Shop-Routen. Die übrigen Szenen werden über den bestehenden WorldStage-Navigationsvertrag geöffnet.
- Die Karte muss bei 16:9-Landscape auf typischen Smartphone- und Tablet-Auflösungen lesbar sein. Kein Scrollen im MVP, sofern die gesamte Stadt in 16:9 gut erkennbar bleibt.
- Reduced Motion: keine animierten Marker erforderlich; optionale Pulsanimation muss abschaltbar sein.

## Empfohlener Asset-Aufbau

1. Ein zusammenhängendes Stadtbild als 16:9-Basis, bevorzugt 2560×1440 oder 1920×1080.
2. WebP als Runtime-Format; verlustbehaftete Qualität nach visueller QA wählen. Kein Alpha nötig, da das Bild vollflächig ist.
3. Separat im Code: Hotspot-Layout mit normalisierten Koordinaten (0.0–1.0), Szenen-ID, Lokalisierungsschlüssel und Freischaltbedingung.
4. Spätere Option: einzelne Vordergrund-Layer (z. B. Wetter / Tageszeit) nur bei echtem Gameplay-Nutzen; nicht für MVP voraussetzen.

## Gemini-Bildprompt – Master

Erzeuge eine hochwertige, zusammenhängende 2D-Comic-Spielwelt-Stadtkarte für ein Mobile-Game namens GrowCrafter Academy. Die Karte ist eine reine Hintergrundillustration für einen interaktiven Navigationsscreen, keine fertige UI.

**Format und Perspektive:** exakt 16:9 Landscape, ideal 2560×1440, weite isometrische 3/4-Vogelperspektive mit klar lesbarem Stadtgrundriss. Die gesamte Stadt liegt innerhalb des Bildrahmens. Einheitliche Architektur, Perspektive, Maßstäbe, Lichtführung und Linienführung. Hochwertiger handillustrierter Adult-Comic-/Graphic-Novel-Stil, saubere Ink-Outlines, detailreiche aber nicht überladene Gebäude, warme natürliche Farben, glaubwürdige urbane europäische Nachbarschaft, leicht stilisiert und spielerisch, nicht kindlich, nicht fotorealistisch.

**Stadtaufbau – alle Landmarken sichtbar und räumlich verbunden:**
- Ein markanter mehrstöckiger Wohnblock im ruhigen Wohnviertel mit erkennbarer Wohnung und kleinem Balkon; dieser ist die Heimatbasis.
- Eine lebendige Einkaufsstraße mit einem eigenständigen Growshop-Gebäude und einem separaten Seed-/Pflanzenladen. Beide Ladenfronten müssen klar unterscheidbar sein, ohne lesbare Schrift oder Logos.
- Eine erkennbare Wohnstraße als Verbindung zwischen Wohnblock und Einkaufsstraße.
- Ein kleiner Stadtpark mit Bäumen, Bänken, Weg und Grünfläche.
- Ein Warenlager / Logistikgebäude am Rand des Viertels, mit Laderampe und Lieferfahrzeug.
- Eine diskrete, kommunal wirkende Entsorgungsstation in einem Innenhof, sauber und neutral gestaltet.
- Straßen, Gehwege, Kreuzungen, Höfe und Grünstreifen verbinden alle Bereiche zu EINER konsistenten Stadt. Die Wegeführung soll intuitiv sein und genügend freie Flächen um die Gebäude lassen, damit später interaktive Hotspots darübergelegt werden können.

**Komposition:** Wohnblock als visuell gut auffindbarer Anker, Einkaufsstraße als zweiter Schwerpunkt, Park und Lager als klar getrennte Nebenbereiche. Alle genannten Landmarken müssen vollständig im Bild sein und dürfen sich nicht gegenseitig verdecken. Ausreichend ruhige Flächen rund um jeden Ort für spätere Flutter-Hotspots und Beschriftungen. Gebäude und Straßen nicht zu dicht packen. Keine extreme Weitwinkelverzerrung.

**Wichtig – Bild bleibt reine Art-Ebene:** KEINE Texte, Buchstaben, Zahlen, Beschriftungen, Logos, Wasserzeichen, Legenden, Kartenpins, Marker, Buttons, UI-Rahmen, Quest-Symbole, Schloss-Symbole oder eingeblendete Szenen-Namen. Keine falschen Schriftzeichen. Keine separaten Kacheln oder Panels. Keine isometrischen Gebäude-Icons auf einem abstrakten Raster. Das Ergebnis muss eine einzige zusammenhängende Stadtillustration sein, die direkt als vollflächiger 16:9-Spielhintergrund verwendet werden kann.

**Stil-Konsistenz:** orientiere dich an der bestehenden GrowCrafter Academy 2D-Comic-Spielwelt: klare Silhouetten, warme gedämpfte Grüntöne, erdige Braun- und Sandtöne, dezente Akzentfarben, kräftige aber kontrollierte Konturen, gut lesbare Gebäudeformen. Nicht im Stil eines Brettspiels, nicht pixel art, nicht Anime, nicht 3D-Render.

## Gemini image prompt – production master (English)

Create one premium, seamless 2D comic-game city map background for GrowCrafter Academy, a mature mobile simulation game. This is ONLY the illustrated background layer for a later interactive navigation screen, NOT a finished user interface.

**Canvas and camera:** exact 16:9 landscape composition, preferably 2560×1440. Wide isometric three-quarter bird's-eye view, high enough to read the complete neighborhood layout while keeping buildings recognizable. Show the entire compact European urban district inside the canvas with safe margins. Keep one consistent camera angle, perspective, scale, line weight, lighting direction and architectural language across every building.

**Art direction:** hand-illustrated mature graphic-novel / 2D comic game art, confident clean ink outlines, appealing architectural detail, controlled texture, warm natural daylight, muted greens, earthy browns, sandstone, warm brick and restrained accent colors. Polished premium game background, visually rich but not cluttered, grounded contemporary European neighborhood. Stylized, not childish, not photorealistic, not 3D-rendered, not pixel art, not anime.

**Required connected landmarks – all must be clearly visible and individually recognizable:**
1. A distinctive multi-storey residential apartment block in a quiet residential quarter. Include one clearly visible small balcony and a recognizable home/apartment entrance; this is the player's home base.
2. A lively shopping street with TWO separate storefront buildings: a specialist grow equipment shop and a separate seed / plant shop. Make their facades and entrances visually distinct through architecture and window displays only. Do not write signs or brand names.
3. A residential street connecting the apartment block to the shopping street.
4. A compact neighborhood park with trees, benches, winding footpaths and a small green open space.
5. A warehouse / logistics building near the edge of the district, with loading bay, stacked delivery crates and one delivery van.
6. A discreet, clean municipal disposal / recycling station in a shared courtyard, visually neutral and not dominant.
7. A clearly readable street network with sidewalks, crossings, courtyards, planted strips and connecting paths. All landmarks must belong to ONE coherent city, not separate floating dioramas.

**Composition and usability:** make the apartment block the primary visual anchor and the shopping street the secondary anchor. Keep the park and warehouse in separate, easy-to-distinguish areas. Do not crop or hide any required landmark. Leave calm, uncluttered open space around each landmark so Flutter can place interactive hotspots, labels, lock states and the current-player marker on top later. Roads and paths should visually suggest how the player moves between places. Avoid extreme wide-angle distortion, dense roof clutter, overlapping buildings and tiny unreadable details. Maintain good contrast at phone-screen scale.

**Strict background-only rules:** no text, no letters, no numbers, no readable signs, no logos, no watermark, no legend, no map pins, no markers, no quest icons, no lock icons, no buttons, no menus, no UI panels, no borders, no scene names, no labels, no interface elements, no speech bubbles. Do not invent gibberish writing. Do not render separate building cards or icons on a board-game grid. The final output must be a single continuous full-bleed city illustration that can be used as a 16:9 game background, with all interactive UI added separately in code.

**Consistency reference:** match the existing GrowCrafter Academy 2D comic world: readable silhouettes, warm muted green and earth-tone palette, controlled dark outlines, detailed but clean architecture. The city should feel like a believable neighborhood in the same game universe as the existing living-room, bedroom/grow-tent and shop scenes.

## Generierungs- und Freigabeablauf

- Quelle bleibt der verbindliche Gemini-Asset-Workflow.
- Zuerst 1 Masterbild generieren, dann auf Perspektive, Gebäudeklarheit, Landmarken-Vollständigkeit und Platz für Hotspots prüfen.
- Nach Freigabe durch den Nutzer über ASSETS · Process One Scene importieren; keine manuelle Umgehung der Pipeline.
- Erst nach technischer QA, Sichtprüfung und Nutzerfreigabe in Runtime-Manifest als approved aufnehmen.
- Zielpfad und Szenen-Zuordnung vor dem Import mit dem Asset-Workflow abstimmen; die Stadtkarte ist ein globales UI-/World-Navigationsasset und keine neue kanonische Szene.

## Umsetzungsschritte

1. Aktuellen Quality-Run stabilisieren; keine neue Navigationsfunktion auf fehlerhaftem Teststand aufbauen.
2. C01-Walkcycle und verbleibende A0-Animationen abschließen.
3. Stadtkarte als separaten Task in MVP-Plan aufnehmen und Master-Artwork generieren/freigeben.
4. Navigationsscreen mit responsiven Hotspots, echten Szenen-IDs, Unlock-State und Zurück-Navigation implementieren.
5. Tests: Szenen-ID-Mapping, gesperrte Orte, Shop-Routen, Zurück-Navigation, Touchflächen, 16:9-/Tablet-Layout, Reduced Motion.
6. Erst danach weitere Szenen-/Audio-/Performance-Abnahme fortsetzen.

## Abnahmekriterien

- Eine einzige stimmige 16:9-Stadtillustration; alle vorgesehenen Landmarken sichtbar.
- Kein eingebrannter Text und keine UI-Elemente im Bild.
- Alle klickbaren Orte verwenden kanonische Szenen-IDs und vorhandene Freischaltregeln.
- S01/S02 öffnen ihre bestehenden Shop-Screens; S03/S04/S07/S08/S09/S10 führen in die vorgesehenen Flows.
- S05/S06 sind ausschließlich kurze, nicht-interaktive Übergangssequenzen. Beim Wechsel zwischen anwählbaren Orten durchquert der Charakter die jeweilige Szene kurz im Bild; anschließend wird das eigentliche Ziel geladen. Sie werden niemals als eigenständige begehbare Orte oder City-Map-Hotspots angeboten.
- Keine unbeabsichtigte Änderung an Save-Schema oder Simulationszustand beim Öffnen/Schließen der Karte.
- Sichtprüfung auf echtem Android-Gerät abgeschlossen.


## Repository-Audit (2026-12-18)

- `WorldStageScreen` ist bereits als Dashboard-Hauptscreen in `MyApp` verdrahtet. Die Stadtkarte bleibt ein zusätzlicher Navigationsscreen und darf diese Route nicht ersetzen.
- Der Karten-Shortcut in `WorldStageScreen` öffnet jetzt die eigene Route `CityMapScreen`. Das bisherige Bottom-Sheet bleibt nur als Fallback für isolierte Screen-Aufrufe ohne App-Routing-Callback bestehen.
- `docs/assets/SCENE_REGISTRY.md` definiert zehn kanonische IDs. `lib/game/scene_manager.dart` enthält die kanonischen Szenen-IDs. S05/S06 sind als reine Übergangssequenzen klassifiziert und keine Navigationsziele; S07/S08 werden abhängig von Runtime-Art und Gameplay-Freigabe behandelt.
- Im aktuellen Runtime-Manifest ist kein freigegebenes Stadtkarte-Artwork nachgewiesen. Die Karten-Hotspot-Koordinaten werden deshalb erst nach Generierung, Import und visueller Freigabe des Masterbilds festgelegt.
- `WorldStageScreen`-Hauptscreen-Integration bleibt unverändert. MAP-01 darf ausschließlich einen zusätzlichen Karten-Screen und die Rückkehr zur vorherigen Szene/Route ergänzen.


## Stadtkarten-Assetpaket – Import- und Verarbeitungsvertrag (2026-12-18)

### Paketstruktur und stabile Asset-IDs

Das Stadtpaket ist ein globales World-/UI-Asset und **keine Szene**. Es darf deshalb nicht über den bestehenden Workflow `ASSETS · Process One Scene` mit einer künstlichen Scene-ID importiert werden: Dieser Workflow validiert gegen `SCENE_REGISTRY`, verarbeitet Szenenquellen unter `game_assets/scenes/<SceneId>/` und ist auf freigestellte Szenen-Sprites ausgelegt. Eine Stadtkarte ist dagegen eine opake Hintergrundfläche mit mehreren LOD- und FX-Ebenen.

Vorgesehene Runtime-Zielstruktur (Asset-IDs sind technische Asset-Schlüssel, keine Scene-IDs):

```text
game_assets/scenes/city_map/
  source/
    city_master_original.<ext>
    city_nw_original.<ext>
    city_ne_original.<ext>
    city_sw_original.<ext>
    city_se_original.<ext>
    l3_occlusion_original.<ext>
    fx_night_original.<ext>
    fx_rain_original.<ext>
  runtime/
    city_master.webp
    city_nw.webp
    city_ne.webp
    city_sw.webp
    city_se.webp
    l3_occlusion.png
    fx_night.webp
    fx_rain.webp
  city_map_manifest.json
  README.md
```

Die `source/`-Originale bleiben unverändert als nachvollziehbare Importquelle erhalten. Runtime-Dateien werden deterministisch aus ihnen erzeugt. Das Paket umfasst verbindlich 15 Assets gemäß `game_assets/scenes/city_map/city_map_manifest.json`; fehlende Pflichtdateien blockieren den Import.

### Erweiterung der bestehenden Asset-Actions

Der Stadtimport wird in die bestehende manuelle GitHub Action **`ASSETS · Process One Scene`** integriert. Die Action besitzt bereits getrennte Importzweige für Szenen und Character-Pakete; die Eingabe `asset_source` erhält zusätzlich `city_map`. Damit bleibt die Bedienung zentral, während der Stadtimport als isolierter Job mit eigenem Validator und Zielpfad läuft.

- `scene`: unveränderter Szenenimport über Scene Registry, Szenenmanifest und bestehende Transfer-/Processing-Pipeline.
- `characters`: unveränderter Character-Import über Character-Manifest, Frame-Slicing, Magenta-Keying und transparentes WebP.
- `city_map`: separates World-Paket aus dem dedizierten Drive-Ordner `1I9XhoTxVGTqNCPG_-XgGsBpBolG0VXOH`; keine Scene-ID, keine Änderung an Scene Registry oder Save-Daten.
- Gemeinsame Action-Abnahme: eigener Unit-Test, Dry-Run-Option, Importbericht als Workflow-Artefakt und begrenzter Commit ausschließlich unter `game_assets/scenes/city_map/`.

Der World-Importer ordnet die 15 Asset-Keys über eindeutige Quellnamen zu, prüft Bilddekodierung, 16:9-Master, Sprite-Grid-Divisibilität sowie die Master-Abmessungen der vollflächigen Occlusion-/FX-Ebenen. Er berechnet SHA-256 für Quelle und Runtime-Ausgabe. Master/Quadranten werden als WebP ausgegeben; Magenta wird bei den drei Sprite-Sheets und der Occlusion-Maske transparent gesetzt; die Occlusion und alle Sprite-Sheets werden lossless WebP, die schwarzen FX-Hintergründe bleiben für `BlendMode.screen` erhalten.

Die bestehende Character-Verarbeitung bleibt in ihrem eigenen Branch der gemeinsamen Action und wird nicht auf World-Dateien umgebogen. Die Character-Freigabe-Action bleibt ausschließlich für Charaktere zuständig. World-Import setzt nur `imported` und `technically_validated`; visuelle Prüfung und Runtime-Freigabe bleiben ein separater manueller Gate.

### Bildverarbeitung / LOD-Regeln

| Asset-Key | Validierung | Runtime-Verarbeitung |
|---|---|---|
| `city_master` | exakt 16:9; erwartete Referenzgröße 2560×1440, sofern die tatsächliche Datei dies bestätigt | Vollflächiges WebP, keine Skalierung oder Beschnitt ohne dokumentierte Entscheidung |
| `city_nw/ne/sw/se` | Quadranten-Reihenfolge und tatsächliche Maße prüfen; Perspektive/Alignment gegen Master visuell prüfen | WebP; keine automatische Annahme eines 2×2-Crops, keine unbemerkte Dehnung; Viewport-/UV-Mapping separat im Manifest |
| `l3_occlusion` | Pixelmaße müssen exakt dem Master entsprechen; Alpha-/Graustufenkanal und Wertebereich prüfen | Verlustfreie PNG- oder lossless-WebP-Maske; niemals JPEG oder verlustbehaftete Kompression; keine Skalierung, Filterung oder Farbkorrektur |
| `fx_night`, `fx_rain` | Abmessungen und Alpha-Kanal gegen Master prüfen; transparente Bereiche müssen erhalten bleiben | Alpha-erhaltendes PNG/lossless WebP; FX als getrennte, abschaltbare Ebene |
| weitere FX-/Overlay-Dateien | eigener Asset-Key und deklarierter Blend-Modus, Pivot/Viewport und Abmessungsvertrag erforderlich | keine automatische Aufnahme in Runtime, bis der Vertrag und die QA bestätigt sind |

Für alle Ebenen gilt: gleiche Canvas-Abmessungen wie Master, sofern sie als vollflächiges Overlay definiert sind. Abweichende Abmessungen benötigen explizite normalisierte Bounds im Manifest. Die Tiefenmaske muss pixelgenau deckungsgleich bleiben; sie darf weder auf Mastergröße hochskaliert noch aus dem Masterbild abgeleitet werden. Der Rendervertrag legt die Layer-Reihenfolge fest: Master → LOD-Quadrant (bei Zoom) → dynamische Weltobjekte → FX entsprechend Blend-/Depth-Vertrag → UI-Hotspots. `l3_occlusion` steuert die Verdeckung von dynamischen Objekten und wird nicht als sichtbares Bild über die Karte gelegt.

### Manifest- und Freigabestatus

`city_map_manifest.json` enthält mindestens:
- `schema_version`, `package_id`, `source_order`, `assets[]`
- je Asset: `asset_id`, `source_filename`, `source_sha256`, `source_width`, `source_height`, `runtime_path`, `runtime_format`, `runtime_sha256`, `alpha_mode`, `role`, `status`
- für Quadranten: `lod_level`, `quadrant`, `master_bounds_normalized`
- für Masken/FX: `blend_mode`, `layer_order`, `alignment_reference`
- Paketstatus getrennt nach `imported`, `technically_validated`, `visual_review` und `runtime_approved`.

Der Import-Workflow darf ausschließlich `imported` und `technically_validated` setzen. `visual_review` und `runtime_approved` bleiben bis zur Sichtprüfung durch Nutzer/Antigravity offen. Import bedeutet ausdrücklich keine Gameplay-Freigabe.

### Noch benötigte Eingabe

Die im Chat genannten Dateinamen beschreiben zwei unterschiedliche Fünfer-Sets (z. B. `REF34B6007.jpg` / `FBNTi4DtA3c6uSbm.jpg` als Mastervarianten). Die Binärdateien selbst sind hier noch nicht abrufbar. Vor einem echten Import müssen die finale Mastervariante und die zugehörigen vier Quadranten eindeutig zusammen in einem Drive-Ordner liegen. Die noch angekündigten Occlusion-/Nacht-/Regen-Dateien können später demselben Paketordner hinzugefügt und mit einem erneuten Importlauf ergänzt werden.


## Overlay-Sandwich und Rendervertrag (Nutzerdefinition, 2026-12-18)

### Sechs Overlay-/FX-Bilder

| Asset-Key | Ebene | Quelllayout | Inhalt / Verarbeitung |
|---|---|---|---|
| `l2_traffic` | `l2_dynamic` | 4×2 Sprite-Grid, Chroma-Key `#FF00FF` | Alltagsverkehr. Reihe 1 fährt SO, Reihe 2 NO. `flipX` erzeugt SW/NW-Gegenrichtungen. |
| `l2_special_vehicles` | `l2_dynamic` | 3×2 Sprite-Grid, Chroma-Key `#FF00FF` | Straßenbahn, Polizeistreifenwagen, Lieferwagen; Front-/Heckansicht. Die vier Richtungen werden über `flipX` abgeleitet, sofern die Zellgrafiken dies visuell tragen. |
| `l2_event_props` | `l2_dynamic` / oberer Welt-Layer | 4×2 Sprite-Grid, Chroma-Key `#FF00FF` | Reihe 1: 4-Frame-Vogelschwarm-Loop. Reihe 2: Polizeimannschaftswagen, Baustellenabsperrung, Gabelstapler/Palette, Teich-Glitzer-Patch. Vögel werden oberhalb der Occlusion-Maske gerendert. Statische Props erhalten eigene World-Positionen. |
| `l3_occlusion` | `l3_occlusion` | 1:1-Vollbild, Chroma-Key `#FF00FF` | Gebäude, Bäume, Zäune und Laternen als Vordergrundmaske. Magenta wird transparent ausgestanzt; verbleibende Pixel müssen pixelgenau zum Master ausgerichtet sein. |
| `l4_fx_night` | `l4_fx_light` | 1:1-Vollbild, schwarzer Hintergrund `#000000` | Nachtbeleuchtung, ohne Chroma-Keying; `BlendMode.screen`. Opacity an In-Game-Uhrzeit koppeln; dezente blaue Abend-/Nacht-Tönung separat als Farb-Multiply steuern. |
| `l4_fx_rain` | `l4_fx_light` | 1:1-Vollbild, schwarzer Hintergrund `#000000` | Regen-/Licht-FX, ohne Chroma-Keying; `BlendMode.screen`. Wetterzustand steuert Opacity/Playback. |

### Verbindliche Render-Prioritäten

1. `priority 0`: `l1_base` – Master Clean Plate.
2. `priority 10 + y.toInt()`: `l2_dynamic` – fahrende Fahrzeuge, Straßenbahn und dynamische Weltobjekte, nach Welt-Y sortiert.
3. `priority 5000`: `l3_occlusion` – pixelgenaue Vordergrundmaske über dynamischen Objekten.
4. `priority 6000`: Vögel und Wolkenschatten – ausdrücklich über der Occlusion-Maske.
5. `priority 7000`: `l4_fx_light` – Nacht-/Regen-Lichtlayer mit `BlendMode.screen`.

Die Event-Props aus Reihe 2 von `l2_event_props` werden als normale Weltobjekte nach ihrer tatsächlichen Y-Position einsortiert, sofern sie hinter/zwischen den Vordergrundobjekten verschwinden sollen. Nur der Vogelschwarm und explizit als Dach-/Himmel-Layer deklarierte Effekte erhalten die feste Priorität 6000. So wird verhindert, dass beispielsweise der Gabelstapler pauschal vor Gebäuden gezeichnet wird.

### Chroma-Key-Verarbeitung und Sonderfall Straßenbahnschienen

- `#FF00FF` ist bei den drei Sprite-Sheets und der Occlusion-Maske ein reiner Key-Farbwert. Die Pipeline entfernt ihn mit definierter Toleranz/Edge-Matting; keine globale Ersetzung ähnlicher Magenta-Farben ohne Sichtprüfung.
- Für `l3_occlusion` muss der Key nach der Freistellung vollständig transparent sein. Das Ergebnis wird als verlustfreie PNG-Datei ausgegeben; keine JPEG-Kompression, keine Skalierung, kein Resampling und kein Farbprofil-Shift.
- Die dunklen Schienenlinien im Magenta-Bereich des Occlusion-Quellbilds werden vor dem Keying gezielt vollständig auf `#FF00FF` gesetzt. Diese Bereinigung wird als reproduzierbarer, dokumentierter Verarbeitungsschritt ausgeführt und im Importbericht mit Anzahl/Bounding-Box der bearbeiteten Pixelregion festgehalten. Keine manuelle Änderung am Original.
- Für schwarze Hintergründe der beiden FX-Bilder wird ausdrücklich **kein** Chroma-Keying durchgeführt. Schwarz bleibt als BlendMode-screen-Hintergrund erhalten.
- Sprite-Grid-Zellen werden erst nach Prüfung der tatsächlichen Quellabmessungen und gleichmäßigen Zellteilung geschnitten. Grid-Ränder, Padding und Pivot-/Ankerpositionen sind im Manifest zu dokumentieren.

### Runtime- und Importstatus

Die sechs Overlay-Dateien ergänzen die fünf Karten-/LOD-Grundbilder; sie ersetzen diese nicht. Der Import ist inkrementell: fehlende optionale Layer bleiben `pending`, bereits validierte Dateien behalten ihren Hash und werden bei Folgeimporten nicht unnötig neu verarbeitet. Manifeststatus unterscheidet `source_received`, `imported`, `technically_validated`, `visual_review` und `runtime_approved`. Keine Action setzt ohne Sichtprüfung `runtime_approved`.

Die vom Nutzer genannte Drive-Ordner-ID ist `1I9XhoTxVGTqNCPG_-XgGsBpBolG0VXOH`. Live-Download war beim Dokumentationsschritt nicht verfügbar; daher sind noch keine tatsächlichen Quellabmessungen, Grid-Zellmaße, Hashes oder visuellen Freistellungsresultate verifiziert.


## Manifest-/Summary-Qualitätsvertrag für neue Stadt-Animationen

Das Manifest ist die maschinenlesbare technische Quelle; die Import-Summary ist der menschenlesbare Import-/QA-Bericht. Beide müssen dieselben Asset-IDs und Statuswerte verwenden.

Für zusätzliche Animations-Overlays gilt:
- eigene stabile Asset-ID in snake_case; keine Wiederverwendung einer bestehenden Asset-ID;
- Quelldatei, Quellformat, Byte-Größe, Pixelmaße, SHA-256, Runtime-Pfad/-Format/-Hash;
- Sprite-Grid: Spalten, Reihen, Frame-Anzahl, Frame-Breite/-Höhe, FPS, Loop-Flag, Frame-Padding und Pivot;
- Platzierung: Anchor-Typ, normalisierter Pivot und normalisierte Bounds in der Master-Karten-Koordinate;
- Rendering: Layer, Prioritätsregel, Y-Sortierung oder feste Foreground-Priorität, Blend-Modus und Alpha-Vertrag;
- Validierung getrennt nach Quelle, technischem Import, Frame-/Loop-QA, visueller Prüfung und Runtime-Freigabe.
Nicht gemessene Werte sind null bzw. pending; niemals aus einer Beispielgrafik ableiten.

Die Summary muss pro Lauf erwartete/gefunden/validierte/importierte/fehlgeschlagene Dateien, Action-Run und Commit, Asset-IDs, Maße/Hashes, Runtime-Pfade, QA-Ergebnisse, Blocker und nächste Schritte enthalten. Sie ist kein zweites Manifest und darf technische Werte nicht unabhängig erfinden.

Der aktuelle Importer akzeptiert genau die 15 im Manifest deklarierten Assets einschließlich der vier zusätzlichen RGBA-Animations-Sheets. Alle vier Animationen müssen echte Alpha-Transparenz besitzen; Magenta-Keying ist auf sie nicht anzuwenden.


## MAP-01 – Integrationsstand (18.12.2026)

- `lib/ui/game/city_map_screen.dart` zeigt das vorhandene Master-Artwork und aktive Ziele für Wohnung (`S03`), Growshop (`S01`), Seedshop (`S02`) und Stadtpark (`S08`). Warenlager (`S09`), Balkon (`S07`) und Entsorgungsstation (`S10`) bleiben bis zur jeweiligen Runtime-Freigabe gesperrt.
- `WorldStageScreen` öffnet die eigene Kartenroute über den HUD-Shortcut. Die App-Routen führen S01/S02 in die bestehenden Shop-Screens und die übrigen Ziele in die aktive World-Szene. S10 bleibt bis zum echten Save-State-Nachweis von mehr als 50 g trockener Ernte deaktiviert und zeigt den lokalisierten Freischaltgrund.
- Das Masterbild wird zunächst als Review-Vorschau aus `game_assets/scenes/city_map/l1_base/` gebündelt. Es wurde nicht in `game_assets/runtime/manifest.json` als approved eingetragen; visuelle Prüfung und Runtime-Freigabe bleiben getrennt.
- Die fünf Hotspot-Koordinaten sind provisorische Startwerte. Vor Release müssen sie anhand des tatsächlichen Masterbilds kalibriert und auf 16:9-Smartphone-/Tablet-Layouts visuell geprüft werden.
- S05 und S06 sind reine Übergangsszenen und keine `SceneId`-Ziele der City Map. S08 ist als WorldStage-Spielort integriert. S07 bleibt bis zum Runtime-Art-Import gesperrt. S04 bleibt ein Innenraumzugang über die Wohnungs-/Home-Landmarke.
- Widget-Tests für die fünf Ziele und die Zurück-Aktion wurden ergänzt. CI und Geräte-Sichtprüfung sind noch nicht bestätigt.
