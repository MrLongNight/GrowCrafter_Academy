# ANFORDERUNGEN.md – Überblick und Ziel

Stand 07.12.2026 · App-Name „GrowCrafter Academy“ · primär für dich (Überblick), vom Agent als Quelle gelesen.

**Legende:** ✅ von dir festgelegt · 🔶 Vorschlag von Claude (bitte bestätigen oder ändern) · ❓ offen

---

## 1. Vision

Ein **Real-Life-Grow-Simulator** im 2D-Comic-Stil mit amüsanten Dialogen/Monologen und Easter Eggs. Wer im Spiel gute Ernten will, eignet sich automatisch das Wissen an, das er auch im echten Leben für einen guten Grow braucht (Ertrag, Qualität). ✅
Das Spiel ist so realistisch wie möglich: Zeit läuft in Echtzeit, Pflanzen sterben bei Vernachlässigung, Hardware und Pflege bestimmen das Ergebnis. ✅

## 2. Zielgruppe, Markt, Recht

- Nur 18+. Erwachsene mit Interesse am Anbau, Anfänger bis Fortgeschrittene. ✅
- Start DE + EN. Der Spieler lebt virtuell in Deutschland, KCanG gilt. Kein Rechtsvergleich anderer Länder. ✅
- Rechtlicher Rahmen und Store-Regeln: siehe `../legal/COMPLIANCE.md`. Wichtigste Folge: Der Ingame-Shop ist rein virtuell, der illegale Pfad ist abschaltbar. 🔶

## 3. Plattform

Flutter + Flame, Android zuerst, iOS später. Kein Server, kein Account im MVP, lokale Speicherung, offline-fähig. ✅
Ausrichtung: **Querformat (Landscape)** als verbindliche Hauptausrichtung. Referenz-Canvas 1920×1080 (16:9). Wohnung/Zelt, HUD und Interaktionsbereiche werden nebeneinander angeordnet; bei abweichenden Fenstergrößen bleibt das Layout adaptiv. Entscheidung D-023.

## 4. Zeitmodell

- **Echtzeit als Basis, 2x dauerhaft kostenlos.** Weitere Boosts: 3x/8 h, 4x/24 h, 6x/24 h, 10x/2 h. ✅
- Boosts laufen auch offline weiter. Keine Karenzzeit, kein Urlaubsmodus. ✅
- Offline-Fortschritt im Hintergrund, beim Start Zusammenfassung. ✅
- Keine automatischen „jetzt gießen“-Pushs. Optional: selbst konfigurierbare wiederkehrende Erinnerung. ✅
- Zu lange nicht gegossen → Pflanze stirbt → neuer Grow. Häufigkeit des Öffnens hat Auswirkungen. ✅
- 🔶 **Zwei Uhren:** Pflanze, Klima, Lampen-Timer, Trocknung laufen auf der beschleunigten *Simulationszeit*. Jobschichten, Wochentage, Shop-Angebote, Tag/Nacht in der Wohnung und das Tageslimit für Videos laufen auf der *echten lokalen Uhrzeit*. Grund: Dein Arbeitsfenster soll zu deinem echten Alltag passen, egal ob 2x oder 10x läuft.
- 🔶 **Boost-Vorschau:** Vor jeder Boost-Aktivierung ein Hinweis („Pflanzen brauchen jetzt schneller Wasser“) und jederzeit beendbar. Das ist keine Karenz, nur Transparenz. Dein Boost-Preismodell bleibt unverändert.
- Später: Ingame-Grow-Controller als Item (Seminar nötig), High-End-Controller mit Ereignis-Benachrichtigungen. ✅

## 5. Simulation

**MVP-Werte:** Wasser, Nährstoffe, Licht, Temperatur, Luftfeuchte, Gesundheit, Stress. pH/EC/VPD ab mittlerem Skill-Level. ✅
**Start-Equipment (unteres Preissegment):** Zelt, Belüftung, Aktivkohlefilter (AKF), Lampe, Thermometer inkl. Luftfeuchte, Umluft, Töpfe, Erde, Samen. ✅ Dazu nötig (Ergänzungen 🔶): Zeitschaltuhr, Gießkanne, Dünger, Schere, Trockennetz, Einmachgläser, Waage, abschließbare Aufbewahrung/Zeltschloss (Schutz vor Zugriff Dritter).

**Fehlerbilder (MVP):** Unter-/Überwässerung, Nährstoffmangel, Nährstoffbrand, Hitze-/Lichtstress, Schimmel. Tod durch Vernachlässigung, Schimmel, Nährstoffbrand. Danach Auswertung: was lief schief + welcher Lerninhalt hilft. ✅

**Realismus-Referenzwerte** (Richtwerte für Defaults; der Agent gleicht sie mit mindestens zwei Fachquellen ab und trägt sie in DECISIONS.md ein):

| Phase | Dauer (Photoperiode) | Temperatur | Luftfeuchte | Lichtzyklus |
|---|---|---|---|---|
| Keimung | 2–7 Tage | 22–26 °C | 70–80 % | – |
| Sämling | 1–2 Wochen | 22–26 °C | 65–70 % | 18/6 |
| Wachstum | 3–6 Wochen | 22–28 °C | 50–65 % | 18/6 |
| Blüte | 8–10 Wochen | 20–26 °C | 40–50 % (spät ca. 40 %) | 12/12 |
| Trocknung | 7–14 Tage | 18–20 °C | 55–60 %, dunkel | – |
| Curing | 2–8 Wochen | Raumtemp. | 58–62 % im Glas, anfangs täglich lüften | – |

Autoflowering: insgesamt ca. 10–12 Wochen, Lichtzyklus 18/6 bis 20/4. Erde-pH ca. 6,0–6,5. Substrat „vorgedüngt“ vs. „leicht“ ändert, wann gedüngt werden muss.
**Ertragsrahmen (TBD):** Basis-Setup ca. 20–45 g trocken, mittleres Setup ca. 50–90 g. So entsteht der 50-g-Überschuss erst durch gutes Gerät und gute Pflege, und das Spiel lehrt den Umgang damit.
**Skills und Ertrag:** 🔶 Kurse schalten Equipment, Techniken und Diagnose-Hilfen frei (z. B. Trichom-Lupe). Es gibt **keinen versteckten Skill-Multiplikator**. Das Ergebnis entsteht aus Hardware + tatsächlichen Pflegeentscheidungen. Dadurch wird Wissen wirklich nötig (wer das Gelernte nicht anwendet, verliert).
**Pflanzenlimit:** 🔶 max. 3 lebende Pflanzen gleichzeitig (CanG), Mutterpflanzen zählen mit.

## 6. Genetik: Samen und Stecklinge

Echte Sorten werden im späteren Ausbau in mehreren Preisklassen und über **fiktive** Samenbanken angeboten. Der MVP benötigt weder mehrere Preisklassen noch ein großes Sortiment: Er enthält nur eine kleine feste Samenauswahl für den vollständigen Spielablauf. Sortennamen nur nach Prüfung (COMPLIANCE.md §4). ✅

| | Samen | Stecklinge |
|---|---|---|
| Angebot | MVP: kleine feste Auswahl; größere, wechselnde Auswahl und Rabatte erst nach dem MVP | Nicht im MVP; später optional |
| Recht | 100 % legal, kein Risiko | Rechtslage umstritten (BGH-Linie: unverwurzelt/ohne Medium); Ingame kein Risiko, Lerntext mit Stand-Datum |
| Kosten | günstiger | teurer |
| Zeit bis Ernte | länger (Keimung nötig) | kürzer (startet in Vegetation) |
| Skill-Anforderung | höher (Keimung fehleranfällig, nicht alle keimen) | niedriger, Pflanze zu Beginn empfindlicher |
| Ergebnis | variable Phänotypen (Seed-RNG) | 100 % identische Genetik, reproduzierbar |
| Typen | regular, feminisiert, autoflowering | – |
| Extra | – | `S02_seedshop` – Seedshop / Mutterpflanzen-Growraum: Klone werden am Verkaufstresen frisch geschnitten |

✅ Alle Angaben von dir. 🔶 **MVP nur Samen** (Stecklinge + Mutterpflanzen-Szene in Phase F1). Regular-Samen enthalten männliche Pflanzen: Geschlechtsbestimmung und Aussortieren ab Phase F5/F8 (Lerninhalt „Genetik“).

## 7. Kurssystem

**Aufbau** ✅
- Zu Beginn zwei parallele Basis-Kurse auf Erde: **Indoor Basics**, **Outdoor Basics**. Je 7 Kursteile: Seeds & Genetics, Erde & Töpfe, Licht/Sonnenlicht, Klima/Wetter, Gießen, Düngen, Ernte.
- Basis-Kurse enthalten **nur das Wichtigste und Grundlegende**. Jeder Kurs hat Basiswissen (Pflicht) + Vertiefung (optional).
- Jeder bestandene Kursteil schaltet **genau eine** Shop-Produktkategorie frei.
- Nach allen 7 Teilen: Abschlussprüfung. Bestehen = Grow-Modus freigeschaltet.
- Nach Abschluss **eines** Basis-Kurses: Basis-Kurse Living Soil, Steinwolle, Hydro freigeschaltet. Beide Basis-Kurse sind in der Planung erweitert um Outdoor-Voraussetzungen (Garten/Balkon am Wohnsitz, Wetter, Saison).
- Fortgeschrittene Kurse (Indoor/Outdoor, gleiche Teile, tieferes Wissen) → Fortgeschrittenen-Equipment. Experten-Kurse → Profi-Equipment.
- Seminare (freiwillig, einzeln wählbar): Spezial-Equipment (Softbags, automatische Bewässerung, Grow-Controller) und Techniken (SOG, Scrogging). Jedes Seminar schaltet seine Produktkategorie frei. Der Grow-Controller ist erst nach dem Seminar „Grow-Controller“ kaufbar.
- Prüfungen: 3–5 Fragen pro Kursteil, 3 Min.; Abschluss 8 Fragen, 5 Min. Bestehen = Freischaltung, Nichtbestehen = Wiederholung ohne Strafe. 🔶 Bestehensgrenze 70 %, Fragenpool ≥ 15 pro Teil (zufällige Auswahl), damit Wiederholung nicht Auswendiglernen belohnt.
- Multiple-Choice-Prüfung in den Einstellungen deaktivierbar: dann genügt es, alle Kursteile abzuschließen (Basiswissen bis zum Ende geöffnet + „Verstanden“). ✅

**Mapping Indoor Basics → Shop-Kategorien** 🔶 (Entscheidung ersetzt die Lücke aus der alten Fassung)

| Kursteil | Schaltet frei (Kategorie) | Inhalt der Kategorie (MVP) |
|---|---|---|
| 1 Seeds & Genetics | Genetik | Samen (Stecklinge ab F1) |
| 2 Erde & Töpfe | Substrat & Töpfe | Erde, Töpfe |
| 3 Licht | Beleuchtung | Lampe, Zeitschaltuhr |
| 4 Klima | Klima & Zelt | Zelt, Abluft, AKF, Umluft, Thermo-/Hygrometer, Zeltschloss |
| 5 Gießen | Bewässerung | Gießkanne, Zubehör |
| 6 Düngen | Nährstoffe | Dünger Wuchs/Blüte |
| 7 Ernte | Ernte & Nachernte | Schere, Trockennetz, Einmachgläser, Waage, abschließbare Box |

**MVP:** nur Indoor Basics. Outdoor braucht Garten/Balkon, Wetter und Saison und kommt in Phase F3. ✅ (alles Nötige dafür ist im Features-Plan)

## 8. Lernformate

- **eBook-Reader (Text):** im MVP für den kompletten Indoor-Basis-Kurs. ✅
- **GrowTube (Video):** fiktive Videoplattform auf einem virtuellen Tablet (POV, simpler YouTube-Klon) mit vorab KI-generierten Videos. Nicht im MVP. ✅
- **Weedify (Podcast):** Text für Wiedergabe angepasst. ✅ Noch offen ❓: TTS auf dem Gerät oder fertige Audiodateien. 🔶 Empfehlung: zuerst fertige Audiodateien (konstante Qualität, offline). On-Device-TTS nur, falls du es später für weitere Funktionen brauchst (z. B. Vorlesen im Reader/Barrierefreiheit).
- Inhalt in allen Formaten gleich, Spieler wählt nach Vorliebe. KI-gestützte Erstellung, **mit Faktencheck und Quellenpflicht** (agents.md G15). ✅
- 🔶 Lerninhalte DE zuerst, EN-Übersetzung vor Release (UI ist von Anfang an zweisprachig).
- Namen „Weedify“/„GrowTube“ als Easter Eggs im Spiel: ✅ möglich, siehe COMPLIANCE.md §4 (Restrisiko gering, Namen zentral austauschbar).

## 9. Wirtschaft

**Eine Währung: Coins.** ✅ Verdient durch Jobs, Rewarded Ads, Echtgeld-Kauf. Ausgegeben für Equipment, Verbrauchsmaterial, Samen/Stecklinge sowie (Bußgeld/Anwalt) als Abzug. Nicht kaufbar damit: Boosts, Kurse, XP.
- Coins-Pakete: 1,99 €/400 · 4,99 €/1200 (+20 %) · 9,99 €/3000 (+50 %) ✅
- Rewarded Ads: 1 Video = 10 Coins ✅. **Tageslimit: max. 5 Videos pro Tag insgesamt** (Coins und Boost-Videos zusammen). ✅ (so verstanden, bitte bestätigen)
- Boosts (separates System): 3x/8 h = 3 Videos oder 0,99 € · 4x/24 h = 5 Videos oder 1,99 € · 6x/24 h = nur 2,99 € · 10x/2 h = 2 Videos oder 0,99 € · 2x kostenlos. ✅
- Kein Pay-to-Win, keine exklusiven Inhalte, keine Banner, keine Interstitials, Werbung immer freiwillig. ✅
- Startkapital (TBD): 500 Coins, reicht für ein vollständiges Basis-Setup (Richtpreise im MVP-Plan M7.2).

**Jobs** ✅: Mehrere einfache Jobs zur Auswahl. Der MVP-Standort ist `S10_job_lager` – Nebenjob / Warenlager / Logistik; weitere Job-Orte können später eigene Szenen erhalten. Werktags 8 Stunden ist der Charakter bei der Arbeit (sichtbar). Der Job dient dazu, dass der Charakter verfügbar ist, wenn du selbst Zeit hast. Jobs wechselbar; wechselt man während der Arbeitszeit, gibt es weniger Lohn und der vorherige Job ist für eine Zeit gesperrt.
- 🔶 Jeder Job hat ein festes Zeitfenster (z. B. früh 06–14, normal 08–16, spät 12–20). Die Jobwahl bestimmt, wann der Charakter weg ist. Zeit = lokale Zeitzone.
- 🔶 Während der Schicht sind Wohnung/Shop-Aktionen gesperrt, Geräte laufen automatisch weiter. **Lernen (Kurse, Prüfungen) bleibt immer möglich.**
- 🔶 Defaults: Jobwechsel in der Schicht = 50 % Lohn + 48 h Sperre.

**Growshop:** lokal, mit Kategorien aus Kurs-Freischaltungen. Im MVP gibt es eine kleine feste Auswahl notwendiger Samen ohne Rotation oder Rabattaktionen. Ein wachsendes Sortiment, mehrere Preisklassen und Angebotsrotation sind optionale spätere Ausbaustufen. ✅

## 10. Ernte, Belohnung, Progression 🔶 (Design für dich ausgearbeitet)

Problem: Ohne legalen Markt hat die Ernte keinen Geldwert. Lösung: Die Belohnung ist **Wissen, Sammlung, Ansehen** statt Geld.

1. **Qualitätsscore (0–100) + 1–5 Sterne.** Zusammengesetzt aus: Genetik, Pflege (Zeit im optimalen Bereich je Phase), Erntezeitpunkt (Trichom-Reife), Trocknung/Curing, Sauberkeit (kein Schimmel/Schädlinge), Equipment-Qualität. Der Ernte-Report zeigt jede Komponente und gibt Lernhinweise („Luftfeuchte in Woche 7 zu hoch → Kurs Klima, Vertiefung“).
2. **Sortenbuch (Sammlung).** Jede geerntete Sorte/Phänotyp bekommt eine Karte (Bild, Eckdaten, bestes Ergebnis, Sterne). Ziel: alle Sorten sammeln, jeden Phänotyp bestmöglich ernten. Das motiviert zum Wiederholen und Experimentieren.
3. **Grower-Rang (XP).** XP für: Kursteil bestanden, Prüfung, fehlerfreie Phasen, Ernte-Score, korrekte Diagnosen, gefundene Lern-Easter-Eggs. Ränge: Keimling → Sämling → Grünschnabel → Hobby-Grower → Gärtner → Meister → Head of Grow (Endziel). XP schalten **keine Kraft** frei, sondern Titel, Deko, Kleidung, Dialoge und bessere Job-Stufen.
4. **Erfolge** (Achievements) mit kleiner einmaliger Coin-Prämie (nicht farmbar): „Erste Ernte“, „90+ Score“, „Überschuss korrekt entsorgt“, „Schimmel erkannt“.
5. **Grow-Tagebuch.** Automatischer Verlauf pro Grow (Diagramme Temperatur/Luftfeuchte, Ereignisse, Fehler). Ideal für Lernen aus Fehlern.
6. **Meisterstücke.** Persönliche Bestleistungen pro Sorte; später „Grow-Aufträge“ (z. B. „ernte 60 g mit einem Budget-Setup“) als Herausforderungen.
7. **Endziel:** alle Skills vollständig → Angebot „Head of Grow“ bei einem Hersteller von medizinischem Cannabis (fiktiv). Annehmen → Endszene (professionelle Anlage, tausende Pflanzen, Charakter grinsend). Ablehnen → weiterspielen. ✅

## 11. CanG im Spiel: Überschuss und Konsequenzen

- **Legal ✅:** Mehr als 50 g (getrocknet, inkl. Blätter) darf nicht bleiben. Die Entsorgungsaktion findet in `S11_entsorgung` – Entsorgungs-Station (Innenhof) statt; der Charakter macht Überschuss und Ernteabfälle vorschriftsmäßig unbrauchbar und schützt sie vor Zugriff Dritter. Funktion: `disposeSurplus()`.
- **Illegal ✅ (abstrakt, hinter Flag):** Entscheidung, den Überschuss im kleinen Kreis der Freunde weiterzugeben. Keine Anleitung, keine Preise/Märkte/Warenkörbe. Ingame: Risiko-Balken. Funktion: `giveAwaySurplus()`. Der Lerninhalt: Weitergabe (auch unentgeltlich) ist verboten.
- **Risikomodell 🔶:** Jede illegale Handlung erhöht eine „Aufmerksamkeit“ (0–100). Sie sinkt langsam mit der Zeit. Wer erwischt wurde, hat danach eine Zeit lang erhöhtes Risiko, und Rückfälle werden härter. Selten oder gar nicht erwischt, mit Pech auch beim ersten Mal.
- **Konsequenzen (realistisch gestaffelt) 🔶:**
  1. Bußgeld (Ordnungswidrigkeit, z. B. 50–60 g)
  2. Strafbefehl/Geldstrafe (z. B. über 60 g, Weitergabe), Überschuss eingezogen
  3. Wiederholung/mehrere Verstöße: Equipment-Einziehung, Pflanzen vernichtet, Bewährung. Wer die Geldstrafe nicht zahlen kann, muss Equipment mit Verlust verkaufen
  4. Haft nur bei schweren oder wiederholten Fällen (z. B. deutlich zu viele Pflanzen + Weitergabe, Rückfall während Bewährung): Zeitsprung, Pflanzen sterben, Skills bleiben, etwas Coin aus dem Knastjob für ein Starter-Set
- **Kein Game Over** durch Strafe, Rückschlag statt Ende. ✅
- Szenen für Konsumverbotszonen und Besitzmengen unterwegs (kein Konsum-Gameplay) als Lernszene `S09_stadtpark` – Stadtpark/Spaziergang, Phase F12. 🔶 (Ersetzt den Joint-Park.)

## 12. Szenen und Charakter

- **MVP-Szenen:** `S01_growshop`, `S02_seedshop`, `S03_wohnzimmer`, `S04_schlafzimmer`, `S05_schlafzimmer_growzelt`, `S10_job_lager` und `S11_entsorgung`; `S06_stadtstrasse_01` und `S07_stadtstrasse_02` verbinden Wohnung und Stadt bzw. Growshop (Biotonne). ✅
- **Später:** Baumarkt (Living-Soil-Zutaten), `S08_balkon` als Outdoor-Anbaufläche und weitere Job-Szenen, Knast, Endszene. ✅
- **Charakter (MVP, konsolidiert am 17.12.2026):** genau ein fester C01-Charakter. Pflichtumfang: Idle/Stehen, ein erkennbarer Laufzyklus und einfache Interaktionsreaktion. Keine Anpassung von Hautfarbe/Haare/Kleidung und kein Editor in Release 1.0. Der vorhandene vollständige Front-Sprite ist die visuelle Basis; modulare Rig-Teile werden erst nach Gelenk-/Pivot-Kalibrierung verwendet. Der Laufzyklus ist als offener MVP-Punkt im `MVP-Implementierungsplan.md` geführt.
- **Charakter-Verfügbarkeit:** werktags 8 h bei der Arbeit, siehe Jobs.

## 13. Assets

PNG in `game_assets/runtime/`, Erstellung per ChatGPT-Bildgenerierung. Plan, Stilbibel, Prompts, Qualitätssicherung und vollständige Liste in `ASSETS.md`. Fokus nicht auf Highend-Grafik, sondern auf konsistenten Comic-Stil. ✅

## 14. Logging und Backup

- **Logging ✅:** klassisches info/warning/error, entwicklungsfreundlich, später optionaler Export einer Logdatei durch den Spieler.
- **Backup 🔶:** Android Auto Backup ist standardmäßig aktiv und sichert App-Daten bis 25 MB in das Google-Konto, wenn der Nutzer Backup aktiviert hat (typisch ca. täglich bei Idle/WLAN, nicht garantiert). Es wird beim Neuinstallieren bzw. Gerätewechsel eingespielt. Wir konfigurieren es sauber und bieten zusätzlich Export/Import als Datei. Gekaufte Coins stecken im Spielstand, nicht im Play-Konto (Consumables werden nicht wiederhergestellt).
- Für Playtests ohne Server: Debug-Export und optionaler Log-Export (siehe oben).

## 15. MVP-Umfang und Erfolgskriterien

| Im MVP | Nicht im MVP (siehe Features-Plan) |
|---|---|
| Indoor-Basics-Kurs (7 Teile + Abschlussprüfung), eBook-Reader | Outdoor, Living Soil/Steinwolle/Hydro, Fortgeschrittene/Experten, Seminare |
| Simulation mit allen MVP-Werten, Samen (Keimung) | Stecklinge, Mutterpflanzen, Schädlinge, pH/EC/VPD |
| Ernte, Trocknung, Curing, Qualitätsscore, Ernte-Report, Tod-Auswertung | Sortenbuch, XP/Rang, Erfolge (Datenmodell vorbereitet) |
| 50-g-Besitzlogik und legale Entsorgung | Illegaler Pfad, Knast |
| Shop (Coins), 1 Job, Offline-Fortschritt, 2x-Zeit | Ads, IAP, Boosts (Interfaces vorbereitet) |
| Speichern/Laden/Backup, DE+EN-UI, Logging, nutzerkonfigurierte Erinnerung | GrowTube, Weedify, Charakter-Editor, Controller |

**Erfolgskriterien MVP ✅:** mindestens ein Basis-Kurs inkl. Prüfung abschließbar + ein Grow vollständig durchspielbar. Speichern/Laden/Offline funktioniert.
**Vor Store-Release ✅:** Beta-Test mit 20 Personen Pflicht.

## 16. Roadmap

M0–M11 = MVP (siehe `MVP-Implementierungsplan.md`). F1–F16 = Features (siehe `Features-Implementierungsplan.md`). Empfohlene Reihenfolge nach dem MVP: F2 (Ads/IAP/Boosts) → F1 (Stecklinge) → F8 (Progression) → F3 (Outdoor) → F7 (Jobs voll) → F4/F5/F6 (Kurse/Seminare) → F10 (GrowTube/Weedify) → F9 (illegaler Pfad) → F11–F16.

## 17. Offene Punkte zur Entscheidung

| # | Frage | Mein Vorschlag |
|---|---|---|
| 1 | Ausrichtung | Querformat (Landscape), Referenz 1920×1080 |
| 2 | MVP nur Samen, Stecklinge in F1? | Ja |
| 3 | Kein versteckter Skill-Multiplikator? | Ja, Skills = Freischaltung + Hilfsmittel |
| 4 | Tageslimit: 5 Videos gesamt für Coins und Boosts? | Ja (so umgesetzt) |
| 5 | Zwei Uhren (Simulation beschleunigt, Alltag echt)? | Ja |
| 6 | Lernen auch während der Arbeitsschicht erlaubt? | Ja |
| 7 | Harvest-Belohnung ohne Geldwert (XP/Sortenbuch/Score)? | Ja |
| 8 | Podcasts: Audiodateien statt TTS? | Zuerst Audiodateien |
| 9 | Illegaler Pfad hinter Compile-Flag, Store-Build zunächst ohne? | Ja |
| 10 | Echte Sortennamen erst nach Prüfung, bis dahin Phantasienamen? | Ja |
| 11 | iOS: Organisations-Account nötig (Apple 5.1.1(ix))? | Vorab klären |
