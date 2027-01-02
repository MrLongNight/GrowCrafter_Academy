# Gameplay-, Gamedesign- & Entertainment-Optimierungsplan

**Stand:** 02.01.2027 · **Basis:** [`GAMEPLAY_UND_KONZEPT_BRAINSTORMING.md`](GAMEPLAY_UND_KONZEPT_BRAINSTORMING.md) · **Leitplanken:** 100 % KCanG-konform, 0 % Pay-to-Win, Flutter + Flame + `flutter_scene`.

## 1. Ehrliche Diagnose — Die 4 größten Spaß-Bremsen
1. **Lehrbuch-Mauer am Start:** Wer erst mehrere Lerneinheiten/Prüfungen abarbeiten muss, bevor eine Pflanze im Zelt steht, springt früh ab.
2. **Totzeit während Wachstum & 8h-Schicht:** Zwischen Gieß-Zyklen fehlt kurze, lohnende Interaktion mit sofortigem Feedback.
3. **Starkes Material noch ungenutzt:** 16 Comic-Charaktere, Katze `c10` und 15 animierte `city_map`-Layer sind im Repo, bringen aber noch keinen Humor/Story-Loop ins Spiel.
4. **Schwacher Sog ab Ernte #2:** Da KCanG keinen Verkauf erlaubt, braucht der zweite und zehnte Grow eine starke Sammler- und Effizienz-Motivation statt „nur nochmal 50 g“.

## 2. Sechs konkrete Hebel für mehr Spielspaß

### Hebel 1 — „Hands-On First 5 Minutes“ (Lernen DURCH Spielen)
- **Idee:** Buddy Alex (`c03`) schenkt beim ersten Start einen Starter-Samen + Mini-Topf — die Pflanze keimt sofort.
- **Lern-Umkehr:** Lerneinheiten (`T1`) tauchen kontextuell auf, wenn ein echtes Problem erscheint (*„Blätter hängen! Kurztipp lesen → sofort lösen“*), statt als trockene Vorab-Mauer.

### Hebel 2 — Tägliche Comic-Ereignisse („Grow-Geschichten“)
- **Idee:** 1 kurzes, augenzwinkerndes Entscheidungs-Event pro echtem Tag, gekoppelt an `TentClimate`, `PlantState` & `Wallet`:
  - *Sommer-Hitzewelle* (Licht dimmen vs. Abluft hoch),
  - *Vermieter kündigt Heizungsablesung an* (Zelt schließen + AKF prüfen),
  - *Stromausfall im Block* (Not-Timer neu setzen),
  - ***Neugierige Katze `c10` schleicht ums Zelt*** (Reißverschluss sichern vs. ablenken),
  - *Paketbote bringt falsches pH-Down* (messen statt blind dosieren).

### Hebel 3 — Taktile 3D-Pflanze als Star des Spiels
- **360°-Diagnose-Schnitzeljagd:** Symptome direkt am 3D-Blatt antippen (`+25 Praxis-XP` + Streak).
- **Interaktiver Trichom-Erntecheck:** Per Lupe selbst einschätzen (klar / milchig / bernsteinfarben) → bestimmt den Reife-Bonus.
- **Sichtbares Training:** LST, Topping & Entlauben mit spürbarer Licht-/Ertrags-Rückmeldung statt nur Menü-Buttons.

### Hebel 4 — Lebendige NPCs & „Fremd-Pflanze retten“
- **`c02` (Growshop-Handwerker):** Wöchentliche B-Ware-Deals & trockene Technik-Sprüche.
- **`c06` (Seedshop-Botanikerin):** Optionale Grow-Challenges (*„Sativa unter 1,20 m halten“*, *„Bio-Only“*).
- **`c03` (Buddy Alex im Stadtpark `S08`):** Kurze Diagnose-Fälle **auch während der 8h-Schicht spielbar** — perfekt gegen Totzeit!

### Hebel 5 — Langzeit-Motivation ohne Verkaufen (Sammler- & Effizienz-Meta)
- **Grow-Dex (Sorten- & Phänotyp-Atlas):** Sammelt jede erfolgreich gezogene Sorte inkl. persönlicher Bestwerte (**`g/Watt` & Qualitäts-Sterne** statt reiner Gramm-Gier — ideal für KCanG ≤ 50 g).
- **5-Sekunden-3D-Timelapse am Ernte-Tag** (`PLANT_3D_TIMELAPSE_SPEC.md`) + teilbare Comic-Ernte-Urkunde.
- **Sichtbarer Fortschritt in `S03` & Stadtkarte:** Urkundenwand, freischaltbare Deko, Katze `c10` im Wohnzimmer und Aktivierung der bereits vorhandenen **15 animierten City-Map-Layer** (Tag/Nacht, Regen, Verkehr).

### Hebel 6 — Gesunder Alltags-Rhythmus
- **2× 3 Min. Pflege** (morgens/abends) + optionaler **10–20 Min. Aktiv-Modus** (Fremd-Diagnosen, Shop-Deals, 3D-Lupe, Wohnzimmer-Trophäen) ohne FOMO-Bestrafung.

## 3. Vorgeschlagene Quick-Wins (erst nach Nutzer-Go in `BACKLOG.md` aufnehmen)
1. **Quick-Win A (`WORLD`):** 15 vorhandene `city_map`-Layer (Tageszeit, Verkehr, Regen) live rendern.
2. **Quick-Win B (`ENGINE`):** `DailyEventEngine` mit 10 humorvollen, deterministischen Comic-Events (`SeededRng`).
3. **Quick-Win C (`ENGINE`/`WORLD`):** Grow-Dex Datenmodell (`g/Watt`, Qualitäts-Sterne, Phänotyp-Eintrag nach Ernte).
4. **Quick-Win D (`WORLD`):** Interaktive 3D-Trichom- & Symptom-Lupe im offenen Growzelt (`PLANT-04` ausbauen).
5. **Quick-Win E (`CONTENT`):** 12 kurze „Fremd-Pflanze retten“-Diagnose-Fälle für die 8h-Schicht.
