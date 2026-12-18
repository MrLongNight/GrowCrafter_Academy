# GrowCrafter City Map – Import Summary

**Paketstatus:** importer_implemented_pending_drive_run  
**Letzte Aktualisierung:** 2026-12-18  
**Drive-Ordner:** 1I9XhoTxVGTqNCPG_-XgGsBpBolG0VXOH  
**Manifest:** game_assets/world/city_map/city_map_manifest.json  
**Import-Action:** ASSETS · Process One Scene → asset_source=city_map

## Zweck und Geltungsbereich

Diese Datei ist der lesbare Projektstatus. Sie ersetzt nicht das technische city_map_manifest.json. Das Manifest ist die maschinenlesbare Quelle für IDs, Dateipfade, Maße, Hashes, Layer, Animationen und Freigaben.

## Paketbestand

### Basis und LOD
- city_master: zusammenhängende 16:9-Masterkarte.
- city_nw, city_ne, city_sw, city_se: vier Detail-Quadranten. Bounds und Pixelalignment werden aus den echten Quelldateien gemessen, nicht aus einer angenommenen 2×2-Aufteilung abgeleitet.

### Vorhandene sechs Overlay-/FX-Assets
- l2_traffic: 4×2 Verkehrsspritesheet, SE/NE plus FlipX.
- l2_special_vehicles: 3×2 Spezialfahrzeuge, SE/NE plus FlipX.
- l2_event_props: 4×2 Vogelschwarm und vier World-Props.
- l3_occlusion: pixelgenaue Vollbild-Verdeckungsmaske.
- l4_fx_night: Nachtlicht, schwarzer Hintergrund, BlendMode.screen.
- l4_fx_rain: Regen-/Licht-FX, schwarzer Hintergrund, BlendMode.screen.

### Zusätzliche Animationen
Neue Animationen werden ausschließlich unter animation_overlays.assets[] im Manifest registriert. Jede Animation erhält eine eigene stabile asset_id, Quelldatei, Hashes, Grid-/Frame-Daten, FPS, Loop-Verhalten, Pivot/Anchor, normalisierte Welt-Bounds, Render-Layer und QA-Status. Erstellungs-Prompts und visuelle Produktionsvorgaben werden ausschließlich im zuständigen Chat gepflegt; im Repository verbleiben nur technische Asset-Daten und QA-Ergebnisse.

**Wichtig:** Der aktuelle Importer nimmt exakt die elf definierten Basisdateien an und bricht bei unbekannten Bildern absichtlich ab. Neue Animationen daher noch nicht in den bestehenden Drive-Importordner legen. Erst den Importer um einen dynamischen animation_overlays-Zweig erweitern.

## Verbindliche Render-Reihenfolge

| Priorität | Inhalt |
|---:|---|
| 0 | Master Clean Plate |
| 10 + Welt-Y | Fahrzeuge und normale World-Props, Y-sortiert |
| 5000 | Occlusion-Maske |
| 6000 | Vögel und explizite Himmels-/Foreground-Loops |
| 7000 | Nacht-/Regen-Licht-FX |

Animationen dürfen nur dann feste Prioritäten verwenden, wenn sie explizit als Foreground/Himmel/FX klassifiziert sind. Figuren und Props auf Gehwegen/Straßen müssen mit Welt-Y sortiert werden.

## Manifest-Vorgaben

- Stabile Asset-IDs in snake_case; IDs nie aus Dateinamen oder Reihenfolge zur Laufzeit ableiten.
- Für jede Datei Quelle und Runtime getrennt dokumentieren: Dateiname, Format, Byte-Größe, Pixelmaße, SHA-256, Runtime-Pfad und Runtime-Hash.
- Bei Spritesheets: columns, rows, frame_count, frame_width, frame_height, fps, loop, Padding und konsistenter Pivot.
- Für platzierte Animationen: anchor_type, pivot_normalized, world_bounds_normalized, Render-Layer und Sortierregel.
- Für Vollbild-Layer: Master-Abmessungen und Alignment-Referenz.
- Für Chroma-Key/Alpha: Key-Farbe und Toleranz explizit; Alpha-Kanal bevorzugen. Kein Keying auf schwarzen Screen-FX-Layern.
- Status getrennt führen: source_received, imported, technically_validated, visual_review, runtime_approved.
- Nicht gemessene Werte bleiben null/pending. Keine Maße, Bounds, Hashes oder Freigaben schätzen.

## Summary-Vorgaben

Diese Summary muss bei jedem Importlauf mindestens aktualisieren:
1. Paketstatus, Zeitpunkt, Action-Run/Commit und Quelle.
2. Anzahl erwartet / gefunden / erfolgreich validiert / importiert / fehlgeschlagen.
3. Liste je Asset: ID, Quelle, Maße, Hash-Kurzform, Runtime-Pfad und QA-Status.
4. LOD-/Occlusion-/Overlay-Alignment und bekannte Abweichungen.
5. Animationen: Frame-Anzahl, FPS, Loop, Pivot, Layer/Sortierung.
6. Freigabestatus getrennt nach technischer Validierung, visueller Prüfung und Runtime-Freigabe.
7. Konkrete Blocker und nächster Schritt.

## Aktueller Stand

- Importer und Action-Zweig city_map implementiert.
- Technische Unit-Tests für den Importer ergänzt.
- Echte Drive-Quelldateien wurden mit diesem Update noch nicht abgerufen oder vermessen.
- Reale SHA-256-Werte, Abmessungen, LOD-Bounds und Pixelalignment sind daher noch nicht bestätigt.
- Visuelle Prüfung und Runtime-Freigabe sind nicht erteilt.

## Nächste Schritte

1. Bestehende elf Assets über asset_source=city_map zunächst als Dry-Run prüfen.
2. Nach erfolgreicher Prüfung regulär importieren und den Bericht sichern.
3. Master/Quadranten/Masken visuell pixelgenau prüfen.
4. Zusätzliche Animationen erzeugen, registrieren und erst nach Erweiterung des Importers importieren.
5. Runtime-Integration und Performance-/Reduced-Motion-QA durchführen.
