# Historische Prompts M2.5 bis M3 (Simulation)

> **Archivstatus 14.12.2026:** M2.5 und M3.0–M3.7 sind implementiert. Diese Datei bewahrt die ursprünglichen Arbeits-Prompts als Historie; maßgeblich für den aktuellen Stand sind `docs/implementation/MVP-Implementierungsplan.md` und `docs/M3-simulation-status.md`. Die frühere Formulierung „Du kannst keinen Code ausführen“ ist überholt: Änderungen werden direkt über die GitHub-Integration vorgenommen; verbindliche Prüfungen laufen weiterhin ausschließlich über GitHub Actions.

Historische Arbeitsnotiz: Die ursprünglichen Prompts wurden für eine GitHub-Plugin-Arbeitsweise geschrieben. Sie sind nicht mehr die maßgebliche Taskquelle; verbindlich sind der aktuelle MVP-Plan, `agents.md` und die jeweils verlinkten Projektdokumente.

## Vorspann (vor jeden Prompt kopieren)

```
Arbeitsweise in diesem Repo (verbindlich):
1. Lies zuerst docs/product/ANFORDERUNGEN.md, docs/legal/COMPLIANCE.md, docs/architecture/DECISIONS.md und agents.md sowie alle Dateien, die der Task erwähnt. Schreibe nichts, bevor du die vorhandenen Dateien gelesen hast.
2. Prüfe den vorhandenen Code und die Dateien im Repository sorgfältig: orientiere dich am Stil und an der Syntax der bestehenden Dateien (Dart 3.14, z. B. `new(...)`-Konstruktoren wie in lib/core/time/*.dart), halte Dateien klein (< 250 Zeilen), nutze nur Klassen, die du im Repo gesehen hast, und prüfe jeden Import auf Existenz.
3. Schreibe Tests im selben Commit wie den Code (pure Dart in test/core/...). Tests müssen deterministisch sein (FakeClock, SeededRng).
4. Committe in kleinen Schritten mit Präfix `[M3] M3.2: kurz was` (Phase und Task-ID aus dem Plan). Nach dem Push: prüfe das Ergebnis des GitHub-Actions-Laufs (Quality Checks) für deinen Commit. Ist er rot, lies das Log und repariere im nächsten Commit, bis er grün ist. Melde am Ende Commit-SHA und CI-Ergebnis.
5. Keine Spielwerte im Code verstreuen: alle Balancing-Zahlen als benannte Konstanten in lib/core/config/*.dart, TBD-Werte zusätzlich in docs/architecture/DECISIONS.md eintragen.
6. Änderungen am Spielstand-Schema: SaveMigrator um eine Migration erweitern (currentVersion + 1), eingefrorene Test-JSON der Vorversion mitliefern, docs/architecture/save_schema.md aktualisieren.
7. Keine neuen Dependencies ohne Eintrag in DECISIONS.md. CHANGELOG.md pro Task um eine Zeile ergänzen.
8. Unklar oder widersprüchlich? Stelle eine konkrete Frage mit Vorschlag, statt zu raten.
```

---

## M2.5 – Lifecycle-Service und Vordergrund-Ticker

**Prompt:** Lies `lib/core/time/catch_up_service.dart`, `time_controller.dart`, `sim_clock.dart`, `lib/data/save/save_repository.dart`, `save_trigger.dart`, `lib/app/my_app.dart`, `lib/main.dart`. Implementiere in `lib/app/`:
1. `AppLifecycleService` (`WidgetsBindingObserver`): bei `resumed` → `CatchUpService` mit der aktuellen Uhr aufrufen, den neuen `GameState` übernehmen, `OfflineSummary` als Event an die UI geben; bei `paused`/`inactive`/`detached` → `lastSeenUtc` setzen und über `SaveTrigger.saveImmediately` speichern. Re-Entrancy-Guard (kein zweites Catch-up, solange eins läuft).
2. `GameSession`-Controller (Riverpod `Notifier`), der den aktuellen `GameState` hält und folgende Methoden anbietet: `load()` (SaveRepository, bei fehlendem Save `GameState.initial`), `applyState(GameState)`, `handleEvents(List<GameEvent>)`.
3. `ForegroundTicker`: läuft jede Sekunde nur, wenn die App im Vordergrund ist; bildet über `TimeController.segments` aus realer Zeit seit dem letzten Tick die Simulationszeit (Boost und permanenter Faktor), ruft die Simulation (zunächst eine injizierte Funktion, in M3.0 angebunden) auf und stößt `SaveTrigger.schedule` an. Ticker pausiert bei `paused`.
Alle Zeitquellen über `Clock`. Keine Spielregeln in `lib/app/`.
**Tests (test/app/...):** Lifecycle-Simulation mit `tester.binding.handleAppLifecycleStateChanged`: resumed → genau ein Catch-up; paused → genau ein Save; doppeltes resumed → kein doppeltes Catch-up; Ticker mit `FakeClock`/`fake_async`: 90 s Vordergrund ergeben 90 s × Faktor Simulationszeit (x1 und x2).
**Fertig wenn:** CI grün, `docs/architecture/DECISIONS.md` enthält den Eintrag zur Ticker-Taktung.

---

## M3.0 – Simulations-Rahmen (neu, Voraussetzung für M3.1 bis M3.7)

**Prompt:** Lies `lib/core/state/game_state.dart`, `game_state_models.dart`, `save_migrator.dart`, `lib/core/time/sim_clock.dart`, `catch_up_service.dart`. Der GameState speichert `plants`, `room` und `inventory` noch als rohe JSON-Werte. Lege in `lib/core/sim/` die Grundlage an:
1. Typisierte, immutable Modelle mit `toJson/fromJson/copyWith`: `PlantState` (id, strainId, phenotype, stage, ageSimSeconds, size, moisture, nutrients, health, stress, potSizeLiters, careStats), `RoomEnvironment`, `EquipmentSetup` (nur Typen/Felder, Werte folgen in M3.2). `GameState.plants` und `room.equipment` werden damit typisiert (Migration v3→v4 mit Test-JSON).
2. `SimulationEngine` mit `GameState advance(GameState state, Duration simElapsed)` (pure, ruft intern einen Schritt `step(state, kSimStep)` je Simulationsminute über `SimClock.advance`, Akkumulator bleibt im GameState erhalten) und `SimulationOutput {GameState state, List<GameEvent> events}`.
3. Verdrahte `CatchUpService` und `ForegroundTicker` (M2.5) mit `SimulationEngine`, sodass Simulationsschritte laufen (zunächst ohne Pflanzenlogik, nur Zeitfortschritt und Events).
**Tests:** Chunking-Gleichheit auf GameState-Ebene (`advance(1h)` gleich 60 × `advance(1min)`, auch mit Serialisierung dazwischen), Migration, Catch-up über 24 h ruft die Engine korrekt.
**Fertig wenn:** CI grün, `docs/architecture/save_schema.md` aktualisiert.

---

## M3.1 – Genetik und Phänotypen

**Prompt:** Lege in `lib/core/sim/genetics/` an: `StrainDef` (id, nameKey, type regular|feminized|auto, floweringDays, vegRecommendedDays, yieldFactor, potencyFactor, heightFactor, stressTolerance, moldSusceptibility, priceTier), `Phenotype` (Abweichungen je Strain innerhalb von Bandbreiten, erzeugt aus einem `SeededRng.fork('pheno:<seedId>')`), `GerminationResult` (Keimrate 85–95 %, abhängig von Wärme/Feuchte der Keimung, aus RNG; Config). Lade Sorten aus `game_assets/runtime/data/strains.json` (Feld `status: approved|pending|rejected`, `reviewNote`; nur `approved` ist spielbar). **Lege zuerst 6 Sorten mit fiktiven Phantasienamen an** (keine echten Markennamen, siehe COMPLIANCE §4): 2 feminisiert, 2 autoflowering, 2 weitere Photoperiode. Regular-Samen und männliche Pflanzen kommen erst in F5.
**Tests:** Gleicher Seed = gleicher Phänotyp, Bandbreiten werden eingehalten, Verteilung über 1000 Seeds, Keimrate im Zielbereich, ungültige/rejected Sorten werden abgelehnt, JSON-Schema-Test für `strains.json`.
**Fertig wenn:** CI grün, Wortlisten-Check grün.

## M3.2 – Raum- und Zeltklima

**Prompt:** `lib/core/sim/climate/`: `RoomClimate` (Basiswerte Temperatur/Luftfeuchte der Wohnung mit Tagesgang über Sim-Zeit, Saison optional; Konstanten in `climate_config.dart`) und `TentClimate`, berechnet aus Raum + Lampenwärme (Watt × Wärmeanteil) + Abluft (Luftdurchsatz im Verhältnis zum Zeltvolumen) + Umluft + Pflanzen-Transpiration. Equipment-Modelle (nur Tier „basic“): LED-Lampe (Watt, Effizienz, Abstand), Abluft (m³/h), Aktivkohlefilter (Strömungswiderstand), Umluft (Luftbewegung), Thermo-/Hygrometer (kleiner Messfehler), Zeitschaltuhr (Ein-/Ausschaltzeiten in Sim-Stunden). Der Klimazustand wird je Simulationsminute stabil und monoton aktualisiert (Glättung gegen Sprünge). Referenzwerte laut `docs/product/ANFORDERUNGEN.md` §5, Defaults in DECISIONS (TBD).
**Tests:** Szenarien (zu kleine Abluft → Temperatur steigt; Lampe aus → fällt; Abluft hoch → Luftfeuchte sinkt), Werte bleiben in physikalischen Grenzen, Determinismus.
**Fertig wenn:** CI grün.

## M3.3 – Pflanzenphysiologie

**Prompt:** `lib/core/sim/plant/`: Phasen `seed → germination → seedling → vegetative → preflower → flowering → ripe` (Autoflower folgt einer festen Zeitachse; Photoperiode blüht erst nach Umstellung auf 12/12 durch die Lampen-Zeitschaltuhr, Spielerentscheidung). Pro Simulationsschritt: Wachstum aus Licht (Lichtmenge × Abstand), Temperatur, Luftfeuchte, Wasser, Nährstoffen; Wasserverbrauch nach Größe/Temperatur/Luftfeuchte/Licht/Topfgröße; Nährstoffverbrauch nach Phase; Substrat „leicht“ vs. „vorgedüngt“ (Nährstoffvorrat). `careStats` sammelt je Phase die Zeit im optimalen Bereich (Basis für Qualität in M4.3). Alle Koeffizienten in `plant_config.dart`.
**Tests:** perfekte Pflege durchläuft alle Phasen; 12/12-Umstellung löst Blüte aus; Auto blüht ohne Umstellung; Wasser fällt ohne Gießen; Chunking- und Determinismus-Tests; Invarianten (alle Werte in Grenzen).
**Fertig wenn:** CI grün.

## M3.4 – Gesundheit, Stress, Fehlerbilder, Tod

**Prompt:** `lib/core/sim/plant/health/`: `health` und `stress` (0–100), Stressquellen: Unter-/Überwässerung, Mangel, Nährstoffüberschuss (Brand), Hitze, Kälte, zu hohe/niedrige Luftfeuchte, Licht zu nah. Schimmelwahrscheinlichkeit steigt in der Blüte bei hoher Luftfeuchte und schlechter Luftzirkulation (RNG, Sorten-Anfälligkeit). `enum DeathCause {neglect, rootRot, nutrientBurn, mold, heat, other}`. Tod bei Gesundheit 0 oder zu langer Trockenheit (Schwellen in Config). `PlantDied(cause, contributingFactors)` über das bestehende `GameEvent` (prüfe vorhandene Klasse in `lib/core/events/game_event.dart`, erweitere sie nur wenn nötig). Gesundheit regeneriert langsam bei guten Bedingungen.
**Tests:** 5 Tage ohne Gießen (x1) → welk, später Tod; Dauerüberwässerung → Wurzelfäule; Schimmel nur unter passenden Bedingungen; Regeneration; Event enthält Ursache und Faktoren.
**Fertig wenn:** CI grün.

## M3.5 – Spieleraktionen und CanG-Regeln

**Prompt:** `lib/core/sim/actions/` und `lib/core/legal/cang_rules.dart`. Lege die Konstanten an (25 g unterwegs, 50 g Wohnsitz, 60 g Straftatgrenze, 3 lebende Pflanzen, `legalStatusDate = 2026-12-07`; Quelle: docs/legal/COMPLIANCE.md §1). Aktionen: `water`, `feed`, `setLightSchedule`, `setLampHeight`, `setFan`, `plantSeed(slot, seed, pot, substrate)` (max. 3 lebende Pflanzen, Zählung ab Einpflanzen), `harvest`, `removeDeadPlant`. Jede Aktion liefert `ActionResult` (Erfolg oder Ablehnungsgrund als Enum/Message-Key) plus Events und ändert den GameState nur über Rückgabe eines neuen Zustands. Voraussetzungen: Equipment vorhanden, Kategorie freigeschaltet (zunächst über `UnlockState`), Spieler zuhause laut `JobSchedule.availability`.
**Tests:** 4. Pflanze wird abgelehnt (Message-Key für Lerntext), Aktion während der Schicht abgelehnt, doppelte Ausführung idempotent, Wasser-/Düngemengen wirken plausibel.
**Fertig wenn:** CI grün.

## M3.6 – Diagnose-API

**Prompt:** `lib/core/sim/diagnosis/`: `Diagnosis.forPlant(plant, climate)` liefert sichtbare Symptome als Enum-Liste (`droopy`, `crispyTips`, `yellowLowerLeaves`, `curledUp`, `whiteFuzz` …) mit `confidence` und optionaler `learnLinkId`. Symptome sind für die richtige Diagnose ausreichend, aber nicht trivial (Über-/Unterwässerung ähneln sich). Keine Textausgabe im Core.
**Tests:** Zuordnung Ursache → Symptom, dokumentierte Mehrdeutigkeit, keine Symptome bei gesunder Pflanze.
**Fertig wenn:** CI grün.

## M3.7 – Balancing-Harness über GitHub Actions

**Prompt:** Da lokal nichts ausgeführt werden kann, baue den Harness als CI-Job: `tool/sim_balance.dart` (reines Dart, nutzt nur lib/core) simuliert komplette Grows (Keimung bis Reife) für Strategien „perfekt“, „solide“, „nachlässig“, „immer zu viel Wasser“, „zu hohe Luftfeuchte“, „Nährstoffbrand“ über 200 Seeds und schreibt Tabellen (Dauer, Todesrate, Gesundheit, `careStats`-Kennzahlen; Ertrag/Qualität kommen mit M4) nach `docs/balance_report.md`. Ergänze einen **manuell startbaren** Workflow `.github/workflows/dev-qa-simulation-balance.yml` (`workflow_dispatch`), der das Skript ausführt und den Report als Artifact bereitstellt (kein Commit durch den Workflow). Ändere die bestehende `unit-tests.yml` nicht. Trage die Balancing-Ergebnisse als TBD-Defaults in DECISIONS ein, sobald ich den Report bestätigt habe.
**Tests:** Ein Unit-Test lässt eine Mini-Version (5 Seeds, 1 Strategie) laufen und prüft Format und Determinismus der Ausgabe.
**Fertig wenn:** Workflow läuft manuell grün, Report als Artifact verfügbar.

---

## Abschluss M3

**Prompt:** Aktualisiere CHANGELOG (je Task eine Zeile), prüfe, dass `docs/architecture/DECISIONS.md` alle neuen TBD-Werte enthält und dass `main` im letzten Commit grün ist. Melde mir die Commit-SHA, die offenen Punkte und eine kurze Einschätzung, ob das Balancing nach den Szenario-Tests plausibel wirkt. Danach folgt M4.

---

## Umsetzungsstatus 2026-12-09

- M2.5–M3.0: Lifecycle, deterministische Fixed-Step-Engine, Save-Migration und State-Modelle umgesetzt.
- M3.1–M3.6: Genetik, Phänotypen, Keimung, Klima, Pflanzenphysiologie, Gesundheitsregeln, Spieleraktionen, CanG-Grenzen und Diagnose-API implementiert.
- M3.7: Reproduzierbarer 200-Seed-Balancing-Harness, Mini-Test und separates manuelles GitHub-Actions-Workflow angelegt.
- Savegame-Schema ist inzwischen v6; eingefrorene v3-, v4- und v5-Fixtures decken die Migrationen ab.
- Die Implementierung gilt erst nach grünen Flutter-Quality-, Android-Build- und Backup/Restore-Runs als validiert.
- Der vollständige 200-Seed-Report ist noch nicht erzeugt. Dazu muss der Workflow „Simulation Balance Report“ manuell über GitHub Actions gestartet und der Report-Artefakt geprüft werden.
- Klimaparameter und Pflanzen-Balancing bleiben bis zur Review des Reports und eines Playtests ausdrücklich TBD.

Detaillierter Status: [M3-simulation-status.md](../M3-simulation-status.md).
