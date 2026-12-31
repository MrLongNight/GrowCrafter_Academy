# GrowCrafter Academy — Aktuelles Gameplay & Spielkonzept (Brainstorming-Doku)

> **Zweck dieses Dokuments:** Kompakte, ehrliche Ist-Aufnahme des aktuellen Spielkonzepts, der Spielmechaniken, Szenen, Progression und Architektur von **GrowCrafter Academy** (Stand: 31.12.2026). Gedacht als eigenständiger Kontext für Brainstorming mit einem externen AI-Agenten, um **Spielinhalt, Spielverlauf, Langzeitmotivation und Spieltiefe** gezielt zu optimieren und zu erweitern.

---

## 1. High-Concept & Leitbild

- **Genre:** Realistischer **2D-Adult-Comic-Grow- & Life-Simulator** mit integriertem Lernspiel (Serious Game).
- **Kernversprechen:** Wer im Spiel konstant gute Ernten einfahren will, eignet sich *automatisch* das echte Fachwissen an (Klima, Licht, Substrat, pH/EC, VPD, Düngung, Ernte, Trocknung, Curing, KCanG-Regeln).
- **Ton & Stil:** Erwachsener Comic-Stil (16:9 Querformat, Referenz `1920×1080`), augenzwinkernde Monologe/Dialoge, Easter Eggs (`Weedify`, `WeedTube`/`GrowTube`). Kein Verherrlichen von Konsum — Fokus auf Botanik, Technik, Sorgfalt und Rechtsrahmen.
- **Zielgruppe & Markt:** 18+, DE + EN, virtueller Standort **Deutschland (KCanG)**.
- **Technik & Fairness:** Flutter + Flame (+ `flutter_scene` für 3D-Pflanzen & 3D-Charaktere im Growzelt/Szenen). Android zuerst, iOS später. **Offline-fähig**, kein Pflicht-Account im MVP, **0 % Pay-to-Win**.

---

## 2. Der Core-Gameplay-Loop

```text
[Lernen in der Academy] ──► [Prüfung bestehen] ──► [Shop-Kategorie freischalten]
         ▲                                                      │
         │                                                      ▼
[Ernte-Report / Tod-Analyse] ◄── [Gießen, Düngen, Klima, Diagnose] ◄── [Setup & Samen kaufen]
         │                                                      ▲
         ▼                                                      │
[Coins via Nebenjob (Echtzeit-Schicht)] ────────────────────────┘
```

### Typischer Spielablauf (MVP / Stufe 1–2)
1. **Einstieg & Basis-Wissen:** Spieler startet mit **500 Coins** und lernt im Kurs **T1 (`Erde und Indoor-Bedarf`, Einsteiger)** über eBook-Module (geplant zusätzlich Podcast `Weedify` & Video `WeedTube`, jeweils Single Source of Truth).
2. **Freischaltungen durch Prüfungen:** Jede bestandene Kurseinheit (Multiple-Choice, in den Einstellungen abschaltbar → dann genügt Durchlesen + „Verstanden“) schaltet gezielt **eine Shop-Kategorie** frei (z. B. `tents_indoor_t1`, `lighting_t1`, `soil_pots_indoor_t1`, `nutrients_soil_t1`, `post_harvest_basic_t1`).
3. **Einkauf in getrennten Läden:**
   - **`S01_growshop`:** Zelt, Abluft/AKF, LED-Lampe, Zeitschaltuhr, Umluft, Messgeräte, Erde, Töpfe, Dünger, Ernte-/Nachernte-Zubehör.
   - **`S02_seedshop`:** Samen (kleine feste Auswahl im MVP: regular, feminisiert, autoflowering; später wechselndes Sortiment + Mutterpflanzenraum).
4. **Anbau im echten Growzelt (`S04_schlafzimmer_growzelt`):** Bis zu **3 lebende Pflanzen gleichzeitig** (KCanG-Limit). Echtes Zelt mit **3D-Pflanzen (`hero_cannabis_v1.glb`)**, deren Größe/Symptome sich kontinuierlich über `PlantVisualParams` verändern.
5. **Tägliche Pflege & Risiko:** Wasser, Nährstoffe, Lichtzyklus (18/6 bzw. 12/12), Temperatur, Luftfeuchte, Gesundheit, Stress, Wurzelgesundheit, Substrat-pH (0–14 physikalisch, Zielbereich je Medium: Erde 6,0–7,0 / Coco & Hydro 5,5–6,2).
6. **Fehlerbilder & Konsequenzen:** Unter-/Überwässerung, Nährstoffmangel/-brand, Hitze-/Lichtstress, pH-Lockout, Schimmel. Bei zu langer Vernachlässigung **stirbt die Pflanze** → detaillierte **Tod-Auswertung** mit Ursache + Verweis auf die passende Lerneinheit.
7. **Ernte, Trocknung, Curing:** Schere → Trockennetz (7–14 Tage, 18–20 °C, 55–60 % rF, dunkel) → Einmachgläser/Curing (2–8 Wochen, 58–62 % rF, lüften).
8. **Abschluss & KCanG-Entscheidung:**
   - **Qualitätsscore (0–100 / 1–5 Sterne)** + **Ernte-Report** + **XP**.
   - **≤ 50 g trocken:** legal aufbewahren (abschließbare Box / Zeltschloss).
   - **> 50 g trocken:** legaler Pflichtpfad in **`S10_entsorgung`** (`disposeSurplus()`). Optional (später hinter Compile-Flag, im Store-Build standardmäßig aus): abstrakter illegaler Risikopfad (`giveAwaySurplus()`, Aufmerksamkeit 0–100, gestaffelte Konsequenzen ohne Game Over).

---

## 3. Zwei-Uhren-Zeitmodell & Echtzeit-Gefühl

| Uhr | Betroffene Systeme | Beschreibung |
| --- | --- | --- |
| **Simulationszeit** | Pflanzenwachstum, Klima, Lampe, Trocknung, Curing | Echtzeit-Basis, **2× dauerhaft kostenlos**. Optionale Boosts (`3×/8 h`, `4×/24 h`, `6×/24 h`, `10×/2 h`) laufen auch offline weiter. |
| **Echte lokale Uhrzeit** | Jobschichten, Wochentage, Tag/Nacht in der Wohnung, Shop-Rotation, Video-Tageslimit | Passt zum echten Alltag des Spielers, egal welcher Boost aktiv ist. |

- **Keine Karenzzeit / kein Urlaubsmodus:** Wer nicht gießt, riskiert einen toten Grow. Beim Wiedereinstieg erscheint eine **Offline-Zusammenfassung**.
- **Keine aggressiven Pushs:** Nur optionale, selbst konfigurierbare Erinnerungen (später Ingame-Grow-Controller als Item nach Seminar).

---

## 4. Szenenwelt (Kanonische 10 Szenen)

Der Spieler navigiert über eine **Stadtkarte** (keine gesperrten Dummy-Szenen, Gebäude einzeln erreichbar) sowie Türen innerhalb der Wohnung:

| Szenen-ID | Name | Zugang | Funktion |
| --- | --- | --- | --- |
| `S01_growshop` | Growshop | Stadtkarte | Equipment, Substrate, Dünger, Beratung |
| `S02_seedshop` | Seedshop (3 Subszenen geplant) | Stadtkarte | Tresen, Blick Mutterpflanzenraum außen/innen, Samen |
| `S03_wohnzimmer` | Wohnzimmer | Stadtkarte | Hub der Wohnung, Lernen (Tablet/eBook), Tagebuch, Türen zu `S04` & `S07` |
| `S04_schlafzimmer_growzelt` | Schlafzimmer & Growzelt | Tür aus `S03` | Privater Anbauraum + Zelt-Innenansicht (max. 3 Töpfe, 3D-Pflanzen) |
| `S05_stadtstrasse_01` | Wohnstraße | Übergang | Atmosphäre & Verbindung Wohnung ↔ Stadt |
| `S06_stadtstrasse_02` | Einkaufsstraße | Übergang | Atmosphäre & Verbindung zum Growshop |
| `S07_balkon` | Balkon (2. OG) | Balkontür aus `S03` | Outdoor-Anbau (Ausbaustufe) |
| `S08_stadtpark` | Stadtpark | Stadtkarte | Öffentliche Lauf-/Lernszene (Konsumverbotszonen, kein Konsum-Gameplay) |
| `S09_job_lager` | Nebenjob – Warenlager | Stadtkarte | Schichtarbeit (8 h werktags) zum Coins-Verdienen |
| `S10_entsorgung` | Entsorgungs-Station | Stadtkarte | KCanG-konforme Vernichtung von Überschuss (> 50 g) & Abfällen |

> *Hinweis:* Schlafzimmer (`S04`) und Balkon (`S07`) sind **keine** eigenen Gebäude auf der Stadtkarte, sondern nur über `S03_wohnzimmer` erreichbar. `S01_growshop` und `S02_seedshop` sind getrennte Gebäude.

---

## 5. Kurssystem, Skills & Progression

- **9 geplante Haupt-Tracks (27 Kurse, 157 Lerneinheiten)** + **8 Spezial-Seminare (`SEM_01`–`SEM_08`)**:
  - **T1:** Erde & Indoor-Bedarf *(MVP-Kern)*
  - **T2:** Erde & Outdoor-Bedarf
  - **T3/T4:** Living Soil & Organik (Indoor/Outdoor)
  - **T5–T7:** Steinwolle, Coco/Soilless, Hydro (weiterer Ausbau)
  - **T8:** Genetik & Samen *(ohne Klone vor Legal-Review)*
  - **T9:** Ernte, Trocknung & Curing
- **Kein versteckter Skill-Multiplikator:** Wissen schaltet **Equipment, Techniken und Diagnose-Hilfen** frei; das Ergebnis entsteht allein aus Hardware + echten Pflegeentscheidungen.
- **3-Angebote-Trade-off-Prinzip:** Pro Kategorie und Tier gibt es in der Regel `budget_pick`, `balanced` und `best_in_tier`.
- **XP & Grower-Rang (Level 1–30):**
  - Prüfungen (`+60 XP` Zwischentest, `+200–250 XP` Abschluss Stufe 1, höher in Stufe 2/3 & Seminaren) + Praxis-XP (KCanG-konforme Ernte `+180 XP`, stressfreie Woche `+40 XP`, richtige Diagnose `+25 XP`).
  - Ränge (z. B. *Fensterbank-Neuling* → *VPD-Regeltechniker* → *Substrat-Alchemist* → *GrowCrafter-Koryphäe*) geben **Komfort-Perks** (Shop-Rabatt bis −12 %, geringerer Geräteverschleiß, präzisere Blick-Diagnose, mehr Wochen-Deals).
- **Langzeit-Endziel:** Alle Skills meistern → Stellenangebot **„Head of Grow“** bei einem fiktiven Medizinal-Cannabis-Hersteller (Annehmen = Endszene, Ablehnen = weiterspielen).

---

## 6. Wirtschaft & Monetarisierung (0 % Pay-to-Win)

- **Eine Währung (`Coins`):** Verdient durch Nebenjobs, kleine einmalige Erfolge, freiwillige Rewarded Ads (1 Video = 10 Coins, max. **5 Videos/Tag** gesamt) oder optionale Coin-Pakete (1,99 €–9,99 €).
- **Keine Exklusivinhalte gegen Geld:** Alles Spielerische ist erspielbar. Keine Banner, keine Interstitials.
- **Nebenjob (`S09_job_lager`):** Werktags 8 h festes Zeitfenster (z. B. früh/normal/spät). Während der Schicht sind Wohnung/Shop gesperrt (Geräte laufen weiter), **Lernen bleibt immer möglich**. Jobwechsel während der Schicht kostet 50 % Lohn + 48 h Sperre.
- **Kosmetik-IAP (`kEnableCosmeticIap`):** Technisch vorbereitet, standardmäßig per Flag steuerbar.

---

## 7. Was im Spielstand / in der Technik *jetzt* schon steht (Ist-Stand)

- **Kern-Simulation (`lib/core/`):** Deterministischer Tick & Offline-Catch-up, PCG32-Seeded-RNG, Schema-migrierbarer Spielstand, Pflanzenzustand inkl. `GrowingMedium` (`soil`/`soilless`/`hydro`), Tag-/Nacht-Klima (`TentClimate`), Diagnose-/Symptom-Intensitäten (`PlantVisualParams`), Smart-Monitor-Regel-Engine, Wallet/Ledger/Jobs, Kurssystem & Prüfungs-Engine, KCanG-Besitzlogik (`PossessionPolicy`).
- **3D & Grafik:**
  - 3D-Pflanze (`hero_cannabis_v1.glb`) im geöffneten Growzelt via `flutter_scene` (`Plant3DTentOverlay`, Android-GPU-Sichtprüfung `DEV-05` offen).
  - 3D-Platzhalter-Charakter (`c01_textured_v1.glb`) im Spiel; neue **Image-to-3D-Pipeline** (Kaggle `T4 ×2` + `TRELLIS.2` + Blender) läuft für den ersten Test-Charakter (Gesichts-Fix `CHAR-15F` & Tuning `CHAR-15I` stehen an; 16 A-Pose-Vorlagen im Repo).
  - **City-Map:** Alle 15 Layer-Assets (Base, Verkehr, Fußgänger, Radfahrer, Brunnen, Dachdampf, Occlusion, Nacht-/Regen-FX) sind als `.webp` importiert; aktuell wird im Spiel aber nur `city_master.webp` gerendert.
- **Aktuelle Baustellen:**
  - Szenen-Verdrahtung (`WORLD-13/14/15`): Türen in `S03` zu `S04`/`S07`, saubere Stadtkarten-Pins ohne gesperrte Dummy-Szenen, echte `S04`-Szene statt Code-Zelt.
  - Geführter Einstieg (**`GAME-03` Guided First Grow**), **Economy-Balance (`GAME-02`)**, **Smart-Grow-Alarme (`GAME-04`)**, **360°-Pflanzen-Lupe (`WORLD-12`)**, **Seedshop 3 Subszenen (`WORLD-01`)**.
  - **Content & Audio:** 25 P0-Audio-Cues vorhanden (Anbindung nach Hörprobe `AUDIO-05B`); T1/T8/T9-Endfassungen warten auf Review/Quellen-Dossiers.

---

## 8. Offene Brainstorming-Fragen für den externen AI-Agenten

Hier die größten Hebel, bei denen frische Ideen besonders wertvoll sind:

1. **Erste 30 Minuten (Onboarding & Hook):** Wie vermeidet man, dass sich der Einstieg wie ein trockenes Lehrbuch anfühlt? Sollte der erste Grow *parallel* zum ersten Kurs starten (Mini-Samen auf der Fensterbank / Tutorial-Zelt) statt erst nach allen 7 Teilen?
2. **Aktives Gameplay während langer Wachstumsphasen:** Was macht der Spieler an Tagen, an denen die Pflanze „einfach nur wächst“ und die Schicht läuft? (Mini-Interaktionen, Diagnoserätsel, Pflanzen-Training wie LST/Topping, Community-/NPC-Dialoge, Nebenquests, Zeitraffer-Rückblick?)
3. **Emotionale Bindung & Humor:** Welche wiederkehrenden NPCs (Growshop-Berater, Seedshop-Züchterin, Nachbar, Paketbote) oder Zufallsereignisse (Stromausfall, Sommer-Hitzewelle, Urlaubs-Dilemma, defekter Lüfter) machen das Spiel lebendig und zitierfähig?
4. **Lern-Gamification ohne Schulbuch-Vibe:** Wie verzahnt man eBook / `Weedify`-Podcast / `WeedTube`-Videos noch enger mit echten Spielsituationen (z. B. Kontext-Hinweise direkt im Symptom-Check, kurze Diagnose-Fälle statt reiner Multiple-Choice-Fragen)?
5. **Belohnung ohne Geldwert (Ernte-Zyklus):** Wie bleiben Ernte #2, #3, #10 motivierend, wenn man Erträge nicht verkaufen darf? (Sortenbuch/Phänotyp-Jagd, Grow-Challenges mit Budget-Limit, persönliche Bestlisten, Deko/Trophäen für Wohnzimmer & Balkon, Zucht/Selektion?)
6. **Stadt & Alltags-Rhythmus:** Welche Funktion sollen `S05`/`S06` (Straßen), `S08_stadtpark` und die animierten `city_map`-Layer (Tageszeit, Regen, Verkehr, Events) spielerisch haben, damit sie nicht nur schöne Kulisse sind?
7. **Economy-Spannungsbogen:** Wann hat der Spieler zu wenig bzw. zu viel Coins? Braucht es laufende Betriebskosten (Strom, Wasser, Filter-Ersatz, Erde) als realistischen Gegenpol zum Nebenjob?
8. **3D-Stärken ausspielen:** Wo bringt der vorhandene 3D-Inspektor (`WORLD-12`, Lupe) den größten Aha-Effekt (z. B. Blattunterseiten-Check, Trichom-Reife-Bestimmung für den Erntezeitpunkt, interaktives Beschneiden/Gießen)?

---

## 9. Leitplanken für Vorschläge (bitte beachten)

- **Kein Pay-to-Win**, keine Zwangs-Werbung, keine Dark-Patterns.
- **Recht & Store-Compliance (KCanG / Google Play):** Keine Konsum-Anleitungen, kein Handel/Verkauf von Ernte, kein illegaler Anbau als Standard-Pflichtpfad.
- **Realismus vor Arcade-Magie:** Keine erfundenen „+20 % Ertrags-Tränke“ — lieber echte Mechaniken aus Botanik, Klima, Genetik und Technik.
- **Machbarkeit:** Solo-/Small-Team-Umfang mit KI-gestützten Lanes (Flutter + Flame + `flutter_scene`, offline-first).
