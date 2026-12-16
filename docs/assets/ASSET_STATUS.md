# Gemini-MVP-Asset-Tracking

Stand: 2026-12-16 · Aktiver Tracker für den Gemini-basierten MVP-Asset-Workflow.

## Verbindlicher Workflow

- **Quelle:** Gemini; keine neuen MVP-Assets aus NebulaCafe / Game Asset Studio.
- **Import:** GitHub Action **ASSETS · Process One Scene**.
- **Szenen und statische Grafiken:** WebP mit Transparenz, soweit das Asset freigestellt ist; Szenenhintergründe als WebP.
- **Audio:** OGG Vorbis.
- **Freigabe:** Generierung, erfolgreicher Pipeline-Import, technische QA, Sichtprüfung und finale Freigabe sind getrennte Schritte. Ein importiertes Asset gilt nicht automatisch als freigegeben.
- **Statuswerte:** `OFFEN`, `IN_ARBEIT`, `TECHNISCH_GEPRÜFT`, `SICHTPRÜFUNG_OFFEN`, `FREIGEGEBEN`, `BLOCKIERT`.

## Aktiver MVP-Umfang

| Asset-Gruppe | Zielumfang | Zielformat | Pipeline / Verarbeitung | Generierung | Import / QA | Sichtprüfung / Freigabe |
|---|---|---|---|---|---|---|
| `S01_growshop` | Growshop-Innenraum inkl. benötigter Interaktions-/Hotspot-Flächen | WebP | `ASSETS · Process One Scene` | OFFEN | OFFEN | OFFEN |
| `S02_seedshop` | Seedshop-Innenraum inkl. benötigter Interaktions-/Hotspot-Flächen | WebP | `ASSETS · Process One Scene` | OFFEN | OFFEN | OFFEN |
| `S03_wohnzimmer` | Wohnzimmer-Hintergrund und benötigte Szenenobjekte | WebP | `ASSETS · Process One Scene` | OFFEN | OFFEN | OFFEN |
| `S05_schlafzimmer_growzelt` | Growzelt-Innenraum und Szenenobjekte | WebP | `ASSETS · Process One Scene` | OFFEN | OFFEN | OFFEN |
| `S11_entsorgung` | Entsorgungsraum/-bereich und Interaktionsobjekte | WebP | `ASSETS · Process One Scene` | OFFEN | OFFEN | OFFEN |
| Pflanzenkörper | Zusammenhängender Lebenszyklus für die im MVP benötigten Phasen und Zustände; Gefäße bleiben separate Layer | WebP mit Alpha | `ASSETS · Process One Scene` | OFFEN | OFFEN | OFFEN |
| Charakter | MVP-Spielercharakter inkl. benötigter Basis-/Animationsdarstellung | WebP mit Alpha | `ASSETS · Process One Scene` | OFFEN | OFFEN | OFFEN |
| P0-SFX | Interaktions-SFX für UI, Gießen, Zelt-Reißverschluss und Lüfterstufen gemäß Audio-Scope | OGG Vorbis | `ASSETS · Process One Scene` / Audio-Import gemäß Pipeline | OFFEN | OFFEN | OFFEN |

**Hinweis zum Status:** Die Zeilen sind Tracking-Slots, keine Behauptung, dass Dateien bereits generiert oder importiert wurden. Der zugehörige Implementierungs-/Importfortschritt ist in W3.1–W3.3 des [MVP-Implementierungsplans](../implementation/MVP-Implementierungsplan.md) nachzuhalten.

## Archiv: bisheriges NebulaCafe-/PNG-Inventar

<badge>ARCHIVIERT / OBSOLET</badge>

Das frühere Inventar mit 134 Runtime-PNGs, 47 Quell-/Master-PNGs, 77 Draft-PNGs, dem 220-Einträge-Manifest und den zugehörigen Alpha-/Transparenz-Audits dokumentiert ausschließlich den historischen Bestand aus dem NebulaCafe-/Game-Asset-Studio-Workflow. Es ist **kein aktiver MVP-Asset-Tracker**, keine Freigabe und kein Nachweis für die neue Gemini-Pipeline. Die alten PNG-Dateien und Audit-Artefakte bleiben als historische Repository-Bestände erhalten, bis sie in einem separaten, freigegebenen Bereinigungs-Task behandelt werden.

Insbesondere gelten weiterhin:
- Historische Suffixe wie `_final.png` sind keine Freigabe.
- Frühere `draft`-/Manifest-Angaben werden nicht auf Gemini-Ergebnisse übertragen.
- Kein altes Asset wird durch diesen Dokumentations-Sync automatisch als rechtlich, technisch oder visuell freigegeben eingestuft.
- Die alte NebulaCafe-/Game-Asset-Studio-Rechteprüfung ist kein Ersatz für Quellen-/Lizenznachweise der neuen Assets.

