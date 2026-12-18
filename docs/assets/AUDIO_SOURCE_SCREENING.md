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
