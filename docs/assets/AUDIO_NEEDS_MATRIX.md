# AUDIO_NEEDS_MATRIX – Finale MVP-Sound-Bedarfsmatrix

**Stand:** 23.12.2026 · AUDIO-02-A01 · Branch `main`  
**Quellen:** `AUDIO_INVENTORY.md` (14 QA-Dateien + 180 importierte WAV-Rohkandidaten), `AUDIO_SCENE_SEQUENCE_AUDIT.md` (76 Animationsgruppen), `AUDIO_SPEC.md` (verbindliche Technik- und Materialregeln).

## Ergebnis in drei Zeilen

- **MVP-P0:** 10 Cue-Familien / 14 Dateien im Soll; 14 Dateien als technische QA-Kandidaten vorhanden, **0 hör- oder runtime-freigegeben**.
- **P0-Fehlbedarf:** **0 zusätzliche Sounddateien** für den derzeit belegten Interaktionsvertrag; fehlende Harvest-/Disposal-Bestätigungen verwenden vorhandene `ui.confirm`/`ui.error`-Cues. Zwei Footstep-Materialzuordnungen bleiben technisch zu korrigieren/zu bestätigen, erzeugen aber keinen neuen Dateibedarf.
- **Später/bedingt:** 18 zusätzliche Cue-Familien / 25 Dateien als Zielbestand. **Gesamt-Soll: 28 Cue-Familien / 39 Dateien** (14 P0 + 25 später); Rohkandidaten werden nicht als erfüllter Bedarf gezählt.

> **Zählregel:** Gezählt werden kuratierte Audio-Dateien, nicht Animationsgruppen, Trigger-Aufrufe oder bloße Dateinamen. Eine Cue-Familie kann mehrere Varianten enthalten. Die 76 geprüften Gruppen werden über gemeinsame Cue-Familien abgedeckt. Musik/Radio/TV-Programmton, Dialog/TTS und dauerhafte Szenen-Ambiences/Loops sind getrennte Medienbestände und nicht Teil dieser SFX-Dateizahl.

## 1. MVP-P0 – aktive MVP-Interaktionen und bestehende Kandidaten

| soundId | Szene | Auslöser | Kategorie | Prio (P0/später) | Dauer | Varianten | Status (QA/Rohkandidat/fehlt) | Datei | Methode |
|---|---|---|---|---|---:|---:|---|---|---|
| `footstep.wood` | S01 Growshop | Treppe zum Seedshop; ausschließlich Holz laut AUDIO_SPEC | Foley / Schritt | P0 | 0,15–0,35 s | 2 | QA | `footstep_wood_006_oneshot_QA.ogg`; `footstep_wood_007_oneshot_QA.ogg` | Bestehende Kenney-CC0-Kandidaten hören/prüfen; Trigger erst nach Materialbeleg zuordnen |
| `footstep.concrete` | S01/S05/S06, nur bestätigte Betonflächen | Gehen/Laufen auf hartem Außenboden | Foley / Schritt | P0 | 0,15–0,35 s | 2 | QA | `footstep_concrete_006_oneshot_QA.ogg`; `footstep_concrete_007_oneshot_QA.ogg` | Bestehende Kenney-CC0-Kandidaten prüfen; keine pauschale Beton-Fallback-Zuordnung |
| `tent.zip.open` | S04 Growzelt | Zelt-Reißverschluss öffnen | Foley / Mechanik | P0 | 0,5–1,2 s | 2 (kurz/lang) | QA | `tent_zipper_open_short_oneshot_QA.ogg`; `tent_zipper_open_long_oneshot_QA.ogg` | Bestehende deterministische Synthese prüfen; Länge an Aktion koppeln |
| `tent.zip.close` | S04 Growzelt | Zelt-Reißverschluss schließen | Foley / Mechanik | P0 | 0,5–1,2 s | 2 (kurz/lang) | QA | `tent_zipper_close_short_oneshot_QA.ogg`; `tent_zipper_close_long_oneshot_QA.ogg` | Bestehende deterministische Synthese prüfen; Länge an Aktion koppeln |
| `plant.seed` | S04 Growzelt | Erfolgreich Saat pflanzen | Foley / Pflanzenpflege | P0 | 0,3–0,8 s | 1 | QA | `plant_seed_oneshot_QA.ogg` | Bestehende Synthese prüfen; kein Duplikat produzieren |
| `plant.water` | S04 Growzelt | Erfolgreich gießen | Foley / Wasser | P0 | 0,4–1,0 s | 1 | QA | `water_splash_oneshot_QA.ogg` | Bestehende Synthese prüfen; kein Duplikat produzieren |
| `equipment.fan.switch` | S04 Growzelt | Lüfterbedienung erfolgreich ändern | Foley / Equipment | P0 | 0,1–0,4 s | 1 | QA | `fan_switch_oneshot_QA.ogg` | Bestehende Synthese hören; prüfen, ob Schalter- oder Regleraktion getroffen wird |
| `ui.confirm` | S01/S02/S03/S04/S09/S10 + HarvestScreen | Kauf/Equip, Bestätigung, erfolgreiche nicht-physische Aktion; Curing/Lagerung/Entsorgung | UI / Feedback | P0 | 0,15–0,5 s | 1 | QA | `ui_confirm_oneshot_QA.ogg` | Bestehende Synthese prüfen; für fehlende Harvest-Bestätigungen wiederverwenden |
| `ui.error` | S01/S02/S04 + HarvestScreen | Abgelehnte/fehlgeschlagene Aktion | UI / Feedback | P0 | 0,15–0,5 s | 1 | QA | `ui_error_oneshot_QA.ogg` | Bestehende Synthese prüfen; für Harvest-/Disposal-Fehler wiederverwenden |
| `academy.level_up` | Academy | Prüfung/Level-up erfolgreich | UI / Progression | P0 | 0,5–1,2 s | 1 | QA | `level_up_oneshot_QA.ogg` | Bestehende Synthese prüfen; nur beim echten Level-up auslösen |

**P0-Abgleich:** 10 Familien, 14 konkrete QA-Dateien (10 projekt-eigene Synthese-SFX + 4 Kenney-CC0-Footsteps). Es gibt 0 Runtime-Freigaben. Die HarvestScreen-Lücken (Curing starten/abschließen, Ernte einlagern, Überschuss/verdorbene Ernte entsorgen) sind **Integrationslücken**, keine neuen Datei-Lücken: vorhandene `ui.confirm`/`ui.error`-Cues genügen. Keine zusätzlichen Kauf-, Equip-, Dünge-, Ernte-, Slider-, Tab- oder Navigationstöne beauftragen.

### P0-Materialkorrekturen (kein zusätzlicher Dateibedarf)

- AUDIO_SPEC erlaubt Holz ausschließlich auf der Growshop-Treppe. Der bisherige S03/S04-Holz-Fallback ist falsch und muss aus dem Runtime-Mapping entfernt werden; diese Matrix ändert keinen Runtime-Code.
- Beton darf nur auf bestätigten Stadtwegen/harten Außenflächen genutzt werden. Der pauschale Fallback für S09/S10 ist kein Materialnachweis.
- Laminat und Kies sind ausdrücklich **später/bedingt** (siehe unten). Keine der 180 Rohquellen ist als verifizierter Foley-Fußschritt belegt; `tone-step-1.wav` bis `tone-step-5.wav` sind tonal und ungeeignet.

## 2. Später / bedingt – 18 zusätzliche Cue-Familien, 25 Dateien

Diese Einträge stammen aus den sichtbaren Vorgängen der 76 Animationsgruppen. Sie werden erst P0, wenn Szene, Trigger und konkrete Wiedergabe im MVP aktiviert und bestätigt sind. Dateinamen aus dem 180er-Import sind lediglich Suchtreffer; ohne Anhören/technische Prüfung bleiben sie Rohkandidaten.

| soundId | Szene | Auslöser | Kategorie | Prio (P0/später) | Dauer | Varianten | Status (QA/Rohkandidat/fehlt) | Datei | Methode |
|---|---|---|---|---|---:|---:|---|---|---|
| `footstep.laminate` | S03/S04 Innenräume | Gehen auf nachgewiesenem Laminatboden | Foley / Schritt | später | 0,15–0,35 s | 2 | fehlt | — | Eigenproduktion nach Boden-/Triggernachweis; nicht Holz wiederverwenden |
| `footstep.gravel` | S08 Stadtpark | Gehen auf Kiesweg nach S08-Aktivierung | Foley / Schritt | später | 0,15–0,35 s | 2 | fehlt | — | Eigenproduktion nach Szenenfreigabe; keine tonal benannten Rohdateien verwenden |
| `door.security` | S01 Growshop | Sicherheits-/Eingangstür öffnet/schließt, Gong bei Eintritt | Foley / Tür | später | 0,4–1,5 s | 2 | Rohkandidat | `sounds/sfx-kit/everyday-props/props-doorbell.wav`; `props-shop-bell.wav` | Rohkandidat anhören; Mechanik separat synthetisieren, falls nicht enthalten |
| `door.airlock` | S02 Seedshop | Schleusentür schließt/öffnet und verriegelt | Foley / Mechanik | später | 0,5–1,5 s | 1 | Rohkandidat | `sounds/sfx-kit/everyday-props/props-doorbell.wav` (nur falls mechanisch passend; sonst kein Match) | Kandidat nur Sicht-/Hörprüfung; ansonsten Eigenproduktion |
| `door.roll_gate` | S06 Einkaufsstraße | Rollgitter/Tür in sichtbarer Öffnungsanimation | Foley / Mechanik | später | 0,8–2,0 s | 1 | fehlt | — | Eigenproduktion nach Triggernachweis |
| `paper.handling` | S01/S06/S08 | Klemmbrett, Tütenbewegung, Buddy-Übergabe | Foley / Papier | später | 0,2–0,8 s | 2 | Rohkandidat | `sounds/sfx-kit/foley/foley-paper-slide.wav`; `foley-paper-touch.wav` | Kandidaten anhören; eine gemeinsame Familie, keine Sequenz-Dubletten |
| `fabric.rustle` | S08 Stadtpark | Buddy-/Polizei-/Passantenbewegung mit sichtbarem Kleidungsrascheln | Foley / Stoff | später | 0,2–0,7 s | 1 | Rohkandidat | `sounds/sfx-kit/foley/foley-fabric-slide.wav`; `foley-fabric-touch.wav` | Kandidat anhören; nur bei klar hörbarem Bedarf |
| `glass.handling` | S03/S06 | Glas/Tasse abstellen oder Becherkontakt; nicht TV-Programmton | Foley / Glas | später | 0,2–0,8 s | 1 | Rohkandidat | `sounds/sfx-kit/foley/foley-glass-touch.wav` | Kandidat anhören; nicht mit Glasbruch verwechseln |
| `water.drip` | S02/S04 | Sichtbares Kondenswasser-/Tropfereignis | Foley / Wasser | später | 0,2–1,4 s | 1 | Rohkandidat | `sounds/sfx-kit/everyday-props/props-drip.wav` | Kandidat anhören; nur wenn die Animation tatsächlich aktiv ist |
| `water.splash.small` | S03/S04/S06 | Roboter gießt / sichtbarer Flüssigkeits- oder Spill-Aufprall | Foley / Wasser | später | 0,3–0,8 s | 1 | Rohkandidat | `sounds/sfx-kit/everyday-props/props-splash.wav` | Gegen vorhandenes `plant.water` abgleichen; kein zweites Sample bei gleichem Vorgang |
| `pedestrian.slip` | S06 Einkaufsstraße | Passant rutscht aus und fängt sich sichtbar | Foley / Schuh-Rutsch/Recover | später | 0,3–1,0 s | 1 | fehlt | — | Eigenproduktion oder gezielte lizenzgeprüfte Quelle nach Animationsprüfung |
| `phone.notification` | S03 Wohnzimmer | Sichtbare Handy-/Tablet-Benachrichtigung | UI / Notification | später | 0,1–0,5 s | 1 | Rohkandidat | `sounds/sfx-kit/digital/digital-blip-clear.wav` | Kandidat anhören; Vibration separat nur bei sichtbarem Vibrationsereignis |
| `tv.boot` | S03 Wohnzimmer | TV startet | Foley / Elektronik | später | 0,3–1,2 s | 1 | fehlt | — | Eigenproduktion; TV-Programmton bleibt separater Medienbestand |
| `alarm.clock` | S04 Schlafzimmer | Retro-Wecker klingelt | Foley / Gerät | später | 1–3 s | 1 | fehlt | — | Eigenproduktion oder gezielter Rohquellenfund nach Sichtprüfung |
| `bin.lid` | S05 Wohnstraße | Metall-Mülleimerdeckel klappt | Foley / Metall | später | 0,3–0,9 s | 1 | fehlt | — | Eigenproduktion; mit Hundebellen als getrennte Ereignisse |
| `animal.dog.bark` | S01/S05/S08 | Hund bellt bei sichtbarer Reaktion | Tier / One-shot | später | 0,2–0,8 s | 2 | fehlt | — | Eigenproduktion oder gezielte lizenzgeprüfte Quelle |
| `animal.pigeon` | S05 Wohnstraße | Taube pickt/gurrt/Flügelschlag | Tier / One-shot | später | 0,2–1,0 s | 2 | fehlt | — | Eine geteilte Taubenfamilie; keine Datei pro Animationsgruppe |
| `vehicle.passby` | S01/S03/S05/S06 | Auto/Transporter/Bus/Roller/Fahrrad/Skateboard zieht vorbei | Verkehr / One-shot | später | 1–4 s | 3 (leicht, schwer, rollend) | fehlt | — | Gemeinsame, kuratierte Pass-by-Familien; konkrete Varianten erst nach Szenenmix festlegen |

**Soll-Zählung später:** 18 Familien / 25 Dateien (Laminat 2, Kies 2, Tür/Sicherheitsgong 2, Schleuse 1, Rollgitter 1, Papier 2, Stoff 1, Glas 1, Tropfen 1, kleiner Splash 1, Rutsch/Recover 1, Notification 1, TV-Start 1, Wecker 1, Mülleimer 1, Hund 2, Taube 2, Verkehr 3). Davon sind 8 Cue-Familien mit 10 plausiblen Rohkandidaten-Dateien aus dem Importbestand ausdrücklich **nicht QA** und reduzieren den fehlenden/zu produzierenden Bedarf erst nach Hör- und Lizenzprüfung.

## 3. Abgleich der 180 WAV-Rohkandidaten

- Import 1: 180 WAV-Dateien aus `Robj1925/free-sfx-library`, dokumentiert unter `game_assets/audio/sfx/source_candidates/free-sfx-library/`; Status bleibt **Rohkandidat / ungeprüft**.
- Für die obigen späteren Familien sind folgende dateinamensbasierte Suchtreffer plausibel: `props-doorbell.wav`, `props-shop-bell.wav`, `props-drip.wav`, `props-splash.wav`, `foley-paper-slide.wav`, `foley-paper-touch.wav`, `foley-fabric-slide.wav`, `foley-fabric-touch.wav`, `foley-glass-touch.wav`, `digital-blip-clear.wav`. Sie bleiben Rohkandidaten; Dateiname/Katalogmetadaten beweisen weder klangliche Eignung noch eine Freigabe.
- Kein bestätigter zusätzlicher Fußschritt-Treffer. Die fünf `tone-step-*.wav`-Dateien sind tonal, keine Foley-Footsteps. Keine weiteren Schritte importieren.
- Import 2 (PlinkFX-Auswahl): fehlgeschlagen, **0 Dateien übernommen**; Auswahlregex fand keine passenden Katalogeinträge. Kein zusätzlicher Kandidat.
- Keine WAV-Datei wurde konvertiert, kopiert, bearbeitet oder in QA/Runtime promotet. Keine weiteren Downloads oder Produktion in AUDIO-02-A01.

## 4. Abdeckung der 76 Animationsgruppen und Ausschlüsse

Die 76 Gruppen aus `AUDIO_SCENE_SEQUENCE_AUDIT.md` werden auf die oben definierten gemeinsamen Familien bzw. getrennte Medienbestände abgebildet:

- **S01 Growshop (24):** Schritte, Verkehr/Pass-by, DWC-/Ventilator-/Befeuchter-Loops, Katze, Tür/Gong, Papier/Klemmbrett, Shopkeeper-Voice. Statische/Idle-Posen bleiben stumm.
- **S02 Seedshop (3 + Zustandsbilder):** Tür-/Schleusenmechanik, geteilte Katzenfamilie und Ventilator-/Geräte-Loops.
- **S03 Wohnzimmer (18):** Roboter-/Wisch-Loop (separater Loop-Bestand), Telefonbenachrichtigung, TV-Start, geteilte Verkehr-/Schritte, Glas-/Tee-Foley; TV-Inhalte, Voice und Programmton bleiben Medien/Voice.
- **S04 Schlafzimmer/Growzelt (3 + Sequenzen):** bestehende Zipper-, Saat-, Wasser- und Fan-Cues; Tropfen-/Geräte-Loops; Wecker nur beim tatsächlichen Klingeln. Sechs Zipper-Frames sind ein Ereignis, keine sechs Dateien.
- **S05 Wohnstraße (6):** Mülleimerdeckel, Hund, Taube, geteilte Schritte und Verkehr; Wetter-Overlays nur bei aktivem Wetterzustand.
- **S06 Einkaufsstraße (5):** Papier/Spill, Rutsch-/Recover nur bei aktiver Animation, Bus-/Fahrrad-Pass-by und Rollgitter nur bei echter Bedienung.
- **S08 Stadtpark (17):** Kies-Schritte, Buddy-/Polizei-Stoff-Foley, Übergabe/Papier, Hund/Tiere, Park-Loops und Stealth-Statuswechsel erst bei aktivierter Mechanik.

**Nicht in den 39 SFX-Dateien enthalten:** Ambience- und Geräte-Dauerloops (Park Tag/Nacht, Vögel/Wind/Grillen, DWC, Ventilatoren, Luftbefeuchter, Diffuser, Kamin, Saugroboter), TV-Programm-/Sport-/Musik-/Wetterton, Dialog/TTS, Musik/Radio sowie UI-Idle-/Hover-/Slider-/Tab-Sounds. Das Audit führt diese Vorgänge, AUDIO-02-Scope und AUDIO_SPEC führen sie jedoch in getrennten Medien-/Loop-Beständen. Keine statische Grafik, Licht-Overlay, Statusanzeige, Idle-Pose oder passive Simulation erhält automatisch einen Sound.

## 5. Verbindliche Qualitäts- und Freigaberegeln

- Kuratierte One-Shots: mono, 44,1 kHz, OGG/Vorbis; deterministische WAV-Quelle, SHA-256 und Lizenz/Quelle je Datei dokumentieren.
- Pegel nach Stille-Trim: RMS-Ziel −22 dBFS; Gain maximal +18 dB; Peak-Obergrenze −3 dBFS. Processor-Version in Hash-/QA-Ledger dokumentieren.
- Zielnamen: `<sound_id>_<variant>_QA.ogg`, lowercase `snake_case`; keine Zufallsnummern aus Upstream-Dateinamen übernehmen.
- Rohkandidat ≠ QA ≠ Nutzer-Hörfreigabe ≠ Runtime-Freigabe. Der vorhandene 14er Review-Mix ist eine Hörhilfe, keine Freigabe.
- Zuerst Matrix durch Nutzer bestätigen. Danach pro freigegebener Familie einen repräsentativen Kandidaten erzeugen/prüfen, Hörvergleich abwarten, erst danach Varianten produzieren. Keine _OK-Promotion ohne ausdrückliche Nutzer-Hörfreigabe.
- Bekannter offener technischer Befund: `process_audio.py` misst den RMS vor `silenceremove`; vor einer neuen QA-Batch-Erzeugung muss diese Reihenfolge separat mit Regressionstest korrigiert werden.

## 6. Offene Nutzerentscheidungen

1. **Priorität:** Sind die 18 späteren Familien zunächst vollständig aus dem MVP ausgeschlossen, oder sollen einzelne davon (z. B. Türgong, Hund/Taube, Verkehr) für den ersten spielbaren Szenenstand vorgezogen werden?
2. **Footsteps:** Ist der tatsächliche Growshop-Treppenboden Holz und welche S01/S05/S06-Flächen sind nachweislich Beton? Laminat/Kies erst nach Materialbestätigung.
3. **Rohkandidaten:** Sollen die oben genannten CC0-Rohkandidaten nach einer Hörprüfung bevorzugt werden, oder bleibt Eigenproduktion der Standard?
4. **Stil:** Soll Foley eher realistisch/natürlich oder bewusst leicht überzeichnet im Comic-Spielstil gemischt werden?

---

**Abgrenzung:** Diese Datei erledigt AUDIO-02-A01 (Bedarfs-Matrix) ausschließlich dokumentarisch. Keine Produktion, kein Download, keine Runtime-Änderung und keine Nutzer-Hörfreigabe. AUDIO-02-A02/A03 bleiben gesperrt bis zur Matrixentscheidung.
