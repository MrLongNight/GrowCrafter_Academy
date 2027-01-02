# Basis-Polish, Job-Karriere & Alltags-Sidequests mit Minispielen (`D-082`)

**Stand:** 02.01.2027 · **Status:** **In Planung & `BACKLOG.md` übernommen** · **Regeln:** 100 % KCanG-konform, 0 % Pay-to-Win, **alle Sidequests sind normale Alltags-Sachen ohne Weed-Bezug**.

---

## Teil A — Basis schöner, lebendiger & unterhaltsamer machen *(übernommen)*
1. **Lebendige Stadt & Lichtstimmung (`WLD-MAP-01`):** Alle 15 vorhandenen `city_map`-Layer (Tag/Nacht, Regen, Verkehr, Fußgänger, Brunnen, Dachdampf) live rendern.
2. **Comic-„Juice“ & Mikro-Feedback (`WLD-UI-01`):** Kurze, trockene Oneliner via `ComicSpeechBubble` in `S01`/`S02`/`S08`, Tag/Nacht-Lichtstimmung in `S03` & warmes Zeltlicht in `S04`.
3. **Homebase-Gefühl (`WLD-UI-02`):** Urkunden-/Trophäen-Regal, bedienbarer `Weedify`-Radio-Player (`lib/app/radio_catalog.dart`) und später **laufende Katze `c10` (`D3D-PET-01`)** in `S03_wohnzimmer`.
4. **Audio aktivieren (`AUDIO-05B`):** Sobald die Hörfreigabe vorliegt, werden die OGG-Cues eingebunden.

---

## Teil B — 4-stufige Job-Karriere (`ENG-JOB-01`, `ENG-JOB-02`) *(übernommen)*

| Job | Freischaltung | Schicht | Besonderheit / Bonus |
| --- | --- | --- | --- |
| **1. Warenlager (`S09`)** | Start | 8 h (Früh/Normal/Spät) | Solider Basis-Lohn, sicherer Einstieg |
| **2. Lieferfahrrad-Kurier** | ab Rang 5 | **4 h Flex-Schicht** | **+15 % Regen-Bonus** (nutzt `isRaining`!) |
| **3. Aushilfe im Growshop (`S01`)** | nach `T1` | 6 h / 8 h | **−5 % Mitarbeiter-Rabatt** + kleines Trinkgeld |
| **4. Gewächshaus-Techniker** | Rang 12 + `T8`/`T9` | 8 h | Top-Lohn, Brücke zum Endziel **„Head of Grow“** |

- **Schicht-Pausen-Entscheidung (`ENG-JOB-02`, optional, 1×/Schicht):** Überstunde (`+25 % Coins`) vs. pünktlich heim.

---

## Teil C — Normale Alltags-Sidequests & Minispiele für Coins (0 % Weed-Bezug)

### C1. Immer zugänglich (Schwarzes Brett / Stadt-Alltag — `ENG-QUEST-01`, `CNT-QUEST-01`)
| Sidequest | Ort | Minispiel | Belohnung |
| --- | --- | --- | --- |
| **1. Pfand- & Recycling-Sortier-Run** | `S08` / `S10` | 30-Sek. Drag/Tap-Sortieren (`WLD-MINI-01`) | `+15–35 Coins` |
| **2. Paket- & Lager-Tetris** | `S09` *(außerhalb Schicht)* | 45-Sek. Stapel-Minispiel (`WLD-MINI-02`) | `+25–50 Coins` |
| **3. Nachbarschafts-Handwerkerhilfe** | `S03` / `S05` | 30-Sek. Timing-/Kabel-Minispiel | `+25–45 Coins` |
| **4. Kiosk- & Kaffee-Stoßzeit** | `S06` | 40-Sek. Bestell-Merk-Minispiel (`WLD-MINI-02`) | `+30–55 Coins` |
| **5. Hunde-Gassi im Stadtpark** | `S08` | 35-Sek. Ausweich-/Leckerli-Minispiel | `+20–40 Coins` |

### C2. Temporäre „Glücks-Events“ (zeit-, orts- & wetterabhängig — `ENG-QUEST-02`, `CNT-QUEST-02`, `WLD-MINI-03`)
Nur sichtbar, wenn man **zur richtigen Echtzeit (`RealClock`) in der richtigen Szene** ist (deterministische 15-Min.-Zeitfenster per `SeededRng`, offline-fähig, faires Tages-Cap):

| Glücks-Event | Ort | Verfügbarkeit | Minispiel | Belohnung |
| --- | --- | --- | --- | --- |
| **1. Entlaufener Hund / Nachbars-Katze** | `S08` | 15-Min.-Zufallsfenster (nachmittags/abends) | Such- & Lock-Minispiel | **`+60–100 Coins`** |
| **2. Regen-Kurier-Eilauftrag** | `S05` / `S06` | Nur bei aktivem Regen (`isRaining`) | 30-Sek. Pfützen-Ausweichen | **`+55–90 Coins`** |
| **3. Straßenmusiker-Rhythmus-Session** | `S06` | Abends / Wochenende | 30-Sek. Takt-Tap-Minispiel | **`+45–80 Coins`** |
| **4. Wochenend-Flohmarkt-Feilschduell** | `S08` / `S06` | Sa/So, 20-Min.-Fenster | 20-Sek. Schätz-Duell (Lampen/Vinyl) | **`+50–120 Coins`** |
| **5. Früh-/Spät-Zeitungsrunde** | `S05` | `06:00–08:30` oder `21:00–23:00` Echtzeit | 30-Sek. Briefkasten-Zielwurf | **`+40–75 Coins`** |
| **6. Einkaufstüten-Balance** | `S05` | 10-Min.-Zufallsfenster | Balance-Minispiel | **`+35–60 Coins`** + Deko |
