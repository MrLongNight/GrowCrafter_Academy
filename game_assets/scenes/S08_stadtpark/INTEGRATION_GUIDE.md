# GrowCrafter Academy – `S08_stadtpark` Asset-Summary

- **Kanonische Szenen-ID:** `S08_stadtpark` (Treffpunkt mit Freunden & satirisch-abstrakte Risiko-/Stealth-Mechanik)
- **Gesamtumfang:** **28 Asset-Sheets** (16:9, Referenz `1920x1080`, streng parallele 2D-Side-Scroller-Seitenansicht)
- **Stil & Compliance:** Modern 2D Adult Comic / Cartoon Game Art (`#3B2A20`-Outlines, Flat Cel-Shading mit einem weichen Schattenton, Licht von oben links). Strikte Compliance: kein Text, keine Logos, keine Waffen, keine Cannabis-/Rauch-Motive; Übergabe-Requisiten sind ausschließlich neutrale Tüten, Gläser, Rucksäcke, Stoffbeutel und Spielmünzen.

---

## 1. Zonen, Freistellung & Shared-Wiederverwendung

- **Normalisierte Spielzonen:**
  - **Haupt-Kiesweg (Patrouille & Passanten):** `patrol_lane_y = 0.90` (Spanne `0.83–0.98`)
  - **Treffpunkt-Bucht (mitte-rechts, halb-geschützt):** `hangout_bay_rect = { x: 0.52, y: 0.72, w: 0.40, h: 0.14 }`
  - **Frühwarnung links:** `left_warning_spawn_x = -0.08`, Sichtfenster `0.00–0.48`
- **Shared-Assets aus `S06_stadtstrasse_01`:**
  - Himmel (`l0_behind`): `sky_day`, `sky_evening`, `sky_night`, `sky_rain` hinter dem ausgestanzten oberen Himmelsstreifen von Asset 01.
  - Starkregen (`l4_fx_light`): `rain_overlay__full__raw_NEW.png` per `screen`-Blend.
- **Hintergrund- & Blend-Regeln:**
  - `01`: opake Clean Plate (kein Magenta).
  - `02–16` & `21–28`: `#FF00FF` Chroma-Keying (`normal`, Anker meist `bottom_center`, `27` auf `center`).
  - `17–20`: reines `#000000` (`screen`-Blend).

---

## 2. Übersicht aller 28 Assets

| Nr. | Layer | Ziel-Dateiname (`game_assets/scenes/S08_stadtpark/...`) | Raster / Frames | Größe | Blend | Inhalt & Nutzung |
|---:|---|---|---|---|---|---|
| 01 | `l1_base` | `l1_base/cleanplate__full__raw_NEW.png` | `1x1` | `raw` | `normal` | Clean Plate mit flachem Himmel-Cutout, Kiesweg, Wiese links & Treffpunkt-Bucht mitte-rechts |
| 02 | `l2_dynamic` | `l2_dynamic/hangout_structures_xl__grid2x1__xl_NEW.png` | `2x1` (2) | `xl` | `normal` | Holz-Regenpavillon + Steinmauer-Hecken-Modul |
| 03 | `l2_dynamic` | `l2_dynamic/hangout_furniture_m__grid3x2__m_NEW.png` | `3x2` (6) | `m` | `normal` | 2 Parkbänke, Mülleimer, Steinstufe, Fahrradständer, Infotafel |
| 04 | `l3_occlusion` | `l3_occlusion/park_cover_foreground__grid3x1__xl_NEW.png` | `3x1` (3) | `xl` | `normal` | Parklaterne (AUS), Laubbaum-Rahmen, Busch-Blende |
| 05 | `l2_dynamic` | `l2_dynamic/buddy_alex_idle_handover__loop4x2__l_NEW.png` | `4x2` (2×4f) | `l` | `normal` | Alex: Wartend/Umschauen + neutrale Papiertüten-Übergabe |
| 06 | `l2_dynamic` | `l2_dynamic/buddy_alex_sit_stealth__loop4x2__l_NEW.png` | `4x2` (2×4f) | `l` | `normal` | Alex: Sitz-Loop (ohne Bank) + Unschuldig-Pfeifen-Stealth |
| 07 | `l2_dynamic` | `l2_dynamic/buddy_sam_states__loop4x2__l_NEW.png` | `4x2` (2×4f) | `l` | `normal` | Sam: Wartend/Begrüßung + Stoffbeutel & Handy-Tarnung |
| 08 | `l2_dynamic` | `l2_dynamic/buddy_marco_states__loop4x2__l_NEW.png` | `4x2` (2×4f) | `l` | `normal` | Marco: Nervöses Warten + hastige Übergabe & Flucht-Start |
| 09 | `l2_dynamic` | `l2_dynamic/patrol_officer_walk__loop3x2__l_NEW.png` | `3x2` (6f) | `l` | `normal` | Neutrale Parkstreife: 6-Frame-Gehzyklus nach rechts |
| 10 | `l2_dynamic` | `l2_dynamic/patrol_officer_inspect__loop4x2__l_NEW.png` | `4x2` (2×4f) | `l` | `normal` | Parkstreife: Prüfen/Notieren + Stopp-/Kontroll-Reaktion |
| 11 | `l2_dynamic` | `l2_dynamic/witness_neighbor_walk__loop3x2__m_NEW.png` | `3x2` (6f) | `m` | `normal` | Zeugin 1 (Nachbarin): Gehzyklus mit Seitenblick |
| 12 | `l2_dynamic` | `l2_dynamic/witness_birdwatcher__loop3x2__m_NEW.png` | `3x2` (6f) | `m` | `normal` | Comedy-Zeuge 2 (Vogelbeobachter): Fernglas-Fehlalarm |
| 13 | `l2_dynamic` | `l2_dynamic/handover_props_s__grid4x2__s_NEW.png` | `4x2` (8) | `s` | `normal` | Neutrale Requisiten: Tüte, Bügelglas, Rucksack, Beutel, Box, Kaffee, Münzen, Skateboard |
| 14 | `l2_dynamic` | `l2_dynamic/risk_stealth_icons_xs__grid4x3__xs_NEW.png` | `4x3` (12) | `xs` | `normal` | Risiko-/Stealth-Icons (`?`, `!`, Auge, Haken, Emotes, Ping-Handy, Pfütze, Details) |
| 15 | `l2_dynamic` | `l2_dynamic/park_ambient_loops__loop4x2__s_NEW.png` | `4x2` (2×4f) | `s` | `normal` | Fliegende Amsel (`COMEDY_BIRD_FLYBY`) + raschelnder Busch |
| 16 | `l2_dynamic` | `l2_dynamic/park_trees_cover_xl__grid3x1__xl_NEW.png` | `3x1` (3) | `xl` | `normal` | Laubbaum, Birke, Sichtschutz-Hecke |
| 17 | `l4_fx_light` | `l4_fx_light/park_lamps_dusk_night__full__raw_NEW.png` | `1x1` | `raw` | `screen` | Zwei Laternenkegel auf Hauptweg; Nische im Halbschatten |
| 18 | `l4_fx_light` | `l4_fx_light/patrol_flashlight_cone__full__raw_NEW.png` | `1x1` | `raw` | `screen` | Taschenlampen-Kegel (an X-Position & `flipX` der Nacht-Streife koppeln) |
| 19 | `l4_fx_light` | `l4_fx_light/park_sunbeams_day__full__raw_NEW.png` | `1x1` | `raw` | `screen` | Tageslicht-Sonnenstrahlen von links oben |
| 20 | `l4_fx_light` | `l4_fx_light/park_evening_mist__full__raw_NEW.png` | `1x1` | `raw` | `screen` | Abend-/Nachtnebel im unteren Drittel + Niesel-Schlieren |
| 21 | `l2_dynamic` | `l2_dynamic/buddy_alex_walk__loop3x2__l_NEW.png` | `3x2` (6f) | `l` | `normal` | Alex: Kommen-/Gehen-Gehzyklus |
| 22 | `l2_dynamic` | `l2_dynamic/buddy_sam_sit_walk__loop4x2__l_NEW.png` | `4x2` (2×4f) | `l` | `normal` | Sam: Sitz-Loop (ohne Bank) + Gehzyklus |
| 23 | `l2_dynamic` | `l2_dynamic/buddy_marco_sit_run__loop4x2__l_NEW.png` | `4x2` (2×4f) | `l` | `normal` | Marco: Nervöser Sitz-Loop (ohne Bank) + Flucht-Gehzyklus |
| 24 | `l2_dynamic` | `l2_dynamic/patrol_officer_night_walk__loop3x2__l_NEW.png` | `3x2` (6f) | `l` | `normal` | Parkstreife (Nacht): Gehzyklus mit erhobener Taschenlampe |
| 25 | `l2_dynamic` | `l2_dynamic/witness_dogwalker_park__loop3x2__m_NEW.png` | `3x2` (6f) | `m` | `normal` | Zeuge 3: Spaziergänger mit Hund an der Leine |
| 26 | `l2_dynamic` | `l2_dynamic/park_animals_squirrel_bird__loop4x2__s_NEW.png` | `4x2` (2×4f) | `s` | `normal` | Eichhörnchen-Sprungloop + hüpfend-pickende Amsel |
| 27 | `l2_dynamic` | `l2_dynamic/park_ambient_leaves_moths__loop4x2__s_NEW.png` | `4x2` (2×4f) | `s` | `normal` | Wirbelnde Blätter + Nachtfalter an Laternen |
| 28 | `l2_dynamic` | `l2_dynamic/hangout_prop_loops__loop4x2__s_NEW.png` | `4x2` (2×4f) | `s` | `normal` | Pulsierende Bluetooth-Box + Rucksack-Verstau-Loop |

---

## 3. Gameplay-Ablauf & Audio-Kopplung (`AUDIO_SPEC.md`)

- **Timing & Stealth:** Kumpel kommen (`21`, `22 R2`) oder sitzen (`06 R1`, `22 R1`, `23 R1`) in der Nische. Bei Annäherung der Streife (`09` / `24` + Kegel `18`) oder Zeugen (`11`, `12`, `25`) wechseln Kumpel in Tarn-Loops (`06 R2`, `07 R2`, `08 R2`, `23 R2`). Wird während der Übergabe im Lichtkegel erfasst, triggert die Streife `10` mit `?` / `!` (`14`).
- **Audio-Triggers:** `AMB_PARK_DAY` (`15 R2`, `26`, `27 R1`), `AMB_PARK_NIGHT` (`17`, `20`, `27 R2`), `SFX_PHONE_PING`, `SFX_PAPER_BAG_RUSTLE` (`28 R2`), `SFX_COIN_CLINK`, `SFX_FOOTSTEPS_GRAVEL`, `SFX_STEALTH_SUSPICION`, `SFX_STEALTH_ALERT`, `SFX_COMEDY_WHISTLE_INNOCENT`, `SFX_FLASHLIGHT_CLICK`, `COMEDY_BIRD_FLYBY`.