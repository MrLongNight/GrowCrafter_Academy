> ARCHIVIERT – abgelöst durch docs/assets/ASSET_SPEC.md und game_assets/README.md

# Asset-Struktur-Audit

Stand: 10.12.2026  
Geprüft: vollständiger Git-Tree von `main` (rekursiv), Audio-Inventar, Lizenzpfade, Asset-Dokumentation und Flutter-`pubspec.yaml`.

## Ergebnis in Zahlen

| Bereich | Bestand | Einordnung |
|---|---:|---|
| Getrackte Dateien unter `game_assets/runtime/` | 464 | einschließlich 38 Scene-Quellen, 38 Scene-Ausgaben und Importbericht |
| Laufzeit-Sprites | 122 PNG | `game_assets/runtime/sprites/`; finale Einzelgrafiken |
| Quell-/Mastergrafiken | 47 PNG + 5 JPG | `game_assets/runtime/source/`; nicht in den App-Build |
| Draft-Grafiken | 77 PNG | `game_assets/runtime/draft/`; nicht in den App-Build |
| UI-Grafiken | 12 PNG | `game_assets/runtime/ui/` |
| Audio | 61 OGG + 2 MP3 | 40 SFX, 16 Samples, 5 Musiktracks, 2 Musik-Kandidaten |
| Hintergrundbilder | 23 | `game_assets/runtime/backgrounds/scenes/`; importiert, Status draft / visuelle Prüfung offen |
| Szenen-Overlays/Animationsframes | 15 | `game_assets/runtime/animations/scenes/`; importiert, Status draft / visuelle Prüfung offen |
| Atlas-Dateien | 0 | `game_assets/runtime/atlases/` enthält derzeit nur eine README |

## Verbindliche Ordnerrollen

| Pfad | Zweck | Build-Regel |
|---|---|---|
| `game_assets/runtime/sprites/` | verarbeitete Sprite-Ausgaben; Manifeststatus derzeit draft | erst nach Freigabe einbinden |
| `game_assets/runtime/ui/` | UI-Icons und UI-Grafiken; Manifeststatus derzeit draft | erst nach Freigabe einbinden |
| `game_assets/runtime/source/` | generierte Master-Sheets, unbearbeitete Quellen und Referenzen | nicht einbinden |
| `game_assets/runtime/draft/` | verworfene, alte oder nicht freigegebene Entwürfe | nicht einbinden |
| `game_assets/runtime/backgrounds/` | Szenenhintergründe | 23 importierte Dateien unter `scenes/`; erst nach Freigabe einbinden |
| `game_assets/runtime/animations/` | Szenen-Overlays und Animationsframes | 15 importierte Dateien unter `scenes/`; erst nach Freigabe einbinden |
| `game_assets/runtime/atlases/` | erzeugte Texture Atlases | derzeit leer; erst nach Generierung einbinden |
| `game_assets/runtime/audio/sfx/` | einzelne Interaktions- und Gameplay-SFX | erst nach Hör-/Mixfreigabe einbinden |
| `game_assets/runtime/audio/scene-audio/` | leise Ambience-Beds und Geräte-State-Loops | derzeit absichtlich leer |
| `game_assets/runtime/audio/music/` | Musiktracks und separat abgelegte Musikkandidaten | nur freigegebene Runtime-Dateien einbinden; aktuell keine Audiofreigabe dokumentiert |
| `game_assets/runtime/audio/samples/` | Alternativen und Vergleichs-Samples | nicht einbinden |
| `game_assets/runtime/audio/SOURCE-RESEARCH.md` | Quellenrecherche und Beschaffungsnotizen, keine Audiodateien | Dokumentation |
| `game_assets/runtime/content/de/`, `game_assets/runtime/content/en/` | späteres lokales Spiel-/Kurscontent-JSON | derzeit Platzhalter; bestehende UI-Lokalisierung liegt in `lib/l10n/` |
| `game_assets/runtime/data/` | strukturierte Laufzeitdaten, aktuell `strains.json` | `strains.json` ist eingebunden |

## Audio: konkrete Klärung und Bereinigung

### `scene-audio/` ist leer — absichtlich, aber noch nicht fertig

Der Ordner enthält nur `README.md`, keine OGG/WAV-Dateien. Er ist ein reservierter Zielordner für sehr leise Szenen-Ambience und zustandsabhängige Geräte-Loops. Die drei bisher geplanten Beds (Growroom-Fan, Roomtone, optionale Wasser-Tropfen) sind **offene Assets**, nicht vorhanden und nicht freigegeben. Die README nennt nun ausdrücklich den Nullbestand, die geplanten Dateinamen und das Freigabetor.

Einzelereignisse wie Schritte, Vögel, Verkehr, Hund, Türklingel oder Comedy-Easter-Eggs sind keine Ambience-Loops. Sie bleiben separate One-Shots mit Triggern/Cooldowns. Sprache bleibt TTS-only.

### Was war `game_assets/runtime/audio/candidates/incompetech/`?

Dort lagen zwei MP3-Musiktitel von Kevin MacLeod / Incompetech:
- `Limit-70.mp3` — CC BY 4.0, Attribution erforderlich.
- `Secrets-of-the-Schoolyard.mp3` — CC BY 4.0, Attribution erforderlich.

Das waren **Musik-Vergleichskandidaten**, keine SFX. Beide Dateien und die originale `ATTRIBUTION.txt` wurden unverändert nach `game_assets/runtime/audio/music/candidates/incompetech/` verschoben. Die Lizenz- und Downloadregister wurden auf den neuen Pfad aktualisiert. Die Kandidaten sind nicht runtime-freigegeben und werden nicht in den Flutter-Asset-Build aufgenommen. Die fünf originalen prozeduralen OGG-Tracks bleiben separat.

### Audio-Bestand

- 40 SFX: 10 ältere UI/Progression/Gameplay/Wasser-SFX plus 30 neu importierte CC0-Kandidaten (15 Schritte, 8 Glas-Impacts, 4 Türschließer, 3 Soft-Fall-Akzente).
- 16 Samples in `samples/`: reine Vergleichsdateien, nicht automatisch Runtime.
- 5 prozedural erzeugte Musik-OGGs.
- 2 Incompetech-MP3s unter `music/candidates/`, CC BY 4.0.
- 0 echte Scene-Audio-Beds.

Die 30 importierten SFX sind vorhanden, aber nicht automatisch hör- oder mixfreigegeben. Lokale Hash-Neuberechnung, vollständige Hörprüfung und Mix-QA bleiben offen. HookSounds-Katalogeinträge bleiben Preview-Recherche; keine Datei wurde daraus heruntergeladen.

## Manifest-, Dateipfad- und Freigabeprüfung

- `game_assets/runtime/manifest.json`: 256 aktive Einträge, davon **256 draft, 0 approved**. Bei allen 256 Einträgen steht `licenseVerified: false`. Die 38 neu importierten Szenen-Assets sind mit Pfad, Quelle, Verarbeitung und QA-Status registriert; keine Bilddatei ist formal freigegeben.
- 134 PNG-Dateien unter `game_assets/runtime/sprites/` und `game_assets/runtime/ui/` sind vollständig im Manifest aufgeführt; keine doppelte Dateizuordnung und keine nicht registrierte Laufzeit-PNG gefunden.
- Alle 134 Dateien tragen derzeit den historischen Suffix `_final.png`. Das ist irreführend: Der Suffix bedeutet im aktuellen Bestand nur „verarbeitete Ausgabedatei“, nicht QA-/Lizenzfreigabe. Die Dokumentation stellt das jetzt ausdrücklich klar; neue Assets dürfen `_final` erst nach Freigabe erhalten.
- Zwei verwaiste Manifest-Dateieinträge für verworfene Ventilator-Frames 7 und 8 wurden aus `assets` entfernt. Die Ablehnungsgründe bleiben im `rejected`-Register erhalten.
- `game_assets/runtime/processing.json`: 63 Verarbeitungseinträge; alle referenzierten Quelldateien und Ausgabeziele sind im Repository vorhanden.

## Leere bzw. nur dokumentierte Unterordner

Diese 25 Verzeichnisse enthalten aktuell ausschließlich eine README oder einen `.gitkeep`-Platzhalter. Sie sind nach Sichtung der Projektstruktur als geplante Slots belassen; sie enthalten **keine** finalen Assets:

- `game_assets/runtime/animations/charakter/`
- `game_assets/runtime/animations/pflanzen/`
- `game_assets/runtime/animations/szenen/`
- `game_assets/runtime/atlases/`
- `game_assets/runtime/audio/scene-audio/`
- `game_assets/runtime/backgrounds/S11_entsorgung/`
- `game_assets/runtime/backgrounds/S01_growshop/`
- `game_assets/runtime/backgrounds/S10_job_lager/`
- `game_assets/runtime/backgrounds/wohnung/`
- `game_assets/runtime/content/de/`
- `game_assets/runtime/content/en/`
- `game_assets/runtime/source/generated/pflanzen/stecklinge/`
- `game_assets/runtime/source/generated/pflanzen/wachstum/`
- `game_assets/runtime/source/generated/pflanzen/zustaende/bluete/`
- `game_assets/runtime/source/generated/pflanzen/zustaende/vegetativ/`
- `game_assets/runtime/source/references/S01_growshop/`
- `game_assets/runtime/source/references/S02_seedshop/`
- `game_assets/runtime/source/references/wohnung/`
- `game_assets/runtime/sprites/charakter/`
- `game_assets/runtime/sprites/pflanzen/stecklinge/`
- `game_assets/runtime/sprites/pflanzen/wachstum/`
- `game_assets/runtime/sprites/pflanzen/zustaende/bluete/`
- `game_assets/runtime/sprites/pflanzen/zustaende/vegetativ/`
- `game_assets/runtime/ui/buttons/`
- `game_assets/runtime/ui/panels/`

Diese Ordner bleiben nur bestehen, solange sie einen konkreten geplanten Asset-Slot abbilden. Vor einer tatsächlichen Asset-Erstellung muss der jeweilige Eintrag in der Asset-Roadmap konkretisiert werden. Keine leeren Ordner als „vorhandene Assets“ zählen.

## Entfernte Redundanz und Build-Abgrenzung

- `game_assets/runtime/audio/.gitkeep` entfernt: Audio-Unterordner und Dokumentation sind bereits vorhanden.
- `game_assets/runtime/data/.gitkeep` entfernt: `strains.json` ist vorhanden.
- `game_assets/runtime/images/.gitkeep` entfernt: `game_assets/runtime/images/` war ein veralteter Pfad aus einer früheren Dokumentationsfassung; aktive Grafiken liegen in `sprites/`, Quellen in `source/`, Entwürfe in `draft/`.
- Die aktuelle `pubspec.yaml` deklariert `game_assets/runtime/sprites/`, `game_assets/runtime/audio/sfx/`, den Haupt-Musiktrack und `game_assets/runtime/audio/music/variants/` zusätzlich zu `game_assets/runtime/ui/` und `game_assets/runtime/data/strains.json`. Samples, Drafts, Source-Dateien und Incompetech-Kandidaten werden nicht als Runtime-Assets deklariert.

## Noch erforderliche QA

1. Flutter-Asset-Bundle/Build in CI ausführen und verifizieren, dass die deklarierten Verzeichnisse vollständig aufgelöst werden.
2. Alle 40 SFX einzeln anhören, Lautheit/Peaks prüfen und lange Wasseraufnahmen passend schneiden.
3. Die 30 neuen CC0-Dateien lokal per SHA-256 gegen die Upstream-Werte prüfen.
4. Alle 5 Musiktracks auf Telefonlautsprechern/Kopfhörern und Crossfade-Enden abhören.
5. Die 23 importierten Szenenhintergründe und 15 Overlays/Animationsframes visuell prüfen; erst danach als approved markieren und in `pubspec.yaml` für den Runtime-Build einbinden.


## Kanonische Szenen-IDs (gültig)

Seit der Szenen-Neuordnung gilt ausschließlich das verbindliche Register in `docs/assets/SCENE_REGISTRY.md`. Frühere Verzeichnisnamen aus diesem historischen Struktur-Audit sind keine gültigen Szenen-IDs mehr. Laufzeit- und Pipeline-Pfade verwenden `game_assets/scenes/<Szenen-ID>/`.
