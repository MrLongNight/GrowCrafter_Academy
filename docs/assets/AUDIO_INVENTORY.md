# Audio-Inventur – GrowCrafter Academy

**Stand:** 18.12.2026  
**Geltungsbereich:** tatsächlich ausgelöste MVP-Cues plus ausdrücklich vorgemerkte Oberflächen für die Welt-Erweiterung.

## 1. Verbindlicher Audio-Bedarf

### Bewegung / Footsteps

| Oberfläche | Einsatz | Status | Bedarf |
|---|---|---|---|
| Holz | ausschließlich Treppe im Growshop hinunter zum Seedshop | vorhanden, QA-only | 2 abwechslungsreiche Takes |
| Beton | Stadtwege und harte Außenflächen | vorhanden, QA-only | 2 abwechslungsreiche Takes |
| Laminat | Innenräume mit Laminatboden | vorgemerkt, noch nicht vorhanden | 2 Takes |
| Kies | Wege im Stadtpark (S08) | vorgemerkt, noch nicht vorhanden | 2 Takes |

Footsteps werden als wiederholbare Schritt-Einzelereignisse erstellt. Pro Oberfläche mindestens zwei unterschiedliche Takes; Variation durch wechselnde Auswahl und später leicht variierte Wiedergabegeschwindigkeit/Lautstärke. Kein Holz-Fallback für Laminat oder Kies.

### Interaktionen / Growroom

| Soundfamilie | Spielauslöser | Varianten | Status |
|---|---|---:|---|
| Growzelt-Reißverschluss öffnen | Zelt öffnen | kurz + lang | projekt-eigene Synthese, QA-only |
| Growzelt-Reißverschluss schließen | Zelt schließen | kurz + lang | projekt-eigene Synthese, QA-only |
| Saat pflanzen | erfolgreiche Pflanzaktion | 1 | projekt-eigene Synthese, QA-only |
| Wasser-Splash | erfolgreiche Gießaktion | 1 | projekt-eigene Synthese, QA-only |
| Lüfter-Schalter | Lüfter ein-/ausschalten | 1 gemeinsamer Schalter-Cue | projekt-eigene Synthese, QA-only |

### UI / Fortschritt

| Soundfamilie | Spielauslöser | Varianten | Status |
|---|---|---:|---|
| UI-Bestätigung | erfolgreiche Shop-/Academy-Aktion | 1 | projekt-eigene Synthese, QA-only |
| UI-Fehler | fehlgeschlagene Shop-/Growroom-Aktion | 1 | projekt-eigene Synthese, QA-only |
| Level-up | erfolgreiches Academy-Prüfungsergebnis / Level-Fortschritt | 1 | projekt-eigene Synthese, QA-only |

## 2. Umfang und Priorität

- **Aktuell erzeugt:** 10 Original-SFX (4 Zipper-Varianten + 6 Einzel-Cues).
- **Aktuell importiert:** 4 Kenney-Footsteps (2 Holz + 2 Beton).
- **Aktueller QA-Bestand:** 14 Datensätze.
- **Nach Ergänzung der Welt-Oberflächen:** 8 Footstep-Datensätze insgesamt (je 2 für Holz, Beton, Laminat und Kies; zusammen mit 10 Original-SFX dann 18 Audio-QA-Datensätze), sofern die neuen Oberflächen in den jeweiligen Szenen tatsächlich ausgelöst werden.
- Laminat und Kies sind Bedarf, aber noch keine vorhandenen oder freigegebenen Dateien.

## 3. Externe Quellenrecherche

Die geprüften Freesound-Kandidaten, direkten Originalseiten-Links, Creator-Angaben und recherchierten Lizenzhinweise stehen zentral in [`FREESOUND_SOURCES.md`](FREESOUND_SOURCES.md). Das Register unterscheidet ausdrücklich zwischen recherchierten Kandidaten und tatsächlich importierten Dateien. Vor jedem Import sind Lizenz und Download erneut auf der Originalseite zu prüfen; CC BY benötigt vollständige Attribution, CC BY-NC ist ausgeschlossen. Derzeit sind die Freesound-Kandidaten noch nicht als heruntergeladene Repository-Assets zu zählen.

## 4. Bewusste Ausschlüsse

- Keine Gras-Footsteps, weil kein eigener relevanter Spielbereich definiert ist.
- Keine separaten Tür-, Glas-, Fall-, Ernte-, Dünger-, Controller- oder generischen Geräte-Cues ohne konkreten MVP-Trigger.
- Kein Lüftermotor-Loop: der aktuelle MVP-Trigger ist der Schalter, nicht ein dauerhaft laufender Lüfterton.
- Keine Musik, Radio, Voice/TTS oder generischen Ambience-Loops im MVP-Audio-Bestand.
- Keine Soundvarianten nur um die Inventarliste zu füllen.

## 5. Erzeugung und Hörprobe

Einzige aktive Pipeline: `.github/workflows/audio-build-original-mvp-sfx.yml`  
GitHub-Anzeigename: **AUDIO · Build Original MVP SFX Candidates**

Die Pipeline erzeugt die zehn projekt-eigenen SFX, verarbeitet sie zu QA-OGG, dokumentiert pro Datei Quelle/Lizenz/SHA-256 und veröffentlicht eine einzige kompakte Hörprobe als Actions-Artefakt außerhalb des Runtime-Asset-Baums. Die Probe enthält aktuell die zwei vorhandenen Footstep-Oberflächen (Holz und Beton), vier Zipper-Varianten und sechs Growroom-/UI-Cues.

Alle Kandidaten bleiben QA. Keine Datei erhält `_OK`; keine Runtime-Promotion ohne ausdrückliche Hörfreigabe des Nutzers.

## 6. Architektur und Qualitätsregeln

- Vier unabhängige SFX-Player und die bestehende Round-Robin-Zuteilung bleiben erhalten.
- Mono, 44,1 kHz, OGG/Vorbis für die aktuellen One-Shot-QA-Dateien.
- Generatoren müssen deterministisch sein: gleicher Seed + gleiche Version = identische Quelldatei.
- Foley wird aus mehreren physikalisch plausiblen Schichten aufgebaut (Transient, Materialgeräusch, Resonanz/Abklingen), nicht aus einem einzelnen Dauerton.
- Jede Familie erhält passende Hüllkurve, Frequenzverteilung und Dauer; keine pauschale Einheits-Hüllkurve.
- Technische QA prüft Dauer, Stille, Peak/Headroom, Hashes und Regressionen. One-Shots werden RMS-basiert auf -22 dBFS ausgesteuert, mit maximal +18 dB Verstärkung und -3 dBFS Peak-Ceiling; das verhindert, dass sehr kurze Klick-Transienten im Verhältnis zu längeren Foley-Cues überbetont werden.
- Die CI führt Generator- und Audio-Prozessor-Regressionstests gemeinsam aus. Hörfreigabe bleibt ausschließlich beim Nutzer.
- Laminat- und Kies-Footsteps benötigen eigene lizenzgeprüfte Quellen oder eigenständige Foley-Generierung plus eigene QA-Takes; sie dürfen nicht durch Holz ersetzt werden.
