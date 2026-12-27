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

## `GAME-04` · `P1` · `OPEN` — Smart-Grow-Automatisierungs-Feedback & Alarme prüfen
- **Scope:** `lib/core/automation/**`, `lib/ui/game/**`, `test/core/automation/**`.
- **Aufgabe:** Zeitschaltuhr-, VPD-/Feuchtigkeits-Alarm- und Offline-Fortschritts-Meldungen auf Verständlichkeit prüfen (Realismus-Regel: Fernwerte nur mit `GrowLink`!) und Lücken mit Tests schließen.
- **CI-Prüfung (Commit-Tag):** Bei UI-Änderungen Commit-Message um `[ci:screenshots=s04_grow_room]` ergänzen; Ergebnis-Artifact vor Abschluss prüfen.

## `GAME-06` · `P1` · `OPEN` — Gameplay- und Savegame-Regression für 3D-Pflanzenpilot absichern
- **Abhängigkeit:** Vorbereitung parallel zu `WORLD-06`; In-Game-Abnahme erst mit lauffähigem Pflanzenpilot.
- **Scope:** `lib/core/sim/**`, `lib/core/state/**`, `lib/ui/game/**`, `test/core/**`, `test/game/**`.
- **Aufgabe:** Sicherstellen, dass die 3D-Darstellung ausschließlich die Visualisierung ergänzt und keine bestehende Pflanzen-Simulation, Wachstumsphasen, Statuswerte, Interaktionen, Inventar-/Zeltlogik oder Savegames verändert. Bestehende 2D-Fallbacks müssen verfügbar bleiben.
- **Prüfungen:** Pflanzenzustände und Entwicklungsphasen korrekt auf 3D-Modelle abbilden; mehrere Pflanzen/Slots; Pflanzenwechsel und Szenenwechsel; Speichern/Laden; geschlossene/geöffnete Zeltansicht; Fallback bei deaktiviertem oder fehlgeschlagenem 3D-Renderer.
- **Leitplanke:** Keine Gameplay-Mechanik in `flutter_scene` verlagern. Flame/Core bleiben für Simulation, Interaktionen und Zustandsverwaltung verantwortlich.
- **Abnahme:** Regressionstests grün und gleiche Gameplay-Ergebnisse mit 3D-Pilot aktiviert/deaktiviert. Keine Freigabe der gemeinsamen Engine vor DEV-05/06.
