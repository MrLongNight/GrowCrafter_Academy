# Features-Implementierungsplan (nach dem MVP)

Stand 14.12.2026 · Phasen F1–F16 · gleiche Regeln wie im MVP-Plan: Pflichtlektüre aus `agents.md` §2, Goldene Regeln, Definition of Done und verbindlicher Git-Workflow aus `agents.md` §2.1. Ausschließlich direkt auf `main` arbeiten, committen und pushen; keine Branches und keine Pull Requests.

**Status 14.12.2026:** Keine Feature-Phase F1–F16 ist freigegeben oder als begonnen dokumentiert. Die Roadmap bleibt bewusst nachgelagert: Voraussetzung für jede Feature-Phase ist ein vollständig implementierter, CI-grüner und im Beta-Test bestätigter MVP (M0–M11). Der MVP ist zum Stichtag noch nicht abgenommen.
**Empfohlene Reihenfolge:** F2 → F1 → F8 → F3 → F7 → F4 → F5 → F6 → F10 → F9 → F11 → F12 → F13 → F14 → F15 → F16 (F2 früh, damit die Einnahmen-Seite und der Store-Check getestet werden).

Format je Phase: **Ziel**, **Abhängigkeiten**, **Tasks** (Prompts), **Fertig wenn**.

---

## F1 – Stecklinge, Mutterpflanzen und `S02_seedshop`

**Ziel:** Zweite Genetik-Quelle mit anderem Spielgefühl (teurer, schneller, empfindlich, identische Genetik).
**Abhängigkeiten:** M3, M7.

- **F1.1 Steckling-Modell.** Prompt: Erweitere `Plant` um `origin (seed|cutting)`. Stecklinge starten im Wachstumsstadium (ohne Keimung), haben in den ersten 7–10 Sim-Tagen erhöhte Empfindlichkeit (Luftfeuchte hoch, wenig Licht, Welk-Risiko), Wurzelbildung als Zwischenstufe `rooting`. Genetik **identisch** (Phänotyp wird vom Elternteil kopiert, keine Streuung). Rechtsregel: unverwurzelt und ohne Medium zählt nicht zu den 3 Pflanzen, ab Einpflanzen als Pflanze (COMPLIANCE §1). Tests für Slot-Zählung.
- **F1.2 Mutterpflanzen.** Prompt: Mutterpflanze als Pflanze im Slot (zählt zu den 3 Pflanzen). Zustand „Mutter“ (dauerhafte Vegetation, Lichtzyklus 18/6). `takeCuttings(motherId, count)` begrenzt nach Größe/Gesundheit, schwächt die Mutter kurz. Lernhinweis: Slots sind knapp, Entscheidung Ernte vs. Mutter. Tests.
- **F1.3 Klon-Angebot im Shop.** Prompt: Stecklinge im Katalog (`kind: cutting`), kleine stabile Auswahl, selten wechselnd (`ShopRotation` Stecklings-Pool, wöchentlich nur 0–1 Wechsel), eigene Rabattaktionen. Preise über Samen (Config). Kaufen = Steckling im Inventar (zeitlich begrenzt haltbar, z. B. 48 Sim-Stunden, dann eingehen; Lernmoment „Transport/Stress“).
- **F1.4 `S02_seedshop` – Seedshop / Mutterpflanzen-Growraum.** Prompt: Eigene Szene `S02_seedshop` (Seedshop / Mutterpflanzen-Growraum): Der Spieler sieht im Mutterpflanzenraum, wie der Verkäufer die gekauften Klone **frisch abschneidet** (kurze Animation, überspringbar). Assets in ASSETS.md Phase 2. Humorvolle Dialoge.
- **F1.5 Lerninhalt Stecklinge.** Prompt: Content-Abschnitt (Basis + Vertiefung) „Stecklinge und Rechtsstand (Stand-Datum, umstritten)“, Quellen aus COMPLIANCE §1, Review-Pflicht.

**Fertig wenn:** Spieler kauft Klon, sieht Schneide-Szene, zieht ihn auf, erntet; Balancing-Harness zeigt kürzere Dauer, höhere Kosten, niedrigere Keimausfall-Rate.

---

## F2 – Monetarisierung: Ads, Coins-IAP, Boosts

**Ziel:** Einnahmen bei Fairness (Goldene Regeln G7–G9).
**Abhängigkeiten:** M7.1, M2.2. **Vor Start:** COMPLIANCE §2 und §3 lesen, Entscheidung zu Ads-Fallback.

- **F2.1 Service-Interfaces.** Prompt: In `lib/core/services/`: `RewardedAdService`, `PurchaseService`, `ConsentService` (UMP), `AdLimiter` als Interfaces plus Fakes für Tests. Alle Ads/IAP-Aufrufe laufen nur darüber. App muss ohne Ads/IAP vollständig laufen (Fallback: „Werbung derzeit nicht verfügbar“).
- **F2.2 UMP-Consent und AdMob.** Prompt: `google_mobile_ads` einbinden, Consent-Formular (UMP) beim ersten Start in der EU, Einstellungspunkt „Werbe-Einwilligung ändern“. Test-IDs in Debug, echte IDs per `--dart-define`. Max. Anzeigen-Inhaltsstufe begrenzen, sensible Kategorien im AdMob-Dashboard blocken (Dokumentation in `docs/ads_setup.md`). Rewarded only (keine Banner, keine Interstitials, G9).
- **F2.3 Coin-Videos.** Prompt: 1 Video = 10 Coins. `DailyAdLimiter`: **max. 5 Videos/Tag insgesamt** (gemeinsam mit Boost-Videos), Tagesgrenze nach lokaler Mitternacht, persistiert, manipulationsarm (Rückwärtsstellen der Uhr setzt das Limit nicht zurück). UI zeigt Restanzahl. Kein Fill: freundlicher Hinweis, kein Verbrauch des Limits.
- **F2.4 Coins-IAP.** Prompt: Play Billing über `in_app_purchase`; Consumables `coins_400` (1,99 €), `coins_1200` (4,99 €), `coins_3000` (9,99 €). Kauf → Gutschrift → Verbrauch/Acknowledge, Pending-Käufe, Fehler und Abbrüche sauber behandeln, doppelte Gutschrift verhindern (Order-ID im Spielstand). Hinweis im UI, dass Coins im Spielstand liegen (Backup/Export). Test-Käufe über Play-License-Tester.
- **F2.5 Boost-System.** Prompt: `BoostCatalog`: 3x/8 h, 4x/24 h, 6x/24 h, 10x/2 h; 2x bleibt kostenlos (M2.2). Erwerb: 3x = 3 Videos **oder** 0,99 €; 4x = 5 Videos **oder** 1,99 €; 6x = nur 2,99 €; 10x = 2 Videos **oder** 0,99 €. Videos nacheinander ansehen, Fortschritt pro Boost-Kauf gespeichert, zählt zum Tageslimit; wenn das Tageslimit nicht reicht, ist die Video-Option deaktiviert (Hinweis). Boost wirkt **nur auf Zeit** (G8, Test: Boost verändert weder Ertrags- noch Qualitätsformeln). Ein aktiver Boost zur Zeit: Ersetzen nur mit Bestätigung.
- **F2.6 Boost-UX.** Prompt: Vor Aktivierung Vorschau-Dialog („Pflanzen verbrauchen jetzt X-mal schneller Wasser, Boost läuft auch offline weiter“), jederzeit „Boost beenden“. Laufzeit im HUD (reale Restzeit). **Keine Karenzzeit.**
- **F2.7 Tests und Missbrauchsschutz.** Prompt: Tests für Limiter, Doppelkauf, Segmentierung Offline+Boost, „Coins können Boost nicht bezahlen“, „Boost verändert nur Zeit“. Lokale Manipulationen werden akzeptiert (kein Server), aber Plausibilitätsprüfungen loggen.

**Fertig wenn:** Alle Kauf-/Video-Flows mit Test-IDs auf echtem Gerät laufen; Spiel ohne Ads/IAP vollständig spielbar.

---

## F3 – Outdoor (Balkon/Garten, Wetter, Saison)

**Ziel:** Outdoor Basics als zweiter paralleler Basis-Kurs und Anbau draußen.
**Abhängigkeiten:** M3, M5, M9.

- **F3.1 Standort-Modell.** Prompt: Neue Wohnungs-Erweiterung „Balkon/Garten“ (am Wohnsitz, CanG). Standortparameter: Sonnenstunden, Ausrichtung, Sichtschutz, Wind, Zugriffsschutz (Zaun/Schloss/Sichtbarkeit), Boden vs. Pflanzsack. Lernhinweis: Pflanzen am Wohnsitz, Schutz vor Zugriff Dritter.
- **F3.2 Wetter- und Saisonmodell.** Prompt: Seed-basierter Wettergenerator auf der **SimClock** (Saison = Sim-Datum): Temperatur, Regen, Wind, Frost, Hitze, Hagel, Tageslänge (Deutschland, feste Breite ca. 51°N). Natürlicher Lichtzyklus steuert Photoperiode (Photoperiodische Sorten blühen im Spätsommer; Autos unabhängig). Pflanzzeitfenster, Frostrisiko, Schimmel bei Dauerregen, Schädlinge (Vorbereitung für F13).
- **F3.3 Outdoor-Pflege und Equipment.** Prompt: Outdoor-Aktionen (gießen mit Schlauch/Gießkanne, düngen, Windschutz, Regenschutz, Pflanzsack/Beet). Neue Shop-Kategorien nach Mapping (siehe F3.4), Preise TBD.
- **F3.4 Outdoor Basics Kurs.** Prompt: 7 Kursteile (Seeds & Genetics Outdoor/Standortwahl; Erde & Töpfe (Beet/Pflanzsack); Sonnenlicht (Ausrichtung, Beschattung); Klima/Wetter (Saison, Frost, Regen); Gießen (draußen); Düngen (organisch/Basis); Ernte (Erntefenster, Trocknung draußen vs. drinnen)) mit **nur Grundlegendem**, Vertiefung optional; Prüfungen wie MVP; Mapping Kursteil → Shop-Kategorie als neue `course_unlock_map`-Einträge (z. B. Teil 3 → `standort_schutz`, Teil 4 → `wetterschutz`, Teil 5 → `bewaesserung_outdoor`, andere auf bestehende Kategorien). Abschlussprüfung schaltet ebenfalls Grow-Modus (Outdoor) frei; Folgekurse (Living Soil/Steinwolle/Hydro) bei Abschluss eines Basis-Kurses.
- **F3.5 UI/Szenen.** Prompt: Szene `S08_balkon` (Balkon, 2. OG) mit Wettereffekten (Regen, Sonne, Nacht), Wetter-HUD, Pflanzen im Freien; Assets ASSETS.md Phase 2.

**Fertig wenn:** Outdoor-Grow vollständig (Saat im Frühling → Ernte im Herbst) in der Harness-Simulation und spielbar; Wetterereignisse lösen Lerninfos aus.

---

## F4 – Fortgeschrittene und Experten-Kurse, Tier-Equipment, pH/EC/VPD

**Ziel:** Tieferes Wissen, besseres Equipment, genauere Messwerte.
**Abhängigkeiten:** M5, M7, F3 (für Outdoor-Varianten).

- **F4.1 Messgrößen pH, EC, VPD.** Prompt: Erweitere Substrat-/Wassermodell um pH (Aufnahme von Nährstoffen hängt vom pH-Bereich ab), EC (Salzgehalt/Nährstoffstärke), VPD (aus Temperatur, Luftfeuchte, Blatttemperatur). Sichtbar erst ab mittlerem Skill-Level (freigeschaltet durch Fortgeschrittenen-Kurs). Messgeräte als Equipment (pH-Pen, EC-Meter, Blatt-Thermometer) mit Messfehlern/Kalibrierung.
- **F4.2 Equipment-Tiers.** Prompt: `tier: basic|advanced|pro` in Katalog; Leistungsunterschiede (LED-Effizienz/Lichtverteilung, leisere/regelbare Lüfter, Regelung per Thermostat/Hygrostat, bessere Töpfe). Fortgeschrittene Kurse (Indoor/Outdoor, gleiche 7 Teile, tieferes Wissen) schalten Tier-2-Kategorien frei, Experten-Kurse Tier-3. Keine Käufe von Freischaltungen (G9).
- **F4.3 Kursinhalte Fortgeschritten.** Prompt: 7 Kursteile Indoor/Outdoor je mit Basiswissen + Vertiefung; Prüfungen; Pool je Teil ≥ 20 Fragen; Freischaltungsmapping. Review-Prozess wie M6.
- **F4.4 Experten-Kurse.** Prompt: Experten-Inhalte (z. B. Klimaregelung, Trocknung/Curing-Feinheiten, Phänotyp-Selektion, Stressmanagement), Prüfungen, Profi-Equipment.
- **F4.5 Balancing.** Prompt: Harness erweitern (Tier-Vergleich, Ertrag/Qualität pro Tier und Skill der Strategie). Überschuss > 50 g wird bei guter Pflege mit Tier-2/3 üblich (Lernziel CanG).

**Fertig wenn:** pH/EC/VPD sichtbar und wirksam; Tier-Equipment verändert Ergebnisse plausibel; Kurse freigeschaltet über Wissen.

---

## F5 – Medien-Kurse: Living Soil, Steinwolle, Hydro

**Ziel:** Weitere Anbaumedien als eigene Basis-Kurse.
**Abhängigkeiten:** F4 (pH/EC), M3.

- **F5.1 Substratmodelle.** Prompt: `Substrate`-Strategie: Erde (MVP), Living Soil (Bodenleben, weniger Düngung, Wasser-/Mikrobiologie, Erweiterung durch Mulch/Kompost), Steinwolle (inert, pH/EC-Management Pflicht, Vorbereitung/Einweichen), Hydro (Nährlösung, Reservoir-Temperatur, Sauerstoff, Pumpenausfall). Unterschiedliche Fehlerbilder/Risiken.
- **F5.2 Kurse.** Prompt: 3 Basis-Kurse (je 7 Teile, nur Grundlegendes, Vertiefung optional) mit Prüfungen. Freigeschaltet nach Abschluss eines beliebigen Basis-Kurses (Indoor/Outdoor). Schalten jeweils ihre Equipment-Kategorien frei (z. B. Living-Soil-Mischungen, Steinwolle-Würfel, Hydro-Systeme).
- **F5.3 Geschlechtsbestimmung/Regular.** Prompt: Regular-Samen liefern männliche Pflanzen (Erkennung in Vorblüte, Aussortieren, Lernmoment „Bestäubung = Samen statt Ertrag“). Aufnahme in Lerninhalt Genetik und Diagnose.

**Fertig wenn:** Jedes Medium spielbar, mit eigener Risikoliste und Lernempfehlung.

---

## F6 – Seminare und Grow-Controller

**Ziel:** Freiwillige Spezialisierung.
**Abhängigkeiten:** F4, M5.

- **F6.1 Seminar-System.** Prompt: `Course.type = seminar`, einzeln wählbar, jedes schaltet **eine** Produktkategorie bzw. Technik frei: Softbags, automatische Bewässerung, Grow-Controller; Techniken SOG, Scrogging (Lern- und Spielmechanik: Pflanzenzahl/Netz/Training). Prüfung je Seminar.
- **F6.2 Techniken.** Prompt: Trainingstechniken (LST, Topping, SOG, Scrog) als Spieleraktionen mit realistischen Effekten (Höhe, Lichtnutzung, Stress). Beachte 3-Pflanzen-Limit (Scrog/SOG laufen im Rahmen).
- **F6.3 Automatische Bewässerung.** Prompt: Equipment, das nach Regeln gießt (Sensor/Timer), mit Fehlerfällen (Pumpenausfall, Verstopfung).
- **F6.4 Grow-Controller.** Prompt: Item erst **nach dem Seminar „Grow-Controller“** kaufbar. Basis-Controller: steuert Lüfter/Licht/Klima nach Regeln (Core: `RuleEngine`), zeigt Werte. High-End-Controller: Ereignis-Benachrichtigungen (z. B. Temperatur außerhalb Bereich), **nur als gekauftes Item**, vom Spieler konfigurierbar (G11). Lokale Benachrichtigungen mit Schwellwerten, standardmäßig aus.

**Fertig wenn:** Seminare freischalten Kategorien; Controller funktioniert und benachrichtigt nur nach Spieler-Konfiguration.

---

## F7 – Jobs (vollständig)

**Ziel:** Mehrere Jobs mit eigener Szene und Alltagsintegration.
**Abhängigkeiten:** M2.4, M7.5, M9.5.

- **F7.1 Job-Katalog.** Prompt: 4–5 einfache Jobs (z. B. Lager früh, Büro normal, Verkauf spät, Fahrdienst, Nachtschicht), jeweils Zeitfenster (8 h werktags, lokale Zeitzone), Lohn pro Schicht (Config); MVP-Standort ist `S10_job_lager`, eigene Szene/Animation, Dialogzeilen (humorvoll).
- **F7.2 Jobwechsel.** Prompt: Wechsel jederzeit möglich; **während der Arbeitszeit** führt er zu **reduziertem Lohn** (Default 50 %) und einer **Sperre für den vorherigen Job** (Default 48 h, TBD); UI zeigt Folgen vorher. Wechsel außerhalb der Arbeitszeit ohne Strafe.
- **F7.3 Jobwahl als Zeitsteuerung.** Prompt: Jobwahl-UI zeigt Zeitfenster neben deiner Tageszeit („Dein Charakter ist 06–14 Uhr weg“), damit man die Arbeit an den eigenen Alltag anpasst.
- **F7.4 Karrierestufen (optional).** Prompt: Beförderungen durch XP/Anwesenheit (kein Pay-to-Win), kleine Lohnerhöhung.

**Fertig wenn:** Wechselregeln getestet (inkl. Mitternachtsschichten, Wochenenden, Zeitzonenwechsel).

---

## F8 – Progression: XP, Rang, Sortenbuch, Erfolge, Dialoge, Easter Eggs

**Ziel:** Motivation und Wiederspielwert (siehe ANFORDERUNGEN §10).
**Abhängigkeiten:** M4, M5.

- **F8.1 XP und Rang.** Prompt: `Progress {xp, rank}`; XP-Quellen: Kursteil, Prüfung, fehlerfreie Phase, Ernte-Score, korrekte Diagnose, gefundene Lern-Easter-Eggs. Ränge Keimling … Head of Grow (Schwellen in Config). XP geben keine spielstarken Boni (nur Titel, Deko, Kleidung, Dialoge, Job-Stufen).
- **F8.2 Sortenbuch.** Prompt: Sammlung je Sorte/Phänotyp: Karte (Sprite, Eckdaten, bestes Ergebnis, Sterne), Fortschritt „x/y Sorten“, Filter nach Typ/Preisklasse. Neue Karte beim ersten Ernten, Aufwertung bei Bestleistung.
- **F8.3 Erfolge.** Prompt: 30–50 Erfolge (z. B. „Erste Ernte“, „Score 90+“, „Überschuss korrekt entsorgt“, „Schimmel rechtzeitig erkannt“, „Ohne Dünger geerntet“), einmalige Coin-Prämie, nicht farmbar.
- **F8.4 Meisterstücke und Aufträge.** Prompt: Persönliche Bestleistungen pro Sorte; optionale „Grow-Aufträge“ (z. B. 60 g mit Basis-Setup) mit XP.
- **F8.5 Dialog-System.** Prompt: JSON-basiertes Dialog-/Monolog-System (`assets/content/<lang>/dialogs/*.json`), Auslöser (Ereignis, Zustand, Zeit), Bedingungen, Wahrscheinlichkeiten, Wiederholungsschutz. Humor, Mini-Lernfakten, Charaktere (Spieler, Shop-Verkäufer, Job-Kollegen). Keine Marken.
- **F8.6 Easter Eggs mit Lerneffekt.** Prompt: Interaktive Objekte (Poster, Bücher, Pflanzen-Stickers), die „echtes Wissen“ liefern (kurze Lernfakten, Quelle), Sammelbuch der gefundenen Eggs; Parodien nur laut `brand_registry.json` (COMPLIANCE §4).

**Fertig wenn:** Neue Spieler sehen Fortschritt in jeder Sitzung; Sortenbuch füllt sich; Dialoge variieren.

---

## F9 – Illegaler Pfad und Konsequenzen (Feature-Flag)

**Ziel:** CanG-Wissen durch Entscheidungen mit Konsequenzen. **Compile-Flag `kEnableIllegalPath`, Default aus.**
**Abhängigkeiten:** M4.4, F7. **Vor Start:** COMPLIANCE §7 lesen.

- **F9.1 Entscheidungsmoment.** Prompt: Nach der Ernte mit Überschuss > 50 g bietet das Spiel zwei Wege: `disposeSurplus()` (legal) oder `giveAwaySurplus()` (illegal, nur wenn Flag an). Die Funktion ist **abstrakt**: kein Menü mit Mengen/Preisen, keine Verhandlung, kein Markt; eine knappe Szene im „kleinen Freundeskreis“. Wenn überhaupt eine Gegenleistung vorkommt: ein fester, kleiner, erzählerischer Betrag ohne Preis-pro-Gramm. Keine Minderjährigen.
- **F9.2 Risikomodell.** Prompt: `Attention (0–100)`: Aufmerksamkeit steigt je Handlung (Überschuss-Besitz > 60 g, Weitergabe, > 3 Pflanzen, Wiederholung), sinkt langsam über Sim-/Realzeit. Erwischt-Chance aus Attention × Vergehens-Gewicht, mit Pech beim ersten Mal möglich, sonst selten oder gar nicht. Nach „Erwischt“: Beobachtungsphase (z. B. 30 Tage) mit erhöhtem Risiko, Rückfälle werden härter. Alle Parameter in `risk_config.dart`, Defaults in DECISIONS.
- **F9.3 Konsequenzen.** Prompt: Stufen (1) Bußgeld/Ordnungswidrigkeit, (2) Strafbefehl/Geldstrafe + Einziehung des Überschusses, (3) Wiederholung/mehrere Verstöße: Equipment-Einziehung, Pflanzen vernichtet, Bewährung, (4) **Haft nur bei schweren/wiederholten Fällen** (z. B. deutlich zu viele Pflanzen + Weitergabe, Rückfall in Bewährung): Zeitsprung, alle Pflanzen sterben, Skills bleiben, ein Knastjob liefert etwas Coins für Starter-Ausrüstung. Fehlen Coins für die Geldstrafe: Verkauf von Equipment mit Verlust. **Kein Game Over**. Jede Konsequenz zeigt Lerntext (Rechtsgrundlage, Stand-Datum).
- **F9.4 Szenen.** Prompt: Kurze Szenen (Gespräch, Kontrolle, Anwaltsgespräch, Knast-Zeitsprung) mit Humor, ohne Verherrlichung und ohne Konsum-Darstellung.
- **F9.5 Store-Strategie.** Prompt: Zwei Build-Flavors (`store` ohne illegalen Pfad, `full` mit). Tests stellen sicher, dass im `store`-Flavor keine Klassen/Assets/Strings des Pfads gebundelt sind (Check in `tool/check.dart`).

**Fertig wenn:** Pfad abschaltbar; Konsequenzen balanciert (Harness mit Strategien „ehrlich“, „einmal riskiert“, „Wiederholungstäter“).

---

## F10 – GrowTube (Video), Weedify (Podcast), Audio

**Ziel:** Alternative Lernformate mit gleichem Inhalt.
**Abhängigkeiten:** M5, M6.

- **F10.1 Medienmodell.** Prompt: Jeder Kursteil/jedes Seminar erhält `MediaVariants {text, video?, audio?}` mit identischem Inhalt (`contentHash`). Lernfortschritt zählt unabhängig vom Format gleich (Prüfungsvoraussetzung wie im Reader).
- **F10.2 Fiktive Videoplattform.** Prompt: Ingame-Tablet mit simplem POV-Video-Browser (Liste, Player, Untertitel). Name über `brand_registry.json` (Arbeitsname, austauschbar), keine Original-Logos/Farben. Videos vorab KI-generiert (Pipeline in `docs/media_pipeline.md`: Skript aus dem Kurstext → Sprecher-Audio → Bildmaterial → Zusammenschnitt → Review). Wiedergabe `video_player` offline. **Größe beachten:** Play Asset Delivery/On-Demand-Pakete.
- **F10.3 Podcast-Player.** Prompt: Audio-Player (`just_audio` oder gleichwertig) mit Kapiteln, Wiedergabegeschwindigkeit, Hintergrundwiedergabe. **Entscheidung ❓ TTS vs. fertige Audiodateien:** Standard = vorab erzeugte Audiodateien (konstante Qualität, offline). Falls On-Device-TTS: Qualität/Sprachpakete testen und Gründe in DECISIONS. Skripte: Kurstext für das Hören umformuliert (Absätze kürzer, keine Tabellen/Listen).
- **F10.4 Qualitätssicherung.** Prompt: Review-Check: Audio/Video = Text (Faktencheck-Stempel `approved`), Untertitel DE/EN, Lautstärke normalisiert, keine Marken/Konsumdarstellung.

**Fertig wenn:** Ein kompletter Kurs in drei Formaten verfügbar; Fortschritt zählt einheitlich.

---

## F11 – Charakter-Editor und Animationen

**Abhängigkeiten:** M9.3, ASSETS.md.

- **F11.1 Voller Editor.** Prompt: Anpassung von Körper (Hautton), Haare (Stile, Farben), Gesicht, Kleidung (Oberteil, Hose, Schuhe, Accessoires), Vorschau mit Animation. Freischaltbare Kleidung (Rang/Erfolge/Shop gegen Coins, rein kosmetisch).
- **F11.2 Mehr Animationen.** Prompt: Zusätzliche Aktionen (Gießen, Ernten, Lesen am Tablet, Putzen, Jubeln, Frust), Job-spezifische Animationen. Nutzt das Teile-Puppen-System aus ASSETS.md.

**Fertig wenn:** Aussehen wird gespeichert und konsistent in allen Szenen gezeigt.

---

## F12 – Baumarkt und Lernszene „Besitz unterwegs“

- **F12.1 Baumarkt-Szene.** Prompt: Zutaten für Living Soil (Kompost, Wurmhumus, Perlite, Mulch, Gesteinsmehl), Zubehör (Töpfe, Schläuche, Pflanzsäcke), Auswahl im Katalog, Kategorie-Gating über Kurse (F5). Eigene Angebote/Rabatte.
- **F12.2 Lernszene `S09_stadtpark` – Stadtpark (Spaziergang/Park).** Prompt: Statt Joint-Szene: Spaziergang im Stadtpark als Lernszene zu **Besitz unterwegs (25 g)** und **Konsumverbotszonen** (Sichtweite zu Schulen, Spielplätzen, Sportstätten; Fußgängerzonen tagsüber). Quiz-/Entscheidungsfragen (z. B. „Wo darf ich was dabei haben?“). **Kein Konsum-Gameplay.** Humorvolle NPC-Dialoge. Rechtsstand mit Datum.

---

## F13 – Ereignisse, Schädlinge, Betriebskosten, Compliance-Ereignisse

- **F13.1 Schädlinge und Krankheiten.** Prompt: Trauermücken, Spinnmilben, Thripse, Mehltau, Botrytis etc. mit realistischen Auslösern (Zukäufe, Feuchtigkeit, Wärme), Symptomen (Diagnose) und Gegenmaßnahmen (Hygiene, Nützlinge, Umgebungsanpassung). Lerninhalte verknüpfen.
- **F13.2 Zufallsereignisse.** Prompt: Stromausfall, Hitzewelle, Wasserleck, Lüfterdefekt, Nachbar-Geruch (AKF-Relevanz). Seed-basiert, fair (kein Pay-to-Win-Schutz), mit Lernfeedback.
- **F13.3 Betriebskosten.** Prompt: Stromkosten (Watt × Zeit × Preis), Wasser, Verbrauchsmaterial; abbildung im Journal; kein Echtgeld-Bezug.
- **F13.4 Schutz vor Zugriff Dritter.** Prompt: Besuch/Mitbewohner-Ereignisse; Aufbewahrung ohne abschließbare Box/ohne Zeltschloss kann zu Ordnungswidrigkeit führen (Lerntext, kleines Bußgeld), mit Hinweis auf die Gesetzeslage. Nur im Rahmen des Flag-Konzepts (kein illegaler Pfad nötig).

---

## F14 – Endziel: Head of Grow

- **F14.1 Voraussetzungen.** Prompt: Bedingung „alle Skills vollständig“ (alle Basis-/Fortgeschrittenen-/Experten-Kurse, gewünschte Seminare) und Rang. Dann Angebotsbrief eines (fiktiven) Herstellers von medizinischem Cannabis.
- **F14.2 Entscheidung und Endszene.** Prompt: Annehmen → Endszene (professionelle Anlage, tausende Pflanzen, Charakter grinsend, kurze Abspann-Texte mit Lernrückblick); Ablehnen → Weiterspielen mit Titel „Head of Grow (abgelehnt)“. Spielstand bleibt erhalten, Endszene wiederholbar.
- **F14.3 Credits/Statistiken.** Prompt: Statistik (Spielzeit, Ernten, Sterne, Lernfortschritt, Sortenbuch), Credits mit Asset-/Lizenzquellen.

---

## F15 – Lokalisierung und weitere Sprachen

- **F15.1 EN-Inhalte.** Prompt: KI-Übersetzung aller `approved` Lerninhalte DE → EN, Review durch Muttersprachler/Fachperson, Terminologie-Glossar (`docs/glossary_de_en.md`), Rechtshinweise nur im Kontext „virtuelles Deutschland“ (kein Rechtsvergleich). Validator stellt Gleichstand der Strukturen sicher.
- **F15.2 Weitere Sprachen.** Prompt: Prozess für zusätzliche Sprachen (ARB + Content), Prüf-Checkliste; keine Länderrechts-Varianten.

---

## F16 – Store-Release, iOS-Port, Live-Betrieb

- **F16.1 Store-Release Android.** Prompt: Play-Console-Einträge (Beschreibung nach COMPLIANCE §6, Screenshots ohne Konsum/Verkauf, Zielgruppe 18+, IARC, Data-Safety, Datenschutzerklärung, Impressum), Release-Build (R8, Signing), Staged Rollout, Crash-Monitoring nur über Play Console (kein Drittanbieter-SDK).
- **F16.2 iOS-Port.** Prompt: Prüfe vorab Apple 1.4.3 und 5.1.1(ix) (COMPLIANCE §2). Organisations-Account (juristische Person) einplanen, Review-Notes vorbereiten (Lernspiel, kein Verkauf, 18+). Plattform-spezifisches: Local Notifications, IAP (StoreKit), Dateipfade, Backup (iCloud-Regeln), UMP/ATT-Hinweise. Kein Release ohne Freigabe des Betreibers.
- **F16.3 Rechtsstand-Updates.** Prompt: Monatlicher Check des KCanG (Evaluation bis 2028); bei Änderungen: `legal_status.md` aktualisieren, `cang_rules.dart` anpassen, betroffene Lerninhalte markieren (`needsReview`), In-App-Hinweis „Rechtsstand aktualisiert“, Update-Release.
- **F16.4 Live-Betrieb.** Prompt: Feedback-Prozess (Mail/Formular), Bug-Triage, Changelog, kleine Content-Updates (Rotation/Events) ohne Server (Content-Pakete in Updates).
