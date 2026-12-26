# Lane `GAME` — Simulation, Balance & Core-Loop

## `GAME-01` · `P0` · `READY_FOR_QM` — Simulations-Balance-Pass (71 % Todesrate fixen)
- **Commit:** `945f2a68` *(CI `51881791515` läuft noch; Antigravity prüft `dart run tool/sim_balance.dart` lokal)*
- **Scope:** `lib/core/sim/**`, `docs/quality/balance_report.md`, `docs/implementation/M3-simulation-status.md`, `test/core/sim/**`.

## `GAME-02` · `P1` · `READY_FOR_QM` — Economy- & Spieltempo-Balance geprüft
- **Scope:** `game_assets/runtime/data/starter_setup.json`, `lib/core/economy/**`, `docs/quality/balance_report.md`, `test/core/economy/**`.
- **Aufgabe:** Start-Coins, Starter-Setup-Kosten, Samenpreise, Job-Verdienst und Ernte-Belohnung durchrechnen (erster Durchlauf ohne Sackgasse finanzierbar?). Engpässe beheben + Unit-Tests.

## `GAME-03` · `P1` · `OPEN` — First-5-Minutes-Onboarding (Guided First Grow)
- **Scope:** `lib/core/state/**`, `lib/ui/game/**`, `lib/l10n/**`, zugehörige Tests unter `test/`.
- **Aufgabe:** Schlanke, nicht-blockierende Onboarding-Checkliste (Samen kaufen → Zelt öffnen → Pflanze starten → erste Pflege → erster Kurs) mit DE/EN-l10n und Savegame-Status.
