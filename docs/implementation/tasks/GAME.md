# Lane `GAME` — Simulation, Balance & Core-Loop

> **Chat-Ausgabe:** Im Chat nur kurz (Task-ID, Commit-Hash, 1–2 Zeilen Ergebnis). Alle Details/Probleme hier in die Datei schreiben.

## `GAME-05` · `P1` · `IN_PROGRESS` — Ursache für `alive unfinished` (123/200 `perfect` nach 150 Tagen) prüfen
- **Ausgangslage:** Run `51930619053` bestätigt alle `GAME-01`-Todesraten (`perfect` 9,5 %, `solid` 11,5 %, `neglect` 100 %). Aber **123/200 `perfect`-Pflanzen** und **118/200 `solid`-Pflanzen** bleiben nach 150 Tagen lebend, aber unreif (`alive unfinished`).
- **Scope:** `lib/core/sim/**`, `docs/quality/balance_report.md`, `test/core/sim/**`.
- **Aufgabe:** Prüfen, warum ein Großteil der Seeds in `SimBalanceHarness` nach 150 Tagen nicht `ripe` erreicht (z. B. Blüte-Umschaltung, Photoperiode, Wachstumsrate oder `optimal-care hours = 0.0` bei `perfect`), sauber korrigieren und Unit-Tests ergänzen.

## `GAME-03` · `P1` · `IN_PROGRESS` — First-5-Minutes-Onboarding (Guided First Grow)
- **Scope:** `lib/core/state/**`, `lib/ui/game/**`, `lib/l10n/**`, zugehörige Tests unter `test/`.
- **Umsetzung:** Nicht-blockierende, ausblendbare 5-Schritte-Checkliste im World-HUD ergänzt; Schritte sind manuell abhakbar und werden unter `progress.firstGrowChecklist` im Savegame gespeichert. Labels verwenden vorhandene DE/EN-Lokalisierungen.
- **Verifikation:** Widget-/Savegame-Tests und CI-Screenshots laufen nach Commit; bleibt bis zum grünen Lauf `IN_PROGRESS`.
- **CI-Prüfung (Commit-Tag):** Commit-Message um `[ci:screenshots=city_map,s04_grow_room]` und/oder `[ci:android=01_city_map,05_s04_grow_room]` ergänzen; Ergebnis-Artifact vor Abschluss prüfen.

## `GAME-04` · `P1` · `IN_PROGRESS` — Smart-Grow-Automatisierungs-Feedback & Alarme prüfen
- **Scope:** `lib/core/automation/**`, `lib/ui/game/**`, `test/core/automation/**`.
- **Befund:** Der Alert-Evaluator verwendete bisher simulierte Zelt-/Pflanzenwerte als vermeintliche Remote-Telemetrie. Dadurch konnten Smart Alerts auch ohne vorhandene GrowLink-Messdaten ausgelöst werden.
- **Korrektur:** Der Evaluator akzeptiert Messwerte jetzt ausschließlich über `room.additionalFields.remoteTelemetry`; lokale Simulationswerte und Geräte-Attribute werden nicht mehr als Remote-Messwerte interpretiert. Ein fehlender/leerer GrowLink-Feed erzeugt keine Remote-Alarme. Power-Outage wird aus dem expliziten Remote-Feld `powerAvailable` abgeleitet. Controller-Fehlerkanäle `lightCycleAnomaly` und `fanFailure` sind als explizite Telemetrie-Felder im Capability-Katalog ausgewiesen.
- **Tests:** Fälle für fehlenden GrowLink-Feed, echte Remote-Messwerte, Cooldown, Ruhezeiten und die unterstützten Alarmkanäle ergänzt/angepasst.
- **Offen:** Zeitschaltuhr-Feedback, Offline-Fortschrittsmeldungen und UI-Verständlichkeit separat prüfen; Task bleibt bis zur vollständigen Prüfung `IN_PROGRESS`.

## `GAME-06` · `P1` · `OPEN` — Gameplay- und Savegame-Regression für 3D-Pflanzenpilot absichern
- **Abhängigkeit:** Vorbereitung parallel zu `WORLD-06`; In-Game-Abnahme erst mit lauffähigem Pflanzenpilot.
- **Scope:** `lib/core/sim/**`, `lib/core/state/**`, `lib/ui/game/**`, `test/core/**`, `test/game/**`.
- **Aufgabe:** Sicherstellen, dass die 3D-Darstellung ausschließlich die Visualisierung ergänzt und keine bestehende Pflanzen-Simulation, Wachstumsphasen, Statuswerte, Interaktionen, Inventar-/Zeltlogik oder Savegames verändert. Bestehende 2D-Fallbacks müssen verfügbar bleiben.
- **Prüfungen:** Pflanzenzustände und Entwicklungsphasen korrekt auf 3D-Modelle abbilden; mehrere Pflanzen/Slots; Pflanzenwechsel und Szenenwechsel; Speichern/Laden; geschlossene/geöffnete Zeltansicht; Fallback bei deaktiviertem oder fehlgeschlagenem 3D-Renderer.
- **Leitplanke:** Keine Gameplay-Mechanik in `flutter_scene` verlagern. Flame/Core bleiben für Simulation, Interaktionen und Zustandsverwaltung verantwortlich.
- **Abnahme:** Regressionstests grün und gleiche Gameplay-Ergebnisse mit 3D-Pilot aktiviert/deaktiviert. Keine Freigabe der gemeinsamen Engine vor DEV-05/06.
