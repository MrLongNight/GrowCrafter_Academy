# Kanonisches Szenenregister

Die folgenden elf IDs sind die verbindliche Szenen-API des Projekts. Dieselben IDs werden in Code, Asset-Pfaden, Manifests, Workflows und Dokumentation verwendet. Die IDs sind unveränderliche technische Schlüssel; Namen und Funktionen sind die sichtbaren Bezeichnungen.

| Szenen-ID | Szene | Funktion im Spiel |
| --- | --- | --- |
| `S01_growshop` | Growshop (Innenraum) | Einkauf, Beratung & Equipment-Hub |
| `S02_seedshop` | Seedshop / Mutterpflanzen-Growraum | Saatgut, Stecklinge & Verkaufstresen |
| `S03_wohnzimmer` | Wohnzimmer | Haupt-Wohnraum, Lernen (Tablet/E-Book), Freizeit & Easter Eggs |
| `S04_schlafzimmer` | Schlafzimmer | Privater Indoor-Anbauraum (Standort des Growzelts) |
| `S05_schlafzimmer_growzelt` | Growzelt-Innenansicht | Pflegeansicht für bis zu 3 Töpfe |
| `S06_stadtstrasse_01` | Wohnstraße (Heimat-Kiez) | Übergang Wohnung und Stadt |
| `S07_stadtstrasse_02` | Einkaufsstraße (Growshop-Meile) | Übergang zum Growshop |
| `S08_balkon` | Balkon (2. OG) | Outdoor-Anbau direkt am Wohnzimmer |
| `S09_stadtpark` | Stadtpark | Öffentliche Erholungs- & Lauf-Szene |
| `S10_job_lager` | Nebenjob – Warenlager / Logistik | Geld verdienen |
| `S11_entsorgung` | Entsorgungs-Station (Innenhof) | KCanG-konforme Überschuss-Vernichtung (> 50 g) |

**Regeln**
- Nur diese elf IDs sind gültige Szenen-IDs. Alte Slugs und freie Varianten werden abgewiesen.
- Asset-Verzeichnisse liegen unter `game_assets/scenes/<Szenen-ID>/`.
- Szenen-Dokumentpaare heißen `<Szenen-ID>_manifest.json` und `<Szenen-ID>_summary.md`.
- Gemeinsame, keiner Szene zugeordnete Ressourcen liegen unter `game_assets/scenes/_shared/`.
- `gemeinschaftsgarten` ist keine eigenständige kanonische Szene. Bereits vorhandene historische Konzeptdateien werden nicht als neue Szene registriert.
- Die Growzelt-Innenansicht (`S05_schlafzimmer_growzelt`) ist eine eigenständige Pflegeansicht innerhalb des Schlafzimmers (`S04_schlafzimmer`), kein Ersatz für die Schlafzimmer-Szene.
