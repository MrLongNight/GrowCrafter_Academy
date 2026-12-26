# Lane `ASSETS` — Asset-Pipeline & Keying

> **Chat-Ausgabe:** Im Chat nur kurz (Task-ID, Commit-Hash, 1–2 Zeilen Ergebnis). Alle Details/Probleme hier in die Datei schreiben.

## `ASSETS-02` · `P1` · `READY_FOR_QM` — S01-Pipeline-Findings in Import-Skripte überführen
- **Commit:** `14c55d15`
- **Scope:** `docs/world/S01_PIPELINE_FINDINGS.md` (read-only), `tool/assets/**`.
- **QM-Befund:** `PYTHONPATH=tool/assets python3 -m unittest tool/assets/test_s01_pipeline_gates.py -v` → **5 / 6 grün, 1 fehlgeschlagen:**
  - `test_white_frame_is_trimmed_only_around_magenta_sheet`: `AssertionError: (40, 40) != (36, 36)` — der weiße Außenrahmen wurde in `tool/assets/s01_pipeline_gates.py` nicht entfernt.
- **Nacharbeit erledigt (2026-12-26):** Commit `2f9346b` (`[CI-04] Trim full S01 white export frame`) erhöht das per-Kante-Limit von 5 % auf 10 %. Dadurch werden die vier weißen Randpixel jeder Seite des 44×44-Regressionstests entfernt, ohne die bestehende Magenta-Erkennung zu lockern.
- **Verifikation:** `test_s01_pipeline_gates.py` isoliert mit dem aktuellen Helper ausgeführt: **6 / 6 grün**. Der aktuelle DEV-Asset-Tooling-Job lief ebenfalls erfolgreich (276 bestehende Tests und `compileall`; die neue Testdatei ist in dessen expliziter Testliste nicht enthalten). Task ist damit bereit für QM.

## `ASSETS-03` · `P1` · `READY_FOR_QM` — `seedshop_products` & `S07_balkon` Dateinamen-Prüfskript vorbereiten
- **Scope:** `tool/assets/**` plus Einbindung des Regressionstests in `.github/workflows/dev-test-asset-tools.yml`.
- **Umsetzung:** `audit_manifest_filenames.py` prüft Bilddateien in einem angegebenen Ordner read-only gegen `manifest.json`. Es erkennt Zeitstempel-Namen nach `^\\d+\\.(jpg|png)$`, zeigt fehlende/unerwartete Dateien als Soll-vs-Ist-Differenz und meldet Manifest-Einträge ohne Dateinamen. Unterstützte Manifest-Felder: `filename`, `source_filename`, `drive_filename`, `repo_target_path`, `repo_path`.
- **Aufruf:** `python tool/assets/audit_manifest_filenames.py --asset-dir <ORDNER> [--manifest <PFAD>]`; ohne `--manifest` wird `<ORDNER>/manifest.json` verwendet. Exit-Code 1 signalisiert Abweichungen, 2 einen ungültigen Aufruf/ein ungültiges Manifest. Es werden keine Assets verändert.
- **Tests:** 6 Unit-Tests für exakten Match, Zeitstempel-Dateinamen, Soll-/Ist-Abweichungen, Regex-Grenzen, fehlende Manifest-Dateinamen und ungültige Manifest-Struktur lokal erfolgreich ausgeführt; `py_compile` erfolgreich. Die Testdatei wurde in die explizite DEV-Asset-Tooling-Testliste aufgenommen.
- **Hinweis zur Datenlage:** Im aktuellen Repository gibt es noch keinen Ordner `seedshop_products` und unter `game_assets/scenes/S07_balkon` liegt derzeit nur die Verzeichnisstruktur mit `.gitkeep`; daher wurden keine echten Uploads gegen reale Manifeste ausgewertet. Das Prüfskript ist für beide Ordner nutzbar, sobald Manifest und Uploads vorhanden sind.


## Lane-Queue · `EMPTY`
- **Stand:** 2026-12-26. Nach frischem Abruf von `main` enthält diese Datei ausschließlich ASSETS-02 und ASSETS-03; beide stehen auf `READY_FOR_QM`. Es gibt keine `REWORK`-, `IN_PROGRESS`- oder `OPEN`-Aufgabe, die gemäß Lane-Priorität übernommen werden kann.
- **Nächster Schritt:** Erst eine neue Aufgabe mit Status `OPEN` in dieser Datei eintragen; bis dahin keine Task-Auswahl oder Implementierung erfinden.
