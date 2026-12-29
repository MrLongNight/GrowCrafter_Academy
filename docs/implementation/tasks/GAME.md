# Lane `GAME` — Simulation, Balance & Core-Loop

> Im Chat nur kurz; Details hier.

## `GAME-05` · `P0` · `IN_PROGRESS` — `alive unfinished` nach 150 Tagen
- Run `51930619053`: Todesraten ok (`perfect` 9,5 %, `solid` 11,5 %, `neglect` 100 %), aber 123/200 `perfect` und 118/200 `solid` werden nicht reif.
- **Stand:** Fix (`9f67c537`, `preflower` bleibt auf 12/12) liegt bereits auf `main`; es fehlt nur noch der bestätigende 200-Seed-Lauf (`DEV · Simulation Balance QA`).
- **Scope:** `lib/core/sim/**`, `test/core/sim/**`, `docs/quality/balance_report.md`.
- **Abnahme:** ≥ 90 % der überlebenden `perfect`-Pflanzen erreichen `ripe` in der Zieldauer; Regressionstest.

## `GAME-07` · `P0` · `OPEN` — Auf `skill_tree` als einzige Kursquelle migrieren
- **Scope:** `lib/core/academy/**`, `lib/core/courses/**`, `lib/data/content/**`, `pubspec.yaml`.
- D-061/D-062 abschließen: Freischaltungen, Prüfungen, Shop-Gating nur über `skill_tree.json`; Save-Migration mit Test; danach Alt-Kataloge entfernen.

## `GAME-03` · `P1` · `IN_PROGRESS` — Guided First Grow
- Checkliste im HUD + Savegame vorhanden (`950dd7e2`). **Neu:** Schritte sollen sich durch echte Spielereignisse automatisch abhaken, nicht manuell. Tests und Screenshots prüfen.
- **CI-Prüfung (Commit-Tag):** Commit-Message um `[ci:screenshots=city_map,s04_grow_room]` und/oder `[ci:android=01_city_map,05_s04_grow_room]` ergänzen; Ergebnis-Artifact vor Abschluss prüfen.

## `GAME-04` · `P1` · `IN_PROGRESS` — Smart-Grow-Alarme
- Remote-Alarme nur noch aus `remoteTelemetry` (umgesetzt). **Offen:** Zeitschaltuhr-Feedback, Offline-Meldungen, UI-Verständlichkeit. Prüfen, ob ein gekauftes `GrowLink` den Feed im echten Spiel auch befüllt.
- **CI-Prüfung (Commit-Tag):** Bei UI-Änderungen Commit-Message um `[ci:screenshots=s04_grow_room]` ergänzen; Ergebnis-Artifact vor Abschluss prüfen.

## `GAME-09` · `P1` · `OPEN` — Vertical-Slice-Journey
- Abhängig von `GAME-05/07`.
- Automatischer Test: Kurs T1 → Kauf → Aufbau → Saat → Ernte → Trocknung → Curing → Entsorgung, mit Speichern/Laden dazwischen.

## `GAME-02` · `P1` · `OPEN` — Economy-Balance
- Startset + erste Samen mit 500 Coins, zweiter Grow über Ernte-Fortschritt/Jobs erreichbar, keine Sackgasse bei totem Grow. Werte nur in `lib/core/config/`.

## `GAME-08` · `P1` · `OPEN` — Werbung/IAP aus 1.0 ausblenden
- `iapPack`-Vorschauen und Dev-Toggle im Release unsichtbar (Plan P-4).

## `GAME-10` · `P2` · `OPEN` — Save-Robustheit
- Migrationskette von v1 bis aktuell, korrupte Datei → `.bak`, Export/Import im UI prüfen.
