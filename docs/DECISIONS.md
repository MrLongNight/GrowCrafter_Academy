# DECISIONS.md

| ID | Datum | Frage | Entscheidung | Konsequenz | Status |
|---|---|---|---|---|---|
| D-001 | 2026-12-07 | Tech-Stack | Flutter stable, Dart 3, Flame, Riverpod, reine-Dart-Core-Schicht | Architektur folgt agents.md §4 und §6 | fest |
| D-002 | 2026-12-07 | Android-Package | `com.mrlongnight.growcrafteracademy` (Android Application ID und Namespace) | Vor Store-Release Marken-/Package-Verfügbarkeit prüfen; nach Veröffentlichung nicht mehr ändern | TBD |
| D-003 | 2026-12-07 | Ausrichtung (historische Entscheidung) | Hochformat/Portrait | Durch D-023 als frühere Fehlplanung aufgehoben; nicht mehr maßgeblich | ersetzt |
| D-004 | 2026-12-07 | Lints | `very_good_analysis` 11.1.0 statt nur Standard-Flutter-Lints | Strengeres Analyseprofil ab M0.2 | fest |
| D-005 | 2026-12-07 | Starting Coins | 500 Coins | Vollstaendiges Basis-Setup als MVP-Start erreichbar; Playtest-Balancing offen | TBD nach Playtest |
| D-006 | 2026-12-07 | Offline-Catch-up | 60 Tage Maximum | Groesse und Laufzeit begrenzen | TBD nach Playtest |
| D-007 | 2026-12-07 | Prüfungen | 70 Prozent Bestehensgrenze; Kursteil 3 Min./3–5 Fragen aus Pool ≥15; Abschluss 5 Min./8 Fragen | Wiederholbar ohne Strafe | fest |
| D-008 | 2026-12-07 | Jobwechsel | 50 Prozent Lohn; vorheriger Job 48 Stunden gesperrt | In M2.4 implementieren | TBD nach Playtest |
| D-009 | 2026-12-07 | Rewarded Ads | 10 Coins pro Video; gemeinsames Tageslimit 5 inkl. Boost-Videos | In M7/F2 konfigurieren | TBD nach Playtest |
| D-010 | 2026-12-07 | UI-Material-Paket | `material_ui` 1.12.0 fuer Flutter 3.50+ | Ersetzt das ab Flutter 3.50 deprecierte `flutter/material.dart` | fest |
| D-011 | 2026-12-07 | Android SDK-Level | `compileSdk` und `targetSdk` auf API 36; `minSdk` folgt dem Flutter-SDK-Default | Google Play verlangt fuer neue Apps und Updates seit 31.08.2026 mindestens Android 16 / API 36; bei kuenftigen Policy-Aenderungen erneut pruefen. Quelle: https://developer.android.com/google/play/requirements/target-sdk | fest |
| D-012 | 2026-12-07 | Lokalisierung | `gen_l10n` mit ARB-Dateien `app_de.arb` und `app_en.arb`; Schlüssel `feature_screen_element`; Fallback Deutsch, unterstützte Systemsprache sonst bevorzugt; Laufzeitwahl in Einstellungen | `intl` 0.20.3 direkt gebunden; die Auswahl bleibt bis M1.3 im Arbeitsspeicher und wird danach mit den Spieleinstellungen persistiert. `material_ui`-Delegates werden explizit eingebunden, statt die von Flutter 3.50 generierten `flutter_localizations`-Delegates zu verwenden. Quelle: https://docs.flutter.dev/ui/internationalization | fest |
| D-013 | 2026-12-07 | Logging | Reines `AppLogger`-Interface in `lib/core/services/`, `logging`-Adapter und Dateiablage in `lib/data/logging/`; hierarchisches Logging, 2000er Ringpuffer, drei Logdateien à 1 MiB, Redaction-Hook und globale Fehlerhandler | Logs in `getApplicationSupportDirectory()/logs`; `hierarchicalLoggingEnabled` wird vor Logger-Konfiguration aktiviert; Release-Level `INFO`, Debug-Level `ALL`. `exportLogFile()` bleibt im Adapter und gibt `dart:io File` zurück, damit G1 (reines Core) erhalten bleibt. E-Mail/Telefon werden standardmäßig best-effort maskiert; projektspezifische Redaction bleibt injizierbar. Quelle: https://pub.dev/documentation/logging/1.3.0/ und https://pub.dev/documentation/path_provider/2.1.6/ | fest |
| D-014 | 2026-12-07 | Git- und Integrationsworkflow | Ausschließlich direkt auf `main` entwickeln; keine weiteren Arbeitsbranches und keine Pull Requests | Alle Tasks werden in kleinen, nachvollziehbaren Commits auf `main` umgesetzt. GitHub Actions sind die einzige verbindliche Qualitäts- und Build-Umgebung; eine lokale Flutter-/Dart-Toolchain ist optional. Keine Force-Pushes oder History-Rewrites. | fest |
| D-015 | 2026-12-07 | Zufallszahlengenerator | Plattformübergreifender PCG32 (`pcg32-xsh-rr-64/32`) mit 64-Bit-Zustand, 53-Bit-Double/Integer-Ausgabe, Box-Muller-Gaussian und deterministischen, labelbasierten FNV-1a-Forks | Core-Zufall ausschließlich über `SeededRng`; Seed ist ein nicht-negativer JavaScript-sicherer Integer. JSON speichert Algorithmusversion, Zustand, Stream-Identität und ggf. gecachten Gaussian-Wert. Änderungen am Algorithmus benötigen Versions-/Save-Migrationsprüfung. | fest |
| D-016 | 2026-12-07 | Savegame-Schema | Versioniertes JSON-Schema mit aktueller Version 2; v1→v2 ergänzt vorbereitete Progress-Felder | Core-Snapshot tief unveränderlich; RNG wird als vollständiger SeededRng-Zustand gespeichert; unbekannte optionale Felder werden beim Laden toleriert. | fest |
| D-017 | 2026-12-08 | Restore-Zeitprüfung | UTC-Zeitstempel mit fünf Minuten Future-Skew-Toleranz validieren | Zeitzonenwechsel verändern UTC-Zeitstempel nicht. Es werden keine Geräte-IDs gespeichert; Gerätewechsel werden nur bei Zeitstempel-Anomalien gemeldet. | fest |
| D-018 | 2026-12-08 | GameEvent-Lokalisierung | Core-Events verwenden typisierte Message-Key-Enums und Parameter; UI-Mapper liefert DE/EN-ARB-Text | Keine sichtbaren Strings im Core; Severity und optionale Lerninhalt-ID bleiben Event-Metadaten. | fest |
| D-019 | 2026-12-08 | Simulationsuhr | SimClock hält `simNow` in UTC und akkumuliert ausschließlich injizierte Simulationsdauer in festen 1-Minuten-Schritten | Keine RealClock-/Systemzeit-Abhängigkeit im Simulations-Core; negative Dauer wird abgelehnt; Reste bleiben für den nächsten Aufruf erhalten. | fest |
| D-020 | 2026-12-08 | Speed-Faktoren und Boosts | Effektiver Faktor ist max(permanentFactor, activeBoost.factor); Boost-Zeitfenster werden in UTC segmentiert | Es gibt genau einen activeBoost; ein neuer Boost ersetzt den alten nach UI-Bestätigung und wird nie multipliziert. | fest |
| D-021 | 2026-12-08 | Offline-Catch-up-Ausführung | Maximal 6 Stunden je Simulationschunk; ab mehr als einem Tag alle 8 Chunks kooperativ yielden | 60-Tage-Cap bleibt D-006; Simulator wird als deterministischer Callback injiziert, damit Core keine UI-/Isolate-Abhängigkeit erhält. | fest |
| D-022 | 2026-12-09 | Android Auto Backup für Logs | Logdateien werden zusätzlich zum Spielstand in Cloud-Backups und Geräteübertragungen aufgenommen | `files/logs/` wird in beiden Android-Regelwerken eingeschlossen; temporäre Save-Dateien bleiben ausgeschlossen, Cache wird nicht gesichert. Logs dürfen gemäß COMPLIANCE.md §3 keine personenbezogenen Daten enthalten. | fest |
| D-023 | 2026-12-09 | Ausrichtung – Korrektur der Fehlplanung | Querformat/Landscape als verbindliche Hauptausrichtung | Referenz-Canvas 1920×1080 (16:9); Android-Activity fordert `sensorLandscape` an und die App deklariert `android:appCategory="game"`. UI und Flame-Szenen bleiben bei Tablet-/Foldable-/Fenstergrößen adaptiv. Android-16-Referenz: https://developer.android.com/about/versions/16/behavior-changes-16 und https://developer.android.com/develop/adaptive-apps/guides/app-orientation-aspect-ratio-resizability | fest |

## Open TBD

- Verbrauchsraten fuer Wasser und Nährstoffe
- Ertrags- und Qualitaetskoeffizienten
- Marken-/Package-Verfügbarkeit von `com.mrlongnight.growcrafteracademy` vor Store-Release prüfen



