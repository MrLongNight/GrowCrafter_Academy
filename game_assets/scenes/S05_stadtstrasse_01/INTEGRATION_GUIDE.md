# GrowCrafter Academy – `S05_stadtstrasse_01` (Wohnstraße / Heimat-Kiez) Asset-Summary

## 1. Szenen-Architektur & Pipeline-Hinweise
- **Kanonische Szenen-ID:** `S05_stadtstrasse_01` (`game_assets/scenes/S05_stadtstrasse_01/`)
- **Projektion & Format:** 16:9 (`1920x1080`), streng parallele 2D-Side-Scroller-Seitenansicht.
- **5-Ebenen-Sandwich:**
  1. `l0_behind`: 4 deckungsgleiche Himmelszustände (`sky_day`, `sky_evening`, `sky_night`, `sky_rain`).
  2. `l1_base`: `cleanplate__full__raw_NEW.png` (oberes einfarbiges Hellblau per Pipeline-Maske für `l0_behind` ausstanzen → `_fulltrans_`).
  3. `l2_dynamic`: Parkende Autos, fahrende Fahrzeuge, Passanten, Fassaden-Patches, Gehweg-Props, Tiere & Comedy-Loops (`#FF00FF` Chroma-Keying, Anker `bottom_center`).
  4. `l3_occlusion`: Straßenlaterne, junger Laubbaum sowie Vorgartenzaun + Poller als echte Tiefenblenden vor Gehweg und Fahrbahn.
  5. `l4_fx_light`: 4 Vollbild-FX-Overlays auf reinem `#000000` (kein Chroma-Keying; in Flame/Flutter mit `BlendMode.screen` oder `BlendMode.plus` rendern).
- **Wiederverwendung aus `_shared` / `S01_growshop`:** Die 4 Fahrzeuge (`car_mint`, `van_white`, `cargobike`, `scooter`) und 4 Passanten (`coffee`, `dogwalker`, `skater`, `wagon3pots`) können direkt auf Fahrbahn- bzw. Gehweg-Y-Linie (inkl. `flipX`) in `S05_stadtstrasse_01` gespawnt werden.

---

## 2. Übersicht aller 20 Sheets (Nr. 01 bis 20)

| Nr. | Transfer-Dateiname (`drive_filename`) | Layer | Raster / Frames | Größe | Blend | Zellen- / Frame-Zuordnung |
| --- | --- | --- | --- | --- | --- | --- |
| 01 | `scenes--S05_stadtstrasse_01--l1_base--cleanplate__full__raw_NEW.png` | `l1_base` | `1x1` | `raw` | `normal` | Leere Wohnstraße (Creme, Terrakotta-Sand, Steingrau), Spieler-Hauseingang links-mitte, flach hellblauer Himmel zum Ausstanzen |
| 02 | `scenes--S05_stadtstrasse_01--l0_behind--sky_day__full__raw_NEW.png` | `l0_behind` | `1x1` | `raw` | `normal` | Sonniger Taghimmel mit weißen Wolken & tiefer Dach-/Baumsilhouette |
| 03 | `scenes--S05_stadtstrasse_01--l0_behind--sky_evening__full__raw_NEW.png` | `l0_behind` | `1x1` | `raw` | `normal` | Golden-Hour-/Abendhimmel auf exakt derselben Horizontlinie |
| 04 | `scenes--S05_stadtstrasse_01--l0_behind--sky_night__full__raw_NEW.png` | `l0_behind` | `1x1` | `raw` | `normal` | Klarer Nachthimmel mit Mondsichel, Sternen & dunkler Silhouette |
| 05 | `scenes--S05_stadtstrasse_01--l0_behind--sky_rain__full__raw_NEW.png` | `l0_behind` | `1x1` | `raw` | `normal` | Bewölkter graublauer Regenhimmel (ohne Regenstreifen im Vordergrund) |
| 06 | `scenes--S05_stadtstrasse_01--l2_dynamic--parked_cars__grid2x2__xl_NEW.png` | `l2_dynamic` | `2x2` (4 Zellen) | `xl` | `normal` | R1 (rechts): [1] graublauer E-Kleinwagen, [2] silberner Kombi; R2 (links): [1] ockerfarbener Hatchback, [2] dunkelgrüner Kombi/Van |
| 07 | `scenes--S05_stadtstrasse_01--l2_dynamic--vehicle_kombi_blue__loop2x2__m_NEW.png` | `l2_dynamic` | `2x2` (4 Frames) | `m` | `normal` | 4-Frame-Fahr-Loop (rechts): dunkelblauer Kombi mit Fahrer (Brille) & rotierenden 4-Speichen-Felgen (0° / 22,5° / 45° / 67,5°) |
| 08 | `scenes--S05_stadtstrasse_01--l2_dynamic--vehicle_bike_commuter__loop2x2__m_NEW.png` | `l2_dynamic` | `2x2` (4 Frames) | `m` | `normal` | 4-Frame-Tret-Loop (rechts): Radfahrerin mit Helm & Korb auf cremefarbenem Citybike |
| 09 | `scenes--S05_stadtstrasse_01--l2_dynamic--house_doors_windows__grid3x2__m_NEW.png` | `l2_dynamic` | `3x2` (6 Zellen) | `m` | `normal` | R1: [1] Haustür zu, [2] Haustür halboffen, [3] Fenster mit Comic-Riss (`COMEDY_BALL_WINDOW`); R2: [1] Balkon-Blumenkasten, [2] Wäscheständer mit 3 Shirts, [3] 2 gestapelte Versandpakete |
| 10 | `scenes--S05_stadtstrasse_01--l3_occlusion--street_foreground__grid3x1__xl_NEW.png` | `l3_occlusion` | `3x1` (3 Zellen) | `xl` | `normal` | R1: [1] ausgeschaltete Straßenlaterne, [2] junger Laubbaum, [3] Vorgartenzaun + 2 Gehweg-Poller |
| 11 | `scenes--S05_stadtstrasse_01--l2_dynamic--pedestrian_jogger__loop3x2__m_NEW.png` | `l2_dynamic` | `3x2` (6 Frames) | `m` | `normal` | 6-Frame-Laufzyklus (rechts): Jogger mit Sportjacke, Shorts & Kopfhörern (R1 [1–3] rechts, R2 [1–3] links) |
| 12 | `scenes--S05_stadtstrasse_01--l2_dynamic--pedestrian_stroller__loop3x2__m_NEW.png` | `l2_dynamic` | `3x2` (6 Frames) | `m` | `normal` | 6-Frame-Gehzyklus (rechts): Elternteil mit dunkelblauem Kinderwagen inkl. drehender Räder |
| 13 | `scenes--S05_stadtstrasse_01--l2_dynamic--street_bins_bikes_m__grid3x2__m_NEW.png` | `l2_dynamic` | `3x2` (6 Zellen) | `m` | `normal` | R1: [1] Mülltonnen-Paar (blau/anthrazit), [2] Fahrradständer leer, [3] Fahrradständer mit 2 Rädern; R2: [1] gelber Briefkasten blank, [2] Holz-Sitzbank, [3] Absperrbarke + 2 Pylonen |
| 14 | `scenes--S05_stadtstrasse_01--l2_dynamic--street_small_props_xs__grid4x3__xs_NEW.png` | `l2_dynamic` | `4x3` (12 Zellen) | `xs` | `normal` | R1: [1] Hundehaufen, [2] Fußball, [3] Regenpfütze, [4] Herbstblätter; R2: [1] Zeitung, [2] Einzelpaket, [3] Kräuter-Terrakottatopf, [4] Tretroller; R3: [1] Strickhandschuh, [2] graue Katze, [3] Rutsch-Warnschild, [4] Gießkanne |
| 15 | `scenes--S05_stadtstrasse_01--l2_dynamic--pigeon_bird_loops__loop4x2__s_NEW.png` | `l2_dynamic` | `4x2` (2×4 Frames) | `s` | `normal` | R1 (4F): pickende Stadttaube am Gehweg; R2 (4F): auffliegende/fliegende Taube (`COMEDY_PIGEON_SCATTER` / `COMEDY_BIRD_FLYBY`) |
| 16 | `scenes--S05_stadtstrasse_01--l2_dynamic--comedy_bin_dog_loops__loop4x2__s_NEW.png` | `l2_dynamic` | `4x2` (2×4 Frames) | `s` | `normal` | R1 (4F): klappender Metall-Mülleimer (`COMEDY_TRASH_BIN_CLANG`); R2 (4F): erschreckter kleiner Hund (`COMEDY_DOG_BARK_STARTLE`) |
| 17 | `scenes--S05_stadtstrasse_01--l4_fx_light--street_night_lamps__full__raw_NEW.png` | `l4_fx_light` | `1x1` | `raw` | `screen` | Zwei warmgoldene Laternen-Kegel, 5 leuchtende Wohnungsfenster & warmes Haustürlicht auf `#000000` |
| 18 | `scenes--S05_stadtstrasse_01--l4_fx_light--sunbeams_morning__full__raw_NEW.png` | `l4_fx_light` | `1x1` | `raw` | `screen` | Schräge warmgoldene Morgen-Sonnenstrahlen von oben links auf `#000000` |
| 19 | `scenes--S05_stadtstrasse_01--l4_fx_light--rain_overlay__full__raw_NEW.png` | `l4_fx_light` | `1x1` | `raw` | `screen` | Vollbild-Regenstreifen + feine Spritz-Ringe auf Gehweg-/Straßenhöhe auf `#000000` |
| 20 | `scenes--S05_stadtstrasse_01--l4_fx_light--car_headlights_pass__full__raw_NEW.png` | `l4_fx_light` | `1x1` | `raw` | `screen` | Horizontaler weiß-warmer Scheinwerferkegel + roter Rücklicht-Schimmer auf Fahrbahnhöhe (per X-Tween bei Nachtfahrten bewegen) |

---

## 3. Comedy-Trigger-Kopplung (passend zu `AUDIO_SPEC.md`)
- **`COMEDY_DOG_POO_STEP`:** Prop Nr. 14 `[R1, C1]` (Comic-Hundehaufen) zufällig am Gehweg spawnen; bei Kollision/Tap Sound-Trigger + kurze Spieler-Reaktion.
- **`COMEDY_BALL_WINDOW`:** Prop Nr. 14 `[R1, C2]` (Fußball) per Parabel-Tween Richtung Erdgeschossfenster fliegen lassen → bei Aufprall Fassaden-Patch Nr. 09 `[R1, C3]` (gesprungenes Fenster) einblenden + Klirr-SFX.
- **`COMEDY_TRASH_BIN_CLANG`:** Loop Nr. 16 Row 1 (4 Frames) einmalig bei Klick/Vorbeigehen abspielen (Frame 1 Ruhe → 2/3 Klappern → 4 Ruhe) + Metalldeckel-SFX.
- **`COMEDY_DOG_BARK_STARTLE`:** Loop Nr. 16 Row 2 (4 Frames) bei Annäherung triggern (sitzt → Ohren spitzen → Bell-Hopser → landen) + kurzes Kläff-SFX.
- **`COMEDY_PIGEON_SCATTER` & `COMEDY_BIRD_FLYBY`:** Loop Nr. 15 Row 1 (pickende Taube) im Idle abspielen; bei Annäherung umschalten auf Row 2 (Flügelschlag-Loop) mit diagonalem Ausflug-Tween nach oben rechts/links (`flipX`) + Flatter-SFX.