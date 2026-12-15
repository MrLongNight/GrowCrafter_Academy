# MVP-Implementierungsplan

Stand 15.12.2026 · Phasen M0–M11 · jeder Task ist ein fertiger Prompt für den Coding-Agent.

**Code-Stand des Audits (Commit `af7e2b6`, 15.12.2026):** M0–M2 sind implementiert. M3.1–M3.7 sind technisch implementiert; die fachliche Freigabe bleibt offen, bis der 200-Seed-Balancing-Report geprüft und die Simulation im Playtest bestätigt wurde. Der dokumentierte Android-Backup/Restore-Emulatorlauf vom 10.12.2026 wurde abgebrochen (Run 48496508706, `cancelled`); ein erfolgreicher aktueller Restore-Nachweis liegt weiterhin nicht vor. M4.1–M4.6 und M5.1–M5.5 sind implementiert. M6.1 ist implementiert; M6.2–M6.5 bleiben bis zur Übergabe und Freigabe der Nutzer-Recherche blockiert. M7.1, M7.2, M7.4 und M7.5 sind implementiert; M7.3 (Angebotsrotation/Rabatte) ist nicht Teil des MVP. M8.0 ist implementiert. M8.1 und M8.1a sind teilweise umgesetzt. **M8.6 Shop** ist technisch implementiert und durch Quality CI validiert: sieben kursgesteuerte Kategorien, Kurssperren, Artikelkarten, Kaufbestätigung, Wallet-/Inventartransaktion, Inventaransicht und Ausrüstungsplatzierung. **M8.7 Grow-Room** ist implementiert: drei Pflanzplätze, Status/Diagnose, Pflege- und Equipment-Aktionen, Klimawerte, Aktionshistorie, Journal-Samples und Diagramm; Schichtprüfung bleibt ohne injizierte Jobdefinition fail-safe gesperrt, die Jobauswahl-Anbindung folgt mit M8.2. **M8.8 Offline-/Todesberichte** ist technisch implementiert und in `MyApp` integriert: Offline-Zusammenfassung sowie Todesbericht mit Zeitachse, Ursachen, Lernlink-Buttons und Neustartaktion. Die tatsächlichen Kursziele der Lernlinks bleiben bis M6.2–M6.5 blockiert. **M8.9 Ernte/Report/Entsorgung** ist technisch implementiert: Ernteprozess, Trocknung, Curing, Qualitätsreport, Waage-/Besitzanzeige, Überschussentsorgung und Abfallentsorgung mit terminalen Prozesszuständen. Die rechtlichen UI-Informationen sind lokalisiert; fachliche Lerninhalte und Kursnavigation bleiben von M6 abhängig. M8.10 deckt Sprache, Prüfungsoption, 1×/2×-Geschwindigkeit, doppelt bestätigtes Löschen, Rechtsstandanzeige, Altersgate und Rechtshinweis ab; Export/Import, Erinnerungen, Log-Export und finale Impressums-/Datenschutzseiten bleiben offen. M8.2 ist teilweise umgesetzt; Charakterauswahl ist integriert und persistiert, finale Rechts-/Kontaktseiten fehlen. M8.3 ist technisch implementiert: HUD zeigt Coins, reale Uhrzeit, permanenten Zeitfaktor und diagnosebasierten Aufmerksamkeitshinweis; die x1/x2-Steuerung ist in den Einstellungen vorhanden. UI-/State-Tests sind grün; Frame-Timing auf einem Zielgerät steht noch aus. M8.4–M8.5 sind bis zur Übergabe echter freigegebener Inhalte/Fragen fachlich blockiert. M8.11 ist teilweise umgesetzt: Grow-Room-Klimawerte und Pflanzenmetriken besitzen Screenreader-Labels; Gießmengen-, Lampenabstands- und Lüfter-Slider geben Einheiten semantisch aus; die Sprachauswahl meldet ihren Auswahlstatus; Haptik wird nur nach erfolgreicher Pflegeaktion auf Android/iOS ausgelöst. Die automatisierten Semantiktests und ein 1,3×-Textskalierungstest für Einstellungen sind ergänzt. Der vollständige 1,3×-Textskalierungs-, Kontrast-, Farbenblind- und Geräte-TalkBack-Pass bleibt offen. M9.1 ist teilweise prototypisch vorhanden: `GrowRoomGame` rendert eine einfache Code-Zeichnung und `GrowRoomScreen` bindet sie an den GameState an. Es fehlen Szenen-Manager, Asset-Lader/-Contracts, Missing-Asset-Handling, Input-Routing und Abnahme. Die Code-Zeichnung ist kein freigegebenes finales Szenen-Artwork und muss mit der Vorgabe „keine Ersatzmotive“ abgeglichen werden. M9.2–M9.6 sowie M10–M11 sind offen.

**Aktueller CI-Nachweis (15.12.2026, Commit `af7e2b6`):** DEV · Quality Checks #429 ([Run](https://github.com/MrLongNight/GrowCrafter_Academy/actions/runs/49630376981)): Flutter-Formatierung, statische Analyse, sämtliche Unit-/Widget-Tests sowie Core-Coverage (Einzeldatei- und Aggregat-Gates) sind erfolgreich. Der abschließende Asset-Import-/Alpha-Test schlägt weiterhin fehl; die Quality-Job-Umgebung installiert `Pillow`, `numpy` und `scipy`, aber nicht `requests`, und die Asset-Testdatei enthält zusätzlich einen fehlerhaften Tupel-Context-Manager. Die Projekt-Guardrails wurden dadurch übersprungen. Die separaten Asset-Tool-Läufe #149–#152 sind erfolgreich; die verbleibenden Fehler betreffen ausschließlich den kombinierten Asset-Import-/Alpha-Test. Die Asset-Pipeline bleibt außerhalb der Runtime-Änderungen dieses Coding-Abschnitts. Der Android APK Build #156 ist erfolgreich ([Run](https://github.com/MrLongNight/GrowCrafter_Academy/actions/runs/49627197245)); das Artefakt `growcrafter-academy-android-apk` (25.161.570 Bytes) ist bis 14.01.2027 verfügbar.


## So benutzt du diese Datei

1. Reihenfolge einhalten (Abhängigkeiten stehen bei jeder Phase).
2. Prompt-Text eines Tasks 1:1 an den Agent geben. **Zusätzlich gilt immer**: Pflichtlektüre aus `agents.md` §2, Goldene Regeln, Definition of Done (agents.md §9) und der verbindliche Git-Workflow aus `agents.md` §2.1: ausschließlich direkt auf `main` arbeiten, committen und pushen; keine Branches und keine Pull Requests.
3. Automatisierte Tests und Builds laufen ausschließlich über GitHub Actions. Der manuelle Phasen-Check erfolgt mit dem von GitHub Actions erzeugten APK-Artefakt auf einem Android-Testgerät; lokale Flutter-/Dart-/Android-SDK-Kommandos sind nicht vorgesehen.
4. Bei Rückfragen des Agents: Antwort in `DECISIONS.md` festhalten lassen.

**MVP-Ziel:** Indoor-Basics-Kurs (7 Teile + Abschlussprüfung) abschließbar, ein vollständiger Grow (Keimung bis Curing) durchspielbar, Überschuss legal entsorgbar, Speichern/Laden/Offline funktioniert.

## Verbindliche Reihenfolge: Coding, Inhalte und Asset-Integration

### 1. Keine erfundenen Inhalte und keine Platzhalter

Die fachlichen Kursinhalte, Prüfungsfragen und drei vorgesehenen Medienarten werden ausschließlich aus den laufenden Deep-Research-Ergebnissen des Nutzers erstellt. M6.2–M6.5 bleiben bis zur Übergabe dieser geprüften Grundlagen **inhaltlich gesperrt**. Es werden weder Beispiellektionen noch Dummy-Fragen, generische Medien oder synthetische Fakten als Ersatz in das Spiel eingebaut. Vorhandene Content-Modelle, Loader, Validierung und Review-Gates dürfen unabhängig davon technisch geprüft und verbessert werden; sie dürfen aber keine fingierten Inhalte ausliefern.

**Keine visuellen oder funktionalen Platzhalter:** Keine Platzhaltergrafiken, provisorischen Szenenbilder, generischen Dummy-Sprites oder handgezeichneten Ersatzmotive, die später als echte Assets behandelt werden könnten. UI-Funktionen, Navigation und Animationen dürfen mit Flutter-/Flame-Code umgesetzt werden, sofern sie keine fehlenden Medieninhalte vortäuschen. Eine Szene gilt erst nach Integration der vorgesehenen, geprüften Assets als visuell umgesetzt.

### 2. Coding-Reihenfolge vor bzw. parallel zur Growshop-Produktion

1. **App-Shell abschließen:** Tastatur-/Controller-Fokus, Navigation und echte Screen-Container; keine Dummy-Ziele.
2. **M8.6 Shop-UI:** vorhandene M7.2/M7.4-Domain (Katalog, Kauf, Wallet, Inventar, Platzierung) in einen bedienbaren Screen integrieren; keine Shop-Grafiken erforderlich.
3. **M8.7 Pflanzen-/Zeltmanagement:** vorhandene M3-Aktionen und Diagnose mit GameSession, Controls, Zustandsanzeigen und Persistenz verbinden; keine Pflanzen-Sprites als Voraussetzung für die Logik.
4. **M8.8/M8.9 Offline-, Todes-, Ernte- und Entsorgungs-Flows:** vorhandene M2/M4-Modelle und Events in vollständige UI-Abläufe integrieren.
5. **M8.2/M8.3/M8.10/M8.11:** Onboarding und Rechtshinweise (soweit finale Rechts-/Kontaktinformationen vorliegen), HUD, restliche Einstellungen sowie Accessibility vervollständigen.
6. **M8.4/M8.5 technische Reader-/Exam-Infrastruktur:** Renderer und Zustandsübergänge vorbereiten; echte Inhalte/Fragen bleiben bis zur Nutzerübergabe gesperrt.
7. **M9.1 technische Szenenarchitektur und M10/M11:** Asset-Contracts, Szenenmanager, Backup-/Debug-Funktionen, Integrationstests, Performance und Beta-Vorbereitung. Keine visuellen Szenen ohne freigegebene Assets.

### 3. Asset-Reihenfolge – Growshop zuerst

Die Asset-Produktion, QA und Runtime-Integration beginnt mit `S01_growshop`; danach folgen `S02_seedshop`, `S03_wohnzimmer`, `S04_schlafzimmer` und `S05_schlafzimmer_growzelt`, anschließend `S06_stadtstrasse_01`/`S07_stadtstrasse_02`, `S08_balkon`, `S09_stadtpark`, `S10_job_lager` und `S11_entsorgung`.

1. **`S01_growshop` – Growshop (Innenraum) vollständig:** Clean Plate und benötigte Layer, Theke, Regale/Regalinhalte, Kategorie-Hotspots und -Icons, Verkäufer-NPC samt Zuständen, Samenbank-Symbole sowie passende Wechsel-Overlays. Danach Integration der echten Assets mit Shop-UI und `S01_growshop`.
2. **Gemeinsame Szenen-Assets (`_shared`):** nur die Außenwelt-, Licht-/Wetter-FX und Props, die für Growshop oder nachfolgende Szenen tatsächlich benötigt werden.
3. **`S03_wohnzimmer`, `S04_schlafzimmer` und `S05_schlafzimmer_growzelt`:** Haupt-Wohnraum, privater Indoor-Anbauraum und separate Pflegeansicht für bis zu drei Töpfe.
4. **Pflanzenzyklus und Ernte.**
5. **Equipment, UI/Kurse und Charaktere.**
6. **`S06_stadtstrasse_01`, `S07_stadtstrasse_02`, `S08_balkon`, `S09_stadtpark`, `S10_job_lager` und `S11_entsorgung`:** Wohnstraße, Einkaufsstraße, Balkon (2. OG), Stadtpark, Warenlager-Job und Entsorgungs-Station.
7. **Audio-Komplettierung und abschließende Asset-QA.**

### 4. Abhängigkeit und Startkriterium

Die reine Domain- und Logik-Entwicklung wartet nicht auf Grafiken. Die visuelle Integration von `S01_growshop` in Flame startet erst, wenn die zugehörigen Szenendateien im Repository liegen, die Asset-Pipeline sie verarbeitet hat und die manuelle Sichtprüfung/Freigabe erfolgt ist. Bis dahin wird keine alternative Szene mit Ersatzgrafiken gebaut. Nach Abschluss der oben genannten reinen Coding-Aufgaben wird anhand des tatsächlichen Repository- und CI-Stands entschieden, welche weitere code-only Funktion sinnvoll vorgezogen werden kann.


---

## Phase M0 – Projekt-Setup und Leitplanken

### M0.1 Flutter-Projekt und Ordnerstruktur
**Prompt:** Lege ein neues Flutter-Projekt (Android-first, Arbeitstitel „GrowCrafter Academy“, Android-Package `com.mrlongnight.growcrafteracademy`) an. Erzeuge die Ordnerstruktur aus agents.md §6 (`lib/core|data|game|ui|app|l10n`, `assets/images|content|data|audio`, `test/` gespiegelt, `tool/`, `docs/`). Füge in `pubspec.yaml` nur `flutter_riverpod`, `flame`, `logging`, `path_provider`, `meta`, `collection` hinzu und begründe jede Dependency in `DECISIONS.md`. Setze Android `minSdk`/`targetSdk` gemäß aktuellen Google-Play-Anforderungen (prüfen!) und hinterlege die Begründung. App im Querformat (Landscape), Referenz-Canvas 1920×1080 gemäß D-023. Starte mit einem leeren Home-Screen.
**Fertig wenn:** GitHub Actions bauen das APK und führen `flutter analyze` sowie `flutter test` erfolgreich aus; das APK-Artefakt startet auf einem Android-Testgerät oder Emulator. DECISIONS.md enthält D-001 (Stack) und D-002 (Android-Package festgelegt).

### M0.2 Lints, Formatierung, CI
**Prompt:** Aktiviere `very_good_analysis` (oder `flutter_lints` + strenge Zusatzregeln, begründen). Richte GitHub Actions ein: `dart format --set-exit-if-changed`, `flutter analyze`, `flutter test --coverage`, Coverage-Gate für `lib/core/` ≥ 90 %, `dart run tool/check.dart`. Füge `CHANGELOG.md` und eine Task-Checkliste für direkte Commits auf `main` hinzu. Es werden keine PR-Templates oder PR-Workflows verwendet.
**Fertig wenn:** GitHub Actions laufen nach einem direkten Commit auf `main` grün; ein absichtlich schlecht formatierter Commit lässt CI rot werden.

### M0.3 Guardrail-Skript `tool/check.dart`
**Prompt:** Schreibe `tool/check.dart` (Dart-CLI), das fehlschlägt bei: (1) Imports von `flutter`, `flame`, `dart:ui`, `dart:io` in `lib/core/`; (2) Bezeichnern/Dateinamen/Asset-IDs mit Wörtern aus der Verbotsliste (COMPLIANCE.md §5, Liste in `tool/forbidden_words.txt`); (3) hartkodierten, sichtbaren Strings in `lib/ui/` und `lib/game/` (Heuristik: Text-Widgets mit String-Literal; Ausnahmen per `// l10n-ignore: Grund`); (4) fehlenden Keys zwischen `app_de.arb` und `app_en.arb`; (5) Assets, die nicht dem Schema `szene_objekt_variante.png` entsprechen; (6) `Random()` in `lib/core/`. Schreibe Tests mit Negativbeispielen in `test/tool/`.
**Fertig wenn:** Skript erkennt je einen absichtlich eingebauten Verstoß pro Regel, läuft in CI.

### M0.4 l10n-Gerüst DE/EN
**Prompt:** Richte `gen_l10n` mit `app_de.arb` und `app_en.arb` ein (Default Deutsch, Sprachwahl in den Einstellungen, folgt sonst Systemsprache). Lege Namenskonvention für Keys fest (`feature_screen_element`), dokumentiere sie in DECISIONS.md. Ein Beispiel-Screen nutzt Plural und Platzhalter. Core-Texte laufen über `GameEvent`-Keys (kommt in M1.6).
**Fertig wenn:** Sprachwechsel zur Laufzeit funktioniert, Check M0.3 meldet Key-Parität.

### M0.5 Logging-Gerüst
**Prompt:** Definiere in `lib/core/services/` das Interface `AppLogger` (debug/info/warning/error, Tag, optional Error+StackTrace). Implementiere in `lib/data/logging/` eine Version auf Basis `logging` mit Ringpuffer (2000 Einträge), Dateirotation (3 × 1 MB, in `getApplicationSupportDirectory()`), Release-Level `info`, Debug-Level `debug`, Redaction-Hook (keine personenbezogenen Daten). Registriere globale Fehler-Handler (`FlutterError.onError`, `PlatformDispatcher.onError`). Methode `exportLogFile()` liefert eine Datei für das Share-Sheet (UI kommt in M8.10).
**Fertig wenn:** Tests für Rotation/Ringpuffer, ein erzwungener Fehler landet im Log.

### M0.6 DECISIONS.md und Docs
**Prompt:** Erzeuge `DECISIONS.md` (Format aus agents.md §7), `docs/legal/legal_status.md` (Stand-Datum, Änderungsprotokoll, leere Tabelle „CanG-Regeländerungen“), `docs/legal/licenses.md`, `docs/content_review/README.md` (Review-Prozess aus M6.1). Trage die TBD-Defaults aus agents.md §11 ein.
**Fertig wenn:** Alle Dateien vorhanden und verlinkt.

**Phasen-Check M0:** GitHub Actions: Quality Checks und APK-Build grün → APK-Artefakt auf Android-Testgerät installieren und starten → Guardrail-Negativtest schlägt in CI erwartungsgemäß fehl.

---

## Phase M1 – Core-Fundament (Zeitquelle, Zufall, Spielstand)

### M1.1 Zeit-Abstraktionen
**Prompt:** Implementiere in `lib/core/time/`: `abstract interface class Clock { DateTime nowUtc(); }`, `SystemClock`, `FakeClock` (für Tests, manuell vorstellbar). Hilfsfunktion `LocalTimeView` zum Umrechnen von UTC in lokale Zeit (Zeitzonen-Offset wird injiziert, nicht `DateTime.toLocal()` im Core, damit Tests deterministisch bleiben). Konstante `kSimStep = Duration(minutes: 1)`.
**Fertig wenn:** Tests für DST-Übergänge (Offset-Wechsel) und Zeit-zurück-Fall.

### M1.2 SeededRng
**Prompt:** Implementiere `SeededRng` (PCG32 oder xorshift128+) mit `nextDouble()`, `nextInt(max)`, `chance(p)`, `gaussian()`, `fork(label)` für unabhängige Teil-Streams. Zustand serialisierbar (`toJson/fromJson`). Dokumentiere, dass alle Zufälle im Core nur darüber laufen.
**Fertig wenn:** Gleicher Seed = gleiche Folge; Zustand nach Serialisierung setzt Folge fort; Verteilungstest (Mittelwert/Varianz).

### M1.3 Spielstand-Modell, JSON, Migrationen
**Prompt:** Definiere immutable `GameState` in `lib/core/state/` mit: `schemaVersion`, `createdAtUtc`, `lastSeenUtc`, `rng`, `settings` (Sprache, Prüfung an/aus, Zeitfaktor-Präferenz, Erinnerungsintervall), `player` (Aussehen, Job), `wallet` (Coins), `inventory`, `unlocks` (Kursfortschritt, Kategorien), `room` (Zelt, Equipment, Pflanzen-Slots max. 3), `plants`, `harvests` (Lager inkl. Trockengewicht), `journal`, `progress` (XP-Felder vorbereitet, leer). Handgeschriebenes `toJson/fromJson` (kein Codegen). Baue `Migrator` mit Versionskette `v1→v2…` und Beispielmigration. Dokumentiere Schema in `docs/architecture/save_schema.md`.
**Fertig wenn:** Roundtrip-Test, Migrationstest mit eingefrorener v1-JSON-Datei, unbekannte Felder werden toleriert, zu neue Version wird sauber abgelehnt.

### M1.4 SaveRepository (atomar, mit .bak)
**Prompt:** In `lib/data/save/`: `SaveRepository` mit `load()`, `save(GameState)`, `exportToFile()`, `importFromFile()`. Atomares Schreiben (Temp → flush → rename), `.bak` des vorherigen Stands, Korruptionserkennung (Parse-Fehler/Prüfsumme) mit Fallback auf `.bak` und Ereignis `GameEvent.saveRecovered`. Speichern debounced (60 s im Vordergrund), sofort bei App-Pause und wichtigen Ereignissen (über Interface `SaveTrigger`).
**Fertig wenn:** Tests mit simuliertem Abbruch mitten im Schreiben (Datei bleibt lesbar), Korruptionsfall, Import ungültiger Datei zeigt Fehler statt Absturz.

### M1.5 Android Auto Backup und Export/Import
**Prompt:** Konfiguriere in `AndroidManifest.xml` und `res/xml/`: `android:allowBackup="true"`, `android:dataExtractionRules` (Android 12+) und `android:fullBackupContent` (Android ≤ 11), die Spielstand und Logs einschließen sowie Cache und temporäre Dateien ausschließen. Teste mit `adb shell bmgr` laut Android-Doku und beschreibe die Schritte in `docs/quality/backup_test.md`. Nach Restore: Plausibilitätsprüfung der Zeitstempel (Zukunftsdatum, Zeitzonenwechsel, Gerätewechsel) und Hinweis-Event. Beachte 25-MB-Limit (Savegame bleibt weit darunter, Test).
**Fertig wenn:** Ein GitHub-Actions-Android-Emulator-Job weist das dokumentierte Backup-/Restore-Verfahren erfolgreich nach; die Savegame-Größe wird im Log ausgegeben. Bis dieser CI-Job existiert und grün ist, bleibt der reale Restore-Test offen.

### M1.6 GameEvent-System
**Prompt:** Definiere `sealed class GameEvent` in `lib/core/events/` (Message-Key + typisierte Parameter, Schweregrad, optional `learnLinkId`). Beispiele: `PlantStageChanged`, `PlantDied(cause)`, `HarvestReady`, `SaveRecovered`, `OfflineSummary`, `SurplusDisposed`. Die UI mappt Event → ARB-Key. Keine Strings im Core.
**Fertig wenn:** Exhaustive-Switch-Test in UI-Mapper, Check M0.3 grün.

**Phasen-Check M1:** Spielstand speichern, App killen, laden; JSON-Datei beschädigen, Fallback beobachten.

---

## Phase M2 – Zeit, Boost-Modell, Offline, Schichten

### M2.1 Simulations-Uhr
**Prompt:** Implementiere `SimClock` in `lib/core/time/`: hält `simNow` und `accumulator`. `advance(Duration simElapsed, void Function(Duration step) onStep)` ruft `onStep(kSimStep)` für jeden vollen Schritt auf und behält den Rest. Kein Zugriff auf reale Zeit.
**Fertig wenn:** `advance(1h)` ergibt identisch viele Schritte wie 60 × `advance(1min)`; Reste addieren sich korrekt; Property-Test mit zufälligen Chunk-Größen.

### M2.2 Speed-Faktor und Boost-Modell (Domäne)
**Prompt:** `enum SpeedFactor {x1, x2, x3, x4, x6, x10}`; `BoostState {factor, startsAtUtc, endsAtUtc}`; `TimeSettings {permanentFactor (x1 oder x2), activeBoost?}`. `TimeController.segments(fromUtc, toUtc, settings)` liefert Liste `TimeSegment(realDelta, factor)`, geteilt an Boost-Ende. Der aktive Faktor ist das Maximum aus `permanentFactor` und Boost-Faktor (nicht multiplikativ). Keine Kauf-/Ad-Logik (kommt in F2). Boost-Ablauf wird als `GameEvent` gemeldet.
**Fertig wenn:** Tests: Boost endet mitten im Offline-Zeitraum, Boost überspannt Mitternacht, zwei Boosts nicht stapelbar (Ersatz mit Bestätigung durch UI), Zeitzone-unabhängig.

### M2.3 Offline-Nachholen
**Prompt:** `CatchUpService.run(state, nowUtc)`: berechnet `realDelta = clamp(now - lastSeen, 0, maxCatchUp)`, teilt per `TimeController`, ruft Simulation je Segment mit `simElapsed = realDelta × Faktor`. Liefert neuen State plus `OfflineSummary` (verstrichene Real-/Simzeit, Phasenwechsel, Warnungen, Tod, verdiente Schicht-Coins). Läuft im Hintergrund-Isolate/Chunks, wenn Dauer > Schwelle (Messung im Test; Ziel < 1 s für 30 Tage). Rückwärts laufende Uhr: Delta 0 + Warn-Event.
**Fertig wenn:** Test „1 Tag Offline gleich 1 Tag live getickt“; Performance-Test; Cap-Test; Boost+Offline-Test.

### M2.4 Arbeitszeit-Kalender
**Prompt:** In `lib/core/jobs/`: `JobDef {id, shiftStart, shiftEnd, payPerShift}` (MVP: ein Job, Modell für mehrere), `JobSchedule.availability(localTime)` → `PlayerAvailability.{atHome, atWork}`; werktags (Mo–Fr) ist der Charakter 8 h bei der Arbeit, am Wochenende zuhause. Lokale Zeit wird injiziert (M1.1). Schichtlohn wird pro abgeschlossener Schicht gutgeschrieben (auch offline). Jobwechsel-API vorbereiten (`JobChangePolicy`: Mitte der Schicht = 50 % Lohn + 48 h Sperre, Defaults in DECISIONS).
**Fertig wenn:** Tests für Wochentage, Schichten über Mitternacht (Nachtschicht), Zeitumstellung, Offline-Lohnberechnung.

### M2.5 Lifecycle-Service
**Prompt:** In `lib/app/`: `AppLifecycleService` (WidgetsBindingObserver): bei `resumed` → `CatchUpService`, Zusammenfassung-Event; bei `paused/detached` → `lastSeenUtc` setzen und speichern. Verhindere doppelte Ausführung (Re-Entrancy-Guard). Foreground-Ticker: Zeit pro Sekunde über `TimeController` → Simulation (nur wenn Szene sichtbar; Rechenstand bleibt konsistent).
**Fertig wenn:** Widget-Test mit simuliertem Lifecycle; Debug-Log zeigt Nachholen.

**Phasen-Check M2:** Debug: Zeit 3 Tage vorstellen → Nachholen → Zusammenfassung. 2x-Faktor aktivieren und Pflanzenalter vergleichen.

---

## Phase M3 – Simulation (Pflanze, Klima, Fehler)

### M3.1 Genetik-Daten und Phänotypen
**Prompt:** In `lib/core/sim/genetics/`: `StrainDef {id, nameKey, type (regular|feminized|auto), floweringDays, vegRecommendedDays, yieldFactor, potencyFactor, terpeneProfile, heightFactor, stressTolerance, moldSusceptibility, price tier}` und `Phenotype {…}` als Abweichung (± Bandbreite je Strain) aus Seed-RNG. Lade Strains aus `assets/data/strains.json` mit Feldern `status` und `reviewNote` (COMPLIANCE §4). **Beim Start nur 6 Sorten mit Status `approved` oder fiktive Phantasienamen.** Keimrate: realistisch < 100 % (Default 85–95 %, abhängig von Keimbedingungen), Regular-Samen mit 50 % männlich (Gender-Event; Behandlung der Männchen in F8/F5, im MVP nur feminisiert + auto im Katalog).
**Fertig wenn:** Gleicher Seed → gleicher Phänotyp; Tests für Verteilung/Bandbreiten; Strain-Datei validiert (Schema-Test).

### M3.2 Raum- und Zeltklima
**Prompt:** `lib/core/sim/climate/`: `RoomClimate` (Basis Temperatur/Luftfeuchte der Wohnung, Tagesgang über Sim-Zeit, Saison optional), `TentClimate` aus Raum + Lampenwärme + Abluft-Leistung (Zelt-Volumen vs. Luftdurchsatz) + Umluft + Pflanzen-Transpiration. Equipment-Modelle (Basis-Tier): LED-Lampe (Watt, Effizienz, Wärme), Abluft (m³/h), AKF (Geruch, Strömungswiderstand), Umluft, Thermo-/Hygrometer (Messfehler ± klein, damit Messen sinnvoll bleibt), Zeitschaltuhr. Alle Werte in `lib/core/config/climate_config.dart`. Referenzwerte aus ANFORDERUNGEN §5, Defaults in DECISIONS (TBD).
**Fertig wenn:** Szenario-Tests („zu kleine Abluft → Hitze“, „Lampe aus → Temperatur fällt“); Werte bleiben in Grenzen (Invarianten).

### M3.3 Pflanzenphysiologie
**Prompt:** `lib/core/sim/plant/`: `Plant {id, strainId, phenotype, stage, ageSim, size, rootHealth, substrate (moisture, nutrients, pH-Platzhalter), potSize, careHistory}` und Phasen (Samen → Keimung → Sämling → Wachstum → Vorblüte → Blüte → Reife; Auto: feste Zeitachse). Wachstum hängt von Licht (Lichtmenge × Abstand), Temperatur, Luftfeuchte, Wasser, Nährstoffen ab. Verbrauch: Wasser nach Größe/Temperatur/Luftfeuchte/Licht; Nährstoffe nach Phase. Substrat „vorgedüngt“ vs. „leicht“ (Nährstoffvorrat). Blütephase wird bei Photoperiod-Sorten durch 12/12-Lichtzyklus ausgelöst (Spielerentscheidung!). `careHistory` sammelt Zeit im optimalen Bereich je Phase (für Qualität in M4.3).
**Fertig wenn:** Szenario-Tests (perfekte Pflege durchläuft alle Phasen, 12/12-Umstellung löst Blüte aus, Auto blüht ohne Umstellung); Determinismus- und Chunking-Tests.

### M3.4 Gesundheit, Stress, Fehlerbilder, Tod
**Prompt:** `PlantHealth {health 0–100, stress 0–100}`. Stress-Quellen: Unter-/Überwässerung, Mangel, Überschuss (Nährstoffbrand), Hitze, Kälte, zu hohe/niedrige Luftfeuchte, Licht zu nah. Schimmel: Wahrscheinlichkeit steigt bei Luftfeuchte > Schwelle in Blüte + schlechter Luftzirkulation (RNG-gesteuert, Strain-Anfälligkeit). `enum DeathCause {neglect, rootRot, nutrientBurn, mold, heat, other}`. Tod, wenn Gesundheit 0 oder Wasser zu lange 0 (Schwellen in Config). Jede Todesursache erzeugt `PlantDied(cause, contributingFactors)`.
**Fertig wenn:** Szenario-Tests: 5 Tage nicht gießen (bei 1x) → welk, später Tod; Dauerüberwässerung → Wurzelprobleme; Schimmel nur unter passenden Bedingungen; Gesundheit regeneriert langsam bei guten Bedingungen.

### M3.5 Spieleraktionen
**Prompt:** `PlayerActions` in `lib/core/sim/actions/`: `water(plantId, amountMl)`, `feed(plantId, fertilizerId, dose)`, `setLightSchedule(onHour, offHour)`, `setLampHeight`, `setFan(level)`, `plantSeed(slot, seed, pot, substrate)` (respektiert max. 3 lebende Pflanzen laut `cang_rules.dart`), `harvest(plantId)`, `removeDeadPlant`. Jede Aktion validiert Voraussetzungen (Equipment vorhanden, Spieler zuhause laut JobSchedule, Kategorie freigeschaltet) und gibt `ActionResult` (Erfolg/Grund) plus Events zurück. Anlegen von `lib/core/legal/cang_rules.dart` (Konstanten: 25 g, 50 g, 60 g, 3 Pflanzen, Stand-Datum).
**Fertig wenn:** Test: 4. Pflanze wird abgelehnt (Lerntext-Key), Aktion während Schicht abgelehnt, doppelte Ausführung idempotent.

### M3.6 Diagnose-API
**Prompt:** `Diagnosis.forPlant(plant, climate)` liefert sichtbare Symptome als Enum-Liste (`droopy`, `crispyTips`, `yellowLowerLeaves`, `clawing`, `whiteFuzz` …) mit `confidence` und Link auf Lerninhalt-ID. Symptome sind eindeutig genug, dass richtige Diagnose möglich, aber nicht trivial (mehrdeutige Fälle wie Über-/Unterwässerung). Keine Textausgabe im Core.
**Fertig wenn:** Zuordnungstests Ursache → Symptom, Mehrdeutigkeit dokumentiert.

### M3.7 Balancing-Harness (CLI)
**Prompt:** `tool/sim_balance.dart`: simuliert komplette Grows (Keimung bis Curing) für Strategien: perfekt, solide, nachlässig, immer zu viel Wasser, zu hohe Luftfeuchte, Nährstoffbrand. Gibt Tabelle (Ertrag g, Score, Todesrate, Dauer) über 200 Seeds aus. Dient zum Einstellen der TBD-Werte (Ertragsrahmen aus ANFORDERUNGEN §5).
**Fertig wenn:** Reproduzierbare Ausgabe, Ergebnisse in `docs/balance_report.md`, Defaults nachjustiert.

**Phasen-Check M3:** Harness-Report ansehen: perfekte Strategie liefert Basis-Ertrag im Zielrahmen, nachlässige Strategie stirbt/liefert wenig.

---

## Phase M4 – Ernte, Nachernte, CanG-Besitz, Auswertungen

### M4.1 `calculateHarvest`
**Prompt:** `HarvestResult calculateHarvest({plant, strain, phenotype, equipment, careHistory, ripeness})` in `lib/core/sim/harvest/`. Nasse Menge aus: Lichtenergie über den Grow (Watt × Effizienz × Stunden × Abdeckung), Genetik-Ertragsfaktor, Pflege (Zeit im optimalen Bereich je Phase, gewichtet), Stressstrafen, Pflanzenzahl/Topfgröße. Erntezeitpunkt (`ripeness` 0–1 aus Trichom-Modell: klar/milchig/bernstein) beeinflusst Ertrag und Qualitätsprofil. **Alle Koeffizienten in `harvest_config.dart`, TBD in DECISIONS.** Zielrahmen: Basis-Setup 20–45 g trocken bei guter Pflege, mittleres Setup 50–90 g (Anpassung in M3.7).
**Fertig wenn:** Tests: monotone Zusammenhänge (mehr Licht/Pflege → mehr Ertrag), Unter-/Überreife senkt Qualität, Determinismus.

### M4.2 Trocknung und Curing
**Prompt:** `DryingBatch`/`CuringJar`: Trocknung 7–14 Sim-Tage bei Temperatur/Luftfeuchte des Trockenorts (Wohnung/Zelt/Trockennetz), Gewichtsverlust bis ca. 15–25 % des Nassgewichts; Fehler: zu schnell/zu feucht → Qualitätsverlust bzw. Schimmelrisiko. Curing im Glas: Luftfeuchte im Glas, tägliches Lüften in den ersten Tagen (Spieleraktion `burpJar`), 2–8 Wochen verbessern Qualität (abnehmender Ertrag der Verbesserung). Trockengewicht wird im Lager geführt.
**Fertig wenn:** Szenario-Tests (zu feucht → Schimmel, zu schnell → Qualitätsabzug, Curing verbessert), Chunking-Test.

### M4.3 Qualitätsscore und Ernte-Report

**Status 10.12.2026:** Implementiert in `lib/core/sim/harvest/harvest_report.dart`; sechs gewichtete Komponenten, Score 0–100, Sterneschwellen und deduplizierte Lernempfehlungen sind zentral konfiguriert. Lerninhalts-IDs sind Verträge für die noch folgende Kurs-Engine.
**Prompt:** `QualityBreakdown {genetics, care, harvestTiming, dryCure, cleanliness, equipment}` → Gesamtscore 0–100 und 1–5 Sterne (Schwellen in Config). `HarvestReport` mit Komponenten, Ertrag, Dauer, Fehlerliste und **Lernempfehlungen** (Lerninhalt-IDs, abgeleitet aus den schwächsten Komponenten und Ereignissen).
**Fertig wenn:** Tests: Gewichtung ergibt 0–100; Empfehlung zeigt auf passenden Lerninhalt je Komponente.

### M4.4 CanG-Besitzlogik und `disposeSurplus()`

**Status 10.12.2026:** Implementiert in `lib/core/legal/possession_policy.dart`; 50-g-/60-g-Stufen, inklusive Blätter gerechnetes Trockengewicht und explizite Aufbewahrungsauswahl pro Ernte. UI-Dialog und Lagerintegration folgen in M8.
**Prompt:** In `lib/core/legal/`: `PossessionStatus` aus getrocknetem Gesamtgewicht (inkl. Blätter) mit Stufen: `legal (≤50 g)`, `administrativeOffense (50–60 g)`, `criminal (>60 g)` plus Warnereignisse. Funktion `disposeSurplus(state)`: reduziert Lager auf maximal 50 g; Auswahl des Teils (Spieler wählt, was bleibt); erzeugt `SurplusDisposed`-Event mit Lerntext-Keys (Vernichtung, Schutz vor Zugriff Dritter, lokale Vorgaben). Ernteabfälle (Stängel, Wurzeln, große Blätter) werden separat entsorgt (`disposeWaste`). **Im MVP gibt es keine Sanktionen und keine Weitergabe-Funktion**; bei >60 g unbehandelt zeigt das Spiel Warnungen und blockiert „Ernte abschließen“, bis der Überschuss entsorgt ist (Lernmoment, keine Strafe). Rechtswerte nur aus `cang_rules.dart`.
**Fertig wenn:** Tests für alle Schwellen, Blätter zählen mit, Entsorgung ändert Lager exakt; kein Code mit verbotenen Wörtern (Check).

### M4.5 Tod-Auswertung

**Status 10.12.2026:** Implementiert in `lib/core/sim/harvest/death_report.dart`; Ursache, letzte sieben Simulationstage, Top-3-Faktoren und Lernlinks werden deterministisch aufbereitet. UI und Journal-Anbindung folgen in M8.
**Prompt:** `DeathReport` aus `PlantDied`: Ursache, Zeitachse der letzten Tage (Wasser, Temperatur, Luftfeuchte, Stress), Top-3 Faktoren und passende Lerninhalte. Mapping-Tabelle `assets/data/death_learning_map.json` (Ursache → Kursteil/Abschnitt-IDs). Nach Tod: Optionen „Auswertung ansehen“, „Neuen Grow starten“ (Pflanze entfernen).
**Fertig wenn:** Mapping validiert (alle IDs existieren), Tests je Todesursache.

### M4.6 Grow-Tagebuch

**Status 10.12.2026:** Implementiert in `lib/core/journal/grow_journal.dart`; 2 Samples/Simulationstag, Events, Aktionen, Bildreferenzen, JSON-Roundtrip und 200-Tage-/200-KiB-Test vorhanden. Diagramm-UI folgt in M8.
**Prompt:** `JournalEntry`-Modell und `Journal` pro Grow: stündliche/tägliche Messwerte (Temperatur, Luftfeuchte, Wasser, Stress) in verdichteter Form (maximal ~2 Punkte/Tag, Größenlimit wegen Backup 25 MB), Ereignisse, Spieleraktionen, Fotos/Phasenbilder-IDs. API für Diagramme (UI in M8.7).
**Fertig wenn:** Speicherbedarf pro Grow < 200 KB (Test), Roundtrip-Test.

**Phasen-Check M4:** Harness: Ernte → Trocknung → Curing → Report; >50 g Ernte → Entsorgung erzwungen.

---

## Phase M5 – Kurs- und Prüfungs-Engine

### M5.1 Content-Modelle und Loader
**Status: implementiert auf `main`; CI-Nachweis ausstehend.**
**Umsetzung:** `lib/core/courses/course_models.dart` enthält Kurs-/Kursteil-/Abschnittsmodelle und den Validator (eindeutige IDs, Quellenpflicht, Release nur `approved`). `lib/data/content/course_content_loader.dart` liest Markdown mit Front Matter, validiert Pflichtfelder, lädt EN und fällt bei fehlendem EN mit Warn-Log auf DE zurück. `assets/content/` ist als Runtime-Asset-Verzeichnis registriert. Tests liegen unter `test/core/courses/` und `test/data/content/`.

**Prompt:** `lib/core/courses/`: `Course {id, type (basic|advanced|expert|seminar), track (indoor|outdoor|…), parts[]}`, `CoursePart {id, titleKey, base (Pflichtabschnitte), deepDive (optional), unlocksCategory, questionPoolId}`, `Section {id, kind, contentRef, reviewStatus, sources[]}`. Loader in `lib/data/content/` liest `assets/content/<lang>/<course>/<part>.md` mit Front-Matter (Titel, Lernziele, Quellen, Status). Fallback auf DE, wenn EN fehlt (mit Log-Warnung). Content-Validator prüft: IDs eindeutig, Quellenpflicht, nur `approved` im Release-Build.
**Fertig wenn:** Validator-Tests, Fallback-Test.

### M5.2 Fortschritt und Freischaltung

**Status 10.12.2026:** Implementiert: Fortschritt pro Kursteil, exam-on/off-Abschluss, Mapping `course_unlock_map.json`, idempotente Kategorie-Freischaltung, Folgekurse und Grow-Modus-Regel.
**Prompt:** `CourseProgress` (Abschnitte gelesen, „Verstanden“, Prüfungsstatus je Teil). `UnlockService`: bestandener Kursteil (oder – bei deaktivierter Prüfung – vollständig abgeschlossen) schaltet **genau eine** Kategorie frei laut `assets/data/course_unlock_map.json` (Tabelle aus ANFORDERUNGEN §7). Abschlussprüfung bestanden → `growModeUnlocked = true`. Folgekurse werden nur dann im Menü angeboten, wenn echte, vom Nutzer gelieferte und geprüfte Kursdaten dafür vorhanden und freigegeben sind; keine Dummy-Kurse oder fingierten „bald verfügbar“-Einträge.
**Fertig wenn:** Tests: Prüfung an/aus-Pfade, doppelte Freischaltung idempotent, Mapping vollständig (jede Kategorie genau einmal).

### M5.3 Prüfungs-Engine

**Status 10.12.2026:** Implementiert mit injizierter `Clock`, `SeededRng.fork` pro Versuch, validiertem Fragenpool (mindestens 15), ohne Wiederholung, randomisierter Antwortreihenfolge, 3-Minuten-Limit, 70-%-Grenze und Lernlinks. FakeClock-/Seed-Tests ergänzen.
**Prompt:** `ExamEngine`: zieht je Kursteil 3–5 zufällige Fragen aus dem Pool (≥ 15 Fragen; Pool-Größe wird validiert), ohne Wiederholungen innerhalb eines Versuchs, aufeinanderfolgende Versuche mischen neu; Antwortreihenfolge zufällig; Zeitlimit 3 Min. (Zeit kommt von außen als `Clock`, nicht von der Simulation); Bestehensgrenze 70 % (Config). Ergebnis enthält falsch beantwortete Fragen mit Lern-Link. Nichtbestehen = beliebig oft wiederholbar, keine Strafe.
**Fertig wenn:** Tests mit `FakeClock` für Zeitablauf, Seed-Tests für Fragenwahl, Pool zu klein → Validator schlägt an.

### M5.4 Prüfung deaktivierbar

**Status 10.12.2026:** Implementiert: persistentes Setting, alternative Abschlussregel ohne Prüfung, Hinweis in den Einstellungen; bereits freigeschaltete Kategorien bleiben erhalten.
**Prompt:** Setting `examsEnabled` (Default an). Bei aus: Kursteil gilt als abgeschlossen, wenn alle Basiswissen-Abschnitte bis zum Ende geöffnet und mit „Verstanden“ bestätigt wurden; Freischaltungen identisch. Wechsel der Einstellung ändert bereits erreichte Freischaltungen nicht (nur künftige Teile). Dokumentiere Verhalten in DECISIONS.
**Fertig wenn:** Tests für alle Kombinationen; UI-Hinweis-Key vorhanden.

### M5.5 Abschlussprüfung

**Status 10.12.2026:** Implementiert: 8 Fragen/5 Minuten aus Pool ≥30, erzwungene Abdeckung aller sieben Teile, 70-%-Grenze. Grow-Modus-Freigabe ist an alle sieben abgeschlossenen Teile und das bestandene Examen gekoppelt; der Übergang emittiert einmalig GrowModeUnlocked.
**Prompt:** Abschlussprüfung Indoor Basics: 8 Fragen aus separatem Pool (≥ 30 Fragen, Mischung aller 7 Teile), 5 Min., Bestehen 70 %. Bestehen setzt `growModeUnlocked`. Ohne Prüfung (Setting aus): alle 7 Teile abgeschlossen genügt.
**Fertig wenn:** Tests für beide Pfade, Wiederholung ohne Strafe, Event `GrowModeUnlocked`.

**Phasen-Check M5:** Engine- und Zustandsübergänge mit isolierten synthetischen Test-Fixtures testen, die ausschließlich in Tests liegen und niemals in App-/Release-Content eingebunden werden. Fachliche End-to-End-Abnahme ausschließlich mit dem vom Nutzer gelieferten, verifizierten Fragenpool.

---

## Phase M6 – Lerninhalte Indoor Basics (DE)

### M6.1 Prozess und Vorlage

**Status 10.12.2026:** Implementiert: Frontmatter-Template, verbindlicher Prompt, Review-Ablauf, Beispielteil `seeds_genetics.md` (needsReview) und mindestens drei unabhängige Quellen pro Kursteil.
**Prompt:** Lege `docs/content_review/` mit Vorlage `part_template.md` an: Front-Matter (id, Titel, Lernziele, mindestens drei unabhängige Quellen, `updatedAt`, `reviewStatus`, `learningGoals`), Abschnitt „Basiswissen“ (**nur das Wichtigste**, ca. 600–900 Wörter, kurze Absätze, Humor-Boxen „Merke“, Warn-Boxen „Fehler vermeiden“), Abschnitt „Vertiefung“ (optional, ca. 800–1200 Wörter). Schreibe einen KI-Prompt-Baustein für die Content-Erstellung (siehe unten) und einen Review-Prozess: (1) KI-Entwurf, (2) Faktencheck gegen mindestens drei unabhängige Quellen (Fachliteratur, Hersteller-/Hochschul-Quellen), (3) deine Freigabe, (4) Status `approved`. Zahlenangaben immer als Bereiche mit Quelle. **Keine Konsum-Aussagen, keine Gesundheits-/Wirkversprechen, keine Bezugsquellen, keine Marken.**
**Fertig wenn:** Vorlage und Prozess vorhanden; ein Beispielteil als Muster.

**KI-Prompt-Baustein (für die Content-Erstellung):**
> Schreibe für ein Lernspiel zum legalen Eigenanbau in Deutschland (KCanG, Stand 12/2026) den Kursteil „<Titel>“ als Basiswissen für Anfänger. Zielgruppe Erwachsene ab 18. Nenne nur das Wichtigste (600–900 Wörter), klare kurze Absätze, ein bis zwei humorvolle „Merke“-Boxen, eine „Fehler vermeiden“-Box, 3–5 Lernziele am Anfang. Zahlen als Bereiche. Keine Markennamen, keine Konsum- oder Wirkbeschreibungen, keine Gesundheitsversprechen, keine Hinweise auf Bezugsquellen. Weise bei Unsicherheit auf Quellen hin und liste am Ende 3 überprüfbare Quellen. Erzeuge zusätzlich 20 Multiple-Choice-Fragen (4 Antworten, genau eine richtig, kurze Erklärung, Schwierigkeit leicht/mittel) mit Verweis auf den Abschnitt.

### M6.2 Die sieben Kursteile (Basiswissen, nur Essentielles)
**Prompt:** Erstelle mit dem Baustein aus M6.1 die sieben Teile (jeweils Basiswissen + Vertiefung, DE) in `assets/content/de/indoor_basics/`. Pflicht-Lernziele je Teil:
1. **Seeds & Genetics:** Samen vs. Steckling; regular/feminisiert/autoflowering; Photoperiode vs. Auto; Keimung (feucht, warm, dunkel, Geduld, nicht jeder Samen keimt); Genotyp vs. Phänotyp; **Pflanzenlimit 3 und Zählung ab Einpflanzen**; Rechtslage Stecklinge kurz mit Stand-Datum.
2. **Erde & Töpfe:** leichte vs. vorgedüngte Erde; Drainage (Perlite); pH-Grundidee (ca. 6,0–6,5); Topfgröße (klein starten/umtopfen vs. direkt final); Stoff- vs. Plastiktopf.
3. **Licht:** Lichtzyklen 18/6 und 12/12; Abstand/Lichtstress; Watt vs. Fläche; Zeitschaltuhr; Lichtdichtigkeit in der Dunkelphase.
4. **Klima:** Temperatur und Luftfeuchte je Phase; Abluft, Umluft, Aktivkohlefilter; Schimmelvorbeugung; Messgeräte richtig platzieren; **Schutz vor Zugriff Dritter (Zeltschloss)**.
5. **Gießen:** wann (Topfgewicht/Fingerprobe); wie viel (Drainage anstreben); Wasserqualität/Temperatur; Überwässerung als Anfängerfehler Nr. 1; welk vs. „ertrunken“.
6. **Düngen:** N-P-K-Grundlagen; Wuchs- vs. Blütedünger; vorgedüngte Erde; „weniger ist mehr“; Nährstoffbrand vs. Mangel erkennen.
7. **Ernte:** Reifezeichen (Pistillen, Trichome mit Lupe); Erntezeitpunkt; Trocknen (Bedingungen, Dauer); Curing im Glas; Lagerung; **50-g-Besitzgrenze, Überschuss vernichten, Weitergabe verboten, Entsorgung**.
**Fertig wenn:** 7 Dateien `status: needsReview`, alle mit Quellen, Wortlisten-/Marken-Check grün.

### M6.3 Fragenpools
**Prompt:** Lege `assets/content/de/indoor_basics/questions/` an: je Kursteil ≥ 15 Fragen (Schwierigkeitsmix), Abschlusspool ≥ 30 Fragen. Jede Frage: `id`, `partId`, `sectionRef`, `text`, 4 Antworten, `correctIndex`, `explanation`, `difficulty`. Validator (M5.1) prüft Struktur und Duplikate.
**Fertig wenn:** Pools vollständig, Validator grün.

### M6.4 Review und Freigabe
**Prompt:** Erstelle `docs/content_review/checklist.md` (Fakten, Zahlen, Rechtsangaben mit Stand-Datum, Tonalität, Wortliste, Marken, Quellenqualität) und trage je Kursteil ein Review-Protokoll ein (Quelle, Prüfer, Datum). Setze `approved` erst nach deiner Freigabe. EN-Übersetzung ist ein separater Task vor Release (KI-Übersetzung + Review, ID `M6.5`).
**Fertig wenn:** Alle 7 Teile geprüft/approved oder offene Punkte dokumentiert.

---

## Phase M7 – Wirtschaft und Shop

### M7.1 Coins und Ledger
**Umsetzungsstand 13.12.2026:** Implementiert in `lib/core/economy/wallet.dart`. Credits sind auf Joblohn, Rewarded-Ad-Belohnung, IAP und Achievements begrenzt; Debits sind technisch ausschließlich als Shop-Kauf oder gesetzlicher Abzug möglich. Schema v7 speichert die Ledger-Historie.

**Prompt:** `Wallet` mit Kontostand und `Ledger` (Einnahmen/Ausgaben mit Grund-Enum: `jobPay`, `adReward` (F2), `iap` (F2), `shopPurchase`, `fine`, `achievement`). Methoden `credit`, `debit` (nie unter 0, Ergebnis `InsufficientFunds`). Coins sind **ausschließlich** für Shop und gesetzliche Abzüge nutzbar (G7): `debit` verlangt `SpendReason`, andere Gründe werden im Core abgelehnt. `startingMoney` aus Config (Default 500).
**Fertig wenn:** Tests inklusive Verbotsfälle (Boost/XP/Kurs lassen sich nicht über Wallet bezahlen).

### M7.2 Katalog und Kategorie-Gating
**Umsetzungsstand 13.12.2026:** Implementiert in `assets/data/catalog.json`, `lib/core/economy/shop_catalog.dart` und `lib/core/economy/shop_service.dart`. Das versionierte JSON enthält 23 virtuelle Artikel über alle sieben Indoor-Basics-Kategorien. `ShopCatalog.validateAgainstUnlockMap` prüft die Deckung mit der bestehenden Kursfreischaltung; `ShopService.canBuy` prüft Katalogmitgliedschaft, Kategorie und Wallet-Guthaben ohne Zustand zu verändern. Das markierte Pflicht-Startset kostet 457 Coins bei 500 Startcoins. Kauf/Abbuchung und Inventarplatzierung bleiben M7.4.

**Prompt:** `assets/data/catalog.json` mit `ShopItem {id, categoryId, nameKey, basePrice, specs…}`. Kategorien laut Mapping in ANFORDERUNGEN §7. Richtpreise (Coins, TBD): Zelt 90, LED-Lampe 120, Abluft 45, AKF 40, Umluft 15, Thermo-/Hygrometer 8, Zeitschaltuhr 8, Zeltschloss 10, Töpfe 10, Erde 15, Gießkanne 6, Dünger 20, Schere 6, Trockennetz 12, Gläser 10, Waage 15, Box 12, Samen 15–60. Summe Basis-Setup 457 (passt zum Startgeld 500). `ShopService.canBuy` prüft Freischaltung (Kategorie) + Guthaben.
**Fertig wenn:** Tests: gesperrte Kategorie kaufbar? Nein; Katalog-Schema-Test; Preissumme Basis-Setup ≤ `startingMoney`.
### M7.3 Angebotsrotation und Rabatte (ohne Server)
**Prompt:** Der MVP-Growshop enthält eine kleine, feste Auswahl der für den vollständigen Spielablauf benötigten Samen und Stecklinge. Keine wöchentlich wechselnde Großauswahl, keine Angebotsrotation und keine Rabattaktionen im MVP. Zusätzliche Sortimente sind nicht erforderlich.
**Fertig wenn:** Gleiche Woche = gleiches Angebot (Determinismus-Test), unterschiedliche Wochen unterscheiden sich, Rabatte reproduzierbar.

### M7.4 Kauf, Inventar, Platzierung
**Prompt:** `Inventory` und `purchase(item)` (Wallet-Abzug, Inventar-Eintrag). `equipItem(slot)`: Zelt, Lampe, Abluft, AKF, Umluft, Messgeräte, Töpfe usw. in die Wohnung/Zelt-Struktur legen; Kompatibilität (Zeltgröße vs. Lampe/Abluft) wird geprüft und mit Lern-Hinweis begründet. Verbrauchsmaterial (Erde, Dünger) hat Mengen/Reste. Equipment-Assets erhalten nur dann getrennte Shop- und Einbauansichten, wenn Perspektive, Maßstab oder Form dies erfordern (siehe ASSETS.md §4.4). Im MVP werden nur LED-Lampe (AUS/EIN) und Umluftventilator (Rotorframes, Drehzahl über Abspielrate) animiert; übriges Equipment bleibt statisch. Das Inventar/Equipment-Modell stellt die dafür benötigten Zustände bereit, damit Darstellung und Simulation synchron bleiben. Der MVP-Shop bleibt bei der festgelegten Grundausstattung; zusätzliche Produktvarianten und Preisklassen sind nicht Bestandteil des MVP.
**Fertig wenn:** Tests für Kompatibilität (zu große Lampe → Warnung, nicht Blocker), Verbrauchsabnahme.

### M7.5 Job-Einkommen (1 Job)
**Prompt:** Integriere `JobSchedule` (M2.4) mit einem MVP-Job (z. B. „Lagerhelfer“, Früh 06–14, 55 Coins/Schicht, TBD). Gutschrift am Schichtende, auch beim Offline-Nachholen; Zusammenfassung zeigt Verdienst. Jobwechsel-Policy (M2.4) vorbereitet, UI später.
**Fertig wenn:** Offline-Test mit 3 Tagen Arbeit, Wochenende ohne Lohn.

---

## Phase M8 – App-Shell und UI

### M8.0 Start-/Introanimation und App-Einstieg

**Prompt:** Implementiere eine eigenständige, vollständig codebasierte Startsequenz für GrowCrafter Academy. Sie zeigt Logo-/Titelaufbau, kurze Motion- und Übergangselemente sowie einen sauberen Übergang ins Hauptmenü. Animationen werden mit Flutter-Animationen/CustomPainter erstellt; keine externen Bilder, Videos, Lottie-Dateien oder Platzhaltergrafiken verwenden. Die Sequenz muss überspringbar sein, darf den App-Start nicht blockieren und respektiert Reduced-Motion/Accessibility. Einmal-pro-Session- bzw. Startverhalten wird festgelegt und getestet; keine unnötige Wiederholung beim Zurückkehren aus Untermenüs.
**Fertig wenn:** Ablauf, Skip, Reduced-Motion, Lifecycle-Unterbrechung und Übergang zum Menü per Widget-Test geprüft sind; keine Medien-Assets vorausgesetzt werden.
**Umsetzungsstand 13.12.2026:** IntroScreen ist implementiert (2,2 Sekunden, Skip, Reduced Motion, DE/EN, keine externen Assets). Lifecycle-Unterbrechung und Wiederaufnahme sind durch einen Widget-Test abgesichert; die Intro-Animation stoppt im Hintergrund und setzt nach Resume am gespeicherten Fortschritt fort.

### M8.1 Hauptmenü, Navigation und Design-System

> **Ist-Stand 13.12.2026:** Das Hauptmenü bietet Fortsetzen, Neues Spiel mit Überschreib-Bestätigung, Grow-Raum, Einstellungen und Beenden auf Android/iOS. Die nachgelagerte Academy-Shell zeigt das bestehende Live-Dashboard und eine responsive Navigation. Lernen, Shop und Tagebuch sind bis zur tatsächlichen Implementierung deaktiviert. M8.1 bleibt offen, bis alle realen Ziel-Screens/Funktionen und die vollständige Navigation vorhanden sind.

**Prompt:** Baue das vollständige GrowCrafter-Academy-Hauptmenü als codebasierte Landscape-Oberfläche (1920×1080 Referenz, responsive Skalierung): **Spiel fortsetzen**, **Neues Spiel**, **Lernen/Akademie**, **Grow starten bzw. Grow-Raum**, **Shop** (erst aktiv, wenn fachlich/technisch verfügbar), **Tagebuch/Statistiken**, **Einstellungen**, **Credits/Impressum** und **Beenden** (plattformkonform). Menüeinträge erhalten echte Navigation und definierte Freischalt-/Verfügbarkeitszustände; keine toten Buttons und keine Fake-Funktionen. Bei vorhandenem Savegame werden Fortsetzen und Neues Spiel mit klarer Bestätigung angeboten; bei fehlendem Savegame startet der definierte Erststart-/Onboarding-Flow. Hauptmenü und Dialoge werden vollständig in DE/EN lokalisiert, mit Tastatur-/Controller-/Touch-Fokus, Semantics und Reduced-Motion. Reine Flutter-/CustomPainter-Gestaltung, keine Platzhalterbilder oder nicht vorhandenen Assets.
**Fertig wenn:** Jeder Menüpunkt ist entweder funktionsfähig oder gemäß MVP-Scope nachvollziehbar deaktiviert; Savegame-Zustände, Navigation, Sprache, Querformat und Accessibility sind getestet.

### M8.1a Theme, Navigation und responsive Shell

**Prompt:** Definiere die vollständige Academy-Designsprache (Farbrollen, Typografie, Spacing, Button-/Card-/Dialogzustände, Fokus, Hover/Pressed/Disabled), Navigation und Screen-Container. Nutze Flutter-Komponenten und Code-Animationen; keine Ersatzgrafiken. Landscape-Canvas 1920×1080, Safe Areas, Telefon/Tablet/Foldable und unterschiedliche Fenstergrößen. Alle Touch-Ziele ≥48 dp.
**Fertig wenn:** Wiederverwendbare Komponenten und Navigationszustände vorhanden, Lint/Guardrails und Widget-Tests grün.

**Umsetzungsstand 13.12.2026:** `AcademyTheme` definiert die Comic-Farbrollen, explizite Fokus-/Hover-/Pressed-Farben und 48-dp-Mindestziele. `AcademyShellScreen` bindet das bestehende Dashboard ein, zeigt Coins live und bietet Grow-Raum-/Einstellungsaktionen. Seitennavigation ab 600 dp (kompakt bis 899 dp, beschriftet ab 900 dp), Bottom-Navigation unter 600 dp. Menü kehrt zum Hauptmenü zurück. Lernen/Shop/Tagebuch bleiben bewusst deaktiviert, bis die echten Module existieren; es wurden keine leeren Dummy-Screens angelegt. DE/EN, Semantics und Widget-Tests für breite/schmale Layouts, deaktivierte Ziele, Interaktionsfarben/Touch-Ziele, Einstellungen, Menü-Rückkehr und System-Back vorhanden. Routing über benannte `Navigator.pages` (`/intro`, `/menu`, `/home`, `/dashboard`, `/settings`, `/grow-room`) mit `NavigatorPopHandler`; Grow-Raum-Rückkehr behält Landscape. Die Shell nutzt den page-basierten Navigator-2-Stapel inklusive System-Back-Delegation. Gerichtete Pfeiltasten-Fokusnavigation ist umgesetzt; eine eigenständige Controller-D-Pad-Abnahme bleibt offen. Die jüngste Tastatur-Navigationskorrektur liegt in Commit `0e9dcf1`. **Offen:** echte spätere Modul-Screens und vollständige Navigation. Der aktuelle Quality-Run #65 ist an der Dart-Formatprüfung gescheitert; APK-Run #29 war erfolgreich, Run #30 endete mit `action_required`.



**Prompt:** `lib/ui/theme/` (Farben aus der Comic-Palette in ASSETS.md, Typografie mit lizenzfreier Schrift, Abstände, Buttons, Karten, Dialoge). Baue eine responsive Landscape-Shell: kompakte seitliche Navigation für Zuhause, Lernen, Shop, Tagebuch und Menü; der verbleibende Hauptbereich zeigt Szene bzw. Screen mit kompaktem HUD und kontextbezogenen Aktionen. Navigation mit `go_router` (begründen) oder `Navigator 2`. `LayoutBuilder`, Safe Areas und `ConstrainedBox` so einsetzen, dass Telefone im Querformat, Tablets, Foldables und veränderliche Fenstergrößen nicht überlaufen. Alle Screens barrierefrei (Semantics, Touch-Ziele ≥48 dp).
**Fertig wenn:** Screens-Skelette vorhanden, Lint/Check grün.

### M8.2 Altersabfrage, Rechtshinweis, Onboarding
**Prompt:** Erststart: Altersbestätigung „Ich bin mindestens 18 Jahre alt“ (nur Bool + Zeitstempel), Rechtshinweis (virtuelles Deutschland, KCanG, Stand-Datum, Lernspiel, kein Aufruf zu illegalen Handlungen), ausschließlich geprüfte und tatsächlich erreichbare Datenschutz-/Impressum-Seiten, kurzes Onboarding (Charakter, Sprache). Fehlen die finalen Rechts-/Kontaktseiten, wird die Funktion bis zur Bereitstellung nicht als fertig markiert; keine toten Platzhalter-Links. Ablehnung → App-Hinweis, keine Daten speichern.
**Umsetzungsstand 15.12.2026:** Altersabfrage speichert nur Bestätigungs-Bool und UTC-Zeitstempel; Ablehnung speichert keine Altersbestätigung. Der Rechtshinweis enthält KCanG-/Lernspieltext und Rechtsstand, verlangt eine aktive Bestätigung und unterstützt die Sprachauswahl. Widget-Tests decken Altersabfrage und Rechtshinweis-Bestätigung/Sprachwechsel ab. Die Charakterauswahl ist jetzt in den Erststart integriert: drei DE/EN-Profile, Pflichtauswahl, persistente stabile `characterId`, Wiederherstellung gespeicherter Auswahl und Übernahme beim Start eines neuen Spielstands. Die Auswahl ist auf kleinen Displays scrollbar; Widget-Tests prüfen Auswahl, Pflichtbestätigung und Wiederherstellung. **Offen:** finale, tatsächlich erreichbare Datenschutz-/Impressumsseiten und Kontaktangaben; bis dahin bleibt M8.2 teilweise umgesetzt.

**Fertig wenn:** Widget-Tests, Flow ohne Absturz bei Ablehnung.

### M8.3 Hauptmenü und HUD
**Implementierungsstand 15.12.2026:** Die Topbar zeigt den Wallet-Stand, die reale lokale Uhrzeit (aus dem UTC-Zeitstempel des Foreground-Tickers), den permanenten Zeitfaktor und bei diagnostizierten Symptomen lebender Pflanzen ein Aufmerksamkeitssymbol. Das Symbol verwendet `Diagnosis.forPlant` mit den aktuellen Zelt-/Raumklimawerten; es löst keine Push-Nachricht aus. Der x1/x2-Umschalter bleibt in den Einstellungen. Der neue Widget-Test prüft Uhrzeit, Zeitfaktor und Aufmerksamkeitshinweis. Quality Checks #374 bestätigen Formatierung, Analyse, Tests und Core-Coverage. Die Messung des Frame-Timings auf einem Zielgerät bleibt als Performance-Abnahme offen.

**Prompt:** HUD: Coins, Zeitfaktor, Uhrzeit (real), Aufgabenhinweise („Pflanze braucht Aufmerksamkeit“ als Symbol im HUD, keine Push). Zeitfaktor-Umschalter (1x/2x) im Menü (Boosts erst in F2).
**Fertig wenn:** HUD aktualisiert sich ohne Frame-Drops.

### M8.4 eBook-Reader
**Prompt:** Implementiere den Reader technisch für die vereinbarten Content-Modelle: Basiswissen/Vertiefung als Tabs, Fortschrittsanzeige, Schriftgröße, Dark-Mode, „Verstanden“-Button je Pflichtabschnitt und Lesezeichen. Inhalte werden ausschließlich aus den vom Nutzer gelieferten und freigegebenen Kursdateien geladen. Keine Demo-Kapitel, Beispieltexte oder Dummy-Inhalte anlegen. Offline und schnelle Ladezeit sicherstellen.
**Fertig wenn:** Renderer/Navigation/Progression mit validierten echten Kursinhalten funktionieren; bis zur Content-Übergabe bleibt die fachliche Abnahme offen.

### M8.5 Prüfungs-UI
**Prompt:** Implementiere den Prüfungsablauf gegen die bestehende Exam-Engine: Frage-für-Frage, Timer, Fortschritt, Ergebnisseite mit falschen Antworten und Lern-Link; Wiederholen jederzeit; Ablauf bei Hintergrund-Wechsel (Timer pausiert nicht, Hinweis). Respektiere `examsEnabled`. Verwende ausschließlich die vom Nutzer bereitgestellten, verifizierten Fragenpools. Keine erfundenen Testfragen oder Beispieldatensätze.
**Fertig wenn:** UI- und Zustandsübergänge getestet sind; fachliche End-to-End-Abnahme erfolgt mit dem echten, freigegebenen Fragenpool nach dessen Übergabe.

### M8.6 Shop-UI
**Implementierungsstand 15.12.2026:** Vollständig umgesetzt und CI-validiert. Der Screen ist in die Academy-Navigation integriert und bietet sieben Kategorien mit Kurs-Sperrhinweisen, Artikelkarten mit Preisen/Spezifikationen, Kaufbestätigung, atomare Wallet-/Inventar-Anbindung über `ShopService`, Inventaransicht sowie Platzierung vorhandener Ausrüstung. Regressionstests decken gesperrte Kategorien, Kauf, Platzierung und leeres Inventar ab. Quality Checks #49459352518 und Android Release APK Build #49459352597 sind auf Commit `c7b43c2` erfolgreich. Die technische Definition of Done ist erfüllt.

**Prompt:** Growshop-Screen: Kategorien (gesperrte mit Hinweis auf den Kursteil), Artikelkarten (Preis in Coins, erforderliche Spezifikationen), Kauf-Dialog, Inventar-Ansicht. Keine Angebots- oder Rabattmechanik im MVP. Keine echten Marken oder Hersteller erforderlich.
**Fertig wenn:** Kauf-Flow vollständig, gesperrte Kategorie zeigt „Kursteil X abschließen“.

### M8.7 Pflanzen- und Zelt-Management
**Implementierungsstand 15.12.2026:** Implementiert und CI-validiert. Der Grow-Room-Screen zeigt bis zu drei Slots, Pflanzenphase/-alter, Gesundheit, Stress, Feuchtigkeit, Nährstoffe und Diagnose-Symptome. Gießmenge ist einstellbar; Gießen und Düngen rufen die vorhandenen `PlayerActions` auf. Timer, LED-Lampenabstand und Abluft-/Umluftlüfter sind über die vorhandenen Equipment-Actions steuerbar. Klimawerte werden angezeigt. `SimulationEngine` schreibt in 12-Stunden-Abständen Umwelt-/Pflanzenstatus-Samples in `GrowJournal`; die UI visualisiert den Verlauf und listet die letzten Aktionen. Die Schichtprüfung verwendet `ActionContext` mit optional injizierter `JobDef`: Während einer gültigen Schicht sind Aktionen gesperrt, nach Schichtende wieder verfügbar. Ohne passende Jobdefinition bleibt sie fail-safe gesperrt; die Jobauswahl-/Definitionsanbindung folgt mit M8.2. Tests decken Pflegeaktion, Geräte-Controls, Diagnose, Schicht-Lock/Unlock und Journal-Persistenz ab. Quality Checks #49465522881 und Android APK Build #49465329368 erfolgreich.

**Prompt:** Zelt-Detail: Slots (max. 3), Pflanzenkarte (Phase, Alter, Gesundheit, Stress, Wasser, Nährstoffe, Diagnose-Symptome), Aktionen (gießen mit Menge, düngen, Lichtzyklus, Lampenhöhe, Lüfter), Klimawerte (Thermo/Hygro), Tagebuch-Diagramme. Aktionen während der Arbeitsschicht gesperrt (Hinweis).
**Fertig wenn:** Alle Aktionen aus M3.5 bedienbar, Sperre sichtbar.

### M8.8 Offline-Zusammenfassung und Tod-Auswertung
**Implementierungsstand 15.12.2026:** Technisch implementiert und in `MyApp` integriert. Der Offline-Dialog zeigt Real-/Simzeit, Phasenwechsel, Warnungen und Verdienst. Der Todesbericht zeigt Zeitachse, Ursachen und Lernlink-Buttons sowie „Neuen Grow starten“. Die Lernlink-Aktion zeigt bis zur Fertigstellung der Kurs-Screens aus M6 einen transparenten Hinweis; echte Kursnavigation bleibt daher blockiert.

**Prompt:** Dialog „Während du weg warst“ (Real-/Simzeit, Phasenwechsel, Warnungen, Verdienst). Tod-Screen mit Zeitachse, Ursachen und Link-Buttons zu Lerninhalten, „Neuen Grow starten“.
**Fertig wenn:** Screens zeigen korrekte Daten aus M2.3/M4.5.

### M8.9 Ernte, Report, Entsorgung
**Implementierungsstand 15.12.2026:** Technischer Flow implementiert und getestet: Ernte → Trocknung → Curing → Report (Score, Sterne, Komponenten und Lernempfehlungen) → Besitz-/Waagenanzeige → Überschussentsorgung → Abschluss; verdorbene Trocknungs-Chargen können separat als Abfall entsorgt werden. Prozesszustände `completed` und `disposed` sind terminal modelliert; `SurplusDisposed` und `HarvestReady` werden in die Event-Queue übernommen. Rechts-/Entsorgungsinformationen sind lokalisiert und verwenden die zentralen CanG-Schwellen. **Offen:** regulärer Trimm-/Pflanzenabfall besitzt noch kein eigenes Entstehungsmodell; die aktuelle Abfallentsorgung deckt nur verdorbene Chargen ab. Die konkreten Lerntexte und die Navigation zu M6-Kursen bleiben bis zur Freigabe der Nutzer-Recherche blockiert. M8.9 ist deshalb technisch weit fortgeschritten, aber inhaltlich noch nicht vollständig abgenommen.

**Prompt:** Ernte-Flow: ernten → Trocknung (Zeit/Bedingungen) → Curing-Gläser → Ernte-Report (Score, Sterne, Komponenten, Lernempfehlungen). Entsorgungs-Dialog für Überschuss und Abfälle mit Lern-Infos (CanG), Waage-Anzeige. „Ernte abschließen“ erst nach Entsorgung des Überschusses (M4.4).
**Fertig wenn:** Flow komplett spielbar, Lerntexte vorhanden.

### M8.10 Einstellungen
**Umsetzungsstand 14.12.2026:** Sprache, Prüfungsoption, persistente Simulationsgeschwindigkeit 1×/2×, zweistufig bestätigte Spielstandlöschung und Rechtsstandanzeige mit amtlicher Quelle/Prüfdatum sind umgesetzt. Log-Export, Spielstand-Export/Import, Erinnerungen, App-Version sowie Impressum/Datenschutz bleiben offen.

**Prompt:** Sprache, Prüfung an/aus, Zeitfaktor (1x/2x), **Erinnerung** (siehe M10.1), Log-Export (Share-Sheet), Spielstand-Export/Import, Rechtsstand-Anzeige (Datum), Impressum/Datenschutz, App-Version, Löschen des Spielstands (mit Doppelbestätigung).
**Fertig wenn:** Alle Optionen funktionieren und sind dokumentiert.

### M8.11 Barrierefreiheit und UX-Pass
**Prompt:** Textskalierung 1,3, Kontraste, Semantics-Labels, Farbenblind-Check (Icons + Text bei Gesundheit/Stress), Haptik sparsam. Behebe Funde.
**Fertig wenn:** Checkliste in `docs/a11y.md` abgehakt.

### M8.12 Audio-Assets: SFX, Geräte-Audio, Scene Audio und Samples
**Scope:** ausschließlich Soundeffekte, Geräte-/Zustandsaudio, Szenenambience und Vergleichs-Samples. Musik bleibt unangetastet.

**Verbindliche Spezifikation:** `assets/audio/AUDIO-ASSET-MATRIX.md` ist die vollständige Audio-Gap-Matrix. `assets/audio/AUDIO-IMPORT-BACKLOG.md` führt CC0-Importkandidaten und die Comedy-/Easter-Egg-Eventideen. Gesprochene NPC-Texte und Reaktionen werden ausschließlich über die separate TTS-Lösung erzeugt; es werden keine Stimmen oder Sprachaufnahmen beschafft. `assets/audio/README.md` enthält den tatsächlichen Bestand; `assets/audio/samples/README.md` und `docs/legal/licenses.md` dokumentieren Kandidaten und Quellen.

**Modulares Wiedergabemodell:** Das Spiel nutzt dynamische Bildsequenzen und Spielerinteraktionen; Audio wird durch typisierte Spiel-/UI-Events und Gerätezustände ausgelöst. Keine Video-Dateien als Audioquelle voraussetzen und keine einzige feste Szenenloop als Ersatz für die Geräuschkulisse verwenden. Trenne (1) Interaktions-One-Shots, (2) gerätebezogene Zustands-/Drehzahl-Layer und (3) zufällig ausgewählte, einzelne Umgebungsereignisse. Ein leiser Raumton ist optional und darf die Event-Pools nicht ersetzen.

**MVP-P0-Abdeckung:** Zelt-Reißverschluss auf/zu und Zeltstoff; unterschiedliche Umluft-/Clip- und Abluft-/Inline-Lüfter mit AUS/Start/mehreren Drehzahlstufen/Stop; Growcontroller-Tasten, Encoder, Beeps und Relais; Wohnungs- und Außen-Fußschritte; Gießaktionen. Lüfter dürfen nicht alle dieselbe Aufnahme nutzen. Drehzahlzustand und Rotorframe-Geschwindigkeit müssen synchron bleiben.

**Szenenpools:** `S03_wohnzimmer`, `S04_schlafzimmer`, `S05_schlafzimmer_growzelt`, `S01_growshop`, `S06_stadtstrasse_01`, `S07_stadtstrasse_02`, `S09_stadtpark`, `S10_job_lager` und `S11_entsorgung` erhalten jeweils passende Tages-/Nacht- oder Zustandsprofile mit mehreren unabhängigen Sample-Varianten. Stadt-, Shop- und Park-Szenen erhalten nur eine sehr leise, zurückhaltende Grundatmosphäre und wenige, separat adressierbare Einzelereignisse mit großzügigen Abständen. Keine dichten Großstadt-/Crowd-Aufnahmen als Dauerschleife. Auto-Vorbeifahrten, Vogelrufe, Stimmen, Fahrrad, Hund usw. sind eigene One-Shots. Hupen, Bremsen, Sirenen und ähnliche auffällige Sounds werden ausschließlich durch passende definierte Spielsituationen/NPC- oder Verkehrsereignisse ausgelöst, niemals beliebig als Zufalls-Hintergrund. Arbeitsplatz-Audio bleibt TBD, bis der konkrete Job-Ort/Jobtyp im MVP festgelegt ist.

**Event-System:** Ambient-Ereignisse sind strikt von Gameplay-/Scripted-Ereignissen getrennt. NPC-zu-NPC-Interaktionen bestehen aus testbaren Bedingungsketten (Nähe/Rolle/Zustand → Animation/Geste → optionaler separater Sound/Sprach-Babble → Reaktion). Easter Eggs werden über definierte Bedingungen (Ort, Zeit, Aktion/Fortschritt oder seltener Seed) ausgelöst, mit Once-Flags und Save-Persistenz; sie dürfen nicht ausschließlich von untestbarem Zufall abhängen. Scripted-/Gameplay-Events haben Vorrang vor Ambience.

**Randomizer:** Scene-Profil nach Szene/Tageszeit/optionalem Wetter und Gerätezustand; Sample-Metadaten mit Gewicht, Mindest-/Maximalabstand, Lautstärkebereich, Cooldown, Concurrency-Gruppe und Tags. Keine direkte Wiederholung desselben Clips, begrenzte gleichzeitige Ereignisse, Ducking unter Interaktions-SFX, Fade bei Szenenwechsel. Seeded/deterministische Tests für Auswahl, Cooldowns und Profilwechsel. SFX, Geräte-Audio und Ambience separat regelbar.

**Import und Freigabe:** Die erste Charge von 30 CC0-Kandidaten aus dem Audio-Import-Backlog ist in `assets/audio/sfx/` importiert (Fußschritte, Glas-Impacts, Türschließen, Soft-Fall). Die Upstream-Lizenzdeklaration und veröffentlichten SHA-256-Werte sind dokumentiert; Byte-Größen wurden gegen den Index geprüft. Vor Runtime-Freigabe stehen noch lokale SHA-256-Neuberechnung, vollständige Hörprüfung, ggf. Schnitt/Normalisierung und finaler Asset-QA-Status aus. HookSounds-Treffer bleiben Preview-Kandidaten, bis der Nutzer die konkreten Sounds ausgewählt hat. Erst danach Download-Link anfordern, Lizenz-/Planabdeckung für kommerzielle Game-Nutzung und Attribution prüfen, Nachweis dokumentieren, in OGG Vorbis konvertieren und technisch/hörend abnehmen. CC0-Samples bleiben getrennt von Runtime-Dateien, bis sie ebenfalls geprüft sind. Kein Kandidat wird allein aufgrund einer Katalogbeschreibung als final freigegeben.

**Fertig wenn:** Matrix vollständig umgesetzt oder jeder offene Punkt begründet zurückgestellt ist; alle Kerninteraktionen haben passende Event-Trigger; verschiedene Lüftertypen/-stufen klingen unterscheidbar; Schritte passen zu Untergrund und Laufanimation; Tag-/Nacht-Pools variieren ohne monotone Dauerschleife; Comedy-/Easter-Egg-Sounds sind separat und über explizite Trigger/Once-Flags steuerbar; keine Stimmen werden importiert; Randomizer hat No-repeat/Cooldown/Concurrency und deterministische Tests; Lizenz-/Quellnachweise, Lautheit, Clipping, Loop-Nähte und Mobile-Wiedergabe sind geprüft; CI ist grün.

---

## Phase M9 – Flame-Szenen

**Status 14.12.2026:** M9.1 ist prototypisch teilweise vorhanden (`GrowRoomGame`, `GrowRoomScreen`), aber Szenenmanager, Asset-Contracts/-Loader, Missing-Asset-Handling und Input-Routing fehlen. Die bestehende codegezeichnete Szene ist keine visuell freigegebene Endfassung; ihre Vereinbarkeit mit dem Verbot provisorischer Ersatzmotive ist vor Ausbau zu klären. M9.2–M9.6 benötigen für ihre visuelle Abnahme die jeweils freigegebenen Szenen-/Charakter-/Equipment-Assets.

### M9.1 Flame-Integration
**Prompt:** `GameWidget` und Szenen-Manager für `S01_growshop`, `S02_seedshop`, `S03_wohnzimmer`, `S04_schlafzimmer`, `S05_schlafzimmer_growzelt`, `S06_stadtstrasse_01`, `S07_stadtstrasse_02`, `S08_balkon`, `S09_stadtpark`, `S10_job_lager` und `S11_entsorgung` mit klaren Asset-Contracts, Layer-Reihenfolge, Ankern, Hitboxes und Viewport-Scaling aufsetzen. Das Spiel liest Zustand über Provider (nur Lesen) und sendet Aktionen als Intents an den Core (keine Regeln im Game). Kamera/Viewport auf Landscape-Canvas 1920×1080 (16:9) mit Safe-Area auslegen. Keine provisorischen Renderings oder Ersatzgrafiken erstellen; die visuelle Szene wird erst mit den freigegebenen Assets aufgebaut.
**Fertig wenn:** Szenenarchitektur, Asset-Lader, Fehler-/Missing-Asset-Handling und Input-Routing getestet sind; visuelle Abnahme erfolgt mit echten Assets.

### M9.2 `S03_wohnzimmer`, `S04_schlafzimmer` und `S05_schlafzimmer_growzelt`
**Prompt:** `S03_wohnzimmer` ist der Haupt-Wohnraum für Lernen (Tablet/E-Book), Freizeit und Easter Eggs. `S04_schlafzimmer` ist der private Indoor-Anbauraum und Standort des Growzelts. `S05_schlafzimmer_growzelt` ist die separate Pflegeansicht für bis zu drei Töpfe; sie zeigt Pflanzen, Equipment und Pflegeaktionen. Jede Szene nutzt die 1920×1080-Referenzfläche und hält HUD-/Touch-Bereiche frei. Die Szenen bleiben räumlich getrennt; die Growzelt-Innenansicht wird nur aus dem Schlafzimmer heraus geöffnet. Pflanzen-Sprites nach Namensschema `pflanze_<phase>_<zustand>.webp`; die Szene wird erst umgesetzt, wenn die erforderlichen freigegebenen Assets vorliegen. Keine Platzhalter oder prozeduralen Ersatzmotive. Equipment verwendet nur dann eine separate In-Game-Perspektive, wenn die Shop-Ansicht für Montage, Maßstab oder Form nicht passt. Im MVP zeigt die LED-Lampe AUS/EIN über zwei deckungsgleiche Zustandsbilder. Der Umluftventilator spielt Rotorframes abhängig von der eingestellten Drehzahl ab (bei 0 aus, höhere Stufe schneller); das Gehäuse bleibt stehen. Alle übrigen Equipment-Assets bleiben statisch. Flexschlauch und Stromkabel erhalten nur die tatsächlich benötigten Einbau-/Verlaufsformen. Displaywerte werden als dynamisches UI-Overlay gerendert. Interaktion per Tippen auf Objekte öffnet Panels (M8.7).
**Fertig wenn:** Alle Phasen/Zustände sichtbar, Tag/Nacht wechselt.

### M9.3 Charakter
**Prompt:** Charakter-Komponente nach Entscheidung des Asset-Spikes A1 (ASSETS.md §4.1): Teile-Puppe (Körperteile, Haare, Kleidung als Layer mit Tint) oder Frame-Sets. Animationen Stehen, Laufen, Interagieren (4–8 Frames bzw. Transform-Animation). Kleidung/Haare/Hautfarbe anpassbar. Charakter geht zum Zelt/Tablet/Biotonne; während der Arbeitszeit nicht in der Wohnung sichtbar.
**Fertig wenn:** Laufen/Stehen/Interagieren, Anpassung gespeichert.

### M9.4 `S01_growshop` – Growshop-Szene
**Prompt:** Integriere ausschließlich die freigegebenen Growshop-Assets: Clean Plate/Layer, Theke, Regale je Kategorie (Hotspots), Verkäufer-NPC und Zustände, Samenbank-Symbole und definierte Overlays. Verbinde die Hotspots mit dem fertigen Shop-UI (M8.6/M7.4). Dialoge nur aus freigegebenen lokalisierten ARB-Texten; keine improvisierten Fakten oder nicht abgestimmten Dialoginhalte.
**Startbedingung:** Alle benötigten Growshop-Assets liegen im Repository, sind durch die Asset-Pipeline verarbeitet und visuell freigegeben.
**Fertig wenn:** Szene mit echten Assets vollständig interaktiv und mit Shop/Inventar verbunden ist.

### M9.5 `S10_job_lager` – Job-Szene (Warenlager / Logistik)
**Prompt:** Während der Schicht zeigt die Hauptszene den Job-Ort (Hintergrund + Charakter-Animation), Wohnungsaktionen gesperrt, Lernen weiter möglich. Fortschrittsbalken der Schicht (lokale Uhr).
**Fertig wenn:** Wechsel zwischen Zuhause/Arbeit entspricht dem Kalender (M2.4).

### M9.6 `S11_entsorgung` – Entsorgungs-Station (Innenhof)
**Prompt:** Kurze Szene/Animation: Überschuss und Abfälle werden unbrauchbar gemacht (zerkleinern/vermischen) und in die Biotonne gebracht (Texte aus ARB, kein „Wegwerfen auf Straße“). Zeigt Lern-Eintrag „Warum?“ (CanG).
**Fertig wenn:** Szene wird nach `disposeSurplus` abgespielt, überspringbar.

---

## Phase M10 – Erinnerungen, Debug, Backup-UI

**Status 14.12.2026:** M10.1–M10.3 sind offen. Der technische Android-Backup/Restore-Workflow existiert, sein dokumentierter Emulatorlauf vom 10.12.2026 wurde jedoch abgebrochen; dies ersetzt weder die erneute CI-Ausführung noch einen separaten Google-Cloud-Backup-Test.

### M10.1 Nutzerkonfigurierte Erinnerung
**Prompt:** Optionale wiederkehrende Erinnerung (Intervall vom Spieler gewählt, z. B. alle 12/24 h, Uhrzeit), über `flutter_local_notifications`. Standard: **aus**. Textinhalt neutral („Zeit, kurz nach deinem Grow zu sehen“). POST_NOTIFICATIONS erst auf Nutzeraktion anfragen. Keine automatischen Hinweise zu Gießen/Zustand (G11). Beim Deaktivieren alle geplanten Benachrichtigungen entfernen; nach Neustart des Geräts wiederherstellen (BOOT-Handling prüfen).
**Fertig wenn:** Tests mit Fake-Scheduler, manueller Geräte-Test.

### M10.2 Debug-Menü (nur Debug-Build)
**Prompt:** Debug-Screen: Debug-Zeitfaktor (bis 1000x) **nur im Debug-Build** (Release-Check im Test), Zeit vorstellen (+1 h/+1 Tag/+1 Woche), Pflanzen-Phase setzen, Werte setzen, Coins hinzufügen, Seed ansehen, Spielstand dumpen, Log ansehen. Kein Zugriff in Release (Compile-Flag + Test).
**Fertig wenn:** Release-Build enthält das Menü nicht (Test).

### M10.3 Backup-UI
**Prompt:** Export als Datei (Share-Sheet) und Import (File-Picker) mit Validierung/Migration, Warnung vor Überschreiben, Hinweis, dass Coins im Spielstand liegen. Informationstext zu Android Auto Backup (Aktivierung im System).
**Fertig wenn:** Export/Import-Roundtrip auf Gerät.

---

## Phase M11 – Qualität und Beta

### M11.1 Integrationstest Erfolgskriterium
**Prompt:** `integration_test`: Neustart → Altersabfrage → Kursteil 1–7 (mit Prüfungen, im Test Fragen deterministisch) → Abschlussprüfung → Kauf Basis-Setup → Samen pflanzen → (Debug-Zeitvorlauf) Wachstum → Ernte → Trocknung → Curing → Report → Überschuss entsorgen → Spielstand speichern/laden. Ein zweiter Test deckt den Todes-Pfad und Auswertung ab.
**Fertig wenn:** Beide Integrationstests laufen in einem GitHub-Actions-Android-Emulator-Job grün; lokale Emulator-/SDK-Ausführung ist kein Prüfungsnachweis.

### M11.2 Performance und Stabilität
**Prompt:** Profil auf Mittelklasse-Gerät: Frame-Zeiten, Speicher, Start-Zeit, Offline-Nachholen 30 Tage, Savegame-Größe. Behebe Engpässe, dokumentiere Ergebnisse in `docs/quality/perf.md`. Teste Lebenszyklus (Kill, Rotation gesperrt, Low-Memory).
**Fertig wenn:** Ziele aus agents.md §7 erreicht oder Abweichung begründet.

### M11.3 Beta-Vorbereitung (20 Tester)
**Prompt:** Erstelle `docs/beta_plan.md`: Play-Console Internal/Closed Testing Track einrichten, Tester-Gruppe (20 Personen: Anfänger, Fortgeschrittene, mindestens 3 Personen mit echter Grow-Erfahrung für den Faktencheck), Feedback-Formular (Verständlichkeit der Lerninhalte, Balancing, Bugs), Anleitung zum Log-Export, Auswertungsvorlage. Füge ein In-App-Feedback-Menü (E-Mail-Intent mit optionalem Log-Anhang, nur nach Zustimmung) hinzu.
**Fertig wenn:** Testing-Track bereit, Dokumente vorhanden, App-Version in Beta geladen.

### M11.4 Compliance-Durchlauf
**Prompt:** Gehe COMPLIANCE.md §8 Punkt für Punkt durch, hake ab oder dokumentiere offene Punkte in `docs/compliance_report.md` (Wortlisten-Check, Strain-/Brand-Registry, Lerninhalte `approved`, Datenschutzerklärung, Impressum, Data-Safety-Entwurf, Altersfreigabe-Entwurf). Entscheide mit mir über Flag `kEnableIllegalPath` (MVP: aus, nicht enthalten).
**Fertig wenn:** Report vollständig, offene Punkte priorisiert.

**Erfolgs-Check MVP:** Kurs + Prüfung abschließbar, ein Grow vollständig durchspielbar, Speichern/Laden/Offline funktioniert, Beta-Tester konnten ohne Hilfe spielen.
