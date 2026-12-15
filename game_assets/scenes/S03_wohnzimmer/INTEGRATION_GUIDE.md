# GrowCrafter Academy – Wohnzimmer (16:9) Batch-Übersicht

## Allgemeine Stil- & Integrationsregeln
- **Stil:** 2D Adult Comic / Cartoon Game Art mit dunkelbraunen Outlines (`#3B2A20`), flachem Cel-Shading und Lichtquelle oben links.
- **Farbpalette:** Salbeigrau (`#D4DBD7`), helle Eiche (`#C28E5C`), Mattschwarz (`#2B2B33`), Silber (`#C9D1D6`), Pflanzengrün (`#5FAE4B` / `#3E7F3A`), Terrakotta (`#F28C28`), Blau (`#4C9BE8`).
- **Keying & Blending:**
  - Sprite-/Loop-Sheets auf flachem Magenta (`#FF00FE`) per Chroma-Key / Magenta-Maske freistellen.
  - Licht-/FX-Overlays auf reinem Schwarz (`#000000`) mit `BlendMode.screen` oder `BlendMode.add` über die Szene legen.
  - Standlinie (`bottom_center`) pro Zeile/Loop exakt beibehalten.
  - Bei `designer_floor_lamps` (Nr. 09) Row 2 mit Skalierungsfaktor `0.5` gegenüber Row 1 einsetzen.

## Übersicht aller Sheets (Nr. 01 bis 35)

| Nr. | Transfer-Dateiname (`drive_filename`) | Repo-Zielpfad (`repo_target_path`) | Layout / Frames | Größe & Blend | Zuordnung / Kurzbeschreibung |
| --- | --- | --- | --- | --- | --- |
| 01 | `scenes--S03_wohnzimmer--l1_base--cleanplate__full__raw_NEW.png` | `game_assets/scenes/S03_wohnzimmer/l1_base/cleanplate__full__raw_NEW.png` | `1x1` (1 Frame) | `raw` / `normal` | Leere Wohnzimmer-Cleanplate mit Fenstern, leerem Eichenregal & leerer weißer Decke |
| 02 | `scenes--S03_wohnzimmer--l0_behind--window_view_day__full__raw_NEW.png` | `game_assets/scenes/S03_wohnzimmer/l0_behind/window_view_day__full__raw_NEW.png` | `1x1` (1 Frame) | `raw` / `normal` | Tages-Fensterausblick aus dem 2. OG mit Wolken, Bäumen & Balkongeländer |
| 03 | `scenes--S03_wohnzimmer--l0_behind--window_view_night__full__raw_NEW.png` | `game_assets/scenes/S03_wohnzimmer/l0_behind/window_view_night__full__raw_NEW.png` | `1x1` (1 Frame) | `raw` / `normal` | Nacht-Fensterausblick mit Mondsichel, Sternen & warmen Fenstern |
| 04 | `scenes--S03_wohnzimmer--l2_dynamic--houseplants_set__grid3x2__m_NEW.png` | `game_assets/scenes/S03_wohnzimmer/l2_dynamic/houseplants_set__grid3x2__m_NEW.png` | `3x2` (6 Zellen) | `m` / `normal` | [1,1] Monstera, [1,2] Ficus, [1,3] Sansevieria; [2,1] Farn, [2,2] Calathea, [2,3] Zamioculcas |
| 05 | `scenes--S03_wohnzimmer--l2_dynamic--furniture_main__grid2x2__xl_NEW.png` | `game_assets/scenes/S03_wohnzimmer/l2_dynamic/furniture_main__grid2x2__xl_NEW.png` | `2x2` (4 Zellen) | `xl` / `normal` | [1,1] 3-Sitzer-Sofa, [1,2] Eichen-Sideboard; [2,1] 2-Sitzer-Loveseat, [2,2] offenes Eichen-Regal |
| 06 | `scenes--S03_wohnzimmer--l2_dynamic--room_props_m__grid4x4__m_NEW.png` | `game_assets/scenes/S03_wohnzimmer/l2_dynamic/room_props_m__grid4x4__m_NEW.png` | `4x4` (16 Zellen) | `m` / `normal` | R1: Couchtisch, Beistelltisch, Pouf, Hocker; R2: Biotonne (zu/auf), Treteimer (zu/auf); R3: Schirme, Korb, Hocker, Teppich; R4: Ventilator, Luftreiniger, Boxen (zu/auf) |
| 07 | `scenes--S03_wohnzimmer--l2_dynamic--designer_ceiling_lamps__grid2x2__m_NEW.png` | `game_assets/scenes/S03_wohnzimmer/l2_dynamic/designer_ceiling_lamps__grid2x2__m_NEW.png` | `2x2` (4 Zellen) | `m` / `normal` | R1: breite 3-lagige Deckenlampe (AUS/AN); R2: kompakte 4-lagige Deckenlampe (AUS/AN) mit Lila/Blau/Pink-LEDs |
| 08 | `scenes--S03_wohnzimmer--l2_dynamic--designer_ceiling_lamps_colors__grid2x2__m_NEW.png` | `game_assets/scenes/S03_wohnzimmer/l2_dynamic/designer_ceiling_lamps_colors__grid2x2__m_NEW.png` | `2x2` (4 Zellen) | `m` / `normal` | Farbvarianten (Lila-Pink, Blau-Lila, Pink-Blau, gemischt) für beide Deckenlampen |
| 09 | `scenes--S03_wohnzimmer--l2_dynamic--designer_floor_lamps__grid6x2__l_NEW.png` | `game_assets/scenes/S03_wohnzimmer/l2_dynamic/designer_floor_lamps__grid6x2__l_NEW.png` | `6x2` (12 Zellen) | `l` / `normal` | R1 groß (~165 cm) & R2 klein (~70 cm, Faktor `0.5`): AUS, Warmweiß, Lila, Blau, Pink, Lila-Pink-Blau |
| 10 | `scenes--S03_wohnzimmer--l2_dynamic--decor_posters_s__grid3x2__s_NEW.png` | `game_assets/scenes/S03_wohnzimmer/l2_dynamic/decor_posters_s__grid3x2__s_NEW.png` | `3x2` (6 Zellen) | `s` / `normal` | R1: 3 Regal-Cluster ohne Brett; R2: 3 rahmenlose Hochformat-Poster (Blatt, Sonnenuntergang, Berge) |
| 11 | `scenes--S03_wohnzimmer--l2_dynamic--tech_clock_props__grid4x3__xs_NEW.png` | `game_assets/scenes/S03_wohnzimmer/l2_dynamic/tech_clock_props__grid4x3__xs_NEW.png` | `4x3` (12 Zellen) | `xs` / `normal` | R1: Lern-Tablet (4 Ansichten); R2: Smartphone & E-Book-Reader; R3: 2 Uhren ohne Zeiger, Tasse, Sukkulente |
| 12 | `scenes--S03_wohnzimmer--l2_dynamic--home_swap_props__grid4x3__xs_NEW.png` | `game_assets/scenes/S03_wohnzimmer/l2_dynamic/home_swap_props__grid4x3__xs_NEW.png` | `4x3` (12 Zellen) | `xs` / `normal` | 12 wechselbare Wohnzimmer-Props (Notizbuch, Wasserglas, Obstschale, Fernbedienung, Gießkanne, Schlüssel, Kerze, Brille, Untersetzer, Sprühflasche, Korb, Steinstapel) |
| 13 | `scenes--S03_wohnzimmer--l2_dynamic--anim_fan_ceiling__loop4x2__m_NEW.png` | `game_assets/scenes/S03_wohnzimmer/l2_dynamic/anim_fan_ceiling__loop4x2__m_NEW.png` | `4x2` (2×4 Frames) | `m` / `normal` | R1: 4-Frame-Deckenventilator-Loop; R2: 4-Frame-Tisch-/Standventilator-Loop |
| 14 | `scenes--S03_wohnzimmer--l2_dynamic--anim_curtains_tea__loop4x2__s_NEW.png` | `game_assets/scenes/S03_wohnzimmer/l2_dynamic/anim_curtains_tea__loop4x2__s_NEW.png` | `4x2` (2×4 Frames) | `s` / `normal` | R1: 4-Frame-Dampf-Loop (Teekanne & Tasse); R2: 4-Frame-Gardinen-Loop in leichter Brise |
| 15 | `scenes--S03_wohnzimmer--l2_dynamic--anim_plant_clock__loop4x2__s_NEW.png` | `game_assets/scenes/S03_wohnzimmer/l2_dynamic/anim_plant_clock__loop4x2__s_NEW.png` | `4x2` (2×4 Frames) | `s` / `normal` | R1: 4-Frame-Pflanzen-Wiege-Loop; R2: 4-Frame-Kerzenflammen-Loop im Glas |
| 16 | `scenes--S03_wohnzimmer--l2_dynamic--anim_window_street__loop4x2__m_NEW.png` | `game_assets/scenes/S03_wohnzimmer/l2_dynamic/anim_window_street__loop4x2__m_NEW.png` | `4x2` (2×4 Frames) | `m` / `normal` | R1: 4-Frame-Stadtauto-Loop; R2: 4-Frame-Passanten-Gehzyklus |
| 17 | `scenes--S03_wohnzimmer--l4_fx_light--lights_room_on__full__raw_NEW.png` | `game_assets/scenes/S03_wohnzimmer/l4_fx_light/lights_room_on__full__raw_NEW.png` | `1x1` (1 Frame) | `raw` / `screen` | Warmgoldenes Deckenlicht + warmweißer Boden-Glow rechts auf Schwarz |
| 18 | `scenes--S03_wohnzimmer--l4_fx_light--ambient_lila_blau_pink__full__raw_NEW.png` | `game_assets/scenes/S03_wohnzimmer/l4_fx_light/ambient_lila_blau_pink__full__raw_NEW.png` | `1x1` (1 Frame) | `raw` / `screen` | Lila-Blau-Pink-Ambiente-Lichtschein auf Schwarz |
| 19 | `scenes--S03_wohnzimmer--l4_fx_light--sunbeams_day__full__raw_NEW.png` | `game_assets/scenes/S03_wohnzimmer/l4_fx_light/sunbeams_day__full__raw_NEW.png` | `1x1` (1 Frame) | `raw` / `screen` | Tages-Sonnenstrahlen durch beide Fenster auf Schwarz |
| 20 | `scenes--S03_wohnzimmer--l4_fx_light--sunbeams_golden_hour__full__raw_NEW.png` | `game_assets/scenes/S03_wohnzimmer/l4_fx_light/sunbeams_golden_hour__full__raw_NEW.png` | `1x1` (1 Frame) | `raw` / `screen` | Golden-Hour-Sonnenstrahlen durch die Fenster auf Schwarz |
| 21 | `scenes--S03_wohnzimmer--l1_base--opposite_view__full__raw_NEW.png` | `game_assets/scenes/S03_wohnzimmer/l1_base/opposite_view__full__raw_NEW.png` | `1x1` (1 Frame) | `raw` / `normal` | Leere Gegenperspektive mit Fenster links & Holztür rechts (ohne Einrichtung) |
| 22 | `scenes--S03_wohnzimmer--l2_dynamic--tv_motorized__grid2x1__l_NEW.png` | `game_assets/scenes/S03_wohnzimmer/l2_dynamic/tv_motorized__grid2x1__l_NEW.png` | `2x1` (2 Zellen) | `l` / `normal` | Freistehendes Flatscreen-TV ohne Lift/Sockel: [1] Aus, [2] Standby |
| 23 | `scenes--S03_wohnzimmer--l2_dynamic--robot_humidifier_zombie__loop5x3__m_NEW.png` | `game_assets/scenes/S03_wohnzimmer/l2_dynamic/robot_humidifier_zombie__loop5x3__m_NEW.png` | `5x3` (3×5 Frames) | `m` / `normal` | R1: Saugroboter; R2: Luftbefeuchter mit Dampf; R3: Zombie inkl. Hände an Fensterkante |
| 24 | `scenes--S03_wohnzimmer--l2_dynamic--battery_phone_notif__loop5x4__xs_NEW.png` | `game_assets/scenes/S03_wohnzimmer/l2_dynamic/battery_phone_notif__loop5x4__xs_NEW.png` | `5x4` (4×5 Frames) | `xs` / `normal` | R1: Akku-Laden; R2: Smartphone-Chat & Vibration; R3: Tablet-Alert; R4: Charging-Pad |
| 25 | `scenes--S03_wohnzimmer--l2_dynamic--tv_content_loops__loop4x3__m_NEW.png` | `game_assets/scenes/S03_wohnzimmer/l2_dynamic/tv_content_loops__loop4x3__m_NEW.png` | `4x3` (3×4 Frames) | `m` / `normal` | R1: Wellen; R2: Spätnacht-Erotikfilm-Easter-Egg; R3: Kastenbrot vor Raufasertapete |
| 26 | `scenes--S03_wohnzimmer--l4_fx_light--tv_and_window_glow__full__raw_NEW.png` | `game_assets/scenes/S03_wohnzimmer/l4_fx_light/tv_and_window_glow__full__raw_NEW.png` | `1x1` (1 Frame) | `raw` / `screen` | TV-Schein vor dem Sideboard + Mondschimmer an den Fenstern auf Schwarz |
| 27 | `scenes--S03_wohnzimmer--l2_dynamic--tv_content_loops_b__loop4x3__m_NEW.png` | `game_assets/scenes/S03_wohnzimmer/l2_dynamic/tv_content_loops_b__loop4x3__m_NEW.png` | `4x3` (3×4 Frames) | `m` / `normal` | R1: Fußballspiel; R2: Retro-Weltraumschlacht; R3: Kochshow |
| 28 | `scenes--S03_wohnzimmer--l2_dynamic--tv_content_loops_c__loop4x3__m_NEW.png` | `game_assets/scenes/S03_wohnzimmer/l2_dynamic/tv_content_loops_c__loop4x3__m_NEW.png` | `4x3` (3×4 Frames) | `m` / `normal` | R1: Kaminfeuer; R2: Botanik-/Gewächshaus-Doku; R3: Retro-UFO mit Kuh |
| 29 | `scenes--S03_wohnzimmer--l2_dynamic--tv_content_loops_d__loop4x3__m_NEW.png` | `game_assets/scenes/S03_wohnzimmer/l2_dynamic/tv_content_loops_d__loop4x3__m_NEW.png` | `4x3` (3×4 Frames) | `m` / `normal` | R1: Wetterbericht über Europa; R2: Synthwave-/Equalizer-Kanal; R3: 16-Bit-Platformer |
| 30 | `scenes--S03_wohnzimmer--l2_dynamic--ai_robot_actions_a__loop5x2__l_NEW.png` | `game_assets/scenes/S03_wohnzimmer/l2_dynamic/ai_robot_actions_a__loop5x2__l_NEW.png` | `5x2` (2×5 Frames) | `l` / `normal` | AI-Haushaltsroboter: R1 Gehzyklus rechts, R2 Frontal-Idle & Winken |
| 31 | `scenes--S03_wohnzimmer--l2_dynamic--ai_robot_actions_b__loop5x2__l_NEW.png` | `game_assets/scenes/S03_wohnzimmer/l2_dynamic/ai_robot_actions_b__loop5x2__l_NEW.png` | `5x2` (2×5 Frames) | `l` / `normal` | AI-Haushaltsroboter: R1 Staubwischen mit Wedel, R2 Gießen mit Gießkanne |
| 32 | `scenes--S03_wohnzimmer--l2_dynamic--tv_boot_langdumm__loop4x3__m_NEW.png` | `game_assets/scenes/S03_wohnzimmer/l2_dynamic/tv_boot_langdumm__loop4x3__m_NEW.png` | `4x3` (12 Frames, 16:9) | `m` / `normal` | 12-Frame-16:9-TV-Boot „Langdumm / Smartie TV“ mit buntem Smartie-Lichtring |
| 33 | `scenes--S03_wohnzimmer--l2_dynamic--tv_news_weather__loop4x3__m_NEW.png` | `game_assets/scenes/S03_wohnzimmer/l2_dynamic/tv_news_weather__loop4x3__m_NEW.png` | `4x3` (12 Frames, 16:9) | `m` / `normal` | 12-Frame-16:9-Nachrichtensprecher-Loop im Tagesschau-Stil (ohne Text) |
| 34 | `scenes--S03_wohnzimmer--l2_dynamic--tv_fireplace_caribbean__loop4x3__m_NEW.png` | `game_assets/scenes/S03_wohnzimmer/l2_dynamic/tv_fireplace_caribbean__loop4x3__m_NEW.png` | `4x3` (12 Frames, 16:9) | `m` / `normal` | 12-Frame-16:9-Kaminfeuer-Loop mit knisternden Flammen & Funken |
| 35 | `scenes--S03_wohnzimmer--l2_dynamic--tv_ring_jumpscare__loop4x3__m_NEW.png` | `game_assets/scenes/S03_wohnzimmer/l2_dynamic/tv_ring_jumpscare__loop4x3__m_NEW.png` | `4x3` (12 Frames, 16:9) | `m` / `normal` | 12-Frame-16:9-Karibik-Unterwasser-Loop sowie 12-Frame-The-Ring-Jump-Scare-Sequenz |

## Maschinenlesbare Integrationsdirektiven (Schema v2)

Die Prosa oben bleibt Dokumentation. Ausschließlich dieser gekennzeichnete JSON-Block liefert ergänzende maschinenlesbare Integrationswerte.

```growcrafter-directives
{
  "scene": "S03_wohnzimmer",
  "directives": [
    {
      "asset": "anim_fan_ceiling",
      "layout": "row_groups",
      "sequences": [
        {
          "id": "ceiling_fan",
          "row": 1,
          "fps": null,
          "playback": "loop",
          "order": [
            1,
            2,
            3,
            4
          ],
          "description": "Deckenventilator mit Eichenblättern"
        },
        {
          "id": "table_fan",
          "row": 2,
          "fps": null,
          "playback": "loop",
          "order": [
            1,
            2,
            3,
            4
          ],
          "description": "Tisch-/Standventilator"
        }
      ]
    },
    {
      "asset": "anim_curtains_tea",
      "layout": "row_groups",
      "sequences": [
        {
          "id": "tea_steam",
          "row": 1,
          "fps": null,
          "playback": "loop",
          "order": [
            1,
            2,
            3,
            4
          ],
          "description": "Dampf-Loop von Teekanne und Tasse"
        },
        {
          "id": "curtains",
          "row": 2,
          "fps": null,
          "playback": "loop",
          "order": [
            1,
            2,
            3,
            4
          ],
          "description": "Gardinenbahn in leichter Brise"
        }
      ]
    },
    {
      "asset": "anim_plant_clock",
      "layout": "row_groups",
      "sequences": [
        {
          "id": "plant_sway",
          "row": 1,
          "fps": null,
          "playback": "loop",
          "order": [
            1,
            2,
            3,
            4
          ],
          "description": "Zimmerpflanze im Luftzug"
        },
        {
          "id": "candle_flame",
          "row": 2,
          "fps": null,
          "playback": "loop",
          "order": [
            1,
            2,
            3,
            4
          ],
          "description": "Kerzenflamme im Glas"
        }
      ]
    },
    {
      "asset": "anim_window_street",
      "layout": "row_groups",
      "sequences": [
        {
          "id": "street_vehicle",
          "row": 1,
          "fps": null,
          "playback": "loop",
          "order": [
            1,
            2,
            3,
            4
          ],
          "description": "vorbeifahrendes Stadt-Fahrzeug"
        },
        {
          "id": "pedestrian",
          "row": 2,
          "fps": null,
          "playback": "loop",
          "order": [
            1,
            2,
            3,
            4
          ],
          "description": "vorbeispazierender Passant"
        }
      ]
    },
    {
      "asset": "robot_humidifier_zombie",
      "layout": "row_groups",
      "sequences": [
        {
          "id": "vacuum_robot",
          "row": 1,
          "fps": null,
          "playback": "loop",
          "order": [
            1,
            2,
            3,
            4,
            5
          ],
          "description": "Saugroboter-Patrouille"
        },
        {
          "id": "humidifier",
          "row": 2,
          "fps": null,
          "playback": "loop",
          "order": [
            1,
            2,
            3,
            4,
            5
          ],
          "description": "Designer-Luftbefeuchter mit Dampf"
        },
        {
          "id": "zombie",
          "row": 3,
          "fps": null,
          "playback": "loop",
          "order": [
            1,
            2,
            3,
            4,
            5
          ],
          "description": "Nacht-Zombie mit beiden Händen an der Fensterkante"
        }
      ]
    },
    {
      "asset": "battery_phone_notif",
      "layout": "row_groups",
      "sequences": [
        {
          "id": "battery_charge",
          "row": 1,
          "fps": null,
          "playback": "loop",
          "order": [
            1,
            2,
            3,
            4,
            5
          ],
          "description": "Akku-Ladebalken"
        },
        {
          "id": "phone_notification",
          "row": 2,
          "fps": null,
          "playback": "loop",
          "order": [
            1,
            2,
            3,
            4,
            5
          ],
          "description": "Smartphone-Chat und Vibration"
        },
        {
          "id": "tablet_alert",
          "row": 3,
          "fps": null,
          "playback": "loop",
          "order": [
            1,
            2,
            3,
            4,
            5
          ],
          "description": "Tablet-Benachrichtigung"
        },
        {
          "id": "wireless_charger",
          "row": 4,
          "fps": null,
          "playback": "loop",
          "order": [
            1,
            2,
            3,
            4,
            5
          ],
          "description": "Wireless-Charging-Ring"
        }
      ]
    },
    {
      "asset": "tv_content_loops",
      "layout": "row_groups",
      "sequences": [
        {
          "id": "waves",
          "row": 1,
          "fps": null,
          "playback": "loop",
          "order": [
            1,
            2,
            3,
            4
          ],
          "description": "Meereswellen"
        },
        {
          "id": "late_night_film",
          "row": 2,
          "fps": null,
          "playback": "loop",
          "order": [
            1,
            2,
            3,
            4
          ],
          "description": "Spätnacht-TV-Film"
        },
        {
          "id": "bread",
          "row": 3,
          "fps": null,
          "playback": "loop",
          "order": [
            1,
            2,
            3,
            4
          ],
          "description": "mürrisches Kastenbrot"
        }
      ]
    },
    {
      "asset": "tv_content_loops_b",
      "layout": "row_groups",
      "sequences": [
        {
          "id": "football",
          "row": 1,
          "fps": null,
          "playback": "loop",
          "order": [
            1,
            2,
            3,
            4
          ],
          "description": "Fußball-Liveübertragung"
        },
        {
          "id": "sci_fi_battle",
          "row": 2,
          "fps": null,
          "playback": "loop",
          "order": [
            1,
            2,
            3,
            4
          ],
          "description": "Retro-Sci-Fi-Weltraumschlacht"
        },
        {
          "id": "cooking_show",
          "row": 3,
          "fps": null,
          "playback": "loop",
          "order": [
            1,
            2,
            3,
            4
          ],
          "description": "Kochshow"
        }
      ]
    },
    {
      "asset": "tv_content_loops_c",
      "layout": "row_groups",
      "sequences": [
        {
          "id": "fireplace",
          "row": 1,
          "fps": null,
          "playback": "loop",
          "order": [
            1,
            2,
            3,
            4
          ],
          "description": "knisterndes Kaminfeuer"
        },
        {
          "id": "botanical_documentary",
          "row": 2,
          "fps": null,
          "playback": "loop",
          "order": [
            1,
            2,
            3,
            4
          ],
          "description": "Gewächshaus-/Botanik-Dokumentation"
        },
        {
          "id": "ufo_cow",
          "row": 3,
          "fps": null,
          "playback": "loop",
          "order": [
            1,
            2,
            3,
            4
          ],
          "description": "Retro-UFO mit Kuh"
        }
      ]
    },
    {
      "asset": "tv_content_loops_d",
      "layout": "row_groups",
      "sequences": [
        {
          "id": "weather_report",
          "row": 1,
          "fps": null,
          "playback": "loop",
          "order": [
            1,
            2,
            3,
            4
          ],
          "description": "Wetterbericht über Europa"
        },
        {
          "id": "synthwave_channel",
          "row": 2,
          "fps": null,
          "playback": "loop",
          "order": [
            1,
            2,
            3,
            4
          ],
          "description": "Synthwave-/Equalizer-Kanal"
        },
        {
          "id": "platform_game",
          "row": 3,
          "fps": null,
          "playback": "loop",
          "order": [
            1,
            2,
            3,
            4
          ],
          "description": "16-Bit-Platformer-Spiel"
        }
      ]
    },
    {
      "asset": "ai_robot_actions_a",
      "layout": "row_groups",
      "sequences": [
        {
          "id": "robot_walk",
          "row": 1,
          "fps": null,
          "playback": "loop",
          "order": [
            1,
            2,
            3,
            4,
            5
          ],
          "description": "Gehzyklus nach rechts"
        },
        {
          "id": "robot_idle_wave",
          "row": 2,
          "fps": null,
          "playback": "loop",
          "order": [
            1,
            2,
            3,
            4,
            5
          ],
          "description": "Frontal-Idle mit freundlichem Winken"
        }
      ]
    },
    {
      "asset": "ai_robot_actions_b",
      "layout": "row_groups",
      "sequences": [
        {
          "id": "robot_dusting",
          "row": 1,
          "fps": null,
          "playback": "loop",
          "order": [
            1,
            2,
            3,
            4,
            5
          ],
          "description": "Staubwischen mit Wedel"
        },
        {
          "id": "robot_watering",
          "row": 2,
          "fps": null,
          "playback": "loop",
          "order": [
            1,
            2,
            3,
            4,
            5
          ],
          "description": "Gießen mit Gießkanne"
        }
      ]
    },
    {
      "asset": "tv_boot_langdumm",
      "layout": "single_sequence",
      "sequences": [
        {
          "id": "tv_boot_langdumm",
          "row": 1,
          "fps": null,
          "playback": "loop",
          "order": [
            1,
            2,
            3,
            4,
            5,
            6,
            7,
            8,
            9,
            10,
            11,
            12
          ],
          "description": "12-Frame-16:9-TV-Boot-Animation (4x3) als Parodie auf Langdumm / Smartie TV mit buntem Smartie-Lichtring und Übergang zum Startbildschirm."
        }
      ]
    },
    {
      "asset": "tv_news_weather",
      "layout": "single_sequence",
      "sequences": [
        {
          "id": "tv_news_weather",
          "row": 1,
          "fps": null,
          "playback": "loop",
          "order": [
            1,
            2,
            3,
            4,
            5,
            6,
            7,
            8,
            9,
            10,
            11,
            12
          ],
          "description": "12-Frame-16:9-TV-Sequenz (4x3) mit Tagesschau-Stil-Nachrichtensprecher (echtes 16:9-Breitbildformat, ohne Text)."
        }
      ]
    },
    {
      "asset": "tv_fireplace_caribbean",
      "layout": "single_sequence",
      "sequences": [
        {
          "id": "tv_fireplace_caribbean",
          "row": 1,
          "fps": null,
          "playback": "loop",
          "order": [
            1,
            2,
            3,
            4,
            5,
            6,
            7,
            8,
            9,
            10,
            11,
            12
          ],
          "description": "12-Frame-16:9-TV-Sequenz (4x3) mit knisterndem Kaminfeuer und aufsteigenden Funken (16:9-Zellen)."
        }
      ]
    },
    {
      "asset": "tv_ring_jumpscare",
      "layout": "single_sequence",
      "sequences": [
        {
          "id": "tv_ring_jumpscare",
          "row": 1,
          "fps": null,
          "playback": "loop",
          "order": [
            1,
            2,
            3,
            4,
            5,
            6,
            7,
            8,
            9,
            10,
            11,
            12
          ],
          "description": "12-Frame-16:9-TV-Sequenz (4x3) mit Karibik-Unterwasserwelt, Korallen, Luftblasen und tropischen Fischen (16:9-Zellen) sowie Ergänzung der 12-Frame-The-Ring-Jump-Scare-Sequenz aus dem 16:9-TV."
        }
      ]
    }
  ]
}
```
