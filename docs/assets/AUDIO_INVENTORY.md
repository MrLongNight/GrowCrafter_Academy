# Audio-Inventur – GrowCrafter Academy

**Stand:** 18.12.2026  
**Geltungsbereich:** ausschließlich Audio, das im MVP-Spielcode tatsächlich ausgelöst wird.

## Verbindlicher MVP-Audio-Umfang

| Cue | Auslöser im Spiel | Quelle / Nutzungsrecht | QA-Auswahl |
|---|---|---|---|
| Holz-Schritt | ausschließlich Treppe im Growshop hinunter zum Seedshop | Kenney Impact Sounds 1.0, CC0-1.0; Original-Lizenzdatei und Datei-Hashes vorhanden | 2 Takes; nur Treppeneinsatz |
| Beton-Schritt | Stadtwege und harte Außenflächen | Kenney Impact Sounds 1.0, CC0-1.0; Original-Lizenzdatei und Datei-Hashes vorhanden | 2 Takes |
| Zelt-Reißverschluss auf/zu | Öffnen und Schließen des Growzelts | Projekt-eigene deterministische Synthese, keine Drittanbieter-Samples | je 2 Varianten |
| UI-Bestätigung | Erfolgreiche Academy-Prüfung | Projekt-eigene deterministische Synthese, keine Drittanbieter-Samples | 1 Take |
| UI-Fehler | Fehlgeschlagene Growshop-/Seedshop-Aktion | Projekt-eigene deterministische Synthese, keine Drittanbieter-Samples | 1 Take |
| Level-up | Academy-Prüfungsergebnis / Level-Fortschritt | Projekt-eigene deterministische Synthese, keine Drittanbieter-Samples | 1 Take |
| Saat pflanzen | Erfolgreiche Pflanzaktion im Growroom | Projekt-eigene deterministische Synthese, keine Drittanbieter-Samples | 1 Take |
| Wasser-Splash | Erfolgreiche Gießaktion im Growroom | Projekt-eigene deterministische Synthese, keine Drittanbieter-Samples | 1 Take |
| Lüfter-Schalter | Erfolgreiche Lüfter-Umschaltung im Growroom | Projekt-eigene deterministische Synthese, keine Drittanbieter-Samples | 1 Take |

## Ausschlüsse

- Nicht im aktuellen MVP-Code ausgelöste Sounds werden entfernt: Glas-/Tür-/Fall-Impacts, Gras-Schritte, zusätzliche unlizenzierte Footsteps, weitere Wasser-/Dünger-/Ernte-/Controller-/Lüfter-Motor-Sounds und Geräte-Loops und generische UI-Varianten.
- Musik, Musik-Kandidaten und Audio-Sample-Kataloge sind Post-MVP und werden aus dem aktiven Game-Audio-Bestand entfernt.
- Jede Datei ohne eindeutigen individuellen Herkunfts-/Lizenznachweis wird gelöscht.
- Es gibt keine Runtime-Audio-Binaries und keine _OK-Freigaben aus diesem Arbeitsschritt.

## Zentrale Erzeugung und Hörprobe

Einzige aktive Generierungspipeline: .github/workflows/audio-build-original-mvp-sfx.yml  
GitHub-Anzeigename: **AUDIO · Build Original MVP SFX Candidates**

Der Workflow erzeugt zehn projekt-eigene SFX (vier Zipper-Varianten, UI-Bestätigung, UI-Fehler, Level-up, Saat pflanzen, Wasser-Splash, Lüfter-Schalter), verarbeitet sie zu QA-OGG, hängt pro Datei Lizenz-/Quellbeleg und SHA-256 an und erstellt eine einzelne kompakte Hörprobe als GitHub-Actions-Artefakt außerhalb des Game-Asset-Baums. Die Hörprobe enthält zusätzlich je einen lizenzierten Kenney-Schritt für Holz und Beton. Holz ist ausschließlich für die Treppe im Growshop zum Seedshop vorgesehen.

Alle Kandidaten bleiben QA; die Hörprobe ist keine Runtime-Freigabe. Der Nutzer prüft nur diese eine zusammengefasste Probe. Nur nach ausdrücklicher Hörfreigabe dürfen ausgewählte Takes später separat technisch geprüft und in Runtime übernommen werden.

## Architektur

- AudioService enthält nur die zehn aktuell verwendeten Cue-Familien.
- Holz-Footsteps (zwei Kenney-CC0-Takes) sind ausschließlich für die Treppe im Growshop zum Seedshop vorgesehen; Beton-Footsteps für Stadtwege und harte Außenflächen.
- Für Innenräume wird Laminat, für den Stadtpark Kies als zusätzliche Footstep-Oberfläche benötigt. Diese beiden Oberflächen sind noch nicht im vorhandenen Kenney-Import enthalten und bleiben bis zur lizenzgeprüften Beschaffung QA-offen.
- Vier unabhängige SFX-Player und Round-Robin bleiben unverändert.
- Musik, Ambience, Voice und weitere nicht implementierte Audioereignisse sind nicht Teil des MVP-Audio-Bestands.
