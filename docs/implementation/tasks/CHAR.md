# Lane `CHAR` — Charakter & Steuerung

> Im Chat nur kurz; Details hier. Max. 5 `OPEN`-Tasks. Optik nimmt nur der Nutzer ab.

## `CHAR-12` · `P0` · `BLOCKED` — Aktuelle Figur durch 2D-Figuren aus NPC-Bogen ersetzen
- **Ziel:** Vorhandene Spielerfigur durch die 2D-Figuren aus dem NPC-Bogen ersetzen (ohne fremdes Markenlogo).
- **Scope:** `game_assets/runtime/characters/**`, `lib/game/character/**`, Manifest.
- **Abhängigkeiten:** **Nutzer-`JA` erforderlich** (Optik- und Architektur-Entscheidung).
- **Schritte:** Nach Freigabe NPC-Bogen zuschneiden, Logo-frei bereinigen, als 2D-Figur mit `bottom_center`-Anker einbinden; Alt-Referenzen sichern.
- **Abnahme:** `[ci:screenshots=s01_growshop,s02_seedshop]` in 16:9 und 20:9; Nutzer-Abnahme der Optik.
- **Ursache (BLOCKED):** Wartet auf ausdrückliches `JA` des Nutzers im Chat.

## `CHAR-08` · `P1` · `OPEN` — Parallele 3D-Modellsuche (CC0/lizenzfrei)
- **Ziel:** Geeignete lizenzfreie, geriggte 3D-Charaktermodelle für `LAB-01` und spätere Ausbaustufen sammeln und bewerten.
- **Scope:** `docs/implementation/char/CHAR-08-model-evaluation.md`.
- **Abhängigkeiten:** keine (läuft parallel zu `CHAR-12`).
- **Schritte:** Kandidaten mit Lizenzbeleg, Polygon-/Dateigröße, Rig-Kompatibilität (Blender/glTF) dokumentieren.
- **Abnahme:** Aktualisierte Bewertungsliste mit max. 3 empfohlenen Kandidaten und Lizenzlinks.

## `CHAR-10` · `P1` · `OPEN` — Touch-Steuerung und Kleiderschrank
- **Ziel:** Zuverlässige Touch-Ziele, saubere Laufwege in allen aktiven Szenen und persistentes Outfit nach Neustart.
- **Scope:** `lib/game/character/**`, `lib/features/wardrobe/**`, zugehörige Tests.
- **Abhängigkeiten:** keine.
- **Schritte:** Prüfen, was bereits `DONE (QM)` ist; Restlücken bei Laufwegen/Persistenz schließen.
- **Abnahme:** Tests grün; `[ci:screenshots=s03_wohnzimmer]` nach Outfit-Wechsel.

## `CHAR-04` · `P1` · `READY_FOR_QM` — Comic-Stil gegen Goldens
- **Stand:** Konturen und Bodenschatten angepasst, Regressionstests vorhanden.

## `CHAR-05` · `P2` · `READY_FOR_QM` — Ankunftsgeste `idle_talking`
- **Stand:** Kehrt zu `idle` zurück, Interaktionen haben Vorrang.

## `CHAR-07` · `P2` · `READY_FOR_QM` — Pflanzenmodell-Auswertung
- **Stand:** Alle drei Hero-GLBs geprüft (Run `52014175442`: 1,3 / 2,4 / 3,9 MB; Diagnose `52014387815`). Weiterverwendung in `LAB-01` / `ASSETS-07`.

## `CHAR-11` · `P2` · `BLOCKED` — 2D-C01-Altlasten entfernen
- **Ursache (BLOCKED):** Entfernen erst nach Referenzsuche + Nutzer-`JA` (`NUR MIT MEINEM JA`: keine Asset-Löschung ohne Freigabe).
