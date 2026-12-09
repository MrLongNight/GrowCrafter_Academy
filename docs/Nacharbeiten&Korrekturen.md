# Korrektur-Prompts (Review vom 09.12.2026)

## Aktueller Status auf `main` (09.12.2026)

| Task | Status | Nachweis / Restpunkt |
|---|---|---|
| K1 | Implementiert | Arbeitszeit-Kalender, Jobwechsel-Policy und Tests vorhanden; zuletzt durch die grüne Flutter Quality CI geprüft. |
| K2 | Abgeschlossen | Nicht-mutierender Quality-Workflow ohne `dart fix`-/Auto-Commit-Schritte; Lockfile-Prüfung, Formatierung, Analyse, Tests, Coverage, Asset-Regressionstests und Guardrails in [Quality-Run 573](https://github.com/MrLongNight/GrowCrafter_Academy/actions/runs/48322952491) vollständig grün; [APK-Run 573](https://github.com/MrLongNight/GrowCrafter_Academy/actions/runs/48322952337) ebenfalls erfolgreich. |
| K3 | Abgeschlossen | Core-Allowlist, Asset-Namensregeln und Negativtests vorhanden; Quality CI inklusive Guardrails grün. PNG-Namen sind korrigiert, QA-Testbilder bleiben nur Quellen. |
| K4 | Abgeschlossen | Schema v3, Migration v2→v3, `SimClock.fromState/toState`, Rest-Akkumulator, Boost-Ablauf und Catch-up-Persistenz sind implementiert; Migration-, Chunking- und Catch-up-Tests sind in [Quality-Run 573](https://github.com/MrLongNight/GrowCrafter_Academy/actions/runs/48322952491) grün. |
| K5 | Implementiert – durch Quality-Run 48382698049 vollständig geprüft | `GameSettings`, `Wallet`, `TimeState`, `PlayerState`, `UnlockState` und `RoomState` sind immutable und validiert; `GameState.copyWith` ersetzt JSON-Roundtrips bei State-Updates. Modell-, Roundtrip-, Migrations- und Coverage-Tests laufen nach Commit. |
| K6 | Abgeschlossen – Quality-Run 48382698049 grün | Throttle, serialisierte Repository-Schreibvorgänge, `SaveFailed` (DE/EN), automatischer Retry und Regressionstests; Event-Testindizes korrigiert. |
| K7 | Abgeschlossen – Quality-Run 48382698049 grün | Catch-up ab 1 h im Worker-Isolate, JSON-Payload, Inline-Fallback nach max. 5.000 Schritten, x1-Default; 60-Tage-/10x-Test auf GitHub Actions in 22 ms (siehe `docs/perf.md`). |
| K8 | Abgeschlossen – Quality-Run 48382698049 grün | 250-ms-/50-Einträge-Batching, segmentweises Schreiben mit Rotation, fehlgeschlagene Batches bleiben gepuffert; Flush/Export wiederholt nach Fehlern. Recovery- und Rotationsregressionstests grün. |
| K9 | Implementiert – CI-Verifikation läuft | `tool/check_coverage.py` zählt jede Datei unter `lib/core/`; fehlende LCOV-Einträge gelten als 0 %. Pro Datei mindestens 80 %, insgesamt mindestens 90 %. Vier Python-Regressionstests prüfen fehlende Dateien, deklarations-only Dateien sowie Per-File- und Gesamtgrenzen; Core-Tests decken zuvor fehlende Config-, Logger-, SimTime- und Event-Pfade ab. |
| K10 | Teilweise umgesetzt | D-023 Landscape 1920×1080, `sensorLandscape`/Game-Kategorie, Save+Log-Backups, temporäre Datei ausgeschlossen, QA-Quelle aus Runtime entfernt und Asset-Namen normiert. `pubspec.lock` ist jetzt an `pubspec.yaml` angeglichen und wird nach `flutter pub get` auf Unverändertheit geprüft. Offen bleiben ein automatisierter Auto-Backup-Restore-Test in einem GitHub-Actions-Android-Emulator-Job und die Layoutprüfung auf Tablet/Foldable. |
| K11 | Offen | Lizenznachweise und `licenseVerified`-Feld fehlen weiterhin; alle Asset-Einträge bleiben bis zur visuellen und rechtlichen Freigabe auf `draft`. |
| K12 | Blockiert | Erst nach K1–K11 und vollständig grüner CI freigeben. |

Reihenfolge einhalten. Jeder Prompt gilt zusätzlich zu agents.md (Pflichtlektüre, Goldene Regeln, DoD). Commit-Schema: `[K] K1: …` (Phase `K` = Korrektur). Erst K1 und K2, dann der Rest. M2.5 und M3 erst nach K4–K7 starten.

---

## K1 – `main` reparieren (M2.4)
**Prompt:** `main` ist rot: `test/core/jobs/*_test.dart` importiert `lib/core/jobs/job_def.dart`, `job_schedule.dart` und die Job-Wechsel-Policy, die nicht existieren. Implementiere Task M2.4 vollständig: `JobDef` (Validierung: Start ≠ Ende, Lohn ≥ 0), `JobSchedule` (`availability`, `completedShifts`, `earnedPay`, werktags Mo–Fr, Nachtschichten über Mitternacht, Offset kommt über `LocalTimeView`), `PlayerAvailability`, `JobChangePolicy` (Mitte der Schicht = 50 % Lohn, 48 h Sperre; Werte in `lib/core/config/`). Korrigiere außerdem den DST-Test: 2026-03-29 ist ein **Sonntag**, dort darf keine Schicht gezählt werden. Neuer Test: Fr 27.03.2026 00:00 (Offset +1 h) bis Mo 30.03.2026 18:00 (Offset +2 h) ergibt 2 Schichten (Fr, Mo).
**Fertig wenn:** GitHub Actions auf `main` mit `flutter analyze --fatal-infos`, `flutter test` und `dart run tool/check.dart` grün.

## K2 – Arbeitsweise: GitHub-CI-only, Commit-Schema
**Prompt:** Entwicklung, Formatierung, Analyse, Tests und APK-Build laufen ausschließlich über GitHub Actions auf `main`. Es wird keine lokale Flutter-/Dart-/Android-SDK-Toolchain eingerichtet oder vorausgesetzt; lokale Läufe gelten nicht als Prüfungsnachweis. Manuelle Spieltests erfolgen mit dem von Actions erzeugten APK-Artefakt. (1) Nach jedem logischen Task direkt auf `main` committen und pushen. (2) GitHub Actions müssen Formatierung, `flutter analyze --fatal-infos`, `flutter test --coverage`, Coverage-Gate, Asset-Pipeline-Tests, `dart run tool/check.dart` und – bei Android-Änderungen – den APK-Build ausführen. (3) Fehlgeschlagene Runs anhand ihrer Job-Logs diagnostizieren, den zuständigen Fehler direkt auf `main` beheben und neue Runs vollständig grün verifizieren. CI nicht als Formatter missbrauchen und keine Formatänderungen blind übernehmen. (4) Workflows niemals temporär verändern oder zur Umgehung von Fehlern deaktivieren; Workflow-Änderungen bleiben ein eigener Task mit Begründung in `DECISIONS.md`. (5) Jede Änderung folgt dem Commit-Schema `[Phase] TaskID:`; keine Task-Arbeit außerhalb der Plan-Reihenfolge ohne Freigabe.
**Fertig wenn:** agents.md, README und diese Korrekturliste GitHub-CI-only festlegen; der aktuelle Main-Commit besteht sämtliche relevanten GitHub Actions.

## K3 – Guardrails verschärfen (`tool/check.dart`)
**Prompt:** (a) **Core-Imports als Allowlist:** In `lib/core/` sind nur `dart:` (außer `dart:io`, `dart:ui`, `dart:html`), relative Imports, `package:growcrafter_academy/core/…`, `package:meta` und `package:collection` erlaubt. Prüfe auch `export` und `part`. (b) **Asset-Namen:** Prüfe `assets/` rekursiv (außer `assets/source/`), Muster `^[a-z0-9]+(_[a-z0-9]+){2,}\.png$` (mindestens drei Teile, damit z. B. `shop_item_lampe_led.png` erlaubt ist). Benenne vorhandene Assets um (z. B. `ui_icon_wasser.png` statt `icon_wasser.png`, `wohnung_zelt_geschlossen.png` statt `grow_tent_closed.png`), nutze die deutschen IDs aus ASSETS.md und passe Manifest, `processing.json` und Pipeline-Tests an. (c) `Random.secure()` und `dart:math Random` im Core verbieten. (d) Prüfe, dass `assets/source/` und `*_test.png` nicht in `pubspec.yaml` unter `assets:` stehen. Negativtests in `test/tool/` für jede neue Regel.
**Fertig wenn:** Jede Regel hat einen Negativtest, bestehende Assets bestehen die Prüfung.

## K4 – Spielstand Schema v3: Zeitmodell persistieren
**Prompt:** `GameState` speichert weder die Simulationszeit noch Boost-Zustand. Ergänze in einer Migration v2→v3: `sim: {nowUtc, accumulatorMicros}` (Reste unter einem Schritt) und `time: {permanentFactor, activeBoost: {factor, startsAtUtc, endsAtUtc}|null}`. Der Zustand aus `SimClock` muss vollständig in `GameState` abbildbar sein (`SimClock.fromState`/`toState`), damit `advance` über Neustarts hinweg identisch bleibt. `CatchUpService` entfernt abgelaufene Boosts aus dem Zustand und liefert den Rest-Akkumulator zurück. Tests: Chunking-Gleichheit über Speichern/Laden, Boost endet während des Offline-Zeitraums, Migration v2→v3 mit eingefrorenem v2-Beispiel. Aktualisiere `docs/save_schema.md` und D-016.
**Fertig wenn:** `advance(1h)` ≙ 60 × `advance(1min)` auch nach Serialisierung dazwischen.

## K5 – Typisierte Domänenmodelle statt JSON-Maps
**Prompt:** Ersetze in `GameState` die `Map<String, Object?>`-Felder schrittweise durch immutable Klassen mit handgeschriebenem `toJson/fromJson`: zuerst `GameSettings`, `Wallet`, `TimeState` (aus K4), danach `PlayerState`, `UnlockState`, `RoomState`. Füge `copyWith` hinzu. `CatchUpService` und andere Stellen dürfen den Spielstand nicht mehr über `toJson`→`fromJson` ändern. Das Startguthaben kommt aus `lib/core/config/economy_config.dart` (`startingCoins = 500`), `maxCatchUp` und die Chunk-Größen aus `time_config.dart`. Validierung beim Laden (z. B. Coins ≥ 0, bekannte Enums). Alte Saves bleiben über Migration lesbar.
**Fertig wenn:** Keine Zugriffe wie `wallet['coins']` mehr, Roundtrip- und Migrationstests grün, Coverage ≥ 90 %.

## K6 – SaveTrigger: echtes 60-s-Intervall und Fehlerbehandlung
**Prompt:** `DebouncedSaveTrigger.schedule()` startet den Timer bei jedem Aufruf neu, sodass bei sekündlichen Updates nie gespeichert wird. Ändere auf **Throttle**: Der erste `schedule()` startet einen 60-s-Timer, weitere Aufrufe aktualisieren nur den Zustand, nach Ablauf wird der letzte Zustand gespeichert. Speicherfehler dürfen nicht verschluckt werden: logge sie, melde ein neues Event `SaveFailed` (DE/EN-Text, Hinweis auf Speicherplatz), versuche es beim nächsten Intervall erneut, `saveImmediately` gibt den Fehler an den Aufrufer weiter. Mache `SaveRepository.save` gegen gleichzeitige Aufrufe sicher (eine Warteschlange, gemeinsame `.tmp`-Datei). Tests mit `fake_async`: 100 Schedule-Aufrufe in 70 s erzeugen genau einen Save; Fehler führt zu Event und erneutem Versuch.
**Fertig wenn:** Tests grün, `SaveFailed` in der l10n-Parität.

## K7 – Catch-up: Isolate, Default-Tempo
**Prompt:** (a) `CatchUpService` läuft bei langen Zeiträumen in einem Isolate (`Isolate.run` mit dem JSON-Zustand), das Ergebnis kommt als JSON zurück; der Simulator-Callback muss top-level und isolate-sicher sein. Unterhalb von 1 Stunde Real-Zeit bleibt es synchron. Statt Yield nach 8 Chunks gilt Yield nach maximal 5.000 Simulationsschritten, falls der Isolate-Pfad nicht verfügbar ist. (b) `permanentSpeedFactor` im Startzustand ist bisher `x2`. Setze den Default auf `x1`, solange ich nichts anderes entscheide, und trage die Frage in DECISIONS (TBD) ein. (c) Ergänze einen Performance-Test (60 Tage, 10x-Boost) mit dokumentiertem Messwert in `docs/perf.md` (Ziel: UI-Thread wird nicht länger als 16 ms am Stück blockiert).
**Fertig wenn:** Test grün, Messwerte dokumentiert, Default geändert.

## K8 – FileAppLogger
**Prompt:** `_lastWriteError ??= error` wird nie zurückgesetzt, danach wirft `flush()`/`exportLogFile()` dauerhaft. Setze den Fehler nach erfolgreichem Schreiben zurück und gib bei Fehlern eine Warnung im In-Memory-Puffer aus. Schreibe in Batches (z. B. alle 250 ms oder 50 Einträge) statt `flush: true` pro Zeile, `flush()` erzwingt das Schreiben. Tests: Fehler → Recovery → Export funktioniert wieder; Rotation bei Batching.
**Fertig wenn:** Neue Tests grün, bestehende Rotations-Tests unverändert grün.

## K9 – Coverage-Gate wirklich erzwingen
**Prompt:** Das Gate zählt nur Dateien, die ein Test importiert. Füge `test/coverage_all_core_test.dart` hinzu (generiert aus der Dateiliste von `lib/core/`) oder wechsle auf ein Verfahren, das nicht importierte Core-Dateien als 0 % zählt. Das Gate prüft pro Datei mindestens 80 % und insgesamt 90 %. Dokumentiere die Lösung in DECISIONS.
**Fertig wenn:** Eine absichtlich ungetestete Core-Datei lässt CI rot werden.

## K10 – Abhängigkeiten und Android
**Prompt:** (a) `pubspec.yaml` bindet `intl: 0.20.3` jetzt direkt ein und entfernt das ungenutzte `flutter_lints`, da `analysis_options.yaml` bereits `very_good_analysis` einbindet. `flutter_localizations` bleibt gemäß D-012 unbenutzt, weil die `material_ui`-Delegates explizit eingebunden sind. `pubspec.lock` ist auf direkte intl-Abhängigkeit und den entfernten flutter_lints-Eintrag synchronisiert; GitHub CI führt `flutter pub get` aus und prüft den Lockfile-Stand. (b) **Android 16 und Landscape:** `targetSdk 36` ignoriert Ausrichtungsbeschränkungen auf großen Displays ab 600 dp grundsätzlich; Spiele sind anhand `android:appCategory="game"` ausgenommen. Setze `android:appCategory="game"` und `android:screenOrientation="sensorLandscape"`. Das UI-/Szenenlayout muss trotzdem bei unterschiedlichen Fenstergrößen, Split-Screen und Foldables adaptiv bleiben (Safe Areas, `ConstrainedBox`, responsive Layouts). Verifiziere die Manifest- und Layoutanforderungen über GitHub Actions/CI-Emulator und dokumentiere D-023.
**Fertig wenn:** GitHub CI bestätigt `flutter pub get` ohne Lockfile-Änderung; Manifest- und adaptive Landscape-Layoutprüfungen sind dokumentiert, Emulator-Restore-Test ist protokolliert.

## K11 – Lizenzen und Asset-Herkunft
**Prompt:** (1) Trage in `docs/licenses.md` alle Dependencies (Name, Version, Lizenz) und alle Drittassets ein. (2) Zur Bildquelle „Game Asset Studio“ (nebulacafe.studio): Dokumentiere Nutzungsbedingungen, kommerzielle Nutzung und Rechte an generierten Bildern mit Link und Datum. Ich bestätige das separat. Bis dahin bleibt der Status aller Assets `draft`. Ergänze im Manifest ein Feld `licenseVerified` (bool). (3) Für das Audio-Pack von pixelartvfx.com: Lizenzseite prüfen und im Manifest verlinken (Datum der Prüfung), erst danach Dateien in `assets/audio/` übernehmen. Die Workflow-Prüfung „CC0-1.0“ liest nur ein selbst deklariertes Feld, das reicht nicht als Nachweis. (4) Das Testbild `thermo_hygrometer_background_removal_test.png` liegt unter `assets/sprites/equipment/`: verschiebe es nach `assets/source/` oder lösche es nach Abschluss des Tests.
**Fertig wenn:** `licenses.md` vollständig, kein Asset ohne Quelle und Lizenzstatus.

## K12 – Freigabe der nächsten Phase
**Prompt:** Wenn K1–K11 abgeschlossen sind: Aktualisiere CHANGELOG (je Task ein Eintrag), prüfe, dass CI auf `main` grün ist, und melde mir den Commit. Danach geht es mit M2.5 (Lifecycle-Service) weiter. Asset-Pipeline-Arbeit nur noch als eigene A-Tasks nach Absprache.
