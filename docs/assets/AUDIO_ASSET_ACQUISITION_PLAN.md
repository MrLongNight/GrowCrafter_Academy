# AUDIO-02 — Beschaffungsplan für fehlende P0-Cue-Familien

**Stand:** 26.12.2026  
**Status:** Beschaffung vorbereitet; noch keine neuen Audiodateien importiert oder QA-freigegeben.

## Ausgangslage

Die aktuelle `AUDIO_NEEDS_MATRIX.md` enthält **51 P0-MVP-Zeilen mit Bestand `fehlt`**. Das sind Cue-Einträge, nicht zwingend 51 getrennte Dateien: gemeinsame, passend aufgenommene Familien (z. B. Lüfter, Stadtbett, Fußschritte) dürfen mehrere Szenen bedienen, sofern Perspektive, Material und Zustand wirklich passen.

| Typ | Fehlende P0-Cues |
|---|---:|
| Ambience | 17 |
| One-shot / Foley (`sfx`) | 17 |
| Geräte-/Verkehrsloops | 12 |
| UI | 5 |
| **Gesamt** | **51** |

Die vollständigen IDs stehen in Abschnitt 3. Die Matrix bleibt unverändert; eine Namens-/Kategorienähnlichkeit ist kein bestätigter Treffer.

## Beschaffungsreihenfolge

### 1. CC0: Kaino SFX Library

Quelle: https://kaino.dev/library/sfx

Die Bibliothek weist CC0 1.0, kommerzielle Nutzung ohne Credit, WAV-Download und 1.397 Sounds in 21 Kategorien aus. Relevante Suchbereiche für diesen Bedarf sind Ambience beds, Footsteps and movement, Household and office, Nature and weather, Vehicles and machines, Creatures, Impacts und Interface.

**Einsatz:** zuerst konkrete Kandidaten für Stadt-/Natur-/Innenraum-Ambiences, Geräte-/Maschinenbetten, Verkehr, Tierlaute, UI und einzelne Foley-Ereignisse suchen. Die 8-Sekunden-Ambience-Beispiele sind nicht automatisch nahtlose Loops; Loop-Naht und Klangperspektive müssen separat geprüft werden.

### 2. CC0: BVKER Footsteps Foley Library

Quelle: https://bvker.com/foley-sound-effects/

Der Anbieter beschreibt 700+ WAV-Dateien und CC0. Genannte Inhalte umfassen u. a. Footsteps, Waldaufnahmen, Wasser, Türen, Knocks, Clicks und Foley.

**Einsatz:** bevorzugt für natürliche Foley-/Field-Recording-Lücken (Schritte, Wasser, Türen, Materialkontakt, Naturbett). Die Bibliothek ist kein pauschaler Treffer für alle benötigten Oberflächen oder Aktionen; Originalarchiv und enthaltene Lizenzdatei vor Auswahl sichern.

### 3. CC BY 4.0: Vinish.dev — gezielte Ergänzung

Quelle: https://vinish.dev/free-sound-effects

Der Anbieter nennt WAV 48 kHz/16-bit, Download ohne Login, kommerzielle Nutzung und CC BY 4.0. Die Sounds werden laut Anbieter synthetisch per Code erzeugt. Erforderliche Bibliotheks-Attribution:

`Sound effects by vinish.dev (https://vinish.dev/free-sound-effects), CC BY 4.0`

**Einsatz:** elektronische UI-/Alarm-Cues und eindeutig synthetische Maschinen-/Digital-Cues, wenn ein passender CC0-Treffer fehlt. Nicht als Ersatz für realistische Stadt-, Tier-, Foley- oder Naturaufnahmen ausgeben.

### 4. Freesound: Einzeldateien nur mit Originalzugriff

Bestehende Kandidaten und Lizenzhinweise bleiben in `FREESOUND_SOURCES.md`. Vor Import sind Soundseite, Lizenz, Urheber und Originaldownload pro Datei erneut zu prüfen. Ein Preview ersetzt keine Originaldatei; CC0-Suchergebnis allein ist keine Downloadfreigabe. Login-/OAuth-Abhängigkeit bleibt bestehen.

## Cue-Backlog — fehlende P0-Einträge

### Ambience (17)

- `s01.ambience.day` — Growshop tagsüber
- `s02.ambience.cleanroom` — Seedshop/Reinraum
- `s03.ambience.livingroom` — Wohnzimmer
- `s03.traffic.window` — stark gedämpfte Straße hinter Fenster
- `s04.ambience.bedroom` — Schlafzimmer/Fensterhof
- `s04.ambience.tent` — Growzelt-Innenraum
- `s05.ambience.day` — Wohnstraße Tag/Abend/Nacht
- `s05.ambience.weather` — Regen/Schnee und nasse Fahrbahn
- `s06.ambience.day` — Einkaufsstraße
- `s06.ambience.weather` — Regen/Schnee und Straße
- `s07.ambience.balcony` — Balkon/Außenraum
- `s08.ambience.day` — Stadtpark Tag
- `s08.ambience.night` — Stadtpark Nacht
- `s09.ambience.warehouse` — Job-Lager
- `s10.ambience.disposal` — Entsorgungsbereich
- `city.ambience.day` — Stadtgrundbett Tag
- `city.ambience.night` — Stadtgrundbett Nacht

### One-shot / Foley (17)

- `s01.traffic.passby` — Auto/Transporter/Lastenrad
- `s01.traffic.scooter` — Motorroller-Pass-by
- `s01.pedestrian.foley` — Passanten, Leine, Pflanzenwagen
- `s04.feed` — Flasche/Dosieren/Düngen
- `s05.traffic.car` — Kombi-Pass-by
- `s05.bike` — Fahrrad-Pass-by
- `s05.jogger` — Lauf-Footsteps
- `s05.bin` — Metall-Mülleimerdeckel
- `s05.dog` — Hund erschrickt/bellt
- `s06.bus` — Elektrobus-Pass-by/Halt
- `s06.bike` — Fahrradkurier
- `s06.pedestrians` — Passanten und Papiertüten
- `s06.slip` — Ausrutschen/Recover
- `s08.buddy.foley` — Schritte/Stoff/Übergabe
- `s08.handover` — Papier/Gegenstand/Münze
- `s10.disposal.container` — Einwerfen/Behälterdeckel
- `global.footstep.gravel` — Kies-Footsteps

### Geräte-/Verkehrsloops (12)

- `s01.dwc.loop` — DWC-Blubbern/Pumpe
- `s01.fan.loop` — Clip-Ventilator
- `s01.humidifier.loop` — Luftbefeuchter
- `s02.fan.loop` — Clip-Fan
- `s02.humidifier.loop` — Luftbefeuchter
- `s02.aerocloner.loop` — Aero-Kloner-Blubbern
- `s03.robot.motor` — Saugroboter
- `s03.fan.loop` — Decken-/Tischventilator
- `s03.humidifier.loop` — Luftbefeuchter
- `s04.tent.fan.loop` — Zelt-Umluft
- `s04.equipment.loop` — Zuluft/Abluft/Pumpe/Luftbefeuchter
- `city.traffic` — Stadtverkehr/Fußgänger/Rad-Loops

### UI (5)

- `s08.stealth` — Stealth-/Risiko-Statuswechsel
- `city.map.navigation` — Pin/POI/Reise/gesperrtes Ziel
- `global.ui.panel` — Panel/Sheet/Dialog öffnen/schließen
- `global.alarm.warning` — Warnstatuswechsel
- `global.alarm.critical` — kritischer Alarmstatuswechsel

## Verarbeitungs- und Freigaberegeln

1. **Nur Originaldateien** übernehmen; pro Datei Quelle, Titel, Urheber, exakte URL, Lizenz/Version, Abrufdatum, Originalformat, Sample-Rate, Bit-Tiefe, Kanäle, Dauer, Dateigröße und SHA-256 dokumentieren.
2. CC0 zuerst. CC BY nur mit vollständiger Attribution im Provenienzregister und später im Spiel-Credits-/About-Bereich.
3. Konkrete Aktion, Material, Perspektive und Loop-Naht anhören. Metadaten/Dateinamen sind keine Klangprüfung.
4. Keine falschen Oberflächen-/Aktionszuordnungen, keine duplizierten oder rückwärts abgespielten Takes, keine künstliche Mehrfachzählung eines einzelnen One-shots.
5. Nur tatsächlich passende Dateien importieren und gezielt technisch QA-verarbeiten. QA ist keine Nutzer-Hörfreigabe und keine Runtime-Freigabe.
6. Hörproben je Szene/Kategorie bündeln; nicht viele Einzeldateien bereitstellen.

## Workflow-Kompatibilität / offene Technik

`.github/workflows/audio-qa-review-mix.yml` akzeptiert aktuell nur `kind=oneshot` und WAV-Dateien aus dem vorhandenen `free-sfx-library`-Archiv. Es kann deshalb **nicht** direkt die hier benötigten Ambience- und Loop-Dateien oder externe Quellen verarbeiten. Vor der ersten externen Beschaffungsrunde muss der Workflow um einen sicheren, explizit kuratierten Importpfad erweitert werden oder die externen Originale müssen kontrolliert in den vorhandenen QA-Prozess übernommen werden. Keine externen Dateien in das bestehende Archiv kopieren und keine Matrix-Cue-Status ohne QA-Ergebnis ändern.

**Aktueller Stand:** Recherche-Shortlist und 51-Cue-Backlog dokumentiert. In diesem Schritt wurden keine Audiodateien heruntergeladen, abgespielt, konvertiert oder in Runtime übernommen. Es existieren daher noch keine neuen QA-OGGs oder Sammel-Hörproben.
