# GrowCrafter Academy – City Map Import Summary

**Kanonischer Zielpfad:** `game_assets/scenes/city_map/`  
**Drive-Ordner:** `1I9XhoTxVGTqNCPG_-XgGsBpBolG0VXOH`  
**Manifest:** `game_assets/scenes/city_map/city_map_manifest.json`  
**Action:** `ASSETS · Process One Scene` → `asset_source=city_map`

## Paketumfang

15 Assets: 5 Base/LOD, 7 dynamische Assets (3 vorhandene Sprite-Sheets + 4 zusätzliche RGBA-Animationen), 1 Occlusion-Maske und 2 Screen-FX-Layer.

| Gruppe | Assets |
|---|---|
| L1 Base/LOD | city_master, city_nw, city_ne, city_sw, city_se |
| L2 Dynamic | l2_traffic, l2_special_vehicles, l2_event_props, city_pedestrians_walk, city_cyclist_ride, city_fountain_loop, city_rooftop_steam |
| L3 Occlusion | l3_occlusion |
| L4 FX | l4_fx_night, l4_fx_rain |

## Importvertrag

- Alle Runtime-Dateien werden unter `game_assets/scenes/city_map/` abgelegt und als WebP exportiert.
- Magenta-Keying gilt ausschließlich für die drei Keyed-Sheets und die Occlusion-Maske.
- Die vier zusätzlichen Animationen müssen echte RGBA-Transparenz besitzen; Alpha wird erhalten.
- Nacht-/Regen-FX behalten ihren schwarzen Hintergrund und werden zur Laufzeit mit Screen-Blending gerendert.
- Sprite-Grids, Frame-Dimensionen, Quellgrößen und SHA-256 werden aus den tatsächlichen Dateien gemessen. Keine Schätzwerte.
- LOD-Bounds/Pixelalignment und Occlusion-Registrierung bleiben bis zur visuellen Prüfung offen.
- Technische Validierung, visuelle Prüfung und Runtime-Freigabe sind getrennte Gates.

## Status

- Manifest für alle 15 Assets angelegt; technische/visuelle/Runtime-Freigabe weiterhin **pending**.
- Importer und Action auf den kanonischen Zielpfad umgestellt.
- Ein echter Drive-Import wurde mit dieser 15-Asset-Version noch nicht erfolgreich nachgewiesen.
- Der vorherige Importlauf scheiterte, weil die heruntergeladenen Dateien nicht die erwarteten logischen Quelldateinamen hatten. Der Importer verlangt jetzt die 15 im Manifest deklarierten Dateinamen und bricht bei fehlenden/mehrdeutigen Quellen sicher ab.
- Die Workflow-Action muss nach dem Commit mit `asset_source=city_map` zuerst als Dry-run ausgeführt werden. Erst danach regulär importieren.
- Keine visuelle Abnahme und keine Runtime-Freigabe erteilt.
