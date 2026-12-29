# Lane `GAME` — Simulation, Balance & Core-Loop

> Im Chat nur kurz; Details hier. Max. 5 `OPEN`-Tasks.

## `GAME-05` · `P0` · `IN_PROGRESS` — `alive unfinished` nach 150 Tagen
- **Stand:** Fix (`9f67c537`, `preflower` bleibt auf 12/12) auf `main`. Todesraten ok (`perfect` 9,5 %, `solid` 11,5 %, `neglect` 100 %).
- **Offen:** Bestätigender 200-Seed-Lauf (`DEV · Simulation Balance QA`).
- **Abnahme:** ≥ 90 % der überlebenden `perfect`-Pflanzen erreichen `ripe` in der Zieldauer.

## `GAME-07` · `P0` · `OPEN` — Auf `skill_tree` als einzige Kursquelle migrieren
- **Ziel:** Freischaltungen, Prüfungen und Shop-Gating nur noch über `skill_tree.json`.
- **Scope:** `lib/core/academy/**`, `lib/core/courses/**`, `lib/data/content/**`, `pubspec.yaml`.
- **Abhängigkeiten:** keine.
- **Schritte:** D-061/D-062 abschließen, Save-Migration mit Test ergänzen; Alt-Kataloge erst nach Nutzer-`JA` löschen.
- **Abnahme:** Unit- und Migrations-Tests grün.

## `GAME-09` · `P1` · `OPEN` — Vertical-Slice-Journey
- **Ziel:** Automatisierter End-to-End-Test für den kompletten Kern-Loop.
- **Scope:** `test/integration/**` oder `test/core/sim/**`.
- **Abhängigkeiten:** `GAME-05`, `GAME-07`.
- **Schritte:** Kurs T1 → Kauf → Aufbau → Saat → Ernte → Trocknung → Curing → Entsorgung inkl. Save/Load dazwischen.
- **Abnahme:** Test in CI grün.

## `GAME-02` · `P1` · `OPEN` — Economy-Balance
- **Ziel:** Fairer Start mit 500 Coins, keine Sackgasse bei totem Grow.
- **Scope:** `lib/core/config/**`, `test/core/sim/**`.
- **Abhängigkeiten:** keine.
- **Schritte:** Startset + erste Samen finanzierbar, zweiter Grow über Ernte/Jobs erreichbar.
- **Abnahme:** Balance-Test prüft beide Pfade.

## `GAME-08` · `P1` · `OPEN` — Monetarisierung hinter Feature-Flag `kEnableCosmeticIap`
- **Ziel:** Code erhalten, aber im Release 1.0 sauber abschaltbar (nicht gestrichen).
- **Scope:** `lib/core/config/**`, Shop-/IAP-Widgets, Tests.
- **Abhängigkeiten:** keine.
- **Schritte:** Feature-Flag `kEnableCosmeticIap` (Default `false`) einführen; wenn `false`, bleiben `iapPack`-Vorschauen und Dev-Toggle unsichtbar.
- **Abnahme:** Widget-Test bestätigt `false` = unsichtbar, `true` = sichtbar.

## `GAME-10` · `P2` · `OPEN` — Save-Robustheit
- **Ziel:** Migrationskette v1→aktuell, `.bak` bei korrupter Datei, Export/Import-Prüfung.
- **Scope:** `lib/core/save/**`, Tests.
- **Abhängigkeiten:** keine.
- **Schritte:** Migrations- und Recovery-Tests ergänzen.
- **Abnahme:** CI-Tests grün.

## `GAME-03` · `P1` · `IN_PROGRESS` — Guided First Grow
- **Stand:** Checkliste im HUD + Savegame vorhanden (`950dd7e2`). **Offen:** Schritte durch echte Spielereignisse automatisch abhaken.
- **CI-Prüfung (Commit-Tag):** `[ci:screenshots=city_map,s04_grow_room]` `[ci:android=01_city_map,05_s04_grow_room]`.

## `GAME-04` · `P1` · `IN_PROGRESS` — Smart-Grow-Alarme
- **Stand:** Remote-Alarme aus `remoteTelemetry`. **Offen:** Zeitschaltuhr-Feedback, Offline-Meldungen, `GrowLink`-Befüllung im echten Spiel prüfen.
- **CI-Prüfung (Commit-Tag):** `[ci:screenshots=s04_grow_room]`.
