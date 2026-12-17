# Gemini-MVP-Asset-Tracking

Stand: 2026-12-17 · Aktiver Tracker für den Gemini-basierten MVP-Asset-Workflow.

## Verbindlicher Workflow

- **Quelle:** Gemini; keine neuen MVP-Assets aus NebulaCafe / Game Asset Studio.
- **Import:** GitHub Action **ASSETS · Process One Scene**.
- **Szenen und statische Grafiken:** WebP mit Transparenz, soweit das Asset freigestellt ist; Szenenhintergründe als WebP.
- **Audio:** OGG Vorbis.
- **Freigabe:** Generierung, erfolgreicher Pipeline-Import, technische QA, Sichtprüfung und finale Freigabe sind getrennte Schritte. Ein importiertes Asset gilt nicht automatisch als freigegeben.
- **Statuswerte:** `OFFEN`, `IN_ARBEIT`, `TECHNISCH_GEPRÜFT`, `SICHTPRÜFUNG_OFFEN`, `FREIGEGEBEN`, `BLOCKIERT`.

## Aktiver MVP-Umfang

Die Szenen-IDs folgen verbindlich `docs/assets/SCENE_REGISTRY.md`: `S01`–`S10`. `S10_entsorgung` ist die kanonische Entsorgungs-Szene; `S11_entsorgung` ist keine gültige ID.

| Asset-Gruppe | Zielumfang | Zielformat | Pipeline / Verarbeitung | Generierung | Import / QA | Sichtprüfung / Freigabe |
|---|---|---|---|---|---|---|
| `S01_growshop` | Growshop-Innenraum inkl. benötigter Interaktions-/Hotspot-Flächen | WebP | `ASSETS · Process One Scene` | FREIGEGEBEN | FREIGEGEBEN | FREIGEGEBEN (298 Runtime-WebPs) |
| `S02_seedshop` | Seedshop-Innenraum inkl. benötigter Interaktions-/Hotspot-Flächen | WebP | `ASSETS · Process One Scene` | FREIGEGEBEN | FREIGEGEBEN | FREIGEGEBEN (124 Runtime-WebPs) |
| `S03_wohnzimmer` | Wohnzimmer-Hintergrund und benötigte Szenenobjekte | WebP | `ASSETS · Process One Scene` | FREIGEGEBEN | FREIGEGEBEN | FREIGEGEBEN (294 Runtime-WebPs) |
| `S04_schlafzimmer_growzelt` | Schlafzimmer und Growzelt-Innenraum inkl. Szenenobjekte | WebP | `ASSETS · Process One Scene` | FREIGEGEBEN | FREIGEGEBEN | FREIGEGEBEN (89 Runtime-WebPs) |
| `S10_entsorgung` | Entsorgungsraum/-bereich und Interaktionsobjekte | WebP | `ASSETS · Process One Scene` | OFFEN | OFFEN | OFFEN |
| Pflanzenkörper | Zusammenhängender Lebenszyklus für die im MVP benötigten Phasen und Zustände; Gefäße bleiben separate Layer | WebP mit Alpha | `ASSETS · Process One Scene` | OFFEN | OFFEN | OFFEN |
| `C01_character-male` | MVP-Spielercharakter: 81 transparente WebP-Frames aus 7 Sheets | WebP mit Alpha | `ASSETS · Process One Scene` + `ASSETS · Approve Character for Game` | FREIGEGEBEN | FREIGEGEBEN (81 Frames, QA erfolgreich) | FREIGEGEBEN (Runtime-Manifest: 81× `approved`) |
| P0-SFX | Interaktions-SFX für UI, Gießen, Zelt-Reißverschluss und Lüfterstufen gemäß Audio-Scope | OGG Vorbis | `ASSETS · Process One Scene` / Audio-Import gemäß Pipeline | OFFEN | OFFEN | OFFEN |

**Freigabe-/Integrationsstand (2026-12-17):** S01–S04 sind vom Nutzer für die Asset-Ablage in `game_assets/` freigegeben: insgesamt 805 `_OK.webp`-Dateien (S01 298, S02 124, S03 294, S04 89). Die Freigabe wurde in den jeweiligen Layer-Metadaten dokumentiert. S03/S04 wurden von `_QA.webp` nach `_OK.webp` umbenannt. Diese Freigabe bedeutet ausdrücklich keine Übernahme nach `assets/`; Runtime-Sync ist ein separater Implementierungsschritt. Die QA-Anchor-Hinweise bleiben nachvollziehbar. `licenseVerified` bleibt bis zur separaten Lizenzprüfung `false`.

## Archiv: bisheriges NebulaCafe-/PNG-Inventar

**ARCHIVIERT / OBSOLET**

Das frühere Inventar mit 134 Runtime-PNGs, 47 Quell-/Master-PNGs, 77 Draft-PNGs, dem 220-Einträge-Manifest und den zugehörigen Alpha-/Transparenz-Audits dokumentiert ausschließlich den historischen Bestand aus dem NebulaCafe-/Game-Asset-Studio-Workflow. Es ist **kein aktiver MVP-Asset-Tracker**, keine Freigabe und kein Nachweis für die neue Gemini-Pipeline. Die alten PNG-Dateien und Audit-Artefakte bleiben als historische Repository-Bestände erhalten, bis sie in einem separaten, freigegebenen Bereinigungs-Task behandelt werden.

Insbesondere gelten weiterhin:
- Historische Suffixe wie `_final.png` sind keine Freigabe.
- Frühere `draft`-/Manifest-Angaben werden nicht auf Gemini-Ergebnisse übertragen.
- Kein altes Asset wird durch diesen Dokumentations-Sync automatisch als rechtlich, technisch oder visuell freigegeben eingestuft.
- Die alte NebulaCafe-/Game-Asset-Studio-Rechteprüfung ist kein Ersatz für Quellen-/Lizenznachweise der neuen Assets.



**Charakterfreigabe (2026-12-17):** `C01_character-male` ist nach erfolgreichem QA-Lauf #86 und expliziter Nutzerfreigabe durch Approval-Run #1 in den Game-Runtime-Bestand übernommen. Alle 81 Frames sind im `game_assets/runtime/manifest.json` mit `status: approved` und `approval: approved` registriert. Die Runtime-Dateien liegen unter `game_assets/runtime/sprites/characters/C01_character-male/`; die Quelldateien und `_OK.webp`-Freigabekopien verbleiben in `game_assets/sprites/characters/C01_character-male/`. `licenseVerified` bleibt bis zur separaten Lizenzprüfung `false`.


**C01-Spielintegration (branch `feature/c01-character-game-integration`):** Die Flutter-Onboarding-Karte und der Tap-to-Walk-Renderer verwenden die freigegebenen C01-Runtime-WebP-Frames. `pubspec.yaml` bindet den dedizierten Character-Ordner ein. Der Save-Key bleibt kompatibel als `player.appearance.characterId = mvp_grower`; die App akzeptiert diesen Wert jetzt als gültige MVP-Auswahl. Build-/Widget-Test-Ergebnis wird durch CI nach Commit geprüft.
