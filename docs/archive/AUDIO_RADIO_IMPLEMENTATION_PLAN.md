
## 0. Verbindliche Audio-Reihenfolge

1. **Jetzt – MVP-SFX:** Animationen und Charakterbewegung (inkl. Schritte), Pflanzenpflege/Ernte, UI- und Game-Interaktionen, Zelt, Geräte, Shops und ausgewählte Spielereignisse. Danach ausgewählte leise Ambience, sofern sie für die MVP-Szenen sinnvoll ist.
2. **Danach – Voice Generation:** TTS-Stimmen für Charaktere, Hinweise, Tutorials und Ereignisse erst nach dem MVP-SFX-Paket.
3. **Zuletzt – Musik & Radio (Post-MVP):** BGM, vollständige Tracks, Sender, Jingles, Playlist-Logik, RadioService, Crossfade und optionale Downloads sind aus Release 1.0 ausgeschlossen.

Der SFX-MVP hat Vorrang. Keine weiteren Radio-/Musik-Generierungen, Radio-Playback-Implementierungen oder Crossfade-Arbeiten beginnen, solange der MVP-SFX-Scope offen ist.

# Audio- und Radio-Implementierungsplan

**Stand:** 18.12.2026  
**Status:** Radio-Katalog und No-Repeat-Rotationslogik implementiert; vier 240-s-Generierungen laufen in zwei versehentlich parallel ausgelösten Workflows (acht Jobs); Playback-/Mixer-Integration und Audio-QA offen  
**Scope:** ausschließlich Game-Audio unter game_assets/audio/; Lern-Audios, Podcasts, Weedify und Kurs-TTS bleiben außerhalb.

## 1. Zielbild

**Nicht-MVP / Post-MVP:** Das langfristige Zielbild ist ein eigenständiges, offlinefähiges Ingame-Radio nach dem Vorbild großer Open-World-Spiele: mehrere klar profilierte Sender, kuratierte Playlists, Senderkennungen, Trackwechsel und eine eigene Lautstärke. Dieses Radio ist ausdrücklich kein Release-1.0-Ziel und darf keine MVP-Arbeit blockieren.

Die Soundeffekte werden als getrennte Audioebenen produziert und verwaltet: UI, Gameplay, Schritte, Geräte, Szenen-Ambience und optionale Easter-Egg-Sounds.

**Phasenentscheidung:** Voice Generation wird erst nach Abschluss des MVP-SFX-Pakets als separater Folge-Workstream betrachtet. Musik, Sonic-Logos/Jingles, Moderation, Radio-Playback und Senderverwaltung bleiben Post-MVP.

## 2. Bestandsaufnahme und Optimierungspunkte

Grundlage ist docs/assets/AUDIO_INVENTORY.md samt AUDIO_SPEC.md und dem aktuellen Repository-Stand.

- 40 SFX und 5 Musiktracks liegen als _QA vor; sie sind noch nicht hörfreigegeben.
- Die Runtime enthält laut Inventur keine freigegebenen Audioassets.
- Die fünf bestehenden Musiktracks heißen growcrafter_blue_hour, growcrafter_deep_dub_loop, growcrafter_glass_garden, growcrafter_night_shift und growcrafter_soft_circuit.
- Die Metadaten weisen für diese Tracks 384 bis 672 Sekunden aus (6:24 bis 11:12). Das steht im Widerspruch zur Spezifikation, die 3–5 Minuten nennt. Vor der Senderproduktion ist zu entscheiden: bestehende lange Tracks als Ambient-/BGM-Beds behalten und für Radiosender 3–5-Minuten-Radio-Edits erstellen.
- Die vorhandene Musik-Build-Action normalisiert auf -18 LUFS; process_audio.py verwendet für Musik-Loops derzeit -16 LUFS. Diese Zielwerte müssen vereinheitlicht und in Tests abgesichert werden.
- verify_audio_checksums.py prüft aktuell sfx, music und equipment, aber nicht scene-audio. Die Runtime-Promotion und pubspec.yaml müssen diese Kategorie ebenfalls berücksichtigen, bevor dort Assets freigegeben werden.
- Das zentrale Ablageprinzip verbietet Audio-Unterordner in Szenen. Im Repository liegen noch historische game_assets/scenes/*/audio/.gitkeep-Platzhalter; diese sind bei der Strukturkonsolidierung zu entfernen.
- Die Wasser-Splash-Dauer ist in Inventur und Spezifikation unterschiedlich angegeben (1,88 s bzw. 4,8 s). Die Metadaten und reale Datei müssen als Quelle der Wahrheit geprüft werden.
- Die Metadaten zeigen extrem kurze Takes bei einzelnen Tür-/Schritt-Sounds. Diese dürfen nicht automatisch freigegeben werden; Hörprüfung auf abgeschnittene Transienten ist erforderlich.

### Laufzeit-Architektur: aktueller Engpass

lib/app/audio_service.dart hat derzeit einen Musikplayer und einen SFX-Player. Musik kann als einzelner Track geloopt werden; eine Senderliste, Trackrotation, Shuffle, No-Repeat, Crossfade oder Stationswechsel fehlen. Der SFX-Player stoppt vor jedem neuen Effekt den vorherigen Sound. Dadurch können schnelle oder überlappende Ereignisse (Schritte, UI, Wasser plus Geräte) einander abschneiden.

**Optimierung:** Radio-/Musiksteuerung und SFX-Mixer werden als getrennte Dienste aufgebaut. Für Crossfades werden zwei Musik-Player verwendet; für überlappende One-Shots ein kleiner Pool aus mehreren SFX-Playern mit Priorität und Cooldown.

## 3. Post-MVP: Senderkonzept für einen späteren Ausbau

Vier Sender sind ein sinnvoller Start. Die Profile sind bewusst verschieden, bleiben aber im GrowCrafter-Sounduniversum.

| Sender-ID | Arbeitstitel | Stilprofil | Zieltempo | Funktion |
|---|---|---|---:|---|
| deep_house | Blue Hour FM | Deep House, Organic/Slow House, warme Basslines, dezente Percussion, melodische Pads | 100–116 BPM | Hauptsender / entspannter Spielfluss |
| dub_techno | Dub Garden Radio | Dub Techno, tiefe Chords, Tape-Delay, viel Raum, hypnotische Grooves | 95–112 BPM | Growroom, Nacht, konzentriertes Gameplay |
| jazz_lounge | Velvet Jazz | Modern Jazz, Nu-Jazz, Rhodes, Kontrabass, Besen-Drums, dezente Bläser | 80–110 BPM | Growshop, Zuhause, Lounge-Momente |
| night_electronica | Night Shift | Melodic Electronica, Progressive Electronica, Leftfield, Synth-Arpeggios und cineastische Melodien | 80–108 BPM | Abend-/Nachtstimmung und ruhige Szenen |
| afterglow | Afterglow FM | Downtempo, Trip-Hop, Ambient Electronica, langsame Breakbeats und cineastische Texturen | 70–105 BPM | Entspannte Szenen, spätes Spiel und ruhige Übergänge |

### Umfang pro Sender

- Prototyp: 1–2 Tracks pro Sender, um Klangprofil und technische Integration zu testen.
- Post-MVP-Ziel: mindestens 5–6 freigegebene Tracks pro Sender (20–24 Tracks insgesamt); nicht Teil der Release-1.0-Abnahme.
- Ausbau: 8–12 Tracks pro Sender, damit Wiederholungen nicht zu häufig auffallen.
- Bestehende fünf Tracks werden erst nach Hörprüfung einem Sender zugeordnet. Die Dateinamen allein reichen nicht für eine belastbare Genrezuordnung.
- Jeder Track erhält Metadaten: station_id, title, artist_display (kann ein fiktiver Ingame-Artist sein), bpm, mood, duration, loop_start, loop_end, loudness_lufs, source, creator, license, attribution, sha256, status.

**Umsetzungsstand 18.12.2026:** `lib/app/radio_catalog.dart` enthält die fünf kanonischen Senderprofile und typisierte Track-Metadaten. `RadioRotation` dedupliziert Track-IDs und vermeidet Wiederholungen innerhalb der letzten drei Titel; bei Playlists mit weniger als vier Titeln wird die Ausschlussregel kontrolliert gelockert, um einen sofortigen Repeat zu verhindern. Die Station-Playlists sind absichtlich leer, bis konkrete Tracks technische QA, Lizenzprüfung und Nutzer-Hörfreigabe bestanden haben. Tests liegen in `test/app/radio_catalog_test.dart`. Die Implementierung ist noch nicht mit `AudioService`/`audioplayers` verbunden und startet noch keine Wiedergabe.

### Senderidentität ohne Voice-Packs

Jeder Sender bekommt ein 1–3 Sekunden langes nichtsprachliches Sonic-Logo. Optional folgen kurze Instrumental-Stinger beim Senderwechsel. Keine gesprochenen Moderationen im MVP, damit der bestehende Ausschluss von Voice-Packs eingehalten wird.

## 4. Post-MVP: Radio-Funktionalität

### Spielerfunktionen

- Radio ein/aus und Senderwechsel.
- Anzeige von Sendername, aktuellem Track und Trackfortschritt.
- Lautstärke getrennt von SFX und Ambience.
- Vorheriger/nächster Track; Senderwechsel mit weichem Übergang.
- Zufallsrotation ohne direkte Wiederholung (mindestens die letzten drei Tracks ausschließen).
- Optionaler Favoritensender, persistiert in den Spieleinstellungen.
- Offline-Wiedergabe aus gebündelten OGG-Dateien; keine externe Streaming-Abhängigkeit.

### Technische Bausteine

1. RadioStation und RadioTrack als typisierte Modelle.
2. Sender-/Track-Katalog als JSON unter der zentralen Audio-Quelle; Runtime-Kopie wird durch den Asset-Sync kontrolliert bereitgestellt.
3. RadioService verwaltet Sender, Playlist, Shuffle, History, aktuellen Track und Crossfade.
4. AudioMixer verwaltet getrennte Busse: Radio/Musik, Ambience, Geräte, Gameplay-SFX und UI-SFX.
5. Ducking senkt die Musik bei wichtigen Interaktionen temporär ab (Startwert z. B. -6 dB; im Spiel feinjustieren).
6. App-Lifecycle und Audio-Fokus behandeln Pause, Resume, Unterbrechungen und Stop zuverlässig.

## 5. Aktueller Fokus: MVP-Game-Sound-Produktion

### P0 – zuerst: Animation, Bewegung, Interaktion und Gameplay

| Paket | Umfang | Quelle / Maßnahme |
|---|---|---|
| Zelt | Reißverschluss öffnen/schließen kurz und lang, 2–3 Takes, Stoffrascheln, Klett lösen/befestigen | Neu produzieren; vorhandene HookSounds-Preview nur als Referenz, nicht als Runtime-Asset |
| Clip-Umluftventilator | Start, Low, Mid, High, Stop und Übergänge | Eigene Klangfarbe, Rotorstufen synchron zur Animation |
| Rohr-Abluftventilator | Start, Low, Mid, High, Stop und Übergänge | Deutlich tiefer/kräftiger als Clip-Ventilator; nicht dieselbe Loop verwenden |
| Gießen | Start, kurze Gießsegmente, Stopp, Wasser auf Erde, einzelne Tropfen | Vorhandenes langes water_pour in triggerbare Segmente aufteilen; Splash-Dauer abgleichen |
| Grow-Controller | Taster, Drehregler-Rasten, Bestätigung/Warnung, Relais | Kurze, klare One-Shots; Warnungen nicht mit UI-Fehler verwechseln |
| Schritte | Beton, Holz, Gras vorhandene 15 Takes prüfen; Fliese/Kies nur ergänzen, wenn Szenen sie benötigen | Takes variieren, Cooldown/No-Repeat |
| UI / Progression | Vorhandene 6 UI-Sounds, Level-up und Hebel prüfen | Bestand hören, Lautheit und Charakter angleichen |

### P1 – Welt und Interaktionen

- Pflanzenpflege: Sprühflasche, Erde schütten, Topf abstellen, Düngerflasche öffnen/schließen und dosieren.
- Ernte/Curing: mehrere Scheren-Schnitte, Glasdeckel öffnen/schließen.
- Growshop: Türglocke, Kasse/Schublade, Tüten-/Flaschenrascheln und sehr leises Roomtone.
- Zuhause/Growroom: leise Tag-/Nacht-Roomtones, Lichtschalter, Zeitschaltuhr, Möbelknarren und leise Lüfterbetten.
- Stadt/Park: leise Luft-/Blätter-Beds; einzelne Autos, Vögel, Fahrradklingel und Bellen mit langen Pausen, Cooldowns und No-Repeat.
- Comedy/Easter Eggs nur produzieren, wenn das zugehörige Event tatsächlich im Spiel existiert. Vorhandene Glas- und Soft-Fall-Takes wiederverwenden.

### P2 – optional

Wetter-One-Shots und weitere Oberflächen nur bei tatsächlichem Szenen-/Gameplay-Bedarf. Keine dauerhaften lauten Stadt- oder Park-Lärmteppiche.

## 6. Produktions- und Freigabe-Pipeline

1. **Briefing:** Asset-ID, Trigger, gewünschte Dauer, Mono/Stereo, Loop/One-Shot, Lautheit und Lizenzanforderung festlegen.
2. **Erzeugung/Beschaffung:** ACE-Step 1.5 für Musikprototypen und Originaltracks; lizenzierte CC0-Quellen oder eigene Aufnahmen für SFX. KI-generierte SFX können als Entwurf dienen, werden aber erst nach Prüfung der Nutzungsrechte übernommen.
3. **Source of Truth:** Original immer als *_NEW direkt im passenden Ordner unter game_assets/audio/{music,sfx,equipment,scene-audio}/ ablegen. Testausgaben aus externen Tools nicht ungeprüft importieren.
4. **Metadaten:** Prompt, Modell/Version, Seed, Anbieter, Erstellungsdatum, Quelle, Lizenz-/Nutzungsnachweis und SHA-256 erfassen.
5. **Technische QA:** process_audio.py erzeugt _QA.ogg; ffprobe prüft Codec, 44,1 kHz, Kanäle und Dauer. One-Shots werden getrimmt, Peaks begrenzt; Loops werden auf Pegel und Naht geprüft.
6. **Kreative QA:** Kopfhörer und Smartphone-Lautsprecher; auf Artefakte, unangenehme Frequenzen, abgeschnittene Transienten, Loop-Klicks und Wiederholungswirkung prüfen.
7. **Manuelle Freigabe:** Nur nach ausdrücklicher Hörfreigabe wird _QA zu _OK.
8. **Runtime-Promotion:** sync_ok_to_runtime.py --strict, Manifest-Prüfung und Flutter-Tests. Kein _QA und kein _NEW im App-Bundle.

### Geplante Pipeline-Verbesserungen

- ACE-Step-Workflow um Sender-/Kategorie-Metadaten und einen Radio-Track-Preset erweitern; Produktionsdauer standardmäßig 180–300 Sekunden statt 30 Sekunden. Seed bleibt reproduzierbar.
- MP3-Ausgabe in den bestehenden _NEW-Importpfad überführen; danach ausschließlich die bestehende process_audio.py-QA verwenden.
- Einen separaten SFX-Import-/Generierungsweg ergänzen, der One-Shots, Geräte-Loops und Ambience korrekt trennt.
- verify_audio_checksums.py, zugehörige Tests, Runtime-Sync und pubspec.yaml um scene-audio ergänzen.
- Musik-Loudness-Ziel zwischen Originalmusik-Workflow und process_audio.py vereinheitlichen.
- Loop-Prüfung verbessern: Sample-Sprung am Übergang, kurze Hörprobe der Naht und optional Crossfade-/Loop-Point-Metadaten. Eine reine Sample-Differenz ist nur ein technischer Indikator, keine vollständige Hörfreigabe.

## 7. Test- und Abnahmekriterien

### Automatisierte Tests

- Senderkatalog lädt nur freigegebene Runtime-Tracks.
- Senderwechsel, nächster/vorheriger Track und No-Repeat funktionieren deterministisch testbar.
- Crossfade stoppt den vorherigen Track sauber und erzeugt keine Lautstärkespitze.
- Musik, Ambience, Geräte, Gameplay-SFX und UI-SFX haben unabhängige Lautstärken.
- Mehrere SFX können überlappen; Priorität und Cooldown verhindern Sound-Spam.
- Pause/Resume, App-Unterbrechungen, fehlende Assets und Mute-Zustände brechen das Gameplay nicht.
- Asset-Validator prüft SHA-256, Lizenznachweise, Metadaten, Kanalzahl, Sample-Rate, Dauer und Status.

### Manuelle Abnahme

- Alle vier Sender sind über mindestens 10 Minuten hörbar und wirken unterscheidbar.
- Keine direkte Trackwiederholung innerhalb eines Senders.
- Senderwechsel ohne harten Pegelsprung.
- Gameplay-SFX bleiben bei laufendem Radio klar hörbar.
- Radio lässt sich unabhängig von SFX und Ambience stummschalten.
- Smartphone-Lautsprecher und Kopfhörer geprüft; Hintergrundwechsel/Unterbrechungen getestet.

## 8. Umsetzung in Phasen – verbindliche Reihenfolge

| Phase | Inhalt | Ergebnis / Gate |
|---|---|---|
| 0 – SFX-Audit | Vorhandene Quellen, Lizenzbelege, Metadaten, technische QA und tatsächliche Gameplay-Trigger prüfen | Jede SFX-Datei besitzt Provenienzstatus; ungeklärte Quellen bleiben gesperrt |
| 1 – MVP-SFX-Bestand | Bestehende CC0-SFX nutzen, fehlende P0-One-Shots für Schritte, Zelt, Ernte, Wasser, Pflanzenpflege und Geräte beschaffen/aufnehmen | Vollständiges SFX-Kandidatenpaket mit Quellen- und Lizenznachweisen |
| 2 – Runtime & Regression | Nur nach Nutzer-Hörfreigabe _QA → _OK; strikter Runtime-Sync, vier unabhängige Player, Round-Robin, Lifecycle und Gameplay-Cue-Tests | Freigegebene MVP-SFX im Runtime-Bundle, keine QA-/NEW-Dateien |
| 3 – Nutzer-Hörprüfung | Paket auf Kopfhörern und Smartphone-Lautsprechern prüfen; Mix, Wiederholung, Transienten und Lautheit beurteilen | Explizite Nutzerentscheidung pro Paket; keine automatische Freigabe |
| 4 – Voice Generation (danach) | Separater Folgeumfang für Charaktere, Hinweise und Tutorials; Lizenz-/Modellprüfung vor Beschaffung | Erst starten, wenn SFX-MVP integriert und freigegeben ist |
| 5 – Musik & Radio (Post-MVP) | Musikproduktion, Sender, Jingles, RadioService, Rotation, Crossfade und optionale Downloads | Nicht Teil von Release 1.0; darf W3.3 nicht blockieren |

## 9. Prototyp-Testlauf vom 17.12.2026

Ein separater Testlauf wurde außerhalb des Game-Asset-Verzeichnisses angelegt. Er soll Klangprofile und Prompt-Richtung prüfen, nicht Runtime-Dateien erzeugen.

- 30 s Deep House, 110 BPM, warme Bassline und zurückhaltende Percussion.
- 30 s Dub Techno, 105 BPM, Dub-Chords, Tape-Delay und räumliche Textur.
- 30 s Jazz Lounge, 92 BPM, Rhodes, Kontrabass und Besen-Drums.
- 3 s Zelt-Reißverschluss mit Stoffrascheln.
- 4 s Clip-Ventilator-Start mit ansteigendem Motor-/Luftgeräusch.

Alle fünf Generationen wurden vom Dienst erfolgreich gestartet; beim Start wurden keine Fehlschläge gemeldet. Die Ergebnisse sind zunächst Prototypen und müssen nach Fertigstellung angehört werden. Geschätzter Lauf: 1.420 Credits. Sie wurden nicht in game_assets/ importiert und sind nicht als _QA oder _OK freigegeben.

## 10. Entscheidungsregeln

- Keine automatische _OK-Freigabe.
- Keine ungeprüften externen Preview-Dateien im Runtime-Bundle.
- Keine Musik-/SFX-Generierung ohne Asset-ID und nachvollziehbare Herkunft.
- Keine Radio-Moderation oder Sprachpakete ohne separate Scope-Entscheidung.
- Keine zusätzlichen Audio-Wurzeln und keine szenenlokalen Audio-Unterordner.
- Bestehende QA-Dateien zuerst kuratieren, bevor unnötig neue Varianten produziert werden.


## 11. Aktualisierung: vollständige Radio-Tracks, Formate und Testmatrix (17.12.2026)

Die bisherigen 30-Sekunden-Genreproben aus Abschnitt 9 sind ausschließlich kurze Stil-/Sounddesign-Previews. Sie sind **keine** ausreichende Radio-Track-Abnahme. Für das Radio müssen vollständige Songs produziert und auf Übergänge, Spannungsbogen, Wiederholungen und Ermüdung geprüft werden.

### Radio-Track-Länge und Sender

- ACE-Step-Standarddauer im GitHub-Workflow: **240 Sekunden**; zulässiger Bereich 10–600 Sekunden.
- Ziel für den Radio-Katalog: 3:30–4:30 Minuten pro Titel. 5–8 freigegebene Titel pro Sender für den MVP-Ausbau.
- Vier Testprofile: Deep House, Dub Techno, Electronica/Minimal und Late Night Jazz/Nu Jazz.
- Die fünf vorhandenen QA-Musikdateien zuerst anhören und stilistisch zuordnen; Dateinamen allein reichen nicht. Sie bleiben QA bis zur ausdrücklichen Hörfreigabe.
- Radio-Tracks sind vollständige Songs, keine Endlosschleifen. Der Asset-Prozess führt sie deshalb als __track_NEW → _track_QA und überspringt die Loop-Naht-Prüfung. Echte Szenen-/BGM-Loops bleiben __loop_NEW.

### Test-Prompts für vier vollständige Tracks

1. **Deep House, 118 BPM:** Instrumental deep house, warm round analog bass, understated four-on-the-floor kick, shuffled hi-hats, Rhodes chords, subtle evolving pads, late-night urban greenhouse mood, restrained melodic progression, no vocals, no EDM drops.
2. **Dub Techno, 114 BPM:** Instrumental dub techno, deep chord stabs, tape delay feedback, spacious spring reverb, soft analog sub bass, hypnotic minimal percussion, slowly evolving textures, dark blue-hour atmosphere, no vocals.
3. **Electronica, 110 BPM:** Instrumental leftfield electronica, modular synthesizer sequences, organic broken beat, granular textures, warm low end, detailed but restrained sound design, cinematic night-drive mood, no vocals.
4. **Jazz, 92 BPM:** Instrumental late-night nu jazz, intimate Rhodes piano, upright bass, brushed drums, muted trumpet and tenor sax phrases, subtle tape warmth, sophisticated small-club performance, no vocals.

### Laufzeitformat und Speicherbudget

- **Runtime: OGG Vorbis, 44.1 kHz**, entsprechend AUDIO_SPEC.md und dem vorhandenen Flutter-Audio-Bundle.
- Musik in Stereo; aktueller Prozessor nutzt Vorbis VBR Qualität -q:a 5. Das bleibt vorerst der Standard. Ein Hör-/Dateigrößenvergleich mit Qualität 6 ist Teil des Tests, bevor wir den Standard anheben.
- SFX und Geräte-One-Shots bevorzugt Mono; Stereo nur bei räumlich relevanter Ambience.
- WAV/PCM nur als Produktionsmaster, nicht als Runtime-Asset. MP3 aus dem Generator wird als _NEW-Quelle archiviert und vom kanonischen Audio-Prozessor nach OGG _QA konvertiert.
- Bei ungefähr 160 kbit/s benötigt ein vierminütiger Titel überschlägig 4,8 MB. 4 Sender × 8 Titel liegen damit bei rund 154 MB. Der vollständige Katalog darf daher nicht unkontrolliert ins App-Bundle wachsen; MVP startet mit einem kleinen kuratierten Offline-Katalog, spätere Titel können optional nachgeladen werden.
- Gemessener Ist-Bestand (GitHub-Dateigrößen): 40 SFX-QA-OGGs zusammen 0,40 MiB; 5 Musik-QA-OGGs zusammen 34,59 MiB (43,02 MiB `__NEW`-Quellen) bei 2.496 Sekunden / 41:36 Minuten Spielzeit. Runtime-Audioordner enthalten derzeit nur `.gitkeep`, keine freigegebenen Audio-Binaries. Das bestätigt: Musik nicht pauschal in die APK bundeln; nur kuratierte Startauswahl, Rest später optionaler Download.

### Pipeline- und Testverbesserungen

- generate-music.yml hat nun 240 Sekunden als Voreinstellung und prüft die tatsächliche Trackdauer, 44.1 kHz, Stereo und Vorbis-Ausgabe.
- process_audio.py unterstützt track als eigenen Typ. Vollständige Radio-Songs erhalten Musik-Loudness-Normalisierung, aber keine Loop-Grenzenprüfung.
- Die Audio-Prozessor- und Checksum-Tests sind in den Asset-Testworkflow aufgenommen.
- Testartefakt muss Generator-MP3, QA-OGG, assets_meta.json und QA_REPORT.md enthalten. Es gibt keine automatische _OK-Freigabe.
- Die erste echte Radio-Probe wurde am 17.12.2026 über `generate-radio-pack.yml` ausgelöst: zwei Runs (#1 und #2) mit je vier 240-Sekunden-Jobs laufen noch. Die doppelte Auslösung entstand, weil die neue Workflow-Datei zunächst zusätzlich auf `push` reagierte; dieser Trigger wurde entfernt, künftig nur noch manueller Dispatch. Noch keine QA-Artefakte/Tracks als fertig melden; die 30-Sekunden-Previews ersetzen die Abnahme nicht.
