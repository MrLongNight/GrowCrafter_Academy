# S01 Growshop – Maßstabs- und Integrationsaudit

**Branch:** `main`  
**Untersuchungsumfang:** ausschließlich S01  
**Quellen:** `S01_growshop_layout.json`, `ASSET_IMPORT_INDEX.json`, `scene_layout_config.dart`, `growshop_scene_stage.dart`, `process_game_assets.py`

## Ergebnis

S01 hat keinen einheitlichen, aus der Asset-Geometrie abgeleiteten Runtime-Maßstab. Die sichtbare Größe entsteht derzeit aus mehreren hintereinander geschalteten Regeln:

1. Der Importer normiert jedes Motiv abhängig von `size_class` auf eine technische Canvas.
2. `SceneLayoutSlot.sizeClassFor(reference)` bestimmt unabhängig davon eine Runtime-Kategorie anhand von Slot-ID und Referenz.
3. `maxSpriteWidthFor/maxSpriteHeightFor` legen eine zweite, slotabhängige Begrenzungsbox fest.
4. `BoxFit.contain` skaliert das importierte Bild in diese Box.
5. `slot.scale` skaliert das Ergebnis nochmals.
6. Für einzelne Dateien verschiebt `s01SpriteBottomPadFraction()` zusätzlich die sichtbare Position.

Die folgende Fit-Spalte zeigt den zusätzlichen `BoxFit.contain`-Faktor vor `slot.scale`. Sie beschreibt die Skalierung der gesamten Import-Canvas; Alpha-Leerraum kann die sichtbare Motivgröße weiter verändern.

## Konkrete Abweichungen in S01

| Slot | Importklasse / Canvas | Runtime-Box | BoxFit-Faktor | Layout-Scale |
|---|---:|---:|---:|---:|
| wall_chalkboard | S 260×180 | 300×150 | 0,833 | 1,00 |
| wall_poster | S 260×180 | 125×165 | 0,481 | 1,00 |
| shelf_left_bay_1–4 | S 260×180 | 145×90 | 0,500 | 0,92 |
| shelf_right_bay_1–4 | S 260×180 | 145×90 | 0,500 | 0,92 |
| corner_left_demo_tent | XL 550×720 | 340×560 | 0,618 | 1,00 |
| floor_left_demo_prop – `animated_props_4x4` | S 260×180 | 250×210 | 0,962 | 0,85 |
| floor_left_demo_prop – `floor_props` | M 420×320 | 250×210 | 0,595 | 0,85 |
| floor_window_center | M 420×320 | 250×210 | 0,595 | 0,92 |
| floor_door_umbrella_stand | M 420×320 | 250×210 | 0,595 | 0,88 |
| shopkeeper_behind_counter | L 360×520 | 210×270 | 0,519 | 0,95 |
| shopkeeper_floor_roam | L 360×520 | 220×470 | 0,611 | 0,96 |
| customer_browse_left/right | L 360×520 | 220×470 | 0,611 | 0,96 / 0,95 |
| counter_pos_register | S 260×180 | 95×95 | 0,365 | 0,82 |
| counter_display_right | S 260×180 | 95×95 | 0,365 | 0,78 |
| counter_drink | XS 120×90 | 95×95 | 0,792 | 0,72 |
| counter_small_prop_left/right | XS 120×90 | 95×95 | 0,792 | 0,74 |
| cat_spot_window_floor | S 260×180 | 160×110 | 0,611 | 0,85 |
| shop_glass_door | XL 550×720 | 303×480 | 0,551 | 1,00 |
| door_frame_person_sensor | XL 550×720 | 60×60 | 0,083 | 0,72 |
| wall_security_camera | XL 550×720 | 130×100 | 0,139 | 0,76 |

### Nachgewiesene Problemstellen

- **Ein Slot mischt zwei Importmaßstäbe:** `floor_left_demo_prop` kann S-Assets und M-Assets auswählen. Bei identischer Runtime-Box entstehen Fit-Faktoren von **0,962** bzw. **0,595**. Das S-Motiv wird dadurch vor dem Layout-Scale rund **1,62-mal so groß** dargestellt wie das M-Motiv, sofern ihre Alpha-Auslastung vergleichbar ist.
- **S-Assets werden in XS-Runtimeboxen gezwungen:** Die Theken-Slots `counter_pos_register` und `counter_display_right` importieren S-Canvases (260×180), rendern sie aber in 95×95. Der zusätzliche Fit-Faktor beträgt nur **0,365**. Die XS-Assets der benachbarten Slots haben dagegen **0,792**.
- **Eine XL-Quelle wird für drei völlig verschiedene Runtimeboxen verwendet:** `door_security_4x3` speist Glastür (0,551), Personensensor (0,083) und Kamera (0,139). Das sind keine einheitlichen Größenregeln, sondern drei individuelle Runtime-Korrekturen.
- **Auch gleiche Importklassen haben unterschiedliche Runtime-Faktoren:** z. B. S-Kreidetafel 0,833, S-Poster 0,481 und S-Regalware 0,500.
- **Zusätzliche Hand-Skalierungen** reichen in den Layout-Slots von 0,72 bis 1,00. Sie multiplizieren die bereits unterschiedlichen Fit-Faktoren.
- **Importer-Index-Metadaten sind inkonsistent:** Das JSON deklariert `asset_count: 55`, enthält tatsächlich aber 54 Einträge im `assets`-Array. Das muss beim nächsten Index-Generierungslauf korrigiert werden.

## Konsequenz für die S01-Neugenerierung

Die bestehenden technischen Klassen S/M/L/XL/XS dürfen nicht als Gemini-Größenvorgabe verwendet werden. Für jedes S01-Motiv muss eine konkrete Zielgeometrie in der neuen gemeinsamen Projekteinheit angegeben werden. Die neue globale Vorgabe lautet **120 virtuelle Pixel pro Game-Meter**. Die gesamte S01-Fläche von 1920×1080 entspricht damit **16×9 Game-Metern**. Gemini erhält für jede Neugenerierung denselben globalen Maßstabsauftrag und bestimmt die üblichen Größenverhältnisse der Gegenstände anhand seines Weltwissens; individuelle Realmaßtabellen pro Asset sind nicht erforderlich.

Für S01 ist eine Neugenerierung besonders dort sinnvoll, wo eine einzelne Quelle Motive mit stark unterschiedlichen Zielgrößen bündelt oder ein Slot Assets verschiedener Importklassen mischt. Die S01-Assets können mit einer einheitlichen Gemini-Vorgabe neu generiert werden. Dabei bleiben technische Sheet-/Zellgrößen reine Ausgabecontainer und dürfen die sichtbare Objektgröße nicht bestimmen. Der Importer soll anschließend nur schneiden, freistellen und QA prüfen – nicht die sichtbare Größe erraten oder korrigieren.

## Noch nicht durch dieses Audit belegt

Die Fit-Faktoren beziehen sich auf die importierten Canvasmaße, nicht auf die tatsächlichen Alpha-Bounds der einzelnen Motive. Die Binärbilder der S01-Quellen wurden hier nicht pixelweise vermessen. Daher werden keine exakten sichtbaren Motivgrößen behauptet.
