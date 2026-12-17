# COMPLIANCE.md – Recht, Store-Regeln, Datenschutz, Namen

Stand der Recherche: 2026-12-10 (entspricht `legalStatusDate` in `lib/core/legal/cang_rules.dart`). **Keine Rechtsberatung.** Vor dem Store-Release eine kurze Prüfung durch eine Anwältin/einen Anwalt (IT-/Medienrecht, ggf. Betäubungsmittelrecht) einplanen. Alle Paragrafen-Nummern vor Verwendung am Gesetzestext prüfen.

## 1. Rechtsstand KCanG (virtuelles Deutschland)

Status: Das KCanG wurde zuletzt durch das Gesetz vom 22.10.2026 (BGBl. 2026 I Nr. 318) geändert. Die Besitzgrenzen aus § 3 (25 g außerhalb/50 g am Wohnsitz) und die Drei-Pflanzen-Grenze aus § 9 blieben unverändert; angepasst wurden insbesondere die Bußgeld- und Strafschwellen in §§ 34 und 36. → Regeln nach `lib/core/legal/cang_rules.dart` zentral halten, mit Datum „Stand“. Monatlicher Check, Eintrag in `docs/legal/legal_status.md`.

| Regel | Inhalt (für das Spiel) |
|---|---|
| Alter | Nur Erwachsene ab 18 |
| Besitz unterwegs | bis 25 g getrocknet |
| Besitz am Wohnsitz | bis 50 g getrocknet insgesamt (zählt Blüten und anderes getrocknetes Pflanzenmaterial wie Zuckerblätter) |
| Eigenanbau | bis 3 lebende Pflanzen pro Person am Wohnsitz/gewöhnlichen Aufenthalt (Mutterpflanzen zählen mit) |
| Überschuss | Ernte über der Besitzgrenze darf nicht weitergegeben werden; Überschuss ist zu vernichten |
| Weitergabe | auch unentgeltliche Weitergabe an Dritte ist verboten; Verkauf/Handel erst recht |
| Ordnungswidrigkeit | 25–30 g unterwegs; 50–60 g gesamt; Konsum in Verbotszonen; fehlender Schutz vor Zugriff Dritter (Bußgeld, Rahmen bis 30.000 €, praktisch meist deutlich niedriger) |
| Straftat | über 30 g unterwegs; über 60 g gesamt; mehr als 3 Pflanzen; Weitergabe/Handel; Strafrahmen Grunddelikt: Geldstrafe oder Freiheitsstrafe bis 3 Jahre, bei Qualifikationen höher (am Gesetzestext prüfen) |
| Schutz | Pflanzen und Ernte sind vor Zugriff Dritter, insbesondere Kindern/Jugendlichen, zu schützen (abschließbar) |
| Konsumverbotszonen | u. a. Sichtweite zu Schulen, Kinder-/Jugendeinrichtungen, Spielplätzen, öffentlichen Sportstätten; Fußgängerzonen tagsüber (Details prüfen) |
| Straßenverkehr | THC-Grenzwert 3,5 ng/ml (§ 24a StVG), unabhängig vom KCanG |

**Samen und Stecklinge**
- Samen sind Vermehrungsmaterial und fallen nicht unter den Cannabisbegriff. Einschränkungen gibt es u. a. bei Einfuhr aus Nicht-EU-Ländern und bei Anbauvereinigungen (prüfen). Ingame sitzen alle fiktiven Samenbanken in der EU.
- **Stecklinge sind rechtlich umstritten.** Der BGH unterscheidet: nicht eingepflanzte Stecklinge sind Vermehrungsmaterial, eingepflanzte „Setzlinge“ sind Cannabis (BGH 2 StR 441/24, 3 StR 25/24). Die Quelle rgra.de ist die Position einer Verteidigerkanzlei, in den Kommentaren stehen Gegenbeispiele (Verurteilungen, Beschlagnahmen, Händler stellen Angebote ein). „Kein Risiko“ ist daher zu stark formuliert.
- **Spielregel (verbindlich):** Ein Steckling ist unverwurzelt und ohne Medium Vermehrungsmaterial (zählt nicht zu den 3 Pflanzen). Sobald er in ein Medium gesetzt wird, zählt er als lebende Pflanze (Slot). Dasselbe gilt für Samen: Zählung ab Einpflanzen.
- Lerninhalt/Info-Text für Stecklinge: „Rechtslage umstritten, Stand <Datum>“ plus Hinweis, dass der Kauf im echten Leben Risiken birgt. Kein Versand-Szenario.

## 2. Store-Regeln

**Google Play**
- Verboten sind Apps, die den Verkauf von Marijuana/-Produkten erleichtern, unabhängig von Legalität (Beispiele: Warenkorb zum Bestellen, Abhol-/Lieferorganisation). → Ingame-Shop nur mit virtuellen Gütern für Coins; keine echten Bestelllinks, keine Affiliate-Links, keine Händlerlisten.
- Inhaltliche Linie: Lernspiel/Simulation, keine Verherrlichung, keine Konsumförderung. Store-Texte siehe §6.
- Zielgruppe in der Play Console auf 18+ setzen; IARC-Fragebogen wahrheitsgemäß (Drogenbezug) → ergibt Einstufung ab 18/PEGI 18/USK entsprechend. Data-Safety-Formular und Datenschutzerklärung-URL Pflicht.
- Backup-Plan: Der illegale Pfad ist per Compile-Flag abschaltbar (Store-Build ohne den Pfad, falls das Review ihn beanstandet).

**Google AdMob (Rewarded Ads)**
- Cannabis-/Drogeninhalte sind eine *Restriction* (kein Totalverbot): Anzeigen können laufen, aber mit weniger Bietern, also geringerer Fill-Rate/niedrigerem eCPM. Inhalte, die Anleitungen zum Herstellen/Kaufen/Konsumieren von Freizeitdrogen geben, fallen darunter; edukative Inhalte werden milder behandelt. → **Erlösmodell nicht allein auf Ads bauen**; Ads hinter Interface kapseln; ohne Ads muss das Spiel vollständig funktionieren.
- Sensible Anzeigenkategorien blockieren (Drogen/Supplements, Alkohol, Glücksspiel, Dating, Politik/Religion), maximale Anzeigen-Einstufung begrenzen, Consent über Googles UMP-SDK (EU/EWR). Vor Release Test mit echten Ad-Units (Test-IDs nur Debug).

**Apple (später)**
- 1.4.3: Apps, die den Konsum illegaler Drogen fördern, sind nicht erlaubt; Ausnahmen gibt es nur für lizenzierte Dispensarien. 5.1.1(ix): Apps in „Legal cannabis use“ und anderen stark regulierten Feldern müssen von einer juristischen Person (Organisation) eingereicht werden, nicht von einer Einzelperson. → Für iOS Organisations-Account (z. B. UG/GmbH) einplanen und vorab mit App Review klären (Review-Notes: Lernspiel, kein Verkauf, 18+).

## 3. Datenschutz / DSGVO

- Kein Account, keine Server, keine Analytics. Spielstand lokal; Android Auto Backup sichert ihn ggf. ins Google-Konto des Nutzers (in Datenschutzerklärung erwähnen).
- Mit Ads (Phase F2): Consent über UMP (EU), Werbe-ID, Datenschutzerklärung nennt Google AdMob; Data-Safety-Formular entsprechend ausfüllen.
- Log-Export nur auf Nutzeraktion; keine personenbezogenen Daten in Logs.
- Altersabfrage: nur Bestätigung „Ich bin mindestens 18“ (keine Verifikation, kein Geburtsdatum). Hinweis: Das ist eine Selbstauskunft.
- Pflicht in Deutschland: Impressum (Anbieterkennzeichnung) und Datenschutzerklärung, erreichbar in App und Store-Eintrag.
- Kauf-Hinweise: Käufe über Google Play Billing (Consumables). Beim Deinstallieren gehen Coins ohne Backup verloren; Hinweis in den Einstellungen/IAP-Dialog.

## 4. Namen, Marken, Urheberrecht

- **App-Name/Package:** Kein „Weed“, „420“, „Cannabis“, „Kush“ im App-Namen, Package-Namen oder Icon. Neutral („GrowCrafter Academy“), vor Release Markenrecherche (DPMA/EUIPO).
- **Samenbanken:** ausschließlich fiktive Namen und Logos. **Hardware:** fiktive Hersteller.
- **Echte Sortennamen:** Viele klassische Namen sind frei nutzbar, einige sind Marken (z. B. Gorilla Glue/GG4, Girl Scout Cookies, Zkittlez, Runtz; Liste ist beispielhaft, nicht vollständig). → `game_assets/runtime/data/strains.json` führt pro Sorte `status` (`approved/pending/rejected`) und `reviewNote`. Beim Start nur Sorten, die ohne Bedenken sind; Rest mit Phantasienamen. Personennamen (z. B. Sorten, die nach realen Personen benannt sind) ebenfalls prüfen.
- **Easter Eggs „Weedify“/„GrowTube“:** Parodie-Namen als reiner Bildinhalt sind meist unkritisch, bleiben aber ein Restrisiko (Markenrecht, Store-Review „Impersonation“). Regeln: keine Logos/Farbschemata der Originale, Namen nur im Spiel (nicht in Store-Text, Package, Code-Bezeichnern), zentral austauschbar. Empfehlung: neutrale Arbeitsnamen im Code (`video_platform`, `podcast_player`), Anzeigenamen in `brand_registry.json`.
- **KI-Assets:** Rein KI-generierte Bilder genießen in der Regel keinen Urheberrechtsschutz (kein menschlicher Schöpfer) – nutzbar, aber nicht exklusiv schützbar. Keine Prompts mit Marken, lebenden Künstlern oder Figuren. Nachbearbeitung und Zusammenstellung durch dich erhöhen die Schutzfähigkeit.
- **Fonts, Audio, Musik:** nur Lizenzen, die kommerzielle Nutzung erlauben (OFL, CC0, CC-BY mit Attribution). Lizenzliste [`docs/legal/licenses.md`](licenses.md). Open-Source-Lizenzen der Dependencies prüfen (kein GPL im App-Bundle).

## 5. Wortwahl

**Im Code, in Dateinamen, Asset-IDs, Store-Texten vermeiden:** `sell*`, `vend*`, `deal*`, `dealer`, `trade`, `traffic*`, `price per gram`, `dispensary`, `order weed`, `delivery`, `smoke`, `high`, `stoner`, `420`, `blunt`, `bong` (als Spielobjekt), „Gras kaufen“.
**Bevorzugt:** Anbau, Pflanze, Ernte, Lernspiel, Simulation, Kurs, Prüfung, Weitergabe (als verbotene Handlung), Entsorgung, Konsumcannabisgesetz.
`tool/check.dart` prüft diese Liste für Bezeichner, Dateinamen und Store-Textdateien (nicht für Lerntexte; dort sind rechtliche Begriffe erlaubt, wenn als verboten/strafbar erklärt, Review nötig).

## 6. Store-Listing-Leitplanken

- Beschreibung: „Lernspiel und Anbausimulation nach deutscher Rechtslage (KCanG)“, 18+, Fokus auf Wissen, Pflanzenpflege, Gesetzeskunde.
- Keine Screenshots mit Konsum, Rauch, Joints, Verkaufsszenen. Keine Gesundheits- oder Wirkversprechen. Keine Hinweise auf echte Bezugsquellen.
- Kategorie: Simulation/Bildung (Entscheidung nach Play-Console-Optionen), Altersfreigabe 18+.

## 7. Leitplanken für den illegalen Pfad (Feature F9, hinter Flag)

- Zweck: CanG-Lernen („das ist strafbar, und so läuft es ab“), nicht Gewinn. Keine Preise, keine Mengen-Optimierung, keine Verhandlung, kein Markt, kein wiederholbarer Wirtschaftsloop.
- Konsequenzen realistisch gestaffelt und immer mit Lernfeedback; erster Verstoß selten sanktioniert, Wiederholung erhöht das Risiko.
- Keine Minderjährigen, keine harten Drogen, keine Konsum-Szene.
- Compile-Flag `kEnableIllegalPath`; Store-Build kann ohne den Pfad erscheinen.

## 8. Compliance-Checkliste vor dem Store-Release

- [ ] Rechtsstand aktuell ([`docs/legal/legal_status.md`](legal_status.md)), Datum im Spiel sichtbar
- [ ] Alle Lerninhalte `approved`, Quellenliste vollständig
- [ ] Strain- und Brand-Registry geprüft, keine echten Marken im Spiel
- [ ] Wortlisten-Check grün; Store-Texte nach §6
- [ ] Altersabfrage, Impressum, Datenschutzerklärung, Data-Safety, IARC, Zielgruppe 18+
- [ ] UMP-Consent getestet, Ads abschaltbar, Spiel ohne Ads vollständig spielbar
- [ ] Auto-Backup-Test (Deinstallieren/Neuinstallieren, Gerätewechsel)
- [ ] Beta-Test mit 20 Personen abgeschlossen
- [ ] Kurze anwaltliche Prüfung (Stecklinge, Sortennamen, Store-Texte, illegaler Pfad)
- [ ] iOS: Organisations-Account und Review-Notes (nur falls iOS-Release)

## 9. Offene juristische Fragen

1. Wie genau soll die „vorschriftsmäßige Entsorgung“ des Überschusses im Spiel dargestellt werden? Gesetz verlangt Vernichtung; konkreter Entsorgungsweg ist kommunal unterschiedlich. Vorschlag: unbrauchbar machen, dem Zugriff Dritter entziehen, über Bio-/Restmüll entsorgen, Hinweis „lokale Vorgaben beachten“.
2. Stecklinge im Growshop (Verkaufsszene): als Fiktion unkritisch, im Lerntext aber mit Stand-Datum und Streitstand kennzeichnen.
3. Wird der illegale Pfad im Store-Review beanstandet? → Flag-Strategie, früh mit Internal-Testing-Track prüfen.
