# Growshop – Korrekturen & Zusatz-Varianten (Integrations-Guide)

Diese Übersicht umfasst **ausschließlich** die nachträglich erstellten Korrekturen, Animations-Loops und Sonder-Varianten für `scenes/S01_growshop/` (ohne unveränderte Basis-Assets und ohne verworfene Erstfassungen).

## 1. Übersicht der Korrekturen & Zusatz-Varianten

| Dateiname (`_NEW.png`) | Raster (`mode`) | Größe | Typ (`change_type`) | Ersetzt / Ergänzt |
| :--- | :--- | :---: | :--- | :--- |
| `shopkeeper_idle__loop4x1__l_NEW.png` | `loop4x1` (4×1) | `l` | `correction` | Ersetzt alte Nr. 15 |
| `shopkeeper_talk__loop4x1__l_NEW.png` | `loop4x1` (4×1) | `l` | `correction` | Ersetzt alte Nr. 16 |
| `customer_hoodie_browse__loop4x1__l_NEW.png` | `loop4x1` (4×1) | `l` | `correction` | Ersetzt alte Nr. 17 |
| `customer_tote_browse__loop4x1__l_NEW.png` | `loop4x1` (4×1) | `l` | `correction` | Ersetzt alte Nr. 18 |
| `shopkeeper_wave__loop4x1__l_NEW.png` | `loop4x1` (4×1) | `l` | `new_addition` | Ergänzt Verkäufer (Begrüßung) |
| `shopkeeper_clipboard__loop4x1__l_NEW.png` | `loop4x1` (4×1) | `l` | `new_addition` | Ergänzt Verkäufer (Inventur/Notizen) |
| `shopkeeper_upper_idle__loop4x2__l_NEW.png` | `loop4x2` (4×2) | `l` | `new_addition` | Ergänzt Verkäufer-Oberkörper (Idle/Mimik) |
| `shopkeeper_upper_talk__loop4x2__l_NEW.png` | `loop4x2` (4×2) | `l` | `new_addition` | Ergänzt Verkäufer-Oberkörper (Sprechen) |
| `shopkeeper_upper_explain__loop4x2__l_NEW.png` | `loop4x2` (4×2) | `l` | `new_addition` | Ergänzt Verkäufer-Oberkörper (Beraten) |
| `shopkeeper_upper_react__loop4x2__l_NEW.png` | `loop4x2` (4×2) | `l` | `new_addition` | Ergänzt Verkäufer-Oberkörper (Reaktion/Jubel) |
| `animated_props__loop4x4__s_NEW.png` | `loop4x4` (4×4) | `s` | `correction` | Ersetzt alte Nr. 27 (4 verschiedene Props) |
| `door_security__loop4x3__xl_NEW.png` | `loop4x3` (4×3) | `xl` | `correction` | Ersetzt alte Nr. 30 (Tür ohne Glocke + Kamera + Sensor) |
| `lights_ceiling_disco_a__full__raw_NEW.png` | `full` (1×1) | `raw` | `special_variant` | Ergänzt Nr. 31 (Disco-Mode A) |
| `lights_ceiling_disco_b__full__raw_NEW.png` | `full` (1×1) | `raw` | `special_variant` | Ergänzt Nr. 31 (Disco-Mode B) |
| `tent_magenta_flare_a__full__raw_NEW.png` | `full` (1×1) | `raw` | `special_variant` | Ergänzt Nr. 32 (Lens-Flare A) |
| `tent_magenta_flare_b__full__raw_NEW.png` | `full` (1×1) | `raw` | `special_variant` | Ergänzt Nr. 32 (Lens-Flare B) |
| `window_rain_streaks_b__full__raw_NEW.png` | `full` (1×1) | `raw` | `animation_variant` | Ergänzt Nr. 33 (Regen-Loop f2) |
| `window_rain_streaks_c__full__raw_NEW.png` | `full` (1×1) | `raw` | `animation_variant` | Ergänzt Nr. 33 (Regen-Loop f3) |
| `window_sunbeams_b__full__raw_NEW.png` | `full` (1×1) | `raw` | `animation_variant` | Ergänzt Nr. 34 (Sonnenstrahlen klein/steil) |
| `window_sunbeams_c__full__raw_NEW.png` | `full` (1×1) | `raw` | `animation_variant` | Ergänzt Nr. 34 (Sonnenstrahlen schmal/kurz) |
| `window_snow_a__full__raw_NEW.png` | `full` (1×1) | `raw` | `new_addition` | Neu Nr. 35 (Schneefall f1) |
| `window_snow_b__full__raw_NEW.png` | `full` (1×1) | `raw` | `animation_variant` | Ergänzt Nr. 35 (Schneefall f2) |

*(Hinweis: Eine dritte Schneefall-Phase `window_snow_c__full__raw_NEW.png` wurde im Chat noch nicht generiert und ist daher bewusst nicht im Manifest enthalten.)*

## 2. Integrationshinweise (Flutter / Flame)

### A. Verkäufer-Oberkörper & Ganzkörper-Loops (`l2_dynamic`)
- **Oberkörper-Sheets (`shopkeeper_upper_*`, 4×2 = 8 Frames):** Mit `anchor: bottom_center` exakt auf der **Theken-Oberkante** (Y-Linie der Ladentheke aus Bild 1) positionieren und hinter der Theken-Occlusion (`l3_occlusion`) rendern. Bei `shopkeeper_upper_react` liegt die Unterkante der aufgelegten Arme direkt bündig auf der Thekenplatte.
- **Ganzkörper-Loops (`shopkeeper_*` & `customer_*`, 4×1 = 4 Frames):** Ebenfalls `anchor: bottom_center` auf der Boden-Y-Linie. Bei den beiden Kunden-Sheets (`customer_hoodie_browse`, `customer_tote_browse`) ist im generierten Sheet ein seitlicher Regalanschnitt mitgezeichnet – beim Slicing/QA kurz prüfen, ob die Figur separat freigestellt oder gezielt vor der linken Regalkante platziert wird.

### B. Mehrfach-Sequenz-Sheets (`animated_props` & `door_security`)
- **Nr. 27 (`animated_props__loop4x4__s_NEW.png`):** Enthält **4 unabhängige 4-Frame-Loops** (jeweils 1 Zeile = 1 eigenes Prop):
  - `f01–f04`: DWC-Blubbereimer (`6 FPS`, Dauer-Loop)
  - `f05–f08`: Schwenkender Clip-Ventilator (`6 FPS`, Ping-Pong-Loop `1→2→3→4→3→2` für sanftes Schwenken)
  - `f09–f12`: Smart-Klima-Controller (`2–4 FPS`, Dauer-Loop)
  - `f13–f16`: Ultraschall-Luftbefeuchter (`5–6 FPS`, Dauer-Loop)
- **Nr. 30 (`door_security__loop4x3__xl_NEW.png`):** Enthält **3 unabhängige 4-Frame-Sequenzen** (jeweils 1 Zeile = 1 Objekt):
  - `f01–f04`: Glastür ohne Glocke (`6–8 FPS`, Einmal-Trigger `f01→f04` beim Eintreten, rückwärts `f04→f01` beim Schließen)
  - `f05–f08`: Überwachungskamera (`2–3 FPS`, Ping-Pong-Loop `f05→f08→f05` mit kurzer Pause an den Endpunkten)
  - `f09–f12`: Türrahmen-Personenerkennungsgerät (horizontal oben auf dem Türrahmen platzieren; `f09` = Standby, `f10–f12` = Auslösung mit rotem LED-Scan beim Betreten)

### C. Layer-4-Licht- & Wetter-Varianten (`l4_fx_light`)
- **Blend-Mode:** Alle 10 neuen Layer-4-Dateien liegen auf reinem Schwarz (`#000000`) im 16:9-Vollbild (`1920×1080`, `anchor: top_left`) und werden zwingend mit **`BlendMode.screen`** (alternativ `BlendMode.plus` bei geringer Opacity) gerendert.
- **Animations-Steuerung:**
  - **Disco-Mode (Nr. 31):** Crossfade oder Takt-Wechsel zwischen `lights_ceiling_disco_a` und `lights_ceiling_disco_b` (ca. `0.5–1.0 s` pro Phase, Opacity `0.65–0.85`).
  - **Lens-Flare (Nr. 32):** Über das Basis-Glow-Overlay (`tent_magenta_glow`) sanft ein- und ausblenden (`tent_magenta_flare_a` ↔ `tent_magenta_flare_b`, Opacity-Tween `0.25–0.65`) für einen lebendigen Lichtreflex beim offenen Demo-Zelt.
  - **Regen & Schnee (Nr. 33 & Nr. 35):** Zyklischer Crossfade zwischen Basis + `b` + `c` (Regen, ca. `4 FPS`) bzw. `window_snow_a` ↔ `window_snow_b` (Schnee, ca. `3 FPS`).
  - **Sonnenstrahlen (Nr. 34):** Langsamer, subtiler Opacity-Wechsel zwischen Basis, `window_sunbeams_b` und `window_sunbeams_c` (z. B. je nach Tageszeit oder langsamer Wolken-Simulation).

## Maschinenlesbare Integrationsdirektiven (Schema v2)

Die Prosa oben bleibt Dokumentation. Ausschließlich dieser gekennzeichnete JSON-Block liefert ergänzende maschinenlesbare Integrationswerte.

```growcrafter-directives
{
  "scene": "S01_growshop",
  "directives": [
    {
      "asset": "shopkeeper_idle_loop",
      "layout": "single_sequence",
      "sequences": [
        {
          "id": "shopkeeper_idle_loop",
          "row": 1,
          "fps": 4,
          "playback": "loop",
          "order": [
            1,
            2,
            3,
            4
          ]
        }
      ]
    },
    {
      "asset": "shopkeeper_talk_loop",
      "layout": "single_sequence",
      "sequences": [
        {
          "id": "shopkeeper_talk_loop",
          "row": 1,
          "fps": 6,
          "playback": "loop",
          "order": [
            1,
            2,
            3,
            4
          ]
        }
      ]
    },
    {
      "asset": "customer_hoodie_browse_loop",
      "layout": "single_sequence",
      "sequences": [
        {
          "id": "customer_hoodie_browse_loop",
          "row": 1,
          "fps": 3,
          "playback": "loop",
          "order": [
            1,
            2,
            3,
            4
          ]
        }
      ]
    },
    {
      "asset": "customer_tote_browse_loop",
      "layout": "single_sequence",
      "sequences": [
        {
          "id": "customer_tote_browse_loop",
          "row": 1,
          "fps": 3,
          "playback": "loop",
          "order": [
            1,
            2,
            3,
            4
          ]
        }
      ]
    },
    {
      "asset": "shopkeeper_wave_loop",
      "layout": "single_sequence",
      "sequences": [
        {
          "id": "shopkeeper_wave_loop",
          "row": 1,
          "fps": 6,
          "playback": "loop",
          "order": [
            1,
            2,
            3,
            4
          ]
        }
      ]
    },
    {
      "asset": "shopkeeper_clipboard_loop",
      "layout": "single_sequence",
      "sequences": [
        {
          "id": "shopkeeper_clipboard_loop",
          "row": 1,
          "fps": 4,
          "playback": "loop",
          "order": [
            1,
            2,
            3,
            4
          ]
        }
      ]
    },
    {
      "asset": "shopkeeper_upper_idle_loop",
      "layout": "single_sequence",
      "sequences": [
        {
          "id": "shopkeeper_upper_idle_loop",
          "row": 1,
          "fps": 4,
          "playback": "loop",
          "order": [
            1,
            2,
            3,
            4,
            5,
            6,
            7,
            8
          ]
        }
      ]
    },
    {
      "asset": "shopkeeper_upper_talk_loop",
      "layout": "single_sequence",
      "sequences": [
        {
          "id": "shopkeeper_upper_talk_loop",
          "row": 1,
          "fps": 6,
          "playback": "loop",
          "order": [
            1,
            2,
            3,
            4,
            5,
            6,
            7,
            8
          ]
        }
      ]
    },
    {
      "asset": "shopkeeper_upper_explain_loop",
      "layout": "single_sequence",
      "sequences": [
        {
          "id": "shopkeeper_upper_explain_loop",
          "row": 1,
          "fps": 6,
          "playback": "loop",
          "order": [
            1,
            2,
            3,
            4,
            5,
            6,
            7,
            8
          ]
        }
      ]
    },
    {
      "asset": "shopkeeper_upper_react_loop",
      "layout": "single_sequence",
      "sequences": [
        {
          "id": "shopkeeper_upper_react_loop",
          "row": 1,
          "fps": 6,
          "playback": "loop",
          "order": [
            1,
            2,
            3,
            4,
            5,
            6,
            7,
            8
          ]
        }
      ]
    },
    {
      "asset": "animated_props_4x4",
      "layout": "row_groups",
      "sequences": [
        {
          "id": "dwc_bucket",
          "row": 1,
          "fps": 6,
          "playback": "loop",
          "order": [
            1,
            2,
            3,
            4
          ],
          "description": "Row 1 [f01–f04]: Transparenter Hydro-DWC-Demo-Eimer (nahtloser Luftblasen- & Wellen-Loop)"
        },
        {
          "id": "clip_fan",
          "row": 2,
          "fps": 6,
          "playback": "ping_pong",
          "order": [
            1,
            2,
            3,
            4,
            3,
            2
          ],
          "description": "Row 2 [f05–f08]: Schwenkender Clip-Ventilator (Kopf schwenkt links→mitte→rechts + drehende Rotorblätter)"
        },
        {
          "id": "climate_controller",
          "row": 3,
          "fps": null,
          "fps_range": [
            2,
            4
          ],
          "playback": "loop",
          "order": [
            1,
            2,
            3,
            4
          ],
          "description": "Row 3 [f09–f12]: Moderner Smart-Klima-Controller (pulsierende Status-LED + wechselnde Balkenanzeige)"
        },
        {
          "id": "humidifier",
          "row": 4,
          "fps": null,
          "fps_range": [
            5,
            6
          ],
          "playback": "loop",
          "order": [
            1,
            2,
            3,
            4
          ],
          "description": "Row 4 [f13–f16]: Kompakter Ultraschall-Luftbefeuchter (aufsteigender, sich auflösender Dampf-Loop)"
        }
      ]
    },
    {
      "asset": "door_security_4x3",
      "layout": "row_groups",
      "sequences": [
        {
          "id": "glass_door",
          "row": 1,
          "fps": null,
          "fps_range": [
            6,
            8
          ],
          "playback": "once",
          "trigger": "on_enter",
          "reverse_playback": "once_reverse",
          "reverse_trigger": "on_close",
          "order": [
            1,
            2,
            3,
            4
          ],
          "description": "Row 1 [f01–f04]: Mattschwarz gerahmte Glastür (ohne Glocke) öffnet nach innen (geschlossen → angelehnt → halboffen → weit offen)"
        },
        {
          "id": "security_camera",
          "row": 2,
          "fps": null,
          "fps_range": [
            2,
            3
          ],
          "playback": "ping_pong",
          "order": [
            1,
            2,
            3,
            4
          ],
          "description": "Row 2 [f05–f08]: Indoor-Überwachungskamera an Wandhalterung (Schwenk links → halblinks → frontal → rechts mit roter LED)"
        },
        {
          "id": "person_detector",
          "row": 3,
          "fps": 6,
          "playback": "loop",
          "order": [
            1,
            2,
            3,
            4
          ],
          "description": "Row 3 [f09–f12]: Horizontales Türrahmen-Personenerkennungsgerät (rote LED Standby → aktiv → roter Erkennungskegel nach unten → Puls)"
        }
      ]
    },
    {
      "asset": "growshop_equipment_action_loops",
      "layout": "row_groups",
      "sequences": [
        {
          "id": "clip_fan",
          "row": 1,
          "fps": null,
          "playback": "loop",
          "order": [
            1,
            2,
            3,
            4
          ],
          "description": "Clip-Ventilator"
        },
        {
          "id": "climate_controller",
          "row": 2,
          "fps": null,
          "playback": "loop",
          "order": [
            1,
            2,
            3,
            4
          ],
          "description": "Klima-Controller"
        },
        {
          "id": "sprayer",
          "row": 3,
          "fps": null,
          "playback": "loop",
          "order": [
            1,
            2,
            3,
            4
          ],
          "description": "Sprühgerät"
        }
      ]
    }
  ]
}
```
