# Basis-Polish, Job-Karriere & Sidequests (Coins ohne Pay-to-Win)

**Stand:** 02.01.2027 · **Bezug:** [`GAMEPLAY_OPTIMIZATION_PLAN.md`](GAMEPLAY_OPTIMIZATION_PLAN.md) · **Regeln:** 100 % KCanG-konform (`G6`–`G9`), 0 % Pay-to-Win, kompatibel mit `JobDef`, `JobPayService`, `Wallet`, `ComicSpeechBubble` & `RadioCatalog`.

---

## Teil A — Basis schöner, lebendiger & unterhaltsamer machen
1. **Lebendige Stadt & Lichtstimmung:** Alle 15 vorhandenen `city_map`-Layer (Tag/Nacht, Regen, Verkehr, Fußgänger, Brunnen, Dachdampf) live rendern; Tag/Nacht-Stimmung in `S03` & warmes Zelt-Lampenlicht in `S04`.
2. **Comic-„Juice“ & Mikro-Feedback:** Kurze, trockene Oneliner via `ComicSpeechBubble` beim Betreten von `S01`/`S02`/`S08`; haptisches Feedback + kleine Partikel beim Gießen, Ernten & XP-Gewinn.
3. **Homebase-Gefühl in `S03`:** Urkunden-/Trophäen-Regal, freischaltbare Deko, **laufende Katze `c10`** als Alltags-Begleiterin und bedienbarer `Weedify`-Radio-Player (`lib/app/radio_catalog.dart`).
4. **Audio aktivieren (`AUDIO-05B`):** Lüfter-Brummen, Gießkanne, Schere & Stadt-Ambience machen aus statischen Szenen eine lebendige Welt.

---

## Teil B — Jobs ausbauen (Karriereleiter statt „8h stumm gesperrt“)

| Job | Freischaltung | Schicht | Besonderheit / Bonus |
| --- | --- | --- | --- |
| **1. Warenlager (`S09`)** | Start | 8 h (Früh/Normal/Spät) | Solider Basis-Lohn, sicherer Einstieg |
| **2. Lieferfahrrad-Kurier** | ab Rang 5 | **4 h Flex-Schicht** | **+15 % Regen-Bonus** (nutzt `isRaining`!) — perfekt für aktive Grow-Tage |
| **3. Aushilfe im Growshop (`S01`)** | nach `T1` | 6 h / 8 h | **−5 % Mitarbeiter-Rabatt** + zufällige Kundenfrage für **`+15 Coins`** Trinkgeld |
| **4. Gewächshaus-Techniker** | Rang 12 + `T8`/`T9` | 8 h | Top-Lohn, Brücke zum Endziel **„Head of Grow“** |

- **Schicht-Pausen-Entscheidung (optional, 1×/Schicht, 30 s):** Überstunde (`+25 % Coins`) vs. pünktlich heim zum Gießen.

---

## Teil C — Sidequests & Nebenverdienste für Coins (100 % legal)
1. **„Fremd-Pflanze retten“ (`GrowLink` / Buddy Alex `c03`, `+30–60 Coins`, auch während der 8h-Schicht!):** 3D-Ansicht + Klimawerte einer Problem-Pflanze → richtige Diagnose + Maßnahme = Coins + Praxis-XP + Streak-Bonus.
2. **Growshop-Technik-Aufträge (`c02` in `S01`, `+40–80 Coins`):** Kurze Setup-Puzzles (*„Welcher AKF passt zum 187 m³/h Lüfter?“*, *„Finde den Fehler im Zelt-Aufbau“*).
3. **Seedshop-Sorten-Beratung (`c06` in `S02`, `+25–50 Coins`):** Kundenwunsch (*„60×60 Zelt, Anfänger, kurze Blüte“*) → passende Genetik-Kategorie empfehlen → Beratungs-Honorar.
4. **Flohmarkt- & Gebraucht-Börse (`S05`/`S06`/`S08`, `+10–35 Coins`):** Tägliche Comic-Hotspots — defekte Hardware (Hygrometer/Zeitschaltuhr) finden, kurz prüfen und im Kreislauf weitergeben (**nur Hardware, nie Pflanzen/Ernte**).
5. **Tages- & Wochen-Challenges (`+50–150 Coins`):** *„7 Tage ohne Überwässern“*, *„VPD 48 h im Zielkorridor“*, *„Ernte ≥ 4 Sterne unter 50 g“*, *„3 Diagnosen am Stück fehlerfrei“*.

---

## Vorgeschlagene Reihenfolge (nach Nutzer-Go in `BACKLOG.md`)
- **`WORLD`:** 15 `city_map`-Layer live → `ComicSpeechBubble`-Oneliner in `S01`/`S02`/`S08` → `Weedify`-Radio-Mini-UI.
- **`ENGINE`:** `SideQuestService` (Seeded/deterministisch) → `JobDef`-Karriereleiter (4 Jobs + Regen-Bonus) → Tages-/Wochen-Challenges.
- **`CONTENT`:** 12 kurze „Fremd-Pflanze retten“-Fälle + 10 NPC-Oneliner + 8 Technik-Puzzles.
