# AUDIO_SPEC.md – Verbindlicher MVP-Audio-Umfang

**Stand:** 18.12.2026  
**Geltungsbereich:** ausschließlich Audioereignisse, die im aktuellen MVP-Code tatsächlich ausgelöst werden.

Die aktuelle, dateigenaue Übersicht steht in [AUDIO_INVENTORY.md](AUDIO_INVENTORY.md). Nicht im Spielcode ausgelöste Audioideen sind kein MVP-Bestand und werden nicht vorsorglich beschafft oder generiert.

## 1. Aktive MVP-Cues

| Cue | Spiel-Trigger | Quelle |
|---|---|---|
| Holz-Schritt | ausschließlich Treppe im Growshop hinunter zum Seedshop | Kenney Impact Sounds 1.0, CC0-1.0 |
| Beton-Schritt | Stadtwege und harte Außenflächen | Kenney Impact Sounds 1.0, CC0-1.0 |
| Zelt-Reißverschluss öffnen | Growzelt öffnen | Projekt-eigene Synthese |
| Zelt-Reißverschluss schließen | Growzelt schließen | Projekt-eigene Synthese |
| UI-Bestätigung | Erfolgreiche Shop-/Academy-Aktion | Projekt-eigene Synthese |
| UI-Fehler | Fehlgeschlagene Shop-/Growroom-Aktion | Projekt-eigene Synthese |
| Level-up | Erfolgreiches Academy-Prüfungsergebnis | Projekt-eigene Synthese |
| Saat pflanzen | Erfolgreiche Pflanzaktion im Growroom | Projekt-eigene Synthese |
| Wasser-Splash | Erfolgreiche Gießaktion im Growroom | Projekt-eigene Synthese |
| Lüfter-Schalter | Erfolgreiche Lüfter-Umschaltung im Growroom | Projekt-eigene Synthese |

Die Generator-Pipeline erstellt zehn projekt-eigene SFX (vier Zipper-Varianten und sechs Einzel-Cues). Dazu kommen vier ausgewählte Kenney-Footstep-Dateien (je zwei Holz und Beton). Insgesamt sind derzeit 14 Audio-QA-Datensätze vorhanden. Zusätzlich benötigt werden Laminat-Footsteps für Innenräume und Kies-Footsteps für den Stadtpark; diese sind noch nicht beschafft und dürfen nicht durch Holz-Footsteps ersetzt werden.

## 2. Lizenz- und Herkunftsregeln

- Kenney Impact Sounds 1.0: CC0-1.0. Original-Lizenzdatei, Pack-URL, Archiv-Hash, Einzeldatei-Hashes und Zuordnung der vier übernommenen Footsteps sind dokumentiert.
- Projekt-eigene Synthese: GrowCrafter-Academy-Code erzeugt die Audiodaten deterministisch ohne Drittanbieter-Samples. Generator, Lizenztext, Quellen-URL und SHA-256 werden in Manifest und QA-Metadaten dokumentiert.
- Jeder Audio-QA-Datensatz muss eine individuelle, vollständige Provenienz mit Quelle, Creator, Lizenz, Lizenz-URL und SHA-256 haben.
- Ungeklärte Herkunft oder fehlende eindeutige Spielverwendung führt zur Entfernung, nicht zur vorsorglichen Aufnahme.
- Technische QA ist keine Hörfreigabe. Kein _OK und keine Runtime-Promotion ohne ausdrückliche Nutzerfreigabe.

## 3. Zentrale Pipeline und Hörprobe

Einzige aktive Erzeugungs-Action: **AUDIO · Build Original MVP SFX Candidates**  
Workflow: .github/workflows/audio-build-original-mvp-sfx.yml

Der Push auf die relevanten Generator-/Workflow-Dateien startet automatisch:
1. deterministische Erzeugung der zehn aktiven Original-SFX;
2. technische Verarbeitung in QA-OGG mit 44,1 kHz;
3. individuelle Provenienz- und SHA-256-Anreicherung;
4. Erstellung einer einzigen Hörprobe mit zwölf Stichproben (zwei Footsteps, vier Zipper-Varianten und sechs UI-/Growroom-Cues).

Die zusammengefasste Hörprobe wird ausschließlich als GitHub-Actions-Artefakt veröffentlicht und nicht als Game-Asset eingecheckt. Sie enthält kurze Pausen zwischen den Cues, damit der Nutzer nur eine Datei anhören muss.

## 4. Runtime- und Wiedergabearchitektur

- AudioService enthält nur die zehn aktuell ausgelösten Cue-Familien.
- Holz-Footsteps nutzen je zwei Kenney-CC0-Takes ausschließlich für die Treppe im Growshop zum Seedshop.
- Beton-Footsteps nutzen je zwei Kenney-CC0-Takes für Stadtwege und harte Außenflächen.
- Laminat-Footsteps sind für Innenräume und Kies-Footsteps für den Stadtpark vorgesehen; beide Oberflächen benötigen noch lizenzgeprüfte Quellen und eigene QA-Takes.
- Vier unabhängige SFX-Player und die bestehende Round-Robin-Zuteilung bleiben erhalten.
- Der Runtime-Audio-Ordner bleibt leer, bis die Hörfreigabe und anschließende Promotion erfolgen.
- Musik, Radio, Ambience-Loops, Geräte-Motor-Loops und Voice/TTS sind nicht Teil des MVP-Audio-Umfangs. Musik/Radio sind Post-MVP; Voice/TTS folgt erst nach Abschluss des SFX-MVP.

## 5. Ausgeschlossene Altbestände

Nicht benötigte oder nicht eindeutig lizenzierte SFX, Gras-Footsteps, Glas-/Tür-/Fall-Impacts, alte Musikdateien, Sample-Kataloge, Lüfter-Motor-/Loop-Varianten sowie zusätzliche Wasser-, Ernte-, Dünger- und Controller-Sounds wurden aus dem aktiven Audio-Bestand entfernt. Separate Beschaffungs- und Musik-Workflows wurden stillgelegt. Es gibt keine parallelen Audio-Kataloge.
