# MVP-Implementierungsplan (v4 – Zentrale Steuerung der fünf Fach-Chats)
**Stand: 18.12.2026 · Status: Verbindliche Ausführungs- und Reporting-Steuerung für WS1–WS5**
> **MVP-Ziel (Release 1.0): Ein begehbarer 2D-Adult-Comic-Life-Sim im 16:9-Querformat: MVP-Kerntracks (T1, T8, T9 aus skill_tree.json) abschließbar, ein vollständiger Indoor-Grow (Keimung bis Curing) direkt an Zelt/Pflanze inkl. Vollbild-S01_growshop und S02_seedshop (Saatgut) spielbar, hardwareabhängige Smart-Controller-Alarme, KCanG-Entsorgung in S10_entsorgung, Speichern/Laden/Offline.**

## 1. Verbindliche Architektur- & Prozessentscheidungen
| Thema | Verbindliche Festlegung |
| --- | --- |
| Datenmodell (exklusiv) | Es wird ausschließlich das große Datenmodell genutzt: game_assets/runtime/data/skill_tree.json (1.1.0), game_assets/runtime/data/growshop_catalog.json (1.0.0, S01_growshop) und game_assets/runtime/data/seedshop_catalog.json (1.1.0, S02_seedshop). Die alten MVP-Altdateien (catalog.json, course_unlock_map.json, altes strains.json) sind abgelöst. |
| MVP-Zuschnitt (v1.0) | Aktiv im MVP sind die als is_mvp_core: true markierten Kerntracks T1 (Erde & Indoor), T8 (Genetik, Samen & Stecklinge) und T9 (Ernte, Trocknung & Curing) sowie S01_growshop und S02_seedshop (nur Saatgut; die 15 Klone bleiben gemäß DMI-ADR-05 bis F1 + Legal-Review deaktiviert). Tracks T2–T7 und die 8 Seminare (SEM_01–SEM_08) bleiben im Schema vorbereitet für v1.1+. |
| Visual- & Audio-MVP | Kanonische IDs gemäß docs/assets/SCENE_REGISTRY.md: S01_growshop, S02_seedshop, S03_wohnzimmer, S04_schlafzimmer_growzelt, S09_job_lager, S10_entsorgung + Pflanzenkörper-Sprites + 1 MVP-Charakter + P0-Interaktions-SFX. Übrige Szenen (S05–S08) folgen in v1.1. |
| Game-First 2D-Spielwelt (Welle G) | Begehbare 16:9-Szenen mit Tap-to-Walk (Point-&-Click) statt Material-3-Statistik-Dashboard als Hauptscreen. 1 fester MVP-Charakter (Datenmodell characterId für spätere Auswahl vorbereitet). Wer wissen will, wie es den Pflanzen geht, muss ins Spiel und ans Growzelt gehen – sofern kein Funksensor/Controller verbaut ist. |
| Ausrichtung (D-023-Präzisierung) | App startet und läuft durchgehend im 16:9-Querformat + Vollbild, außer in der schriftlichen eBook-POV (AcademyScreen-Lesemodus): nur dort wird Hochformat/Drehen erlaubt und beim Verlassen sofort wieder auf Querformat gesperrt. |
| Hardware-abhängige Smart-Controller-Alarme | Kein Fernwissen ohne Hardware: Ohne Funksensor/Controller keine Fern-Pflanzenwerte und keine Klima-/Pflanzen-Pushs (met_t1_01/met_t1_02 nur lokal im geöffneten Zelt ablesbar). Produktabhängige Erweiterung: met_t1_03 (Temp/rH-Funk + Alarme), sem01_01/sem01_02 (+ VPD/Lüfter/Licht), met_t2_04/met_t3_02/sem01_03/sem06_03/ha_t3_02 (+ Substratfeuchte, pH/EC, Blatt-Temp, CO₂/Strom). Im In-Game-Handy („GrowLink“) wählt und konfiguriert der Spieler Kanäle, Min/Max-Schwellwerte und Ruhezeiten individuell (optionaler manueller Wecker bleibt). |
| 2D-Adult-Comic-/Cartoon-UI überall | Einheitliches Comic-Designsystem (lib/ui/comic/) gemäß docs/assets/ASSET_SPEC.md (#3B2A20 Tusche-Outlines, harte Cel-Schatten, warmes Papier-Beige #F2D9B3/#FFF5E1, Holz #B67B4B, Grün #5FAE4B, WCAG AA) vom Hauptmenü über Age-Gate/Einstellungen bis zu Tablet, Handy, Shop und Notizbuch. |
| Content- & Bild-Quelle | Gemini liefert sämtliche Kursinhalte, Fragenpools sowie sämtliche neuen Bild-Assets (Import via GitHub Action ASSETS · Process One Scene). Game Asset Studio / NebulaCafe ist abgekündigt; Altbestände unter game_assets/archive/old_assets/ bleiben ungenutzt. |
| Lokale Vorab-Checks | Antigravity führt dart format, flutter analyze --no-fatal-infos, flutter test --coverage, tool/check_coverage.py, tool/check.dart, Audio-SHA-256-Check und Python-Tests lokal in der VM vor jedem Push aus (D-014-Update). GitHub Actions auf main bleibt verbindlicher End- & APK-Nachweis. |
| Git-Workflow | Weiterhin direkt auf main, kleine logische Commits nach Schema [<Welle/Akteur>] <TaskID>: <kurz was> (z. B. [W0] W0.2: CI requirements fixen, [GPT] GPT-G1: Smart-Controller-Engine). |

## 2. Technische Basis & Schutzregeln
Der vorhandene Projektstand ist Arbeitsgrundlage, kein pauschaler Fertig- oder QA-Nachweis. Vor Änderungen liest jeder Workstream den aktuellen Code, die zugehörigen Specs und Tests im eigenen Bereich. Bestehende freigegebene Assets, funktionierende Systeme und fremde Workstream-Dateien bleiben unangetastet.

Verbindliche Leitplanken:
- Direkt auf `main`, keine Pull Requests. Kleine, logisch getrennte Commits.
- Keine Änderung außerhalb der unten definierten Ownership ohne vorherige Abstimmung mit der zentralen Koordination.
- Keine Datei- oder Workflow-Änderung nur zur Umgehung eines Fehlers. Ursache anhand des konkreten Logs/Artefakts feststellen.
- Kein identischer Retry nach einem Fehler. Erst Fehlerstelle und Ursache benennen, dann kleinste Korrektur und gezielter Einzeltest.
- Vorhanden, importiert, technisch getestet, integriert und vom Nutzer visuell/auditiv freigegeben s## 3. Rollenabgrenzung & Verantwortlichkeit
| Rolle | Verantwortung | Darf nicht |
| --- | --- | --- |
| Zentrale Koordination (dieser Chat) | Hält diesen Plan und die Master-Liste aktuell, prüft Workstream-Berichte, löst Scope-Konflikte, priorisiert Abhängigkeiten und verfolgt Nachweise. | Keine stillschweigende Änderung fremder Workstream-Dateien oder Selbstfreigabe. |
| WS1 Character Animation | C01-Walkcycle: sechs konsistente Full-Body-Frames und Nutzung im Walker. | Keine Szenen-, Audio- oder Gameplay-Logik; keine Plan-Datei. |
| WS2 Audio Assets/SFX | Prüffähige SFX-Assets für tatsächlich verdrahtete MVP-Cues. | Keine Musik, Radio, Ambience, TTS, Szenen oder Workflows. |
| WS3 World & Scenes | S08-Import abschließen und danach City-Map-Pfade abgleichen. | Keine Gameplay-, Audio- oder Workflow-Dateien und keine anderen Szenen. |
| WS4 Gameplay & Integration | Regressionstests ergänzen und Quality-/APK-Nachweis auf demselben HEAD erzeugen. | Keine Assets, Audio-Dateien, Workflows oder Plan-Datei. |
| WS5 TTS/Voice | Modellzugang, Lizenz und reproduzierbare TTS-Hörprobe unabhängig prüfen. | Keine Runtime-Integration, keine Workflow-Dateien, keine kostenpflichtige Generierung ohne Freigabe. |
| Nutzer | Sicht-/Hörfreigaben, notwendige Zugangsfreigaben und Entscheidungen. | Technische Nachweise werden nicht durch bloße Statusmeldungen ersetzt. |

**Wichtig:** Die fünf Chats sind die fünf ausführenden Workstreams. Frühere GPT-G1–GPT-G5-Paketbeschreibungen sind keine zusätzlichen parallel zu steuernden Chats und werden nicht als aktive Zuständigkeiten geführt.

ung in MyApp und Tests aus, lässt das komplette lokale Gate (analyze, test, coverage, check.dart, A11y) genau einmal durchlaufen und verifiziert die fertige APK in GitHub Actions.

## 4. Arbeitsplan nach Wellen (W0–W5 & Game-First-Welle G)
### Master-Status-Übersicht (von Antigravity & ChatGPT aktuell zu halten)
| Task-ID | Welle | Akteur | Thema | Status | Zuletzt aktualisiert |
| --- | --- | --- | --- | --- | --- |
| TTS-01 | W3 (parallel, isoliert) | TTS-Fachchat | Kartoffelbox-/Chatterbox-Pipeline, Emotions-/Ausdruckstags, reproduzierbare Hörproben und Modellzugangsprüfung | IN_ARBEIT | 2026-12-18 |
| W3.3 | W3 | AGY + ChatGPT | MVP-P0-SFX: kompakte Hörprobe; deterministische Foley-Synthese, RMS-basiertes One-Shot-Gain-Staging (-22 dBFS Ziel, max. +18 dB, -3 dBFS Peak-Ceiling) und CI-Regressionstests für Generator## 4. Zentrale Workstream-Liste (einzige aktive Statusübersicht)
Jeder Fach-Chat meldet ausschließlich an diesen Koordinations-Chat. Die zentrale Koordination aktualisiert die jeweilige Zeile nach einem belastbaren Ergebnis. Fach-Chats bearbeiten diese Plan-Datei nicht. Keine zusätzlichen Statuslisten in den Fach-Chats.

| Task-ID | Fach-Chat | Prio | Auftrag / aktueller nächster Schritt | Status | Letzter Nachweis |
| --- | --- | --- | --- | --- | --- |
| WS1 | Character Animation | P0 | Sechs konsistente C01-Full-Body-Walkcycle-Frames fertigstellen, im Walker verwenden und gezielt testen. | IN_ARBEIT | Walkcycle ist der offene Abnahmepunkt; Nutzer-Sichtfreigabe ausstehend. |
| WS2 | Audio Assets/SFX | P0 | Alle tatsächlich verdrahteten MVP-Cues mit CC0-belegten oder deterministisch synthetisierten Assets versorgen; Pegel, Round-Robin und Tests prüfen. | IN_ARBEIT | Frühere itch.io-Quelle war HTML statt ZIP; nicht erneut verwenden. |
| WS3 | World & Scenes | P1 | S08 nach Workflow-Korrektur erneut gezielt importieren; danach City-Map-Pfade abgleichen. | WARTET_AUF_NUTZER | Run 50272291458 scheiterte nach erfolgreichem Plan an leerem KEYING_PIPELINE bei push. Workflow-Korrektur durch Nutzer; nächster Run ausstehend. |
| WS4 | Gameplay & Integration | P0 | Save-/S10- und S03→S04→Rückkehr-Regressionen ergänzen; danach Quality und APK auf exakt demselben SHA. | IN_ARBEIT | Frühere Quality-Läufe auf anderem SHA sind kein Nachweis für aktuellen HEAD. |
| WS5 | TTS/Voice | P1 | Kartoffelbox-Zugang, Lizenz, Gewichtszugriff, Hardware und CI-Tauglichkeit klären; erst danach einen gezielten Hörproben-Test. | WARTET_AUF_NUTZER | Generierung 50265203687 scheiterte mit HF 403 GatedRepoError; es gibt keine Hörprobe. |

### Priorität und Abhängigkeiten
- **P0 parallel:** WS1, WS2 und WS4. Kein Workstream wartet auf einen anderen, sofern kein konkreter Dateikonflikt entsteht.
- **P1:** WS3 wartet auf die Workflow-Korrektur und einen neuen Run. WS5 wartet auf geklärten Modellzugang und Lizenz.
- Smartphone-QA von WS4 erst nach erfolgreichem Quality- und APK-Lauf auf exakt demselben Commit-SHA.
- WS3-Abnahme erst nach 28/28 Render-Aufträgen verarbeitet oder nachvollziehbar behandelt, QA grün, QA-Paket vorhanden und erfolgreicher Veröffentlichung.
- WS5 bleibt isoliert und ist nicht release-blockierend. Keine Runtime-Integration in diesem Arbeitsplan.
- Nutzer-Sicht-/Hörfreigaben bleiben eigene Freigabeschritte und dürfen nicht von einem Agenten als erledigt markiert werden.

### Fachliche Detail-Spezifikationen
Die nachfolgenden Abschnitte 4.1 und 4.2 enthalten weiterhin die verbindlichen technischen Leitplanken für Animation und Audio. Bei Konflikten haben die konkreten fünf Workstream-Aufträge in Abschnitt 6 Vorrang.

ionen, keine hartkodierten sichtbaren Text-Literale in UI-Widgets (immer über ARB/AppLocalizations), keine Wörter/Zahlen aus tool/forbidden_words.txt (auch kein Zahlenliteral 420).
Keine erfundenen Kurstexte, Fragen, Marken, Bilder oder Audio-Freigaben (*_OK).
Bestehende Widget-Keys in UI/Tests möglichst bewahren; alle neuen Klassen/Widgets mit Unit-/Widget-Tests absichern.
Pflicht-Status-Update im Plan nach jeder Erledigung:
In Abschnitt 4 (Master-Status-Übersicht) die Zeile der eigenen Aufgabe aktualisieren:
Erlaubte Statuswerte: OFFEN → IN_ARBEIT → GELIEFERT_REVIEW_OFFEN (ChatGPT darf niemals selbst ABGENOMMEN setzen; das macht nur Nutzer/Antigravity nach Review & CI-Prüfung).
Spalte Zuletzt aktualisiert auf YYYY-MM-DD setzen.
In Abschnitt 7 (ChatGPT-Status- & Übergabeprotokoll) unten eine neue Zeile mit Datum, Task-ID, erzeugten/geänderten Dateien, Prüfergebnis und offenen Hinweisen für Antigravity (AGY-G6) anhängen.
Wenn ChatGPT direkten Repo-Zugriff hat: direkt auf main mit Commit-Message [GPT] <TaskID>: <kurze Beschreibung> committen; ohne Repo-Zugriff vollständige Dateiinhalte plus exakten Patch für Abschnitt 4 & 7 ausgeben.

## 6. Detail-Aufgaben & Optimale Copy-Paste-Prompts für ChatGPT
GPT-01 – Growshop Equipment-Placement-Matrix & Starter-Setup-Konfiguration
Welle / Abhängigkeit: Startet sofort in W0 (Voraussetzung für W1.1 Growshop-Runtime).
In-Scope: Erstellt game_assets/runtime/data/growshop_equipment_mapping.json (Zuordnung aller 148 Produkte aus game_assets/runtime/data/growshop_catalog.json) und game_assets/runtime/data/starter_setup.json (MVP-Starter-Ausstattung für 500 Startcoins).
Out-of-Scope: Keine Änderung an growshop_catalog.json selbst, kein Dart-Code.
Ziel-Schema (growshop_equipment_mapping.json):
{
  "schema_version": "1.0.0",
  "source_catalog": "game_assets/runtime/data/growshop_catalog.json",
  "entries": [
    {
      "product_id": "string (exakte ID aus growshop_catalog.json)",
      "placement_kind": "installable | multi_slot_bundle | consumable | utility_item | non_installable",
      "equipment_slots": ["tent | lamp | exhaust | carbon_filter | circulation | measurement | timer | security | pot | utility"],
      "max_installed": 1,
      "consumable_unit_type": "none | liters | ml | pieces | grows",
      "consumable_units_per_pack": 0,
      "mvp_active": true,
      "notes": "kurze fachliche Begründung bei Bundles/Sonderfällen"
    }
  ]
}
Optimaler Prompt für ChatGPT (GPT-01):
Du bearbeitest Task GPT-01 für das Projekt GrowCrafter Academy gemäß docs/implementation/MVP-Implementierungsplan.md. Lies zuerst game_assets/runtime/data/growshop_catalog.json, docs/implementation/DMI-03-GROWSHOP-MAPPING.md, docs/implementation/DATENMODELL-ADR-VORSCHLAEGE.md (DMI-ADR-04 & DMI-ADR-06) sowie tool/forbidden_words.txt.
Aufgabe:
Erstelle game_assets/runtime/data/growshop_equipment_mapping.json im exakt definierten Ziel-Schema aus MVP-Implementierungsplan.md §6 (GPT-01). Alle 148 Produkte aus growshop_catalog.json müssen exakt einmal vorkommen (keine fehlenden IDs, keine Duplikate, keine erfundenen IDs).
Klassifiziere jedes Produkt fachlich sauber:
Unterstützte Slots: tent, lamp, exhaust, carbon_filter, circulation, measurement, timer, security, pot, utility.
Töpfe erhalten max_installed: 3. Kombi-Bundles (z. B. Lüftungsset mit AKF) erhalten placement_kind: "multi_slot_bundle" mit allen betroffenen Slots.
Die 35 Produkte mit consumable: true erhalten plausible consumable_unit_type + consumable_units_per_pack (ohne Heuristik-Raten bei Unklarheit → in notes markieren).
Produkte aus Nicht-MVP-Tracks (T2–T7, Seminare SEM_01–SEM_08) erhalten mvp_active: false, alle Tier-1/MVP-Kern-Produkte (T1, T9) mvp_active: true.
Erstelle game_assets/runtime/data/starter_setup.json (schema_version: "1.0.0") mit einem vollständigen Tier-1-MVP-Starter-Setup aus ausschließlich existierenden growshop_catalog.json-IDs (Zelt, Lampe, Abluft/AKF, Umluft, Thermo/Hygro, Zeitschaltuhr, Schloss, Töpfe, Erde, Dünger, Ernte-Basis), dessen price_coins-Summe ≤ 480 Coins beträgt (passend zu 500 Startcoins inkl. Reserve für erste Samen im Seedshop). Falls eine Gießkanne im Katalog fehlt, explizit unter missing_catalog_items vermerken, statt eine ID zu erfinden.
Regeln: Kein Dart-Code, keine Änderung an growshop_catalog.json, keine Wörter aus tool/forbidden_words.txt. Prüfe die JSON-Syntax vollständig. Pflicht-Abschluss: Aktualisiere nach Fertigstellung in docs/implementation/MVP-Implementierungsplan.md den Status von GPT-01 auf GELIEFERT_REVIEW_OFFEN (Abschnitt 4) und trage Ergebnis, Dateipfade und offene Fragen in Abschnitt 7 ein.

GPT-02 – Seedshop-zu-Strain-Mapping & Zentrale brand_registry.json
Welle / Abhängigkeit: Startet sofort in W0 (Voraussetzung für W1.1 Seedshop-Runtime & COMPLIANCE.md §4).
In-Scope: Erstellt game_assets/runtime/data/seedshop_strain_mapping.json (Brücke für alle 34 Angebote aus seedshop_catalog.json) und game_assets/runtime/data/brand_registry.json (alle 28 Growshop-Marken, 6 Breeder & Easter-Eggs GrowTube/Weedify).
Out-of-Scope: Keine Änderung an seedshop_catalog.json, keine Aktivierung von Klonen, keine Rechtsberatung.
Optimaler Prompt für ChatGPT (GPT-02):
Du bearbeitest Task GPT-02 für GrowCrafter Academy gemäß docs/implementation/MVP-Implementierungsplan.md. Lies zuerst game_assets/runtime/data/seedshop_catalog.json, game_assets/runtime/data/growshop_catalog.json, game_assets/runtime/data/strains.json (als Referenz für bestehende Simulations-Bandbreiten), docs/implementation/DMI-04-SEEDSHOP-MAPPING.md, docs/legal/COMPLIANCE.md (§1, §4, §5) und tool/forbidden_words.txt.
Aufgabe:
Erstelle game_assets/runtime/data/seedshop_strain_mapping.json (schema_version: "1.0.0") mit einem Eintrag für alle 34 Produkte aus seedshop_catalog.json:
Pflichtfelder je Eintrag: product_id, unit_type (seeds | clone), mvp_playable (true nur für seeds mit Typ feminized/auto; false für alle 15 clone und ggf. regular-Samen mit Begründung locked_reason), strain_type (feminized | auto | regular), flowering_days, veg_recommended_days, yield_factor, potency_factor, height_factor, stress_tolerance, mold_susceptibility, germination_rate_min, germination_rate_max, review_status (needsReview), review_note.
Werte aus genetics & agronomic_specs des Katalogs ableiten und in den plausiblen Wertebereichen von game_assets/runtime/data/strains.json halten.
Wichtig (KCanG-Widerspruch): Für alle 15 Klone mvp_playable: false und locked_reason: "f1_and_legal_review_pending" setzen; keine Pflanzenzählung beim Kauf annehmen.
Erstelle game_assets/runtime/data/brand_registry.json (schema_version: "1.0.0") gemäß COMPLIANCE.md §4:
Alle 28 Marken aus growshop_catalog.json, alle 6 Breeder aus seedshop_catalog.json sowie die Parodie-Plattformen (video_platform → GrowTube, podcast_player → Weedify).
Je Eintrag: id, kind (hardware_brand | breeder | inhouse_nursery | media_easter_egg), display_name, is_fictional, review_status (needsReview), trademark_risk_note, replaceable_at_runtime: true.
Markiere jeden Namen kritisch, der echten Marken/Sorten gefährlich nahekommt!
Regeln: Kein Dart-Code, keine Wörter aus tool/forbidden_words.txt, valides JSON. Pflicht-Abschluss: Aktualisiere in docs/implementation/MVP-Implementierungsplan.md den Status von GPT-02 auf GELIEFERT_REVIEW_OFFEN (Abschnitt 4) und trage Ergebnis + Risiken in Abschnitt 7 ein.

GPT-03 – Zentrale DE → EN Übersetzung (UI-ARB-Batch + Gemini-Kurse & Fragenpools)
Welle / Abhängigkeit: Startet nach W2.1 (freigegebene Gemini-DE-Kurse) und W2.2 (bereinigte app_de.arb).
In-Scope: Ergänzt lib/l10n/app_en.arb auf 100 % Key-Parität zu app_de.arb und übersetzt alle freigegebenen DE-Dateien unter game_assets/runtime/content/de/ nach game_assets/runtime/content/en/ (inkl. Fragenpools).
Out-of-Scope: Keine neuen Keys erfinden, keine Änderung an DE-Dateien, kein Dart-Code.
Optimaler Prompt für ChatGPT (GPT-03):
Du bearbeitest Task GPT-03 für GrowCrafter Academy gemäß docs/implementation/MVP-Implementierungsplan.md. Lies lib/l10n/app_de.arb, lib/l10n/app_en.arb, alle als approved markierten Dateien unter game_assets/runtime/content/de/, docs/legal/COMPLIANCE.md (§5) und tool/forbidden_words.txt.
Aufgabe:
Gleiche lib/l10n/app_en.arb vollständig an lib/l10n/app_de.arb an:
Jeder Key aus app_de.arb muss exakt gleich benannt in app_en.arb existieren.
Alle ICU-Platzhalter ({count}, {grams}, {percent}, Plural-Syntax) müssen unverändert erhalten bleiben.
Ton: klar, fachlich korrekt, locker-humorvoll passend zu einem 2D-Comic-Lernspiel für Erwachsene (18+), ohne Slang aus tool/forbidden_words.txt.
Übersetze alle freigegebenen DE-Lerneinheiten und Fragenpools nach game_assets/runtime/content/en/ unter exakt identischer Ordnerstruktur, Dateinamen, Frontmatter-IDs, sectionRef-IDs und correctIndex-Werten.
Setze im EN-Frontmatter reviewStatus: needsReview (Freigabe erfolgt durch den Nutzer).
Behalte alle KCanG-Bezüge als „German law (KCanG)“ bei (kein Rechtsvergleich mit US/UK!).
Regeln: Keine Wörter aus tool/forbidden_words.txt, keine Änderung an DE-Dateien oder Dart-Code. Pflicht-Abschluss: Aktualisiere in docs/implementation/MVP-Implementierungsplan.md den Status von GPT-03 auf GELIEFERT_REVIEW_OFFEN (Abschnitt 4) und dokumentiere Anzahl übersetzter Keys/Dateien in Abschnitt 7.

GPT-04 – Dokumentations-Sync & Bereinigung (docs/)
Welle / Abhängigkeit: Kann parallel ab W2 laufen (sobald W0.1, W0.4 und W1.1 abgeschlossen sind).
In-Scope: Bereinigt dokumentierte Inkonsistenzen in docs/ (ohne Code oder DECISIONS.md-Inhalte eigenmächtig umzudeuten).
Out-of-Scope: Kein Dart-Code, keine Änderung an game_assets/runtime/data/*.json oder .github/workflows/.
Optimaler Prompt für ChatGPT (GPT-04):
Du bearbeitest Task GPT-04 für GrowCrafter Academy gemäß docs/implementation/MVP-Implementierungsplan.md. Lies lib/core/legal/cang_rules.dart (nur zum Ablesen des verbindlichen legalStatusDate), docs/legal/legal_status.md, docs/legal/COMPLIANCE.md, docs/M3-simulation-status.md, docs/balance_report.md, docs/assets/ASSET_STATUS.md, docs/architecture/save_schema.md und docs/README.md.
Aufgabe:
Rechtsstand vereinheitlichen: Gleiche das Rechtsstand-Datum in docs/legal/COMPLIANCE.md, docs/legal/legal_status.md und docs/M3-simulation-status.md an den verbindlichen Stand in cang_rules.dart an; repariere defekte Links (docs/licenses.md → docs/legal/licenses.md, docs/legal_status.md → docs/legal/legal_status.md).
Veraltete Dokumente bereinigen:
Markiere in docs/assets/ASSET_STATUS.md das alte NebulaCafe-/PNG-Inventar eindeutig als archiviert/obsolet und ersetze die aktive Status-Tabelle durch eine schlanke Gemini-MVP-Asset-Tracking-Tabelle für die 5 Kern-Szenen (S01, S02, S03, S05, S11), Pflanzenkörper, Charakter und P0-SFX (Format WebP/OGG, Pipeline ASSETS · Process One Scene).
Aktualisiere in docs/balance_report.md den falschen Workflow-Link sim-balance.yml auf .github/workflows/dev-qa-simulation-balance.yml.
Aktualisiere docs/M3-simulation-status.md (aktuelles Save-Schema statt v6) und ergänze in docs/architecture/save_schema.md die bisher undokumentierten Felder (ageConfirmedAtUtc, legalNoticeAcceptedAtUtc sowie den neuen Save-Namespace aus W1.1).
Regeln: Nur Markdown-Dateien unter docs/ anfassen; keine fachlichen Entscheidungen erfinden (bei Lücken [TBD – Nutzer prüfen] markieren). Pflicht-Abschluss: Aktualisiere in docs/implementation/MVP-Implementierungsplan.md den Status von GPT-04 auf GELIEFERT_REVIEW_OFFEN (Abschnitt 4) und liste alle geänderten Dateien in Abschnitt 7.

GPT-05 – Store-Listing, Datenschutz-/Impressums-Rohfassung & Beta-Plan (M11.3/M11.4)
Welle / Abhängigkeit: Startet ab W4 (rechtzeitig vor Closed Beta in W5).
In-Scope: Erstellt docs/beta_plan.md, docs/store/play_store_listing_de_en.md und docs/legal/privacy_and_imprint_draft.md (klar als Entwurf für Nutzer-/Anwaltsprüfung markiert).
Out-of-Scope: Keine finale Rechtsberatung, keine echten Kontaktdaten erfinden (Platzhalter [EINTRAGEN: ...]).
Optimaler Prompt für ChatGPT (GPT-05):
Du bearbeitest Task GPT-05 für GrowCrafter Academy gemäß docs/implementation/MVP-Implementierungsplan.md. Lies docs/legal/COMPLIANCE.md (§2, §3, §5, §6, §8), docs/product/ANFORDERUNGEN.md und tool/forbidden_words.txt.
Aufgabe:
Erstelle docs/beta_plan.md für die verpflichtende Closed Beta (20 Tester: Mischung aus Anfängern, Fortgeschrittenen und mindestens 3 Personen mit echter Grow-Erfahrung):
Ablaufplan Play Console Closed Testing Track, Onboarding-Anleitung für Tester, Schritt-für-Schritt-Anleitung zum In-App-Log-Export, strukturierter Feedback-Fragebogen (Verständlichkeit Kurse, Balancing, UI/Bedienung, Bugs, Barrierefreiheit) und Auswertungs-Matrix.
Erstelle docs/store/play_store_listing_de_en.md:
Kurze Beschreibung (≤ 80 Zeichen) und lange Beschreibung (≤ 4.000 Zeichen) in DE und EN, strikt konform zu COMPLIANCE.md §6 (Lernspiel & Anbausimulation, 18+, KCanG, kein Konsum, keine Wirkversprechen, keine Bezugsquellen, 0 Wörter aus tool/forbidden_words.txt).
Entwurf für Google Play Data Safety (kein Account, kein Server, keine Analytic## 5. Verbindliches Arbeits- & Reporting-Protokoll für alle fünf Chats
Jeder Fach-Chat arbeitet selbstständig innerhalb seiner Ownership. Jeder Bericht muss in die zugehörige Zeile der Master-Liste in Abschnitt 4 einfließen. Die Fach-Chats dürfen die Plan-Datei nicht selbst bearbeiten; Änderungen an der Master-Liste erfolgen zentral in diesem Koordinations-Chat.

### Statuswerte
- `OFFEN`: noch nicht begonnen.
- `IN_ARBEIT`: aktive Umsetzung oder Prüfung.
- `BLOCKIERT`: externe/technische Voraussetzung fehlt; Ursache und benötigte Entscheidung nennen.
- `WARTET_AUF_NUTZER`: konkrete Nutzeraktion oder Freigabe ist erforderlich.
- `REVIEW`: Implementierung und eigene Tests abgeschlossen; unabhängige Prüfung oder Nutzerfreigabe offen.
- `ABGENOMMEN`: sämtliche definierten Kriterien erfüllt und erforderliche Nutzerfreigabe erteilt. Kein Agent darf diesen Status selbst vergeben.

### Pflicht-Report nach jedem sinnvollen Arbeitspaket
Jeder Chat liefert einen kompakten, kopierbaren Bericht mit genau diesen Feldern:
1. **Task-ID / Status**
2. **Commit-SHA** (oder ausdrücklich „kein Commit“)
3. **Geänderte Pfade** (vollständige Liste)
4. **Umsetzung** (konkret erledigt, keine Absichtserklärung)
5. **Tests/Prüfungen** (Befehl oder Workflow-Run-ID, Ergebnis und relevante Logstelle)
6. **Abnahmekriterien** (erfüllt / offen je Kriterium)
7. **Blocker / benötigte Nutzeraktion**
8. **Nächster konkreter Schritt**

Bei Fehlern zusätzlich: fehlgeschlagener Job/Step, exaktes Fehlerzitat, nachgewiesene Ursache, kleinste Korrektur. Keine identischen Wiederholungsversuche.

### Regeln für die zentrale Liste
- Nur der neueste belastbare Stand je Workstream bleibt in Abschnitt 4. Keine Chronik, keine täglichen „weiterhin in Arbeit“-Meldungen, keine alten Fertigmeldungen.
- Ein Statuswechsel be## 6. Verbindliche Ausführungsaufträge der fünf Fach-Chats
Jeder Fach-Chat erhält den zugehörigen Auftrag vollständig. Die folgenden Grenzen sind verbindlich. Vorhandene freigegebene Dateien dürfen nicht überschrieben werden. Nach jedem Arbeitspaket ist der Report gemäß Abschnitt 5 an diesen Koordinations-Chat zu liefern.

### WS1 — Character Animation (P0)
**Ziel:** Sechs konsistente Full-Body-Walkcycle-Frames für C01 fertigstellen und als echten alternierenden Cycle im Walker verwenden.

**Ausgangslage:** C01-Referenz und modulare Assets sind freigegeben und dürfen nicht überschrieben werden. Rig-Teile nicht neu montieren. Idle und Reduced Motion sind vorhanden. Der Walkcycle ist der offene Abnahmepunkt.

**Erlaubte Pfade:** `game_assets/sprites/characters/C01*`, der Charakter-Renderer in `lib/` und unmittelbar zugehörige Tests.

**Verboten:** Szenen-, Audio- und sonstige Gameplay-Logik sowie diese Plan-Datei.

**Abnahme:** Sechs Frames, identisches Canvas, fester Fußanker, nahtloser Loop, alternierender Links-/Rechts-Schritt, Reduced-Motion-Fallback. Gezielte Unit-/Widget-Tests für Frame-Anzahl, Loop und Anker.

**Vorgehen:** Bestehende Referenz und Assets zuerst prüfen. Keine freie Neumontage des Rigs. Lokal und gezielt testen; keine Push-Schleifen. Nutzer-Sichtfreigabe bleibt `WARTET_AUF_NUTZER`, bis sie tatsächlich erteilt wurde.

**Report:** Commit-SHA, Testausgabe, geänderte Pfade, Kriterienstatus und Sichtfreigabe-Status.

### WS2 — Audio Assets/SFX (P0)
**Ziel:** Nur die im Code tatsächlich verdrahteten MVP-Sound-Cues mit belastbaren Assets versorgen: Interaktionen, Geräte/Controller und Schritte.

**Ausgangslage:** SFX-Player und Cue-Verdrahtung existieren. Der itch.io-Import lieferte eine HTML-Datei statt eines ZIP (28.783 Byte) und gilt als fehlgeschlagen. Dieses Pack nicht erneut verwenden; keine ungeprüften Packs vorschlagen.

**Erlaubte Pfade:** Audio-Assets, Audio-Tools, SFX-Player, Audio-Tests sowie Lizenz-/Provenienztabelle.

**Verboten:** Musik, Radio, Ambience, TTS, Szenen und Workflows.

**Vorgehen je Cue:** Tatsächliche Code-Verdrahtung feststellen; Quelle und CC0-Lizenz mit überprüfbarem Nachweis dokumentieren; SHA-256 und Format erfassen; dann Import und technische Prüfung. Zielpegel -22 dBFS, Peak-Ceiling -3 dBFS; Round-Robin dort, wo es für Wiederholungen sinnvoll ist. Fehlt eine belastbare Quelle, deterministische Foley-Synthese statt ungesicherter Download-Packs.

**Abnahme:** Jeder verdrahtete Cue hat eine konkrete Datei und Herkunftsnachweis; Pegel-/Formatprüfung und Tests grün. Hörfreigabe erteilt ausschließlich der Nutzer.

**Report:** Commit-SHA, Cue-Liste (vorhanden/fehlt), Quellen-/Lizenznachweise, Hashes, Testausgabe und Hörfreigabe-Status.

### WS3 — World & Scenes (P1)
**Ziel:** S08_stadtpark importieren; anschließend City-Map-Pfade abgleichen. S08 ist nicht Teil des WorldStage-Hauptflows S01–S04/S09/S10.

**Gesicherter Stand:** Run `50272291458` scheiterte in `process_images`, weil `KEYING_PIPELINE` bei Push-Events leer war. Ursache liegt im Workflow, nicht in den Bildern. Der Nutzer korrigiert den Workflow. Transfer, Import, Manifest und Plan (28 Render-Aufträge, 0 Planfehler) funktionieren und dürfen nicht unnötig angefasst werden. Die fehlende Quelle `patrol_officer_inspect__loop4x2__l_NEW.png` ist dokumentiert; nicht duplizieren oder ersetzen.

**Erlaubte Pfade:** `tool/assets/**`, `game_assets/scenes/**`, `game_assets/transfer_mapping.json`.

**Verboten:** Gameplay, Audio, Workflows und andere Szenen.

**Vorgehen:** Auf die Workflow-Korrektur warten. Danach neuen Run starten bzw. vom Nutzer bereitgestellten Run prüfen. Job-Log und `build/process_images.log` auswerten. Nur einen neu belegten Fehler beheben; keine bereits erfolgreichen Transfer-/Plan-Schritte wiederholen oder verändern, solange kein konkreter Nachweis dies erfordert.

**Abnahme:** 28/28 Render-Aufträge verarbeitet oder einzeln nachvollziehbar behandelt; QA grün; QA-Paket vorhanden; Veröffentlichung erfolgreich. Bis alle Kriterien erfüllt sind, bleibt S08 unvollständig.

**Report:** Workflow-Run-ID, Commit-SHA, exaktes Fehlerzitat bei Problemen, Ergebnis je Abnahmekriterium und Liste geänderter Pfade.

### WS4 — Gameplay & Integration (P0)
**Ziel:** Offene Regressionstests schreiben und danach Quality- sowie APK-Nachweis erzeugen.

**Pflichttests:**
1. Save/Load mit gespeichertem Trockengewicht über die 50-g-Prüfung bis zum S10-Entsorgungsflow.
2. Persistenter Integrationstest S03 → S04 → Rückkehr.
3. Smart-Controller-Alarme und Zustandslogik, soweit noch nicht abgedeckt.

**Erlaubte Pfade:** Gameplay-Code in `lib/`, WorldStage, HUD, Save und `test/`.

**Verboten:** Assets, Audio-Dateien, Workflows und diese Plan-Datei.

**Gate:** Zuerst lokal formatieren und analysieren, danach gezielt die neuen Tests ausführen. Anschließend integrieren und den exakten HEAD notieren. DEV Quality Checks und APK-Build müssen auf exakt demselben SHA erfolgreich sein. Smartphone-Test erst danach.

**Fehlerbehandlung:** Job und Step benennen, Log lesen, Ursache belegen, kleinste Korrektur. Kein identischer Retry. Ein grüner Lauf auf einem älteren SHA zählt nicht.

**Report:** Commit-SHA, geänderte Pfade, Testausgaben sowie Quality- und APK-Run-IDs mit jeweiligem SHA; Smartphone-Teststatus.

### WS5 — TTS/Voice (P1, isoliert, nicht release-blockierend)
**Ziel:** Zugang und technische Machbarkeit der Kartoffelbox-/Chatterbox-Pipeline klären und erst danach einen reproduzierbaren Hörprobentest ausführen.

**Ausgangslage:** Smoke-Test `50265093871` belegt nur den Workflow-Start. Generierung `50265203687` scheiterte mit 403 GatedRepoError: `SebastianBodza/Kartoffelbox-v0.1` ist für den verwendeten Token nicht freigeschaltet. Es gibt keine Hörprobe.

**Erlaubt:** TTS-Tools und Workflow-Dokumentation im zugewiesenen Bereich.

**Verboten:** Runtime-Integration, Workflow-Dateien, ungeprüfte Alternativmodelle und kostenpflichtige Generierung ohne ausdrückliche Nutzerfreigabe.

**Vorgehen:** Prüfen, ob HF-Freischaltung/Nutzeraktion erforderlich ist; Lizenzbedingungen, Gewichtszugriff, Hardwarebedarf und CI-Tauglichkeit getrennt bewerten. Keine Wiederholung mit unverändertem Token. Erst bei bestätigtem Zugang und geklärter Lizenz genau einen gezielten Einzeltest starten.

**Abnahme:** Prüfresultat für jeden Punkt; bei Erfolg Run-ID und tatsächlich erzeugtes Hörproben-Artefakt. Nutzer erteilt die Hörfreigabe. Bis dahin bleibt TTS isoliert und wird nicht in die Runtime übernommen.

**Report:** Ergebnis je Prüfpunkt, konkrete Nutzeraktion, Commit-SHA falls vorhanden, Run-ID und Link/Pfad zum realen Hörproben-Artefakt oder eindeutige Bestätigung, dass keines existiert.

## 7. Zentrale Koordination — Arbeitsrhythmus
Die fünf Fach-Chats arbeiten parallel innerhalb ihrer Grenzen. Es gibt keine zusätzliche sechste Ausführungsebene und keine separaten Statusdateien.

**Arbeitszyklus:**
1. Fach-Chat prüft den aktuellen Stand im eigenen Scope und meldet den nächsten konkreten Arbeitsschritt.
2. Fach-Chat implementiert oder untersucht ausschließlich diesen Scope.
3. Fach-Chat führt gezielte lokale Prüfungen aus und commitet nur abgeschlossene, nachvollziehbare Änderungen direkt auf `main`.
4. Fach-Chat liefert den Report gemäß Abschnitt 5 an diesen Koordinations-Chat.
5. Zentrale Koordination aktualisiert die passende Zeile in Abschnitt 4, prüft Abhängigkeiten und gibt den nächsten Auftrag frei.

**Eskalation:** Bei Scope-Konflikt, fehlender Berechtigung, unklarer Spezifikation oder Nutzeraktion nicht improvisieren. Status auf `BLOCKIERT` oder `WARTET_AUF_NUTZER` setzen und exakt benennen, was benötigt wird.

**Freigabe:** `REVIEW` bedeutet technische Arbeit geliefert, aber nicht final abgenommen. `ABGENOMMEN` wird nur zentral nach vollständigen Nachweisen und erforderlicher Nutzerfreigabe gesetzt.

