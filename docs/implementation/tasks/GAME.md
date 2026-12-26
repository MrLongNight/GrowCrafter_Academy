# Lane `GAME` — Simulation, Balance & Core-Loop

> **Chat-Ausgabe:** Im Chat nur kurz (Task-ID, Commit-Hash, 1–2 Zeilen Ergebnis). Alle Details/Probleme hier in die Datei schreiben.

## `GAME-01` · `P0` · `IN_PROGRESS` — Simulations-Balance-Pass (200-Seed-Re-Run offen)
- **Scope:** `lib/core/sim/**`, `docs/quality/balance_report.md`, `docs/implementation/M3-simulation-status.md`, `test/core/sim/**`.
- **Stand:** Harness-Bug (`lightOn` + `neglect`) in `945f2a68` behoben. **Noch offen:** Neuen 200-Seed-Lauf über `DEV · Simulation Balance QA` (`dev-qa-simulation-balance.yml`) auswerten und Koeffizienten nur anpassen, falls `perfect > 10 %`, `solid > 25 %` oder `neglect < 80 %`. *(Lokal in VM zu langsam — bitte GitHub-Workflow nutzen.)*

## `GAME-03` · `P1` · `OPEN` — First-5-Minutes-Onboarding (Guided First Grow)
- **Scope:** `lib/core/state/**`, `lib/ui/game/**`, `lib/l10n/**`, zugehörige Tests unter `test/`.
- **Aufgabe:** Schlanke, nicht-blockierende Onboarding-Checkliste (Samen kaufen → Zelt öffnen → Pflanze starten → erste Pflege → erster Kurs) mit DE/EN-l10n und Savegame-Status.

## `GAME-04` · `P1` · `OPEN` — Smart-Grow-Automatisierungs-Feedback & Alarme prüfen
- **Scope:** `lib/core/automation/**`, `lib/ui/game/**`, `test/core/automation/**`.
- **Aufgabe:** Zeitschaltuhr-, VPD-/Feuchtigkeits-Alarm- und Offline-Fortschritts-Meldungen auf Verständlichkeit prüfen (Realismus-Regel: Fernwerte nur mit `GrowLink`!) und Lücken mit Tests schließen.
