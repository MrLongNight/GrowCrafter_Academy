# AUDIO-02-A02 – Quellen-/Runner-Vorauswahl (KO-Gate)

**Stand:** 18.12.2026  
**Branch:** `main`  
**Status:** DESK-RESEARCH ONLY – kein Anbieter erfüllt derzeit nachweislich alle KO-Kriterien.  
**Wichtig:** Es wurden in diesem Prüfschritt keine Downloads, Audio-Previews, Runner-Tests, Registrierungen oder Produktionen ausgeführt.

## 1. Verbindliche Entscheidungsregel

Ein externer Anbieter ist nur shortlistfähig, wenn **alle zehn Kriterien vorab vollständig und belastbar nachgewiesen** sind. Ein „unbekannt“, eine bloße Anbieterbehauptung ohne passende Vertrags-/Technikgrundlage oder ein erst durch Test klärbarer Punkt gilt als **KO**.

| ID | KO-Kriterium | Erforderlicher Nachweis |
|---|---|---|
| K01 | Kommerzielle Nutzung | Lizenz erlaubt kommerzielle Nutzung im veröffentlichten Spiel ausdrücklich. |
| K02 | APK-Distribution | Lizenz erlaubt die Einbettung und Auslieferung im fertigen APK/Spiel, synchronisiert mit dem Spiel. |
| K03 | Bearbeitung | Schnitt, Trim, Normalisierung, Format-/Kanal-Konvertierung und Variantenbildung sind erlaubt. |
| K04 | Rechtekette | Rechteinhaber/Lizenzgeber und Rechteumfang sind eindeutig; keine widersprüchlichen oder ungeklärten Dritturheberrechte. |
| K05 | Originaldownload | Originaldateien sind direkt und reproduzierbar abrufbar; keine Preview als Ersatz. |
| K06 | Automatisierung | Der vorgesehene Downloadweg darf technisch und vertraglich automatisiert werden; keine kurzlebige manuelle URL als Dauerlösung. |
| K07 | Pipelineformat | Originale sind für die WAV→OGG-Pipeline geeignet oder verlustfrei/vertretbar konvertierbar. |
| K08 | Klangqualität | Die konkrete Eignung für die benötigten Cue-Familien ist durch belastbare Hör-/Qualitätsbelege nachgewiesen. |
| K09 | Provenienz | Quelle, Autor, Lizenzversion, Abrufdatum, Originaldatei und SHA-256 lassen sich dokumentieren. |
| K10 | Dauerhaftigkeit | Zugriff und Wiederholbarkeit hängen nicht von einem fragilen Einmal-Link, kurzlebiger Session oder nicht zugesicherter Verfügbarkeit ab. |

**Gate:** Nur 10/10 = shortlistfähig. Jedes KO/Unbekannt = ausgeschlossen. Dieser Bericht erteilt keine Download- oder Produktionsfreigabe.

## 2. Ergebnis der Quellenprüfung

| Kandidat | K01–K04 Rechte | K05–K07 Download/Pipeline | K08 Qualität | K09–K10 Provenienz/Zugriff | Entscheidung |
|---|---|---|---|---|---|
| SONNISS GameAudioGDC | Kommerzielle Spiele und Bearbeitung erlaubt; fertiges synchronisiertes Projekt darf verteilt werden. Lizenz verbietet aber die separate Weitergabe der Sounds als Soundeffekte/Library/Pack. | Direkte ZIP-Links vorhanden. Die Website untersagt automatisierte Katalog-/Datenabfrage sowie Bulk-Harvesting/Downloads. Ein automatisierter reproduzierbarer Beschaffungsweg ist damit nicht freigegeben. | Tracklist/Dateinamen belegen keine konkrete Klangqualität oder Cue-Passung. | Anbieter und Lizenzversion sind nachvollziehbar; Qualität und Auswahl bleiben ungeprüft. | **KO – K06 und K08**; zusätzlich öffentliche Repo-Ablage von Audio-Binaries nicht zulässig. |
| UntamedPixels – 800 Free Game Sound Effects (itch.io) | Anbieter erklärt CC0-1.0, kommerzielle Nutzung, Bearbeitung und Weitergabe. Pack enthält Material mehrerer Urheber; Rechtekette der Einzelaufnahmen ist aus der allgemeinen Pack-Aussage allein nicht vollständig nachgewiesen. | Pack liegt als ZIP vor. Der vorhandene Importworkflow verlangt eine manuell beschaffte, kurzlebige direkte Download-URL. Kein belegter stabiler, erlaubter automatisierter Downloadvertrag/API-Pfad. | Angegebene WAV-Spezifikation und 800er-Katalog belegen keine Qualität oder Passung der konkreten Kandidaten. | Packseite nennt `LICENSES.txt`; Einzelquellen und Hashes müssten am Originalarchiv geprüft werden. Dauerhafte URL-/Automationsgarantie fehlt. | **KO – K04, K06, K08, K10**. Kein Workflow-Lauf/Download freigegeben. |
| Freesound (CC0-/CC-BY-Einzeldateien) | Pro Sound unterschiedliche Lizenz/Urheber; CC0 bzw. CC BY kann kommerzielle Nutzung und Bearbeitung erlauben. Die Rechtekette muss je Aufnahme separat geprüft werden. | Vorhandene Recherche dokumentiert: Originaldownload erfordert registrierten Login; Originalqualität über API/OAuth. Keine belegte anonyme, dauerhafte und für diesen Runner freigegebene Automatisierung. | Metadaten zu Format/Dauer/Tags reichen nicht für Hörqualität und tatsächliche Cue-Passung. | Einzelne Soundseiten liefern Urheber/Lizenzdaten; Downloadzugang bleibt account-/tokenabhängig. | **KO – K04 je Datei offen, K06, K08, K10**. |
| Vinish.dev – Free Sound Effects | Dokumentation im bestehenden Register nennt CC BY 4.0, kommerzielle Nutzung und vorgeschriebene Attribution. | Bestehende Recherche nennt Download ohne Login und WAV/OGG/MP3. Ein stabiler, dokumentierter automatisierter Originaldownload-Endpunkt bzw. dessen Zulässigkeit ist nicht nachgewiesen. | Beschreibungen/Tags nennen Kandidaten, ersetzen keine Hörprüfung. | Quellen-/Attributionsseite vorhanden; unveränderliche Datei-IDs, Downloadbeständigkeit und automatisierte Wiederholbarkeit nicht belegt. | **KO – K06, K08, K10**. |
| Kenney Impact Sounds (bereits importierter Bestand) | CC0-1.0 und Herkunft Kenney sind für den bestehenden Bestand registriert. | Der bestehende Bestand hat bereits Originaldatei-/Pack-Hashes. Keine zusätzliche Beschaffung erforderlich. | Vier Footstep-Dateien sind bereits QA; technische QA ist keine Nutzer-Hörfreigabe und kein Qualitätsnachweis für weitere Sounds. | Bestehendes Provenienzregister und Lizenzdatei vorhanden. | **Kein neuer Beschaffungskandidat**; Bestand behalten und separat anhören/freigeben. |

## 3. Belegte Quellen und Einschränkungen

### SONNISS
- Bundle-Archiv und Downloadoptionen: https://sonniss.com/gameaudiogdc/
- Lizenz, Version 2.0 (wirksam 27.08.2026): https://sonniss.com/gdc-bundle-license/
- Website-Nutzungsbedingungen: https://sonniss.com/terms-of-service/
- Lizenz erlaubt kommerzielle Projekte und Bearbeitung; fertige synchronisierte Spiele dürfen veröffentlicht werden. Sie verbietet die Weitergabe der Sounds als eigenständige Soundeffekte bzw. Soundbibliothek.
- Websitebedingungen untersagen automatisierte Katalog-/Datenabfrage sowie Bulk-Harvesting/Downloads. Damit ist SONNISS trotz geeigneter kommerzieller Lizenz kein Kandidat für den geforderten automatisierten Beschaffungsrunner.

### UntamedPixels / itch.io
- Packseite: https://untamedpixels.itch.io/gamesoundeffects
- itch.io Publisher Terms: https://itch.io/docs/legal/terms
- itch.io Creator FAQ: https://itch.io/docs/creators/faq
- Die Packseite erklärt CC0-1.0 und WAV 48 kHz/16-bit/stereo. Die vorhandene Action benötigt jedoch eine frisch erzeugte direkte Download-URL. Das belegt keine stabile, automatisierbare Beschaffung. Die Lizenzangabe der kuratierten Sammlung ersetzt außerdem nicht die Prüfung der enthaltenen `LICENSES.txt` und der einzelnen Quellen.

### Freesound
- Bereits vorhandenes Register: `docs/assets/FREESOUND_SOURCES.md`
- Offizielle FAQ: https://freesound.org/help/faq/
- API-Übersicht: https://freesound.org/docs/api/overview.html
- API-Ressourcen: https://freesound.org/docs/api/resources_apiv2.html
- Die bestehende Recherche hält fest, dass Originaldownloads Login/API-OAuth benötigen. Lizenzfilter allein belegen weder Zugriff noch Audioqualität.

### Vinish.dev
- Bestehendes Quellenregister: `docs/assets/FREESOUND_SOURCES.md` (Abschnitt „Login-free replacement candidates“)
- Bibliothek: https://vinish.dev/free-sound-effects
- Die im Register genannte CC-BY-4.0-Angabe samt Attribution ist eine dokumentierte Recherche, aber noch kein vollständiger Nachweis für stabile automatisierte Originaldownloads und konkrete Klangqualität.

### Kenney
- Bestehender Lizenz-/Dateinachweis: `game_assets/audio/sfx/kenney_impact_footsteps_sources.json`
- Lizenzdatei: `game_assets/audio/sfx/KENNEY-IMPACT-SOUNDS-LICENSE.txt`
- Der vorhandene Bestand ist kein Anlass für einen neuen Packdownload.

## 4. Bereits dokumentierte Fehlversuche / technische Befunde

| Quelle/Ansatz | Nachgewiesener Befund | Konsequenz |
|---|---|---|
| Freesound | Originaldownload nicht anonym; Login/API-OAuth erforderlich. | Kein direkter, voraussetzungsfreier Runnerpfad. |
| Vinish.dev | Loginfreier Download und CC-BY-4.0 werden im Quellenregister genannt; stabiler automatisierter Direktdownload und konkrete Hörqualität sind nicht nachgewiesen. | Nicht shortlistfähig. |
| UntamedPixels itch.io | Workflow `.github/workflows/audio-import-untamedpixels-pack.yml` benötigt eine frisch manuell beschaffte kurzlebige URL; Packqualität/Einzelquellen nicht geprüft. | Kein reproduzierbarer automatisierter Pfad; nicht ausführen. |
| SONNISS 2026 | Tracklist/ZIP-Central-Directories konnten in früherem Indexlauf per HTTP Range erfasst werden; Audio-Bytes = 0. Die Metadaten deckten benötigte Cue-Familien nicht vollständig ab. | Kein Audioqualitätsnachweis; frühere Indexroute wurde laut `SONNISS_GDC_AUDIO_PIPELINE.md` eingestellt. |
| SONNISS 2023/ältere ZIPs | 2023-Server ignorierten HTTP Range (HTTP 200); Mirror reagierte nicht innerhalb des Timeouts. Der Prozess brach ohne Full-Download ab. | Kein robuster Mehrjahres-Indexpfad. |
| MOSS-SoundEffect v2.0 | Modellzugriff/Inferenz benötigt CUDA; Standard-GitHub-Runner bietet keine zugesicherte GPU. ZeroGPU-Demo ist token-/kontingentgebunden. | Kein verlässlicher kostenloser Standard-Runner. Keine Inferenz gestartet. |

Die obigen Befunde stammen aus `docs/assets/SONNISS_GDC_AUDIO_PIPELINE.md`, `docs/assets/FREESOUND_SOURCES.md` und dem bestehenden UntamedPixels-Workflow. Sie werden nicht als neue Tests ausgegeben.

## 5. Vorläufige Produktionsentscheidung

**Kein externer Anbieter besteht das 10/10-Gate.** Deshalb gibt es derzeit keine externe Quelle auf einer freigegebenen Shortlist und keinen zulässigen Download-/Provider-Runner-Test.

Die projekt-eigene deterministische Synthese bleibt der vorhandene technische Fallback:
- Generator: `tool/assets/generate_original_mvp_sfx.py`
- Prozessor: `tool/assets/process_audio.py`
- Workflow: `.github/workflows/audio-build-original-mvp-sfx.yml`
- Bestehende Originalquellen: `game_assets/audio/sfx/original_mvp_sfx_sources.json`

Das ist kein Produktionsauftrag und keine Aussage, dass die bestehenden Kandidaten klanglich freigegeben sind. Generator-/Prozessqualität und jede Soundfamilie benötigen weiterhin getrennte technische QA und Nutzer-Hörfreigabe. AUDIO-02-A03 bleibt gesperrt, bis A01 ausdrücklich freigegeben und A03 separat autorisiert ist.

## 6. Status / nächste Freigabepunkte

| Gate | Status |
|---|---|
| A01 Sound-Bedarfs-Matrix | Nutzerprüfung/Freigabe offen |
| A02 dokumentarische KO-Vorauswahl | **Abgeschlossen: kein externer Kandidat 10/10** |
| A02 Downloads / Runner-Tests | **Nicht ausgeführt; keine Freigabe** |
| A03 Produktion / Integration | **Gesperrt** |
| Nutzer-Hörfreigaben | 0 |
| Runtime-Promotion | 0 |

**Ergebnis:** Es wird keine externe Lösung getestet, solange nicht vorab alle KO-Kriterien nachgewiesen sind. Eine erneute Anbietersuche ist erst sinnvoll, wenn ein Kandidat die fehlenden Nachweise bereits in seinen offiziellen Lizenz-/Technikunterlagen mitbringt.


## 7. Korrektur: Quellen-Shortlist für tatsächliche Beschaffung (25.12.2026)

Die frühere Regel aus Abschnitt 1, einen Anbieter wegen eines nicht belegten automatisierten Downloadwegs pauschal auszuschließen, ist für die aktuelle Beschaffungsaufgabe zu streng. Ein manueller Originaldownload ist ausdrücklich zulässig, sofern die konkrete Datei, Lizenz, Abrufquelle und Prüfsumme reproduzierbar dokumentiert werden. Die frühere 10/10-Automationshürde gilt daher **nicht** als generelles Downloadverbot. Sie bleibt nur für einen dauerhaft automatisierten Runner relevant.

### Neue Rechercheergebnisse

| Quelle | Lizenz / Abruf | Relevante Bedarfsfamilien | Vorläufige Entscheidung |
|---|---|---|---|
| BVKER – Footsteps Foley Library | Anbieter nennt CC0; 700+ WAV-Dateien; Pack enthält Aufnahmen, One-shots und Ambiences. | Footsteps, Wald-/Naturaufnahmen, Wasser, Türen, Knocks, Foley, Scheren, Klicks. | **Priorität 1 für Natur-/Foley-Beschaffung.** Originalarchiv herunterladen, enthaltene Lizenzdatei sichern, Inhalt katalogisieren und nur cue-passende Dateien auswählen. |
| Kaino – SFX Library | Anbieter nennt CC0 1.0, kommerzielle Nutzung und WAV-Download; 1.397 Sounds in 21 Kategorien. | Ambience, Footsteps, Creatures, Household/Office, Impacts, Nature/Weather, Interface, Vehicles/Machines, Horror. | **Priorität 2 für gezielte Lückenrecherche.** Metadaten/Tags sind Vorauswahl; die konkrete Klangfarbe muss angehört werden. Nicht automatisch als natürliche Foley-Aufnahme einstufen. |
| Vinish.dev – Free Sound Effects | Anbieter nennt CC BY 4.0, kommerzielle Nutzung, Bearbeitung, WAV 48 kHz/16-bit und Download ohne Login; eine Bibliotheks-Attribution ist vorgeschrieben. Die Sounds werden laut Anbieter synthetisch per Code erzeugt. | UI, Notifications, Digital, Vehicle, Ambient Loops, Creatures, Water, Weather, Machine-Hums. | **Gezielt für elektronische/UI- und künstliche Medien-Cues prüfen.** Für realistische Foley- und Naturaufnahmen nicht pauschal verwenden. Attribution bei jeder Übernahme mitführen. |
| Freesound – bereits dokumentierte CC0-Treffer | Lizenz pro Einzelaufnahme; Originaldownload laut bisheriger Recherche mit Login/API-Zugang. | Holz-/Beton-/Laminat-/Kies-Footsteps, Zipper, Saatpflanzen, Wasser auf Erde, Schalter, UI. | **Weiterhin konkrete Einzeldatei-Kandidaten.** Zugang und Lizenz direkt vor Abruf pro Sound prüfen; keine Preview als Original übernehmen. |

### Konkrete Vorauswahl nach Cue-Familie

| Cue-Familie | Erste zu prüfende Quelle | Einschränkung |
|---|---|---|
| Holz-/Beton-/Laminat-/Kies-Footsteps | BVKER und die dokumentierten Freesound-CC0-Treffer | Oberfläche und Gangart müssen stimmen; keine Laufaufnahme als Gehschritt ausgeben. |
| Tür-/Zipper-/Papier-/Stoff-/Glas-Foley | BVKER; vorhandene 180 WAVs als zweiter Screening-Pool | Aktion und Material einzeln hören; ähnlich benannte Sounds sind kein Match. |
| Wasser-/Tropfen-/Gießgeräusche | BVKER und dokumentierte Freesound-Treffer | Wasser auf Erde von Pool-/Pfützensplash unterscheiden. |
| Stadt-/Wohnraum-/Natur-Ambience | BVKER; Kaino als zusätzliche CC0-Suche | Perspektive, Loop-Naht und natürliche Klangfarbe prüfen. |
| Tiere / Kreaturen | BVKER und Kaino | Künstliche Creature-Sounds nicht als reale Tieraufnahme deklarieren. |
| Fahrzeuge / Geräte / Lüfter | Kaino und Vinish als Kandidaten; zusätzlich passende echte Foley-/Field-Recordings suchen | Synthese-Hums sind kein Ersatz für glaubwürdige Motor-/Lüfteraufnahmen. |
| UI / Notifications / Digital / Warnungen | Vorhandener Kenney-Bestand zuerst; danach Kaino und Vinish | Vorhandene QA-Dateien und Kandidaten zuerst deduplizieren. |
| Jumpscares / TV-/Unterwasser-Medien | Kaino/Vinish nur nach konkreter Cue-Prüfung | Musik-/Medienrechte und Klangcharakter separat bewerten. |

### Arbeitsstatus und Import-Gate

- Diese Recherche ist eine **Shortlist**, noch kein Download- oder Hörnachweis.
- Die 180 WAV-Originale bleiben unverändert im Repository. Die pauschal erzeugten 180 OGG-Kopien wurden entfernt; es gibt keine erneute Massenkonvertierung.
- Nächster konkreter Schritt ist das Screening der 180 Originaldateien nach Dateiname/Kategorie und anschließendem Anhören der plausiblen Kandidaten. Parallel werden BVKER/Kaino/Vinish nach konkreten Cue-Lücken durchsucht.
- Nur tatsächlich passende Dateien werden heruntergeladen bzw. aus dem Archiv ausgewählt. Unpassende Kandidaten bleiben außerhalb des kuratierten Bestands.
- Vor jeder Übernahme werden Originaldatei, Urheber, exakte URL, Lizenztext/-version, Abrufdatum, Originalformat/-dauer/-größe und SHA-256 dokumentiert. Erst danach erfolgt die gezielte QA-Konvertierung.
- Keine Runtime-Promotion ohne separates Sounddesign-/Integrations-Gate.

### Live-Quellen

- BVKER Footsteps Foley Library: https://bvker.com/foley-sound-effects/
- Kaino CC0 SFX Library: https://kaino.dev/library/sfx
- Kaino CC0 1.0 Legal Code: https://creativecommons.org/publicdomain/zero/1.0/legalcode
- Vinish.dev SFX Library: https://vinish.dev/free-sound-effects
- Vinish.dev Footsteps: https://vinish.dev/free-sound-effects/runs-stairs-and-ladders
- Vinish.dev Ambient Places: https://vinish.dev/free-sound-effects/ambient-places



## 6. Lokale 180-WAV-Vorauswahl nach Dateibezeichnung (25.12.2026)

Die 180 lokal importierten WAV-Dateien wurden **ausschließlich anhand ihrer Dateinamen und der konkreten Cue-Bedarfe aus `AUDIO_NEEDS_MATRIX.md`** aussortiert. Ergebnis: **58 passende Namenskandidaten bleiben erhalten, 122 nicht benötigte Dateien wurden aus dem lokalen Kandidatenbestand entfernt.** Der vollständige Upstream-`SOURCE_CATALOG.csv` bleibt als Such-/Provenienzindex erhalten. Es wurde keine Hörprüfung behauptet oder durchgeführt.

### Behaltene Namensgruppen
- Physische Interaktionen: Buch/Seiten, Papier, Stoff, Glas, Reißverschluss, Türgong, Spritzwasser.
- Mechanik: Schalter und Verriegelung.
- Telefon: Vibrationsgeräusche.
- UI/Benachrichtigung: generische Bestätigung, Fehler, Hover/Click und Notification-Töne.
- Kamera: Shutter/Flash.

### Aussortierte Namensgruppen
- Nicht benötigte Tastatur-/Typing-Varianten, Münz-/Geldsounds, generische Cinematic-/Impact-/Sparkle-/Whoosh-Effekte, Uhr-/Tonleitern, Telefonklingeln/-tastatur und redundante Notification-Varianten ohne konkreten Cue-Bezug.
- Holz-Foley wurde nicht behalten: Die Bedarfsmatrix weist für die betroffenen Innenräume Laminat aus; Holz ist nicht als generischer Ersatz freigegeben.
- Die Auswahl ist eine **Namensvorauswahl**, keine Aussage über Klangqualität, Lizenzfreigabe oder endgültige Runtime-Eignung.

### Ergebnisdateien
- Lokaler WAV-Bestand: 58 Dateien.
- Aus dem lokalen Bestand entfernt: 122 Dateien.
- Keine QA-/OGG-Kopien erzeugt; behaltene WAV-Originale unverändert.

## 7. Repository-Audit der 58 verbliebenen WAV-Kandidaten (26.12.2026)

### Abgleich und technische Metadaten

Der aktuelle `main`-Tree enthält **genau 58 WAV-Dateien** unter
`game_assets/audio/sfx/source_candidates/free-sfx-library/`. Alle **58/58**
Dateipfade besitzen einen passenden Eintrag in `SOURCE_CATALOG.csv` (Upstream-Katalog,
7.863 Zeilen). Dateiinventar und Katalogzuordnung sind damit vollständig abgeglichen;
dies ist ausdrücklich **kein Hör- oder Fit-Nachweis**.

- Gesamtgröße der 58 WAVs im Git-Tree: **8.069.776 Byte**.
- Dauer laut Upstream-Katalog: **0,032–5,500 s** (arithmetisches Mittel 0,675 s).
- Alle Einträge sind `pcm_s24le` (24-bit PCM), mono oder stereo, mit 44,1 bzw. 48 kHz.
- Katalog-SHA-256 ist je Datei aufgeführt; die Werte stammen aus dem Upstream-`SOURCE_CATALOG.csv`, nicht aus einer erneuten lokalen Byte-Hashberechnung in diesem Audit.
- Quellenverteilung:
- `sfx-kit / everyday-props / 48000 / 1 / pcm_s24le`: 5 Dateien
- `sfx-kit / foley / 48000 / 1 / pcm_s24le`: 6 Dateien
- `sfx-kit / mechanical / 48000 / 1 / pcm_s24le`: 4 Dateien
- `sfx-kit / notifications / 48000 / 1 / pcm_s24le`: 11 Dateien
- `sfx-kit / phone / 48000 / 1 / pcm_s24le`: 2 Dateien
- `sfx-kit / swishes-and-zips / 48000 / 2 / pcm_s24le`: 6 Dateien
- `soundkit / sfx / 48000 / 2 / pcm_s24le`: 1 Dateien
- `soundkit / sfx / 44100 / 2 / pcm_s24le`: 15 Dateien
- `soundkit / sfx / 44100 / 1 / pcm_s24le`: 8 Dateien

### Lizenz-/Provenienzbefund

- `SOURCE.txt` nennt `Robj1925/free-sfx-library` als Upstream und verweist auf dessen `LICENSE-NOTES.md`.
- Die Upstream-Lizenznotizen ordnen die vorhandenen `sfx-kit`-Dateien CC0 1.0 (Wyzowl) und die `soundkit`-Audiodateien CC0 1.0 (Soundza/Original-Creators) zu; sie erklären kommerzielle Nutzung und Bearbeitung.
- Die in den Upstream-Notizen referenzierten Original-Lizenzdateien unter `licenses/sfx-kit/` und `licenses/soundkit/` sind im aktuellen Repository-Tree **nicht enthalten**. Die Upstream-Erklärung ist recherchiert, die lokalen Original-Lizenzbelege sind damit noch nicht vollständig vendort.
- Upstream-Lizenznotizen: https://github.com/Robj1925/free-sfx-library/blob/main/LICENSE-NOTES.md

### Vollständiger Dateikatalog

| Datei relativ zu `free-sfx-library/` | Dauer | Format | Rate | Kanäle | Katalog-SHA-256 |
|---|---:|---|---:|---:|---|
| `sfx-kit/everyday-props/props-book-close.wav` | 0.203 s | pcm_s24le | 48000 Hz | 1 | `f2b2db6b66b58983ec3b279a6d6ba930e4eedcbe3360f18df3e708cdf00923a6` |
| `sfx-kit/everyday-props/props-doorbell.wav` | 1.712 s | pcm_s24le | 48000 Hz | 1 | `cefafff280250b93e9b51b53235320cb08f6aa046928d5253761b35e21b0ece1` |
| `sfx-kit/everyday-props/props-page-turn.wav` | 0.540 s | pcm_s24le | 48000 Hz | 1 | `816a38d1987dbb1cb3ca5a712a74675c819fabeea058f81f18835443a16fa6ef` |
| `sfx-kit/everyday-props/props-splash.wav` | 0.673 s | pcm_s24le | 48000 Hz | 1 | `88f6f171cda211e2edfee3189c6cc9a7c133029c073e4acc5246c337125a4a37` |
| `sfx-kit/everyday-props/props-zip.wav` | 0.611 s | pcm_s24le | 48000 Hz | 1 | `8ccc0786a0556bd80c897de10abf528d75c2d6f6851a012e7afa214863340d9f` |
| `sfx-kit/foley/foley-fabric-slide.wav` | 0.440 s | pcm_s24le | 48000 Hz | 1 | `f84ce9c6e0855d9f8a92cbacd7e8c0a2fb1c4d57fd1a53c66866ffdef4bf4456` |
| `sfx-kit/foley/foley-fabric-touch.wav` | 0.265 s | pcm_s24le | 48000 Hz | 1 | `b624d47da4c0a331f3f73e04ce81f649ff3c71613f75681b7d00cc2845f3b7e4` |
| `sfx-kit/foley/foley-glass-slide.wav` | 0.645 s | pcm_s24le | 48000 Hz | 1 | `95527e1401864053520bf41b849be089810de16bb86ed3415d553219baebddd0` |
| `sfx-kit/foley/foley-glass-touch.wav` | 0.469 s | pcm_s24le | 48000 Hz | 1 | `cf673adf193ee40cceefed956b500212b312397b43cfb18257584d42c8694953` |
| `sfx-kit/foley/foley-paper-slide.wav` | 0.491 s | pcm_s24le | 48000 Hz | 1 | `5c46a7e86caeb6f71249fa294b5e654866f283c0470d39ab756b671f7c4c2e17` |
| `sfx-kit/foley/foley-paper-touch.wav` | 0.309 s | pcm_s24le | 48000 Hz | 1 | `37c6dd31840b0910df0f61b5714a8aba916c704a33eee6293a92603cea9e1360` |
| `sfx-kit/mechanical/mechanical-lock-heavy.wav` | 0.464 s | pcm_s24le | 48000 Hz | 1 | `4293822c820c270ad4ad0d8e291c195a294881f4533e32ce10d99c742ef11ccb` |
| `sfx-kit/mechanical/mechanical-lock-light.wav` | 0.293 s | pcm_s24le | 48000 Hz | 1 | `6d66a3f19aa65ae1d3edff5bd936935ebb111fb2d4bfd5a119e8e9b4fbdc3fbe` |
| `sfx-kit/mechanical/mechanical-switch-heavy.wav` | 0.099 s | pcm_s24le | 48000 Hz | 1 | `8efa3f5ffb984eb05f381f39c21d6588c841f13941673657f0648e6511e81e17` |
| `sfx-kit/mechanical/mechanical-switch-light.wav` | 0.032 s | pcm_s24le | 48000 Hz | 1 | `84efeec4a0cf157aa78169a55fc272b9a1d473932358c0db68d676ac03f6b5f9` |
| `sfx-kit/notifications/notification-alert-clear.wav` | 0.656 s | pcm_s24le | 48000 Hz | 1 | `3eeef4583e8b0bc7d62e37aa8da5a73d1a49c3640f7deafb88d5ec112b8e03cf` |
| `sfx-kit/notifications/notification-alert-soft.wav` | 0.458 s | pcm_s24le | 48000 Hz | 1 | `445160a38f200606a963e12a424a39b38e13e617fb18e24f6659011b56332eea` |
| `sfx-kit/notifications/notification-attention-clear.wav` | 0.548 s | pcm_s24le | 48000 Hz | 1 | `cda9c0855762e8b65bf793023f9ce379f34fb2ad55580da85710a8f94a55e96f` |
| `sfx-kit/notifications/notification-attention-soft.wav` | 0.328 s | pcm_s24le | 48000 Hz | 1 | `f4d75e08bdcfa6dc9f939cee8a973e2b9a7c96c6ef33d07ffebd20854dbde44a` |
| `sfx-kit/notifications/notification-error-clear.wav` | 0.904 s | pcm_s24le | 48000 Hz | 1 | `ac35c3c31a1346d51699d02a43f3da19dff7f0177f3c335087700f66ec2d32de` |
| `sfx-kit/notifications/notification-error-soft.wav` | 0.567 s | pcm_s24le | 48000 Hz | 1 | `a4fbba71503798c6c3f375b41e69d2f4dcf43866a1a29273eaa54a0280c8f339` |
| `sfx-kit/notifications/notification-message-in-clear.wav` | 0.607 s | pcm_s24le | 48000 Hz | 1 | `56f3cea7149ec69f8aef73c7428533bb3b588d35b8916d4f33d9e1cc8b7c1e3c` |
| `sfx-kit/notifications/notification-message-in-soft.wav` | 0.423 s | pcm_s24le | 48000 Hz | 1 | `1ded331dcb7a44c658f4f56692ec33eea5820f1c4d0442574e7cd6aea50ed460` |
| `sfx-kit/notifications/notification-success-chime.wav` | 0.963 s | pcm_s24le | 48000 Hz | 1 | `6ef5c3d646a31b7382049f32011c44f2675cdd2524ab6ffa1c9b54533c49a44e` |
| `sfx-kit/notifications/notification-success-clear.wav` | 0.606 s | pcm_s24le | 48000 Hz | 1 | `c1d38e500643ab7303beb2cd31c608a87c1b95fadaab339b9358208a5b5f5f99` |
| `sfx-kit/notifications/notification-success-soft.wav` | 0.530 s | pcm_s24le | 48000 Hz | 1 | `49fa865e894e26a59dea81144844270d532fa899d7eb94f2ac0687af4a66ebc1` |
| `sfx-kit/phone/phone-vibrate-hand.wav` | 0.344 s | pcm_s24le | 48000 Hz | 1 | `9c528b32672201e6f306ef27a3daf0e91df8fb6c0db1b93b0597ee254471880a` |
| `sfx-kit/phone/phone-vibrate-table.wav` | 1.115 s | pcm_s24le | 48000 Hz | 1 | `60514d0497144683c6de10a48426970af3e61f3fda1aba8598b4c631ef031c5a` |
| `sfx-kit/swishes-and-zips/zip-in-hard.wav` | 0.283 s | pcm_s24le | 48000 Hz | 2 | `cc7ac891e6c5859ded16b886445e2891aad0067a8fce5c53e1153c661eccd219` |
| `sfx-kit/swishes-and-zips/zip-in-medium.wav` | 0.349 s | pcm_s24le | 48000 Hz | 2 | `9df62ced1c90dc50943829c8fdd8e804a7add2d6e92b4b219a586f066dedf559` |
| `sfx-kit/swishes-and-zips/zip-in-soft.wav` | 0.414 s | pcm_s24le | 48000 Hz | 2 | `6717856c6d9b034cdb741b606060c3ba73b7d029b532fc1b5319870e73507d57` |
| `sfx-kit/swishes-and-zips/zip-out-hard.wav` | 0.199 s | pcm_s24le | 48000 Hz | 2 | `b6371cca73f522ad52eb70b50e2189b2ef972043cf1617db4355b41f9684439c` |
| `sfx-kit/swishes-and-zips/zip-out-medium.wav` | 0.256 s | pcm_s24le | 48000 Hz | 2 | `1fdcc8b61338f5523ac7142b0c967b2ec3cd31896812f5b790bd3ecb9306019e` |
| `sfx-kit/swishes-and-zips/zip-out-soft.wav` | 0.307 s | pcm_s24le | 48000 Hz | 2 | `74afbc5315e43b0e5cb50dc7b3153decf5eca2cf94eddaf0d8138dffde9c917e` |
| `soundkit/sfx/book-page-flip.wav` | 1.075 s | pcm_s24le | 48000 Hz | 2 | `ce98169c4425bb59e17ce359659cdaa290b6cf82383025585b389a39a342d2e0` |
| `soundkit/sfx/bright-cloth-swish.wav` | 1.148 s | pcm_s24le | 44100 Hz | 2 | `2c7932887f8e364772d4a2b3272364e3d0da2fedb18f1490cc50866d3d7b1c49` |
| `soundkit/sfx/bright-notification-chime.wav` | 0.464 s | pcm_s24le | 44100 Hz | 2 | `734ed6e19765e9d9b43a5825a84ac0c69f34a7ed08fa6cce09e30ec7398ada6d` |
| `soundkit/sfx/bright-ui-hover.wav` | 0.135 s | pcm_s24le | 44100 Hz | 2 | `cc7aa6520a39d14605486b6c5cc9ae63b7e343e3582089f1fee3d8617a192569` |
| `soundkit/sfx/bubble-pop-ui-tap.wav` | 0.242 s | pcm_s24le | 44100 Hz | 1 | `b980f4523bfb3bca338d992dcc082e874295e5a05871c85d2b1831857c2c3125` |
| `soundkit/sfx/camera-flash-clicks.wav` | 5.500 s | pcm_s24le | 44100 Hz | 2 | `2aa19b69871f57e7a4d1e04c75a825215a40a7b09b3427137545dba96a574bc4` |
| `soundkit/sfx/camera-shutter-click.wav` | 5.269 s | pcm_s24le | 44100 Hz | 2 | `02981d8ea8920676d617a2b085a45b238a89eeb1c2b013cfabe60a21f151fd40` |
| `soundkit/sfx/classic-bleep-error-sound.wav` | 2.000 s | pcm_s24le | 44100 Hz | 1 | `153816f2f8cba72cc0507816b72fb5bc1532be88cb23562d28304e32d43163cf` |
| `soundkit/sfx/clean-digital-error.wav` | 0.427 s | pcm_s24le | 44100 Hz | 2 | `57286bc0d9a5206d5c34e6f920469cf95860e909d44d8319c909dfce5356a51d` |
| `soundkit/sfx/computer-error-beep.wav` | 0.310 s | pcm_s24le | 44100 Hz | 2 | `d5cbc44d097d00ae0ca439bc5d5bb3b129ef14ac58aa05115cd4510d3fa18efc` |
| `soundkit/sfx/confirm-ui-beep.wav` | 0.238 s | pcm_s24le | 44100 Hz | 2 | `8455567858583702bad83d6899408a55ac819861c8de971a9793a2adf6cb3862` |
| `soundkit/sfx/confirm-ui-chime.wav` | 0.525 s | pcm_s24le | 44100 Hz | 2 | `17ac91295093c121762078352fa89ddd53b7e46de8460926e0e3de29d1889481` |
| `soundkit/sfx/confirmation-1.wav` | 0.290 s | pcm_s24le | 44100 Hz | 1 | `b4e9c1e130290e7758225ff54801cf14c345e62a0111f8d480f39f1c2a36aa28` |
| `soundkit/sfx/cover-paper-tear-1.wav` | 1.071 s | pcm_s24le | 44100 Hz | 2 | `9c068251c4e0c7717fa4327a8241b27618a3911a156380ea059d47817b37802e` |
| `soundkit/sfx/crisp-block-click.wav` | 0.758 s | pcm_s24le | 44100 Hz | 2 | `ee7360028f2785a1c7500cdd3b4c2ef86d570259498e6e60a8f5c565fc36613f` |
| `soundkit/sfx/cute-ui-confirm.wav` | 0.499 s | pcm_s24le | 44100 Hz | 2 | `247c575d8da493ba293237428eef6ff507c0472150d6957fe745869ff694a029` |
| `soundkit/sfx/digital-click.wav` | 0.216 s | pcm_s24le | 44100 Hz | 2 | `8ea62e8c963f8a3adb178d200215a97c10bc6bcd321b8363715e077354f87ec0` |
| `soundkit/sfx/error-1.wav` | 0.165 s | pcm_s24le | 44100 Hz | 2 | `8a41b10fa405553a8c09e3aa9bb59070b354e66162faa375092c67fe6d2b5d27` |
| `soundkit/sfx/error-5.wav` | 0.187 s | pcm_s24le | 44100 Hz | 1 | `db4e0fe3835919db78f2d26419a1b022c01cab01b74de5fabde81114c07ab524` |
| `soundkit/sfx/error-beep.wav` | 0.420 s | pcm_s24le | 44100 Hz | 1 | `bf61afa659ebc64b83ab65ccbfed99a8319ce3d8df02393f0399b5de9bb1f313` |
| `soundkit/sfx/error-notification-tone.wav` | 0.332 s | pcm_s24le | 44100 Hz | 2 | `6d97c93c962dc767054133d58688780d21f42d7c7489866e5d06d2c705e524e6` |
| `soundkit/sfx/error-wrong-action.wav` | 0.397 s | pcm_s24le | 44100 Hz | 1 | `04f677cba18c7056d14e070c3c4f330f71bc960f0de205a040db4c76eca19f38` |
| `soundkit/sfx/fast-cloth-swish.wav` | 0.235 s | pcm_s24le | 44100 Hz | 1 | `b6041a30ace4a16451b24b33934829b491d4c84ddd5589546aa43746087613f0` |
| `soundkit/sfx/glass-3.wav` | 0.124 s | pcm_s24le | 44100 Hz | 1 | `0cac651a9d6afaf10a5416b534afe738dbbb89b5ea36533b349ba0032fc33993` |

### Akustische Prüfung und Produktionsentscheidung

- **Hörprüfung:** für 0/58 Dateien in diesem Audit durchgeführt. Dateiname, Kategorie, Dauer und technische Metadaten belegen keine reale Klangfarbe, Materialität, Aufnahmequalität oder konkrete Cue-Passung.
- **Sound-ID-Fit:** keine Datei wird allein aufgrund ihres Namens als bestätigter Treffer eingestuft.
- **Verarbeitung:** keine WAV wurde umbenannt, verändert oder überschrieben; keine QA-OGG wurde erzeugt. Die Kandidaten bleiben unverändert im Quellenarchiv.
- **Matrix:** der Sechs-Spalten-Vertrag und die Bestandswerte bleiben unverändert; ohne Hör-/Fit-Nachweis wird kein `CC0-Rohkandidat vorhanden` zu `QA vorhanden` hochgestuft.
- **Freigabe:** kein Runtime- oder Nutzer-Hörfreigabestatus wird vorweggenommen.

**Audit-Ergebnis:** Dateiinventar und Upstream-Metadaten sind vollständig abgeglichen. Die akustische Auswahl sowie die lokale Ablage der Original-Lizenztexte bleiben offen; es wurden keine ungesicherten Audio-Freigaben oder Konvertierungen vorgenommen.


## 8. Lokal vendorte Lizenzbelege (26.12.2026)

Die im vorigen Audit als fehlend markierten Original-Lizenztexte sind jetzt unverändert aus dem Upstream-Repository übernommen und im Kandidatenarchiv abgelegt:

- `licenses/LICENSE-NOTES.md`: Upstream-Übersicht der Quellen, Rechteinhaber, Lizenztypen und Prüfhinweise.
- `licenses/sfx-kit/LICENSE`: Original-CC0-1.0-Legal-Code, von Upstream für `sfx-kit` als Lizenzbeleg ausgewiesen (Autor/Quelle laut Lizenznotizen: Wyzowl).
- `licenses/soundkit/LICENSE-AUDIO`: Originaler Audio-Lizenzhinweis plus CC0-1.0-Legal-Code; gilt laut Text für die SoundKit-Audiodateien und Soundza-eigene Bearbeitungen.
- `licenses/soundkit/SOURCE.md`: Provenienzbeschreibung der SoundKit-Audios, öffentliche Downloadlinks und Abgrenzung zum separat lizenzierten MIT-Code.

**Snapshot-Provenienz:** Upstream `Robj1925/free-sfx-library`, Branch `main`, Commit `813cc8a0956de622a273504a2d173e1462894e3b`; Abrufdatum 26.12.2026. Die Texte wurden nicht paraphrasiert oder verkürzt. Die Dateien werden als Lizenz-/Quellenbelege vendort, nicht als pauschale juristische Garantie für fremde Rechte.

**Wichtig für die 58 Kandidaten:** Diese Lizenzbelege schließen die zuvor dokumentierte Lücke der lokal fehlenden Upstream-Texte für die beiden tatsächlich verwendeten Quellenfamilien. Sie ersetzen nicht die cue-spezifische Hörprüfung. Der Bestand umfasst `sfx-kit` und `soundkit`; beide sind laut Upstream-Lizenzregister CC0 1.0. Es wurde weiterhin keine Hörprüfung behauptet.

**QA-Verarbeitung:** Die 58 Archivdateien behalten ihre originalen beschreibenden Dateinamen und liegen nicht im vom Prozessor erwarteten `<sound>__oneshot_NEW.wav`-Format. `tool/assets/process_audio.py` scannt ausschließlich `*_NEW`-Quellen. Ohne bestätigte Cue-Zuordnung und eine kontrollierte, deduplizierte Arbeitskopie wäre ein pauschales Umbenennen/Verarbeiten aller 58 Dateien fachlich falsch. Deshalb wurden keine QA-OGGs erzeugt und die sechs Spalten der Bedarfsmatrix nicht verändert. Die nächste Auswahl muss konkrete Sound-IDs und Quellpfade festlegen; QA-Hörproben bleiben gebündelt pro Szene/Kategorie und sind kein Blocker.


## 9. Sound-ID-Zuordnung der 58 WAV-Kandidaten (26.12.2026)

Die folgende Zuordnung ist ein **Dateinamen-/Kategorievorschlag**, keine akustische Bestätigung. Sie macht Kandidaten für die QA-Auswahl auffindbar, ohne eine nicht erfolgte Hörprüfung vorzutäuschen. Die Originaldateien bleiben unverändert im Quellenarchiv; kein Rohkandidat wird durch diese Tabelle zu einem QA- oder Runtime-Asset.

| Vorgesehene Sound-ID | Kandidatenpfade relativ zu `source_candidates/free-sfx-library/` | Begründung / Grenze |
|---|---|---|
| `s01.shop.paper`, `s03.journal.open`, `s06.bag.spill` | `sfx-kit/foley/foley-paper-slide.wav`, `sfx-kit/foley/foley-paper-touch.wav`, `soundkit/sfx/book-page-flip.wav`, `sfx-kit/everyday-props/props-page-turn.wav`, `soundkit/sfx/cover-paper-tear-1.wav` | Papier-/Seitenaktionen laut Dateiname; Journal-Flip und Papierhandling getrennt bewerten. |
| `s01.door.security`, `s06.shop.door` | `sfx-kit/everyday-props/props-doorbell.wav` | Nur Gong/Klingel-Kandidat; Türmechanik ist damit nicht abgedeckt. |
| `s04.zipper.open`, `s04.zipper.close` | `sfx-kit/swishes-and-zips/zip-in-hard.wav`, `zip-in-medium.wav`, `zip-in-soft.wav`, `zip-out-hard.wav`, `zip-out-medium.wav`, `zip-out-soft.wav`, `sfx-kit/everyday-props/props-zip.wav` | Zipper-Familie laut Quelle; Zuordnung in Öffnen/Schließen sowie Längenvariante muss beim gebündelten Anhören entschieden werden. |
| `s02.airlock.lock` | `sfx-kit/mechanical/mechanical-lock-light.wav`, `mechanical-lock-heavy.wav` | Mechanische Verriegelungskandidaten; Schleusen-/Dichtungscharakter nicht belegt. |
| `s04.tent.switch` | `sfx-kit/mechanical/mechanical-switch-light.wav`, `mechanical-switch-heavy.wav` | Mechanische Schalterkandidaten; nur sichtbaren Schaltvorgang vertonen. |
| `s03.phone.vibration` | `sfx-kit/phone/phone-vibrate-hand.wav`, `phone-vibrate-table.wav` | Zwei Kontakt-/Auflagevarianten laut Dateiname; passende Spielsituation auswählen. |
| `s04.curing.jar`, `s05.ball.glass` | `sfx-kit/foley/foley-glass-touch.wav`, `foley-glass-slide.wav`, `soundkit/sfx/glass-3.wav` | Handling-/Kontaktkandidaten; Glasbruch ist durch diese Namen nicht nachgewiesen. |
| `global.notification`, `s03.phone.notification` | `sfx-kit/notifications/notification-message-in-clear.wav`, `notification-message-in-soft.wav`, `notification-success-chime.wav`, `notification-success-clear.wav`, `notification-success-soft.wav`, `soundkit/sfx/bright-notification-chime.wav` | Benachrichtigungs-/Erfolgsfamilie; semantische Eignung und Lautheit erst im Mix vergleichen. |
| `global.alarm.warning`, `global.alarm.critical`, `global.ui.error` | `sfx-kit/notifications/notification-alert-clear.wav`, `notification-alert-soft.wav`, `notification-attention-clear.wav`, `notification-attention-soft.wav`, `notification-error-clear.wav`, `notification-error-soft.wav`, plus `soundkit/sfx/classic-bleep-error-sound.wav`, `clean-digital-error.wav`, `computer-error-beep.wav`, `error-1.wav`, `error-5.wav`, `error-beep.wav`, `error-notification-tone.wav`, `error-wrong-action.wav` | Kandidaten nach Warnstufe/Fehlersemantik bündeln; bestehende QA-UI-Fehler nicht ungeprüft duplizieren. |
| `global.ui.button`, `global.ui.tab` | `soundkit/sfx/bright-ui-hover.wav`, `bubble-pop-ui-tap.wav`, `crisp-block-click.wav`, `digital-click.wav`, `confirm-ui-beep.wav`, `confirm-ui-chime.wav`, `confirmation-1.wav`, `cute-ui-confirm.wav` | UI-Klick-/Confirm-Kandidaten; keine parallele Runtime-Nutzung ohne UX-Abgrenzung zu bestehenden QA-Cues. |
| `global.camera.scan` | `soundkit/sfx/camera-shutter-click.wav`, `camera-flash-clicks.wav` | Shutter-/Flash-Kandidaten; die langen Dateien können mehrere Klicks enthalten und müssen getrimmt/gehört werden. |
| Noch keiner Sound-ID verbindlich zugeordnet | `sfx-kit/everyday-props/props-book-close.wav`, `props-splash.wav`, `soundkit/sfx/bright-cloth-swish.wav`, `fast-cloth-swish.wav` | Potenzielles Buch-/Wasser-/Stoff-Foley; konkrete Szene/Materialaktion nicht allein aus dem Namen ableitbar. |

Die verbleibenden Kandidaten aus den genannten Familien (insbesondere UI-/Notification-Varianten) sind alternative Takes derselben groben Kategorie und keine zusätzlichen Sound-IDs. Kein Kandidat wird allein durch diese Namenszuordnung als Treffer bestätigt. Die gebündelten Hörproben bleiben **nicht blockierend**; sie dienen der späteren Auswahl und Freigabe. Technische QA-Konvertierung darf einen Kandidatenstatus nicht als Nutzer-Hörfreigabe oder Runtime-Freigabe ausgeben.

**Nächster technischer Schritt:** Aus dieser Vorauswahl nur eindeutige Takes als deduplizierte `*_NEW.wav`-Arbeitskopien bereitstellen, über `process_audio.py` technisch prüfen und die resultierenden QA-Takes je Szene/Kategorie in einer Sammel-Hörprobe mit Tracklist bündeln. Mehrdeutige Zuordnungen bleiben Rohkandidaten statt künstlich bestätigt zu werden.


## 10. QA-Verarbeitung per Workflow vorbereitet (26.12.2026)

Eine lokale Binärverarbeitung über `process_audio.py` ist in dieser Chat-Umgebung nicht ausführbar. Statt WAVs ohne bestätigte Auswahl umzubenennen oder QA-OGGs zu behaupten, wurde `.github/workflows/audio-qa-review-mix.yml` um einen expliziten `workflow_dispatch`-Pfad erweitert.

- Der Dispatch verlangt eine JSON-Liste mit `scene`, `category`, `sound_id`, `source` (relativ zu `source_candidates/free-sfx-library/`) und optional `kind` (derzeit nur `oneshot`).
- Der Workflow akzeptiert ausschließlich vorhandene WAV-Dateien innerhalb des CC0-Kandidatenarchivs, validiert Pfade und IDs und kopiert sie in einen isolierten temporären `_qa_work`-Ordner. Archivdateien werden nicht umbenannt oder überschrieben.
- `process_audio.py` erzeugt dort technische QA-OGGs und QA-Berichte. Anschließend wird **je Szene/Kategorie genau eine Sammel-Hörprobe** mit Tracklist gebaut und als 14-Tage-Artefakt bereitgestellt.
- Ein technischer QA-Status ist keine akustische oder Runtime-Freigabe. Die Matrix erhält erst nach erfolgreicher Verarbeitung und fachlicher Auswahl einen QA-Status.

Beispiel für einen gezielten Dispatch (nur ein Kandidat; die Auswahl ist vor dem Start fachlich zu bestätigen):

```json
[
  {
    "scene": "s04",
    "category": "mechanics",
    "sound_id": "s04.tent.switch",
    "source": "sfx-kit/mechanical/mechanical-switch-light.wav",
    "kind": "oneshot"
  }
]
```

Der Workflow wurde im Repository vorbereitet, aber in diesem Commit nicht ausgelöst. Daher existieren aus diesem Schritt noch keine neuen QA-OGGs oder Hörproben; alle 58 Kandidaten bleiben Rohmaterial. Die Auswahl/Verarbeitung und Matrixpflege bleiben offen.

### 10.1 Konkrete Startauswahl für den gebündelten Kandidaten-Review

Die Datei `docs/assets/audio-candidate-review-map.json` enthält eine
gezielte Startauswahl von 12 Kandidaten für 11 Szene/Kategorie-Gruppen.
Alle 12 `sound_id`-Werte wurden gegen die Bedarfsmatrix geprüft; alle
Quellpfade stammen aus dem 58er-Katalog. Bereits mit QA belegte Cues
(`s04.zipper.open/close`, `global.ui.button/error`) wurden aus der Auswahl
entfernt, damit keine unnötigen Ersatz-Takes verarbeitet werden.

Die Liste ist ausschließlich ein **Review-Input**: Sound-IDs bleiben
vorläufig, und dateinamensnahe Zuordnungen sind keine akustische Bestätigung.
Ein Kandidat für einen zusammengesetzten Cue (z. B. Tüteninhalt/Glas) deckt
nicht automatisch alle Teilereignisse ab. Die Auswahl erzeugt Sammelproben
je Szene/Kategorie; sie ist keine Runtime-Zuordnung.

Der Dispatch wurde in dieser Änderung **nicht** ausgeführt. Die grüne
Push-Ausführung `51905533810` prüfte nur den bestehenden 14-Dateien-Mix,
nicht den neuen `workflow_dispatch`-Pfad. Erst ein erfolgreicher manueller
Lauf erzeugt QA-OGGs und Hörproben. Danach bleiben akustische Auswahl,
Matrix-Freigabe und Runtime-Promotion getrennte Entscheidungen.


### 10.2 Quellenpfade technisch gegengeprüft (26.12.2026)

Die 12 Einträge aus `audio-candidate-review-map.json` wurden erneut gegen den aktuellen Git-Baum des Kandidatenarchivs geprüft: **12/12 Quelldateien vorhanden**, keine fehlenden Pfade. Zusätzlich sind **12/12 Sound-IDs** in `AUDIO_NEEDS_MATRIX.md` auffindbar. Die Auswahl umfasst weiterhin 11 Szene/Kategorie-Gruppen.

Diese Prüfung bestätigt ausschließlich Dateiexistenz und Matrix-Referenzierbarkeit. Sie bestätigt weder den akustischen Inhalt noch die Eignung für den jeweiligen Trigger. Es wurden keine WAV-Dateien abgespielt, keine QA-OGGs erzeugt und keine Hörproben gebaut.

Der vorhandene grüne Run `51905533810` ist weiterhin ein `push`-Run (nicht `workflow_dispatch`). Über die hier verfügbare GitHub-Verbindung steht keine Workflow-Dispatch-Aktion zur Verfügung; deshalb wurde kein manueller Lauf behauptet oder ausgelöst. Nächster Schritt bleibt der tatsächliche Dispatch der vollständigen Review-Auswahl, danach die getrennte fachliche Auswahl und Matrixpflege.
