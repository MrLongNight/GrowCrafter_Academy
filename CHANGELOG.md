# Changelog

All notable changes to this project will be documented in this file.

## Unreleased

- [D] README-Dokumentlinks auf die kanonischen Unterordner für Anforderungen, Compliance, Assets, MVP-/Feature-Pläne und Entscheidungen aktualisiert.
- [D] Veraltete historische Korrektur-/M2.5-M3-Prompts entfernt und Dokumentationslinks auf konsolidierte Pfade aktualisiert.
- [K] Tests mit dauerhaft animierten Widgets verwenden feste Pump-Zeiten; Tap-to-Walk löst Hotspots bei Start am Ziel sofort aus. Redundante C01-Rig-Assertions bleiben in den dedizierten Rig-Tests; Flutter-Testschritt in CI auf 15 Minuten begrenzt.

- [Assets] `C01_character-male` nach QA-Lauf #86 und expliziter Freigabe über `ASSETS · Approve Character for Game` (Run #1) vollständig in die Game-Runtime übernommen: 81 transparente WebP-Frames, `_OK`-Quellenstatus, `assets_meta.json` und 81 freigegebene Runtime-Manifest-Einträge (`status/approval: approved`). Approval-Workflow und Dokumentation der Charakterfreigabe ergänzt; Lizenzprüfung bleibt separat offen.

- [M8] M8.2: DE/EN-Charakterauswahl in den Erststart integriert (Altersbestätigung → Rechtshinweis → Charakter → Intro). Drei stabile Charakterprofile werden im Spielstand gespeichert, beim Laden wiederhergestellt und beim Start eines neuen Spielstands übernommen. Auswahl ist scrollbar und durch Widget-Tests für Pflichtauswahl, Persistenz-Callback und Wiederherstellung abgedeckt. Finale Datenschutz-/Impressumsseiten sowie die Jobauswahl-/JobDef-Anbindung für die Schichtprüfung bleiben offen.


- [CI] Legal-Notice-ScrollView nach Layout-Änderung syntaktisch korrekt geschlossen; behebt den Format-Check-Blocker vor Flutter-Analyse und Tests.

- [CI/Assets] Einzelszenen-Sync lädt nur den Ordner der ausgewählten Szene; S01 verwendet seine direkte Drive-Ordner-ID, andere Szenen werden auf den gleichnamigen Unterordner begrenzt. Downloads anderer Szenen werden bei Drive API, rclone und gdown ausgeschlossen. Regressionstests decken Szenenauswahl und das Ausbleiben fremder Downloads ab (Actions-Run #49555853857).

- [CI] Mehrdeutige `GlobalMaterialLocalizations`-Importe in Flutter-Widgettests entfernt: Tests verwenden die von `material_ui` bereitgestellte Exportquelle und keinen nicht direkt gebundenen `flutter_localizations`-Import.

- [D] GrowCrafter-Academy-Daten- und Dokumentationspaket aus `docs/growcrafter_academy_data_and_docs.zip` vollständig nach `docs/growcrafter_academy_data_and_docs/` entpackt (7 Dateien).

- [M8] M8.6 Shop-UI vollständig umgesetzt und CI-validiert: sieben kursgesteuerte Kategorien, Sperrhinweise, Artikelkarten mit Preisen/Spezifikationen, Kaufbestätigung, Wallet-/Inventartransaktion, Inventaransicht und Ausrüstungsplatzierung; Shop in Academy-Navigation integriert. Shop-Regressionstests stabilisiert; DEV · Quality Checks #49459352518 und Android Release APK Build #49459352597 auf Commit `c7b43c2` erfolgreich.
- [M8] M8.7 Grow-Room-Management umgesetzt und CI-validiert: drei Pflanzplätze, Pflanzenstatus und Diagnose, einstellbares Gießen, Düngen, Lichtzeitplan, Lampenabstand, Lüftersteuerung, Klimaanzeige und Aktionshistorie. `SimulationEngine` persistiert bis zu zwei Umwelt-/Pflanzstatus-Samples je Simulationsdatum im `GrowJournal`; Verlaufsdiagramm im Screen. Job-Schichtprüfung nutzt `ActionContext`/`JobDef` mit fail-safe Sperre bei fehlender Jobdefinition. DEV · Quality Checks #49465522881 und Android APK Build #49465329368 erfolgreich.

- [M8] M8.8 Offline-Zusammenfassung und Todesbericht technisch integriert: Offline-Dialog mit Real-/Simzeit, Phasenwechseln, Warnungen und Verdienst; Todesbericht mit Zeitachse, Ursachen, Lernlink-Buttons und Neustartaktion. Kursnavigation bleibt bis zur Freigabe der M6-Inhalte blockiert.

- [M8] M8.9 Ernte-/Curing-Flow technisch umgesetzt: Ernte, Trocknung, Curing, Qualitätsreport, Waagen-/Besitzanzeige, Überschuss- und Abfallentsorgung sowie terminale Prozesszustände `completed`/`disposed`. Lerninhalte und M6-Kursnavigation bleiben fachlich blockiert.

- [CI] DEV · Quality Checks #49473928494 und Android APK Build #49473928514 auf Commit `501cc8e` erfolgreich. Formatierung, Analyse, Flutter-Tests, Core-Coverage, Asset-Import-/Alpha-Tests, Guardrails und Release-APK-Build vollständig grün; Artefakt `growcrafter-academy-android-apk` bis 14.01.2027 verfügbar.
- [D] Dokumentationsaudit 14.12.2026: MVP- und Feature-Roadmap, CI-/Backup-Nachweise und M3-Abnahmekriterien aktualisiert; veraltete Dokumentpfade in `agents.md`, Compliance und Produktanforderungen korrigiert; Dokumentationsindex ergänzt; doppelte Entscheidungs-IDs und Rechtsstatus-Protokolleintrag bereinigt; Grow-Room-Prototyp korrekt als nicht freigegebene Vorstufe gekennzeichnet.

- [K] Tastatur-Navigation in der Academy-Seiten- und Boden-Navigation korrigiert: Pfeil- und Tab-Navigation bewegt den Fokus explizit über die verfügbaren Navigationseinträge; Regressionstest für Pfeil-abwärts ergänzt.

- [M7] M7.5: Schichtlohn-Abrechnung für Foreground, Lifecycle-Pause und Offline-Catch-up mit Wallet-Ledger-Credits, DST-Offset-Injektion, Worker-Serialisierung und Idempotenztests ergänzt.

- [M7] M7.4: Atomare Shop-Käufe, Wallet-Ledger-Abbuchung, gestapeltes Inventar, Materialverbrauch, Equipment-Platzierung und Kompatibilitätswarnungen ergänzt; Savegame v7→v8.

- [M7] M7.2: Versionierten lokalen Shop-Katalog mit 23 virtuellen Artikeln, sieben kursgesteuerten Kategorien, Startset-Preisprüfung (457/500 Coins) und nicht-mutierender Kaufbarkeitsprüfung ergänzt.

- [M7] M7.1: Coins-Wallet mit typisiertem Transaktions-Ledger, Ausgaben-Schutz für Shop/gesetzliche Abzüge und Savegame-Migration v6→v7 ergänzt.

- [Assets] `asset-dokumente.zip` auf die ausgewählten Asset- und Audio-Dokumente beschränkt.

- [Assets] Alle Markdown-Assetdokumente aus `game_assets/runtime/`, `docs/assets/` und `game_assets/` als Repository-Archiv `asset-dokumente.zip` gebündelt.

- [M6] M6.1: Content-Review-Vorlage, Redaktions-Prompt, Freigabeprozess und Beispielteil zu Samen/Genetik ergänzt; Rechtsstand KCanG 22.10.2026 geprüft.

- [M5] M5.4: Prüfungsschalter mit erklärendem Hinweis für den prüfungsfreien Abschluss in den Einstellungen ergänzt und im Save-State persistiert.

- [M5] M5.5: Typisiertes GrowModeUnlocked-Ereignis mit DE/EN-Lokalisierung ergänzt.

- [M5] M5.3/M5.5: Prüfungs-Engine auf injizierte Clock und SeededRng-Forks umgestellt; Teil- und Abschlussprüfung mit validierten Pools, reproduzierbarer Auswahl, Antwort-Shuffle, 70-%-Grenze und Lernlinks ergänzt.

- [M5] M5.2: Kursfortschritt, Prüfungs-an/aus-Abschlussregeln, idempotente Kategorie-Freischaltung, Folgekurse und Grow-Modus-Freigabe ergänzt.

- [M4] M4.6: Grow-Tagebuch mit maximal zwei Umweltproben pro Simulationsstag, Ereignissen, Spieleraktionen, Phasenbild-Referenzen und 200-KiB-Speicherbudget ergänzt.

- [M4] M4.5: Tod-Auswertung mit Ursache, Umgebungsverlauf der letzten sieben Simulationstage, Top-3-Ursachenfaktoren und passenden Lernlinks ergänzt.

- [M4] M4.4: Besitzstatus für getrocknetes Material und spielerbestätigte, ernteweise Überschussentsorgung bis maximal 50 g ergänzt.

- [M4] M4.3: Gewichteten Ernte-Qualitätsscore (sechs Komponenten), 1–5-Sterne-Bewertung und deduplizierte Lernempfehlungen für schwache Komponenten/Fehler ergänzt.

- [M4] Korrektur: Schimmelbelastung während der Trocknung wird kumulativ erfasst und bleibt nach sinkender Luftfeuchte bestehen; Regressionstest ergänzt. CI-Formatierungsfehler im Trocknungs-Test behoben.

- [M4] M4.1: Deterministische Ernteberechnung mit Lichtenergie-, Genetik-, Pflege-, Stress-, Topf-, Dichte- und Reifegradfaktoren ergänzt; Gesamtpflegezeit je Phase wird für neue und bestehende Spielstände rückwärtskompatibel ausgewertet.

- [K] K11: Asset-Inventar gegen Live-Repository aktualisiert; `licenseVerified: false` für alle 220 Manifest-Einträge ergänzt und direkte Dependency-/Asset-Rechtenachweise dokumentiert.

- [M3] M3.7: Reproduzierbaren 200-Seed-Balancing-Harness, Markdown-Kennzahlentabelle, Mini-Regressionstest und separaten manuellen GitHub-Actions-Workflow ergänzt.

- [M3] M3.6: Deterministische Diagnose-API mit Symptom-, Confidence- und Learning-Link-Ergebnissen sowie Tests für mehrdeutige Symptome ergänzt.

- [M3] M3.5: Spieleraktionen mit JobSchedule-, Equipment-, Unlock-, Inventar-, Slot- und Idempotenzprüfungen sowie zentralen CanG-Grenzen ergänzt.

- [M3] M3.4: Stress-, Wurzel- und Schimmelrisiken mit deterministischem RNG, Ursachenklassifikation, contributingFactors und einmaligen Todesereignissen ergänzt.

- [M3] M3.3: Pflanzenmodell um Wurzelgesundheit, Substrat-pH/-typ, Topfgröße, Slot und Phasenstart erweitert; Keimung, phasenbezogenes Wachstum, Pflegezeit und 5-Tage-Vernachlässigung modelliert.

- [M3] M3.1–M3.2: Sechs fiktive MVP-Sorten (4 feminisiert/2 Auto), phänotypische RNG-Forks, temperatur-/feuchteabhängige Keimung sowie typisierte Klima-Hardware, Sensorfehler, Timer und geglättete Raum-/Zeltklima-Simulation ergänzt.

- [M3] M3.0: PlantState, RoomEnvironment und EquipmentSetup typisiert, Savegame-Schema schrittweise auf v6 migriert (v3→v6) und SimulationEngine in Offline- sowie Foreground-Fortschritt verdrahtet; Chunking-, Migrations- und Modelltests hinzugefügt.

- [M2] M2.5: Riverpod-GameSession, Lifecycle-Service mit Resume-Catch-up/Foreground-Pause und sekündlichen ForegroundTicker ergänzt; FakeClock-Tests für x1/x2 hinzugefügt.

- [K5] Typisierte, unveränderliche Domänenmodelle für Einstellungen, Wallet, Zeit, Spieler, Freischaltungen und Raum; `GameState.copyWith` ersetzt JSON-Roundtrips im Catch-up.
- [A] Vier Topf-Master-Sheets erfolgreich verarbeitet; 16 befüllte Topfvarianten ins Runtime-Manifest importiert. Perlit-Austritt am großen Stofftopf korrigiert und erneut importiert.
- [K2] Quality-CI prüft Formatierung ohne Quellcode-Umschreibung oder automatische Fix-Commits; Lockfile-Synchronität wird direkt nach `flutter pub get` geprüft.
- [K10] Veralteter transitive `lints`-Eintrag aus `pubspec.lock` entfernt; Lockfile an `pubspec.yaml` angeglichen.

- [K10] `intl: 0.20.3` als direkte Abhängigkeit ergänzt; ungenutztes `flutter_lints` entfernt, Lockfile und Analysekonfiguration abgeglichen. `flutter_localizations` bleibt gemäß D-012 nicht direkt gebunden.

- [K10] Korrigiere die Ernte-Kategorie im 3×3-Shop-Master auf Zelle 8; Zellen 7 und 9 sind leer. Manifest und Regressionstest sind synchronisiert.

- [K2] GitHub Actions sind die einzige verbindliche Qualitäts- und Build-Umgebung; lokale Flutter-/Dart-Toolchain ist optional.
- [D-023] Frühere Hochkant-Fehlplanung aufgehoben: App, Android-Manifest, UI- und Asset-Planung auf Landscape 1920×1080 (16:9) umgestellt.
- [K10] Android-App deklariert `android:appCategory="game"`, fordert `sensorLandscape` an und sichert Logs zusätzlich zum Spielstand.

- Flutter/Android project scaffold
- MVP planning documents
- Initial DECISIONS and compliance documentation
- [M0.1] Projektstruktur, Portrait-Dokumentation und Android API 36 vorbereitet.
- [M0.2] CI um Formatierung, Analyse, Tests mit Coverage, Core-Coverage-Gate und PR-DoD ergänzt.
- [M0.3] Guardrail-CLI mit Negativtests für Architektur-, Wortwahl-, l10n-, Asset- und RNG-Regeln ergänzt.
- [M0.4] DE/EN-gen_l10n mit App-ARB-Dateien, Plural-/Platzhalterbeispiel und sofortiger Sprachwahl in den Einstellungen ergänzt.
- [M0.4] L10n-Schlüsselkonvention `feature_screen_element` und Material-UI-Delegates dokumentiert.
- [M0.4] CI-Verifikation erfolgreich: `flutter gen-l10n`, Formatierung, strenge Analyse, Locale-/Plural-Widgets-Tests, Coverage-Gate und Guardrails.
- [M0.5] AppLogger-Interface, dateibasierter Adapter mit Ringpuffer/Rotation/Redaction und globale Fehlerhandler ergänzt; CI-Tests erfolgreich.
- [M1.1] UTC-/Fake-Clock, lokale Zeitansicht und fester Simulationsschritt ergänzt; Quality- und Android-APK-Actions erfolgreich.
- [M1.2] Plattformübergreifenden PCG32-Generator mit deterministischen Forks, Verteilungsfunktionen und serialisierbarem Zustand ergänzt; Flutter Quality Checks erfolgreich.
- [M1.3] Unveränderliches GameState-Snapshotmodell, JSON-Roundtrip und v1→v2-Migration ergänzt.
- [M1.3] CI-Analysefehler im Savegame-Modell und Migrator behoben.
- [M1.3] v1→v2-Migrationsschleife korrigiert und GameState-Formatierung an Dart 3.14 angepasst.

- [M2.1] Deterministische SimClock mit festem Minuten-Tick, Restakkumulator und Chunking-Gleichheit implementiert.

- [M2.2] SpeedFactor, einzelner UTC-Boost, TimeSettings und TimeController-Segmentierung mit BoostExpired-Event ergänzt.

- [M2.3] CatchUpService mit 60-Tage-Cap, Boost-Segmentierung, Rückwärtsuhr-Warnung, 6-Stunden-Chunks und OfflineSummary ergänzt.

- [M4] M4.2: Deterministische Trocknungs- und Curing-Modelle mit Umweltfaktoren, Schimmelrisiko, Qualitätsverlauf, Glaslüftung und Chunking-Tests ergänzt.
