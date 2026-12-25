# AUDIO_INVENTORY – GrowCrafter Academy (MVP)

**Stand:** 19.12.2026 · AUDIO-02-A01 · Branch `main`  
**Zweck:** Prüffähige Übersicht: Was braucht das MVP hörbar, was existiert bereits, wo fehlt ein Sound und was ist nur für spätere Szenen vorgemerkt.  
**Scope:** Spieleraktions-SFX / One-Shots. Musik, Radio, Ambience-Loops und TTS sind laut Implementierungsplan v6 nicht Teil dieses Workstreams.

 > **Wichtig:** `QA` bedeutet technische Kandidatendatei – nicht angehört, nicht vom Nutzer freigegeben und nicht in Runtime. Zusätzlich existiert seit 19.12.2026 ein separater Quellenbestand mit 180 importierten WAV-Dateien. Diese sind Roh-/Quellenkandidaten, nicht automatisch geprüft, nicht Teil des 14-Dateien-QA-Registers und nicht in Runtime.

## 0. Die zwei entscheidenden Zahlen

**14 QA-Dateien registriert · 0 Runtime-Freigaben · finale Soll-Zahl noch in Ermittlung.**

| Kennzahl | Stand |
|---|---:|
| Registrierte QA-Dateien | **14** |
| Runtime-freigegebene Dateien | **0** |
| Geprüfte Animationsgruppen in Szenenassets | **76** |
| Finale benötigte Audio-Dateien | **noch nicht abschließend gezählt** |

Die vollständige Zuordnung der Bildsequenzen zu Sounds steht in [AUDIO_SCENE_SEQUENCE_AUDIT.md](AUDIO_SCENE_SEQUENCE_AUDIT.md). Die frühere 48-Dateien-Schätzung ist ausdrücklich vorläufig und darf nicht als vollständiger Projektbedarf verwendet werden. Die 180 importierten WAV-Rohkandidaten sind noch nicht geprüft und zählen nicht als vorhandene Spielsounds.

## 1. Kurzüberblick

| Kennzahl | Stand |
|---|---:|
| QA-Dateien im zentralen SFX-Register | **14 registriert; Sollbestand in Ermittlung** |
| Davon projekt-eigene Synthese-SFX | 10 |
| Davon Footsteps aus Kenney Impact Sounds (CC0-1.0) | 4 |
| Nutzer-Hörfreigaben | **0** |
| Noch fehlende Dateien | **noch nicht abschließend gezählt** |
| Freigegebene SFX in Runtime | **0** |
| Im AudioService definierte Cue-Familien | 10 |
| Zusätzliche Runtime-Feedback-Lücken mit vorhandenen Cue-Familien | siehe Abschnitt 4 |

**Quellen für die Bestandszahlen:** `game_assets/audio/sfx/assets_meta.json`, `original_mvp_sfx_sources.json`, `kenney_impact_footsteps_sources.json`, `lib/app/audio_service.dart`. Das Verzeichnis `game_assets/runtime/audio/sfx/` enthält derzeit nur `.gitkeep`; es liegen dort keine freigegebenen SFX-Dateien.

## 2. Bereits vorhandene Sounds – nach Funktion sortiert

| Funktion | Vorhandene QA-Dateien | Menge | Tatsächliche Verwendung im Code | Bewertung |
|---|---|---:|---|---|
| Bewegung – Holz | `footstep_wood_006_oneshot_QA.ogg`, `footstep_wood_007_oneshot_QA.ogg` | 2 | WorldStage: S03 Wohnzimmer und S04 Growzelt | QA; AUDIO_SPEC erlaubt Holz ausschließlich auf der Growshop-Treppe; S03/S04-Mapping ist zu korrigieren |
| Bewegung – Beton | `footstep_concrete_006_oneshot_QA.ogg`, `footstep_concrete_007_oneshot_QA.ogg` | 2 | WorldStage: alle anderen dort gerenderten Szenen, also aktuell u. a. S09/S10 | QA; Materialzuordnung muss pro Szene bestätigt werden |
| Growzelt – Reißverschluss | `tent_zipper_open_short_oneshot_QA.ogg`, `tent_zipper_open_long_oneshot_QA.ogg`, `tent_zipper_close_short_oneshot_QA.ogg`, `tent_zipper_close_long_oneshot_QA.ogg` | 4 | `TentInteriorStage.onOpenTent/onCloseTent` | QA; vier Dateien bilden zwei Aktionen mit je zwei Längen |
| Growzelt – Pflanzenpflege | `plant_seed_oneshot_QA.ogg`, `water_splash_oneshot_QA.ogg` | 2 | Erfolgreiches Pflanzen und Gießen | QA; Düngen besitzt aktuell keinen eigenen Cue |
| Growzelt – Equipment | `fan_switch_oneshot_QA.ogg` | 1 | Erfolgreiche Änderung der Lüftergeschwindigkeit | QA; auch für Exhaust-/Circulation-Fan wiederverwendet |
| UI / Feedback | `ui_confirm_oneshot_QA.ogg`, `ui_error_oneshot_QA.ogg`, `level_up_oneshot_QA.ogg` | 3 | Kauf/Equip, allgemeine erfolgreiche Grow-Aktion, Academy-Prüfung | QA; gemeinsames Feedback, keine getrennten Shop-Sounds |
| **Gesamt** |  | **14** |  | **Keine Nutzer- oder Runtime-Freigabe** |

### Bestandsregeln

- Nicht erneut produzieren, bevor die 14 Kandidaten angehört und bewertet wurden.
- `_NEW.wav`-Quelldateien und `_QA.ogg`-Dateien sind Quell-/Prüfstände, keine zusätzlichen Soundfamilien.
- Die vier Kenney-Footsteps sind zwei Varianten pro Material, nicht vier verschiedene Oberflächen.
- Ältere Dokumente nennen weitere SFX-Pakete bzw. 30 zusätzliche Dateien. Solange diese nicht dateiweise im aktuellen Metadatenregister samt Lizenz/Hash/Dateipfad nachgewiesen sind, zählen sie **nicht** zum verfügbaren Bestand.

## 3. Aktive Szenen und bestätigte Interaktionen

Diese Matrix ist gegen den aktuellen Gameplay-Interaktionsvertrag (lib/game/gameplay_interaction.dart), AudioService und die aktiven Screen-Aktionen abgeglichen. Sie unterscheidet explizite Audio-Events von Aktionen, die derzeit nur generisches UI-Feedback erhalten.

| Szene / Screen | Action-ID / Interaktion | Audio-Event im Interaktionsvertrag bzw. Code | Abdeckung / offener Punkt |
|---|---|---|---|
| **S01 Growshop** | Produkt kaufen, Inventar-Produkt ausrüsten | ui.confirm / ui.error über Shop-Service | Abgedeckt durch generisches Erfolgs-/Fehlerfeedback; keine zusätzlichen Kauf-/Equip-Sounds nötig. |
| **S02 Seedshop** | Saatgut-Angebot kaufen | ui.confirm / ui.error über Shop-Service | Abgedeckt; keine dedizierten Tresen-/Produktübergabe-Cues belegt. |
| **S03 Wohnzimmer** | academy.open / Tablet; journal.open / Journal | ui.confirm; Animation inspect | Audio-Event explizit im GameplayInteractionCatalog. |
| **S03 Wohnzimmer** | world.open_grow_room / Schlafzimmertür | Kein Audio-Event | Reiner Szenenwechsel; kein Sound erforderlich, solange keine sichtbare Türaktion abgespielt wird. |
| **S03 Wohnzimmer** | world.open_map / Wohnungsausgang | Kein Audio-Event; Animation turn | Reine Navigation; kein zusätzlicher Cue erforderlich. |
| **S03/S04** | Tap-to-Walk / Schritte | Runtime ruft footstepWood für S03 und S04 auf | **Fehlzuordnung:** AUDIO_SPEC reserviert Holz ausschließlich für die Growshop-Treppe. Für Innenräume ist Laminat nur bei bestätigtem Bodenmaterial vorgesehen. Korrektur liegt bei WORLD-03; kein neues Holz-Mapping ergänzen. |
| **S04 Growzelt** | Zelt öffnen/schließen | tentZipOpen / tentZipClose | Abgedeckt; je Aktion zwei Längenvarianten als QA-Kandidaten. |
| **S04 Growzelt** | Saat pflanzen / gießen | plantSeed / waterSplash | Abgedeckt; QA, nicht runtime-freigegeben. |
| **S04 Growzelt** | Düngen / tote Pflanze entfernen / Ernte auslösen | ui.confirm bei Erfolg, ui.error bei Fehler | Generisches Feedback vorhanden; Spezial-Foley fehlt und ist nur nach Sicht-/Interaktionsprüfung sinnvoll. |
| **S04 Growzelt** | Lichtzeitplan / Lampenhöhe speichern | Generisches ui.confirm | Für nicht-physische Einstellungsbestätigung ausreichend; kein zusätzlicher Cue erforderlich. |
| **S04 Growzelt** | Lüftergeschwindigkeit ändern | fanSwitch | Vorhanden; prüfen, ob der Cue zur tatsächlichen Bedienung (Schalter vs. Stufenregler) passt. |
| **S04 Growzelt** | GrowLink-/Harvest-Screen öffnen | Kein eigener Audio-Event-Vertrag | Navigation; kein eigener Sound erforderlich. |
| **S05/S06/S07** | Szenen-/Hotspot-Aktionen | Noch kein aktiver Runtime-Interaktionsvertrag belegt | Keine P0-Sounds ansetzen, bis WORLD-03 die Szenen/Hotspots aktiviert. |
| **S08 Stadtpark** | Park-/Stealth-/Comedy-Ereignisse | Nicht als aktive AudioCue-Callsites belegt | Nur spätere Kandidaten, siehe Abschnitt 6. |
| **S09 Job-Lager** | job.start_shift / Schicht starten | ui.confirm; Ergebnis job.shift_started | Explizit im GameplayInteractionCatalog verdrahtet; kein eigener Job-Cue belegt. |
| **S10 Entsorgung** | inventory.dispose_surplus / Überschuss entsorgen | ui.confirm; Ergebnis wallet.credited | Explizit im GameplayInteractionCatalog verdrahtet. HarvestScreen-Entsorgungsaktionen separat ohne Cue (Abschnitt 4). |

**Wichtige Footstep-Korrektur:** Die aktuelle WorldStage-Zuordnung S03/S04 → Holz widerspricht AUDIO_SPEC. Holz darf ausschließlich für die Growshop-Treppe verwendet werden. Außerdem fällt die aktuelle WorldStage-Implementierung für alle übrigen dort gerenderten Szenen pauschal auf Beton zurück. Für S09/S10 ist das tatsächliche Bodenmaterial in den geprüften Audio-Unterlagen nicht belegt; die Beton-Zuordnung ist daher ebenfalls nur ein technischer Fallback, keine bestätigte Materialzuordnung. Laminat für Innenräume und Beton für Außenflächen dürfen erst nach bestätigter Szenen-/Boden-Zuordnung eingesetzt werden. Diese Runtime-Korrektur gehört zu WORLD-03 und wird in diesem AUDIO-02-Dokument nur als Befund festgehalten.

## 4. SFX-Abdeckung und offene Runtime-Feedbacks

Die Tabelle ist eine Bedarfsentscheidung, keine Produktionsfreigabe. Eine Runtime-Feedback-Lücke bedeutet nicht automatisch, dass neues Audiomaterial fehlt: Wo möglich, werden vorhandene UI-Cues wiederverwendet. Spezial-Foley wird nur angesetzt, wenn die Aktion im Spiel als konkrete physische Handlung sichtbar ist.

| Priorität | Funktionsgruppe | Aktion / Event | Aktueller Codepfad | Cue jetzt | Soll / Sound-ID | Status / Entscheidung |
|---|---|---|---|---|---|---|
| P0-Abdeckung | Pflanzenpflege | Düngen einer lebenden Pflanze | PlayerActions.feed in GrowRoomScreen | ui.confirm / ui.error | ui.confirm / ui.error | Abgedeckt; kein eigener Cue nötig, solange keine Dosieranimation mit Foley existiert. |
| P0-Abdeckung | Pflanzenpflege | Ernte einer reifen Pflanze | PlayerActions.harvest → HarvestScreen | ui.confirm | ui.confirm; optional plant.harvest (neu) | Generisches Feedback vorhanden. Eigenständiger Ernte-Foley nur nach Matrix-/Animationsfreigabe; kein Asset beauftragt. |
| P0-Abdeckung | Pflanzenpflege | Tote Pflanze entfernen | PlayerActions.removeDeadPlant | ui.confirm / ui.error | Generisches Feedback | Abgedeckt; Werkzeug-/Pflanzenkontakt nur bei sichtbarer Animation erwägen. |
| P0-Abdeckung | Beleuchtung | Lichtzeitplan speichern | PlayerActions.setLightSchedule | ui.confirm | Generisches Feedback | Abgedeckt; kein Motor-/Relais-Sound ohne sichtbaren Schaltvorgang. |
| P0-Abdeckung | Beleuchtung | Lampenhöhe übernehmen | PlayerActions.setLampHeight | ui.confirm | Generisches Feedback | Abgedeckt; Mechanik-Cue nur bei animierter Verstellung. |
| P0-Abdeckung | Klima | Lüftergeschwindigkeit übernehmen | PlayerActions.setFan | fanSwitch | Bestehender Cue fanSwitch | Vorhanden; Cue-Bezeichnung/Bedienart validieren, kein neues Asset vor Hörprüfung. |
| P0-Abdeckung | Post-Harvest | Trocknung → „bereit für Curing“ | Automatischer Simulations-/Statuswechsel | Kein Cue | Kein Cue | Absichtlich stumm; keine Sounds für passive Fortschritts-Ticks. |
| P0-Runtime-Lücke | Post-Harvest | Curing starten | HarvestScreen._updateProcess(startCuring) | Kein Cue | ui.confirm (bestehend) | **Runtime-Lücke:** manuelle Aktion hat aktuell keine hörbare Bestätigung. Bestehenden Confirm wiederverwenden; kein neues Asset nötig. |
| P1 | Post-Harvest | Glas lüften („Burp“) | HarvestScreen._updateProcess(burpJar) | Kein Cue | ui.confirm; optional curing.jar_lid (neu) | **Runtime-Lücke:** Confirm reicht als Mindestfeedback; kurzer Glas-/Deckel-Foley ist optionale spätere Verfeinerung. |
| P0-Runtime-Lücke | Post-Harvest | Curing abschließen | HarvestScreen._finishCuring | Kein Cue | ui.confirm | **Runtime-Lücke:** vorhandenen Confirm wiederverwenden. |
| P0-Runtime-Lücke | Lagerung | Ernte abschließen / einlagern | HarvestScreen._completeHarvest | Kein Cue | ui.confirm | **Runtime-Lücke:** vorhandenen Confirm wiederverwenden. |
| P0-Runtime-Lücke | Entsorgung | Überschussmenge bestätigen | HarvestScreen._showDisposalDialog → _applyDisposal | Kein Cue | ui.confirm / ui.error | **Runtime-Lücke:** Erfolg/Fehler mit vorhandenen Cues unterscheiden; keine neue Soundfamilie. |
| P0-Runtime-Lücke | Entsorgung | Verdorbene Ernte entsorgen | disposeSpoiled in HarvestScreen | Kein Cue | ui.confirm / ui.error | **Runtime-Lücke:** vorhandenes Feedback wiederverwenden. |
| P0-Abdeckung | Job | Schicht starten/fortsetzen | start-shift / job.start_shift | ui.confirm | ui.confirm | Bereits im Interaktionsvertrag abgedeckt. Schichtende/-auszahlung nur aufnehmen, wenn eigener aktiver Eventpfad nachgewiesen ist. |
| P0-Abdeckung | Entsorgung | Überschussentsorgung in S10 | dispose-surplus / inventory.dispose_surplus | ui.confirm | ui.confirm | Bereits im Interaktionsvertrag abgedeckt; nicht mit HarvestScreen-Entsorgung doppelt zählen. |
| Kein Cue | Navigation | Tablet, Journal, GrowLink, Map, Tür-/Szenenwechsel | WorldStage-/HUD-Aktionen | Teilweise ui.confirm für Tablet/Journal | Kein zusätzlicher Cue | Keine Vertonung reiner Navigation; Tür-Foley nur bei sichtbarer Türanimation. |

### Audio-Event-Vertrag (GameplayInteractionCatalog)

| Szene | Target-ID | Action-ID | Audio-Event-ID | Animations-ID |
|---|---|---|---|---|
| S03 | tablet-academy | academy.open | ui.confirm | inspect |
| S03 | notebook-journal | journal.open | ui.confirm | inspect |
| S03 | bedroom-door | world.open_grow_room | — | — |
| S03 | apartment-door | world.open_map | — | turn |
| S09 | start-shift | job.start_shift | ui.confirm | use_tool |
| S10 | dispose-surplus | inventory.dispose_surplus | ui.confirm | use_tool |

**Abgrenzung:** Der GameplayInteractionCatalog enthält nur die sechs oben gelisteten Welt-Hotspots. GrowRoom-/Shop-/Harvest-UI-Aktionen laufen über ihre jeweiligen Screen-/Service-Codepfade und sind deshalb in der oberen Aktionstabelle dokumentiert; ihnen werden hier keine erfundenen audioEventId-Werte zugeschrieben.

### Audio-Feedback-Regel

- **UI-Confirm:** erfolgreiche, nicht physisch dargestellte Aktion.
- **UI-Error:** abgelehnte/fehlgeschlagene Aktion.
- **Spezial-Foley:** nur, wenn der Spieler eine konkrete physische Handlung sieht oder ausführt (z. B. Zipper, Gießen, Werkzeug, Glasdeckel).
- **Kein Sound:** Slider-Bewegung, Auswahl-/Tab-Wechsel, Simulationstakt, passive Statusänderung, reine Navigation ohne relevante Interaktion.
- Ein Spezial-Cue ersetzt UI-Confirm nur dann, wenn er die erfolgreiche Aktion eindeutig vermittelt. Nicht zwei Bestätigungstöne gleichzeitig abspielen.

## 5. Footstep-Materialien – verbindliche Spezifikation

| Material | Vorgesehene Nutzung | Soll-Bestand | Ist-Bestand | Status |
|---|---|---:|---:|---|
| Holz | Ausschließlich Growshop-Treppe zum Seedshop | 2 Takes | 2 QA | Vorhanden; tatsächlicher Treppen-Trigger im aktuellen Code noch nicht belegt |
| Beton | Stadtwege und harte Außenflächen mit bestätigtem Betonboden | 2 Takes | 2 QA | Dateien vorhanden; S09/S10-Fallback ist kein bestätigter Bodenbeleg |
| Laminat | Innenräume, sofern der Boden tatsächlich Laminat ist | 2 Takes | 0 | Vorgemerkt; erst nach Material-/Szenenbestätigung |
| Kies | Wege im Stadtpark S08 | 2 Takes | 0 | Vorgemerkt; erst nach S08-Runtime-Aktivierung |

Keine Fußschritte für jede Szene pauschal anlegen. Der konkrete Boden und ein aktiver Laufweg müssen belegt sein. Zwei Takes pro Material sind Variationen derselben Familie, keine separaten Events.

## 6. Später / nicht im aktuellen aktiven MVP-Code

Diese Ereignisse sind nicht Teil der aktuell belegten aktiven AudioCue-Callsites. Sie bleiben getrennt von der P0-Liste, bis die Szene/Mechanik runtime-aktiv ist.

| Bereich | Dokumentierter Kandidat | Abhängigkeit |
|---|---|---|
| S08 Stadtpark | Handy-Ping, Papiertütenrascheln, Münzklirren, Kies-Footsteps, Suspicion-/Stealth-Alert, Pfeifen, Taschenlampen-Klick, Vogel-Flyby | S08-Integrationsguide; WORLD-03-Runtime-Sync und GAME-04-Interaktionsvertrag |
| S05/S06 Straßen | Oberflächen-/Weltinteraktionen | Aktive Szenen, Hotspots und Materialflächen müssen erst belegt werden |
| S07 Balkon | Pflanzen-/Tür-/Objektinteraktionen | Aktive Szene und konkrete Aktionen fehlen im geprüften Runtime-Code |
| S09 Job-Lager | Arbeits-/Warenbewegungs-Foley | Job-Flow und konkrete animierte Tätigkeiten müssen belegt werden |

Diese Liste ist bewusst keine Produktionsliste. Dokumentierte Requisiten oder denkbare Geräusche werden nicht automatisch zu benötigten Sounds.

## 7. Separate Medienbestände

- Musik/Radio und TTS/Voice werden nicht in den 48 SFX-/Ambience-Dateien mitgezählt. Sie benötigen eigene Track- und Dialog-Soll-Listen.
- Dauerhafte Geräte-/Motor-Loops sind nicht als One-Shots zu zählen; relevante Szenen-Ambiences stehen bereits in AUDIO_REQUIREMENTS_MASTER.md.
- Sounds für reine UI-Klicks, Tabs, Slider, passive Statuswechsel oder Simulations-Ticks.
- Sounds für Szenen/Hotspots, die noch nicht aktiv sind und keinen bestätigten Interaktionsvertrag haben.
- Ungeprüfte historische Dateien ohne eindeutigen Dateipfad, Hash und Lizenznachweis.

## 8. Referenzbasis / geprüfte Implementierungen

- `docs/implementation/MVP-Implementierungsplan.md` – AUDIO-02-A01 bis A03 und GAME-04-A01
- `docs/assets/AUDIO_SPEC.md` – verbindliche Footstep- und Audio-Technikvorgaben
- `docs/assets/SCENE_REGISTRY.md` – zehn kanonische Szenen-IDs
- `docs/assets/CITY_MAP_NAVIGATION_SPEC.md` – aktive/inaktive Szenen und Navigationsstatus
- `game_assets/audio/sfx/assets_meta.json` – dateigenauer QA-Bestand
- `game_assets/audio/sfx/original_mvp_sfx_sources.json` – Eigenproduktionen
- `game_assets/audio/sfx/kenney_impact_footsteps_sources.json` – Footstep-Provenienz
- `lib/app/audio_service.dart` – Cue-Katalog und Runtime-Auflösung
- `lib/ui/game/world_stage_screen.dart` – Footsteps und Welt-Hotspots
- `lib/ui/game/grow_room_screen.dart` – Pflanzen-, Pflege- und Equipment-Aktionen
- `lib/ui/harvest/harvest_screen.dart` – Ernte, Trocknung, Curing, Lagerung und Entsorgung
- `lib/ui/shop/dmi_growshop_screen.dart`, `lib/ui/shop/seedshop_screen.dart` – Kauf/Equip
- `lib/ui/academy/academy_screen.dart` – Academy-/Prüfungsfeedback
- `game_assets/scenes/S08_stadtpark/INTEGRATION_GUIDE.md` – spätere S08-SFX-Kandidaten

## 9. Hörprüfung – kombinierter QA-Review-Mix

Für die Nutzerprüfung aller aktuell registrierten QA-SFX existiert ein reproduzierbarer GitHub-Actions-Workflow:

- Workflow: `.github/workflows/audio-qa-review-mix.yml`
- Prüflauf: [Run 50406088308](https://github.com/MrLongNight/GrowCrafter_Academy/actions/runs/50406088308) – erfolgreich abgeschlossen.
- Artefakt: `audio-qa-review-mix` (MP3 plus `tracklist.txt`), 14 Dateien in Inventarreihenfolge, jeweils 2 Sekunden Pause.
- Technisches Ergebnis: 31,16 Sekunden, mono, 44,1 kHz; MP3-Ausgabe.
- Artefakt-ID: `17273419065`; SHA-256 des Artefakt-ZIP: `9cfc1424f82929f83a2024ebd54c13ae4ee811108dc470052f474e989d63be02`.
- Aufbewahrung des Artefakts: 14 Tage ab Erstellung; der konkrete Prüflauf läuft am 01.01.2027 aus.
- Der Workflow prüft jede erwartete Quelldatei auf Existenz und bricht bei fehlenden Dateien ab. Er erzeugt nur das Review-Artefakt und verändert keine Runtime-Dateien.

**Bewertungsregel:** Der Mix ist eine Hörhilfe, keine Freigabe. Bis eine ausdrückliche Nutzerbewertung vorliegt, bleiben sämtliche 14 Quelldateien im Status `QA`; Nutzer-Hörfreigaben und Runtime-Freigaben bleiben bei 0.

## 10. Technischer QA-Befund – Pegelmessung und Silence-Trim

Bei der statischen Prüfung von `tool/assets/process_audio.py` gegen Abschnitt 3 von `AUDIO_SPEC.md` wurde eine Abweichung festgestellt:

- `process_file()` ruft vor der Verarbeitung `_volume_stats(source)` auf.
- `_run_ffmpeg()` berechnet daraus den One-Shot-Gain.
- Erst im anschließenden FFmpeg-Filter wird `silenceremove` ausgeführt.
- Damit basiert die Gain-Berechnung auf dem ungetrimmten Quellmaterial, obwohl die Spezifikation den RMS-Zielwert ausdrücklich **nach Stille-Trim** festlegt.
- `test_process_audio.py` prüft die Gain-Formel und ihre Peak-/Gain-Grenzen, aber keinen Integrationsfall mit führender/abschließender Stille, der die Reihenfolge absichert.

**Auswirkung:** Bei Quellen mit relevanter Randstille kann die resultierende Datei nach dem Trim vom spezifizierten RMS-Ziel abweichen. Aus den vorhandenen Metadaten allein lässt sich nicht belastbar ableiten, welche der 14 bestehenden Dateien davon wie stark betroffen sind.

**Status / Maßnahme:** Als offener technischer QA-Befund dokumentiert. Keine bestehenden Audiodateien neu erzeugt, keine Pegel geändert und keine Runtime-Dateien angefasst. Eine Korrektur muss zuerst mit einem gezielten Regressionstest abgesichert und anschließend als separate, ausdrücklich kontrollierte QA-Neuerzeugung geprüft werden. Der Hörfreigabe-Gate bleibt davon unabhängig.

## 11. Freigabestatus

| Gate | Status |
|---|---|
| A01 – Bedarf und Bestandsabgleich | Überarbeitet; Nutzerprüfung erforderlich |
| A02 – Quellen-/Runner-Benchmark | Wartet auf A01-Freigabe |
| A03 – gezielte Produktion/Integration | Gesperrt bis separate Produktionsfreigabe |
| Weitere Downloads / neue Produktion / Runtime-Promotion | **Weitere Downloads und Produktion nicht erfolgt; Runtime-Promotion weiterhin gesperrt** |

---
**Hinweis:** Diese Fassung trennt vorhandene Dateien, nachgewiesene Code-Events, konkrete Abdeckungslücken und spätere Szenen. Die in Abschnitt 4 markierten offenen Entscheidungen sind bewusst sichtbar, statt durch erfundene P0-Soundideen verdeckt zu werden.


## 12. Quellenbestand und Importprotokoll (aktualisiert 19.12.2026)

Dieser Abschnitt hält den tatsächlichen Repository-Bestand fest. Er trennt Rohquellen strikt von den 14 registrierten QA-Dateien.

### Import 1 – CC0 Free SFX Library

- Upstream: [Robj1925/free-sfx-library](https://github.com/Robj1925/free-sfx-library)
- Import-Commit: [af13852acc92a99d6ffbf80e592175ea0c594842](https://github.com/MrLongNight/GrowCrafter_Academy/commit/af13852acc92a99d6ffbf80e592175ea0c594842)
- Ziel: `game_assets/audio/sfx/source_candidates/free-sfx-library/`
- Übernommen: **180 WAV-Dateien** plus `SOURCE_CATALOG.csv`, `SOURCE.txt` und Lizenzunterlagen.
- Der Import war ein breit angelegter erster Batch. Er wurde nicht als vollständig gesichtete oder kuratierte Spielsound-Bibliothek freigegeben.
- Die Dateinamen und Ordner spiegeln weitgehend die Upstream-Struktur. Sie sind bewusst noch nicht in Runtime-Namen umbenannt oder konvertiert.
- Der Quellenbestand enthält verschiedene Kategorien und ist vor Nutzung anhand konkreter Spiel-Cues zu sichten. Dateiname allein ist kein Nachweis, dass ein Sound passend ist.
- Status: **QUELLKANDIDAT / UNGEPRÜFT**. Nicht in den 14 QA-Datensätzen enthalten; keine Runtime-Freigabe.

### Import 2 – gezielte PlinkFX-Auswahl

- Workflow-Run: [50491846442](https://github.com/MrLongNight/GrowCrafter_Academy/actions/runs/50491846442)
- Ergebnis: **fehlgeschlagen**, 0 Dateien übernommen.
- Ursache laut Runner-Log: Auswahlregex fand keine passenden Katalogeinträge. Der Fehler liegt im Workflow-Auswahlmuster; kein Download-/Commit-Schritt wurde ausgeführt.
- Konsequenz: Es gibt aus diesem Lauf keine zusätzlichen Kandidaten und keinen neuen Import-Commit.

### Aktueller Fußschritt-Bestand

- Zentral registriert: 4 QA-Dateien aus Kenney Impact Sounds (CC0), genau 2 Takes Holz und 2 Takes Beton.
- Zusätzliche Fußschrittdateien im neuen Quellenimport: keine anhand der aktuellen Dateinamen eindeutig als echte Fußschritte identifizierte Quelle. Die Treffer `tone-step-1.wav` bis `tone-step-5.wav` sind tonal und **keine** Foley-Fußschritte.
- Es werden vorerst keine weiteren Fußschrittquellen importiert.
- Sollbestand bleibt gemäß AUDIO_SPEC: 2 Holz, 2 Beton, 2 Laminat, 2 Kies. Laminat/Kies erst nach bestätigter Szene-/Boden-Zuordnung.
- Keine der Quellen wird als zusätzlicher Take gezählt, bevor Inhalt und Lizenz geprüft wurden.

### Verbindliche Bibliotheks- und Dateiregeln

1. **Quellenarchiv:** Originaldateien bleiben unverändert unter `source_candidates/<quelle>/`; Originalname, Quelle, Lizenz und Hash bleiben nachvollziehbar.
2. **Kuratiertes QA-Register:** Nur konkret zugeordnete und technisch geprüfte Sounds kommen in `game_assets/audio/sfx/` und `assets_meta.json`.
3. **Runtime:** Nur ausdrücklich hörfreigegebene und separat promotete Dateien kommen nach `game_assets/runtime/audio/sfx/`.
4. **Zielformat:** Für kuratierte One-Shots mono, 44,1 kHz, OGG/Vorbis gemäß AUDIO_SPEC. WAV-Quellen werden nicht pauschal massenkonvertiert.
5. **Dateinamen:** `<cue>_<material>_take_<NN>_QA.ogg` für kuratierte Varianten; lowercase `snake_case`, stabile Cue-ID, keine zufälligen Quellnummern im Runtime-Namen.
6. **Keine Dubletten durch Umbenennung:** Ein neuer Dateiname erzeugt keinen neuen Sound. Inhaltliche Dubletten und Varianten derselben Cue-Familie werden gemeinsam bewertet.
7. **Dokumentationspflicht:** Jeder neue Kandidat erhält Quelle/URL, Urheber, Lizenz, Originalpfad, SHA-256, technisches Format, Cue-Zuordnung und Status. Jede Änderung des Bestands aktualisiert dieses Inventar und das dateigenaue Register im selben Commit.
8. **Import-Gate:** Vor einem weiteren Batch zuerst aktuellen Bestand sichten und offene Cue-Lücken benennen. Keine weiteren Fußschritte ohne nachgewiesenen Bedarf.

### Zentrale Statusübersicht

| Bestand | Anzahl | Status |
|---|---:|---|
| Registrierte QA-SFX | 14 | Technische Kandidaten, Hörfreigabe 0 |
| Importierte CC0-Quell-WAVs | 180 | Ungeprüfte Rohkandidaten |
| Weitere Dateien aus fehlgeschlagenem Import 2 | 0 | Kein Import |
| Runtime-SFX | 0 | Keine Freigabe |
| Zusätzliche Fußschritte aus Quellenimport | 0 bestätigt | Keine weitere Beschaffung |



## 13. Technische Aufbereitung der 180 importierten WAV-Rohkandidaten (25.12.2026)

- **Originalbestand:** 180 WAV-Dateien in `sfx-kit/` und `soundkit/sfx/`; sämtliche Originaldateien blieben unverändert.
- **Technische QA-Kopien:** 180 OGG/Vorbis-Dateien unter `game_assets/audio/sfx/source_candidates/free-sfx-library/processed_qa/`, sortiert nach Quelle und Upstream-Kategorie in 16 Gruppen.
- **Zielformat:** mono, 44,1 kHz, Vorbis Q5. Keine Stille-Entfernung, kein Gain, keine Kürzung; jede Ausgabe wurde dekodiert geprüft und die Dauerabweichung gegen die WAV-Quelle auf maximal 80 ms begrenzt.
- **Integrität:** SHA-256 aller 180 WAV-Quellen stimmt mit dem Upstream-Katalog überein; 0 identische SHA-256-Dubletten-Gruppen.
- **Manifest:** `processed_qa/AUDIO_CANDIDATE_CATALOG.csv` enthält Original- und QA-Pfad, Quellenkategorie, Quell-/Ausgabe-Hash, Dauer, Sample-Rate, Kanalzahl, Codec und Prüfstatus.
- **Status:** `QA_TECHNICAL` / `UNHEARD_NOT_CUE_MATCHED`. Die Dateien wurden technisch konvertiert, aber nicht angehört, nicht einer `sound_id` zugeordnet und nicht für Runtime freigegeben. Die konkrete Einzeldatei-Lizenz ist vor Runtime-Nutzung weiterhin zu prüfen.
- **Verarbeitung:** [GitHub Actions Run 51698566381](https://github.com/MrLongNight/GrowCrafter_Academy/actions/runs/51698566381) · [Ergebnis-Commit 990ca391](https://github.com/MrLongNight/GrowCrafter_Academy/commit/990ca39111a9681c7e33957d7d5e339f0797ddb6).
