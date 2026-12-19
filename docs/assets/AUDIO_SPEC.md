# AUDIO_SPEC.md – Verbindlicher MVP-Audio-Umfang

**Stand:** 18.12.2026  
**Szenen-Bildsequenz-Audit:** [AUDIO_SCENE_SEQUENCE_AUDIT.md](AUDIO_SCENE_SEQUENCE_AUDIT.md)  
**Vorläufige Cue-Liste:** [AUDIO_REQUIREMENTS_MASTER.md](AUDIO_REQUIREMENTS_MASTER.md)  
**Dateigenauer QA-Bestand:** [AUDIO_INVENTORY.md](AUDIO_INVENTORY.md)

## 1. Audio-Bedarf

### Footsteps
- **Holz:** ausschließlich Treppe im Growshop hinunter zum Seedshop; 2 Takes.
- **Beton:** Stadtwege und harte Außenflächen; 2 Takes.
- **Laminat:** Innenräume mit Laminatboden; 2 Takes, noch zu beschaffen/erzeugen.
- **Kies:** Stadtparkwege (S08); 2 Takes, noch zu beschaffen/erzeugen.

Laminat und Kies sind vorgemerkte Welt-Oberflächen und werden erst in die Runtime aufgenommen, wenn Szene/Trigger und QA-Dateien existieren. Holz ist kein Ersatzmaterial.

### Growroom und UI
- Zelt-Reißverschluss öffnen/schließen, jeweils kurz/lang.
- Saat pflanzen, Wasser-Splash und Lüfter-Schalter.
- UI-Bestätigung, UI-Fehler und Level-up.

Der aktuelle technische Bestand umfasst 10 projekt-eigene Original-SFX und 4 Kenney-CC0-Footsteps = 14 QA-Datensätze. Die frühere 18-Dateien-Zahl war nur eine Teilrechnung aus 10 Original-SFX und 8 Footstep-Dateien. Sie ist ausdrücklich **nicht** der vollständige Spiel-Audio-Sollbestand. Die vollständige Liste wird aus den realen Szenen-Bildsequenzen abgeleitet. `AUDIO_SCENE_SEQUENCE_AUDIT.md` enthält die geprüften Sequenzen und die Zuordnung zu SFX, Loops, Voice/Media oder stumm. Die finale Dateizahl wird erst nach Zusammenführung gemeinsamer Cue-Familien und Take-Anzahlen festgeschrieben.

## 2. Erzeugungsprinzipien

Die Synthese bleibt projekt-eigen, deterministisch und ohne Drittanbieter-Samples. Foley-Generatoren kombinieren gezielt:
- **Transient:** kurzer Kontakt/Anschlag mit kontrolliertem Attack und Decay.
- **Materialbett:** gefiltertes, zeitlich geformtes Rauschen für Stoff, Erde, Wasser oder mechanische Reibung.
- **Resonanz:** wenige gedämpfte Teilkomponenten statt eines dominanten Dauertons.
- **Mikrovariation:** deterministische Ereignispositionen, Pegel und Filterbereiche über Seed.
- **Kontext:** Dauer und Frequenzbild richten sich nach dem konkreten Spielereignis.

Kein künstlicher Ton-Sweep als Ersatz für mechanisches, flüssiges oder körniges Foley. Tonale UI-Cues sind zulässig, wenn sie als bewusstes Interface-Signal erkennbar sind.

## 3. Technische Verarbeitung und QA

- Ausgabeformat: mono, 44,1 kHz, OGG/Vorbis.
- Quelle: deterministische WAV-Dateien mit individuellen SHA-256-Hashes.
- Prozessierung: Stille trimmen, Pegel/Headroom kontrollieren, dekodierte Ausgabe prüfen und QA-Metadaten dokumentieren.
- One-Shots werden nach Stille-Trim anhand des gemessenen mittleren Pegels auf einen RMS-Zielwert von -22 dBFS ausgesteuert; die Verstärkung ist auf +18 dB begrenzt und zusätzlich durch eine -3 dBFS-Peak-Obergrenze limitiert. So bleiben leise Materialkörper hörbar, ohne Transienten zu übersteuern.
- Der Prozessor protokolliert Quell-Peak, mittleren Pegel und angewendete Verstärkung; die Processor-Version wird im Hash-Ledger berücksichtigt, damit geänderte Pegelregeln die QA-Dateien neu erzeugen.
- Technische Regressionen prüfen Determinismus, Nicht-Stille, Dauer, Signalpegel und Unterschiede zwischen Varianten.
- Ein technischer Test ersetzt niemals die Hörprüfung.
- Jede Datei bleibt `QA`; kein `_OK` und keine Runtime-Promotion ohne ausdrückliche Nutzerfreigabe.

## 4. Offizielle technische Referenzen

Die aktuelle Implementierung nutzt SciPy und FFmpeg. Die Optimierung orientiert sich an deren offiziellen Dokumentationen:
- SciPy empfiehlt Second-Order Sections (SOS) für numerisch robuste IIR-Filter; siehe [butter](https://docs.scipy.org/doc/scipy/reference/generated/scipy.signal.butter.html) und [sosfilt](https://docs.scipy.org/doc/scipy/reference/generated/scipy.signal.sosfilt.html).
- `sosfiltfilt` filtert vorwärts/rückwärts und vermeidet Phasenverschiebung; für zeitkritische Transienten bleibt die Wahl des Filterverfahrens bewusst cue-spezifisch: [SciPy sosfiltfilt](https://docs.scipy.org/doc/scipy/reference/generated/scipy.signal.sosfiltfilt.html).
- FFmpeg `loudnorm` implementiert EBU R128 Loudness-Normalisierung und True-Peak-Begrenzung. Das ist für geeignete längere Inhalte sinnvoll, aber kein pauschales Lautheitsziel für kurze Foley-One-Shots: [FFmpeg Filters](https://ffmpeg.org/ffmpeg-filters.html#loudnorm).

## 5. Runtime und Lizenz

- AudioService, vier unabhängige SFX-Player und Round-Robin bleiben erhalten.
- Kenney Impact Sounds 1.0 wird mit CC0-1.0 und dokumentierten Einzeldatei-Hashes geführt.
- Eigene Synthese: Generatorversion, Lizenztext, Quelle und SHA-256 werden pro QA-Datei dokumentiert.
- Runtime-Audio bleibt leer, bis Hörfreigabe und separate Promotion erfolgen.
- Szenen-Ambiences gehören zum vollständigen Spiel-Audio-Soll und sind in `AUDIO_REQUIREMENTS_MASTER.md` aufgeführt. Musik/Radio und Voice/TTS werden als getrennte Medienbestände geführt.

## 6. Aktive Pipeline

Einzige aktive Action: **AUDIO · Build Original MVP SFX Candidates**  
Workflow: `.github/workflows/audio-build-original-mvp-sfx.yml`

Push auf Generator-/Test-/Workflow-Dateien startet automatisch die Kandidatenerzeugung, Verarbeitung, Provenienzprüfung, Regressionstests und Veröffentlichung einer einzigen kompakten Hörprobe als Actions-Artefakt.
