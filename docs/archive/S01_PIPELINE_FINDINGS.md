# S01_growshop – Pipeline- und Manifest-Root-Cause-Analyse

**Stand:** 24.12.2026 · Task `P0 · WORLD — S01_growshop auf 100 % bringen & Import-/Manifest-Analyse`  
**Untersuchter Stand:** Branch `main`, Ausgangs-HEAD `9a07bc899ab92dec2adeba4c3a9ff800791b87a2`.

## Ergebnis der S01-Bestandsprüfung

| Prüffeld | Befund |
|---|---|
| Gemini-Quellmanifest | 54 Einträge im `assets[]`-Array; tatsächlich `l0=12, l1=1, l2=26, l3=1, l4=14`. |
| Manifest-Metadaten | `total_assets=55`, Layer-Summe 55 und `l3_occlusion=2`: widersprechen dem eigenen 54er-Array. |
| Importindex | `ASSET_IMPORT_INDEX.assets` enthält 54 Datensätze, aber `asset_count=55`; `scene_metadata.total_assets=55` und Layer-Angaben sind aus dem inkonsistenten Quellmanifest übernommen. |
| Runtime | 298 eindeutige S01-Einträge: `l0_behind=44, l1_base=1, l2_dynamic=225, l3_occlusion=14, l4_fx_light=14`. Alle Runtime-Einträge haben den Status `approved`. |
| L3-Aufschlüsselung | 12 Frames aus `door_security__loop4x3` plus zwei separat verwaltete Terminal-Overlays (`terminal_display_bezel_trans.webp`, `terminal_wall_trans.webp`) = 14. |
| Layout | 27 Slots, 32 Clips, zwei Bewegungs-Tracks. Alle Clip-, Slot-, Track- und Full-Layer-Referenzen lassen sich auflösen. |
| Importwarnungen | Der aktuelle Importindex enthält 56 `legacy filename reference`-Warnungen aus der Markdown-Dateitabelle. Diese werden nur zur Validierung gelesen, nicht als strukturierte Asset-Direktiven angewendet. |

## Konkrete Root Causes

1. **Doppelte, nicht abgeleitete Zählwerte.** `total_assets` und `layer_counts` wurden manuell gepflegt und nicht aus `assets[]` abgeleitet. Die tatsächliche Liste hat 54 Quellen; die Metadaten behaupten 55 und zählen eine zweite L3-Quelle, die im Array nicht existiert.
2. **Überholte Drive-Lineage.** `retained_5_drive_files` führt fünf Quellen auf, die Übersichtstabelle ordnet aber nur vier zu. Die fünfte Quelle `1797155516294.jpg -> door_states__grid2x1__xl_NEW.jpg` ist ein verworfener Tür-Entwurf. Das Manifest führt ihn zugleich unter den ersetzten Nr.-30-Entwürfen; aktiv ist stattdessen `door_security__loop4x3__xl_NEW.jpg`.
3. **Vermischte Asset-Ebenen in der Zählung.** Das Gemini-Manifest zählt Quell-Atlanten/-Bilder. Die Runtime-Registry zählt daraus expandierte Einzelbilder und zwei separat erzeugte Terminal-Overlays. 54 Quell-Einträge und 298 Runtime-Einträge sind daher verschiedene Größen und dürfen nicht gegeneinander als Fehler geprüft werden.
4. **Veraltete L3-Bezeichner.** `door_states_01/02` und `terminal_display_bezel_02_trans_OK.webp` gehören nicht zum aktuellen Runtime-Vertrag. Kanonisch sind die zwölf `door_security_trans_g0{1,2,3}_f0{1..4}.webp`-Frames sowie `terminal_display_bezel_trans.webp` und `terminal_wall_trans.webp`. Der behauptete Sollwert 299 wird vom aktuellen Runtime-Manifest nicht gestützt; der verifizierte Wert ist 298.
5. **Markdown als zweite Asset-Quelle.** Die Zusammenfassung wiederholt alle Dateipfade in einer Legacy-Tabelle. `import_scene_documents.py` und `scene_spec.py` erkennen diese nur als Legacy-Dateinamen und schreiben 56 Warnungen in den Importindex. Pfade, Raster, Frame-Reihenfolge und Ersetzungsbeziehungen gehören ausschließlich in das strukturierte Manifest.
6. **Geometrie ist nicht vollständig datengetrieben.** `S01_growshop_layout.json` enthält Positionen und Tracks, aber keine Sprite-Bounds für die bewegten Tracks. `growshop_scene_stage.dart` leitet deren Größen über Track-ID-Sonderfälle ab; die Fallback-Komposition hatte zusätzlich abweichende Straßen-/Gehweg-Baselines. Türgrößen werden über Slot-ID-Sonderfälle im Layout-Parser begrenzt statt im Export explizit beschrieben.
7. **HUD außerhalb der Stage-Koordinaten.** Der Shop-HUD war als Overlay auf dem gesamten Safe-Area-Stack positioniert, während die Szene selbst in einem zentrierten 16:9-`AspectRatio`-Viewport liegt. Auf abweichenden Viewports konnte das rechte Dock im Letterbox-Rand landen.
8. **FX-Preset wurde korrekt gelesen, aber zu stark eingestellt.** Das Datenmodell und der Renderer berücksichtigen `opacity`; der Normal-Glow war mit 0,80 deutlich stärker als die Disco-Flare mit 0,45 konfiguriert. Das führte zum sichtbaren Magenta-Ausbluten.

## S01-Korrekturen in diesem Task

- Fallback-Straßenverkehr verwendet nun dieselben Referenzlinien wie das Layout: Fahrzeug-Baseline `y=738/1080`, Fußgänger-Baseline `y=756/1080`; Größenverhältnisse entsprechen dem getrennten Straßen-/Gehweg-Lane-Modell.
- Das rechte HUD-Dock (und das linke HUD) wird innerhalb eines zentrierten 16:9-Rahmens positioniert, deckungsgleich mit der Stage.
- `tent_open_glow.opacity` ist von 0,80 auf 0,45 reduziert; die vorhandene Screen-Blend-Pipeline bleibt erhalten.
- Die Glastür bleibt auf `x=1662, y=856, scale=1.0`: Mittelpunkt der rechten Glasscheibe (Mitte 1660,5 px) und Boden-/Schwellenlinie 856 px. Die Größenbegrenzung 175×400 Referenzpixel bleibt explizit regressionstestgeschützt.
- Regressionstests sichern Straßen-/Gehweg-Baselines, Sprite-Proportionen, Türkoordinaten, die 298er-Runtime-Zählung und die Normal-/Disco-Glow-Deckkraft.

## Verbindliche Gemini-Exportvorgaben für künftige Szenen

1. `assets[]` ist die einzige Zählquelle. `total_assets` muss exakt `assets.length` entsprechen; `layer_counts` muss vollständig aus den Einträgen abgeleitet werden. Der Validator muss beide Werte gegenrechnen und bei Abweichung hart fehlschlagen.
2. Jede Quelle erhält eine unveränderliche `id`, eindeutige `source_filename`, eindeutigen `repo_target_path`, `layer`, `mode`, `columns`, `rows`, `frame_count`, `anchor`, `blend_mode`, Hintergrund-Keying und explizite `sequences[]` (Zeile, Reihenfolge, FPS, Playback).
3. Ersetzungen werden ausschließlich als `replaces_or_extends` mit einer existierenden Asset-ID modelliert. Veraltete Drive-Dateien stehen in einer separaten `superseded_sources[]`-Liste mit `superseded_by`; sie dürfen niemals zugleich als retained geführt werden.
4. Layout-Exports liefern pro Slot/Track explizite Referenzpixel-Bounds (Breite/Höhe), Anchor, Position, Scale, Z-/Layer-Reihenfolge, Clip-Fenster und bei Interaktionen `hotspot_bounds`, `destination`, `interaction_id` sowie einen Localization-Key. Keine stillen Renderer-Defaults für Sprite-Größen.
5. FX-Exporte enthalten überprüfbare Opacity-/Blend-Werte und Bedingungen; Tür-/Personen-/Objektanimationen enthalten getrennte Sequenz-IDs und klare Trigger-/Rücksetzbedingungen.

## Verbindliche Import-/Integrationsvorschläge

1. **Vor jedem Merge validieren:** JSON-Schema, eindeutige IDs/Targets, Count-/Layer-Summen, alle `clip:`-/Atlas-/FX-Referenzen, Frame-Kardinalität, Replacement-Graph ohne Zyklen und vorhandene Zielpfade.
2. **Merge mit Lineage statt Altbestand-Akkumulation:** Ein aktuelles Manifest ersetzt für die angeforderte Szene den aktiven Asset-Satz. Fehlende alte Einträge werden nur dann entfernt/archiviert, wenn sie im Replacement-Graph als superseded bestätigt sind. Index-`asset_count` und Metadaten werden nach dem Merge neu berechnet.
3. **Mapping-Audit als Gate:** Nicht gemappte Manifest-Assets, verwaiste Transferquellen und ungelöste Ersetzungen müssen als strukturierte Fehler/Warnungen mit Asset-ID und Quelle erscheinen. Dateiname-Stem-Matching allein genügt nicht; `source_filename` und `repo_target_path` sind gemeinsam zu prüfen.
4. **Markdown nur als Lesedokument:** Keine zweite Pfad-/Count-/Frame-Tabelle. Kurze Szenenübersicht und Interaktionsbeschreibung; strukturierte Werte bleiben im Manifest/Layout. Dadurch verschwinden die Legacy-Dateinamen-Warnungen.
5. **Runtime-Abgleich nach Verarbeitung:** Quell-Asset-Anzahl, expandierte Frame-Anzahl und separat generierte Overlays getrennt ausweisen. Jeder Runtime-Eintrag muss eindeutig auf Quell-ID/Sequenz/Frame zurückführbar sein; doppelte und verwaiste Runtime-Dateien sind Build-Fehler.
6. **Visuelle Regression pro Szene:** Feste Screenshots für 16:9, 4:3 und Hochformat; Prüfpunkte für Glass-Clip, Bodenlinien, Bounding-Boxes, Layer-Occlusion, FX-Opacity und Hotspot-Hitboxen. Import darf keine stillen manuellen Pixel-Offsets voraussetzen.

## Scope-Grenze

Diese Analyse und die S01-Korrekturen ändern keine Importskripte, kein Gemini-Quellmanifest und keine Dateien oder Laufzeitdaten von S02–S10. Die globalen Export-/Importregeln sind konkrete Folgemaßnahmen und werden erst in einem separaten, ausdrücklich freigegebenen Pipeline-Task umgesetzt.
