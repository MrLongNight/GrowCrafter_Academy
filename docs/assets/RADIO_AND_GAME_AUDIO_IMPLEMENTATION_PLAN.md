# Radio & Game-Audio Implementation Plan

**Stand:** 17.12.2026  
**Bestandsbasis:** AUDIO_INVENTORY.md und AUDIO_SPEC.md.  
**Scope:** ausschließlich Game-Audio. Podcasts, Weedify, Lern-Audios und TTS-Lerninhalte bleiben getrennt.

## 1. Zielbild

Ein Radio-System nach dem Prinzip klassischer Open-World-Radios: mehrere klar profilierte Sender, eigene Musikrotationen, Sender-Identität, Jingles/Übergänge und eine zentrale Musikbibliothek. Musik darf nicht als Szenen-Ambience missbraucht werden. Spielgeräusche, Geräteklänge und Ambience bleiben eigenständige Audio-Klassen mit separater Lautstärke und Priorität.

### Vorgeschlagene Startsender

| Sender-ID | Profil | Zieltempo | Inhalt |
|---|---|---:|---|
| GCR_DEEP | Deep House / Organic Deep | 115–122 BPM | warme Basslines, tiefe Grooves, luftige Pads, zurückhaltende Hooks |
| GCR_DUB | Dub Techno | 108–120 BPM | tiefe Chords, Tape-/Dub-Delay, lange Hallräume, hypnotische Sequenzen |
| GCR_ELECTRO | Electronica / Minimal / Leftfield | 100–124 BPM | modulare Synths, gebrochene Grooves, Texturen, zurückhaltende Club-Energie |
| GCR_JAZZ | Late Night Jazz / Nu Jazz / Jazz Fusion | 75–125 BPM | E-Piano, Kontrabass, Besen/Brushes, Saxophon oder gedämpfte Trompete; instrumental |

Die fünf vorhandenen QA-Tracks werden zuerst abgehört und den Sendern nur dann zugeordnet, wenn sie stilistisch passen:
- growcrafter_blue_hour_loop
- growcrafter_deep_dub_loop
- growcrafter_glass_garden_loop
- growcrafter_night_shift_loop
- growcrafter_soft_circuit_loop

Keiner dieser Titel gilt aktuell als Runtime-freigegeben: alle fünf stehen laut Inventur auf QA. Jazz ist im nachgewiesenen Bestand noch nicht abgedeckt und benötigt eigene Titel.

## 2. Musikproduktion und Laufzeiten

- Radio-Titel als vollständige Tracks generieren: Standardziel **3:30–4:30 Minuten**, ACE-Step kann je nach Konfiguration bis 10 Minuten erzeugen.
- Für den ersten Hör-/Integrationsbatch 4 Tracks (je ein Sender) mit **240 Sekunden** anlegen. Danach je Sender mindestens 5–8 freigegebene Titel als Rotation aufbauen.
- Keine 30-Sekunden-Clips als Radio-Titel verwenden. Kurze Loops bleiben nur für Menü-/Szenen-BGM oder gezielte Gameplay-Motive.
- Instrumentale Tracks bevorzugen; keine Stimmen-/Voice-Samples für Radio einplanen.
- Für Loop-BGM getrennte kurze Loop-Edits erstellen, nicht den kompletten Radio-Master endlos wiederholen.
- Übergänge: 4–8 Sekunden Crossfade, optional Sender-Jingle/ID; Titel nicht abrupt abschneiden.
- Tracks mit ähnlicher Tonart/BPM gruppieren, wenn Beatmatching-artige Übergänge gewünscht sind. Für MVP reicht ein sauberer Crossfade ohne DJ-Mixer-Simulation.

### Beispiel-Prompts für den ersten Testbatch

1. **Deep House:** Instrumental deep house, 118 BPM, warm round analog bass, understated four-on-the-floor kick, shuffled hi-hats, Rhodes chords, subtle evolving pads, late-night urban greenhouse mood, restrained melodic progression, no vocals, no EDM drops.
2. **Dub Techno:** Instrumental dub techno, 114 BPM, deep chord stabs, tape delay feedback, spacious spring reverb, soft analog sub bass, hypnotic minimal percussion, slow evolving textures, dark blue-hour atmosphere, no vocals.
3. **Electronica:** Instrumental leftfield electronica, 110 BPM, modular synthesizer sequences, organic broken beat, granular textures, warm low end, detailed but restrained sound design, cinematic night-drive mood, no vocals.
4. **Jazz:** Instrumental late-night nu jazz, 92 BPM, intimate Rhodes piano, upright bass, brushed drums, muted trumpet and tenor sax phrases, subtle tape warmth, sophisticated small-club performance, no vocals.

## 3. Audioformat und Speicherbudget

**Runtime-Masterformat: OGG Vorbis, 44.1 kHz.** Das entspricht der bestehenden Audio-Spezifikation und dem vorhandenen QA-/Runtime-Prozess.

- Musik: Stereo, Vorbis VBR Qualität 5 als Startwert (der aktuelle Processor nutzt bereits -q:a 5). Hörvergleich gegen Qualität 6 durchführen, bevor der Standard geändert wird.
- Ambience/Geräte-Loops: Stereo nur wenn räumlich nötig, sonst Mono; Qualität 4–5.
- SFX-One-Shots: Mono, Qualität 4–5; Transienten und Verständlichkeit sind wichtiger als Stereo-Breite.
- WAV/PCM nur als Produktionsmaster, nicht in den Flutter-Runtime-Bundle aufnehmen.
- MP3 nur als Generator-Quellformat akzeptieren; nach Verarbeitung bleibt OGG der Runtime-Codec.

Grobe Größenplanung bei 160 kbit/s Stereo:
- 3 Minuten: ca. 3.6 MB
- 4 Minuten: ca. 4.8 MB
- 5 Minuten: ca. 6.0 MB
- 8 Titel je Sender × 4 Sender bei 4 Minuten: ca. 154 MB als Bundle-Summe.

Deshalb: Radio-Katalog nicht unkontrolliert ins App-Bundle aufnehmen. MVP kann einen kleinen kuratierten Offline-Katalog enthalten; weitere Titel später optional nachladen. Speicherbudget und Offline-Anforderung sind vor Release festzulegen. OGG ist VBR; tatsächliche Größen hängen vom Material ab.

## 4. Radio-Runtime-Architektur

1. RadioStation: ID, Anzeigename, Beschreibung, Genre, Senderfarbe/Artwork, Playlist-ID, Jingle-ID.
2. RadioTrack: ID, Asset-Pfad/Remote-Cache-Key, Dauer, BPM, Tonart, Energie, Tags, Lizenz-/Quellnachweis, Freigabestatus.
3. RadioPlaylist: geordnete/gewichtete Track-IDs, No-Repeat-Fenster, optionale Tageszeit-/Szenenfilter.
4. RadioService: Sender wechseln, Play/Pause, Lautstärke, Track-Ende, Crossfade, persistierter letzter Sender.
5. Audio-Busse: Master, Music/Radio, SFX, Equipment, Ambience; separate Lautstärke und Mute.
6. Radio läuft als eigener Musikkanal und wird bei Szenenwechseln nicht versehentlich neu gestartet.
7. Kein echtes Live-Radio/Internetstreaming für MVP. Erst lokale OGG-Dateien und stabile Offline-Wiedergabe; Streaming/Download-on-demand später.

## 5. Game-Sounds – Umsetzung nach Inventur

### P0 – zuerst

- Zelt-Reißverschluss: kurz/lang öffnen und schließen, 2–3 Takes.
- Zeltstoff/Klett: Rascheln, Peel/Attach.
- Clip-Umluftventilator und Rohr-Abluftventilator als zwei eigenständige Klangfamilien: Start, Low, Mid, High, Stop und Übergänge.
- Grow-Controller: Button, Drehregler-Rasten, Confirm/Warning-Beep, Relais.
- Gießen: vorhandenes langes water_pour in kurze triggerbare Segmente zerlegen; Start/Stop, Wasser auf Erde, Tropfen ergänzen.
- Vorhandene 15 Schritt-Takes prüfen; fehlende Fliese/Kies nur bei Bedarf ergänzen.

### P1 – Atmosphäre und Interaktionen

- Sprühflasche, Erde/Topf, Düngerflasche, Schere, Glasdeckel.
- Growshop: Türglocke, Kasse/Schublade, dezentes Roomtone.
- Wohn-/Schlafzimmer und Growzelt: leise Tag-/Nacht-Roomtones, Gerätebett.
- Stadt/Park: leise Luft-/Blätter-Beds; Auto, Vogel, Fahrradklingel, Hund nur als seltene One-Shots mit Cooldown und No-Repeat.

### Bestehende 40 SFX + 5 Musikdateien

Alle 45 Kandidaten bleiben zunächst QA. Zuerst automatisierte Integritätsprüfung, SHA-256-/Lizenzprüfung und technische QA; anschließend Hörfreigabe auf Smartphone und Kopfhörer. Nur manuell freigegebene _OK-Dateien dürfen in game_assets/runtime/audio/ gelangen.

## 6. Workflow-/Pipeline-Verbesserungen

- ACE-Step-Workflow: 240 Sekunden als Standard, bis 600 Sekunden zulassen; nicht länger auf 30 Sekunden voreinstellen.
- Generator-MP3 als *_NEW.mp3 ablegen und anschließend zwingend mit tool/assets/process_audio.py in OGG-Vorbis-_QA überführen.
- Testartefakt enthält Quell-MP3, QA-OGG, assets_meta.json und QA_REPORT.md; keine automatische _OK-Freigabe.
- Station/Genre, Prompt, Seed, Dauer, Modell-/Lizenzversion und SHA-256 in Metadaten protokollieren.
- Zusätzliche automatische Checks: decodierbar, tatsächliche Dauer, Stereo, 44.1 kHz, Peak/Loudness, Dateigröße, Loop-Naht nur für echte Loops.
- Für Radio-Titel keine Loop-Grenzenprüfung erzwingen; vollständige Songs sind nicht zwingend nahtlos loopbar.
- Pipeline-Tests um MP3-Input, lange Musikstücke, QA-Metadaten und Fehlerfälle erweitern.
- Vor Runtime-Promotion strikter Manifest-/Checksum-Abgleich; keine QA-Datei ins Bundle.

## 7. Umsetzungsreihenfolge

| Phase | Ergebnis | Abnahmekriterium |
|---|---|---|
| A – Bestand sichern | 45 Kandidaten inventarisiert und verifiziert | Hashes, Metadaten, QA-Status vollständig |
| B – Format-/Workflow-Probe | 4 × 240-s-Genrebeispiele, MP3-Quelle + OGG-QA | hörbar, korrekte Dauer, 44.1 kHz Stereo, Größenvergleich q5/q6 |
| C – Radio MVP Datenmodell | 4 Sender, Playlist-/Track-Metadaten | Senderwechsel und Track-Ende funktionieren |
| D – AudioService | getrennte Busse, Crossfade, No-Repeat | Szenenwechsel stabil, SFX ducking Radio |
| E – P0 SFX | Zelt, Lüfter, Controller, Wasser | jede Aktion hat eindeutigen Cue und passende Takes |
| F – P1 Ambience/SFX | Roomtones und Szenen-One-Shots | dezente Mischung, Cooldowns |
| G – Content-Ausbau | 5–8 Tracks je Sender | keine auffälligen Wiederholungen, Musikfreigabe dokumentiert |
| H – Runtime-Freigabe | nur _OK OGGs | Manifest, pubspec und Checksums konsistent |

## 8. Testlauf-Status

Der ACE-Step-Workflow ist auf vollständige 240-Sekunden-Tracks und den bestehenden OGG-QA-Prozessor ausgerichtet. Ein tatsächlicher GitHub-Workflow-Dispatch kann über die in dieser Verbindung verfügbaren GitHub-Aktionen derzeit nicht ausgelöst werden; deshalb werden keine generierten Audiodateien oder erfolgreichen Generierungsläufe behauptet. Die vier Genre-Prompts oben sind die reproduzierbare Testmatrix für den ersten Runner-Lauf.
