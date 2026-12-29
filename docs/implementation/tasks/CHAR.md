# Lane `CHAR` — Charakter & Steuerung

## `CHAR-12` · `P0` · `BLOCKED` — 2D-Figuren aus NPC-Bogen (ohne fremdes Markenlogo)
- Wartet auf Nutzer-`JA` (Optik); danach zuschneiden, bereinigen und mit `bottom_center`-Anker einbinden.

## `CHAR-08` · `P1` · `OPEN` — Parallele 3D-Charaktermodell-Suche
- Lizenzfreie, geriggte Kandidaten in `docs/implementation/char/CHAR-08-model-evaluation.md` (max. 3 Empfehlungen).

## `CHAR-10` · `P1` · `OPEN` — Touch-Steuerung & persistenter Kleiderschrank
- Lücken bei Laufwegen und Outfit-Persistenz schließen; `[ci:screenshots=s03_wohnzimmer]`.

## `CHAR-04` · `P1` · `READY_FOR_QM` — Comic-Stil gegen Goldens
- Konturen/Bodenschatten angepasst, Regressionstests vorhanden.

## `CHAR-05` · `P2` · `READY_FOR_QM` — Ankunftsgeste `idle_talking`
- Kehrt zu `idle` zurück, Interaktionen haben Vorrang.

## `CHAR-07` · `P2` · `READY_FOR_QM` — Pflanzenmodell-Auswertung
- 3 Hero-GLBs geprüft (Run `52014175442`: 1,3 / 2,4 / 3,9 MB; Diagnose `52014387815`). Weiterverwendung in `ASSETS-05`/`WORLD-06`.

## `CHAR-11` · `P2` · `BLOCKED` — 2D-C01-Altlasten entfernen
- Erst nach Referenzsuche + Nutzer-`JA`.
