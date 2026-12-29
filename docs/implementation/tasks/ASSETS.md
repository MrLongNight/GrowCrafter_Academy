# Lane `ASSETS` — Sprites, Pipeline & Import-Gates

> Im Chat nur kurz; Details hier.

## `ASSETS-08` · `P0` · `IN_PROGRESS` — Sprite-Größe und Bodenanker automatisch korrigieren
- `process_game_assets.py`: Grid-Zellen, Loop-Sequenzen und Mehrsheet-Animationsgruppen erhalten einen gemeinsamen Skalierungsfaktor und beachten den im Manifest deklarierten Anker (`bottom_center`, `center`, `top_center`, `top_left`, `center_left`, `center_right`). Native Sprite-Pixel werden in allen dynamischen Sprite-Pfaden nicht hochskaliert; verkleinert wird nur bei tatsächlichem Überlauf. Vollständige Layer bleiben pixelinhaltlich unverändert und führen den deklarieren `top_left`-Anker auch korrekt in den Metadaten.
- `assets_meta.json` protokolliert zusätzlich native Zellgröße, tatsächlich angewendeten Skalierungsfaktor, sichtbare Alpha-Bounds, sichtbare Breite/Höhe, Canvas-Belegungsquoten und den Abstand zum Anker. Diese Messwerte sind die Basis für die nachfolgende szenenweise Maßstabskalibrierung.
- Deklarierte Mehrsheet-Windgruppen werden aus `ASSET_MANIFEST.json` / `ASSET_IMPORT_INDEX.json` gelesen. Alle Mitglieder müssen dieselbe Rastergeometrie besitzen; Zell-Ausschnitt und Skalierungsfaktor werden über die ganze Gruppe geteilt. Unvollständige oder abweichende Gruppen brechen sicher ab.
- Processor-Version auf `2.12.0` anheben, damit betroffene Quellen beim nächsten selektiven Lauf neu geplant werden.
- Die Größenklasse definiert nur die Ausgabebox, nicht die reale Motivgröße. Gemini-Prompts brauchen für jedes Motiv/Zell-Set einen konkreten Referenzmaßstab und eine Zielhöhe/-breite; die Pipeline muss die gemessenen Alpha-Bounds daran prüfen und die Größe automatisch ableiten.
- Kalibrierung realer Objekt-Höhen (cm) und Szenen-Pixel-pro-Meter erfolgt einzeln pro Szene. Keine Werte aus bisherigen Hand-`scale`-Werten oder Größenklassen rückrechnen; `x/y` bleiben unverändert. Unbekannte Maße werden als fehlende Kalibrierungsdaten behandelt, nicht geschätzt.
- Gate: ausschließlich S02 mit `force_reprocess` verarbeiten, QA und Vorher-/Nachher-Szenenansichten prüfen und dem Nutzer zeigen. Erst nach Freigabe weitere Szenen reprocessen. Manifest und Summary nicht neu erzeugen.

## `ASSETS-04` · `P0` · `IN_PROGRESS` — Placement S01/S02
- Keine Koordinaten ohne echtes Rendering ändern. Verdacht: S02-Metadaten `anchor_source: top_left` vs. `anchor_applied: center`.
- Fehlender Lauf zu `fdc9f76`: siehe `DEV-07`. Tag im letzten Commit neu auslösen: `[ci:screenshots=s01_growshop,s02_seedshop]`.
- Mit `WORLD-01/05` abstimmen, nicht doppelt ändern.

## `ASSETS-07` · `P0` · `OPEN` — Wachstumssprites aus CC0-3D-Modellen (ersetzt `ASSETS-05`)
- **Scope:** `tools/plant_factory/**`, CI-Workflow, `game_assets/runtime/sprites/**`, Manifest.
- **Schritt 1:** `hemp_bs`, `sativa_plant_mods`, `sativa_plant_fixed` mit fester Kamera, Toon-Shader und Outline als Vergleichsblatt vor dem Zelt-Hintergrund rendern. Nutzer wählt.
- **Schritt 2:** Gewähltes Modell in Phasen Keimling, Vegetativ, Blüte, Reif plus Stressvarianten als WebP rendern.
- Quellen (Google Drive, nie ins Repo): Ordner `1oMDRlh3lT0jID0uW-rYg5fuGXAXGVZG_`. Befunde in `CHAR-06/07` (Git-Historie von `tasks/CHAR.md`, Stand `03657b76`). Lizenzbeleg je Modell ablegen.
- **CI-Prüfung (Commit-Tag):** Vergleichsblatt-Artifact aus dem Blender-CI-Lauf vor Nutzer-Auswahl prüfen; nach Integration der 2D-Wachstumssprites `[ci:screenshots=s04_grow_room,s04_grow_room_open]` ergänzen.

## `ASSETS-06` · `P1` · `OPEN` — Grafik-Lückenliste 1.0
- Exakte Dateiliste mit Größe und Zielpfad: Ernte/UI, für 1.0 nötige `sem*`-Sheets, lesbare `seedshop_products`-Namen. Ohne `clone_*`, `S07`, `S09`.
