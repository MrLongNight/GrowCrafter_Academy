# Lane `ASSETS` — Asset-Pipeline & Keying

> **Chat-Ausgabe:** Im Chat nur kurz (Task-ID, Commit-Hash, 1–2 Zeilen Ergebnis). Alle Details/Probleme hier in die Datei schreiben.

## `ASSETS-02` · `P1` · `READY_FOR_QM` — S01-Pipeline-Findings in Import-Skripte überführen
- **Commit:** `14c55d15`
- **Scope:** `docs/world/S01_PIPELINE_FINDINGS.md` (read-only), `tool/assets/**`.
- **QM-Befund:** `PYTHONPATH=tool/assets python3 -m unittest tool/assets/test_s01_pipeline_gates.py -v` → **5 / 6 grün, 1 fehlgeschlagen:**
  - `test_white_frame_is_trimmed_only_around_magenta_sheet`: `AssertionError: (40, 40) != (36, 36)` — der weiße Außenrahmen wurde in `tool/assets/s01_pipeline_gates.py` nicht entfernt.
- **Nacharbeit erledigt (2026-12-26):** Commit `2f9346b` (`[CI-04] Trim full S01 white export frame`) erhöht das per-Kante-Limit von 5 % auf 10 %. Dadurch werden die vier weißen Randpixel jeder Seite des 44×44-Regressionstests entfernt, ohne die bestehende Magenta-Erkennung zu lockern.
- **Verifikation:** `test_s01_pipeline_gates.py` isoliert mit dem aktuellen Helper ausgeführt: **6 / 6 grün**. Der aktuelle DEV-Asset-Tooling-Job lief ebenfalls erfolgreich (276 bestehende Tests und `compileall`; die neue Testdatei ist in dessen expliziter Testliste nicht enthalten). Task ist damit bereit für QM.

## `ASSETS-03` · `P1` · `OPEN` — `seedshop_products` & `S07_balkon` Dateinamen-Prüfskript vorbereiten
- **Scope:** `tool/assets/**`.
- **Aufgabe:** Schlankes Prüfskript + Python-Unit-Test erstellen, das hochgeladene Zeitstempel-Dateinamen (`^\d+\.(jpg|png)$`) sofort meldet und eine klare Soll-vs-Ist-Liste gegen das jeweilige `manifest.json` ausgibt (ohne bestehende Assets zu ändern).
