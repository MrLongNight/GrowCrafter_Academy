# Audio-Inventur – GrowCrafter Academy

**Stand:** 18.12.2026  
**Quelle:** GitHub main, Audio-Spezifikation, Audio-Metadaten, Runtime-Manifest, pubspec.yaml, Audio-Service und Asset-Tools.

## 1. Abgrenzung

Diese Inventur umfasst ausschließlich **Game-Audio**: UI-Sounds, Gameplay-SFX, Geräteklänge, Szenen-Ambience und Hintergrundmusik.

**Podcasts, Weedify, Lern-Audios, TTS-Lerninhalte und gesprochene Kursinhalte sind ausdrücklich ausgeschlossen.** Sie bleiben ein eigenständiger Medien-/Lerncontent-Bereich und werden nicht in game_assets/audio/ verwaltet. Sprach-Samples, NPC-Voice-Packs und Stimmengewirr werden für das Game-Audio nicht eingeplant.

## 2. Tatsächlicher Bestand

| Bereich | Bestand | Status | Einordnung |
|---|---:|---|---|
| UI-/Gameplay-SFX | 40 NEW + 40 QA OGG | 40 × QA | 40 Rohquellen plus 40 verarbeitete QA-Dateien vorhanden; noch nicht hör-/mixfreigegeben; QA-Ausgaben zusammen 0,40 MiB |
| Davon Basis-SFX | 10 OGG | QA | 6 UI, Level-up, Hebel, 2 Wasser; Herkunft für alle 10 einzeln in assets_meta.json dokumentiert (CC0) |
| Zusätzliche SFX (ältere Zuordnung: Kenney, unbelegt) | 30 OGG | QA / Lizenz ungeklärt | 15 Schritte, 8 Glas-Impacts, 4 Türschließer, 3 Soft-Fall; keine belastbare Datei-zu-Quelle-Zuordnung |
| Original-Musik | 5 OGG | 5 × QA | Eigene prozedurale Tracks; zusammen 34,59 MiB QA / 43,02 MiB NEW; 2.496 s (41:36 min) Gesamtspielzeit; Hör-/Loop-Abnahme offen |
| Geräteklänge | 0 nachweisbare Quell-Metadatensätze | fehlt | Kein Gerätepaket in game_assets/audio/equipment/ nachgewiesen |
| Szenen-Ambience | 0 freigegebene Beds | fehlt | Roomtone und Growroom-/Geräte-Loops offen |
| Vergleichs-Samples | 16 laut archiviertem Struktur-Audit | Archiv/Kandidaten | Nicht als Runtime-Audio behandeln |
| Incompetech-Musik | 2 MP3 | Archiv/Kandidaten | CC BY 4.0, Attribution nötig; nicht für Runtime freigegeben |

**Wichtig zum Status:** Die 40 SFX und 5 Musikdateien stehen in ihren assets_meta.json-Dateien auf QA; sie sind keine _OK-Freigaben. Der Runtime-Manifestbestand enthält derzeit keine Audioeinträge; in `game_assets/runtime/audio/{sfx,music,equipment}` liegen nur `.gitkeep`-Dateien, keine Audio-Binaries. Die im Lizenzregister erwähnten `game_assets/runtime/audio/music/variants/*.ogg` sind im aktuell geprüften Runtime-Verzeichnis nicht als Dateien nachgewiesen und werden deshalb nicht in die 5 QA-Quelltracks eingerechnet. `pubspec.yaml` deklariert die Runtime-Ordner, aber die Audio-Unterordner enthalten derzeit keine nachgewiesenen freigegebenen Tracks.

**Metadaten-/Lizenz-Audit (18.12.2026, aktualisiert):** game_assets/audio/sfx/assets_meta.json enthält jetzt für alle 40 SFX ein eigenes provenance-Objekt. 8 PixelArtVFX-Sounds und 2 Wasser-Sounds sind mit Quelle, Creator, CC0-1.0, Lizenz-URL und Evidenz zugeordnet. Die übrigen 30 Takes (15 Schritte, 8 Glas, 4 Tür, 3 Soft-Fall) sind ausdrücklich unresolved; sie bleiben QA-only. Die Prüfung bezieht sich auf die Quellenbelege im Repo/Lizenzregister und ersetzt keine rechtliche Einzelprüfung oder Hörfreigabe. Der Audio-Validator prüft nun, dass jede SFX-Metadatenzeile Provenienz enthält, verifizierte Einträge die Pflichtfelder besitzen und ungeklärte Dateien nicht _OK sein dürfen. Alle 40 Dateien bleiben _QA; SHA-256/Formatdaten sind technische Nachweise, keine Hörfreigabe.

### Ergänzender Bestandsabgleich (18.12.2026, GitHub main)

- Dateisystemprüfung von `game_assets/audio/sfx/`: 40 `__oneshot_NEW.ogg` und 40 passende `_oneshot_QA.ogg`; `assets_meta.json` enthält 40 QA-Datensätze. Es gibt keine `_OK`-Einträge.
- Provenienz in den 40 QA-Datensätzen: 10 `verified` (8 PixelArtVFX + 2 Uncommon Ear), 30 `unresolved` (15 Footsteps, 8 Glas-Impacts, 4 Türschließer, 3 Soft-Fall). Die 30 ungeklärten Dateien dürfen nicht in Runtime übernommen werden.
- Technische Auffälligkeit: mehrere Takes liegen bei ca. 0,05–0,12 s (u. a. Beton-/Holz-Footsteps, Tür- und Soft-Fall-Takes). Vor einer Auswahl sind Transienten und natürliche Ausklingzeit hörseitig zu prüfen; Dauer allein beweist keinen Fehler.
- `game_assets/audio/equipment/` enthält nur `.gitkeep`; es gibt noch keine Geräte-Quellassets. `game_assets/runtime/audio/sfx/` und `equipment/` enthalten ebenfalls nur `.gitkeep`; kein Audio ist im Runtime-Bundle nachgewiesen.
- Die beiden bestehenden Import-Actions decken bereits die 10 verifizierten Basisquellen ab (PixelArtVFX UI/Lever/Level-up sowie Uncommon Ear Wasser). Ein erneuter Import ist für diesen Bestand nicht erforderlich. Der Kandidaten-Collector liefert UI/Jingle/Wasser/Level-up, aber keine passenden Zipper-, Scheren-, Stoff/Klett- oder Geräteaufnahmen.
- Es steht in der verfügbaren GitHub-Verbindung kein Workflow-Dispatch-Werkzeug zur Verfügung. Daher wurde kein Workflow fälschlich als gestartet gemeldet. Keine kostenpflichtigen oder Post-MVP-Generatoren wurden aufgerufen.

## 3. Bereits vorhandene Dateien – gruppiert

### SFX (40 × QA)

- **UI (6):** ui_click, ui_confirm, ui_cancel, ui_error, ui_popup, ui_menu_open.
- **Progress/Interaktion (2):** level_up, lever_pull.
- **Wasser (2):** water_pour (verarbeitet ca. 12,49 s; für kurze Gießaktionen zu lang), water_splash (verarbeitet ca. 1,88 s).
- **Schritte (15):** je 5 Takes für Beton, Holz und Gras.
- **Tür (4):** Türschließer.
- **Glas (8):** 5 leichte und 3 schwere Glas-Impacts.
- **Soft-Fall (3):** kurze Fall-/Rutsch-Akzente.

Die 30 zusätzlichen SFX haben weiterhin keine belastbare Datei-zu-Quelle-Zuordnung: das vorhandene Kenney-Interface-Paket ist nur Kandidat und belegt diese Takes nicht. Ihre Herkunft muss vor jeder Freigabe geklärt werden. Die 10 Basis-SFX sind anhand der hinterlegten CC0-Belege zugeordnet, benötigen aber ebenfalls Hör-/Mixprüfung; Wasser-Pour muss für kurze Trigger geschnitten werden. Alle 40 SFX bleiben _QA.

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
| AUD-P0-07 | Schritt-Surface-Check | Vorhandene 15 Takes technisch/hörseitig prüfen; Herkunft für alle 15 klären; extrem kurze Takes (ca. 0,05–0,11 s) auf abgeschnittene Transienten prüfen; nur tatsächlich genutzte Untergründe ergänzen |
| AUD-P0-08 | Ernteschnitt / Schere | Mehrere kurze, natürliche Snips für den bereits verdrahteten Harvest-Cue; noch keine Runtime-Quelle vorhanden |
| AUD-P0-09 | Dünger-/Pflanzenaktion | Kurzer, triggerbarer Dosier-/Pour-One-Shot passend zum vorhandenen Fertilizer-Cue; vorhandene UI-/Wasserassets nicht zweckentfremden |
| AUD-P0-10 | Zelt-Zipper | Open/Close kurz/long, Stoff/Klett nur soweit durch tatsächliche Interaktion benötigt; Cue ist verdrahtet, passende Quellen fehlen |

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


### Quellenrecherche – CC0-Kandidaten für P0 (18.12.2026)

Die folgenden Einzelquellen wurden anhand der jeweiligen Soundseite auf CC0 geprüft. Sie sind **Recherche-Kandidaten, keine importierten oder hörfreigegebenen Assets**. Vor einem automatisierten Import müssen Downloadzugriff, unveränderte Lizenzanzeige, Quelldatei und Hash im Repo gesichert und das Ergebnis technisch/hörseitig geprüft werden.

| P0-Bedarf | Quelle / Creator | Lizenzbeleg | Veröffentlichte technische Angaben | Bewertung / nächster Schritt |
|---|---|---|---|---|
| Zipper kurz | [Zipper Fast Pull 01](https://freesound.org/people/Rudmer_Rotteveel/sounds/536235/) – Rudmer_Rotteveel | CC0 laut Freesound-Soundseite | WAV, 44,1 kHz, 16-bit, Stereo, 0,687 s | Geeigneter kurzer Einzelzug-Kandidat; Download erfordert Freesound-Login. Nicht automatisiert importieren, solange der Downloadweg nicht reproduzierbar ist. |
| Zipper lang / Stoff | [Light Fabric Rustling, Zipper Zipping](https://soundspool.com/sounds/light-fabric-rustling-zipper) – bmacphail (Freesound) | CC0 laut Soundseite; Originalquelle Freesound | WAV, 48 kHz, 32-bit, Mono, 18 s | Enthält Stoff und Zipper in einer Aufnahme; vor Nutzung schneiden und einzelne Ereignisse anhören. SoundSpool ist Sekundärnachweis, Original-Freesound-Seite vor Import zusätzlich sichern. |
| Zipper langsam | [Zipper Zipping Slow](https://soundspool.com/sounds/zipper-zipping-slow) – bmacphail (Freesound) | CC0 laut Soundseite; Originalquelle Freesound | WAV, 48 kHz, 32-bit, Mono, ca. 2 s | Kandidat für langsame Zeltöffnung/-schließung; Originalquelle und Downloadzugriff noch zu verifizieren. |
| Ernteschnitt | [Scissors / cutting / hair cutting](https://freesound.org/people/Breviceps/sounds/445965/) – Breviceps | CC0 laut Freesound-Soundseite | WAV, 44,1 kHz, 16-bit, Stereo, 2,649 s | Geeigneter Scheren-Foley-Kandidat; mehrere kurze Snips müssten aus dem Take geschnitten und geprüft werden. Download erfordert Freesound-Login. |
| Ernteschnitt (Alternative) | [Scissors Cutting Air.wav](https://freesound.org/people/RutgerMuller/sounds/51164/) – RutgerMuller | CC0 laut Freesound-Soundseite | WAV, 44,1 kHz, 24-bit, Mono, 3,2 s | Zweiter Schnitt-/Metallkandidat; eher Scherenbewegung in Luft als Pflanzenschnitt, daher nur Vergleichsaufnahme. |
| Fußschritte (neue, saubere Quelle) | [Kenney Impact Sounds](https://kenney.nl/assets/impact-sounds) – Kenney | CC0 laut Pack-/Quellennachweis; siehe auch [Pack-Inhalt](https://hydecogames.com/art/packs/kenney-impact-sounds/) | Offizielle Packseite: 130 Dateien, CC0; Pack-Index listet `Audio/footstep_{concrete,wood,grass}_{000..004}.ogg` | Reproduzierbarer Importer und manuelle GitHub-Action angelegt. Import/Archiv- und Lizenzdateiprüfung noch nicht ausgeführt; die 15 Alt-Takes bleiben unabhängig davon ungeklärt. |

**Noch ohne belastbare P0-Quelle:** eigenständige Clips für Klett lösen/befestigen, Zeltstoff separat, Clip-Umluft- und Rohr-Abluftlüfter (inkl. Stufen/Übergänge), Controller-Relais/Piepsen sowie eine kurze, klare Dünger-Dosierung. Diese Gruppen bleiben offen; keine generischen Sounds als Geräteklang zweckentfremden.

**Importentscheidung / Umsetzung (18.12.2026):** Für Freesound sind Soundseiten und CC0-Angaben öffentlich prüfbar, Downloads erfordern bei den geprüften Treffern jedoch Anmeldung; diese Quellen bleiben manuelle Kandidaten. Für Kenney ist eine dedizierte Action `audio-import-kenney-footsteps.yml` plus `tool/assets/import_kenney_footsteps.py` angelegt. Sie soll ausschließlich 15 Concrete/Wood/Grass-Footsteps aus dem offiziellen ZIP importieren, `License.txt` auf CC0 prüfen, Archiv-/Einzeldatei-SHA-256 protokollieren, die Quellenlizenz lokal ablegen, die bestehende `process_audio.py`-QA ausführen und die Provenienz an die QA-Metadatensätze hängen. Dateinamen werden auf Varianten 006–010 abgebildet, damit die ungeklärten Altdateien 001–005 nicht überschrieben werden. Der Workflow ist **noch nicht ausgeführt**; daher existieren die 15 neuen Dateien noch nicht und keine Quelle ist hörfreigegeben. Der Runtime-Cue-Code kennt die künftigen Varianten, spielt sie aber erst nach `_OK`-Sync. Die 15 bestehenden Takes bleiben `unresolved`.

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
| `.github/workflows/audio-download-cc0-sources.yml` | `AUDIO · Download CC0 Sources` | Lädt das PixelArtVFX-CC0-ZIP aus `game_assets/archive/old_assets/audio-downloads.json` und veröffentlicht es als Artifact. Workflow-Pfad/Filter wurden korrigiert; andere Quellenformate bleiben bewusst außerhalb dieses ZIP-Downloaders. | Quellenprüfung/Archiv-Download, kein Runtime-Import. |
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


## 10. W3.3 – SFX-Quellen- und Lizenz-Audit (18.12.2026)

- Bestand im GitHub-Tree game_assets/audio/sfx/: 40 *_QA.ogg plus 40 zugehörige __oneshot_NEW.ogg; keine freigegebenen Runtime-Binaries.
- Provenienz in assets_meta.json: 8 PixelArtVFX-SFX und 2 Uncommon Ear/Freesound-Wasser-SFX nachvollziehbar als CC0-1.0 dokumentiert; 30 ältere Takes explizit ungeklärt.
- Technische Metadaten: 44,1 kHz, Mono, Vorbis, SHA-256 für alle 40 QA-Dateien. Mehrere Schritt-/Türtakes sind auffällig kurz; Hörprüfung auf abgeschnittene Transienten ist Pflicht.
- Import-Actions: audio-import-cc0-sfx.yml und audio-import-water-sfx.yml sind im Repo bereits umgesetzt und die zugehörigen Quellbestände liegen vor. audio-download-cc0-sources.yml ist nur Download-/Review, audio-collect-review-candidates.yml liefert Kandidaten, keine Runtime-Freigaben. Der aktuelle GitHub-Connector stellt keinen Workflow-Dispatch bereit; diese manuellen Actions konnten aus diesem Chat nicht gestartet werden.
- P0-Lücken: Zipper open/close, Stoff/Klett, Clip-/Rohrlüfter-Aktionen und Geräte-Loops, Grow-Controller-Taster/Regler/Relais/Piepser, mehrere Scheren-Snips, kurze triggerbare Gießsegmente sowie belastbar lizenzierte/gehörgeprüfte Footsteps.
- Provenienz-Validator und Regressionstests sind committed; CI muss die Tests noch ausführen. Kein _QA wurde zu _OK hochgestuft.

### W3.3 – Folgepaket: Validator- und Importworkflow-Korrektur (18.12.2026)

- `tool/assets/verify_audio_checksums.py` erweitert: `scene-audio` wird in die SHA-256-Prüfung aufgenommen. Die Pflicht zu per-Datei-Provenienz und das Verbot einer `_OK`-Freigabe bei ungeklärter Herkunft gelten jetzt ebenfalls für `equipment` und `scene-audio`.
- `tool/assets/test_verify_audio_checksums.py` ergänzt: gültiger Scene-Audio-Datensatz, SHA-256-Manipulation und fehlende Provenienz werden als Regressionen geprüft.
- `.github/workflows/audio-download-cc0-sources.yml` korrigiert: Das Manifest liegt tatsächlich unter `game_assets/archive/old_assets/audio-downloads.json`. Der Workflow filtert nun explizit den PixelArtVFX-ZIP-Datensatz, statt Wasser-`.audio`-Dateien und Kandidatenordner mit einer ZIP-only-Logik abzuweisen.
- Commits: `87404764` (Validator), `dc63be65` (Tests), `eb99c53e` (Download-Workflow).
- GitHub Actions Quality Run #796 wurde durch den Push der Teständerung ausgelöst und war beim Dokumentationsupdate noch `pending`; kein lokaler Flutter-/Python-Testlauf aus diesem Chat behauptet.
- Workflow-Dispatch ist über den verfügbaren GitHub-Connector nicht verfügbar; die bestehenden CC0-Import-Actions wurden daher nicht gestartet. Keine neuen Audio-Binaries importiert und keine `_OK`-Datei erzeugt.
- Nächster Schritt: Quality #796 auswerten, danach die beiden bestehenden Import-Actions über GitHub Actions manuell starten und das erzeugte Paket erneut technisch prüfen.


### Automatisierter Kenney-Importversuch (18.12.2026)

- Workflow-Run [50208748408](https://github.com/MrLongNight/GrowCrafter_Academy/actions/runs/50208748408) wurde durch Push automatisch gestartet.
- Checkout war erfolgreich; der Download des offiziellen Impact-Sounds-Archivs scheiterte mit HTTP 403. Import, Verarbeitung, Tests, Artifact-Veröffentlichung und Commit wurden übersprungen.
- Es wurden daher keine Kenney-Dateien importiert und keine Provenienz an bestehende Takes angehängt. Der Bestand bleibt unverändert: 40 SFX-QA-Dateien, davon 30 ungeklärte Quellen.
- Der Workflow wurde mit Browser-User-Agent, Kenney-Referer und robusterem Retry-Verhalten angepasst. Der nächste automatische Lauf muss den Download erst nachweisen; ein erfolgreicher Import wird nicht vorweggenommen.
- Alle Kandidaten bleiben QA-only; keine Hörfreigabe und keine Runtime-Übernahme.


### Kenney-Import: Download erfolgreich, Prozessabhängigkeit fehlte (18.12.2026)

- Der Folge-Run 50209132215 konnte das offizielle Kenney-Archiv laden; `unzip -t` bestätigte alle Archivmitglieder.
- Der Importer-Schritt scheiterte anschließend beim Start von `process_audio.py`: `ModuleNotFoundError: No module named 'PIL'`. Ursache: Der Workflow installierte ffmpeg, aber nicht die in `tool/assets/requirements.txt` deklarierten Python-Abhängigkeiten (Pillow, NumPy, SciPy u. a.).
- Korrektur: Der Workflow installiert nun vor der Audioverarbeitung `tool/assets/requirements.txt`; diese Datei ist zusätzlich im Push-Pfadfilter enthalten.
- Es wurden bei Run 50209132215 keine QA-Audiodateien committed; Archivdownload allein gilt nicht als Import.
- Qualitätssicherung separat erfolgreich: Run 50208958824 – alle Format-, Analyze-, Test-, Coverage- und Guardrail-Schritte grün.
- Weiterhin keine Hörfreigabe, keine Runtime-Übernahme, keine `_OK`-Kennzeichnung. W3.3 bleibt `IN_ARBEIT`.


### W3.3 – Import- und P0-Kandidatenlieferung (18.12.2026; aktueller Stand)

Dieser Eintrag ersetzt für den aktuellen Stand die früheren Abschnitte, die den Kenney-Import noch als fehlgeschlagen bzw. nicht gestartet beschreiben.

**Kenney CC0-Import**
- Erfolgreicher Workflow: [50236395697](https://github.com/MrLongNight/GrowCrafter_Academy/actions/runs/50236395697), Commit `80767e87`.
- 15 Kandidaten: concrete/wood/grass, jeweils Zielvarianten 006–010. 15/15 QA-Metadatensätze besitzen `status=QA`, `provenance.status=verified`, Quell-SHA-256 und Output-SHA-256.
- Archiv-SHA-256: `029d734af1582474edf3a694d1b0cebc97c1c152f2f39fa34d2c2bafc5de77f8`.
- Original-Lizenzbytes SHA-256: `b49aa9c56b04528b95913de13e506a0f7c5e807b9925db9bfef86af1f91120db`; normalisierte Repository-Lizenzdatei `KENNEY-IMPACT-SOUNDS-LICENSE.txt` SHA-256: `94283f9120e58e6a1cae5762053df42ee280d37fe34be22589c92b7dbc7b2d39`. CC0-1.0 wird ausdrücklich aus der im offiziellen Archiv enthaltenen Lizenzdatei abgeleitet. Tabs, nachgestellte Whitespace-Zeichen, BOM und Zeilenenden werden normalisiert/geprüft.
- Importer-Regression: 4 Tests bestanden; Lizenz-Whitespace-Regression deckt Tabulator, Leerzeichen, BOM und Windows-Line-Endings ab. Originalarchiv und Lizenzmanifest wurden als GitHub Actions Artifact veröffentlicht.

**Originale MVP-P0-SFX**
- Erfolgreicher Workflow: [50236899053](https://github.com/MrLongNight/GrowCrafter_Academy/actions/runs/50236899053), Commit `f5e911da`.
- 38 reproduzierbare, projekt-eigene Kandidaten: 32 One-Shots in `game_assets/audio/sfx/`, 6 Lüfter-Loops in `game_assets/audio/equipment/`. 38/38 QA-Datensätze mit verifizierter Provenienz und SHA-256 sowohl für NEW-Quelle als auch QA-Output.
- Kategorien: Zipper open/close kurz/lang, Stoff/Klett, Clip-Fan und Exhaust-Fan mit low/mid/high-Loops sowie Start/Stop/Übergängen, Wasserstart/-stopp, drei Pour-Segmente, Wasser auf Erde/Tropfen, Controller-Button/Rotary/Confirm-/Warning-Beep/Relais, drei Ernte-Snips und Dünger-Dosierung.
- Generator: `tool/assets/generate_original_mvp_sfx.py`; Regression: `tool/assets/test_generate_original_mvp_sfx.py`; Workflow: `.github/workflows/audio-build-original-mvp-sfx.yml`.
- Manifest: `original_mvp_sfx_sources.json`, Manifest-SHA-256 `61937427240360f0c1ee7a9b182a75467af553fe7b00ed69356136e8084d54be`. Workflow-Artefakt-Digest: `sha256:4f3e1630f225b37025eb43e90aaca21366c75a428eb9156187fc3baad567ddac`.
- Quelle: deterministische projekt-eigene Synthese, keine Drittanbieter-Samples. Die generierten Kandidaten sind keine fertige Foley-Hörfreigabe; Nutzer-Hörprüfung bleibt zwingend.

**Code-/Cue-Regressionen**
- `lib/app/audio_service.dart`: neue P0-Cue-Pfade, Harvest/Fertilizer-Priorisierung; bestehende vier SFX-Player und Round-Robin unverändert.
- `lib/ui/game/grow_room_screen.dart`: Tent-Open und Tent-Close verwenden getrennte Cues.
- Tests: `test/app/audio_service_test.dart`, `test/ui/game/grow_room_screen_test.dart`.
- Commits: `48bcf903` (Cue-Zuordnungen), `67d34783` (Dart-Formatierung und Grow-Room-Test), `80767e87` (Kenney-Kandidaten), `f5e911da` (Original-P0-Kandidaten).
- Alle neuen Audiodateien verbleiben in QA. Keine Runtime-Synchronisierung, kein `_OK`, keine Promotion. Musik/Radio und Voice bleiben Post-MVP. Task W3.3 bleibt `IN_ARBEIT`, bis die technische CI abgeschlossen und die Hörfreigabe vom Nutzer erteilt ist.


### W3.3 – Loop-Cue-Abdeckung und Review-Artefakte (18.12.2026)

- `AudioLoopCue` ergänzt in `lib/app/audio_service.dart`: sechs explizite Pfadauflösungen für Clip-/Exhaust-Fan low/mid/high unter `game_assets/runtime/audio/equipment/`. Loop-Cues werden getrennt von One-Shot-SFX aufgelöst und nicht in den vierstimmigen Round-Robin-SFX-Pool gemischt. Regression in `test/app/audio_service_test.dart`.
- Die technischen Review-Pakete enthalten jetzt auch die verarbeiteten QA-OGGs:
  - [Originale P0-SFX – QA-Review-Paket](https://github.com/MrLongNight/GrowCrafter_Academy/actions/runs/50237721170/artifacts/17200337211) – 38 NEW-Quellen, 38 QA-OGGs, 6 Lüfter-Loops, Manifest.
  - [Kenney-Footsteps – QA-Review-Paket](https://github.com/MrLongNight/GrowCrafter_Academy/actions/runs/50237721242/artifacts/17199509408) – Originalarchiv, Lizenzdatei, 15 Footstep-QA-OGGs und Quellenmanifest.
- Beide Review-Workflows waren erfolgreich. Der Original-SFX-Import-Run #8 hat alle 38 Kandidaten erneut erzeugt, verarbeitet, Provenienz angehängt, Regression getestet, Artifact veröffentlicht und committed (`69159c17`). Der Kenney-Run #11 war ebenfalls vollständig erfolgreich.
- Quality-Run #849 (`50237625659`) auf dem Loop-Cue-Code: Formatierung und Analyze erfolgreich; Flutter-Tests/Coverage/Asset-Tests/Guardrails laufen noch. Vorheriger Quality-Run #848 (`50236899015`) war vollständig erfolgreich.
- Runtime-Audio enthält weiterhin ausschließlich die drei `.gitkeep`-Dateien in SFX/Music/Equipment; null neue Runtime-Binaries und null neue `_OK`-Dateien. Kein Fan-Loop wird abgespielt, bevor Assets freigegeben und eine passende Runtime-Loop-Steuerung freigegeben ist.
- **Freigabegate bleibt offen:** Die WAV-/OGG-Review-Pakete sind Kandidaten, keine bestätigte Foley-Qualität. Nutzer-Hörfreigabe bleibt erforderlich; W3.3 bleibt `IN_ARBEIT`.


### W3.3 – Projekt-Lizenz- und Provenienzschema korrigiert (18.12.2026)

- Quality #849 (`50237625659`) führte Formatierung, Analyze, alle Flutter-Tests und Coverage erfolgreich aus, scheiterte danach im Audio-Validator: Die 38 projekt-eigenen Synthese-Datensätze hatten bislang leere `source_url`-/`license_url`-Felder. Es wurden keine Dateien freigegeben.
- Korrektur: `game_assets/audio/sfx/ORIGINAL-MVP-SFX-LICENSE.txt` dokumentiert die Projekt-eigene, deterministische Synthese ohne Drittanbieter-Samples. `source_url` verweist auf `tool/assets/generate_original_mvp_sfx.py`; `license_url` verweist auf die Projekt-Lizenzdatei. Der Generator schreibt beide URLs in das Quellenmanifest und jeden der 38 QA-Provenienznachweise.
- Verifiziert auf Main-HEAD `e6f6a88d62507e9e51bf5a5903a828b22ced52a9`: 38/38 Kandidaten weiterhin `QA`, Provenienz `verified`, 38/38 mit Quell- und Lizenz-URL. Neues Manifest SHA-256: `b3df4f746b082d60195531fa16354875ae8f58e6e5b36cfd5d6543a1529aa45b`.
- Import-Run #9 [50238243629](https://github.com/MrLongNight/GrowCrafter_Academy/actions/runs/50238243629) erfolgreich; Artifact [Original-SFX-Review-Paket](https://github.com/MrLongNight/GrowCrafter_Academy/actions/runs/50238243629/artifacts/17199913806) enthält Quellen, QA-OGGs, Manifest und Lizenzdatei.
- Regression ergänzt: `test_generate_original_mvp_sfx.py` prüft jetzt, dass `attach_provenance` alle 38 QA-Datensätze mit nichtleeren Quell- und Lizenz-URLs versieht.
- Quality #850 wurde vor dem Audio-Validator durch einen neueren Push abgebrochen; Quality #852 (`50238513551`) prüft den korrigierten Stand. W3.3 bleibt `IN_ARBEIT`, bis #852 grün ist und der Nutzer die Hörfreigabe erteilt.


## Sonniss GDC 2026 – neue Beschaffungs-Pipeline (18.12.2026)

- Als einzige externe Sammelquelle für die nächste P0-Auswahl wurde das offizielle Sonniss GDC 2026 Bundle festgelegt. Die Quelle weist kommerzielle Nutzung in fertigen Spielen/Medienprojekten und keine Attributionspflicht aus; Lizenz v2.0 (wirksam 27.08.2026) untersagt jedoch die Weitergabe als eigenständige Soundeffekte/Soundbibliothek sowie KI-/ML-Training.
- Das Bundle umfasst 7,47 GB in fünf ZIP-Teilen. Die neue GitHub Action liest zuerst die offizielle Google-Sheets-Tracklist und danach ausschließlich ZIP-Central-Directories per HTTP Range. Ein fehlender Range-Support führt zum Abbruch; es gibt keinen Full-Download-Fallback.
- Script: `tool/assets/sonniss_audio_catalog.py`; Tests: `tool/assets/test_sonniss_audio_catalog.py`; Workflow: `.github/workflows/audio-index-sonniss-gdc.yml`; Ergebnis: `docs/assets/sonniss_gdc2026_catalog.json`.
- Kategorien: Zipper, Stoff/Klett, Lüfter, Controller/Relais, Wasser, Schere/Ernte, Dünger und Footsteps; maximal vier Metadaten-Kandidaten je Kategorie, Mehrfachzuordnungen dedupliziert.
- **Lizenzbedingte Public-Repo-Sperre:** Das Repository ist öffentlich. Deshalb dürfen Sonniss-Quell-WAVs, QA-OGGs oder öffentliche Action-Artefakte nicht in diesem Repository veröffentlicht werden. Der erste Workflow veröffentlicht ausschließlich Katalog-Metadaten. Audio-Binaries benötigen einen rechtlich geeigneten nicht öffentlichen Review-/Build-Kontext.
- Keine Audio-Downloads, keine Runtime-Promotion und keine `_OK`-Markierung durch den Kataloglauf. W3.3 bleibt `IN_ARBEIT`.


**Sonniss-2026-Abdeckung:** Der erste Range-Indexlauf war erfolgreich (347 Tracklist-Einträge, fünf ZIP-Central-Directories, 0 Audio-Bytes heruntergeladen). Die 2026-Ausgabe enthält passende Kandidaten für Velcro, Schere, Sprühflasche und einige Controller-Signale, deckt aber Zipper, echte Lüftergeräusche, Dünger-Dosierung und realistische Gießsounds nicht ab. Der Fan-Speed-Dial ist nur ein Bedienelement; der Sci-Fi-Liquid-Impact ist kein Gießsound. Die Matching-Regeln wurden nach diesem ersten Lauf gegen False Positives verschärft. Sonniss 2026 allein ist daher keine vollständige P0-Lösung; die offiziellen älteren Sonniss-Jahrgänge werden als nächster Schritt metadata-/range-basiert geprüft. Keine Audio-Binaries im öffentlichen Repo.


**Ältere Sonniss-Jahrgänge:** 2023 wurde getestet. Die offiziellen ZIP-Server lieferten bei Range-Requests HTTP 200 statt 206; der Mirror überschritt das 45-s-Timeout. Deshalb kein Download und kein Full-Archive-Fallback. Der aktive automatische Index bleibt beim 2026-Bundle mit bestätigtem Range-Support. Die vorläufige 2026-JSON mit unpräzisen Treffern wurde entfernt; die neue, enger gefilterte Katalogausgabe wird durch den aktiven Workflow neu erzeugt.


**Open-Source-Generierung geprüft:** MOSS-SoundEffect v2.0 (Apache-2.0) ist technisch der passende Text-to-SFX-Kandidat, benötigt laut offizieller Inferenzanleitung aber CUDA. Standard-GitHub-Runner stellen keine GPU bereit; GPU-Larger-Runner sind kostenpflichtige Team-/Enterprise-Cloud-Angebote. Die ZeroGPU-Demo erfordert einen HF-Token und verbraucht dessen Kontingent. Daher keine kostenlose, zuverlässige automatische MOSS-Batchgenerierung über Standard-GitHub Actions.


**Finaler Sonniss-2026-Kataloglauf:** 347 Tracklist-Einträge; fünf ZIP-Central-Directories per HTTP Range; 0 Audio-Bytes und 0 vollständige Archive geladen. Nach Filterkorrektur 14 Treffer / 11 Metadaten-Kandidaten. Abdeckung: Stoff/Klett 4, Controller/Schalter 4, Wasser 2, Schere 1. Unabgedeckt: Zipper, echte Lüftergeräusche, Dünger-Dosierung. Katalog: docs/assets/sonniss_gdc_catalog.json. Keine Runtime-Promotion, keine Audio-Binaries im öffentlichen Repo.


**Beschaffungsentscheidung korrigiert (18.12.2026):** Die separate Sonniss-Index-Action und ihr Metadaten-Katalog wurden stillgelegt/entfernt. Aktive zentrale Pipeline ist ausschließlich `.github/workflows/audio-build-original-mvp-sfx.yml` („AUDIO · Build Original MVP SFX Candidates“). Sie erzeugt projekt-eigene, deterministische SFX mit eigener kommerzieller Nutzungsgrundlage, verarbeitet sie durch Audio-QA und veröffentlicht ein gemeinsames Review-Artefakt. Keine weiteren Quellen-Indexer oder zusätzlichen Audio-Actions. Die 38 bisherigen Kandidaten bleiben QA-only; die Auswahl wird anhand der tatsächlichen Gameplay-Cues gezielt überarbeitet, nicht einfach mengenmäßig erweitert.
