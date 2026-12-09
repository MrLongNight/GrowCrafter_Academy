# Changelog

All notable changes to this project will be documented in this file.

## Unreleased

- [M3] M3.4: Stress-, Wurzel- und Schimmelrisiken mit deterministischem RNG, Ursachenklassifikation und einmaligen Todesereignissen ergänzt.

- [M3] M3.3: Pflanzenmodell um Wurzelgesundheit und Substrat-pH erweitert; deterministische Minuten-Simulation für Wachstum, Ressourcenverbrauch, Stress, Pflegezeit und Phasenwechsel ergänzt.

- [M3] M3.1–M3.2: Sechs fiktive, freigegebene Sorten, deterministische Phänotypen und Keimraten sowie Raum-/Zeltklima mit zentralen Konfigurationswerten und Szenario-Tests ergänzt.

- [M3] M3.0: PlantState, RoomEnvironment und EquipmentSetup typisiert, Savegame-Schema v4 mit v3→v4-Migration ergänzt und SimulationEngine in Offline- sowie Foreground-Fortschritt verdrahtet; Chunking-, Migrations- und Modelltests hinzugefügt.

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
