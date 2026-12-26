# Lane `ASSETS` — Asset-Pipeline & Keying

## `ASSETS-01` · `P1` · `BLOCKED` — `out_sh_t3_02` nachkeyen (Weißrahmen entfernen)
- **Scope:** `game_assets/sprites/equipment/frames/out_sh_t3_02_*.webp`, `game_assets/sprites/equipment/equipment_frames_index.json`. *(Ausnahme: genau diese 4 WebPs dürfen ersetzt werden.)*
- **Problem:** `game_assets/sprites/equipment/out_sh_t3_02__grid2x2__m_NEW.jpg` (`1152×864`) hat einen **18 px reinweißen Außenrahmen** rundum + **16 px Mittelkreuz-Trenner** (`x=568..583`, `y=424..439`), innen normales Magenta (`RGB [255, 10, 255]`).
- **Aufgabe:**
  1. Weißränder/Trenner der 4 Zellen auf `#FF00FF` füllen oder wegschneiden (18 px außen / 8 px innen), mit `tool/assets/two_pass_keyer.py` (`remove_key_two_pass(..., background='magenta_#FF00FF')`) freistellen und mit 6 px Rand trimmen.
  2. Die 4 WebPs ersetzen, `UNKEYED`-Hinweis in `equipment_frames_index.json` entfernen und Größen aktualisieren. Kein Dart-Code nötig.
- **Blocker (2026-12-26):** Quelldatei, Ziel-WebPs, Index und Keyer-Code sind auf `main` auffindbar. Die verfügbare GitHub-Anbindung kann Textdateien lesen/schreiben, unterstützt aber keine Binär-Downloads; die lokale Git-Umgebung erreicht `github.com` mangels DNS nicht. Damit lassen sich die JPG-Quelle nicht lokal verarbeiten, die vier WebPs nicht erzeugen und die Python-Tests nicht belastbar ausführen. Kein Bild- oder Index-Änderung vorgenommen, kein Asset-Commit erstellt. **Wiederaufnahme:** Binärzugriff auf Repo-Dateien bzw. eine ausführbare Repo-CI/Workflow-Dispatch-Schnittstelle bereitstellen; anschließend exakt die vier Ziel-WebPs erzeugen, Index aktualisieren und Tests ausführen.

## `ASSETS-02` · `P1` · `OPEN` — S01-Pipeline-Findings in Import-Skripte überführen
- **Scope:** `docs/world/S01_PIPELINE_FINDINGS.md` (read-only), `tool/assets/**`.
- **Aufgabe:** Import-Gates umsetzen (`total_assets == len(items)`, Abweisung veralteter L3-Referenzen, automatische Weißrahmen-Erkennung um Magenta-Sheets vor dem Keying) + Python-Unit-Tests unter `tool/assets/test_*.py`.
