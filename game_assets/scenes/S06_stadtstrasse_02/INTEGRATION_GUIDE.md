# `S06_stadtstrasse_02` (Einkaufsstraße / Growshop-Meile) – Asset-Summary & Integrations-Guide

- **Szenen-ID:** `S06_stadtstrasse_02` (`game_assets/scenes/S06_stadtstrasse_02/`)
- **Referenz-Canvas:** `1920×1080` (`16:9`, 5-Ebenen-Sandwich)
- **Umfang:** 20 Assets (`l0_behind`: 4 · `l1_base`: 1 · `l2_dynamic`: 10 · `l3_occlusion`: 1 · `l4_fx_light`: 4)

---

## 1. Übersicht aller 20 Sheets (Layer, Modus & Zellen-/Frame-Zuordnung)

| Nr. | Dateiname (`_NEW.png`) | Layer | Modus / Größe | Zellen- / Frame-Belegung |
| :-: | :--- | :--- | :---: | :--- |
| 01 | `cleanplate__full__raw_NEW.png` | `l1_base` | `full` / `raw` | 1×1 Basis-Fassade: Café (0–31 %), Growshop mit Holzfront & Blatt-Icon (31–69 %), Nachbarladen (69–100 %), breiter Gehweg, Straße mit Zebrastreifen rechts; oberer Himmel (~22 %) flach hellblau zum Ausstanzen für `l0_behind`. |
| 02 | `sky_day__full__raw_NEW.png` | `l0_behind` | `full` / `raw` | 1×1 Taghimmel mit weißen Wolken & dezenter Stadt-Dachsilhouette. |
| 03 | `sky_evening__full__raw_NEW.png` | `l0_behind` | `full` / `raw` | 1×1 Abendhimmel (Pfirsich-Orange / Gold / Violett-Blau), exakt gleicher Horizont wie Nr. 02. |
| 04 | `sky_night__full__raw_NEW.png` | `l0_behind` | `full` / `raw` | 1×1 Nachthimmel mit Mondsichel, Sternen & warmem Horizontschimmer, exakt gleicher Horizont. |
| 05 | `sky_rain__full__raw_NEW.png` | `l0_behind` | `full` / `raw` | 1×1 Bewölkter graublauer Regenhimmel (ohne Vordergrund-Regen), exakt gleicher Horizont. |
| 06 | `vehicle_citybus__loop2x2__xl_NEW.png` | `l2_dynamic` | `loop2x2` / `xl` | `f01–f04`: 4-Frame-Fahr-Loop Elektro-Stadtbus nach rechts mit Fahrer, Fahrgästen & drehenden 4-Speichen-Felgen (0° / 22,5° / 45° / 67,5°). |
| 07 | `vehicle_bikecourier__loop2x2__m_NEW.png` | `l2_dynamic` | `loop2x2` / `m` | `f01–f04`: 4-Frame-Tret-Loop Fahrradkurier mit orangenem Lieferrucksack nach rechts. |
| 08 | `shop_awnings_doors__grid3x2__xl_NEW.png` | `l2_dynamic` | `grid3x2` / `xl` | **R1:** `[01]` Café-Markise gestreift, `[02]` Growshop-Markise dunkelgrün, `[03]` offene Growshop-Glastür. **R2:** `[04]` offene Café-Tür, `[05]` graues Nacht-Rollgitter, `[06]` Growshop-Schaufensterdisplay (Demo-Zelt + 2 Topfpflanzen). |
| 09 | `cafe_street_furniture__grid3x2__m_NEW.png` | `l2_dynamic` | `grid3x2` / `m` | **R1:** `[01]` Bistrotisch + 2 Stühle (leer), `[02]` Bistrotisch + Kaffeetassen + Sonnenschirm, `[03]` Litfaßsäule blank. **R2:** `[04]` Holz-Kundenstopper blank, `[05]` Lieferkartons mit Blatt-Icon + rote Sackkarre, `[06]` Fahrrad-Anlehnbügel mit 2 Rädern. |
| 10 | `urban_foreground__grid3x1__xl_NEW.png` | `l3_occlusion` | `grid3x1` / `xl` | **R1:** `[01]` Straßenlaterne (aus), `[02]` Ampelmast mit dunklem Kasten (aus), `[03]` Bushaltestellen-Seitenelement (Metall & Klarglas, leerer Werbekasten). |
| 11 | `pedestrian_shopper__loop3x2__m_NEW.png` | `l2_dynamic` | `loop3x2` / `m` | `f01–f06`: 6-Frame-Gehzyklus Passantin mit zwei braunen Papiertüten nach rechts (`f01–f03` rechter Schritt, `f04–f06` linker Schritt). |
| 12 | `pedestrian_business__loop3x2__m_NEW.png` | `l2_dynamic` | `loop3x2` / `m` | `f01–f06`: 6-Frame-Gehzyklus Passant in Jacke mit Umhängetasche & Smartphone nach rechts. |
| 13 | `pedestrian_slip_gag__loop2x2__l_NEW.png` | `l2_dynamic` | `loop2x2` / `l` | `f01–f04` (`COMEDY_SLIP_RECOVER`): `[f01]` normales Gehen, `[f02]` Ausrutschen & Arme rudern, `[f03]` komischer Ausfallschritt, `[f04]` sicher stehend & leicht verlegen. |
| 14 | `traffic_light_states__grid3x2__s_NEW.png` | `l2_dynamic` | `grid3x2` / `s` | **R1:** `[01]` Fußgängerampel ROT, `[02]` Fußgängerampel GRÜN, `[03]` Straßenampel ROT. **R2:** `[04]` Straßenampel GRÜN, `[05]` Laden-Fensterschild „Offen“ (grünes Blatt + Haken), `[06]` Laden-Fensterschild „Geschlossen“ (blauer Mond). |
| 15 | `urban_posters_chalk__grid3x2__s_NEW.png` | `l2_dynamic` | `grid3x2` / `s` | **R1 (Poster):** `[01]` Musik/Schallplatte, `[02]` Botanik/Sonne, `[03]` Geometrie-Ausstellung. **R2 (Kreide-Patches):** `[04]` Kaffee + Croissant, `[05]` `%` + lächelnde Düngerflasche, `[06]` Regenwurm mit Doktorhut + Glühbirne. |
| 16 | `urban_small_props_xs__grid4x3__xs_NEW.png` | `l2_dynamic` | `grid4x3` / `xs` | **R1 (`COMEDY_BAG_SPILL`):** `[01]` umgekippte Papiertüte, `[02]` 2 Äpfel + Orange, `[03]` umgefallener Kaffeebecher + Fleck, `[04]` Brötchen & Mini-Baguette. **R2:** `[05]` Kräuter-Pflanzkübel, `[06]` Zeitungskasten, `[07]` Regenpfütze, `[08]` 2 Versandpakete. **R3:** `[09]` Straßen-Poller, `[10]` gefalteter Regenschirm, `[11]` orange-getigerte Katze vorm Schaufenster, `[12]` Kaffeetasse + Croissant auf Untertasse. |
| 17 | `shopwindows_lamps_night__full__raw_NEW.png` | `l4_fx_light` | `full` / `raw` | 1×1 Nacht-Lichtmap auf `#000000` (`BlendMode.screen`): Schaufenster-Lichtfelder + Gehweg-Glows, 2 Laternen-Kegel, beleuchtete OG-Fenster. |
| 18 | `sunbeams_afternoon__full__raw_NEW.png` | `l4_fx_light` | `full` / `raw` | 1×1 Nachmittags-Sonnenstrahlen von rechts oben auf `#000000` (`BlendMode.screen`). |
| 19 | `rain_street_fx__full__raw_NEW.png` | `l4_fx_light` | `full` / `raw` | 1×1 Regen-Overlay mit schrägen Streifen & Boden-Splashes auf `#000000` (`BlendMode.screen`). |
| 20 | `snow_winter_fx__full__raw_NEW.png` | `l4_fx_light` | `full` / `raw` | 1×1 Winter-Schneefall-Overlay auf `#000000` (`BlendMode.screen`). |

---

## 2. Comedy-Trigger-Kopplung

- **`COMEDY_SLIP_RECOVER` (Nr. 13 + Nr. 16 `[07]`):**
  - Bei Regenwetter oder kurz danach wird die Regenpfütze (`urban_small_props_xs_07`) auf dem Gehweg platziert.
  - Betritt der Gag-Passant den Trigger-X-Bereich, wechselt er in die 4-Frame-Sequenz `pedestrian_slip_gag` (`f01 → f02 → f03 → f04`, ca. `5–6 FPS`, leichte Haltepause auf `f04` für `0,6 s`) und läuft danach wieder normal weiter.
- **`COMEDY_BAG_SPILL` (Nr. 11 + Nr. 16 `[01–04]`):**
  - Optional koppelbar an einen Stolper- oder Rempel-Moment einer Passantin (`pedestrian_shopper`): Beim Trigger spawnen die vier Boden-Props aus Reihe 1 von Nr. 16 (`[01]` umgekippte Tüte, `[02]` rollendes Obst, `[03]` verschütteter Kaffeebecher, `[04]` Brötchen/Baguette) mit kurzer Einblend-Animation und bleiben bis zum Szenenwechsel bzw. Aufräumen liegen.

---

## 3. Integrationshinweise (Flutter / Flame)

### A. Ebenen- & Himmels-Setup
- **Himmel-Ausstanzung (`l1_base` über `l0_behind`):** Das flache Hellblau im oberen Bereich von Bild 01 per Alpha-Maske entfernen (oder in der Pipeline als `fulltrans` exportieren), sodass die 4 Himmels-Varianten (`sky_day`, `sky_evening`, `sky_night`, `sky_rain`) nahtlos dahinter durchscheinen.
- **Layer-4-Effekte (`17–20`):** Alle 4 Vollbild-Overlays liegen auf reinem Schwarz (`#000000`) und werden zwingend mit `BlendMode.screen` (alternativ `BlendMode.plus` bei reduzierter Opacity) über allen anderen Layern gerendert.

### B. Ampel-, Verkehrs- & Öffnungszeiten-Logik
- **Ampelmast (`10 [02]`) + Licht-States (`14 [01–04]`):** Der ausgeschaltete Ampelmast liegt auf `l3_occlusion`; die aktiven Lichtkästen aus Nr. 14 werden exakt deckungsgleich darüber eingeblendet und schalten den Durchgangsverkehr (z. B. `vehicle_citybus` am Zebrastreifen rechts) zwischen Stopp und Fahrt.
- **Laden-Zustände (Tag vs. Nacht):**
  - *Geöffnet:* Ausgefahrene Markisen (`08 [01–02]`), offene Türen bei Interaktion (`08 [03–04]`), Schaufenster-Display (`08 [06]`), Schild „Offen“ (`14 [05]`), Café-Tische & Kundenstopper (`09 [01–02, 04]`) mit passenden Kreide-Motiven (`15 [04–06]`).
  - *Geschlossen / Nacht:* Markisen eingezogen, Rollgitter (`08 [05]`), Schild „Geschlossen“ (`14 [06]`), `sky_night` (`04`) + `shopwindows_lamps_night` (`17`).

### C. Wiederverwendung des Fahrzeug- & Passanten-Pools (`S01_growshop` & `S05_stadtstrasse_01`)
Für maximale Abwechslung ohne zusätzliche Assets können vorhandene Loops direkt im gemeinsamen Spawner von `S06_stadtstrasse_02` gemischt werden (alle im identischen Seitenprofil nach rechts; für Gegenrichtung einfach horizontal spiegeln `scale.x = -1`):
- **Aus `S01_growshop/l0_behind/`:** `pedestrian_dogwalker`, `pedestrian_skater`, `pedestrian_wagon3pots` (`m`, `loop3x2`) sowie vorhandene Straßenfahrzeuge (`vehicle_car_mint`, `vehicle_van_white`, `vehicle_cargobike`, `vehicle_scooter`).
- **Aus `S05_stadtstrasse_01/l2_dynamic/`:** `pedestrian_jogger`, `pedestrian_stroller` (`m`, `loop3x2`), `pigeon_bird_loops` sowie der PKW-/Fahrzeug-Pool der Wohnstraße.
- **Tiefen-Sortierung:** Passanten und Gehweg-Props auf der Gehweg-Y-Linie (`l2_dynamic`) laufen **vor** der Ladenzeile (`l1_base`), **hinter** den Fahrzeugen auf der Straße (`l2_dynamic`, höhere Y-Prio) und **hinter** den Vordergrund-Blenden aus Nr. 10 (`l3_occlusion`).