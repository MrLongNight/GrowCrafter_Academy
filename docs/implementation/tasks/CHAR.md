# Lane `CHAR` — Charakter & Steuerung

> Im Chat nur kurz; Details hier. Modelltausch (`CHAR-08/09`) ist auf v1.1 verschoben (Plan P-3).

## `CHAR-04` · `P1` · `READY_FOR_QM` — Comic-Stil gegen Goldens
- Konturen und Bodenschatten angepasst, Regressionstests vorhanden.

## `CHAR-05` · `P2` · `READY_FOR_QM` — Ankunftsgeste `idle_talking`
- Kehrt zu `idle` zurück, Interaktionen haben Vorrang.

## `CHAR-07` · `P2` · `READY_FOR_QM` — Pflanzenmodell-Auswertung
- Alle drei Hero-GLBs geprüft (Run `52014175442`: 1,3 / 2,4 / 3,9 MB; Diagnose `52014387815`). Weiterverwendung in `ASSETS-07`. `CHAR-06` damit geschlossen.

## `CHAR-10` · `P1` · `OPEN` — Touch-Steuerung und Kleiderschrank (ehem. `CHAR-02/03`)
- Zuerst prüfen, was davon bereits `DONE (QM)` ist. Touch-Ziele, Laufwege in 1.0-Szenen, Outfit bleibt nach Neustart.

## `CHAR-11` · `P2` · `OPEN` — 2D-C01-Altlasten entfernen
- Ungenutzte C01-PNG-Rig-Assets und `pubspec.yaml`-Einträge entfernen, erst nach Referenzsuche; APK-Größe notieren (mit `DEV-11`).

## `CHAR-08` · `P2` · `BLOCKED` — Modellkandidaten (v1.1)
- Zwischenstand in `docs/implementation/char/CHAR-08-model-evaluation.md`.
