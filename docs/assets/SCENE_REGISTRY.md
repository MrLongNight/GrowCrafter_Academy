# Kanonisches Szenenregister

Die folgenden zehn IDs sind die verbindliche Szenen-API des Projekts. Dieselben IDs werden in Code, Asset-Pfaden, Manifests, Workflows und Dokumentation verwendet. Die IDs sind unveränderliche technische Schlüssel; Namen und Funktionen sind die sichtbaren Bezeichnungen.

| Szenen-ID | Szene | Funktion im Spiel |
| --- | --- | --- |
| `S01_growshop` | Growshop (Innenraum) | Einkauf, Beratung & Equipment-Hub |
| `S02_seedshop` | Seedshop / Mutterpflanzen-Growraum | Saatgut, Stecklinge & Verkaufstresen |
| `S03_wohnzimmer` | Wohnzimmer | Haupt-Wohnraum, Lernen (Tablet/E-Book), Freizeit & Easter Eggs |
| `S04_schlafzimmer_growzelt` | Schlafzimmer & Growzelt | Privater Indoor-Anbauraum inkl. Growzelt-Innenansicht für bis zu 3 Töpfe |
| `S05_stadtstrasse_01` | Wohnstraße (Heimat-Kiez) | Übergang Wohnung und Stadt |
| `S06_stadtstrasse_02` | Einkaufsstraße (Growshop-Meile) | Übergang zum Growshop |
| `S07_balkon` | Balkon (2. OG) | Outdoor-Anbau direkt am Wohnzimmer |
| `S08_stadtpark` | Stadtpark | Öffentliche Erholungs- & Lauf-Szene |
| `S09_job_lager` | Nebenjob – Warenlager / Logistik | Geld verdienen |
| `S10_entsorgung` | Entsorgungs-Station (Innenhof) | KCanG-konforme Überschuss-Vernichtung (> 50 g) |

**Regeln**
- Nur diese zehn IDs sind gültige Szenen-IDs. Alte Slugs und freie Varianten werden abgewiesen.
- Asset-Verzeichnisse liegen unter `game_assets/scenes/<Szenen-ID>/`.
- Szenen-Dokumentpaare heißen `<Szenen-ID>_manifest.json` und `<Szenen-ID>_summary.md`.
- Gemeinsame, keiner Szene zugeordnete Ressourcen liegen unter `game_assets/scenes/_shared/`.
- `gemeinschaftsgarten` ist keine eigenständige kanonische Szene. Bereits vorhandene historische Konzeptdateien werden nicht als neue Szene registriert.
- Schlafzimmer und Growzelt-Innenansicht (für bis zu 3 Töpfe) sind gemeinsam unter `S04_schlafzimmer_growzelt` gebündelt.
