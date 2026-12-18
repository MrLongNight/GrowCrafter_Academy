# Audio-Inventur – GrowCrafter Academy

**Stand:** 18.12.2026 · A01-Szenenabgleich  
**Geltungsbereich:** SFX-One-Shots für die zehn kanonischen Szenen, ihre belegten Runtime-Interaktionen sowie ausdrücklich dokumentierte, aber noch nicht aktive Szenen-Trigger.  
**Verbindliche Reihenfolge:** A01-Matrix → Nutzerfreigabe → A02-Quellen-/Runner-Benchmark → gesonderte Produktionsfreigabe → A03-Produktion/Integration.

> **Freigabesperre:** Diese Datei ist eine Bedarfs- und Bestandsmatrix, keine Produktionsfreigabe. Bis zur ausdrücklichen Nutzerfreigabe werden keine neuen Sounds massenhaft generiert, keine externen Dateien heruntergeladen/importiert und keine QA-Datei nach `_OK` oder in Runtime promoviert.

## 1. Bestätigter Ist-Bestand

Quelle für die dateigenauen Fakten ist `game_assets/audio/sfx/assets_meta.json` (14 Einträge, alle Status `QA`) sowie `original_mvp_sfx_sources.json` (10 projekt-eigene Synthesequellen).

| Bestand | Anzahl | Status / Herkunft |
|---|---:|---|
| Projekt-eigene Synthese-One-Shots | 10 | QA; deterministische Eigenproduktion, keine Drittanbieter-Samples |
| Footsteps Holz | 2 | QA; Kenney Impact Sounds 1.0, CC0-1.0 |
| Footsteps Beton | 2 | QA; Kenney Impact Sounds 1.0, CC0-1.0 |
| **Gesamt** | **14** | **QA-only; keine Nutzer-Hörfreigabe und keine Runtime-Freigabe** |

Die zehn Synthese-Sounds sind: Zipper öffnen/schließen jeweils kurz/lang (4), UI-Bestätigung (1), UI-Fehler (1), Level-up (1), Saat pflanzen (1), Wasser-Splash (1), Lüfter-Schalter (1).

Die vier Footstep-Dateien sind `footstep_wood_006_oneshot_QA.ogg`, `footstep_wood_007_oneshot_QA.ogg`, `footstep_concrete_006_oneshot_QA.ogg` und `footstep_concrete_007_oneshot_QA.ogg`.

**Abweichende ältere Bestandsangaben:** `AUDIO_RADIO_IMPLEMENTATION_PLAN.md` nennt 40 SFX + 5 Musiktracks als QA-Bestand und beschreibt weitere historische Pakete. Das aktuelle `assets_meta.json` belegt für den hier geprüften zentralen SFX-Bestand 14 Datensätze. Ein separater älterer Lizenzregister-Eintrag nennt 30 zusätzliche SFX mit ungeklärter Einzeldatei-Provenienz. Diese 30 Dateien sind ausdrücklich nicht als freigegebener oder sauber zuordenbarer Bestand zu zählen; vor jeder späteren Verwendung ist eine dateiweise Provenienzprüfung nötig. Musik/Radio ist kein Bestandteil dieser SFX-Matrix.

## 2. Szenenübergreifende SFX-Bedarfs-Matrix

**Statusbegriffe**
- **QA vorhanden:** Datei ist im zentralen QA-Metadatenregister vorhanden, aber nicht auditiv oder für Runtime freigegeben.
- **Code-Trigger vorhanden:** Der aktuelle Code ruft den Cue an der genannten Aktion auf.
- **Fehlt:** Für einen belegten oder als MVP-relevant identifizierten Vorgang existiert kein passender QA-Sound.
- **Bedingt / später:** Nur bei Aktivierung der betreffenden Szene oder des beschriebenen Gameplay-Flows; keine aktuelle Produktionsfreigabe.
- **Konflikt / Klärung:** Dokumentation und Code bzw. zwei Spezifikationen widersprechen sich.

| Sound-ID / Familie | Szene(n) | Auslöser / Event | Kategorie | Prio | Ziel-Dauer | Varianten | Stil-/Qualitätsziel | Bestand / Status | Bestehende Datei(en) | Produktionsmethode / Entscheidung |
|---|---|---|---|---|---:|---:|---|---|---|---|
| `SFX_FOOTSTEP_WOOD` | S01 Growshop-Treppe → S02 Seedshop; derzeit außerdem S03/S04 laut Code | Einzelner Schritt während Tap-to-Walk | Bewegung / Foley | MVP-P0 | 0,08–0,30 s je Schritt | 2 | Glaubwürdiger Holz-/Treppenkontakt, zwei klar unterscheidbare Takes, keine übertriebene Bassigkeit | QA vorhanden; Zuordnung teilweise widersprüchlich | `footstep_wood_006_oneshot_QA.ogg`, `footstep_wood_007_oneshot_QA.ogg` | Vorhandene Takes auditiv prüfen; keine Duplikate. Code-Zuordnung S03/S04 gegen Spezifikation „Holz nur Growshop-Treppe“ klären. |
| `SFX_FOOTSTEP_CONCRETE` | S05/S06 Straßenübergänge und sonstige harte Außenflächen; aktuell WorldStage-Default für alle übrigen Szenen | Einzelner Schritt während Tap-to-Walk | Bewegung / Foley | MVP-P0 | 0,08–0,30 s | 2 | Trockener, klarer Beton-/Pflasterkontakt, zwei unterschiedliche Takes | QA vorhanden; Default-Zuordnung zu Innenräumen ungeprüft | `footstep_concrete_006_oneshot_QA.ogg`, `footstep_concrete_007_oneshot_QA.ogg` | Vorhandene Takes auditiv prüfen; tatsächliche Bodenmaterialien je Szene festlegen, nicht pauschal Beton zuweisen. |
| `SFX_TENT_ZIP_OPEN` | S04 Schlafzimmer / Growzelt | Zelt öffnen bzw. Übergang in die Growzelt-Innenansicht | Interaktion / Foley | MVP-P0 | kurz 0,3–0,6 s; lang 0,7–1,2 s | 2 | Mechanischer Zipper mit Stoffzug, klarer Start/Ende, kein künstlicher Ton-Sweep | QA vorhanden; Code-Trigger vorhanden | `tent_zipper_open_short_oneshot_QA.ogg`, `tent_zipper_open_long_oneshot_QA.ogg` | Vorhandene Eigenproduktion anhören; keine Neuauflage vor Nutzerfeedback. |
| `SFX_TENT_ZIP_CLOSE` | S04 Schlafzimmer / Growzelt | Growzelt schließen | Interaktion / Foley | MVP-P0 | kurz 0,3–0,6 s; lang 0,7–1,2 s | 2 | Eigenständige Schließbewegung, nicht bloß umgekehrtes Öffnen | QA vorhanden; Code-Trigger vorhanden | `tent_zipper_close_short_oneshot_QA.ogg`, `tent_zipper_close_long_oneshot_QA.ogg` | Vorhandene Eigenproduktion anhören; Varianten nicht vervielfältigen. |
| `SFX_SEED_PLANT` | S04 Growzelt | Erfolgreiche Saat-/Pflanzaktion | Gameplay / Foley | MVP-P0 | 0,4–1,0 s | 1 | Erde bewegen, Saat einsetzen und leicht bedecken; leise, nah und organisch | QA vorhanden; Code-Trigger vorhanden | `plant_seed_oneshot_QA.ogg` | Vorhandene Eigenproduktion anhören; nur bei klarer Lücke später gezielt ersetzen/ergänzen. |
| `SFX_WATER_SPLASH_SOIL` | S04 Growzelt; ggf. weitere aktive Pflanzenpflege-Ansichten | Erfolgreiche Gießaktion | Gameplay / Foley | MVP-P0 | 0,5–1,5 s | 1 | Wasser auf Substrat/Erde, kein Pool-/Wasserbecken-Splash | QA vorhanden; Code-Trigger vorhanden | `water_splash_oneshot_QA.ogg` | Vorhandene Eigenproduktion anhören und auf „Wasser auf Erde“ prüfen. |
| `SFX_FAN_SWITCH` | S04 Growzelt | Lüfter-Schalter / Lüftergeschwindigkeit erfolgreich ändern | Geräte-Interaktion | MVP-P0 | 0,08–0,25 s | 1 gemeinsamer Cue | Physischer Schalter-Klick, prägnant und unaufdringlich | QA vorhanden; Code-Trigger vorhanden | `fan_switch_oneshot_QA.ogg` | Vorhandenen Cue anhören. Kein Motor-Loop und keine Start/Low/Mid/High/Stop-Soundfamilie im aktuellen v6-MVP; ältere Planfassung ist insoweit nicht maßgeblich. |
| `SFX_UI_CONFIRM` | S01 Growshop, S02 Seedshop; Academy in S03 / aus anderen Academy-Einstiegen | Erfolgreicher Kauf-/Equip-Vorgang bzw. bestätigter positiver Academy-Abschluss | UI / Feedback | MVP-P0 | 0,12–0,45 s | 1 | Warm, eindeutig positiv, zurückhaltend; darf nicht wie Level-up klingen | QA vorhanden; Code-Trigger vorhanden | `ui_confirm_oneshot_QA.ogg` | Vorhandenen Cue anhören; gemeinsamer Cue ist beabsichtigt, keine Shop-Duplikate. |
| `SFX_UI_ERROR` | S01 Growshop, S02 Seedshop, Academy | Fehlgeschlagener Kauf oder nicht bestandene Prüfung | UI / Feedback | MVP-P0 | 0,15–0,55 s | 1 | Verständliches negatives Feedback ohne Alarm-/Strafgefühl | QA vorhanden; Code-Trigger vorhanden | `ui_error_oneshot_QA.ogg` | Vorhandenen Cue anhören; keine separaten Shop-Fehlerduplikate. |
| `SFX_LEVEL_UP` | Academy / S03 und Academy-Einstiege | Erfolgreich bestandene Prüfung bzw. Fortschrittsereignis, an dem der Code `levelUp` auslöst | UI / Fortschritt | MVP-P0 | 0,3–1,0 s | 1 | Klarer Fortschrittsmoment, positiv, nicht übermäßig triumphal | QA vorhanden; Code-Trigger vorhanden | `level_up_oneshot_QA.ogg` | Vorhandenen Cue anhören; vom normalen UI-Confirm unterscheidbar halten. |
| `SFX_HARVEST_ACTION` | S04 Growzelt / Ernte-Flow; Ernteansicht | Erfolgreiche Ernte / Ernte wird übernommen | Gameplay / Foley | MVP-P0, Soundbedarf offen | 0,5–1,5 s | zunächst 1 | Dezenter Pflanzen-/Scheren-/Materialkontakt; kein überzeichnetes Zerschneiden | Fehlt; Harvest-Flow existiert, aber kein entsprechender AudioCue nachgewiesen | — | Erst nach Matrixfreigabe einen Kandidaten je Familie; konkreten UI-/Event-Trigger mit GAME-04 klären. |
| `SFX_POST_HARVEST_STAGE` | Ernteansicht: Trocknung → Curing → Lagerung | Erfolgreicher manueller Phasenabschluss / Einlagern | Gameplay / Interaktion | MVP-P0, Soundbedarf offen | 0,2–0,8 s | zunächst 1 gemeinsamer Kandidat; Aufteilung nur bei hörbarem Nutzen | Leise Material-/Behälterinteraktion, nicht für jeden Simulations-Tick | Fehlt; Post-Harvest-Flow existiert, kein AudioCue nachgewiesen | — | Trigger und Zahl der tatsächlich manuellen Aktionen mit GAME-04 klären; keine Sounds für automatische Zeitfortschritte. |
| `SFX_DISPOSAL_CONFIRM` | S10 Entsorgungs-Flow (aktuell Route/Flow noch nicht als eigenständige SFX-Anbindung nachgewiesen) | Erfolgreich bestätigte gesetzeskonforme Überschuss-/Abfallentsorgung | Gameplay / UI | MVP-P0, Soundbedarf offen | 0,2–0,8 s | zunächst 1 | Neutraler, eindeutiger Abschluss; keine Comedy-/Belohnungsanmutung | Fehlt; kein dedizierter Trigger im aktuellen AudioCue-Vertrag | — | Mit GAME-04 klären, ob vorhandener UI-Confirm genügt oder eine eigene Aktion hörbar sein muss. Keine Doppelbestätigung. |
| `SFX_DISPOSAL_ERROR` | S10 Entsorgungs-Flow | Entsorgung nicht möglich / Validierung schlägt fehl | UI / Feedback | MVP-P0, bedingt | 0,15–0,55 s | 1, nur falls eigener Trigger nötig | Bestehender UI-Error-Stil | Kein dedizierter Cue; generischer UI-Error vorhanden | `ui_error_oneshot_QA.ogg` | Vorhandenen UI-Error wiederverwenden, falls dieselbe Fehlersemantik gilt; kein Duplikat ohne Bedarf. |
| `SFX_PHONE_PING` | S08 Stadtpark | Handy-/Ping-Requisite bzw. Ereignis im Park-Szenario | Interaktion / UI | Später / bedingt | 0,1–0,5 s | 1 | Dezenter kurzer Handy-Ping, keine Benachrichtigungsserie | Nur in S08-Integrationsguide dokumentiert; Szene nicht Runtime-synchronisiert | — | Nicht produzieren, bis S08-Gameplay/Trigger tatsächlich aktiviert und freigegeben ist. |
| `SFX_PAPER_BAG_RUSTLE` | S08 Stadtpark | Papiertüten-Übergabe / Requisite 28 R2 | Foley / Objekt | Später / bedingt | 0,3–0,9 s | 1–2 | Papier-/Papiertütenrascheln, kurze Bewegung | Nur dokumentierter S08-Trigger | — | Später gezielte Foley-Aufnahme oder Eigenproduktion; nicht mit allgemeinem Stoffrascheln gleichsetzen. |
| `SFX_COIN_CLINK` | S08 Stadtpark | Münz-Requisite / Übergabe | Foley / Objekt | Später / bedingt | 0,1–0,4 s | 1–2 | Kleine Metallmünzen, dezenter Kontakt | Nur dokumentierter S08-Trigger | — | Nur bei aktivem, freigegebenem Gameplay; keine generische Shop-Kauf-SFX. |
| `SFX_FOOTSTEP_GRAVEL` | S08 Stadtpark | Schritte auf Park-Kiesweg | Bewegung / Foley | Später / bedingt | 0,08–0,35 s | 2 | Naher, körniger Kieskontakt; zwei verschiedene Takes | Vorgemerkt, nicht vorhanden; S08-Guide nennt Trigger, S08 noch nicht Runtime-synchronisiert | — | Eigenständige Kiesoberfläche; Holz/Beton nicht als Ersatz verwenden. |
| `SFX_STEALTH_SUSPICION` | S08 Stadtpark | Verdachtszustand / Beobachtung durch Streife oder Zeugen | Gameplay / Feedback | Später / bedingt | 0,2–0,8 s | 1 | Subtiles Spannungsfeedback, nicht musikalisch | Nur dokumentierter S08-Trigger | — | Erst nach bestätigter Spielmechanik und Triggerdefinition; kein allgemeines Alarmgeräusch vorziehen. |
| `SFX_STEALTH_ALERT` | S08 Stadtpark | Spieler wird im Lichtkegel erkannt / Alarmzustand | Gameplay / Feedback | Später / bedingt | 0,3–1,0 s | 1 | Deutlich, aber kurz; vom Suspicion-Cue klar unterscheidbar | Nur dokumentierter S08-Trigger | — | Erst nach aktivem S08-Gameplay; kein Duplikat zu UI-Error oder Controller-Alarm. |
| `SFX_COMEDY_WHISTLE_INNOCENT` | S08 Stadtpark | Buddy-Alex-Stealth-/Unschuldig-Pfeifen-Animation | Character / Comedy | Später / bedingt | 0,5–1,5 s | 1 | Kurzes natürliches Pfeifen, stilistisch passend, kein Jingle | Nur dokumentierter S08-Trigger | — | Nur produzieren, wenn die Animation im aktiven Gameplay ausgelöst wird. |
| `SFX_FLASHLIGHT_CLICK` | S08 Stadtpark | Taschenlampe der Nachtstreife ein-/ausschalten | Geräte-Interaktion | Später / bedingt | 0,08–0,3 s | 1 | Mechanischer Schalter/Klick, nicht mit Lüfterschalter verwechselbar | Nur dokumentierter S08-Trigger | — | Erst nach S08-Aktivierung; vorhandenen Fan-Switch nicht ungeprüft wiederverwenden. |
| `SFX_COMEDY_BIRD_FLYBY` | S08 Stadtpark | Amsel-/Vogel-Flyby-Overlay | Welt / Tier | Später / bedingt | 0,4–1,5 s | 1 | Kurzer Flügelschlag/Vogelbewegung, kein Ambient-Loop | Nur dokumentierter S08-Trigger | — | Nur bei aktivem Overlay/Trigger; kein generischer Vogel-Ambience-Loop. |
| `SFX_FOOTSTEP_LAMINATE` | Innenräume mit nachgewiesenem Laminatboden, nach Szenen-/Materialprüfung | Schritte auf Laminat | Bewegung / Foley | Später / bedingt | 0,08–0,30 s | 2 | Harte, leicht hohle Laminat-Tritte; nicht als Holz deklarieren | Vorgemerkt, fehlt | — | Zwei echte Laminat-Takes; erst nach Bestätigung der Bodenmaterialien und aktiven Laufwege. |
| `SFX_FOOTSTEP_GRAVEL` | S08 Parkweg | Schritte auf Kies | Bewegung / Foley | Später / bedingt | 0,08–0,35 s | 2 | Körnig, nah, variabel | Vorgemerkt, fehlt; siehe S08-Eintrag oben | — | Einmalige Soundfamilie, nicht doppelt zählen; an S08-Gameplay koppeln. |

### 2.1 Szenenabdeckung und derzeitige Lücken

| Kanonische Szene | Belegte aktuelle / geplante SFX | Einordnung |
|---|---|---|
| S01_growshop | Footsteps (aktuelle WorldStage-Zuordnung), UI-Confirm, UI-Error bei Kauf/Equip | P0; Bodenmaterial-/Schrittzuordnung prüfen |
| S02_seedshop | Footsteps (aktuelle WorldStage-Zuordnung), UI-Confirm, UI-Error bei Saatgutkauf | P0; Bodenmaterial-/Schrittzuordnung prüfen |
| S03_wohnzimmer | Footsteps (Code ordnet derzeit Holz zu); Academy-Feedback beim Lernen/Prüfen | P0; Holzzuordnung widerspricht bisherigem Inventarzweck |
| S04_schlafzimmer_growzelt | Footsteps (Code ordnet derzeit Holz zu), Zelt auf/zu, Saat pflanzen, Gießen, Lüfterschalter; Harvest-/Post-Harvest-Events ohne nachgewiesenen Cue | P0; größter aktueller Gameplay-SFX-Bereich |
| S05_stadtstrasse_01 | Aktuell WorldStage-Fallback Footsteps Beton | Bedingt; konkrete Boden-/Hotspot-Trigger prüfen, keine weiteren belegten SFX |
| S06_stadtstrasse_02 | Aktuell WorldStage-Fallback Footsteps Beton | Bedingt; konkrete Boden-/Hotspot-Trigger prüfen, keine weiteren belegten SFX |
| S07_balkon | Keine dedizierten SFX-Trigger in den geprüften aktuellen Code-/Inventarquellen nachgewiesen | Keine neue Produktion ohne konkreten Gameplay-Trigger |
| S08_stadtpark | Kies-Footsteps und zehn weitere dokumentierte SFX-/Comedy-Trigger; zwei Ambience-Zustände in älterem Szenenguide | Später/bedingt; Szene hat 163 freigegebene Quelldateien, aber laut v6 noch keinen Runtime-Sync |
| S09_job_lager | Keine dedizierten SFX-Trigger in den geprüften aktuellen Code-/Inventarquellen nachgewiesen | Job-/Schicht-Feedback erst nach konkretem Eventvertrag; generische Sounds nicht vorwegnehmen |
| S10_entsorgung | Entsorgungsabschluss/-fehler als Bedarf; aktueller Flow liegt im Harvest-/Disposal-Bereich, kein eigener AudioCue nachgewiesen | P0-Integrationslücke; generischen UI-Cue wiederverwenden, falls ausreichend |

## 3. Bewusste Ausschlüsse und Scope-Konflikte

- **Keine Musik, Radio, Sonic-Logos, Jingles oder TTS.** Diese sind kein Bestandteil der AUDIO-02-SFX-Produktion in diesem Auftrag.
- **Keine Ambience-Loops oder Roomtones in diesem A01-SFX-Paket.** Das v6-Fachmandat schließt Musik/Radio/Ambience/TTS ausdrücklich aus. Ältere Dokumente (`ASSETS.md`, `ASSET-STRUCTURE-AUDIT.md`, `AUDIO_RADIO_IMPLEMENTATION_PLAN.md`) nennen dagegen Growroom-Fan-Ambience und Roomtones als offene Assets. Dieser Dokumentationskonflikt muss die zentrale Koordination entscheiden; AUDIO-02 setzt ihn nicht eigenmächtig um.
- **Keine Lüftermotor-Loops oder Rotorstufen.** Im v6-Inventar ist der Schalter-Cue der belegte MVP-Trigger; Motor-Audio ist ausdrücklich nicht vorgesehen.
- **Keine pauschalen Tür-, Glas-, Fall-, Ernte-, Dünger-, Controller- oder Geräte-Cues**, solange kein konkreter aktiver Trigger belegt ist. Harvest, Post-Harvest und Entsorgung sind als gezielte P0-Lücken oben separat ausgewiesen, weil diese MVP-Flows existieren.
- Keine Gras-Footsteps, weil kein eigener aktiver Spielbereich/Trigger belegt ist.
- Laminat und Kies bleiben bedingt, solange die tatsächlichen Laufwege/Szenen aktiviert und Materialzuordnungen bestätigt sind.
- Keine SFX für reine Simulations-Ticks, automatische Phasenfortschritte oder UI-Elemente ohne echte Spieleraktion.
- Keine doppelte Zählung von `SFX_FOOTSTEP_GRAVEL`: Der S08-Szenen-Trigger und die allgemeine Oberflächenfamilie sind derselbe Bedarf.

## 4. Technische und Freigabevorgaben

- Runtime-Format: mono, 44,1 kHz, OGG/Vorbis.
- Deterministische WAV-Quelle mit Generatorversion und SHA-256; gleicher Seed + gleiche Version = identische Quelle.
- One-Shots: RMS-Ziel -22 dBFS, maximale Verstärkung +18 dB, Peak-Ceiling -3 dBFS; Stille trimmen und dekodierte Ausgabe prüfen.
- Foley cue-spezifisch aus plausiblen Transienten, Materialbett und Resonanz/Abklingen aufbauen; keine pauschale Einheits-Hüllkurve.
- Vier unabhängige SFX-Player und bestehende Round-Robin-Zuteilung bleiben erhalten.
- Technische QA, Lizenz-/Provenienzprüfung, Runtime-Freigabe und Nutzer-Hörfreigabe sind getrennte Status.
- Keine `_OK`-Promotion und keine Runtime-Aufnahme ohne ausdrückliche Nutzer-Hörfreigabe.
- Die aktuelle Runtime-Cue-API in `lib/app/audio_service.dart` kennt 10 Familien. Die UI/Gameplay-Anbindung belegt aktuell Shop-Confirm/Error, Academy-Confirm/Error/Level-up, Growroom-Zipper, Saat pflanzen, Gießen, Lüfterschalter und WorldStage-Footsteps. Die in S08 dokumentierten Ereignisse sind dort nicht als Runtime-Cues belegt.

## 5. Quellen-/Runner-Vorbefunde (A02 noch nicht gestartet)

- `docs/assets/FREESOUND_SOURCES.md` ist ein Quellenregister, kein Importnachweis. Kandidaten, Seiten-Lizenzangaben und technische Angaben müssen unmittelbar vor einem späteren Import erneut auf der Originalseite verifiziert werden.
- Ein Teil der Freesound-Kandidaten ist laut Register login-/download-gated; solche Einträge sind kein reproduzierbarer Beschaffungsweg, solange kein echter Download ohne Zugangshürde nachgewiesen ist.
- Die im Register genannten Vinish.dev-Kandidaten sind als CC BY 4.0 mit Attribution beschrieben; die bloße Downloadbeschreibung ersetzt weder einen echten Beispieldownload noch das Anhören/Prüfen des konkreten Sounds.
- SFXMint ist laut Quellenregister ausgeschlossen. CC BY-NC und unklare Lizenzen bleiben ausgeschlossen.
- Die vorhandene Eigenproduktion über `.github/workflows/audio-build-original-mvp-sfx.yml` ist der reproduzierbare technische Fallback. Sie erzeugt zehn projekt-eigene Kandidaten und QA-Ausgaben, keine Nutzerfreigabe.
- **A02 wurde noch nicht ausgeführt:** Es wurden in diesem Arbeitsschritt keine Anbieter neu getestet, keine Downloads ausgelöst und keine Runner geändert.

## 6. Offene Entscheidungen vor A02 / A03

1. Matrixfreigabe: Sind die aufgeführten MVP-P0-Lücken Harvest, Post-Harvest und Disposal als eigene hörbare Aktionen gewünscht, oder genügt dort der vorhandene UI-Confirm?
2. Footstep-Mapping: Welche realen Bodenmaterialien gelten in S01–S07 und S09–S10? Insbesondere widerspricht die aktuelle Codezuordnung (S03/S04 = Holz) der bisherigen Inventarregel (Holz ausschließlich Growshop-Treppe).
3. S08-Scope: Bleiben alle S08-spezifischen One-Shots bis zur Runtime-/Gameplay-Aktivierung zurückgestellt? Das entspricht der v6-Abhängigkeit, muss aber als Priorisierung bestätigt werden.
4. Ambience-Konflikt: Sollen die in älteren Dokumenten genannten Roomtones/Growroom-Fan-Beds außerhalb dieses AUDIO-02-SFX-Auftrags bleiben? v6 verbietet ihre Bearbeitung in diesem Workstream.
5. Alte SFX-Bestände: Sollen die 30 zusätzlichen QA-Dateien mit ungeklärter Einzeldatei-Provenienz separat auditiert werden, oder bleiben sie vollständig unberücksichtigt/archiviert?
6. Freigabestufen: Matrixfreigabe ist keine Produktionsfreigabe. Nach Matrixfreigabe wird A02 separat berichtet; A03 beginnt erst nach einer weiteren expliziten Produktionsfreigabe.

## 7. Referenzdateien

- `docs/implementation/MVP-Implementierungsplan.md` (v6; AUDIO-02-A01 bis A03)
- `docs/assets/AUDIO_SPEC.md`
- `game_assets/audio/sfx/assets_meta.json`
- `game_assets/audio/sfx/original_mvp_sfx_sources.json`
- `game_assets/audio/sfx/kenney_impact_footsteps_sources.json`
- `docs/assets/FREESOUND_SOURCES.md`
- `lib/app/audio_service.dart`
- `lib/ui/game/world_stage_screen.dart`
- `lib/ui/game/grow_room_screen.dart`
- `lib/ui/shop/dmi_growshop_screen.dart`
- `lib/ui/shop/seedshop_screen.dart`
- `lib/ui/academy/academy_screen.dart`
- `game_assets/scenes/S08_stadtpark/INTEGRATION_GUIDE.md`

---
**A01-Ergebnis:** Matrix erstellt und gegen den aktuellen zentralen SFX-Metadatenbestand, AudioCue-Vertrag, relevante Call-Sites und S08-Integrationsguide abgeglichen. Produktion/Beschaffung bleibt bis zur Nutzerfreigabe gesperrt.
