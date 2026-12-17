# GrowCrafter Academy – Seedshop & Keller-Mutterraum (`S02_seedshop`)

- **Datenquelle:** `game_assets/runtime/data/seedshop_catalog.json` (Schema `1.1.0`)
- **Rechtsstand (KCanG):** `2026-12-09` (KCanG § 9 Abs. 1; BayObLG 206 StRR 315/25 (02.02.2026))
- **Umfang:** **34 Angebote** (**19 Saatgut-Sorten** von 5 fiktiven Breedern + **15 hauseigene In-House-Stecklinge**)
- **KCanG-Regel im Spiel:**
  - **Ungekeimte Samen (`unit_type: seeds`):** Zählen beim Kauf **nicht** ins 3-Pflanzen-Limit (`kcang_counts_as_plant_on_purchase: false`), sondern erst ab Einpflanzen/Keimung.
  - **Bewurzelte In-House-Stecklinge (`unit_type: clone`):** Zählen **sofort ab Kauf** als lebende Pflanze ins gesetzliche 3-Pflanzen-Limit (`kcang_counts_as_plant_on_purchase: true`).

## Die 5 Seed-Breeder & In-House-Stecklingszucht

| Breeder-ID | Anbieter | Typ | Herkunft | Profil & Spezialität |
| :--- | :--- | :--- | :--- | :--- |
| `renis_seeds` | **Reni's Seeds** | Seed-Breeder | Mitteleuropa | Robuste, fehlerverzeihende Klassiker und günstige Einsteiger-Genetik |
| `loyal_green_seeds` | **Loyal Green Seeds** | Seed-Breeder | Deutschland / Alpenraum | Hohe genetische Stabilität, F1-Hybriden, Chemotyp-Vielfalt (I-IV) und IBLs |
| `dutch_fashion` | **Dutch Fashion** | Seed-Breeder | Benelux | Ertragsstarke Indoor-Linien und frühblühende Nordeuropa-Outdoor-Sorten |
| `marleys_farm` | **Marley’s Farm** | Seed-Breeder | International / Botanik-Kollektiv | Ausgeprägte Terpen-Profile, wuchsfreudige Living-Soil- & Harz-Linien |
| `fast_hugs` | **Fast Hugs** | Seed-Breeder | Nordeuropa | Schnelle Autoflowering-Genetik (Autoflower1), kompakte Balkonsorten & Triploide (3n) |
| `inhouse_seedshop` | **GrowCrafter Keller-Genetik (In-House)** | In-House-Mutterraum (`S02_seedshop`) | S02_seedshop (Keller-Mutterraum) | Frisch bewurzelte, vegetativ gehaltene (18/6) In-House-Stecklinge direkt aus dem eigenen Mutterpflanzen-Raum |

## Tier 1 – Einsteiger

### Saatgut (6 Angebote)

| ID | Sorte & Breeder | Typ / Pack | Preis | Höhe In / Out | Ertrag In (g/m² · g/Pfl.) / Out | Blüte / Gesamt | Stretch / Krit. Tag | Schimmel / Kälte / EC max | Chemotyp & Terpene | Unlock |
| :--- | :--- | :--- | :---: | :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| `seed_t1_01` | **Reni's Balkon-Zwerg Auto** (*Reni's Seeds*) | autoflowering (feminized) · 3er | 16 € | 55–80 cm / 65–95 cm | 320–400 g/m² · 35–55 g / 40–70 g | Auto / 68–75 T | 1.3× / — | 4/5 · 4/5 · EC 1.8 | Chemotyp I (THC-dominant) · β-Myrcen, α-Pinen | `T1_E04`, `T8_E01`, `T8_E03` |
| `seed_t1_02` | **QuickCuddle Auto** (*Fast Hugs*) | autoflowering (feminized) · 3er | 21 € | 65–95 cm / 75–110 cm | 380–460 g/m² · 45–70 g / 55–90 g | Auto / 63–70 T | 1.4× / — | 4/5 · 4/5 · EC 2.0 | Chemotyp I (THC-dominant) · Limonen, β-Caryophyllen | `T1_E04`, `T8_E01`, `T8_E03` |
| `seed_t1_03` | **Wiesenklassiker Reg** (*Reni's Seeds*) | photoperiodic (regular) · 5er | 15 € | 90–130 cm / 150–210 cm | 380–470 g/m² · 50–80 g / 120–220 g | 56–65 T / 105–120 T | 1.8× / 14.75 h | 4/5 · 4/5 · EC 2.0 | Chemotyp I (THC-dominant) · β-Myrcen, Humulen | `T8_E02` |
| `seed_t1_04` | **Canal Classic Fem** (*Dutch Fashion*) | photoperiodic (feminized) · 3er | 24 € | 85–120 cm / 140–190 cm | 430–520 g/m² · 55–85 g / 140–240 g | 56–63 T / 100–115 T | 1.6× / 14.75 h | 4/5 · 3/5 · EC 2.1 | Chemotyp I (THC-dominant) · β-Caryophyllen, α-Pinen | `T1_E04`, `T8_E02`, `T8_E03` |
| `seed_t1_05` | **VerlassGrün Balance Fem** (*Loyal Green Seeds*) | photoperiodic (feminized) · 3er | 27 € | 80–110 cm / 130–175 cm | 400–490 g/m² · 50–75 g / 120–200 g | 55–62 T / 98–112 T | 1.5× / 15.0 h | 5/5 · 4/5 · EC 2.0 | Chemotyp II (THC/CBD ausgeglichen) · α-Pinen, Linalool | `T8_E03`, `T8_E04` |
| `seed_t1_06` | **Sonnenhang Start Fem** (*Marley’s Farm*) | photoperiodic (feminized) · 3er | 29 € | 95–130 cm / 150–210 cm | 420–510 g/m² · 55–85 g / 150–250 g | 58–66 T / 105–118 T | 1.7× / 14.5 h | 4/5 · 3/5 · EC 2.0 | Chemotyp I (THC-dominant) · β-Myrcen, Limonen, Ocimen | `T8_E03`, `T8_E04` |

### In-House-Stecklinge aus dem Keller-Mutterraum (3 Angebote)

| ID | In-House-Steckling | Typ / Gen. | Preis | Höhe In / Out | Ertrag In (g/m² · g/Pfl.) / Out | Blüte / Gesamt ab Kauf | Stretch / Krit. Tag | Schimmel / EC max / HLVd | Chemotyp & Terpene | Unlock |
| :--- | :--- | :--- | :---: | :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| `clone_t1_01` | **Keller-Start „Grünling“ (In-House)** | In-House-Basis-Klon (G2) · 1× | 11 € | 75–100 cm / 120–165 cm | 400–480 g/m² · 50–75 g / 120–200 g | 56–62 T / 74–84 T | 1.45× / 14.75 h | 4/5 · EC 1.9 · Basis-Check | Chemotyp I (THC-dominant) · β-Myrcen, α-Pinen | `T8_E01`, `T8_E03` |
| `clone_t1_02` | **Keller-Start „Balkonzwerg“ (In-House)** | In-House-Basis-Klon (G2) · 1× | 13 € | 65–90 cm / 105–145 cm | 410–490 g/m² · 50–75 g / 130–210 g | 50–56 T / 68–78 T | 1.35× / 15.0 h | 5/5 · EC 1.9 · Basis-Check | Chemotyp I (THC-dominant) · α-Pinen, Limonen | `T8_E01`, `T8_E03` |
| `clone_t1_03` | **Keller-Start „SanftGrün II“ (In-House)** | In-House-Basis-Klon (G2) · 1× | 14 € | 75–100 cm / 120–160 cm | 390–470 g/m² · 45–70 g / 115–195 g | 55–61 T / 73–83 T | 1.4× / 15.0 h | 5/5 · EC 2.0 · Basis-Check | Chemotyp II (THC/CBD ausgeglichen) · Linalool, α-Pinen | `T8_E01`, `T8_E03` |

## Tier 2 – Standard

### Saatgut (7 Angebote)

| ID | Sorte & Breeder | Typ / Pack | Preis | Höhe In / Out | Ertrag In (g/m² · g/Pfl.) / Out | Blüte / Gesamt | Stretch / Krit. Tag | Schimmel / Kälte / EC max | Chemotyp & Terpene | Unlock |
| :--- | :--- | :--- | :---: | :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| `seed_t2_01` | **ChemoClear III (CBD-Linie)** (*Loyal Green Seeds*) | photoperiodic (feminized) · 3er | 34 € | 80–110 cm / 130–180 cm | 420–500 g/m² · 55–80 g / 130–210 g | 54–60 T / 96–108 T | 1.4× / 15.0 h | 5/5 · 4/5 · EC 2.1 | Chemotyp III (CBD-dominant) · α-Pinen, β-Myrcen | `T8_S01` |
| `seed_t2_02` | **AmberPure IV (CBG-Linie)** (*Loyal Green Seeds*) | photoperiodic (feminized) · 3er | 39 € | 85–115 cm / 135–185 cm | 400–480 g/m² · 50–75 g / 125–195 g | 56–62 T / 98–110 T | 1.5× / 14.75 h | 4/5 · 4/5 · EC 2.0 | Chemotyp IV (CBG-dominant) · Bisabolol, β-Caryophyllen | `T8_S01` |
| `seed_t2_03` | **TurboBalkon F1 Auto** (*Fast Hugs*) | autoflowering (feminized) · 3er | 44 € | 65–85 cm / 75–100 cm | 480–560 g/m² · 60–90 g / 75–115 g | Auto / 60–66 T | 1.3× / — | 5/5 · 4/5 · EC 2.2 | Chemotyp I (THC-dominant) · Limonen, Terpinolen | `T8_S02`, `T8_S04` |
| `seed_t2_04` | **Nordwind Frühblüher Fem** (*Dutch Fashion*) | fast_photoperiodic (feminized) · 3er | 39 € | 95–125 cm / 140–195 cm | 480–580 g/m² · 65–95 g / 170–280 g | 46–53 T / 90–102 T | 1.5× / 15.25 h | 5/5 · 5/5 · EC 2.2 | Chemotyp I (THC-dominant) · α-Pinen, β-Myrcen, Humulen | `T8_S02`, `T8_S06` |
| `seed_t2_05` | **VelvetYield F1 Fem** (*Dutch Fashion*) | photoperiodic (feminized) · 3er | 49 € | 90–115 cm / 150–200 cm | 540–640 g/m² · 75–110 g / 180–300 g | 56–63 T / 100–112 T | 1.5× / 14.5 h | 4/5 · 3/5 · EC 2.3 | Chemotyp I (THC-dominant) · β-Caryophyllen, Limonen | `T8_S04`, `T8_S06` |
| `seed_t2_06` | **TerpenGarten Fem** (*Marley’s Farm*) | photoperiodic (feminized) · 3er | 46 € | 100–135 cm / 160–220 cm | 490–580 g/m² · 65–100 g / 175–290 g | 60–67 T / 105–118 T | 1.8× / 14.5 h | 4/5 · 3/5 · EC 2.2 | Chemotyp I (THC-dominant) · Limonen, Linalool, β-Caryophyllen | `T8_S05`, `T8_S06` |
| `seed_t2_07` | **Reni's Kompakt-Zelt Fem** (*Reni's Seeds*) | photoperiodic (feminized) · 3er | 35 € | 70–95 cm / 115–155 cm | 460–540 g/m² · 60–90 g / 140–220 g | 52–58 T / 94–106 T | 1.35× / 14.75 h | 4/5 · 4/5 · EC 2.1 | Chemotyp I (THC-dominant) · β-Myrcen, β-Caryophyllen | `T8_S05`, `T8_S06` |

### In-House-Stecklinge aus dem Keller-Mutterraum (6 Angebote)

| ID | In-House-Steckling | Typ / Gen. | Preis | Höhe In / Out | Ertrag In (g/m² · g/Pfl.) / Out | Blüte / Gesamt ab Kauf | Stretch / Krit. Tag | Schimmel / EC max / HLVd | Chemotyp & Terpene | Unlock |
| :--- | :--- | :--- | :---: | :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| `clone_t2_01` | **Keller-Cut „Bernstein“ (In-House)** | In-House-Klon (G1) · 1× | 16 € | 85–110 cm / 135–180 cm | 500–590 g/m² · 65–95 g / 160–260 g | 54–60 T / 72–82 T | 1.5× / 14.75 h | 4/5 · EC 2.2 · Basis-Check | Chemotyp I (THC-dominant) · β-Myrcen, α-Pinen | `T8_S03` |
| `clone_t2_02` | **Keller-Cut „Nordstern“ (In-House)** | In-House-Klon (G1) · 1× | 18 € | 80–105 cm / 130–175 cm | 510–600 g/m² · 70–100 g / 170–270 g | 48–54 T / 66–76 T | 1.4× / 15.25 h | 5/5 · EC 2.2 · Basis-Check | Chemotyp I (THC-dominant) · α-Pinen, Limonen | `T8_S03`, `T8_S06` |
| `clone_t2_03` | **Keller-Cut „SCROG-Flach“ (In-House)** | In-House-Klon (G1) · 1× | 19 € | 65–90 cm / 110–145 cm | 520–610 g/m² · 70–100 g / 145–230 g | 52–58 T / 70–80 T | 1.3× / 14.75 h | 4/5 · EC 2.2 · Basis-Check | Chemotyp I (THC-dominant) · β-Caryophyllen, Humulen | `T8_S03`, `T8_S06` |
| `clone_t2_04` | **Keller-Cut „Balance II“ (In-House)** | In-House-Klon (G1) · 1× | 20 € | 75–100 cm / 120–165 cm | 470–560 g/m² · 60–90 g / 150–240 g | 55–60 T / 74–84 T | 1.4× / 15.0 h | 5/5 · EC 2.1 · Basis-Check | Chemotyp II (THC/CBD ausgeglichen) · Linalool, β-Caryophyllen | `T8_S03`, `T8_S01` |
| `clone_t2_05` | **Keller-Cut „Klara CBD III“ (In-House)** | In-House-Klon (G1) · 1× | 20 € | 80–105 cm / 130–175 cm | 460–540 g/m² · 60–85 g / 145–225 g | 52–58 T / 70–80 T | 1.4× / 15.0 h | 5/5 · EC 2.1 · Basis-Check | Chemotyp III (CBD-dominant) · α-Pinen, β-Myrcen | `T8_S03`, `T8_S01` |
| `clone_t2_06` | **Keller-Cut „Zitrus-Kraft“ (In-House)** | In-House-Klon (G1) · 1× | 23 € | 90–115 cm / 145–195 cm | 550–640 g/m² · 75–110 g / 185–295 g | 56–62 T / 75–85 T | 1.55× / 14.5 h | 4/5 · EC 2.3 · Basis-Check | Chemotyp I (THC-dominant) · Limonen, Ocimen, β-Caryophyllen | `T8_S03`, `T8_S05` |

## Tier 3 – Premium / Elite

### Saatgut (6 Angebote)

| ID | Sorte & Breeder | Typ / Pack | Preis | Höhe In / Out | Ertrag In (g/m² · g/Pfl.) / Out | Blüte / Gesamt | Stretch / Krit. Tag | Schimmel / Kälte / EC max | Chemotyp & Terpene | Unlock |
| :--- | :--- | :--- | :---: | :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| `seed_t3_01` | **Stabilo IBL-9 Fem** (*Loyal Green Seeds*) | photoperiodic (feminized) · 3er | 64 € | 85–105 cm / 140–175 cm | 560–660 g/m² · 80–115 g / 190–310 g | 56–62 T / 98–108 T | 1.45× / 14.75 h | 5/5 · 4/5 · EC 2.4 | Chemotyp I (THC-dominant) · β-Caryophyllen, Limonen, Humulen | `T8_X01`, `T8_X03` |
| `seed_t3_02` | **CrownLine BX4 Fem** (*Dutch Fashion*) | photoperiodic (feminized) · 3er | 74 € | 95–120 cm / 155–200 cm | 620–740 g/m² · 90–130 g / 220–360 g | 58–65 T / 102–114 T | 1.6× / 14.5 h | 4/5 · 3/5 · EC 2.5 | Chemotyp I (THC-dominant) · Limonen, β-Myrcen, β-Caryophyllen | `T8_X01`, `T8_X05` |
| `seed_t3_03` | **TriploMax 3n Auto** (*Fast Hugs*) | autoflowering (feminized) · 3er | 89 € | 75–100 cm / 90–125 cm | 560–670 g/m² · 80–115 g / 110–165 g | Auto / 64–72 T | 1.4× / — | 5/5 · 4/5 · EC 2.4 | Chemotyp I (THC-dominant) · Terpinolen, Limonen, Ocimen | `T8_X02` |
| `seed_t3_04` | **AlpenTriplo 3n Photop.** (*Loyal Green Seeds*) | fast_photoperiodic (feminized) · 3er | 94 € | 95–120 cm / 155–210 cm | 600–720 g/m² · 85–125 g / 230–380 g | 50–57 T / 94–105 T | 1.5× / 15.25 h | 5/5 · 5/5 · EC 2.5 | Chemotyp I (THC-dominant) · α-Pinen, β-Myrcen, Linalool | `T8_X02`, `T8_X05` |
| `seed_t3_05` | **TrichomPeak Elite Fem** (*Marley’s Farm*) | photoperiodic (feminized) · 3er | 82 € | 95–125 cm / 150–200 cm | 550–650 g/m² · 80–115 g / 200–320 g | 62–70 T / 108–120 T | 1.75× / 14.25 h | 4/5 · 3/5 · EC 2.4 | Chemotyp I (THC-dominant) · Limonen, Linalool, β-Caryophyllen, Valencen | `T8_X07` |
| `seed_t3_06` | **Reni's Goldreserve Reg (Zucht-IBL)** (*Reni's Seeds*) | photoperiodic (regular) · 5er | 62 € | 90–120 cm / 150–205 cm | 520–610 g/m² · 75–105 g / 185–300 g | 56–63 T / 100–112 T | 1.6× / 14.75 h | 5/5 · 4/5 · EC 2.3 | Chemotyp I (THC-dominant) · β-Myrcen, α-Pinen, Humulen | `T8_X01`, `T8_X03` |

### In-House-Stecklinge aus dem Keller-Mutterraum (6 Angebote)

| ID | In-House-Steckling | Typ / Gen. | Preis | Höhe In / Out | Ertrag In (g/m² · g/Pfl.) / Out | Blüte / Gesamt ab Kauf | Stretch / Krit. Tag | Schimmel / EC max / HLVd | Chemotyp & Terpene | Unlock |
| :--- | :--- | :--- | :---: | :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| `clone_t3_01` | **Keller-Elite „Meristem-01“ (HLVd-Free)** | Meristem-Verjüngt (G0, HLVd-neg.) · 1× | 29 € | 85–105 cm / 135–175 cm | 600–710 g/m² · 85–125 g / 210–340 g | 56–62 T / 74–84 T | 1.45× / 14.75 h | 5/5 · EC 2.5 · HLVd-neg. ✓ | Chemotyp I (THC-dominant) · β-Caryophyllen, Limonen, α-Pinen | `T8_X04`, `T8_X06` |
| `clone_t3_02` | **Keller-Elite „CropSteer-Pro“ (HLVd-Free)** | SNP-Marker-Cut (G0, HLVd-neg.) · 1× | 34 € | 90–110 cm / 140–180 cm | 640–760 g/m² · 95–135 g / 220–350 g | 58–64 T / 76–86 T | 1.5× / 14.5 h | 4/5 · EC 2.6 · HLVd-neg. ✓ | Chemotyp I (THC-dominant) · Limonen, β-Myrcen, β-Caryophyllen | `T8_X05`, `T8_X06` |
| `clone_t3_03` | **Keller-Elite „AlpenSchild 3n“ (HLVd-Free)** | Triploid-Cut 3n (G0, HLVd-neg.) · 1× | 36 € | 90–115 cm / 145–195 cm | 610–720 g/m² · 90–125 g / 240–390 g | 49–55 T / 67–77 T | 1.45× / 15.25 h | 5/5 · EC 2.4 · HLVd-neg. ✓ | Chemotyp I (THC-dominant) · α-Pinen, β-Myrcen, Humulen | `T8_X02`, `T8_X06` |
| `clone_t3_04` | **Keller-Elite „LivingSoil Aroma“ (HLVd-Free)** | Mikrobiom-Selekt-Cut (G0, HLVd-neg.) · 1× | 35 € | 90–115 cm / 140–185 cm | 570–670 g/m² · 85–120 g / 205–330 g | 58–65 T / 76–86 T | 1.55× / 14.75 h | 5/5 · EC 2.2 · HLVd-neg. ✓ | Chemotyp I (THC-dominant) · Linalool, Limonen, Ocimen, Valencen | `T8_X06`, `T8_X07` |
| `clone_t3_05` | **Keller-Elite „LabPure IV CBG“ (HLVd-Free)** | Chemotyp-IV-Cut (G0, HLVd-neg.) · 1× | 33 € | 80–105 cm / 130–175 cm | 540–630 g/m² · 75–110 g / 185–295 g | 54–60 T / 72–82 T | 1.4× / 15.0 h | 5/5 · EC 2.3 · HLVd-neg. ✓ | Chemotyp IV (CBG-dominant) · Bisabolol, β-Caryophyllen, α-Pinen | `T8_X05`, `T8_X06` |
| `clone_t3_06` | **Keller-Elite „ResinVault“ (HLVd-Free)** | Resin-Selekt-Cut (G0, HLVd-neg.) · 1× | 42 € | 95–115 cm / 145–185 cm | 590–690 g/m² · 85–125 g / 205–325 g | 60–67 T / 78–88 T | 1.6× / 14.5 h | 4/5 · EC 2.4 · HLVd-neg. ✓ | Chemotyp I (THC-dominant) · Linalool, Limonen, β-Caryophyllen, Farnesen | `T8_X06`, `T8_X07` |
