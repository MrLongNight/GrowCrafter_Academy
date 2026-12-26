# Lane `ASSETS` — Asset-Pipeline & Keying

> **Chat-Ausgabe:** Im Chat nur kurz (Task-ID, Commit-Hash, 1–2 Zeilen Ergebnis). Alle Details/Probleme hier in die Datei schreiben.

## `ASSETS-02` · `P1` · `IN_PROGRESS` — S01-Pipeline-Findings in Import-Skripte überführen
- **Scope:** `docs/world/S01_PIPELINE_FINDINGS.md` (read-only), `tool/assets/**`.
- **Aufgabe:** Import-Gates umsetzen (`total_assets == len(items)`, Abweisung veralteter L3-Referenzen, automatische Weißrahmen-Erkennung um Magenta-Sheets vor dem Keying) + Python-Unit-Tests unter `tool/assets/test_*.py`.

- **Umsetzung (2026-12-26):** Import-Gates für `total_assets` gegen die kanonische `assets[]`-Länge und veraltete/als superseded deklarierte L3-Dateireferenzen ergänzt. Vor dem Keying werden schmale weiße Export-Rahmen nur dann automatisch entfernt, wenn das innere Sheet als Magenta-Key-Sheet erkannt wird. Regressionstests liegen in `tool/assets/test_s01_pipeline_gates.py`. **Tests:** lokal nicht ausgeführt; Syntax-/Importprüfung und Python-Tests müssen im Repo-Runner bestätigt werden.
