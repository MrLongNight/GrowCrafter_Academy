# GrowCrafter Academy – `S10_entsorgung` Vollständiges Asset-Summary (18 Sheets)

## 1. Szenen-Überblick & Architektur
- **Szene:** Entsorgung / Grünschnitt- & Wertstoff-Hof (`S10_entsorgung`, ehem. `entsorgung`)
- **Zweck:** KCanG-konforme Überschuss- und Pflanzenabfall-Entsorgung (saubere, aufgeräumte europäische Innenhof- & Grünschnitt-Sammelstelle ohne Cannabis-Blüten/Pflanzenkörper, ohne Personen, ohne Schmutz-/Ungeziefer-Optik)
- **Format & Perspektive:** 16:9 (`1920×1080`), 1-Punkt-Frontalperspektive (Rückwand 100 % parallel zur Kamera, ≥ 10 % Safe Area links/rechts)
- **Gesamtumfang:** **18 Sheets** (`l0_behind`: 1 · `l1_base`: 1 · `l2_dynamic`: 14 · `l3_occlusion`: 1 · `l4_fx_light`: 1)

---

## 2. Basis-Set (Sheets 01 bis 10)

| Nr. | Transfer-Dateiname (`drive_filename`) | Layer | Raster / Frames | Größe | Blend | Zellen- / Frame-Zuordnung |
|---:|---|---|---|---|---|---|
| 01 | `scenes--S10_entsorgung--l1_base--cleanplate__full__raw_NEW.png` | `l1_base` | 1×1 | `raw` | `normal` | Sauberer europäischer Innenhof / Grünschnitt-Sammelstelle in 1-Punkt-Frontalansicht. Oberer Bereich (~24-28 %) flaches Hellblau zum Ausstanzen für Layer 0. Rückwand aus Klinker/Beton mit Heckenkrone, leerer Holz-Tonnenunterstand inkl. unbeleuchteter Wandleuchte links, geschlossenes graues Metall-Hoftor rechts, breite freie Verbundsteinpflaster-Fläche mit kleinem Boden-Regengitter. |
| 02 | `scenes--S10_entsorgung--l0_behind--courtyard_sky_day__full__raw_NEW.png` | `l0_behind` | 1×1 | `raw` | `normal` | Klarer Taghimmel über dem Innenhof mit lockeren weißen Wolken und dezenter pastelliger Nachbarhaus-Dachlinie am unteren Rand. Abend-, Nacht- und Regen-Himmel werden direkt aus S05_stadtstrasse_01 wiederverwendet. |
| 03 | `scenes--S10_entsorgung--l2_dynamic--greenwaste_container_xl__grid2x1__xl_NEW.png` | `l2_dynamic` | 2×1 (2 states) | `xl` | `normal` | Dunkelgrüner kommunaler Grünschnitt-Abrollcontainer mit weißem Blatt-Piktogramm (textfrei), identische Größe & Standlinie: [1] leer/sauber mit geschlossener Klappe, [2] sichtbar gefüllt mit neutralem Garten-Grünschnitt, Zweigen und gehäckseltem Laub. |
| 04 | `scenes--S10_entsorgung--l2_dynamic--biobin_open_loop__loop2x2__m_NEW.png` | `l2_dynamic` | 2×2 (1 sequence × 4 frames) | `m` | `normal` | Direkter Gameplay-Trigger bei KCanG-Überschuss-Vernichtung (Biotonne): braune 120-L-Haus-Biotonne mit Blatt-Symbol auf identischer Standlinie. R1[1] geschlossen, R1[2] Deckel ~35° angehoben, R2[1] Deckel ~90° weit geöffnet (leer), R2[2] Deckel ganz nach hinten umgeklappt mit neutralem frischem Laub/Grünschnitt im Inneren. |
| 05 | `scenes--S10_entsorgung--l2_dynamic--shredder_loop__loop2x2__m_NEW.png` | `l2_dynamic` | 2×2 (1 sequence × 4 frames) | `m` | `normal` | Direkter Gameplay-Trigger bei KCanG-Überschuss-Zerkleinerung: kompakter grün-grauer Elektro-Gartenhäcksler mit transparentem Auffangkorb auf identischer Standlinie. R1[1] Ruhezustand leer, R1[2] Laub-/Zweigbündel rutscht in Trichter + leichte Vibration, R2[1] aktives Zerkleinern mit rieselnden Häcksel-Spänen im Korb, R2[2] Auffangkorb gefüllt mit neutralem Mulch-Häcksel, Gerät wieder ruhig. |
| 06 | `scenes--S10_entsorgung--l2_dynamic--other_bins_bags_m__grid3x2__m_NEW.png` | `l2_dynamic` | 3×2 (6 cells) | `m` | `normal` | R1 (3 geschlossene Standard-Tonnen): [1] blaue Papier-Tonne, [2] anthrazitfarbene Restmüll-Tonne, [3] gelbe Wertstoff-Tonne. R2 (Grünschnitt & Kompost): [1] offener grüner Pop-up-Gartensack gefüllt mit neutralem Laub/Schnittgut, [2] zugebundener dunkelgrüner Gartensack, [3] kompakter schwarzer Thermo-Komposter (geschlossen). |
| 07 | `scenes--S10_entsorgung--l2_dynamic--courtyard_props_xs__grid4x3__xs_NEW.png` | `l2_dynamic` | 4×3 (12 cells) | `xs` | `normal` | 12 kleine Hof-Details (~10-35 cm): R1 [1] Straßenbesen, [2] Metall-Kehrschaufel + Handfeger, [3] Arbeitshandschuhe, [4] gefalteter leerer grüner Gartensack; R2 [1] 3 zusammengelegte braune Kartons, [2] kleiner Eimer mit Kaffeesatz/Substratresten, [3] grünes Blatt-Recycling-Hinweisschild (nur Piktogramm), [4] kleine Gießkanne; R3 [1] kleiner Haufen Mulch-Häckselgut, [2] Bündel Holzästchen, [3] flache Regenpfütze (bei Regenwetter), [4] sitzender Spatz. |
| 08 | `scenes--S10_entsorgung--l2_dynamic--shred_particles_bird__loop4x2__s_NEW.png` | `l2_dynamic` | 4×2 (2 loops × 4 frames) | `s` | `normal` | 2 unabhängige 4-Frame-Loops: Row 1 (shred_particles_fall) herabrieselnde grüne Blatt-/Häckselschnipsel als Einwurf-Overlay über Biotonne (Bild 04) oder Container (Bild 03); Row 2 (courtyard_magpie_hop) schwarz-weiße Elster hüpft neugierig 2 Schritte nach rechts und schaut hoch. |
| 09 | `scenes--S10_entsorgung--l3_occlusion--courtyard_foreground__grid2x1__xl_NEW.png` | `l3_occlusion` | 2×1 (2 cells) | `xl` | `normal` | Vordergrund-Tiefenrahmen für Layer 3 (per flipX links/rechts einsetzbar): [1] grauer Metall-Hofpfosten mit Stück grünem Gitterzaun, [2] Vorderkante/Eckpfosten eines offenen grauen Hof-Unterstands. |
| 10 | `scenes--S10_entsorgung--l4_fx_light--courtyard_light_rain__full__raw_NEW.png` | `l4_fx_light` | 1×1 | `raw` | `screen` | Reines #000000 ohne Chroma-Keying, räumlich exakt auf Bild 01 ausgerichtet: weicher warmweißer Wandleuchten-Lichtkegel links über dem Holz-Tonnenunterstand + dezenter kühler Mondlicht-Schimmer rechts über dem Hof für abendliche/nächtliche Entsorgungsgänge. |

---

## 3. Erweiterungs-Set: Dynamic Assets & Animierte Sequenzen (Sheets 11 bis 18)

| Nr. | Transfer-Dateiname (`drive_filename`) | Layer | Raster / Frames | Größe | Blend | Zellen- / Frame-Zuordnung |
|---:|---|---|---|---|---|---|
| 11 | `scenes--S10_entsorgung--l2_dynamic--metal_gate_open__loop2x2__xl_NEW.png` | `l2_dynamic` | 2×2 (1 sequence × 4 frames) | `xl` | `normal` | 4-stufige Öffnungssequenz des grauen Metall-Hoftors aus Bild 01 (Scharniere rechts): R1[1] geschlossen, R1[2] ~25° leicht geöffnet, R2[1] ~55° halb offen, R2[2] ~90° weit geöffnet. |
| 12 | `scenes--S10_entsorgung--l2_dynamic--wheelbarrow_compost_m__grid3x2__m_NEW.png` | `l2_dynamic` | 3×2 (6 cells) | `m` | `normal` | R1 (Schubkarre in 3 Füllzuständen): [1] leer, [2] gefüllt mit neutralem Grünschnitt/Laub, [3] gefüllt mit dunkler Komposterde. R2 (Komposter-Zustände): [1] schwarzer Thermo-Komposter mit geöffnetem Deckel & Kompost, [2] leerer Holz-Lattenkomposter, [3] gefüllter Holz-Lattenkomposter. |
| 13 | `scenes--S10_entsorgung--l2_dynamic--recycling_bins_open__loop4x2__m_NEW.png` | `l2_dynamic` | 4×2 (2 sequences × 4 frames) | `m` | `normal` | 2 interaktive 4-Frame-Öffnungssequenzen (zu -> 35° -> 90° offen -> umgeklappt gefüllt): Row 1 blaue Papier-Tonne (mit gefalteten Kartons in Frame 4); Row 2 gelbe Wertstoff-Tonne (mit leeren Plastikflaschen & Töpfen in Frame 4). |
| 14 | `scenes--S10_entsorgung--l2_dynamic--compost_steam_mulch__loop4x2__m_NEW.png` | `l2_dynamic` | 4×2 (2 loops × 4 frames) | `m` | `normal` | 2 nahtlose 4-Frame-Loops: Row 1 schwarzer Thermo-Komposter mit sanft aufsteigendem weißem Bio-Kompostdampf (Morgen-/Herbst-Atmosphäre); Row 2 offener grüner Pop-up-Gartensack, in den neutrale grüne Blätter fallen und raschelnd nachsacken. |
| 15 | `scenes--S10_entsorgung--l2_dynamic--hedge_ivy_wind__loop4x2__l_NEW.png` | `l2_dynamic` | 4×2 (2 loops × 4 frames) | `l` | `normal` | 2 nahtlose 4-Frame-Wind-Loops passend zur Klinkermauer in Bild 01: Row 1 herabhängende Efeuranken schwingen sanft im Wind; Row 2 grüne Heckenkrone raschelt mit 1-2 kleinen aufflatternden Blättern. |
| 16 | `scenes--S10_entsorgung--l2_dynamic--courtyard_wildlife_loops__loop6x4__xs_NEW.png` | `l2_dynamic` | 6×4 (4 loops × 6 frames) | `xs` | `normal` | Ersetzt alte überdimensionierte 4x2-Sheets 16 & 17 durch 1 kompaktes 6x4-Sheet im echten Kleintier-Maßstab (~20-30 cm, Ziel-Skalierung ~0.85-1.0 ohne Outline-Verlust): R1 Katze sitzend Idle (6f), R2 Katze Laufzyklus rechts (6f), R3 Igel Laufzyklus rechts (6f, Abend/Nacht), R4 Eichhörnchen knabbert Haselnuss (6f, Tag). |
| 17 | `scenes--S10_entsorgung--l2_dynamic--courtyard_micro_fx_loops__loop6x4__xs_NEW.png` | `l2_dynamic` | 6×4 (3 loops × 6 frames + 6 single particles) | `xs` | `normal` | Ersetzt alte überdimensionierte 4x2-Sheets 18 & 19 durch 1 kompaktes 6x4-Mini-Sheet (~5-25 cm, Ziel-Skalierung ~0.8-1.0): R1 Wandlaterne Einschaltsequenz (6f, ohne Halo ins Magenta), R2 Schmetterlinge Flatter-Loop (6f), R3 Regenpfütze Tropfen-Wellen (6f), R4 6 einzelne rotierbare Wind-Partikel (grünes Blatt, Ahornblatt, Birkenblatt, Zweigstück, Pusteblume, Blattknospe) für Code-Partikel-Tweening. |
| 18 | `scenes--S10_entsorgung--l2_dynamic--yard_tools_sorting_s__grid5x2__s_NEW.png` | `l2_dynamic` | 5×2 (10 cells) | `s` | `normal` | Ersetzt altes 4x2-Sheet 20 durch flächenoptimiertes 5x2-Sheet (10 s-Props ~35-70 cm): R1 [1] Laubrechen, [2] Kompostschaufel, [3] Kiste mit Terrakotta-Töpfen, [4] Gartenschlauch auf Wandrolle, [5] Metall-Kompostsieb; R2 [1] Holz-Tritthocker, [2] Warnpylon, [3] Papier-Gartensack-Stapel, [4] Holz-Vogelhäuschen, [5] verzinkter Garten-Eimer. |

---

## 4. Integrations- & Gameplay-Hinweise
- **Layer-0-Wiederverwendung (`S05_stadtstrasse_01`):** Bild 02 deckt den Taghimmel ab; Abend-, Nacht- und Regen-Himmel (`sky_evening`, `sky_night`, `sky_rain`) sowie optional `rain_overlay` werden direkt aus `S05_stadtstrasse_01` wiederverwendet.
- **Tageszeit- & Wetter-Kopplung:**
  - **Sonniger Tag:** Schmetterlinge (Bild 17 R2), Eichhörnchen (Bild 16 R4), Katze auf der Mauer (Bild 16 R1/R2), Elster (Bild 08 R2), wehende Efeuranken/Hecke (Bild 15).
  - **Kühler Morgen / Herbst:** Dampfender Thermo-Komposter (Bild 14 R1) + rotierbare Wind-Partikel (Bild 17 R4).
  - **Regenwetter:** Animierte Regenpfütze mit Tropfen-Ringen (Bild 17 R3) + optionales Regen-Overlay aus `S05_stadtstrasse_01`.
  - **Abend / Nacht:** Wandlaternen-Einschaltsequenz (Bild 17 R1) synchron mit dem `BlendMode.screen`-Lichtkegel (Bild 10) + watschelnder Igel (Bild 16 R3).
- **Interaktive KCanG- & Sortier-Trigger:**
  - **Biotonne (Bild 04) + Häckselschnipsel (Bild 08 R1)** & **Gartenhäcksler (Bild 05) + Grünschnitt-Container (Bild 03)** für KCanG-Überschuss-Vernichtung.
  - **Blaue & Gelbe Tonne (Bild 13)** + **Schubkarre/Komposter-Zustände (Bild 12)** + **Hoftor (Bild 11)** für Recycling- und Hof-Feedback.
  - **Gartenwerkzeuge und Hof-Requisiten (Bild 18)** für wechselnde Sortier- und Dekorationszustände.
