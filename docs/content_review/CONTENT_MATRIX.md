# CONTENT-01 – Inhaltsmatrix T1, T8 und T9

**Stand:** 29.12.2026  
**Quelle der Struktur:** `game_assets/runtime/data/skill_tree.json` (Schema 1.1.0; Blob 7ddbf84d7e237f9775993b95e46fe3e6fda6be39)  
**Status:** Planungs-/Bestandsmatrix, noch keine fachliche Inhaltsfreigabe.

## Umfang

| Track | Titel | MVP-Kern | Stufen | Units |
|---|---|---:|---:|---:|
| T1 | Erde und Indoor-Bedarf | Ja | 3 | 20 |
| T8 | Genetik, Samen und Stecklinge | Ja | 3 | 17 |
| T9 | Ernte, Trocknung und Lagerung / Curing | Ja | 3 | 18 |
| **Gesamt** | | | **9** | **55** |

Die Matrix umfasst alle drei Stufen (Einsteiger, Standard, Experte) der MVP-Kerntracks T1, T8 und T9. Die Unit-IDs und Titel sind unverändert aus dem Skill-Tree übernommen.

## Prüfungsstruktur

### T1 – Erde und Indoor-Bedarf

| Stufe | Tier | Voraussetzung | Units | Fragen/Versuch | Exam-Pool | Bestehen | Zeit | XP |
|---|---:|---|---:|---:|---:|---:|---:|---:|
| `T1_S1` | 1 – Einsteiger | – | 6 | 10 | 35 | 80% | 5 min | 250 |
| `T1_S2` | 2 – Standard | `T1_S1` | 7 | 12 | 35 | 80% | 6 min | 450 |
| `T1_S3` | 3 – Experte | `T1_S2` | 7 | 12 | 35 | 80% | 6 min | 700 |

### T8 – Genetik, Samen und Stecklinge

| Stufe | Tier | Voraussetzung | Units | Fragen/Versuch | Exam-Pool | Bestehen | Zeit | XP |
|---|---:|---|---:|---:|---:|---:|---:|---:|
| `T8_S1` | 1 – Einsteiger | – | 4 | 10 | 35 | 80% | 5 min | 200 |
| `T8_S2` | 2 – Standard | `T8_S1` | 6 | 12 | 35 | 80% | 6 min | 400 |
| `T8_S3` | 3 – Experte | `T8_S2` | 7 | 12 | 35 | 80% | 6 min | 650 |

### T9 – Ernte, Trocknung und Lagerung / Curing

| Stufe | Tier | Voraussetzung | Units | Fragen/Versuch | Exam-Pool | Bestehen | Zeit | XP |
|---|---:|---|---:|---:|---:|---:|---:|---:|
| `T9_S1` | 1 – Einsteiger | – | 5 | 10 | 35 | 80% | 5 min | 220 |
| `T9_S2` | 2 – Standard | `T9_S1` | 6 | 12 | 35 | 80% | 6 min | 420 |
| `T9_S3` | 3 – Experte | `T9_S2` | 7 | 12 | 35 | 80% | 6 min | 680 |

### Regeln für Unit-Quizpools

Aus `unit_quiz_rules_by_tier`:

| Tier | Fragen pro Versuch | Poolgröße | Bestehensgrenze | Zeitlimit | XP bei Erstbestehen |
|---|---:|---:|---:|---:|---:|
| 1 – Einsteiger | 5 | 20 | 80% | 180 s | 60 |
| 2 – Standard | 5 | 25 | 80% | 180 s | 100 |
| 3 – Experte | 6 | 25 | 80% | 180 s | 150 |

**Abgrenzung:** Der Unit-Quizpool je Kursteil ist nicht der Stufen-Abschlussexam-Pool. Der Skill-Tree definiert die beiden getrennt. Das Review-Template und der Review-Prompt nennen derzeit 20 Fragen je Kursteil; für Tier 2/3 verlangt die Runtime-Konfiguration dagegen 25. Diese Abweichung ist vor der Erstellung der Tier-2/3-Pools mit der zuständigen Daten-/Produktentscheidung zu klären. Die hier ausgewiesenen Sollwerte folgen für die Runtime-Pools dem Skill-Tree; keine Poolgröße wird stillschweigend geändert.

## Unit-Verzeichnis und Sprach-/Fragenstatus

### T1 – Units

| Unit-ID | Stufe / Tier | Thema aus skill_tree.json | Unit-Fragenpool (Soll) | DE | EN | Fragenpool | Quellenvertrag |
|---|---|---|---:|---|---|---|---|
| `T1_E01` | T1_S1 / T1 | Rechtsrahmen KCanG im privaten Eigenanbau | 20 | DE: Entwurf `needsReview` | EN: Entwurf `needsReview` | 20 Fragen: Entwurf `needsReview` | ≥3 Quellen/Teil; ≥2 je Frage |
| `T1_E02` | T1_S1 / T1 | Basis-Setup: Growzelt, Abluft und Geruchsfilterung | 20 | DE: offen | EN: fehlt | Pool: fehlt | ≥3 Quellen/Teil; ≥2 je Frage |
| `T1_E03` | T1_S1 / T1 | Grundprinzipien der LED-Beleuchtung und Lichtzyklen | 20 | DE: offen | EN: fehlt | Pool: fehlt | ≥3 Quellen/Teil; ≥2 je Frage |
| `T1_E04` | T1_S1 / T1 | Pflanzsubstrat, Topfwahl und Keimung auf Erde | 20 | DE: offen | EN: fehlt | Pool: fehlt | ≥3 Quellen/Teil; ≥2 je Frage |
| `T1_E05` | T1_S1 / T1 | Richtig Gießen, Klima-Leitplanken und Basis-Düngung | 20 | DE: offen | EN: fehlt | Pool: fehlt | ≥3 Quellen/Teil; ≥2 je Frage |
| `T1_E06` | T1_S1 / T1 | Vom Blütenansatz bis zur rechtskonformen Basis-Ernte | 20 | DE: offen | EN: fehlt | Pool: fehlt | ≥3 Quellen/Teil; ≥2 je Frage |
| `T1_S01` | T1_S2 / T2 | Substrat-pH, Wasseralkalinität und Säure-Pufferung | 25 | DE: offen | EN: fehlt | Pool: fehlt | ≥3 Quellen/Teil; ≥2 je Frage |
| `T1_S02` | T1_S2 / T2 | EC-Messung, Salzakkumulation und Drain-Management | 25 | DE: offen | EN: fehlt | Pool: fehlt | ≥3 Quellen/Teil; ≥2 je Frage |
| `T1_S03` | T1_S2 / T2 | Sättigungsdampfdruckdefizit (VPD) und Mikroklima-Führung | 25 | DE: offen | EN: fehlt | Pool: fehlt | ≥3 Quellen/Teil; ≥2 je Frage |
| `T1_S04` | T1_S2 / T2 | PPFD, DLI und räumliche Lichtverteilung optimieren | 25 | DE: offen | EN: fehlt | Pool: fehlt | ≥3 Quellen/Teil; ≥2 je Frage |
| `T1_S05` | T1_S2 / T2 | Systematische Diagnose: Echter Mangel vs. Nährstoff-Lockout | 25 | DE: offen | EN: fehlt | Pool: fehlt | ≥3 Quellen/Teil; ≥2 je Frage |
| `T1_S06` | T1_S2 / T2 | Gefäßgeometrie, Wurzelbelüftung und Umtopf-Strategie | 25 | DE: offen | EN: fehlt | Pool: fehlt | ≥3 Quellen/Teil; ≥2 je Frage |
| `T1_S07` | T1_S2 / T2 | AKF-Feuchtephysik und prophylaktische Raumhygiene | 25 | DE: offen | EN: fehlt | Pool: fehlt | ≥3 Quellen/Teil; ≥2 je Frage |
| `T1_X01` | T1_S3 / T3 | Stoffbilanz-Fertigation und phasenabhängige Nährstoff-Allokation | 25 | DE: offen | EN: fehlt | Pool: fehlt | ≥3 Quellen/Teil; ≥2 je Frage |
| `T1_X02` | T1_S3 / T3 | Stickstoff-Formen (NH4+/NO3-), Phosphor-Effizienz und Ionome | 25 | DE: offen | EN: fehlt | Pool: fehlt | ≥3 Quellen/Teil; ≥2 je Frage |
| `T1_X03` | T1_S3 / T3 | Blatttemperatur-Energiebilanz, DIF und Transpirations-Kopplung | 25 | DE: offen | EN: fehlt | Pool: fehlt | ≥3 Quellen/Teil; ≥2 je Frage |
| `T1_X04` | T1_S3 / T3 | Photobiologie am Limit: ePAR, Blau-Anteil und Photoinhibition | 25 | DE: offen | EN: fehlt | Pool: fehlt | ≥3 Quellen/Teil; ≥2 je Frage |
| `T1_X05` | T1_S3 / T3 | Kontrollierter Trocken- und Salzstress: Potenziale und Grenzen | 25 | DE: offen | EN: fehlt | Pool: fehlt | ≥3 Quellen/Teil; ≥2 je Frage |
| `T1_X06` | T1_S3 / T3 | Evidenz-Audit: Flushing und Dunkelphasen vor der Ernte | 25 | DE: offen | EN: fehlt | Pool: fehlt | ≥3 Quellen/Teil; ≥2 je Frage |
| `T1_X07` | T1_S3 / T3 | Energie-, Wasser- und Klimabilanz im geschlossenen Indoor-Anbau | 25 | DE: offen | EN: fehlt | Pool: fehlt | ≥3 Quellen/Teil; ≥2 je Frage |

### T8 – Units

| Unit-ID | Stufe / Tier | Thema aus skill_tree.json | Unit-Fragenpool (Soll) | DE | EN | Fragenpool | Quellenvertrag |
|---|---|---|---:|---|---|---|---|
| `T8_E01` | T8_S1 / T1 | Rechtsstand Saatgut und Stecklinge in Deutschland | 20 | DE: offen | EN: fehlt | Pool: fehlt | ≥3 Quellen/Teil; ≥2 je Frage |
| `T8_E02` | T8_S1 / T1 | Geschlechtsausprägung: Weiblich, männlich, regulär und feminisiert | 20 | DE: offen | EN: fehlt | Pool: fehlt | ≥3 Quellen/Teil; ≥2 je Frage |
| `T8_E03` | T8_S1 / T1 | Photoperiodische vs. Autoflowering-Genetik | 20 | DE: offen | EN: fehlt | Pool: fehlt | ≥3 Quellen/Teil; ≥2 je Frage |
| `T8_E04` | T8_S1 / T1 | Saatgut-Lagerung, Keimphysiologie und frühe Sämlings-Sicherheit | 20 | DE: Teilmaterial in `seeds_genetics.md` zugeordnet; vollständige Unit offen | EN: fehlt | Pool: fehlt | ≥3 Quellen/Teil; ≥2 je Frage |
| `T8_S01` | T8_S2 / T2 | Chemotypen (I-V) statt Indica/Sativa-Mythen | 25 | DE: offen | EN: fehlt | Pool: fehlt | ≥3 Quellen/Teil; ≥2 je Frage |
| `T8_S02` | T8_S2 / T2 | Genetik der Blüteinduktion: Kritische Tageslänge und Autoflower1 | 25 | DE: offen | EN: fehlt | Pool: fehlt | ≥3 Quellen/Teil; ≥2 je Frage |
| `T8_S03` | T8_S2 / T2 | Stecklings-Physiologie und vegetative Bewurzelung | 25 | DE: offen | EN: fehlt | Pool: fehlt | ≥3 Quellen/Teil; ≥2 je Frage |
| `T8_S04` | T8_S2 / T2 | Phänotyp-Streuung, Heterosis (F1) und GxE | 25 | DE: offen | EN: fehlt | Pool: fehlt | ≥3 Quellen/Teil; ≥2 je Frage |
| `T8_S05` | T8_S2 / T2 | Intersexualität (Zwitter): Genetik, Stress und Ertragsfolgen | 25 | DE: offen | EN: fehlt | Pool: fehlt | ≥3 Quellen/Teil; ≥2 je Frage |
| `T8_S06` | T8_S2 / T2 | Agronomische Trait-Selektion: Blütezeit, Stretch und Schimmelresistenz | 25 | DE: offen | EN: fehlt | Pool: fehlt | ≥3 Quellen/Teil; ≥2 je Frage |
| `T8_X01` | T8_S3 / T3 | Populationsgenetik, Inzuchtlinien (IBL) und Backcross | 25 | DE: offen | EN: fehlt | Pool: fehlt | ≥3 Quellen/Teil; ≥2 je Frage |
| `T8_X02` | T8_S3 / T3 | Polyploidie: Diploide (2n), Triploide (3n) und Tetraploide (4n) | 25 | DE: offen | EN: fehlt | Pool: fehlt | ≥3 Quellen/Teil; ≥2 je Frage |
| `T8_X03` | T8_S3 / T3 | Chemische Geschlechtsumkehr (STS) und Feminisierungs-Physiologie | 25 | DE: offen | EN: fehlt | Pool: fehlt | ≥3 Quellen/Teil; ≥2 je Frage |
| `T8_X04` | T8_S3 / T3 | Somatische Mutationen, Mosaizismus und Clonal Decay | 25 | DE: offen | EN: fehlt | Pool: fehlt | ≥3 Quellen/Teil; ≥2 je Frage |
| `T8_X05` | T8_S3 / T3 | Molekulare Marker-Diagnostik (SCAR, SNP/PACE) | 25 | DE: offen | EN: fehlt | Pool: fehlt | ≥3 Quellen/Teil; ≥2 je Frage |
| `T8_X06` | T8_S3 / T3 | Genetische Krankheitsresistenzen und Pathogen-Freiheit (HLVd) | 25 | DE: offen | EN: fehlt | Pool: fehlt | ≥3 Quellen/Teil; ≥2 je Frage |
| `T8_X07` | T8_S3 / T3 | Biochemische Genetik: Trichom-Entwicklung und Biosynthesewege | 25 | DE: offen | EN: fehlt | Pool: fehlt | ≥3 Quellen/Teil; ≥2 je Frage |

### T9 – Units

| Unit-ID | Stufe / Tier | Thema aus skill_tree.json | Unit-Fragenpool (Soll) | DE | EN | Fragenpool | Quellenvertrag |
|---|---|---|---:|---|---|---|---|
| `T9_E01` | T9_S1 / T1 | KCanG-Pflichten bei Ernte, Trockengewicht und Entsorgung | 20 | DE: offen | EN: fehlt | Pool: fehlt | ≥3 Quellen/Teil; ≥2 je Frage |
| `T9_E02` | T9_S1 / T1 | Erntezeitpunkt bestimmen: Blütenreife und Trichom-Inspektion | 20 | DE: offen | EN: fehlt | Pool: fehlt | ≥3 Quellen/Teil; ≥2 je Frage |
| `T9_E03` | T9_S1 / T1 | Sauberes Ernten, Grob-Trimmen und Masseverlust-Kalkulation | 20 | DE: offen | EN: fehlt | Pool: fehlt | ≥3 Quellen/Teil; ≥2 je Frage |
| `T9_E04` | T9_S1 / T1 | Sicheres Trocknen im Dunkeln (Klima und Luftbewegung) | 20 | DE: offen | EN: fehlt | Pool: fehlt | ≥3 Quellen/Teil; ≥2 je Frage |
| `T9_E05` | T9_S1 / T1 | Einstieg in das Curing und sichere Lagerung im Glas | 20 | DE: offen | EN: fehlt | Pool: fehlt | ≥3 Quellen/Teil; ≥2 je Frage |
| `T9_S01` | T9_S2 / T2 | Quantitative Reifekinetik: Masse- vs. Cannabinoid-Verlauf | 25 | DE: offen | EN: fehlt | Pool: fehlt | ≥3 Quellen/Teil; ≥2 je Frage |
| `T9_S02` | T9_S2 / T2 | Nass- vs. Trockentrimmen: Cannabinoid- und Terpen-Zielkonflikte | 25 | DE: offen | EN: fehlt | Pool: fehlt | ≥3 Quellen/Teil; ≥2 je Frage |
| `T9_S03` | T9_S2 / T2 | Trocknungsphysik: Konstante vs. fallende Trocknungsrate | 25 | DE: offen | EN: fehlt | Pool: fehlt | ≥3 Quellen/Teil; ≥2 je Frage |
| `T9_S04` | T9_S2 / T2 | Biochemie des Curings: Chlorophyll-, Stärke- und Zuckerabbau | 25 | DE: offen | EN: fehlt | Pool: fehlt | ≥3 Quellen/Teil; ≥2 je Frage |
| `T9_S05` | T9_S2 / T2 | Zwei-Wege-Feuchtigkeitsregulierung und Gleichgewichtsfeuchte | 25 | DE: offen | EN: fehlt | Pool: fehlt | ≥3 Quellen/Teil; ≥2 je Frage |
| `T9_S06` | T9_S2 / T2 | Lagerfaktoren: Licht, Temperatur und Zerkleinerungsgrad | 25 | DE: offen | EN: fehlt | Pool: fehlt | ≥3 Quellen/Teil; ≥2 je Frage |
| `T9_X01` | T9_S3 / T3 | Wasseraktivität (aw) vs. Feuchtegehalt und Sorptionsisothermen | 25 | DE: offen | EN: fehlt | Pool: fehlt | ≥3 Quellen/Teil; ≥2 je Frage |
| `T9_X02` | T9_S3 / T3 | Mikrobiologische Kontamination, TYM-Schwellen und Hygiene | 25 | DE: offen | EN: fehlt | Pool: fehlt | ≥3 Quellen/Teil; ≥2 je Frage |
| `T9_X03` | T9_S3 / T3 | Terpen-Verflüchtigungskinetik: Monoterpene vs. Sesquiterpene | 25 | DE: offen | EN: fehlt | Pool: fehlt | ≥3 Quellen/Teil; ≥2 je Frage |
| `T9_X04` | T9_S3 / T3 | Reaktionskinetik 1. Ordnung: Decarboxylierung und Oxidation | 25 | DE: offen | EN: fehlt | Pool: fehlt | ≥3 Quellen/Teil; ≥2 je Frage |
| `T9_X05` | T9_S3 / T3 | Fortschrittliche Trocknungstechnologien im Vergleich | 25 | DE: offen | EN: fehlt | Pool: fehlt | ≥3 Quellen/Teil; ≥2 je Frage |
| `T9_X06` | T9_S3 / T3 | Langzeit-Konservierung: Schutzgas (MAP / N2) und Tieftemperatur | 25 | DE: offen | EN: fehlt | Pool: fehlt | ≥3 Quellen/Teil; ≥2 je Frage |
| `T9_X07` | T9_S3 / T3 | Zerstörungsfreie Endpunkt-Kontrolle und Standardisierung | 25 | DE: offen | EN: fehlt | Pool: fehlt | ≥3 Quellen/Teil; ≥2 je Frage |

## Quellhinweis

- `T8_S02` enthält im Skill-Tree-Titel die Zeichenfolge `Autoflower1` (Blob `7ddbf84d7e237f9775993b95e46fe3e6fda6be39`). Die Matrix übernimmt den Quelltext absichtlich unverändert; dies ist als Datenanomalie zu behandeln und nicht redaktionell in der Matrix zu „korrigieren“. Eine Bereinigung gehört in eine separat geprüfte Änderung am Skill-Tree.

## Quellen- und Review-Vertrag

- Mindestens **3 unabhängige, überprüfbare Quellen je Kursteil** gemäß `docs/content_review/README.md` und D-054.
- Mindestens **2 Quellen je Frage** gemäß D-051; jede Frage muss auf konkrete Lerntextabschnitte und die sie tragenden Quellen zurückführbar sein.
- Rechtsaussagen benötigen eine amtliche Primärquelle und ein Prüfdatum. Die gesetzliche Lage darf nicht aus dem statischen `legal_baseline_date` des Skill-Trees als aktuell bestätigt abgeleitet werden.
- Quellen gelten erst als belegt, wenn sie geöffnet und die konkrete Aussage geprüft wurde. Diese Matrix behauptet keine Quellenprüfung und enthält daher noch keine erfundenen Quellen-URLs.
- Jedes Inhaltsartefakt erhält vollständiges Frontmatter gemäß `docs/content_review/part_template.md`; der Status beginnt und bleibt während der Erstellung `needsReview`. Nur eine dokumentierte fachliche/redaktionelle Freigabe durch den Nutzer kann `approved` setzen.

## Bestandsaufnahme (29.12.2026)

- DE-Verzeichnis `game_assets/runtime/content/de/indoor_basics`: `seeds_genetics.md` ist als T8-Quellmaterial eingeordnet. Die primäre Zuordnung ist `T8_E04` (Samenaufbau, Keimphysiologie, Saatgutqualität und Lagerung); Abschnitte zu Genotyp/Phänotyp sind ergänzendes T8-Hintergrundmaterial, keine abgeschlossene `T8_S01`-Unit. Das Dokument behält seine eigene ID und zählt nicht als vollständige Unit.
- EN-Verzeichnis `game_assets/runtime/content/en`: bei der Verzeichnisabfrage nur `.gitkeep`; keine englischen Kursteile nachgewiesen.
- Für die 55 aufgeführten Units wurden in den abgefragten Sprachverzeichnissen keine separaten Unit-Fragenpooldateien nachgewiesen. Vorhandene Stufen-Exam-Konfigurationen im Skill-Tree sind Metadaten, keine ausgearbeiteten Fragen.
- **Planungsstand:** 0/55 eindeutig zugeordnete DE-Units, 0/55 EN-Units und 0/55 vollständige Fragenpools nachgewiesen. Ein DE-Kandidat (seeds_genetics.md) ist zur Zuordnung vorgemerkt, nicht als abgeschlossen gezählt.

## Nächste Produktionsschritte

1. Unit-Dateipfade und IDs verbindlich festlegen; `seeds_genetics.md` fachlich auf T8-Units aufteilen/zuordnen, ohne Inhalte doppelt oder ungeprüft zu übernehmen.
2. Für jede Unit DE und EN mit Frontmatter, Lernzielen, Basiswissen, Vertiefung und mindestens drei geprüften Quellen erstellen; Status jeweils `needsReview`.
3. Je Unit einen Fragenpool mit vier Antwortoptionen, genau einer richtigen Antwort, Erklärung, Schwierigkeit, Abschnittsreferenz und mindestens zwei Quellen pro Frage erstellen.
4. Für jede der neun Stufen-Abschlussprüfungen den im Skill-Tree konfigurierten Pool separat planen und befüllen.
5. Die Diskrepanz 20-vs-25 Fragen je Unit zwischen Review-Vorlage und Runtime-Tierregeln klären, bevor Tier-2/3-Pools als vollständig gelten.

## Quellenprüfung – T1_E01 (29.12.2026)

Erste externe Sichtung für den Rechtsrahmen des privaten Eigenanbaus. Dies ist ein Rechercheprotokoll, kein Lernartefakt und keine Rechtsberatung.

- **Amtliche Primärquelle:** [KCanG, konsolidierte Fassung](https://www.gesetze-im-internet.de/kcang/BJNR06D0B0024.html), abgerufen am 29.12.2026. Die Seite weist als letzte Änderung Artikel 12 Absatz 2 des Gesetzes vom 22.10.2026 aus. Für die spätere Unit sind insbesondere §§ 1–5 sowie §§ 9–10 einzeln gegen den geltenden Wortlaut zu prüfen.
- **Amtliche Erläuterung:** [BMG – Fragen und Antworten zum Cannabisgesetz](https://www.bundesgesundheitsministerium.de/themen/cannabis/faq-cannabisgesetz), abgerufen am 29.12.2026. Die FAQ erläutert unter anderem Alters-/Wohnsitzvoraussetzungen, die Grenze von drei Pflanzen, Schutzmaßnahmen und das Weitergabeverbot.

- **Dritte Quelle geprüft:** [fachanwalt.de – Cannabis-Anbau Lizenz in Deutschland: Wann eine Erlaubnis nötig ist](https://www.fachanwalt.de/magazin/strafrecht/cannabis-anbau-lizenz-deutschland), redaktioneller Fachbeitrag, aktualisiert am 04.12.2026, abgerufen am 29.12.2026. Der Beitrag wurde geöffnet und mit §§ 2, 3, 9, 10 und 34 KCanG abgeglichen. Er bestätigt als unabhängige Sekundärdarstellung insbesondere die Privat-Ausnahme (höchstens drei Pflanzen gleichzeitig zum Eigenkonsum am Wohnsitz/gewöhnlichen Aufenthalt), die 50-g-Grenze im privaten Raum, das Weitergabeverbot und die Sicherungspflicht. Die amtliche Gesetzesfassung bleibt für Rechtsaussagen maßgeblich; der Beitrag ersetzt keine Primärquelle.
- **Zusätzliche Gegenprüfung:** [Land Berlin – FAQ privater Eigenanbau](https://www.berlin.de/lb/drogen-sucht/gesetze/konsumcannabis-gesetz/konsumcannabisgesetz-faq-privater-eigenanbau-1483258.php), abgerufen am 29.12.2026. Landesbehördliche Erläuterung zur Drei-Pflanzen-Grenze, Besitzmenge, Weitergabeverbot und Sicherung. Wegen inhaltlicher Überschneidung mit der BMG-FAQ wird sie als Gegenprüfung, nicht als Ersatz für eine unabhängige dritte Quelle gezählt.
- **Quellenstand:** Für die eng umrissene Rechtsrahmen-Recherche liegen nun eine amtliche Primärquelle und zwei eigenständige Sekundärdarstellungen (BMG und Fachbeitrag) vor. Vor Erstellung des vollständigen Kursteils sind die konkreten Aussagen weiterhin absatzweise zuzuordnen; Änderungen des Gesetzesstands nach dem Abrufdatum erfordern eine erneute Prüfung.
- **Noch offen:** Die konkrete Rechtsaussage je Absatz und jede Frage müssen später mit mindestens zwei geeigneten Quellen belegt werden. Aus dieser Vorprüfung wird weder ein Fragenpool noch ein fertiger DE-/EN-Kursteil abgeleitet.
- **Status:** T1_E01 DE/EN und Fragenpool bleiben offen; kein Inhaltsartefakt wurde erstellt oder freigegeben.

**Nicht Bestandteil dieses Commits:** Ausformulierte Lerntexte, Fragen, Rechtsfreigaben oder Änderungen an `skill_tree.json`.

## Aktualitätsprüfung Rechtsquelle T1_E01 (29.12.2026)

- Die amtliche konsolidierte KCanG-Fassung wurde am 29.12.2026 erneut geöffnet: [Gesetze im Internet – KCanG](https://www.gesetze-im-internet.de/kcang/BJNR06D0B0024.html). Der Seitenkopf weist als letzte Änderung Artikel 12 Absatz 2 des Gesetzes vom 22.10.2026 (BGBl. 2026 I Nr. 318) aus.
- Die aktuelle Fassung von § 2 ist daher vor jeder Formulierung zu Verboten und Ausnahmen maßgeblich; die frühere Quellenprüfung allein reicht nicht als Beleg für den unveränderten Wortlaut. Die aktuelle Einzelnorm wurde ebenfalls geöffnet: [§ 2 KCanG](https://www.gesetze-im-internet.de/kcang/__2.html).
- Als Änderungsnachweis wurde die Synopse zur Änderung vom 28.10.2026 herangezogen: [buzer – Synopse Artikel 12 BPolGMoG](https://www.buzer.de/gesetz/16377/v344239-2026-10-28.htm). Sie weist § 2 als geänderte Vorschrift aus. Die Synopse ist Sekundärquelle; für Lerntext und Rechtsaussagen bleibt ausschließlich der amtliche konsolidierte Gesetzestext maßgeblich.
- Die BMG-Informationsseite zum Cannabisgesetz wurde erneut aufgerufen: [BMG – Cannabisgesetz](https://www.bundesgesundheitsministerium.de/service/gesetze-und-verordnungen/detail/cannabisgesetz). Sie liefert Hintergrund zum Gesetzgebungsverfahren, ersetzt aber nicht die Prüfung der nachträglichen Gesetzesänderung.
- **Redaktionelle Konsequenz:** T1_E01 bleibt offen. Vor Erstellung des Lerntexts müssen die geltenden Fassungen von §§ 2, 3, 4, 9 und 10 einzeln gelesen und jede Aussage mit dem jeweiligen Absatz verknüpft werden. Aus der bloßen Änderungsnotiz wird keine materielle Rechtsfolge abgeleitet. Es wurde kein Lernartefakt und keine Freigabe erzeugt.


## CONTENT-02 – Produktionsstand T1_E01 (29.12.2026)

- DE-Entwurf: `game_assets/runtime/content/de/indoor_basics/t1_e01_legal_framework.md` (`needsReview`).
- EN-Entwurf: `game_assets/runtime/content/en/indoor_basics/t1_e01_legal_framework.md` (`needsReview`).
- Fragenpool: `game_assets/runtime/content/de/indoor_basics/t1_e01_quiz.md` (20 Fragen, je vier Optionen, eine richtige Antwort, Erklärung, Schwierigkeit, Abschnitt und mindestens zwei Quellen; `needsReview`).
- Quellenstand: KCanG-Gesamtfassung und §§ 3, 4, 9, 10 sowie BMG- und Berlin-FAQ am 29.12.2026 geöffnet. Juristische Zweitprüfung ausstehend.
- `seeds_genetics.md` ist als T8_E04-Teilmaterial zugeordnet; es ist keine vollständige T8-Unit.
- Alle Artefakte sind KI-Entwürfe. Es erfolgte keine Freigabe; Status bleibt `needsReview`.
