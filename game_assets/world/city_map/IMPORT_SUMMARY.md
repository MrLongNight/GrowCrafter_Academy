# GrowCrafter City Map – Import Summary

**Status:** `importer_implemented_pending_drive_run`  
**Drive-Ordner:** `1I9XhoTxVGTqNCPG_-XgGsBpBolG0VXOH`  
**Manifest:** `game_assets/world/city_map/city_map_manifest.json`  
**Stand:** 2026-12-18

## Paketumfang

### Grundkarte / LOD
- Master Clean Plate (16:9, erwartete Referenz 2560×1440; tatsächliche Maße noch zu verifizieren)
- Vier Detail-Quadranten: NW, NE, SW, SE

### Sechs Overlay-Bilder
1. `l2_traffic`: 4×2 Sprite-Grid, Magenta-Key, Fahrtrichtungen SE/NE plus FlipX
2. `l2_special_vehicles`: 3×2 Sprite-Grid, Magenta-Key, Straßenbahn/Polizei/Lieferwagen
3. `l2_event_props`: 4×2 Sprite-Grid, Magenta-Key, Vogelschwarm und vier Event-Props
4. `l3_occlusion`: Vollbild-Tiefenmaske, pixelgenau zur Master-Clean-Plate
5. `l4_fx_night`: Vollbild-FX, schwarzer Hintergrund, BlendMode.screen
6. `l4_fx_rain`: Vollbild-FX, schwarzer Hintergrund, BlendMode.screen

## Render-Reihenfolge

| Priorität | Inhalt |
|---:|---|
| 0 | Master Clean Plate |
| 10 + Y | Dynamische Fahrzeuge, Straßenbahn und Y-sortierte Props |
| 5000 | Occlusion-Maske |
| 6000 | Vögel und Wolkenschatten |
| 7000 | Nacht-/Regen-Licht-FX |

## Import- und QA-Regeln

- Magenta `#FF00FF` wird nur bei den drei Sprite-Sheets und der Occlusion-Maske ausgestanzt.
- Schwarze Hintergründe der Nacht-/Regen-FX bleiben erhalten; kein Chroma-Keying.
- Die Occlusion-Maske wird verlustfrei als PNG verarbeitet, nicht skaliert und nicht resampelt.
- Die Schienenlinien im Magenta-Bereich der Occlusion-Quelle müssen gezielt auf Magenta bereinigt werden, damit die Tram nicht unter den Schienenlinien verschwindet.
- Sprite-Grid-Zellmaße, Padding, Pivots, Master-/Quadranten-Bounds und tatsächliche Abmessungen werden erst anhand der Quelldateien festgelegt.
- Import, technische Validierung, visuelle Freigabe und Runtime-Freigabe bleiben getrennte Status.

## Aktueller Blocker

Die Drive-Ordner-ID ist bekannt, aber in der aktuellen Arbeitsumgebung ist kein Live-Google-Drive-Download verfügbar. Daher sind die Originaldateien noch nicht importiert; Hashes, Abmessungen, Alpha-Kanäle, Zellgrößen und Pixelalignment sind unbestätigt.

## Nächster Schritt

Drive-Transfer für den Ordner aktivieren bzw. die Quelldateien als Upload bereitstellen. Danach die dedizierte GitHub Action `ASSETS · Import City Map` implementieren und einen Dry-Run mit vollständigem Importbericht ausführen.
