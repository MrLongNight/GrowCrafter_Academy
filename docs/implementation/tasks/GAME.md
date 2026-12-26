# Lane `GAME` — Simulation, Balance & Core-Loop

> **Chat-Ausgabe:** Im Chat nur kurz (Task-ID, Commit-Hash, 1–2 Zeilen Ergebnis). Alle Details/Probleme hier in die Datei schreiben.

## `GAME-01` · `P0` · `IN_PROGRESS` — Simulations-Balance-Pass (frischer CI-Lauf läuft)
- **Commits:** `945f2a68`, `3c1d14f8`, `676beb4e`
- **Scope:** `lib/core/sim/**`, `docs/quality/balance_report.md`, `docs/implementation/M3-simulation-status.md`, `test/core/sim/**`.
- **Stand:** Harness trennt jetzt echte Tode von `alive unfinished` (`3c1d14f8`). Frischer 200-Seed-Workflow `DEV · Simulation Balance QA` (`51930619053`) wurde gestartet und läuft auf `3bc71070`. Danach Werte prüfen und Koeffizienten nur bei Bedarf nachjustieren.

## `GAME-03` · `P1` · `OPEN` — First-5-Minutes-Onboarding (Guided First Grow)
- **Scope:** `lib/core/state/**`, `lib/ui/game/**`, `lib/l10n/**`, zugehörige Tests unter `test/`.
- **Aufgabe:** Schlanke, nicht-blockierende Onboarding-Checkliste (Samen kaufen → Zelt öffnen → Pflanze starten → erste Pflege → erster Kurs) mit DE/EN-l10n und Savegame-Status.

## `GAME-04` · `P1` · `OPEN` — Smart-Grow-Automatisierungs-Feedback & Alarme prüfen
- **Scope:** `lib/core/automation/**`, `lib/ui/game/**`, `test/core/automation/**`.
- **Aufgabe:** Zeitschaltuhr-, VPD-/Feuchtigkeits-Alarm- und Offline-Fortschritts-Meldungen auf Verständlichkeit prüfen (Realismus-Regel: Fernwerte nur mit `GrowLink`!) und Lücken mit Tests schließen.
