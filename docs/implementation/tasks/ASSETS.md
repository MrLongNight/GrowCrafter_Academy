# Lane `ASSETS` — Asset-Pipeline & Keying

> **Chat-Ausgabe:** Im Chat nur kurz (Task-ID, Commit-Hash, 1–2 Zeilen Ergebnis). Alle Details/Probleme hier in die Datei schreiben.

## `ASSETS-02` · `P1` · `OPEN` — S01-Pipeline-Findings in Import-Skripte überführen
- **Scope:** `docs/world/S01_PIPELINE_FINDINGS.md` (read-only), `tool/assets/**`.
- **Aufgabe:** Import-Gates umsetzen (`total_assets == len(items)`, Abweisung veralteter L3-Referenzen, automatische Weißrahmen-Erkennung um Magenta-Sheets vor dem Keying) + Python-Unit-Tests unter `tool/assets/test_*.py`.

## `ASSETS-01` · `P1` · `BLOCKED (Binärzugriff — Antigravity-VM)` — `out_sh_t3_02` nachkeyen
- **Hinweis für ChatGPT:** Überspringen und mit **`ASSETS-02`** weitermachen. *(ChatGPT-Connector hat keinen Binärzugriff auf JPG/WebP; die 4 WebPs werden über Antigravity in der VM oder per Runner erledigt.)*
- **Details:** `out_sh_t3_02__grid2x2__m_NEW.jpg` (`1152×864`) hat 18 px Außen- + 16 px Mittelkreuz-Weißrahmen (`x=568..583`, `y=424..439`), innen Magenta (`[255, 10, 255]`). Blocker-Notiz aus `0556d2e8` bestätigt.
