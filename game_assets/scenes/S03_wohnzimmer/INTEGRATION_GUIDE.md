# S03_wohnzimmer – Vollständiges Asset-Summary & Integrations-Guide (16:9)

- **Kanonische Szenen-ID:** `S03_wohnzimmer`
- **Referenz-Canvas:** `1920×1080` (16:9)
- **Quell- & Zielformat:** Roh-Quelle `.jpg` → Runtime-Export `.webp`
- **Aktive finale Sheets gesamt:** **37 Einträge** (Nr. 01 bis Nr. 37)

## Allgemeine Stil- & Integrationsregeln
- **Stil:** 2D Adult Comic / Cartoon Game Art mit dunkelbraunen Outlines (`#3B2A20`), flachem Cel-Shading und Lichtquelle oben links.
- **Farbpalette:** Salbeigrau (`#D4DBD7`), helle Eiche (`#C28E5C`), Mattschwarz (`#2B2B33`), Silber (`#C9D1D6`), Pflanzengrün (`#5FAE4B` / `#3E7F3A`), Terrakotta (`#F28C28`), Blau (`#4C9BE8`).
- **Keying & Blending:**
  - Sprite-/Grid-/Sequenz-Sheets auf flachem Magenta (`#FF00FF`) per Chroma-Key / Magenta-Maske freistellen.
  - Licht-/FX-Overlays auf reinem Schwarz (`#000000`) mit `BlendMode.screen` oder `BlendMode.add` über die Szene legen.
  - Standlinie (`bottom_center`) pro Zeile/Sequenz exakt beibehalten.
  - Bei `designer_floor_lamps` (Nr. 09) Row 2 mit Skalierungsfaktor `0.5` gegenüber Row 1 einsetzen.
  - **Sequenz-Layout-Metadaten (`layout`):** Mehrfach-Sequenz-Sheets mit `rows > 1` nutzen im Manifest `layout: "row_groups"` mit `row_groups`, durchgehende 12-Frame-`4×3`-Sequenzen nutzen `layout: "single_sequence"`, und `tv_content_loops_c` (`grid4x3`) ist als `4×3`-Grid mit 12 Einzel-Frames (`mode: "grid4x3"`) konfiguriert.

## Übersicht aller Sheets (Nr. 01 bis 37)

| Nr. | Asset-ID (`layer / name`) | Layer | Layout / Frames | Größe & Blend | Zuordnung / Kurzbeschreibung |
| --- | --- | --- | --- | --- | --- |
| 01 | `l1_base/cleanplate` | `l1_base` | `full` (1x1 (1 frame)) | `raw` / `normal` | Leere Wohnzimmer-Cleanplate mit Fenstern, leerem Eichenregal & leerer weißer Decke |
| 02 | `l0_behind/window_view_day` | `l0_behind` | `full` (1x1 (1 frame)) | `raw` / `normal` | Tages-Fensterausblick aus dem 2. OG mit Wolken, Bäumen & Balkongeländer |
| 03 | `l0_behind/window_view_night` | `l0_behind` | `full` (1x1 (1 frame)) | `raw` / `normal` | Nacht-Fensterausblick mit Mondsichel, Sternen & warmen Fenstern |
| 04 | `l2_dynamic/houseplants_set` | `l2_dynamic` | `grid3x2` (3x2 (6 cells)) | `m` / `normal` | [1,1] Monstera, [1,2] Ficus, [1,3] Sansevieria; [2,1] Farn, [2,2] Calathea, [2,3] Zamioculcas |
| 05 | `l2_dynamic/furniture_main` | `l2_dynamic` | `grid2x2` (2x2 (4 cells)) | `xl` / `normal` | [1,1] 3-Sitzer-Sofa, [1,2] Eichen-Sideboard; [2,1] 2-Sitzer-Loveseat, [2,2] offenes Eichen-Regal |
| 06 | `l2_dynamic/room_props_m` | `l2_dynamic` | `grid4x4` (4x4 (16 cells)) | `m` / `normal` | R1: Couchtisch, Beistelltisch, Pouf, Hocker; R2: Biotonne (zu/auf), Treteimer (zu/auf); R3: Schirme, Korb, Hocker, Teppich; R4: Ventilator, Luftreiniger, Boxen (zu/auf) |
| 07 | `l2_dynamic/designer_ceiling_lamps` | `l2_dynamic` | `grid2x2` (2x2 (4 cells)) | `m` / `normal` | R1: breite 3-lagige Deckenlampe (AUS/AN); R2: kompakte 4-lagige Deckenlampe (AUS/AN) mit Lila/Blau/Pink-LEDs |
| 08 | `l2_dynamic/designer_ceiling_lamps_colors` | `l2_dynamic` | `grid2x2` (2x2 (4 cells)) | `m` / `normal` | Farbvarianten (Lila-Pink, Blau-Lila, Pink-Blau, gemischt) für beide Deckenlampen |
| 09 | `l2_dynamic/designer_floor_lamps` | `l2_dynamic` | `grid6x2` (6x2 (12 cells)) | `l` / `normal` | R1 groß (~165 cm) & R2 klein (~70 cm, Faktor `0.5`): AUS, Warmweiß, Lila, Blau, Pink, Lila-Pink-Blau |
| 10 | `l2_dynamic/decor_posters_s` | `l2_dynamic` | `grid3x2` (3x2 (6 cells)) | `s` / `normal` | R1: 3 Regal-Cluster ohne Brett; R2: 3 rahmenlose Hochformat-Poster (Blatt, Sonnenuntergang, Berge) |
| 11 | `l2_dynamic/tech_clock_props` | `l2_dynamic` | `grid4x3` (4x3 (12 cells)) | `xs` / `normal` | R1: Lern-Tablet (4 Ansichten); R2: Smartphone & E-Book-Reader; R3: 2 Uhren ohne Zeiger, Tasse, Sukkulente |
| 12 | `l2_dynamic/home_swap_props` | `l2_dynamic` | `grid4x3` (4x3 (12 cells)) | `xs` / `normal` | 12 wechselbare Wohnzimmer-Props (Notizbuch, Wasserglas, Obstschale, Fernbedienung, Gießkanne, Schlüssel, Kerze, Brille, Untersetzer, Sprühflasche, Korb, Steinstapel) |
| 13 | `l2_dynamic/anim_fan_ceiling` | `l2_dynamic` | `4x2-Sequenz` (4x2 (2x 4-frame loops)) | `m` / `normal` | R1: 4-Frame-Deckenventilator-Loop; R2: 4-Frame-Tisch-/Standventilator-Loop |
| 14 | `l2_dynamic/anim_curtains_tea` | `l2_dynamic` | `4x2-Sequenz` (4x2 (2x 4-frame loops)) | `s` / `normal` | R1: 4-Frame-Dampf-Loop (Teekanne & Tasse); R2: 4-Frame-Gardinen-Loop in leichter Brise |
| 15 | `l2_dynamic/anim_plant_clock` | `l2_dynamic` | `4x2-Sequenz` (4x2 (2x 4-frame loops)) | `s` / `normal` | R1: 4-Frame-Pflanzen-Wiege-Loop; R2: 4-Frame-Kerzenflammen-Loop im Glas |
| 16 | `l2_dynamic/anim_window_street` | `l2_dynamic` | `4x2-Sequenz` (4x2 (2x 4-frame loops)) | `m` / `normal` | R1: 4-Frame-Stadtauto-Loop; R2: 4-Frame-Passanten-Gehzyklus |
| 17 | `l4_fx_light/lights_room_on` | `l4_fx_light` | `full` (1x1 (1 frame)) | `raw` / `screen` | Warmgoldenes Deckenlicht + warmweißer Boden-Glow rechts auf reinem Schwarz |
| 18 | `l4_fx_light/ambient_lila_blau_pink` | `l4_fx_light` | `full` (1x1 (1 frame)) | `raw` / `screen` | Lila-Blau-Pink-Ambiente-Lichtschein auf reinem Schwarz |
| 19 | `l4_fx_light/sunbeams_day` | `l4_fx_light` | `full` (1x1 (1 frame)) | `raw` / `screen` | Tages-Sonnenstrahlen durch beide Fenster auf reinem Schwarz |
| 20 | `l4_fx_light/sunbeams_golden_hour` | `l4_fx_light` | `full` (1x1 (1 frame)) | `raw` / `screen` | Golden-Hour-Sonnenstrahlen durch die Fenster auf reinem Schwarz |
| 21 | `l1_base/opposite_view` | `l1_base` | `full` (1x1 (1 frame)) | `raw` / `normal` | Leere Gegenperspektive mit Fenster links & Holztür rechts (ohne Einrichtung) |
| 22 | `l2_dynamic/tv_motorized` | `l2_dynamic` | `grid2x1` (2x1 (2 cells)) | `l` / `normal` | Freistehendes Flatscreen-TV ohne Lift/Sockel: [1] Aus, [2] Standby |
| 23 | `l2_dynamic/robot_humidifier_zombie` | `l2_dynamic` | `5x3-Sequenz` (5x3 (3x 5-frame loops)) | `m` / `normal` | R1: Saugroboter; R2: Luftbefeuchter mit Dampf; R3: Zombie inkl. Hände an Fensterkante |
| 24 | `l2_dynamic/battery_phone_notif` | `l2_dynamic` | `5x4-Sequenz` (5x4 (4x 5-frame loops)) | `xs` / `normal` | R1: Akku-Laden; R2: Smartphone-Chat & Vibration; R3: Tablet-Alert; R4: Charging-Pad |
| 25 | `l2_dynamic/tv_content_loops` | `l2_dynamic` | `4x3-Sequenz` (4x3 (3x 4-frame loops)) | `m` / `normal` | R1: Wellen; R2: Spätnacht-Erotikfilm-Easter-Egg; R3: Kastenbrot vor Raufasertapete |
| 26 | `l4_fx_light/tv_and_window_glow` | `l4_fx_light` | `full` (1x1 (1 frame)) | `raw` / `screen` | TV-Schein vor dem Sideboard + Mondschimmer an den Fenstern auf reinem Schwarz |
| 27 | `l2_dynamic/tv_content_loops_b` | `l2_dynamic` | `4x3-Sequenz` (4x3 (3x 4-frame loops)) | `m` / `normal` | R1: Fußballspiel; R2: Retro-Weltraumschlacht; R3: Kochshow |
| 28 | `l2_dynamic/tv_content_loops_c` | `l2_dynamic` | `grid4x3` (4x3 (12 frames, 16:9 cells)) | `m` / `normal` | 4x3-Grid (12 Frames im 16:9-Format): Kaminfeuer, Gewächshaus-/Botanik-Doku, Retro-UFO mit Kuh |
| 29 | `l2_dynamic/tv_content_loops_d` | `l2_dynamic` | `4x3-Sequenz` (4x3 (3x 4-frame loops)) | `m` / `normal` | R1: Wetterbericht über Europa; R2: Synthwave-/Equalizer-Kanal; R3: 16-Bit-Platformer |
| 30 | `l2_dynamic/ai_robot_actions_a` | `l2_dynamic` | `5x2-Sequenz` (5x2 (2x 5-frame loops)) | `l` / `normal` | AI-Haushaltsroboter: R1 Gehzyklus rechts, R2 Frontal-Idle & Winken |
| 31 | `l2_dynamic/ai_robot_actions_b` | `l2_dynamic` | `5x2-Sequenz` (5x2 (2x 5-frame loops)) | `l` / `normal` | AI-Haushaltsroboter: R1 Staubwischen mit Wedel, R2 Gießen mit Gießkanne |
| 32 | `l2_dynamic/tv_boot_langdumm` | `l2_dynamic` | `4x3-Sequenz` (4x3 (12 frames, 16:9 cells)) | `m` / `normal` | 12-Frame-16:9-TV-Boot „Langdumm / Smartie TV“ mit buntem Smartie-Lichtring |
| 33 | `l2_dynamic/tv_news_weather` | `l2_dynamic` | `4x3-Sequenz` (4x3 (12 frames, 16:9 cells)) | `m` / `normal` | 12-Frame-16:9-Nachrichtensprecher-Loop im Tagesschau-Stil (ohne Text) |
| 34 | `l2_dynamic/tv_fireplace_caribbean` | `l2_dynamic` | `4x3-Sequenz` (4x3 (12 frames, 16:9 cells)) | `m` / `normal` | 12-Frame-16:9-Kaminfeuer-Loop mit knisternden Flammen & Funken |
| 35 | `l2_dynamic/tv_ring_jumpscare` | `l2_dynamic` | `4x3-Sequenz` (4x3 (12 frames, 16:9 cells)) | `m` / `normal` | 12-Frame-16:9-Jump-Scare-Sequenz („The Ring“-Parodie im 2D-Comic-Stil, ohne Blut/Gore) |
| 36 | `l2_dynamic/tv_weather` | `l2_dynamic` | `4x3-Sequenz` (4x3 (12 frames, 16:9 cells)) | `m` / `normal` | 12-Frame-16:9-Wetterbericht-Loop mit Europakarte, Sonne, Wolke & Regenbogen |
| 37 | `l2_dynamic/tv_caribbean` | `l2_dynamic` | `4x3-Sequenz` (4x3 (12 frames, 16:9 cells)) | `m` / `normal` | 12-Frame-16:9-Karibik-Unterwasser-Loop mit Korallen, Luftblasen & Fischen |
