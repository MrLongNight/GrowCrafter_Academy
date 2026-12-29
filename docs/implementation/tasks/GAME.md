# Lane `GAME` — Simulation, Balance & Core-Loop

## `GAME-05` · `P0` · `IN_PROGRESS` — `alive unfinished` nach 150 Tagen
- Fix (`9f67c537`, `preflower` 12/12) auf `main`; Todesraten ok (`perfect` 9,5 %, `solid` 11,5 %, `neglect` 100 %). Offen: bestätigender 200-Seed-Run (≥ 90 % `perfect` erreichen `ripe`).

## `GAME-07` · `P0` · `OPEN` — `skill_tree.json` als einzige Kursquelle
- `D-061/D-062` abschließen + Save-Migration testen; Alt-Kataloge erst nach Nutzer-`JA` löschen.

## `GAME-09` · `P1` · `OPEN` — Vertical-Slice-Journey
- Nach `GAME-05`/`07`: automatischer Test T1 → Kauf → Aufbau → Saat → Ernte → Trocknung → Curing → Entsorgung inkl. Save/Load.

## `GAME-02` · `P1` · `OPEN` — Economy-Balance
- Startset + erste Samen mit 500 Coins, zweiter Grow über Ernte/Jobs erreichbar (`lib/core/config/`).

## `GAME-08` · `P1` · `OPEN` — Feature-Flag `kEnableCosmeticIap`
- Default `false` (im Release 1.0 unsichtbar, Code bleibt erhalten); Widget-Test für `false`/`true`.

## `GAME-10` · `P2` · `OPEN` — Save-Robustheit
- Migrationskette v1→aktuell, `.bak` bei korrupter Datei, Export/Import-Tests.

## `GAME-03` · `P1` · `IN_PROGRESS` — Guided First Grow
- Checkliste vorhanden (`950dd7e2`); offen: Schritte automatisch durch echte Spielereignisse abhaken (`[ci:screenshots=city_map,s04_grow_room]`).

## `GAME-04` · `P1` · `IN_PROGRESS` — Smart-Grow-Alarme
- Remote-Alarme aus `remoteTelemetry`; offen: Zeitschaltuhr-Feedback & `GrowLink`-Feed prüfen (`[ci:screenshots=s04_grow_room]`).
