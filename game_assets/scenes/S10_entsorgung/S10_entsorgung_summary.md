# GrowCrafter Academy – `S10_entsorgung` Vollständiges Asset-Summary (20 Sheets)

## 1. Szenen-Überblick & Architektur
- **Szene:** Entsorgung / Grünschnitt- & Wertstoff-Hof (`S10_entsorgung`, ehem. `entsorgung`)
- **Zweck:** KCanG-konforme Überschuss- und Pflanzenabfall-Entsorgung (saubere, aufgeräumte europäische Innenhof- & Grünschnitt-Sammelstelle ohne Cannabis-Blüten/Pflanzenkörper, ohne Personen, ohne Schmutz-/Ungeziefer-Optik)
- **Format & Perspektive:** 16:9 (`1920×1080`), 1-Punkt-Frontalperspektive (Rückwand 100 % parallel zur Kamera, ≥ 10 % Safe Area links/rechts)
- **Gesamtumfang:** **20 Sheets** (`l0_behind`: 1 · `l1_base`: 1 · `l2_dynamic`: 16 · `l3_occlusion`: 1 · `l4_fx_light`: 1)

---

## 2. Basis-Set (Sheets 01 bis 10)

| Nr. | Transfer-Dateiname (`drive_filename`) | Layer | Raster / Frames | Größe | Blend | Zellen- / Frame-Zuordnung |
|---:|---|---|---|---|---|---|
| 01 | `scenes--S10_entsorgung--l1_base--cleanplate__full__raw_NEW.png` | `l1_base` | `1×1` | `raw` | `normal` | Leerer Innenhof: flach hellblauer Himmel (obere ~24–28 % für Layer-0-Cutout), Klinker-/Betonmauer mit Heckenkrone, leerer Holz-Unterstand + unbeleuchtete Wandleuchte links, geschlossenes graues Metalltor rechts, breites Verbundsteinpflaster mit Boden-Regengitter |
| 02 | `scenes--S10_entsorgung--l0_behind--courtyard_sky_day__full__raw_NEW.png` | `l0_behind` | `1×1` | `raw` | `normal` | Klarer freundlicher Taghimmel mit weißen Wolken und sehr dezenter pastelliger Nachbarhaus-Dachlinie ganz unten |
| 03 | `scenes--S10_entsorgung--l2_dynamic--greenwaste_container_xl__grid2x1__xl_NEW.png` | `l2_dynamic` | `2×1` (2 Zustände) | `xl` | `normal` | R1: [1] dunkelgrüner Grünschnitt-Abrollcontainer leer/sauber, [2] identischer Container gefüllt mit neutralem Garten-Grünschnitt, Zweigen & Laub |
| 04 | `scenes--S10_entsorgung--l2_dynamic--biobin_open_loop__loop2x2__m_NEW.png` | `l2_dynamic` | `2×2` (4 Frames) | `m` | `normal` | **Gameplay-Trigger Biotonne:** R1 [1] geschlossen, [2] ~35°; R2 [1] ~90° offen (leer), [2] umgeklappt mit neutralem Grünschnitt sichtbar |
| 05 | `scenes--S10_entsorgung--l2_dynamic--shredder_loop__loop2x2__m_NEW.png` | `l2_dynamic` | `2×2` (4 Frames) | `m` | `normal` | **Gameplay-Trigger Gartenhäcksler:** R1 [1] Ruhe leer, [2] Einwurf + Vibration; R2 [1] aktives Zerkleinern, [2] Korb gefüllt mit Mulch-Häcksel |
| 06 | `scenes--S10_entsorgung--l2_dynamic--other_bins_bags_m__grid3x2__m_NEW.png` | `l2_dynamic` | `3×2` (6 Zellen) | `m` | `normal` | R1: [1] blaue Papier-Tonne, [2] anthrazitfarbene Restmüll-Tonne, [3] gelbe Wertstoff-Tonne; R2: [1] offener grüner Gartensack (gefüllt), [2] zugebundener Gartensack, [3] schwarzer Thermo-Komposter |
| 07 | `scenes--S10_entsorgung--l2_dynamic--courtyard_props_xs__grid4x3__xs_NEW.png` | `l2_dynamic` | `4×3` (12 Zellen) | `xs` | `normal` | R1: Besen, Kehrschaufel+Handfeger, Handschuhe, gefalteter Sack; R2: 3 Kartons, Substrat-Eimer, Recycling-Schild (Piktogramm), Gießkanne; R3: Mulchhaufen, Zweigbündel, Regenpfütze, Spatz |
| 08 | `scenes--S10_entsorgung--l2_dynamic--shred_particles_bird__loop4x2__s_NEW.png` | `l2_dynamic` | `4×2` (2×4 Frames) | `s` | `normal` | R1 (`shred_particles_fall`, 4F): fallende grüne Häckselschnipsel; R2 (`courtyard_magpie_hop`, 4F): hüpfende Elster nach rechts |
| 09 | `scenes--S10_entsorgung--l3_occlusion--courtyard_foreground__grid2x1__xl_NEW.png` | `l3_occlusion` | `2×1` (2 Zellen) | `xl` | `normal` | R1: [1] grauer Metallpfosten + grüner Gitterzaun, [2] Vorderkante/Eckpfosten eines offenen grauen Hof-Unterstands |
| 10 | `scenes--S10_entsorgung--l4_fx_light--courtyard_light_rain__full__raw_NEW.png` | `l4_fx_light` | `1×1` | `raw` | `screen` | Auf `#000000`: warmweißer Wandleuchten-Lichtkegel links über dem Unterstand + kühler Mondlicht-Schimmer rechts |

---

## 3. Erweiterungs-Set: Dynamic Assets & Animierte Sequenzen (Sheets 11 bis 20)

| Nr. | Transfer-Dateiname (`drive_filename`) | Layer | Raster / Frames | Größe | Blend | Zellen- / Frame-Zuordnung |
|---:|---|---|---|---|---|---|
| 11 | `scenes--S10_entsorgung--l2_dynamic--metal_gate_open__loop2x2__xl_NEW.png` | `l2_dynamic` | `2×2` (4 Frames) | `xl` | `normal` | **Hoftor-Öffnungssequenz** (passend zu Bild 01 rechts): R1 [1] zu, [2] ~25°; R2 [1] ~55°, [2] ~90° weit geöffnet |
| 12 | `scenes--S10_entsorgung--l2_dynamic--wheelbarrow_compost_m__grid3x2__m_NEW.png` | `l2_dynamic` | `3×2` (6 Zellen) | `m` | `normal` | R1 Schubkarre: [1] leer, [2] mit Grünschnitt, [3] mit Komposterde; R2 Komposter: [1] offener Thermo-Komposter, [2] Holz-Komposter leer, [3] Holz-Komposter gefüllt |
| 13 | `scenes--S10_entsorgung--l2_dynamic--recycling_bins_open__loop4x2__m_NEW.png` | `l2_dynamic` | `4×2` (2×4 Frames) | `m` | `normal` | **Interaktive Tonnen-Öffnung:** R1 (`blue_paper_bin_open`) blaue Papiertonne zu → 35° → 90° → mit Kartons; R2 (`yellow_recycling_bin_open`) gelbe Wertstofftonne zu → 35° → 90° → mit Plastikflaschen/Töpfen |
| 14 | `scenes--S10_entsorgung--l2_dynamic--compost_steam_mulch__loop4x2__m_NEW.png` | `l2_dynamic` | `4×2` (2×4 Frames) | `m` | `normal` | R1 (`composter_warm_steam`, 4F): Thermo-Komposter mit sanft aufsteigendem Bio-Kompostdampf; R2 (`garden_bag_leaf_rustle`, 4F): offener grüner Gartensack mit hineinfallenden & raschelnden Blättern |
| 15 | `scenes--S10_entsorgung--l2_dynamic--hedge_ivy_wind__loop4x2__l_NEW.png` | `l2_dynamic` | `4×2` (2×4 Frames) | `l` | `normal` | **Wind-Loops für die Rückwand:** R1 (`wall_ivy_sway`, 4F) sanft wehende Efeuranken an der Mauerkrone; R2 (`hedge_crown_rustle`, 4F) raschelnde Heckenkrone mit aufflatternden Blättern |
| 16 | `scenes--S10_entsorgung--l2_dynamic--courtyard_cat_wall__loop4x2__s_NEW.png` | `l2_dynamic` | `4×2` (2×4 Frames) | `s` | `normal` | **Hof-Katze auf der Mauer:** R1 (`courtyard_cat_sit_idle`, 4F) sitzend, blinzelnd & schwanzwedelnd; R2 (`courtyard_cat_walk_right`, 4F) flüssiger Spaziergang nach rechts |
| 17 | `scenes--S10_entsorgung--l2_dynamic--hedgehog_squirrel_loops__loop4x2__s_NEW.png` | `l2_dynamic` | `4×2` (2×4 Frames) | `s` | `normal` | **Europäische Hof-Tiere:** R1 (`hedgehog_walk_right`, 4F) kleiner Igel watschelt nach rechts (Abend/Nacht); R2 (`red_squirrel_nibble_idle`, 4F) Eichhörnchen knabbert Haselnuss (Tag) |
| 18 | `scenes--S10_entsorgung--l2_dynamic--drain_puddle_leaves__loop4x2__s_NEW.png` | `l2_dynamic` | `4×2` (2×4 Frames) | `s` | `normal` | **Wetter-Boden-Loops:** R1 (`rain_puddle_ripples`, 4F) Regenpfütze mit Tropfen-Wellenringen; R2 (`wind_leaves_gust`, 4F) wirbelnder Blätter-Windstoß über das Pflaster |
| 19 | `scenes--S10_entsorgung--l2_dynamic--wall_lamp_butterflies__loop4x2__xs_NEW.png` | `l2_dynamic` | `4×2` (2×4 Frames) | `xs` | `normal` | R1 (`wall_lamp_switch_on`, 4F): Wandlaterne aus Bild 01 beim Einschalten (aus → flackern → hell → warmes Dauerlicht, kein Halo); R2 (`garden_butterflies_flutter`, 4F): zwei flatternde Gartenschmetterlinge |
| 20 | `scenes--S10_entsorgung--l2_dynamic--yard_tools_sorting_s__grid4x2__s_NEW.png` | `l2_dynamic` | `4×2` (8 Zellen) | `s` | `normal` | R1: [1] Laubrechen, [2] Kompostschaufel, [3] Kiste mit Terrakotta-Töpfen, [4] Gartenschlauch auf Wandrolle; R2: [1] Holz-Tritthocker, [2] Warnpylon, [3] Papier-Gartensack-Stapel, [4] Holz-Vogelhäuschen |

---

## 4. Integrations- & Gameplay-Hinweise
- **Layer-0-Wiederverwendung (`S05_stadtstrasse_01`):** Bild 02 deckt den Taghimmel ab; Abend-, Nacht- und Regen-Himmel (`sky_evening`, `sky_night`, `sky_rain`) sowie optional `rain_overlay` werden direkt aus `S05_stadtstrasse_01` wiederverwendet.
- **Tageszeit- & Wetter-Kopplung:**
  - **Sonniger Tag:** Gartenschmetterlinge (Bild 19 R2), Eichhörnchen (Bild 17 R2), Katze auf der Mauer (Bild 16), Elster (Bild 08 R2), wehende Efeuranken/Hecke (Bild 15).
  - **Kühler Morgen / Herbst:** Dampfender Thermo-Komposter (Bild 14 R1) + wirbelnder Blätter-Windstoß (Bild 18 R2).
  - **Regenwetter:** Animierte Regenpfütze mit Tropfen-Ringen (Bild 18 R1) + optionales Regen-Overlay aus `S05_stadtstrasse_01`.
  - **Abend / Nacht:** Wandlaternen-Einschaltsequenz (Bild 19 R1) synchron mit dem `BlendMode.screen`-Lichtkegel (Bild 10) + watschelnder Igel am Boden (Bild 17 R1).
- **Interaktive KCanG- & Sortier-Trigger:**
  - **Biotonne (Bild 04) + Häckselschnipsel (Bild 08 R1)** & **Gartenhäcksler (Bild 05) + Grünschnitt-Container (Bild 03)** für KCanG-Überschuss-Vernichtung.
  - **Blaue & Gelbe Tonne (Bild 13)** + **Schubkarre/Komposter-Zustände (Bild 12)** + **Hoftor (Bild 11)** für lebendiges Recycling- und Hof-Feedback.
