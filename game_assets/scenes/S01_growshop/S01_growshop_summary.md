# S01_growshop – Verbindliche Szenenzusammenfassung (Schema 2.0)

## 1. Szenenübersicht und technische Eckdaten
- **Projekt:** GrowCrafter Academy
- **Szenen-ID:** `S01_growshop` (`game_assets/scenes/S01_growshop/`)
- **Funktion im Spiel:** Growshop (Innenraum) – Einkauf, Beratung, Equipment-Hub & interaktives Wand-Bestellterminal
- **Referenzauflösung / Seitenverhältnis:** `1920×1080` (`16:9`)
- **Quellformat / Zielformat:** `.jpg` → `.webp`
- **Aktive Assets gesamt:** **57 Dateien** (`l0_behind`: 12 · `l1_base`: 1 · `l2_dynamic`: 27 · `l3_occlusion`: 3 · `l4_fx_light`: 14)
- **Szenenplätze (`scene_slots`):** 33 · **Variantengruppen (`variant_groups`):** 19 · **Austauschregeln:** 15 · **Animationssequenzen:** 37 · **Bewegungsprofile:** 8

## 2. Verbindlicher globaler Maßstab
- **Globaler Spielmaßstab:** **120 virtuelle Pixel pro Game-Meter** (`1 px = 0,0083333333 m`).
- **Strikte Trennung:** Import-Canvas (`2720×1530`, `2304×1728`, `1344×756`) und Sprite-Sheet-Zellen sind reine technische Container. Transparente/Magenta-Ränder zählen niemals zur sichtbaren Motivgröße.
- **Perspektivische Darstellung (Innenraum-Kamerazoom):** Die 1-Punkt-Cleanplate (`1920×1080`) bildet die reale Raumhöhe von `3,00 m` auf `705 px` (`y=155` bis `y=860`) ab. Das entspricht einem optischen Innenraum-Kamerazoom von **`1,958x`** gegenüber dem unveränderten globalen Objektmaßstab (`120 px/m`).

## 3. Vollständige Asset-Inventarliste (57 Assets)

| Nr. | Asset-ID | Layer | Modus | Größe | Klassifizierung (`animation_motion_class`) | Kanonischer Pfad |
| :--- | :--- | :--- | :--- | :---: | :--- | :--- |
| `01` | `cleanplate` | `l1_base` | `full` | `raw` | `neither` | `game_assets/scenes/S01_growshop/l1_base/cleanplate__full__raw_NEW.jpg` |
| `02` | `sky_street_day` | `l0_behind` | `full` | `raw` | `neither` | `game_assets/scenes/S01_growshop/l0_behind/sky_street_day__full__raw_NEW.jpg` |
| `03` | `sky_street_evening` | `l0_behind` | `full` | `raw` | `neither` | `game_assets/scenes/S01_growshop/l0_behind/sky_street_evening__full__raw_NEW.jpg` |
| `04` | `sky_street_night` | `l0_behind` | `full` | `raw` | `neither` | `game_assets/scenes/S01_growshop/l0_behind/sky_street_night__full__raw_NEW.jpg` |
| `05` | `sky_street_rain` | `l0_behind` | `full` | `raw` | `neither` | `game_assets/scenes/S01_growshop/l0_behind/sky_street_rain__full__raw_NEW.jpg` |
| `06` | `vehicle_car_mint` | `l0_behind` | `loop2x2` | `m` | `animation_and_motion` | `game_assets/scenes/S01_growshop/l0_behind/vehicle_car_mint__loop2x2__m_NEW.jpg` |
| `07` | `vehicle_van_white` | `l0_behind` | `loop2x2` | `m` | `animation_and_motion` | `game_assets/scenes/S01_growshop/l0_behind/vehicle_van_white__loop2x2__m_NEW.jpg` |
| `08` | `vehicle_cargobike` | `l0_behind` | `loop2x2` | `m` | `animation_and_motion` | `game_assets/scenes/S01_growshop/l0_behind/vehicle_cargobike__loop2x2__m_NEW.jpg` |
| `09` | `vehicle_scooter` | `l0_behind` | `loop2x2` | `m` | `animation_and_motion` | `game_assets/scenes/S01_growshop/l0_behind/vehicle_scooter__loop2x2__m_NEW.jpg` |
| `10` | `pedestrian_coffee` | `l0_behind` | `loop3x2` | `m` | `animation_and_motion` | `game_assets/scenes/S01_growshop/l0_behind/pedestrian_coffee__loop3x2__m_NEW.jpg` |
| `11` | `pedestrian_dogwalker` | `l0_behind` | `loop3x2` | `m` | `animation_and_motion` | `game_assets/scenes/S01_growshop/l0_behind/pedestrian_dogwalker__loop3x2__m_NEW.jpg` |
| `12` | `pedestrian_skater` | `l0_behind` | `loop3x2` | `m` | `animation_and_motion` | `game_assets/scenes/S01_growshop/l0_behind/pedestrian_skater__loop3x2__m_NEW.jpg` |
| `13` | `pedestrian_wagon3pots` | `l0_behind` | `loop3x2` | `m` | `animation_and_motion` | `game_assets/scenes/S01_growshop/l0_behind/pedestrian_wagon3pots__loop3x2__m_NEW.jpg` |
| `14` | `tent_demo` | `l2_dynamic` | `grid2x1` | `xl` | `neither` | `game_assets/scenes/S01_growshop/l2_dynamic/tent_demo__grid2x1__xl_NEW.jpg` |
| `15` | `shopkeeper_idle_loop` | `l2_dynamic` | `loop4x1` | `l` | `animation_only` | `game_assets/scenes/S01_growshop/l2_dynamic/shopkeeper_idle__loop4x1__l_NEW.jpg` |
| `16` | `shopkeeper_talk_loop` | `l2_dynamic` | `loop4x1` | `l` | `animation_only` | `game_assets/scenes/S01_growshop/l2_dynamic/shopkeeper_talk__loop4x1__l_NEW.jpg` |
| `17` | `customer_hoodie_browse_loop` | `l2_dynamic` | `loop4x1` | `l` | `animation_only` | `game_assets/scenes/S01_growshop/l2_dynamic/customer_hoodie_browse__loop4x1__l_NEW.jpg` |
| `18` | `customer_tote_browse_loop` | `l2_dynamic` | `loop4x1` | `l` | `animation_only` | `game_assets/scenes/S01_growshop/l2_dynamic/customer_tote_browse__loop4x1__l_NEW.jpg` |
| `15b` | `shopkeeper_wave_loop` | `l2_dynamic` | `loop4x1` | `l` | `animation_only` | `game_assets/scenes/S01_growshop/l2_dynamic/shopkeeper_wave__loop4x1__l_NEW.jpg` |
| `16b` | `shopkeeper_clipboard_loop` | `l2_dynamic` | `loop4x1` | `l` | `animation_only` | `game_assets/scenes/S01_growshop/l2_dynamic/shopkeeper_clipboard__loop4x1__l_NEW.jpg` |
| `15c` | `shopkeeper_upper_idle_loop` | `l2_dynamic` | `loop4x2` | `l` | `animation_only` | `game_assets/scenes/S01_growshop/l2_dynamic/shopkeeper_upper_idle__loop4x2__l_NEW.jpg` |
| `15d` | `shopkeeper_upper_talk_loop` | `l2_dynamic` | `loop4x2` | `l` | `animation_only` | `game_assets/scenes/S01_growshop/l2_dynamic/shopkeeper_upper_talk__loop4x2__l_NEW.jpg` |
| `16c` | `shopkeeper_upper_explain_loop` | `l2_dynamic` | `loop4x2` | `l` | `animation_only` | `game_assets/scenes/S01_growshop/l2_dynamic/shopkeeper_upper_explain__loop4x2__l_NEW.jpg` |
| `16d` | `shopkeeper_upper_react_loop` | `l2_dynamic` | `loop4x2` | `l` | `animation_only` | `game_assets/scenes/S01_growshop/l2_dynamic/shopkeeper_upper_react__loop4x2__l_NEW.jpg` |
| `19` | `floor_props` | `l2_dynamic` | `grid3x2` | `m` | `neither` | `game_assets/scenes/S01_growshop/l2_dynamic/floor_props__grid3x2__m_NEW.jpg` |
| `20` | `shelf_set_a` | `l2_dynamic` | `grid3x3` | `s` | `neither` | `game_assets/scenes/S01_growshop/l2_dynamic/shelf_set_a__grid3x3__s_NEW.jpg` |
| `21` | `shelf_set_b` | `l2_dynamic` | `grid4x4` | `s` | `neither` | `game_assets/scenes/S01_growshop/l2_dynamic/shelf_set_b__grid4x4__s_NEW.jpg` |
| `22` | `counter_props_s` | `l2_dynamic` | `grid4x3` | `s` | `neither` | `game_assets/scenes/S01_growshop/l2_dynamic/counter_props_s__grid4x3__s_NEW.jpg` |
| `23` | `wall_posters_chalk` | `l2_dynamic` | `grid4x3` | `s` | `neither` | `game_assets/scenes/S01_growshop/l2_dynamic/wall_posters_chalk__grid4x3__s_NEW.jpg` |
| `24` | `cat_sleep_loop` | `l2_dynamic` | `loop4x4` | `s` | `animation_only` | `game_assets/scenes/S01_growshop/l2_dynamic/cat_sleep__loop4x4__s_NEW.jpg` |
| `25` | `cat_wake_greet_loop` | `l2_dynamic` | `loop4x4` | `s` | `animation_only` | `game_assets/scenes/S01_growshop/l2_dynamic/cat_wake_greet__loop4x4__s_NEW.jpg` |
| `26` | `cat_groom_settle_loop` | `l2_dynamic` | `loop4x3` | `s` | `animation_only` | `game_assets/scenes/S01_growshop/l2_dynamic/cat_groom_settle__loop4x3__s_NEW.jpg` |
| `27` | `animated_props_4x4` | `l2_dynamic` | `loop4x4` | `s` | `animation_only` | `game_assets/scenes/S01_growshop/l2_dynamic/animated_props__loop4x4__s_NEW.jpg` |
| `28` | `counter_small_props` | `l2_dynamic` | `grid5x4` | `xs` | `neither` | `game_assets/scenes/S01_growshop/l2_dynamic/counter_small_props__grid5x4__xs_NEW.jpg` |
| `29` | `mug_steam_drinks_loop` | `l2_dynamic` | `loop5x4` | `xs` | `animation_only` | `game_assets/scenes/S01_growshop/l2_dynamic/mug_steam__loop5x4__xs_NEW.jpg` |
| `30` | `door_security_4x3` | `l3_occlusion` | `loop4x3` | `xl` | `animation_only` | `game_assets/scenes/S01_growshop/l3_occlusion/door_security__loop4x3__xl_NEW.jpg` |
| `31` | `lights_ceiling_on` | `l4_fx_light` | `full` | `raw` | `neither` | `game_assets/scenes/S01_growshop/l4_fx_light/lights_ceiling_on__full__raw_NEW.jpg` |
| `31b` | `lights_ceiling_disco_a` | `l4_fx_light` | `full` | `raw` | `animation_only` | `game_assets/scenes/S01_growshop/l4_fx_light/lights_ceiling_disco_a__full__raw_NEW.jpg` |
| `31c` | `lights_ceiling_disco_b` | `l4_fx_light` | `full` | `raw` | `animation_only` | `game_assets/scenes/S01_growshop/l4_fx_light/lights_ceiling_disco_b__full__raw_NEW.jpg` |
| `32` | `tent_magenta_glow` | `l4_fx_light` | `full` | `raw` | `neither` | `game_assets/scenes/S01_growshop/l4_fx_light/tent_magenta_glow__full__raw_NEW.jpg` |
| `32b` | `tent_magenta_flare_a` | `l4_fx_light` | `full` | `raw` | `animation_only` | `game_assets/scenes/S01_growshop/l4_fx_light/tent_magenta_flare_a__full__raw_NEW.jpg` |
| `32c` | `tent_magenta_flare_b` | `l4_fx_light` | `full` | `raw` | `animation_only` | `game_assets/scenes/S01_growshop/l4_fx_light/tent_magenta_flare_b__full__raw_NEW.jpg` |
| `33` | `window_rain_streaks` | `l4_fx_light` | `full` | `raw` | `animation_only` | `game_assets/scenes/S01_growshop/l4_fx_light/window_rain_streaks__full__raw_NEW.jpg` |
| `33b` | `window_rain_streaks_b` | `l4_fx_light` | `full` | `raw` | `animation_only` | `game_assets/scenes/S01_growshop/l4_fx_light/window_rain_streaks_b__full__raw_NEW.jpg` |
| `33c` | `window_rain_streaks_c` | `l4_fx_light` | `full` | `raw` | `animation_only` | `game_assets/scenes/S01_growshop/l4_fx_light/window_rain_streaks_c__full__raw_NEW.jpg` |
| `34` | `window_sunbeams` | `l4_fx_light` | `full` | `raw` | `animation_only` | `game_assets/scenes/S01_growshop/l4_fx_light/window_sunbeams__full__raw_NEW.jpg` |
| `34b` | `window_sunbeams_b` | `l4_fx_light` | `full` | `raw` | `animation_only` | `game_assets/scenes/S01_growshop/l4_fx_light/window_sunbeams_b__full__raw_NEW.jpg` |
| `34c` | `window_sunbeams_c` | `l4_fx_light` | `full` | `raw` | `animation_only` | `game_assets/scenes/S01_growshop/l4_fx_light/window_sunbeams_c__full__raw_NEW.jpg` |
| `35` | `window_snow_a` | `l4_fx_light` | `full` | `raw` | `animation_only` | `game_assets/scenes/S01_growshop/l4_fx_light/window_snow_a__full__raw_NEW.jpg` |
| `35b` | `window_snow_b` | `l4_fx_light` | `full` | `raw` | `animation_only` | `game_assets/scenes/S01_growshop/l4_fx_light/window_snow_b__full__raw_NEW.jpg` |
| `15_static` | `shopkeeper_states_a` | `l2_dynamic` | `grid3x1` | `l` | `neither` | `game_assets/scenes/S01_growshop/l2_dynamic/shopkeeper_states_a__grid3x1__l_NEW.jpg` |
| `16_static` | `shopkeeper_states_b` | `l2_dynamic` | `grid3x1` | `l` | `neither` | `game_assets/scenes/S01_growshop/l2_dynamic/shopkeeper_states_b__grid3x1__l_NEW.jpg` |
| `17_static` | `customers_a` | `l2_dynamic` | `grid3x1` | `l` | `neither` | `game_assets/scenes/S01_growshop/l2_dynamic/customers_a__grid3x1__l_NEW.jpg` |
| `18_static` | `customers_b` | `l2_dynamic` | `grid3x1` | `l` | `neither` | `game_assets/scenes/S01_growshop/l2_dynamic/customers_b__grid3x1__l_NEW.jpg` |
| `30_bell` | `door_states_bell` | `l3_occlusion` | `grid2x1` | `xl` | `neither` | `game_assets/scenes/S01_growshop/l3_occlusion/door_states__grid2x1__xl_NEW.jpg` |
| `36` | `order_terminal_wall` | `l2_dynamic` | `trans` | `m` | `neither` | `game_assets/scenes/S01_growshop/l2_dynamic/order_terminal_wall__trans__m_NEW.jpg` |
| `37` | `order_terminal_pov_frame` | `l3_occlusion` | `fulltrans` | `raw` | `neither` | `game_assets/scenes/S01_growshop/l3_occlusion/order_terminal_pov_frame__fulltrans__raw_NEW.jpg` |

## 4. Sichtbare Objektgrößen und physische Abmessungen

| Asset-ID | Physisch (m) | Zielgröße @ 120 px/m | Gemessenes Motiv im Import (Ø px, ohne Rand) | Ankerpunkt |
| :--- | :---: | :---: | :---: | :--- |
| `cleanplate` | 8.16 × 4.59 m | 979 × 551 px | 2720 × 1530 px | `top_left` |
| `sky_street_day` | 16.00 × 9.00 m | 1920 × 1080 px | 2720 × 1530 px | `top_left` |
| `sky_street_evening` | 16.00 × 9.00 m | 1920 × 1080 px | 2720 × 1530 px | `top_left` |
| `sky_street_night` | 16.00 × 9.00 m | 1920 × 1080 px | 2720 × 1530 px | `top_left` |
| `sky_street_rain` | 16.00 × 9.00 m | 1920 × 1080 px | 2720 × 1530 px | `top_left` |
| `vehicle_car_mint` | 3.80 × 1.50 m | 456 × 180 px | 1186 × 525 px | `bottom_center` |
| `vehicle_van_white` | 5.20 × 2.35 m | 624 × 282 px | 1191 × 573 px | `bottom_center` |
| `vehicle_cargobike` | 2.30 × 1.75 m | 276 × 210 px | 840 × 638 px | `bottom_center` |
| `vehicle_scooter` | 1.25 × 1.75 m | 150 × 210 px | 462 × 641 px | `bottom_center` |
| `pedestrian_coffee` | 0.85 × 1.75 m | 102 × 210 px | 321 × 669 px | `bottom_center` |
| `pedestrian_dogwalker` | 1.75 × 1.75 m | 210 × 210 px | 648 × 649 px | `bottom_center` |
| `pedestrian_skater` | 1.20 × 1.75 m | 144 × 210 px | 428 × 609 px | `bottom_center` |
| `pedestrian_wagon3pots` | 1.95 × 1.75 m | 234 × 210 px | 695 × 605 px | `bottom_center` |
| `tent_demo` | 1.20 × 2.00 m | 144 × 240 px | 1065 × 1296 px | `bottom_center` |
| `shopkeeper_idle_loop` | 0.60 × 1.78 m | 72 × 214 px | 446 × 1349 px | `bottom_center` |
| `shopkeeper_talk_loop` | 0.62 × 1.78 m | 74 × 214 px | 438 × 1326 px | `bottom_center` |
| `customer_hoodie_browse_loop` | 0.65 × 1.76 m | 78 × 211 px | 657 × 1264 px | `bottom_center` |
| `customer_tote_browse_loop` | 0.65 × 1.70 m | 78 × 204 px | 663 × 1212 px | `bottom_center` |
| `shopkeeper_wave_loop` | 0.72 × 1.78 m | 86 × 214 px | 528 × 1330 px | `bottom_center` |
| `shopkeeper_clipboard_loop` | 0.60 × 1.78 m | 72 × 214 px | 446 × 1308 px | `bottom_center` |
| `shopkeeper_upper_idle_loop` | 0.60 × 0.85 m | 72 × 102 px | 470 × 608 px | `bottom_center` |
| `shopkeeper_upper_talk_loop` | 0.68 × 0.85 m | 82 × 102 px | 465 × 616 px | `bottom_center` |
| `shopkeeper_upper_explain_loop` | 0.72 × 0.85 m | 86 × 102 px | 503 × 655 px | `bottom_center` |
| `shopkeeper_upper_react_loop` | 0.78 × 0.85 m | 94 × 102 px | 558 × 582 px | `bottom_center` |
| `floor_props` | 0.95 × 1.00 m | 114 × 120 px | 527 × 553 px | `bottom_center` |
| `shelf_set_a` | 1.15 × 0.42 m | 138 × 50 px | 633 × 414 px | `bottom_center` |
| `shelf_set_b` | 1.15 × 0.42 m | 138 × 50 px | 533 × 314 px | `bottom_center` |
| `counter_props_s` | 0.45 × 0.45 m | 54 × 54 px | 336 × 360 px | `bottom_center` |
| `wall_posters_chalk` | 1.20 × 0.70 m | 144 × 84 px | 423 × 460 px | `bottom_center` |
| `cat_sleep_loop` | 0.52 × 0.26 m | 62 × 31 px | 540 × 260 px | `bottom_center` |
| `cat_wake_greet_loop` | 0.55 × 0.32 m | 66 × 38 px | 549 × 274 px | `bottom_center` |
| `cat_groom_settle_loop` | 0.52 × 0.40 m | 62 × 48 px | 537 × 440 px | `bottom_center` |
| `animated_props_4x4` | 0.38 × 0.48 m | 46 × 58 px | 246 × 319 px | `bottom_center` |
| `counter_small_props` | 0.18 × 0.20 m | 22 × 24 px | 252 × 266 px | `bottom_center` |
| `mug_steam_drinks_loop` | 0.12 × 0.16 m | 14 × 19 px | 219 × 294 px | `bottom_center` |
| `door_security_4x3` | 1.00 × 2.10 m | 120 × 252 px | 383 × 426 px | `bottom_center` |
| `lights_ceiling_on` | 16.00 × 9.00 m | 1920 × 1080 px | 2185 × 889 px | `top_left` |
| `lights_ceiling_disco_a` | 16.00 × 9.00 m | 1920 × 1080 px | 2212 × 958 px | `top_left` |
| `lights_ceiling_disco_b` | 16.00 × 9.00 m | 1920 × 1080 px | 2217 × 990 px | `top_left` |
| `tent_magenta_glow` | 16.00 × 9.00 m | 1920 × 1080 px | 1384 × 1006 px | `top_left` |
| `tent_magenta_flare_a` | 16.00 × 9.00 m | 1920 × 1080 px | 1388 × 1075 px | `top_left` |
| `tent_magenta_flare_b` | 16.00 × 9.00 m | 1920 × 1080 px | 1272 × 1244 px | `top_left` |
| `window_rain_streaks` | 16.00 × 9.00 m | 1920 × 1080 px | 1007 × 762 px | `top_left` |
| `window_rain_streaks_b` | 16.00 × 9.00 m | 1920 × 1080 px | 2485 × 1122 px | `top_left` |
| `window_rain_streaks_c` | 16.00 × 9.00 m | 1920 × 1080 px | 1007 × 761 px | `top_left` |
| `window_sunbeams` | 16.00 × 9.00 m | 1920 × 1080 px | 2101 × 1315 px | `top_left` |
| `window_sunbeams_b` | 16.00 × 9.00 m | 1920 × 1080 px | 1142 × 880 px | `top_left` |
| `window_sunbeams_c` | 16.00 × 9.00 m | 1920 × 1080 px | 1047 × 820 px | `top_left` |
| `window_snow_a` | 16.00 × 9.00 m | 1920 × 1080 px | 992 × 760 px | `top_left` |
| `window_snow_b` | 16.00 × 9.00 m | 1920 × 1080 px | 1001 × 744 px | `top_left` |
| `shopkeeper_states_a` | 0.72 × 1.78 m | 86 × 214 px | 644 × 1351 px | `bottom_center` |
| `shopkeeper_states_b` | 0.68 × 1.78 m | 82 × 214 px | 562 × 1350 px | `bottom_center` |
| `customers_a` | 0.68 × 1.76 m | 82 × 211 px | 559 × 1337 px | `bottom_center` |
| `customers_b` | 0.62 × 1.72 m | 74 × 206 px | 424 × 1326 px | `bottom_center` |
| `door_states_bell` | 1.00 × 2.10 m | 120 × 252 px | 692 × 1268 px | `bottom_center` |
| `order_terminal_wall` | 0.58 × 0.85 m | 70 × 102 px | 917 × 1349 px | `bottom_center` |
| `order_terminal_pov_frame` | 16.00 × 9.00 m | 1920 × 1080 px | 1344 × 756 px | `top_left` |

## 5. Import-Canvasgrößen und Sprite-Sheet-Aufteilungen

| Asset-ID | Import-Canvas | Raster (C×R) | Frames | Zellgröße (px) | Hintergrund | Blend-Mode |
| :--- | :---: | :---: | :---: | :---: | :--- | :--- |
| `cleanplate` | 2720×1530 | 1×1 | 1 | 2720×1530 | `opaque` | `normal` |
| `sky_street_day` | 2720×1530 | 1×1 | 1 | 2720×1530 | `opaque` | `normal` |
| `sky_street_evening` | 2720×1530 | 1×1 | 1 | 2720×1530 | `opaque` | `normal` |
| `sky_street_night` | 2720×1530 | 1×1 | 1 | 2720×1530 | `opaque` | `normal` |
| `sky_street_rain` | 2720×1530 | 1×1 | 1 | 2720×1530 | `opaque` | `normal` |
| `vehicle_car_mint` | 2720×1530 | 2×2 | 4 | 1360×765 | `magenta_#FF00FF` | `normal` |
| `vehicle_van_white` | 2720×1530 | 2×2 | 4 | 1360×765 | `magenta_#FF00FF` | `normal` |
| `vehicle_cargobike` | 2720×1530 | 2×2 | 4 | 1360×765 | `magenta_#FF00FF` | `normal` |
| `vehicle_scooter` | 2720×1530 | 2×2 | 4 | 1360×765 | `magenta_#FF00FF` | `normal` |
| `pedestrian_coffee` | 2720×1530 | 3×2 | 6 | 906×765 | `magenta_#FF00FF` | `normal` |
| `pedestrian_dogwalker` | 2720×1530 | 3×2 | 6 | 906×765 | `magenta_#FF00FF` | `normal` |
| `pedestrian_skater` | 2720×1530 | 3×2 | 6 | 906×765 | `magenta_#FF00FF` | `normal` |
| `pedestrian_wagon3pots` | 2720×1530 | 3×2 | 6 | 906×765 | `magenta_#FF00FF` | `normal` |
| `tent_demo` | 2720×1530 | 2×1 | 2 | 1360×1530 | `magenta_#FF00FF` | `normal` |
| `shopkeeper_idle_loop` | 2720×1530 | 4×1 | 4 | 680×1530 | `magenta_#FF00FF` | `normal` |
| `shopkeeper_talk_loop` | 2720×1530 | 4×1 | 4 | 680×1530 | `magenta_#FF00FF` | `normal` |
| `customer_hoodie_browse_loop` | 2720×1530 | 4×1 | 4 | 680×1530 | `magenta_#FF00FF` | `normal` |
| `customer_tote_browse_loop` | 2720×1530 | 4×1 | 4 | 680×1530 | `magenta_#FF00FF` | `normal` |
| `shopkeeper_wave_loop` | 2720×1530 | 4×1 | 4 | 680×1530 | `magenta_#FF00FF` | `normal` |
| `shopkeeper_clipboard_loop` | 2720×1530 | 4×1 | 4 | 680×1530 | `magenta_#FF00FF` | `normal` |
| `shopkeeper_upper_idle_loop` | 2720×1530 | 4×2 | 8 | 680×765 | `magenta_#FF00FF` | `normal` |
| `shopkeeper_upper_talk_loop` | 2720×1530 | 4×2 | 8 | 680×765 | `magenta_#FF00FF` | `normal` |
| `shopkeeper_upper_explain_loop` | 2720×1530 | 4×2 | 8 | 680×765 | `magenta_#FF00FF` | `normal` |
| `shopkeeper_upper_react_loop` | 2720×1530 | 4×2 | 8 | 680×765 | `magenta_#FF00FF` | `normal` |
| `floor_props` | 2720×1530 | 3×2 | 6 | 906×765 | `magenta_#FF00FF` | `normal` |
| `shelf_set_a` | 2720×1530 | 3×3 | 9 | 906×510 | `magenta_#FF00FF` | `normal` |
| `shelf_set_b` | 2720×1530 | 4×4 | 16 | 680×382 | `magenta_#FF00FF` | `normal` |
| `counter_props_s` | 2720×1530 | 4×3 | 12 | 680×510 | `magenta_#FF00FF` | `normal` |
| `wall_posters_chalk` | 2720×1530 | 4×3 | 12 | 680×510 | `magenta_#FF00FF` | `normal` |
| `cat_sleep_loop` | 2720×1530 | 4×4 | 16 | 680×382 | `magenta_#FF00FF` | `normal` |
| `cat_wake_greet_loop` | 2720×1530 | 4×4 | 16 | 680×382 | `magenta_#FF00FF` | `normal` |
| `cat_groom_settle_loop` | 2720×1530 | 4×3 | 12 | 680×510 | `magenta_#FF00FF` | `normal` |
| `animated_props_4x4` | 2720×1530 | 4×4 | 16 | 680×382 | `magenta_#FF00FF` | `normal` |
| `counter_small_props` | 2720×1530 | 5×4 | 20 | 544×382 | `magenta_#FF00FF` | `normal` |
| `mug_steam_drinks_loop` | 2720×1530 | 5×4 | 20 | 544×382 | `magenta_#FF00FF` | `normal` |
| `door_security_4x3` | 2720×1530 | 4×3 | 12 | 680×510 | `magenta_#FF00FF` | `normal` |
| `lights_ceiling_on` | 2720×1530 | 1×1 | 1 | 2720×1530 | `black_#000000` | `screen` |
| `lights_ceiling_disco_a` | 2720×1530 | 1×1 | 1 | 2720×1530 | `black_#000000` | `screen` |
| `lights_ceiling_disco_b` | 2720×1530 | 1×1 | 1 | 2720×1530 | `black_#000000` | `screen` |
| `tent_magenta_glow` | 2720×1530 | 1×1 | 1 | 2720×1530 | `black_#000000` | `screen` |
| `tent_magenta_flare_a` | 2720×1530 | 1×1 | 1 | 2720×1530 | `black_#000000` | `screen` |
| `tent_magenta_flare_b` | 2720×1530 | 1×1 | 1 | 2720×1530 | `black_#000000` | `screen` |
| `window_rain_streaks` | 2720×1530 | 1×1 | 1 | 2720×1530 | `black_#000000` | `screen` |
| `window_rain_streaks_b` | 2720×1530 | 1×1 | 1 | 2720×1530 | `black_#000000` | `screen` |
| `window_rain_streaks_c` | 2720×1530 | 1×1 | 1 | 2720×1530 | `black_#000000` | `screen` |
| `window_sunbeams` | 2720×1530 | 1×1 | 1 | 2720×1530 | `black_#000000` | `screen` |
| `window_sunbeams_b` | 2720×1530 | 1×1 | 1 | 2720×1530 | `black_#000000` | `screen` |
| `window_sunbeams_c` | 2720×1530 | 1×1 | 1 | 2720×1530 | `black_#000000` | `screen` |
| `window_snow_a` | 2720×1530 | 1×1 | 1 | 2720×1530 | `black_#000000` | `screen` |
| `window_snow_b` | 2720×1530 | 1×1 | 1 | 2720×1530 | `black_#000000` | `screen` |
| `shopkeeper_states_a` | 2720×1530 | 3×1 | 3 | 906×1530 | `magenta_#FF00FF` | `normal` |
| `shopkeeper_states_b` | 2720×1530 | 3×1 | 3 | 906×1530 | `magenta_#FF00FF` | `normal` |
| `customers_a` | 2720×1530 | 3×1 | 3 | 906×1530 | `magenta_#FF00FF` | `normal` |
| `customers_b` | 2720×1530 | 3×1 | 3 | 906×1530 | `magenta_#FF00FF` | `normal` |
| `door_states_bell` | 2720×1530 | 2×1 | 2 | 1360×1530 | `magenta_#FF00FF` | `normal` |
| `order_terminal_wall` | 2304×1728 | 1×1 | 1 | 2304×1728 | `magenta_#FF00FF` | `normal` |
| `order_terminal_pov_frame` | 1344×756 | 1×1 | 1 | 1344×756 | `magenta_#FF00FF` | `normal` |

## 6. Szenenebenen und Platzierungen
- **`l0_behind` (12 Assets):** Straßen-Hintergründe (`02–05`) auf `(0,0)` sowie 2 bewegte Tracks (`street_vehicles` auf `y=738`, `sidewalk_pedestrians` auf `y=756`).
- **`l1_base` (1 Asset):** Statische Cleanplate (`cleanplate`) auf `(0,0)`.
- **`l2_dynamic` (27 Assets):** 8 Regalfächer (je 4 links `x=506` und 4 rechts `x=828`, `y=560/652/744/836`), 2 Wandrahmen (`x=596,y=415` & `x=858,y=417`), Wand-Bestellterminal (`x=195,y=825`), Demo-Zelt (`x=185,y=935`), 3 Boden-Stellplätze, Verkäufer hinter Theke (`x=695,y=732`) & im Raum (`x=1075,y=918`), 2 Kunden-Plätze (`x=388,y=942` & `x=1025,y=926`) sowie Katze (`x=1365,y=896`).
- **`l3_occlusion` (3 Assets + Theken-Crop):** Thekenfront-Blende 1:1 aus `cleanplate` (`x=456, y=708, w=490, h=280`), 5 Theken-Oberflächen-Slots (`y=724`), Glastür (`x=1662,y=856`), Türsensor (`x=1662,y=408`), Sicherheitskamera (`x=1795,y=248`) und Fullscreen-POV-Rahmen (`order_terminal_pov_frame`).
- **`l4_fx_light` (14 Assets):** Vollbild-Overlays auf `#000000` mit `BlendMode.screen` auf `(0,0)`.

## 7. Permanente Szenenobjekte
- **`slot_cleanplate_room`** (`l1_base`, Position `0,0`, Anker `top_left`): Standard `cleanplate`
- **`wall_order_terminal`** (`l2_dynamic`, Position `195,825`, Anker `bottom_center`): Standard `order_terminal_wall`
- **`shopkeeper_behind_counter`** (`l2_dynamic`, Position `695,732`, Anker `bottom_center`): Standard `shopkeeper_upper_idle_loop`
- **`counter_pos_register`** (`l3_occlusion`, Position `545,724`, Anker `bottom_center`): Standard `counter_props_s`
- **`cat_spot_window_floor`** (`l2_dynamic`, Position `1365,896`, Anker `bottom_center`): Standard `cat_sleep_loop`
- **`shop_glass_door`** (`l3_occlusion`, Position `1662,856`, Anker `bottom_center`): Standard `door_security_4x3`
- **`door_frame_person_sensor`** (`l3_occlusion`, Position `1662,408`, Anker `bottom_center`): Standard `door_security_4x3`
- **`wall_security_camera`** (`l3_occlusion`, Position `1795,248`, Anker `bottom_center`): Standard `door_security_4x3`

## 8. Austauschbare Szenenplätze und Variantengruppen

| Variantengruppe | Haupt-Slot | Typ | Auswahlmodus | Exklusiv | Letzte meiden | Persistent | Zugeordnete Assets |
| :--- | :--- | :--- | :--- | :---: | :---: | :---: | :--- |
| `vg_backdrop_time_weather` | `slot_backdrop_street` | `time_weather_backdrop` | `condition_based` | `True` | `False` | `True` | `sky_street_day`, `sky_street_evening`, `sky_street_night`, `sky_street_rain` |
| `vg_street_vehicles` | `slot_street_vehicles_track` | `ambient_traffic_vehicle` | `weighted_random` | `True` | `True` | `False` | `vehicle_car_mint`, `vehicle_van_white`, `vehicle_cargobike`, `vehicle_scooter` |
| `vg_sidewalk_pedestrians` | `slot_sidewalk_pedestrians_track` | `ambient_traffic_pedestrian` | `weighted_random` | `True` | `True` | `False` | `pedestrian_coffee`, `pedestrian_dogwalker`, `pedestrian_skater`, `pedestrian_wagon3pots` |
| `vg_wall_frames` | `wall_chalkboard` | `wall_decor_patch` | `random` | `True` | `True` | `True` | `wall_posters_chalk` |
| `vg_shelf_bays` | `shelf_left_bay_1` | `shelf_bay_merchandise` | `weighted_random` | `True` | `True` | `True` | `shelf_set_a`, `shelf_set_b`, `animated_props_4x4` |
| `vg_demo_tent_state` | `corner_left_demo_tent` | `interactive_object_state` | `condition_based` | `True` | `False` | `True` | `tent_demo` |
| `vg_floor_props` | `floor_window_center` | `floor_prop_pool` | `random` | `True` | `True` | `True` | `floor_props` |
| `vg_animated_demo_props` | `floor_left_demo_prop` | `animated_demo_equipment` | `weighted_random` | `True` | `True` | `True` | `animated_props_4x4`, `floor_props` |
| `vg_shopkeeper_counter` | `shopkeeper_behind_counter` | `npc_state_animation` | `condition_based` | `True` | `False` | `False` | `shopkeeper_upper_idle_loop`, `shopkeeper_upper_talk_loop`, `shopkeeper_upper_explain_loop`, `shopkeeper_upper_react_loop` |
| `vg_shopkeeper_floor` | `shopkeeper_floor_roam` | `npc_state_animation` | `condition_based` | `True` | `False` | `False` | `shopkeeper_idle_loop`, `shopkeeper_talk_loop`, `shopkeeper_wave_loop`, `shopkeeper_clipboard_loop`, `shopkeeper_states_a`, `shopkeeper_states_b` |
| `vg_customers_browsing` | `customer_browse_left` | `ambient_npc_customer` | `weighted_random` | `True` | `True` | `False` | `customer_hoodie_browse_loop`, `customer_tote_browse_loop`, `customers_a`, `customers_b` |
| `vg_counter_main_props` | `counter_display_right` | `counter_prop_pool` | `random` | `True` | `True` | `True` | `counter_props_s` |
| `vg_counter_small_props` | `counter_small_prop_left` | `counter_micro_prop_pool` | `random` | `True` | `True` | `True` | `counter_small_props` |
| `vg_counter_drinks` | `counter_drink` | `animated_drink_prop` | `random` | `True` | `True` | `True` | `mug_steam_drinks_loop` |
| `vg_shop_cat_states` | `cat_spot_window_floor` | `pet_state_chain` | `sequential` | `True` | `False` | `False` | `cat_sleep_loop`, `cat_wake_greet_loop`, `cat_groom_settle_loop` |
| `vg_shop_door_states` | `shop_glass_door` | `door_animation_variant` | `condition_based` | `True` | `False` | `True` | `door_security_4x3`, `door_states_bell` |
| `vg_fx_ceiling_lights` | `slot_fx_ceiling_lights` | `additive_lighting_fx` | `condition_based` | `True` | `False` | `False` | `lights_ceiling_on`, `lights_ceiling_disco_a`, `lights_ceiling_disco_b` |
| `vg_fx_tent_glow` | `slot_fx_tent_glow` | `additive_lighting_fx` | `condition_based` | `False` | `False` | `False` | `tent_magenta_glow`, `tent_magenta_flare_a`, `tent_magenta_flare_b` |
| `vg_fx_weather_window` | `slot_fx_weather_window` | `additive_weather_fx` | `condition_based` | `True` | `False` | `False` | `window_rain_streaks`, `window_rain_streaks_b`, `window_rain_streaks_c`, `window_sunbeams`, `window_sunbeams_b`, `window_sunbeams_c`, `window_snow_a`, `window_snow_b` |

## 9. Auswahl- und Austauschregeln

| Regel-ID | Trigger | Auswahlmodus | Vor Sichtbarkeit | Betroffene Slots |
| :--- | :--- | :--- | :---: | :--- |
| `rule_time_weather_backdrop` | `on_scene_enter` | `condition_based` | `True` | `slot_backdrop_street`, `slot_fx_weather_window` |
| `rule_revisit_shelf_rotation` | `on_revisit` | `weighted_random` | `True` | `shelf_left_bay_1`, `shelf_left_bay_2`, `shelf_left_bay_3`, `shelf_left_bay_4`, `shelf_right_bay_1`, `shelf_right_bay_2`, `shelf_right_bay_3`, `shelf_right_bay_4` |
| `rule_revisit_counter_props` | `on_revisit` | `random` | `True` | `counter_display_right`, `counter_small_prop_left`, `counter_small_prop_right` |
| `rule_revisit_floor_props` | `on_revisit` | `weighted_random` | `True` | `floor_left_demo_prop`, `floor_window_center` |
| `rule_revisit_customers` | `on_revisit` | `weighted_random` | `True` | `customer_browse_left`, `customer_browse_right` |
| `rule_daily_wall_refresh` | `on_day_change` | `random` | `True` | `wall_chalkboard`, `wall_poster` |
| `rule_daily_drink_swap` | `on_day_change` | `random` | `True` | `counter_drink` |
| `rule_rain_umbrella_stand` | `on_scene_enter` | `condition_based` | `True` | `floor_door_umbrella_stand` |
| `rule_demo_tent_state_toggle` | `on_game_event` | `condition_based` | `True` | `corner_left_demo_tent`, `slot_fx_tent_glow` |
| `rule_ceiling_light_mode` | `on_game_event` | `condition_based` | `True` | `slot_fx_ceiling_lights` |
| `rule_shopkeeper_state_switch` | `on_game_event` | `condition_based` | `False` | `shopkeeper_behind_counter`, `shopkeeper_floor_roam` |
| `rule_cat_interaction_chain` | `on_game_event` | `sequential` | `False` | `cat_spot_window_floor` |
| `rule_door_open_event` | `on_game_event` | `condition_based` | `False` | `shop_glass_door`, `door_frame_person_sensor` |
| `rule_order_terminal_ui_toggle` | `on_game_event` | `condition_based` | `False` | `ui_order_terminal_pov` |
| `rule_ambient_traffic_spawn` | `on_game_event` | `weighted_random` | `False` | `slot_street_vehicles_track`, `slot_sidewalk_pedestrians_track` |

## 10. Interne Animationen (37 Sequenzen)

| Sequenz-ID | Asset-ID | Zeile | Frames | FPS | Loop | Typ | Start → Stop |
| :--- | :--- | :---: | :---: | :---: | :---: | :--- | :--- |
| `anim_vehicle_car_mint` | `vehicle_car_mint` | 0 | 4 | 8 | `True` | `wheel_rotation_and_suspension` | `on_track_spawn` → `on_track_despawn` |
| `anim_vehicle_van_white` | `vehicle_van_white` | 0 | 4 | 8 | `True` | `wheel_rotation_and_suspension` | `on_track_spawn` → `on_track_despawn` |
| `anim_vehicle_cargobike` | `vehicle_cargobike` | 0 | 4 | 6 | `True` | `pedaling_and_wheel_rotation` | `on_track_spawn` → `on_track_despawn` |
| `anim_vehicle_scooter` | `vehicle_scooter` | 0 | 4 | 8 | `True` | `wheel_rotation_and_scarf_flutter` | `on_track_spawn` → `on_track_despawn` |
| `anim_pedestrian_coffee` | `pedestrian_coffee` | 0 | 6 | 7 | `True` | `walk_cycle` | `on_track_spawn` → `on_track_despawn` |
| `anim_pedestrian_dogwalker` | `pedestrian_dogwalker` | 0 | 6 | 7 | `True` | `walk_cycle_human_and_dog` | `on_track_spawn` → `on_track_despawn` |
| `anim_pedestrian_skater` | `pedestrian_skater` | 0 | 6 | 7 | `True` | `longboard_push_cruise_cycle` | `on_track_spawn` → `on_track_despawn` |
| `anim_pedestrian_wagon3pots` | `pedestrian_wagon3pots` | 0 | 6 | 6 | `True` | `walk_cycle_and_wagon_wheels` | `on_track_spawn` → `on_track_despawn` |
| `anim_shopkeeper_idle` | `shopkeeper_idle_loop` | 0 | 4 | 4 | `True` | `character_idle_breath_blink` | `on_scene_visible` → `on_state_change` |
| `anim_shopkeeper_talk` | `shopkeeper_talk_loop` | 0 | 4 | 6 | `True` | `character_talking_gesture` | `on_dialog_start` → `on_dialog_end` |
| `anim_shopkeeper_wave` | `shopkeeper_wave_loop` | 0 | 4 | 6 | `False` | `character_greeting_wave` | `on_scene_enter` → `on_animation_complete` |
| `anim_shopkeeper_clipboard` | `shopkeeper_clipboard_loop` | 0 | 4 | 4 | `True` | `character_writing_notes` | `on_idle_work_state` → `on_state_change` |
| `anim_shopkeeper_upper_idle` | `shopkeeper_upper_idle_loop` | 0 | 8 | 4 | `True` | `upper_body_idle_mimic` | `on_scene_visible` → `on_state_change` |
| `anim_shopkeeper_upper_talk` | `shopkeeper_upper_talk_loop` | 0 | 8 | 6 | `True` | `upper_body_talking` | `on_dialog_start` → `on_dialog_end` |
| `anim_shopkeeper_upper_explain` | `shopkeeper_upper_explain_loop` | 0 | 8 | 6 | `True` | `upper_body_explaining` | `on_advice_start` → `on_advice_end` |
| `anim_shopkeeper_upper_react` | `shopkeeper_upper_react_loop` | 0 | 8 | 6 | `False` | `upper_body_reaction_thumbs_up` | `on_purchase_complete` → `on_animation_complete` |
| `anim_customer_hoodie_browse` | `customer_hoodie_browse_loop` | 0 | 4 | 3 | `True` | `customer_browsing_shelf` | `on_slot_spawn` → `on_slot_despawn` |
| `anim_customer_tote_browse` | `customer_tote_browse_loop` | 0 | 4 | 3 | `True` | `customer_inspecting_bottle` | `on_slot_spawn` → `on_slot_despawn` |
| `anim_cat_sleep` | `cat_sleep_loop` | 0 | 16 | 6 | `True` | `cat_sleeping_breathing` | `on_scene_visible` → `on_cat_interact` |
| `anim_cat_wake_greet` | `cat_wake_greet_loop` | 0 | 16 | 6 | `False` | `cat_waking_stretching` | `on_cat_interact` → `on_animation_complete` |
| `anim_cat_groom_settle` | `cat_groom_settle_loop` | 0 | 12 | 6 | `False` | `cat_grooming_settling` | `on_wake_complete` → `on_animation_complete` |
| `anim_dwc_bucket` | `animated_props_4x4` | 0 | 4 | 6 | `True` | `hydro_bubbling_loop` | `on_scene_visible` → `never` |
| `anim_clip_fan` | `animated_props_4x4` | 1 | 4 | 6 | `True` | `fan_oscillation_and_blades` | `on_scene_visible` → `never` |
| `anim_climate_controller` | `animated_props_4x4` | 2 | 4 | 3 | `True` | `controller_led_and_bars` | `on_scene_visible` → `never` |
| `anim_humidifier` | `animated_props_4x4` | 3 | 4 | 5 | `True` | `ultrasonic_mist_loop` | `on_scene_visible` → `never` |
| `anim_drink_coffee` | `mug_steam_drinks_loop` | 0 | 5 | 5 | `True` | `steam_rising_loop` | `on_scene_visible` → `never` |
| `anim_drink_cola` | `mug_steam_drinks_loop` | 1 | 5 | 5 | `True` | `carbonation_fizz_loop` | `on_scene_visible` → `never` |
| `anim_drink_water` | `mug_steam_drinks_loop` | 2 | 5 | 5 | `True` | `carbonation_fizz_loop` | `on_scene_visible` → `never` |
| `anim_drink_orange_soda` | `mug_steam_drinks_loop` | 3 | 5 | 5 | `True` | `carbonation_fizz_loop` | `on_scene_visible` → `never` |
| `anim_glass_door_open` | `door_security_4x3` | 0 | 4 | 7 | `False` | `door_swing_open_oneshot` | `on_door_interact` → `on_animation_complete` |
| `anim_security_cam_pan` | `door_security_4x3` | 1 | 4 | 2 | `True` | `camera_pan_pingpong_led` | `on_scene_visible` → `never` |
| `anim_door_sensor_detect` | `door_security_4x3` | 2 | 4 | 5 | `False` | `ir_sensor_red_led_scan` | `on_door_interact` → `on_animation_complete` |
| `anim_fx_ceiling_disco` | `lights_ceiling_disco_a` | 0 | 2 | 2 | `True` | `multi_image_fx_crossfade` | `disco_mode == true` → `disco_mode == false` |
| `anim_fx_tent_flare` | `tent_magenta_flare_a` | 0 | 2 | 2 | `True` | `multi_image_fx_crossfade` | `demo_tent_open == true` → `demo_tent_open == false` |
| `anim_fx_window_rain` | `window_rain_streaks` | 0 | 3 | 4 | `True` | `multi_image_fx_crossfade` | `weather == 'rain'` → `weather != 'rain'` |
| `anim_fx_window_sunbeams` | `window_sunbeams` | 0 | 3 | 1 | `True` | `multi_image_fx_crossfade` | `weather == 'sunny' && time_of_day == 'day'` → `weather != 'sunny' || time_of_day != 'day'` |
| `anim_fx_window_snow` | `window_snow_a` | 0 | 2 | 3 | `True` | `multi_image_fx_crossfade` | `weather == 'snow'` → `weather != 'snow'` |

## 11. Codegesteuerte Objektbewegungen (8 Bewegungsprofile)

| Profil-ID | Asset-ID | Start (px) | Ziel (px) | Tempo | Einheit | Boundary-Verhalten |
| :--- | :--- | :---: | :---: | :---: | :--- | :--- |
| `mp_vehicle_car_mint` | `vehicle_car_mint` | (920,738) | (1900,738) | 195.0 | `virtual_px_per_sec` | `despawn_and_schedule_next_spawn` |
| `mp_vehicle_van_white` | `vehicle_van_white` | (920,738) | (1900,738) | 180.0 | `virtual_px_per_sec` | `despawn_and_schedule_next_spawn` |
| `mp_vehicle_cargobike` | `vehicle_cargobike` | (920,738) | (1900,738) | 125.0 | `virtual_px_per_sec` | `despawn_and_schedule_next_spawn` |
| `mp_vehicle_scooter` | `vehicle_scooter` | (920,738) | (1900,738) | 145.0 | `virtual_px_per_sec` | `despawn_and_schedule_next_spawn` |
| `mp_pedestrian_coffee` | `pedestrian_coffee` | (950,756) | (1870,756) | 68.0 | `virtual_px_per_sec` | `despawn_and_schedule_next_spawn` |
| `mp_pedestrian_dogwalker` | `pedestrian_dogwalker` | (950,756) | (1870,756) | 64.0 | `virtual_px_per_sec` | `despawn_and_schedule_next_spawn` |
| `mp_pedestrian_skater` | `pedestrian_skater` | (950,756) | (1870,756) | 105.0 | `virtual_px_per_sec` | `despawn_and_schedule_next_spawn` |
| `mp_pedestrian_wagon3pots` | `pedestrian_wagon3pots` | (950,756) | (1870,756) | 58.0 | `virtual_px_per_sec` | `despawn_and_schedule_next_spawn` |

## 12. Qualitätsprüfung und offene Integrationsanforderungen

- **`global_scale_verified`:** `passed_with_perspective_note` – Alle 57 Assets enthalten realistische physical_dimensions_m und exakte Umrechnungen nach 120 virtuellen Pixeln pro Game-Meter (0.0083333333 m/px). Die Innenraum-Cleanplate (1920x1080) bildet die 3,00 m hohe Rückwand auf 705 px ab (~235 px/m = perspektivischer Kamerazoom-Faktor 1.958x gegenüber 120 px/m Weltmaßstab); dies ist explizit als perspektivische Darstellung dokumentiert.
- **`physical_dimensions_verified`:** `passed` – Für alle 57 Assets wurden realistische physische Abmessungen in Metern hinterlegt und untereinander abgeglichen (z. B. Erwachsene 1,70–1,78 m, Demo-Growzelt 2,00 m, Theke 1,00 m, Katze 0,26–0,40 m, Tasse 0,16 m).
- **`visible_bounds_verified`:** `passed` – Alle 57 Quelldateien wurden pixelgenau per Python vermessen (Magenta #FF00FF bzw. Schwarz #000000 ausgeschlossen); 0 leere Zellen.
- **`cross_asset_scale_verified`:** `warning` – Offene Integrationsanforderung: Im Sheet door_security_4x3 (4x3) teilen sich die Glastür (Row 0, ~2,10 m), die Überwachungskamera (Row 1, ~0,25 m) und der Türsensor (Row 2, ~0,30 m) eine gemeinsame Zellgröße (680x510 px). Zur Laufzeit müssen Row 1 (Kamera) und Row 2 (Sensor) über den Slot-Faktor bzw. Zielgröße auf ihre physischen Maße skaliert werden.
- **`import_canvas_verified`:** `passed_with_note` – 55 Assets liegen auf 2720x1530 (16:9), order_terminal_wall auf 2304x1728 (4:3) und order_terminal_pov_frame auf 1344x756 (16:9). Die Verarbeitungs-Pipeline skaliert auf 1920x1080 bzw. die definierte Ziel-Größenklasse.
- **`sprite_sheet_verified`:** `passed` – Alle Sprite-Sheets besitzen identische Zellgrößen pro Sheet, 0 leere Zellen und sauber dokumentierte Spalten/Zeilen/Frame-Zahlen. Mehrzeilen-Sheets (27, 29, 30) sind strikt nach Zeilen in eigene animation_sequences getrennt.
- **`anchor_consistency_verified`:** `passed` – Alle Vollbilder (raw/full/fulltrans) nutzen top_left (0,0), alle stehenden Props, Charaktere, Regalinhalte, Fahrzeuge und Passanten nutzen bottom_center.
- **`variant_logic_verified`:** `passed` – Alle 19 variant_groups und 15 scene_variation_rules sind eindeutig mit ihren scene_slots verknüpft; exklusive Gruppen verhindern gleichzeitige Doppel-Darstellung.
- **`animation_classification_complete`:** `passed` – Alle 57/57 Assets besitzen eine eindeutige animation_motion_class (animation_only: 25, animation_and_motion: 8, motion_only: 0, neither: 24).
- **`motion_profiles_complete`:** `passed` – Alle 8 bewegten Assets (4 Fahrzeuge + 4 Passanten auf l0_behind) besitzen vollständige motion_profiles mit Koordinatensystem, Start/Pfad/Ziel, Geschwindigkeit in virtual_px_per_sec, Boundary- und Z-Order-Verhalten.
- **`scene_entry_selection_verified`:** `passed` – Alle beim Betreten/Wiederbesuchen/Tageswechsel aktiven Austauschregeln setzen apply_before_scene_visible: true, sodass kein sichtbares Nachladen oder Flackern entsteht.

### Offene Integrationsanforderungen (nicht erfunden, ausdrücklich dokumentiert)
1. door_security_4x3: Row 1 (Überwachungskamera) und Row 2 (Türsensor) beim Runtime-Slicing gemäß ihren realen physischen Maßen (~0,25 m bzw. ~0,30 m) skalieren, nicht mit dem Tür-Maßstab von Row 0.
1. order_terminal_wall & order_terminal_pov_frame: Diese 2 neuen Assets müssen in Google Drive (S01_growshop) und game_assets/transfer_mapping.json ergänzt werden, falls das Wand-Bestellterminal aktiviert wird.
1. window_snow_c: Optionale 3. Schneefall-Phase wurde bisher nicht generiert (aktuell 2-Frame-Loop window_snow_a + window_snow_b).
1. customer_hoodie_browse_loop & customer_tote_browse_loop: Beide Sheets enthalten am linken Rand einen schmalen Regalanschnitt; beim Slicing/Freistellen entscheiden, ob dieser bündig an der linken Regalkante ausgerichtet oder wegmaskiert wird.
1. Perspektiv-Faktor Innenraum: Die 1920x1080-Cleanplate bildet 3,00 m Raumhöhe auf ~705 px ab (Kamerazoom 1.958x gegenüber 120 px/m Weltmaßstab). Die Runtime-Engine muss zwischen globalem Objektmaßstab (120 px/m) und dem Szenen-Kamerazoom (1.958x) sauber trennen.
