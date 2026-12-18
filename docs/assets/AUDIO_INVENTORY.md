# Audio-Inventur – GrowCrafter Academy

**Stand:** 18.12.2026  
**Quelle:** GitHub main, Audio-Spezifikation, Audio-Metadaten, Runtime-Manifest, pubspec.yaml, Audio-Service und Asset-Tools.

## 1. Abgrenzung

Diese Inventur umfasst ausschließlich **Game-Audio**: UI-Sounds, Gameplay-SFX, Geräteklänge, Szenen-Ambience und Hintergrundmusik.

**Podcasts, Weedify, Lern-Audios, TTS-Lerninhalte und gesprochene Kursinhalte sind ausdrücklich ausgeschlossen.** Sie bleiben ein eigenständiger Medien-/Lerncontent-Bereich und werden nicht in game_assets/audio/ verwaltet. Sprach-Samples, NPC-Voice-Packs und Stimmengewirr werden für das Game-Audio nicht eingeplant.

## 2. Tatsächlicher Bestand

| Bereich | Bestand | Status | Einordnung |
|---|---:|---|---|
| UI-/Gameplay-SFX | 40 OGG | 40 × QA | Vorhanden, noch nicht hör-/mixfreigegeben; QA-Ausgaben zusammen 0,40 MiB |
| Davon Basis-SFX | 10 OGG | QA | 6 UI, Level-up, Hebel, 2 Wasser |
| Zusätzliche SFX (ältere Zuordnung: Kenney, unbelegt) | 30 OGG | QA / Lizenz ungeklärt | 15 Schritte, 8 Glas-Impacts, 4 Türschließer, 3 Soft-Fall; kein passender Import-/Downloadbeleg im aktuellen Quellenmanifest |
| Original-Musik | 5 OGG | 5 × QA | Eigene prozedurale Tracks; zusammen 34,59 MiB QA / 43,02 MiB NEW; 2.496 s (41:36 min) Gesamtspielzeit; Hör-/Loop-Abnahme offen |
| Geräteklänge | 0 nachweisbare Quell-Metadatensätze | fehlt | Kein Gerätepaket in game_assets/audio/equipment/ nachgewiesen |
| Szenen-Ambience | 0 freigegebene Beds | fehlt | Roomtone und Growroom-/Geräte-Loops offen |
| Vergleichs-Samples | 16 laut archiviertem Struktur-Audit | Archiv/Kandidaten | Nicht als Runtime-Audio behandeln |
| Incompetech-Musik | 2 MP3 | Archiv/Kandidaten | CC BY 4.0, Attribution nötig; nicht für Runtime freigegeben |

**Wichtig zum Status:** Die 40 SFX und 5 Musikdateien stehen in ihren assets_meta.json-Dateien auf QA; sie sind keine _OK-Freigaben. Der Runtime-Manifestbestand enthält derzeit keine Audioeinträge; in `game_assets/runtime/audio/{sfx,music,equipment}` liegen nur `.gitkeep`-Dateien, keine Audio-Binaries. Die im Lizenzregister erwähnten `game_assets/runtime/audio/music/variants/*.ogg` sind im aktuell geprüften Runtime-Verzeichnis nicht als Dateien nachgewiesen und werden deshalb nicht in die 5 QA-Quelltracks eingerechnet. `pubspec.yaml` deklariert die Runtime-Ordner, aber die Audio-Unterordner enthalten derzeit keine nachgewiesenen freigegebenen Tracks.

**Metadaten-/Lizenzlücke (Audit 18.12.2026):** Die aktuellen `assets_meta.json`-Einträge enthalten technische Felder (Datei, Dauer, Sample-Rate, Kanäle, Codec, Lautheit/Peak, SHA-256, Status), aber keine individuellen Felder für `source`, `creator`, `license` und `attribution`. Die Lizenzgrundlagen stehen teils zentral in `docs/legal/licenses.md` und Lizenztexten im Archiv bzw. Audioordner. Vor einer `_OK`-Promotion muss jede Datei eindeutig auf ihren Herkunftsnachweis abgebildet werden; ein bloßer CC0-Lizenztext im Ordner belegt nicht automatisch die Lizenz jeder einzelnen Audiodatei. Alle 45 vorhandenen QA-Dateien bleiben bis dahin gesperrt. Zusätzlich ist die ältere Kenney-Zuordnung für 30 SFX nicht durch den aktuellen Downloadnachweis belegt; diese 30 sind lizenzseitig ausdrücklich ungeklärt.

## 3. Bereits vorhandene Dateien – gruppiert

### SFX (40 × QA)

- **UI (6):** ui_click, ui_confirm, ui_cancel, ui_error, ui_popup, ui_menu_open.
- **Progress/Interaktion (2):** level_up, lever_pull.
- **Wasser (2):** water_pour (verarbeitet ca. 12,49 s; für kurze Gießaktionen zu lang), water_splash (verarbeitet ca. 1,88 s).
- **Schritte (15):** je 5 Takes für Beton, Holz und Gras.
- **Tür (4):** Türschließer.
- **Glas (8):** 5 leichte und 3 schwere Glas-Impacts.
- **Soft-Fall (3):** kurze Fall-/Rutsch-Akzente.

Die 30 zusätzlichen SFX haben derzeit keine belastbare Datei-zu-Quelle-Zuordnung: `audio-downloads.json` dokumentiert Kenney Interface Sounds nur als nicht importierte Kandidaten und führt kein passendes Footstep-/Glass-/Door-/Fall-Paket. Die Lizenzzuordnung ist daher ungeklärt; vor einer `_OK`-Promotion muss der tatsächliche Ursprung belegt werden. Alle 40 SFX benötigen zusätzlich Hör-/Mixprüfung; die 10 Basis-SFX ggf. Zuschnitt.

### Musik (5 × QA)

- growcrafter_blue_hour_loop
- growcrafter_deep_dub_loop
- growcrafter_glass_garden_loop
- growcrafter_night_shift_loop
- growcrafter_soft_circuit_loop

Alle fünf Tracks sind als eigene Musik-Kandidaten vorhanden. Vor Freigabe: auf Smartphone-Lautsprechern und Kopfhörern abhören, Lautheit/Mix prüfen und Loop-Naht kontrollieren.

## 4. Radio-Musik – Erweiterung des Bestands

Die fünf vorhandenen Musikdateien sind QA-Kandidaten und werden nicht als freigegebene Radio-Rotation gezählt. Der implementierte Katalog definiert fünf Profile: Deep House, Dub Techno, Electronic/Melodic/Leftfield, Late Night Jazz/Nu Jazz sowie Downtempo/Trip-Hop/Ambient Electronica. Pro Profil zunächst vier vollständige Tracks à 3:30–4:30 Minuten generieren und anhören; anschließend auf 5–8 freigegebene Titel pro Sender ausbauen. Radio-Tracks sind vollständige Songs und werden als `__track_NEW` / `_track_QA` verwaltet, nicht als nahtlos loopbare `loop`-Assets. Der erste ACE-Step-Workflow-Batch nutzt 240 Sekunden pro Titel und konvertiert nach OGG-Vorbis-QA.

## 5. Fehlende Game-Audio-Assets – Produktionsliste

### P0 – Kern-Gameplay

| ID | Benötigte Assets | Hinweise |
|---|---|---|
| AUD-P0-01 | Zelt-Reißverschluss öffnen/schließen: kurz und lang, je 2–3 Takes | Noch nicht vorhanden; AudioCue.tentZip erwartet bereits einen Runtime-Cue |
| AUD-P0-02 | Zeltstoff rascheln, Klett lösen/befestigen | Ergänzt die Zelt-Interaktion |
| AUD-P0-03 | Clip-Umluftventilator: Start, Low, Mid, High, Stop und Übergänge | Eigene Klangfarbe; Loop passend zur Rotorstufe |
| AUD-P0-04 | Rohr-Abluftventilator: Start, Low, Mid, High, Stop | Muss klar anders klingen als Clip-Ventilator |
| AUD-P0-05 | Gießen: kurzer Start, kurze Gießsegmente, Stopp, Wasser auf Erde, einzelne Tropfen | Vorhandenes langes water_pour in kurze, gut triggerbare Segmente aufteilen |
| AUD-P0-06 | Grow-Controller: Taster, Drehregler-Rasten, Bestätigungs-/Warn-Piep, Relais | Für Controller-Feature; nur bei tatsächlicher UI-/Geräteinteraktion abspielen |
| AUD-P0-07 | Schritt-Surface-Check | Vorhandene 15 Takes anhören; nur fehlende im Spiel genutzte Untergründe (z. B. Fliese/Kies) ergänzen |

### P1 – Pflege, Ernte und Szenen

| ID | Benötigte Assets | Szenen/Trigger |
|---|---|---|
| AUD-P1-01 | Sprühflasche, Erde schütten, Topf abstellen | Pflanzenpflege |
| AUD-P1-02 | Flaschen-/Düngerdeckel öffnen/schließen, Flüssigkeit dosieren | Düngen |
| AUD-P1-03 | Mehrere Scheren-Schnitte, Glasdeckel öffnen/schließen | Ernte, Curing und Lagerung |
| AUD-P1-04 | Growshop-/Seedshop-Türglocke, Kassenklingel/-schublade, Flaschen-/Tütenrascheln, leises Shop-Roomtone | S01_growshop, S02_seedshop |
| AUD-P1-05 | Leises Roomtone Tag/Nacht, Möbelknarren, Lichtschalter/Zeitschaltuhr | S03_wohnzimmer, S04_schlafzimmer_growzelt |
| AUD-P1-06 | Leises Growroom-/Zelt-Roomtone, Lüfterbett, optional einzelne Tropfen | S04_schlafzimmer_growzelt |
| AUD-P1-07 | Leise Luft-/Blätter-Beds | S05_stadtstrasse_01, S06_stadtstrasse_02, S07_balkon, S08_stadtpark, S09_job_lager |
| AUD-P1-08 | Einzelne Autos, Vogelruf/Flügelschlag, Fahrradklingel, einzelnes Bellen | S05_stadtstrasse_01, S06_stadtstrasse_02, S08_stadtpark; Ambient-One-Shots mit großzügigen Pausen, Cooldown und No-Repeat |
| AUD-P1-09 | Fehlende Comedy-Akzente: Ball-Abprall, Metallton Mülltonne, Schaukelquietschen, Skateboard-Rollen, Hund/Klebe-SFX | Nur bei tatsächlich implementierten Easter Eggs; vorhandene Glas-/Soft-Fall-Takes wiederverwenden |

### P2 – Optional / nur bei Feature-Bedarf

- Zusätzliche Türvarianten und weitere Schrittoberflächen, falls neue Szenen dies benötigen.
- Wetter-One-Shots (einzelne Regentropfen, Windstoß), keine dauerhaften lauten Stadt-/Park-Lärmteppiche.
- Weitere Musikstücke erst nach Abnahme der vorhandenen fünf Tracks und wenn Gameplay-Szenen musikalisch tatsächlich unterschiedliche Stimmungen benötigen.

## 6. Empfohlene Zielstruktur in game_assets/

Alle Audioquellen und QA-Ausgaben liegen zentral unter game_assets/audio/. Szenen erhalten keine eigenen Audio-Unterordner mehr. Das vermeidet verteilte Quellen, doppelte Metadaten und komplizierte Runtime-Pfade.

    game_assets/
    ├── audio/                         # einzige Game-Audio-Quelle / QA-Zone
    │   ├── sfx/                       # alle One-Shots: UI, Gameplay, Schritte, Comedy
    │   │   ├── *_NEW.wav              # Rohquellen
    │   │   ├── *_QA.ogg               # technische QA, wartet auf Hörfreigabe
    │   │   ├── *_FAIL.ogg             # beanstandete Ausgabe
    │   │   ├── *_OK.ogg               # manuell freigegeben
    │   │   ├── assets_meta.json
    │   │   └── QA_REPORT.md
    │   ├── equipment/                 # Geräte-Loops und Geräte-One-Shots
    │   │   ├── assets_meta.json
    │   │   └── QA_REPORT.md
    │   ├── scene-audio/               # leise, szenenspezifische Ambience-Loops
    │   │   ├── assets_meta.json
    │   │   └── QA_REPORT.md
    │   └── music/                     # Musik-Loops, strikt getrennt von SFX
    │       ├── assets_meta.json
    │       └── QA_REPORT.md
    ├── runtime/
    │   └── audio/                     # ausschließlich freigegebene Runtime-Dateien
    │       ├── sfx/
    │       ├── equipment/
    │       ├── scene-audio/
    │       └── music/
    └── archive/
        └── old_assets/audio/          # historische Samples und nicht ausgewählte Kandidaten

**Szenen-Zuordnung ohne Unterordner:** Szene im Dateinamen und in Metadaten führen, z. B. s03_wohnzimmer_roomtone_day_loop_NEW.wav, s05_growzelt_fan_low_loop_NEW.wav, s01_growshop_door_bell_oneshot_NEW.wav. So bleiben die Quellordner flach und der Flutter-Asset-Bundle-Pfad stabil.

### Verbindliche Ablageregeln

1. game_assets/audio/ ist die einzige bearbeitbare Audio-Quelle. Keine zusätzlichen Audio-Wurzeln in game_assets/scenes/<id>/audio/.
2. game_assets/runtime/audio/ enthält nur aus _OK synchronisierte OGG-Dateien ohne Statussuffix. Keine Kandidaten, Samples oder _QA-Dateien bundeln.
3. assets_meta.json pro Audio-Kategorie hält mindestens id, file, kind, sceneId (falls szenengebunden), duration, sample_rate, channels, codec, sha256, status, source, creator, license und attribution.
4. Rohdatei und Ausgabe liegen im selben Ordner; _NEW bleibt bis zur erfolgreichen Freigabe erhalten.
5. Ambient-Loops und Geräte-Loops werden nicht als SFX-One-Shots einsortiert. Musik bleibt separat.
6. Podcasts und Lern-Audios bleiben außerhalb dieser Struktur in der separaten Lerncontent-/Medienpipeline.

## 7. Pipeline- und Integrationslücken

- tool/assets/process_audio.py verarbeitet Audioquellen nach dem Suffixschema und erzeugt OGG-Vorbis-QA-Ausgaben.
- tool/assets/sync_ok_to_runtime.py kann freigegebene OGG-Dateien aus game_assets/audio/ nach game_assets/runtime/audio/ synchronisieren.
- tool/assets/verify_audio_checksums.py prüft derzeit nur sfx, music und equipment. Vor dem ersten Asset in scene-audio/ muss diese Kategorie in Prüfer und Tests ergänzt werden.
- pubspec.yaml deklariert derzeit runtime/audio/sfx/, equipment/ und music/. runtime/audio/scene-audio/ muss vor der ersten Runtime-Promotion ergänzt werden.
- Die AudioService-Fassade nutzt `audioplayers` mit vier unabhängigen SFX-Playern (Round-Robin), separater SFX-/Musiklautstärke und Lifecycle-Steuerung. Die Cue-Abdeckung umfasst UI-Klick/Bestätigung/Abbruch/Fehler, Level-up, Wasser-Splash, Einpflanzen, Ernteschnitt, Düngen, Zelt-Zipper und Fan-Switch sowie Schritte auf Holz/Beton/Gras mit rotierenden Takes.
- `WalkerCharacter` löst diskrete Schritt-Events während tatsächlicher Bewegung aus. `WorldStageScreen` ordnet die aktuell sechs aktiven MVP-Szenen zu: S03/S04 → Holz, übrige aktive Szenen → Beton. Der Gras-Cue bleibt für eine spätere Park-Szene reserviert, da S08 derzeit keine aktive `SceneId` ist. `GrowRoomScreen` koppelt Pflanz-, Gieß-, Dünge- und Ernteaktionen sowie Zelt-Öffnen/Schließen an spezifische Cues.
- Das sind zunächst Runtime-Cue-Hooks: Da weiterhin keine `_OK`-Audio-Binaries im Runtime-Ordner liegen, bleibt die Wiedergabe bis zur Lizenz- und Hörfreigabe stumm. Die vorhandenen 40 QA-SFX werden dadurch nicht automatisch freigegeben.
- Der Runtime-Manifest-Sync sollte vor dem ersten Audio-_OK-Import mit --strict laufen; fehlende oder veraltete Metadatensätze dürfen nicht stillschweigend in den Build gelangen.

## 7a. GitHub-Actions-Inventur

Die GitHub Actions sind in der Oberfläche einheitlich mit dem Präfix `AUDIO ·` benannt. Die drei zuvor abweichenden Anzeigenamen wurden angepasst: ACE-Step, Radio-Pack und Chatterbox-TTS. Die Workflow-Dateien behalten vorerst ihre bisherigen Pfade; es wurden keine Workflows dupliziert oder technisch umgebaut.

| Workflow-Datei | Anzeigename | Zweck / Output | Einordnung |
|---|---|---|---|
| `.github/workflows/audio-import-cc0-sfx.yml` | `AUDIO · Import CC0 SFX` | Importiert 8 PixelArtVFX-CC0-One-Shots (UI, Level-up, Hebel) samt Lizenztext/README nach `game_assets/audio/sfx/*__oneshot_NEW.ogg`. | MVP-SFX-Quelle; nach Metadaten-/Lizenzprüfung und Hör-QA weiterverarbeiten. |
| `.github/workflows/audio-import-water-sfx.yml` | `AUDIO · Import Water SFX` | Holt Wasser-Gießen und Splash, konvertiert nach OGG Vorbis 44,1 kHz mono, schreibt `__oneshot_NEW` und stellt Originale als Artifact bereit. | MVP-SFX-Quelle; langer Pour ist für den kurzen Gameplay-Trigger ungeeignet und muss geschnitten werden. |
| `.github/workflows/audio-download-cc0-sources.yml` | `AUDIO · Download CC0 Sources` | Lädt nur in `assets/audio-downloads.json` deklarierte PixelArtVFX-CC0-ZIP-Archive und veröffentlicht sie als Artifact. | Quellenprüfung/Archiv-Download, kein Runtime-Import. |
| `.github/workflows/audio-collect-review-candidates.yml` | `AUDIO · Collect Review Candidates` | Sammelt Kenney-Interface-/Jingle-Packs, OpenGameArt-Wasser-/Level-up-Packs sowie optionale Incompetech-Tracks; schreibt Kandidaten nach `game_assets/audio/candidates/`. | Review-/Vergleichsbestand; CC-BY-Tracks benötigen Attribution. Kandidaten werden nicht automatisch Runtime. |
| `.github/workflows/audio-build-original-music.yml` | `AUDIO · Build Original Music` | Erzeugt deterministische prozedurale Instrumentaltracks aus repo-eigenem Synthesizer und validiert Musik-OGGs. | Musik Post-MVP; Workflow nicht für MVP-SFX verwenden. |
| `.github/workflows/generate-music.yml` | `AUDIO · Generate Music (ACE-Step, QA only / Post-MVP)` | ACE-Step-Generierung, verarbeitet über `tool/assets/process_audio.py`, liefert NEW-Quelle plus QA-OGG als Artifact. | Post-MVP und nicht für kommerzielle Freigabe geeignet, solange die Modellgewichts-Lizenz ungeklärt ist. |
| `.github/workflows/generate-radio-pack.yml` | `AUDIO · Generate Radio Pack (Post-MVP)` | Generiert vier Radio-Tracks mit ACE-Step und QA-OGG-Artefakten. | Post-MVP; gleiche offene Modelllizenz wie ACE-Step. |
| `.github/workflows/chatterbox-tts.yml` | `AUDIO · Voice Generation (Chatterbox / Kartoffelbox, Post-MVP)` | Generiert deutsche Sprachclips aus Eingabetext, liefert MP3-Artefakte. | Voice-Phase nach SFX-MVP; Modell-/Checkpoint-Lizenz vor kommerzieller Verwendung separat verifizieren. |

**Ergebnis der Inventur:** Es gibt zwei konkrete SFX-Import-Workflows, einen CC0-Quell-Download und einen Kandidaten-Sammler. Es gibt aktuell keinen dedizierten, repo-eigenen SFX-Synthese-Workflow für fehlende Schritte, Zipper, Schere, Stoff/Klett oder Geräteklänge. Die Musikgeneratoren sind keine SFX-Generatoren. TTS ist ebenfalls keine Game-SFX-Pipeline.

**Benennungsregel:** Workflow-Dateien für Game-Audio beginnen mit `audio-`; GitHub-Anzeigenamen beginnen mit `AUDIO ·`. Bereits passende Dateinamen bleiben unverändert. Anzeigenamen ohne Präfix wurden vereinheitlicht. Ein späteres Umbenennen der Workflow-Dateipfade ist nur sinnvoll, wenn alle Verweise/Badges/Dokumentationen geprüft und angepasst werden.

**Lizenz-Gate:** Der Workflow-Name oder ein JSON-Feld `license: CC0-1.0` ist kein eigenständiger Lizenzbeleg. Vor einer kommerziellen Nutzung muss pro Quelldatei die tatsächliche Quelle, Urheber-/Creator-Angabe, Lizenz-URL bzw. mitgelieferte Lizenzdatei und SHA-256 nachvollziehbar sein. Chatterbox/ACE-Step werden bis zur Prüfung ihrer konkreten Modell-/Checkpoint-Lizenzen nicht als kommerziell freigegebene Quellen behandelt.

## 7b. Empfohlener nächster Ablauf

1. **SFX-Bestand inventarisieren und Herkunft auflösen:** Die 10 Basis-SFX und die 30 Alt-SFX getrennt prüfen. Für jeden Take Quelle und Lizenz belegen; die 30 Schritte/Glas/Tür/Soft-Fall-Sounds ohne Herkunftsnachweis bleiben gesperrt.
2. **CC0-Importe reproduzierbar ausführen:** Zuerst PixelArtVFX-CC0 und Wasser-Workflow nutzen, danach Kandidaten aus Kenney/OpenGameArt gezielt sichten. Kandidaten-Sammler nicht als Freigabe-Automation behandeln.
3. **Zentrale Audio-QA vereinheitlichen:** Alle NEW-Dateien über `tool/assets/process_audio.py` verarbeiten; technische Reports, Metadaten und SHA-256 erstellen. `assets_meta.json` muss pro Datei `source`, `creator`, `license`, `licenseUrl`/Attribution und Status führen.
4. **Fehlende P0-SFX gezielt schließen:** Schritte auf den tatsächlich genutzten Oberflächen, Zelt-Zipper, kurzer Wasserfluss/Splash, Ernteschere, Pflanzenpflege. Nur wenn CC0-Bibliotheken keine geeigneten Sounds liefern, einen repo-eigenen synthetischen SFX-Generator als GitHub Action ergänzen (keine externen Modelle oder kostenpflichtigen Dienste).
5. **Hörfreigabe und Runtime-Sync:** Erst nach Nutzer-Hörprüfung und bestätigter Lizenz auf `_OK` setzen; nur `_OK` nach `game_assets/runtime/audio/` synchronisieren.
6. **MVP-Audio testen:** Danach In-Game-Test der Szenen-/Interaktions-Cues und Mix-Lautstärke. Erst nach abgeschlossenem SFX-Paket Voice Generation prüfen; Musik/Radio bleiben Post-MVP.

**Priorität:** Schritt 1–3 zuerst; keine Musik-, Radio- oder TTS-Generierung im aktuellen SFX-MVP starten.

## 8. Qualitäts- und Freigabekriterien

- Laufzeitformat: OGG Vorbis, 44,1 kHz; Mono für SFX/Geräte, Stereo für Musik.
- One-Shots: kurz, sauber getrimmt, keine Stille am Anfang/Ende, Peak unter -1 dBFS.
- Loops: hörbar nahtlos; Zielpegel für Musik und Ambience gemäß Audio-Spezifikation, keine hörbaren Klicks an der Loop-Naht.
- Mix: Musik und SFX separat regelbar/abschaltbar; Ambience leise; kontextuelle SFX erhalten Ducking-Priorität.
- Variationen: mehrere Takes nur dort, wo Wiederholung auffällt; zufällige Sounds mit Cooldown und No-Repeat.
- Lizenz: kommerzielle Nutzung schriftlich nachvollziehbar; CC0 bevorzugt. CC-BY nur mit vollständiger Attribution im Lizenzregister.
- Hörfreigabe auf Smartphone-Lautsprecher und Kopfhörern vor _OK.
- Nur _OK wird in den Runtime-Ordner synchronisiert.
