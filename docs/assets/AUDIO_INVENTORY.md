# AUDIO_INVENTORY – GrowCrafter Academy (MVP)

**Stand:** 18.12.2026 · AUDIO-02-A01 · Branch `main`  
**Zweck:** Prüffähige Übersicht: Was braucht das MVP hörbar, was existiert bereits, wo fehlt ein Sound und was ist nur für spätere Szenen vorgemerkt.  
**Scope:** Spieleraktions-SFX / One-Shots. Musik, Radio, Ambience-Loops und TTS sind laut Implementierungsplan v6 nicht Teil dieses Workstreams.

> **Wichtig:** `QA` bedeutet technische Kandidatendatei – nicht angehört, nicht vom Nutzer freigegeben und nicht in Runtime. Es wurden bei dieser Inventur keine Sounds erzeugt, heruntergeladen, promotet oder integriert.

## 1. Kurzüberblick

| Kennzahl | Stand |
|---|---:|
| QA-Dateien im zentralen SFX-Register | **14** |
| Davon projekt-eigene Synthese-SFX | 10 |
| Davon Footsteps aus Kenney Impact Sounds (CC0-1.0) | 4 |
| Nutzer-Hörfreigaben | **0** |
| Freigegebene SFX in Runtime | **0** |
| Im AudioService definierte Cue-Familien | 10 |
| Zusätzliche SFX-Familien, die aus aktiven UI-/Gameplay-Aktionen zu prüfen sind | siehe Abschnitt 4 |

**Quellen für die Bestandszahlen:** `game_assets/audio/sfx/assets_meta.json`, `original_mvp_sfx_sources.json`, `kenney_impact_footsteps_sources.json`, `lib/app/audio_service.dart`. Das Verzeichnis `game_assets/runtime/audio/sfx/` enthält derzeit nur `.gitkeep`; es liegen dort keine freigegebenen SFX-Dateien.

## 2. Bereits vorhandene Sounds – nach Funktion sortiert

| Funktion | Vorhandene QA-Dateien | Menge | Tatsächliche Verwendung im Code | Bewertung |
|---|---|---:|---|---|
| Bewegung – Holz | `footstep_wood_006_oneshot_QA.ogg`, `footstep_wood_007_oneshot_QA.ogg` | 2 | WorldStage: S03 Wohnzimmer und S04 Growzelt | QA; Mapping ist für S04 als Innenraum-Holz nicht durch AUDIO_SPEC belegt |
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

Diese Tabelle beschreibt den belegten aktuellen MVP-Code, nicht Wunsch-Sounds. Ein fehlender Cue ist eine Abdeckungslücke zur Entscheidung – kein automatischer Produktionsauftrag.

| Szene / Screen | Tatsächlich vorhandene Interaktionen | Audio-Abdeckung im Code | Offene SFX-Abdeckung |
|---|---|---|---|
| **S01 Growshop** | NPC-/Shop-Szene, Produktdetails, kaufen, aus Inventar ausrüsten, Seedshop-Tür | Kauf/Equip: UI-Confirm oder UI-Error | Keine dedizierten Shop-/NPC-/Tür-Cues. Shop-Walker hat aktuell keinen nachgewiesenen Footstep-Callback. |
| **S02 Seedshop** | Verkaufsfenster → Tresen, Saatgut-Angebote, Kauf | Kauf: UI-Confirm oder UI-Error | Keine dedizierten Tresen-/Tür-/Produktübergabe-Cues. Shop-Walker hat aktuell keinen nachgewiesenen Footstep-Callback. |
| **S03 Wohnzimmer** | Tap-to-Walk; Academy-Tablet, Journal, Schlafzimmertür, Wohnungsausgang/Stadtkarte | Footsteps aktuell Holz | Keine dedizierten Interaktions-Cues für Tablet, Journal, Türen oder Szenenwechsel. Holz-Mapping prüfen. |
| **S04 Schlafzimmer / Growzelt** | Tap-to-Walk; Zelt auf/zu; Pflanzen; Gießen; Düngen; Ernten; tote Pflanze entfernen; Lichtzeitplan; Lampenhöhe; Lüfter einstellen; GrowLink öffnen; Harvest-Screen öffnen | Footsteps Holz; Zipper auf/zu; Saat pflanzen; Gießen; Lüfteränderung; sonstige erfolgreiche Grow-Aktionen UI-Confirm; Fehler UI-Error | Kein eigener Cue für Düngen, Ernte, Entfernen toter Pflanze, Lichtzeitplan, Lampenhöhe oder GrowLink-/Harvest-Aufruf. Prüfen, ob ein gemeinsamer UI-Confirm für reine Einstellungsaktionen reicht. |
| **S05 Stadtstraße 01** | Kanonische Szene im Register; derzeit nicht als aktive SceneId im WorldStage nachgewiesen | Keine aktive Runtime-Abdeckung nachgewiesen | Nicht als spielbare Szene voraussetzen; erst nach WORLD-03-Aktivierung konkrete Laufwege/Hotspots prüfen. |
| **S06 Stadtstraße 02** | Kanonische Szene im Register; derzeit nicht als aktive SceneId im WorldStage nachgewiesen | Keine aktive Runtime-Abdeckung nachgewiesen | Wie S05. |
| **S07 Balkon** | Kanonische Szene im Register; derzeit nicht als aktive SceneId im WorldStage nachgewiesen | Keine aktive Runtime-Abdeckung nachgewiesen | Balkon-/Pflanzenaktionen erst nach belegtem Runtime-Interaktionsvertrag aufnehmen. |
| **S08 Stadtpark** | Integrationsguide enthält zusätzliche Park-/Stealth-/Comedy-Ereignisse; Szene ist laut v6 noch nicht Runtime-synchronisiert | Keine dieser Spezialaktionen ist als aktiver AudioCue im AudioService belegt | Separate spätere Liste in Abschnitt 6; keine MVP-P0-Produktion vor Aktivierung. |
| **S09 Job-Lager** | WorldStage-Hotspot zum Starten/Fortsetzen einer Schicht | WorldStage-Footsteps aktuell Beton; Schicht-Hotspot ohne eigenen Cue | Schichtstart/-ende/-auszahlung nur nach Abgleich der tatsächlichen Job-Flow-Events als mögliche SFX aufnehmen. |
| **S10 Entsorgung** | WorldStage-Hotspot bei erfüllter Entsorgungsberechtigung; Harvest-Screen verwaltet Überschussentsorgung und verdorbene Ernte | Footsteps aktuell Beton; Entsorgungsaktionen ohne AudioCue | Bestätigungs-/Fehlerfeedback für Überschussentsorgung, verdorbene Ernte und rechtliche Bestätigung prüfen. Keine doppelte Bestätigung, falls UI-Confirm genügt. |

**Wichtige Korrektur gegenüber der vorherigen Fassung:** Footsteps werden im aktuellen Code nicht pauschal in S01/S02 ausgelöst. Die Shop-Screens verwenden zwar Walker-Charaktere, aber der nachgewiesene `onFootstep`-Audio-Callback sitzt im `WorldStageScreen`. Dort ist Holz für S03/S04 verdrahtet und Beton der Fallback für die übrigen gerenderten Szenen. Das widerspricht der Material-Spezifikation, nach der Holz ausschließlich für die Growshop-Treppe vorgesehen ist.

## 4. Fehlende bzw. ungeklärte SFX für vorhandene Gameplay-Aktionen

Nur konkrete, im aktuellen UI/Gameplay-Code gefundene Aktionen sind hier aufgenommen.

| Funktionsgruppe | Aktion / Event | Aktueller Codepfad | Derzeitiger Cue | Bedarf / Entscheidung |
|---|---|---|---|---|
| Pflanzenpflege | Düngen einer lebenden Pflanze | `PlayerActions.feed` in GrowRoomScreen | Standard UI-Confirm | Prüfen: eigener kurzer Material-/Dosier-Cue oder gemeinsamer Confirm ausreichend? |
| Pflanzenpflege | Ernte einer reifen Pflanze | `PlayerActions.harvest`, danach HarvestScreen | Standard UI-Confirm | Ein eigenständiger Ernte-Foley-Cue ist naheliegend; als fehlend markieren, aber erst nach Matrixfreigabe produzieren. |
| Pflanzenpflege | Tote Pflanze entfernen | `PlayerActions.removeDeadPlant` | Standard UI-Confirm | Kein eigener Cue nachgewiesen; prüfen, ob kurzer Werkzeug-/Pflanzenkontakt sinnvoll ist. |
| Beleuchtung | Lichtzeitplan speichern | `PlayerActions.setLightSchedule` | Standard UI-Confirm | Gemeinsamer Confirm wahrscheinlich ausreichend; kein Motor-/Relais-Sound ohne sichtbaren Schaltvorgang erfinden. |
| Beleuchtung | Lampenhöhe übernehmen | `PlayerActions.setLampHeight` | Standard UI-Confirm | Gemeinsamer Confirm wahrscheinlich ausreichend; dedizierter Mechanik-Cue nur bei animierter Verstellung. |
| Klima | Lüftergeschwindigkeit übernehmen | `PlayerActions.setFan` | Fan-Switch | Cue heißt Switch, wird aber auch für Geschwindigkeitsänderung verwendet; prüfen, ob Klick oder echter Drehregler-/Stufenwechsel hörbar ist. |
| Post-Harvest | Trocknung → „bereit für Curing“ | Automatische Simulation / Statuswechsel | Kein Cue | Kein Sound für automatische Fortschritts-Ticks. Nur einen Cue erwägen, falls der Statuswechsel im Spiel aktiv als Ereignis präsentiert wird. |
| Post-Harvest | Curing starten | `HarvestScreen._updateProcess(startCuring)` | Kein Cue | Fehlende hörbare Bestätigung für manuelle Aktion; generischer Confirm oder dezenter Behälter-/Deckel-Cue. |
| Post-Harvest | Glas lüften („Burp“) | `HarvestScreen._updateProcess(burpJar)` | Kein Cue | Konkreter manueller Vorgang; möglicher kurzer Deckel-/Glas-Cue. |
| Post-Harvest | Curing abschließen | `HarvestScreen._finishCuring` | Kein Cue | Abschlussfeedback; gemeinsamer Confirm oder eigener kurzer Abschluss-Cue. |
| Lagerung | Ernte abschließen / einlagern | `HarvestScreen._completeHarvest` | Kein Cue | Manuelle Abschlussaktion; prüfen, ob UI-Confirm genügt oder Objekt-/Behälterkontakt dargestellt wird. |
| Entsorgung | Überschussmenge bestätigen | `HarvestScreen._showDisposalDialog` → `_applyDisposal` | Kein Cue | Erfolg/Fehler unterscheiden; vorhandenen UI-Confirm/UI-Error bevorzugt wiederverwenden. |
| Entsorgung | Verdorbene Ernte entsorgen | `disposeSpoiled` in HarvestScreen | Kein Cue | Vorhandenes UI-Feedback wiederverwenden; eigener Cue nur bei sichtbarer Objektinteraktion. |
| Job | Schicht starten/fortsetzen | S09 WorldStage-Hotspot `start-shift` | Kein Cue | Schichtablauf-/Payout-Code separat prüfen; nur bei tatsächlichem Start-/Abschlussereignis ergänzen. |
| Navigation | Tablet, Journal, GrowLink, Map, Tür-/Szenenwechsel | WorldStage-/HUD-Aktionen | Kein dedizierter Cue | Nicht jeden UI-Tap vertonen. Nur physische Tür-/Objektinteraktionen oder klar bestätigte Systemaktionen berücksichtigen. |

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
| Beton | Stadtwege und harte Außenflächen | 2 Takes | 2 QA | Vorhanden; Szene-/Boden-Mapping offen |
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

## 7. Nicht Bestandteil von AUDIO-02-A01

- Musik, Radio, Soundtrack, Jingles, TTS/Voice.
- Ambience-Loops, Roomtones und dauerhafte Lüfter-/Gerätemotor-Loops (laut v6 außerhalb dieses Workstreams).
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

## 9. Freigabestatus

| Gate | Status |
|---|---|
| A01 – Bedarf und Bestandsabgleich | Überarbeitet; Nutzerprüfung erforderlich |
| A02 – Quellen-/Runner-Benchmark | Wartet auf A01-Freigabe |
| A03 – gezielte Produktion/Integration | Gesperrt bis separate Produktionsfreigabe |
| Neue Downloads / neue Produktion / Runtime-Promotion | **Nicht erfolgt und weiterhin gesperrt** |

---
**Hinweis:** Diese Fassung trennt vorhandene Dateien, nachgewiesene Code-Events, konkrete Abdeckungslücken und spätere Szenen. Die in Abschnitt 4 markierten offenen Entscheidungen sind bewusst sichtbar, statt durch erfundene P0-Soundideen verdeckt zu werden.
