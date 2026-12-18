# Sonniss GDC 2026 – automatisierte Audioquellen-Inventur

**Zweck:** Relevante P0-SFX aus einer einzigen kommerziell nutzbaren Quelle finden, ohne das 7,47-GB-Bundle herunterzuladen.

## Quelle und Lizenz

- Quelle: https://gdc.sonniss.com/
- Offizieller Tracklist: https://docs.google.com/spreadsheets/d/1MkoGwA6FfgNXhye9wLnY0gNLvjEp4H2iYXM1YxMI6Qs/edit
- Lizenz: https://sonniss.com/gdc-bundle-license/
- Lizenzversion am 18.12.2026: Version 2.0, wirksam seit 27.08.2026.
- Kommerzielle Verwendung in fertigen Spielen/Medienprojekten ist gestattet; keine Namensnennung erforderlich.
- Die Lizenz verbietet die Weitergabe/Veröffentlichung der Sounds als eigenständige Soundeffekte, Soundbibliothek, Asset-Pack oder SDK sowie KI-/ML-Training. Die Sounds bleiben Eigentum der jeweiligen Rechteinhaber.

## Wichtige Repository-Einschränkung

Das GrowCrafter-Academy-GitHub-Repository ist öffentlich. Deshalb dürfen Sonniss-Audiodateien **nicht** als Quell-WAV, QA-OGG, öffentliches Action-Artefakt oder Soundbibliothek in diesem Repository veröffentlicht werden. Der neue Workflow veröffentlicht ausschließlich Dateinamen, Paket-/Library-Zuordnung, technische ZIP-Metadaten und Quellen-/Lizenzverweise. Audio-Binaries werden erst dann in einem rechtlich geeigneten, nicht öffentlichen Review-/Build-Kontext verarbeitet. Ein fertiges Spiel darf die integrierten Sounds gemäß Lizenz enthalten.

## Beschaffungsstrategie

1. Tracklist als CSV lesen; Dateinamen, Library, Supplier und Produktseite auswerten.
2. HTTP Range-Unterstützung jedes der fünf offiziellen ZIP-Teile prüfen.
3. Nur ZIP-Central-Directories und Metadaten via HTTP Byte Ranges lesen (remotezip).
4. Einträge anhand der P0-Cues klassifizieren: Zipper, Stoff/Klett, Lüfter, Controller/Relais, Wasser, Schere/Ernte und Dünger.
5. Höchstens vier Kandidaten je Kategorie kuratieren und Duplikate zusammenführen.
6. **Kein Fallback auf vollständigen ZIP-Download.** Wenn ein Server keine Byte Ranges unterstützt, bricht der Lauf mit einer klaren Fehlermeldung ab.
7. Keine Runtime-Promotion und keine _OK-Markierung aus dem Kataloglauf.

## Technische Umsetzung

- Script: tool/assets/sonniss_audio_catalog.py
- Tests: tool/assets/test_sonniss_audio_catalog.py
- Workflow: .github/workflows/audio-index-sonniss-multi-year-v2.yml
- Ergebnis: docs/assets/sonniss_gdc_catalog.json
- Die JSON-Ausgabe enthält explizit downloaded_audio_bytes: 0 und archives_downloaded: 0.

## Freigabeprinzip

Der Katalog priorisiert anhand von Dateinamen und Library-Beschreibungen. Das ersetzt keine Klangprüfung. Die geplante Stichprobe soll nach Einrichtung eines rechtlich geeigneten privaten Review-Wegs wenige repräsentative Beispiele enthalten. Die Stichprobe bestätigt die Klangrichtung, nicht automatisch jede einzelne Aufnahme. Einzelne Sounds benötigen weiterhin technische Prüfung, korrekte Cue-Zuordnung und nachvollziehbare Lizenzprovenienz. Keine automatische Hörfreigabe.


## Ergebnis der ersten Indexierung (18.12.2026)

- Offizielle Tracklist: 347 Einträge; alle fünf ZIP-Central-Directories wurden per HTTP Range erfolgreich indexiert. Der Workflow lief erfolgreich durch; 0 Audio-Bytes und 0 vollständige Archive wurden heruntergeladen.
- Relevante, tatsächlich erkennbare 2026-Einträge: Velcro-Riss/-Druck (InMotionAudio), Scheren-Snips, Sprühflasche, Controller-/Thermometer-Piep und Schalterklick.
- Die 2026-Ausgabe deckt den P0-Bedarf **nicht vollständig** ab: kein passender Zipper-Eintrag, kein echter Lüfterlauf/-Motor-Sound, kein Dünger-Dosier-Sound und kein realistischer Gieß-/Wasserstrahl. Der gelistete Fan-Speed-Dial ist ein Bedienelement, kein Lüftergeräusch; ein Sci-Fi-Liquid-Impact ist kein passender Gießsound.
- Konsequenz: Sonniss bleibt die bevorzugte Einzelquelle, aber das 2026-Bundle allein reicht nicht. Nächster Beschaffungsschritt ist die gleiche Metadaten-/Range-Prüfung auf die offiziellen älteren Sonniss-GDC-Jahrgänge, bevor überhaupt Audio-Binaries angefasst werden.
- Die Matching-Regeln wurden nach dem ersten Lauf enger gefasst, damit Begriffe wie „Fantasy“ nicht als „Fan“ und „Fan Speed Dial“ nicht als Lüfteraufnahme gewertet werden. Der erste Lauf ist deshalb ein erfolgreicher Range-/Tracklist-Proof, nicht die endgültige kuratierte Auswahl.


## Erweiterung auf den 2023-Jahrgang (18.12.2026)

- Der Kataloger wurde auf die offizielle 2023-Tracklist und die 14 zugehörigen ZIP-Teile erweitert (zusätzlich zu 2026 mit fünf ZIP-Teilen). Die 2023-Dateiliste wird von Sonniss auf der offiziellen Archivseite verlinkt.
- Gesamtumfang der Indexierung: 19 ZIP-Central-Directories per HTTP Range; weiterhin null vollständige ZIP-Downloads und null heruntergeladene Audiodaten.
- Ergebnisdatei: docs/assets/sonniss_gdc_catalog.json. Maximal vier Kandidaten pro Kategorie und Jahr, mit Jahresangabe zur eindeutigen Provenienz.
- Workflow und Tests wurden auf Mehrjahresindexierung umgestellt. Die erneute Action-Ausführung ist der nächste technische Nachweis; bis dahin gelten die aktualisierten Matching-Regeln als eingecheckt, nicht als CI-bestätigt.


## Abgrenzung ältere Jahrgänge

- Die 2023-Tracklist ließ sich lesen, aber die offiziellen 2023-ZIP-Server ignorierten HTTP Range (HTTP 200); der offizielle Mirror reagierte innerhalb des 45-Sekunden-Timeouts nicht. Der Prozess hat deshalb korrekt abgebrochen, ohne ein Archiv vollständig herunterzuladen.
- Ältere Jahrgänge werden vorerst nicht in den automatischen Download-/Indexlauf aufgenommen. Der belastbare, wiederholbare Pfad bleibt 2026 mit fünf ZIP-Teilen und nachgewiesenem HTTP-Range-Support.
- Die 2023-Erweiterung wurde zurückgenommen; es gibt keinen Full-Download-Fallback.


## Prüfung Open-Source-Generierung auf GitHub Actions

- MOSS-SoundEffect v2.0 ist ein passender Open-Source-Text-to-SFX-Kandidat unter Apache-2.0; das Modell hat 1,3B Parameter und die offizielle Inferenzanleitung lädt es auf CUDA. Modellkarte: https://huggingface.co/OpenMOSS-Team/MOSS-SoundEffect-v2.0.
- Standard-GitHub-Runner auf öffentlichen Repositories haben CPU/RAM/SSD, aber keine ausgewiesene GPU. GPU-Larger-Runner sind laut GitHub Team-/Enterprise-Cloud-Angebot, nicht der kostenlose Standard-Runner. Deshalb ist MOSS nicht als kostenloser, verlässlicher Standard-Action-Job einsetzbar.
- Die offizielle MOSS-Demo läuft auf ZeroGPU, verlangt aber einen Hugging-Face-Token und verbraucht das Kontingent dieses Tokens. Das ist keine unabhängige, unbegrenzt kostenlose Batch-Pipeline.
- Entscheidung: Keine neue prozedurale Ersatz-Synthese und keine kostenpflichtige Inference. Erst die professionellen Sonniss-Aufnahmen aus dem vorhandenen Bundle gezielt auswählen; nur die dort tatsächlich fehlenden Cue-Familien werden später separat entschieden.


## Finaler 2026-Kataloglauf (18.12.2026)

- Workflow erfolgreich: 347 Tracklist-Einträge gelesen, fünf ZIP-Central-Directories per Range indexiert, 0 Audio-Bytes heruntergeladen, 0 vollständige Archive geladen.
- Nach verschärfter semantischer Filterung: 14 Treffer, 11 kuratierte Metadaten-Kandidaten.
- Abdeckung: Stoff/Klett 4, Controller/Schalter 4, Wasser 2, Schere 1. Nicht abgedeckt: Zipper, echte Lüftergeräusche, Dünger-Dosierung.
- Die Stichproben zur Quellen-/Klangrichtungsprüfung sollen aus Velcro, Scheren-Snips, Wasser aus Flasche/Sprühflasche und Controller-/Power-Button gewählt werden. Das ist eine Quellenstichprobe, keine automatische Freigabe jedes einzelnen Sounds.
- Ergebnis: docs/assets/sonniss_gdc_catalog.json. Der Katalog enthält nur Namen, Paket-/Library-Angaben, CRC32 und Größen; keine Audio-Binaries.


## Statusentscheidung 18.12.2026

Diese Beschaffungsroute ist eingestellt. Der zusätzliche Sonniss-Index-Workflow, sein Selektor und der erzeugte Metadatenkatalog wurden aus dem aktiven Repository entfernt. Grund: Metadaten-Treffer deckten die benötigten P0-Cues nicht ausreichend ab und hätten eine zweite Beschaffungsschiene erzeugt. Die zentrale Pipeline ist `.github/workflows/audio-build-original-mvp-sfx.yml` („AUDIO · Build Original MVP SFX Candidates“). Es werden keine weiteren Audio-Index-Actions angelegt.
