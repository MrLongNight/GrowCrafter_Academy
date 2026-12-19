# AUDIO_REQUIREMENTS_MASTER – vollständige Spiel-Audio-Soll-Liste

**Stand:** 19.12.2026  
**Geltungsbereich:** Alle zehn kanonischen Szenen, die belegten MVP-Spielaktionen, dokumentierten Szenenereignisse, Geräte-/Smart-Controller-Feedback und Szenenambiences.  
**Zweck:** Eine einzige Soll-/Ist-Quelle. Gezählt werden konkrete Audiodateien, nicht bloß Kategorien oder Trigger. Gemeinsame Sounds werden szenenübergreifend wiederverwendet und nicht doppelt gezählt.

## 1. Zählstatus – visuelle Szenenprüfung läuft

**Eine finale Soll-Gesamtzahl ist noch nicht freigegeben.** Die frühere 48-Dateien-Rechnung war vor der vollständigen Prüfung der Szenen-Bildsequenzen erstellt und ist nicht belastbar.

| Kennzahl | Stand |
|---|---:|
| Registrierte QA-Dateien | **14** |
| Runtime-freigegebene Dateien | **0** |
| Geprüfte Animationsgruppen in vorhandenen Szenen | **76** |
| Geprüfte Szenen mit Animationsgruppen | **7** |
| Finale benötigte Audio-Dateien | **noch zu ermitteln** |

Die 76 Animationsgruppen sind keine 76 verschiedenen Sounds. Viele teilen sich Foley (Schritte, Fahrzeuge, Tierlaute, Geräte-Loops); andere sind stumm oder gehören zu Voice/TV-Medien. Die vollständige Zuordnung jeder Sequenz zu SFX, Loop, Voice/Media oder stumm steht in **[AUDIO_SCENE_SEQUENCE_AUDIT.md](AUDIO_SCENE_SEQUENCE_AUDIT.md)**.

Die 180 importierten WAV-Rohdateien bleiben ungeprüfte Quellenkandidaten und zählen nicht als vorhandene Spielsounds. Musik/Radio und Voice/TTS werden als getrennte Medienbestände geführt.

## 2. Vorläufige Cue-Liste (nicht vollständig, Zählung ausgesetzt)

Status-Legende: **VORHANDEN-QA** = Datei im zentralen Register; **FEHLT** = noch keine passende QA-Datei; **BEDARF BELEGT** = Szene-/Gameplay-Dokument nennt das Ereignis; **MATERIALBEDINGT** = erst bei bestätigtem Boden/Trigger einsetzen.

| ID / Datei-Stamm | Soll-Dateien | Ist | Fehlt | Szene / Auslöser | Status / Beleg |
|---|---:|---:|---:|---|---|
| `ui_confirm` | 1 | 1 | 0 | Allgemeine erfolgreiche UI-/Gameplay-Aktion; Shop, Academy, Pflege, Job, Entsorgung | VORHANDEN-QA |
| `ui_error` | 1 | 1 | 0 | Fehlgeschlagener Kauf/Equip, ungültige Pflege-/Gameplay-Aktion | VORHANDEN-QA |
| `level_up` | 1 | 1 | 0 | Level-/Fortschrittsabschluss | VORHANDEN-QA |
| `plant_seed` | 1 | 1 | 0 | S04: Saat in Topf einsetzen | VORHANDEN-QA |
| `water_splash` | 1 | 1 | 0 | S04 und wiederverwendbare Pflanzenpflege: Gießen | VORHANDEN-QA |
| `fan_switch` | 1 | 1 | 0 | S02/S04: Ventilator-/Lüftersteuerung umschalten bzw. Stufe ändern | VORHANDEN-QA; Bediengefühl noch hörprüfen |
| `tent_zipper_open_short` | 1 | 1 | 0 | S04: Growzelt öffnen, kurzer Zipper-Abschnitt | VORHANDEN-QA |
| `tent_zipper_open_long` | 1 | 1 | 0 | S04: Growzelt öffnen, langer Zipper-Abschnitt | VORHANDEN-QA |
| `tent_zipper_close_short` | 1 | 1 | 0 | S04: Growzelt schließen, kurzer Zipper-Abschnitt | VORHANDEN-QA |
| `tent_zipper_close_long` | 1 | 1 | 0 | S04: Growzelt schließen, langer Zipper-Abschnitt | VORHANDEN-QA |
| `footstep_wood_006/007` | 2 | 2 | 0 | S01: Holztreppe zum Seedshop | VORHANDEN-QA; tatsächlicher Treppentrigger noch zu verifizieren |
| `footstep_concrete_006/007` | 2 | 2 | 0 | Harte Außenwege mit bestätigtem Betonboden | VORHANDEN-QA; Materialzuordnung je Szene prüfen |
| `footstep_laminate_001/002` | 2 | 0 | 2 | Innenräume mit tatsächlich vorhandenem Laminatboden | FEHLT – MATERIALBEDINGT |
| `footstep_gravel_001/002` | 2 | 0 | 2 | S08: Kieswege im Stadtpark | FEHLT – S08-Szenenguide nennt den Cue |
| `comedy_dog_poo_step` | 1 | 0 | 1 | S05: Spieler tritt auf Hundehaufen; Comic-Reaktion | FEHLT – S05-Guide |
| `comedy_glass_break` | 1 | 0 | 1 | S05: Fußball trifft Fenster / Glasbruch | FEHLT – S05-Guide |
| `comedy_trash_bin_clang` | 1 | 0 | 1 | S05: Metall-Mülleimerdeckel klappert | FEHLT – S05-Guide |
| `comedy_dog_bark` | 1 | 0 | 1 | S05: Hund erschrickt/bellt | FEHLT – S05-Guide |
| `comedy_pigeon_flutter` | 1 | 0 | 1 | S05: Taube fliegt bei Annäherung auf | FEHLT – S05-Guide |
| `comedy_slip_recover` | 1 | 0 | 1 | S06: Passant rutscht aus und fängt sich | FEHLT – S06-Guide |
| `comedy_items_scatter` | 1 | 0 | 1 | S06: Obst, Becher und Backwaren fallen/rollen auf den Boden | FEHLT – S06-Guide |
| `phone_ping` | 1 | 0 | 1 | S08: Handy-Ping bei Nachricht/Signal | FEHLT – S08-Guide |
| `paper_bag_rustle` | 1 | 0 | 1 | S06: Papiertüte kippt bei Stolper-/Rempelmoment um; S08: Papiertüten-Übergabe | FEHLT – S06-/S08-Guides; eine gemeinsame Datei für beide Szenen |
| `coin_clink` | 1 | 0 | 1 | S08: Münz-Übergabe | FEHLT – S08-Guide |
| `stealth_suspicion` | 1 | 0 | 1 | S08: Verdachts-/Aufmerksamkeitsstufe | FEHLT – S08-Guide |
| `stealth_alert` | 1 | 0 | 1 | S08: Alarm/Entdeckung durch Streife oder Zeugen | FEHLT – S08-Guide |
| `comedy_innocent_whistle` | 1 | 0 | 1 | S08: Unschuldig-Pfeifen des Kumpels | FEHLT – S08-Guide |
| `flashlight_click` | 1 | 0 | 1 | S08: Taschenlampe der Nachtstreife schaltet | FEHLT – S08-Guide |
| `comedy_bird_flyby` | 1 | 0 | 1 | S08: Amsel fliegt vorbei | FEHLT – S08-Guide |
| `bush_rustle` | 1 | 0 | 1 | S08: Busch raschelt als Ambient-/Stealth-Reaktion | FEHLT – S08-Guide |
| `smart_alert_warning` | 1 | 0 | 1 | MVP: hardwareabhängige Smart-Controller-Warnung bei konfiguriertem Grenzwert | FEHLT – MVP-Implementierungsplan; Sound-Event-Design festzulegen |
| `smart_alert_critical` | 1 | 0 | 1 | MVP: kritischer hardwareabhängiger Alarm | FEHLT – MVP-Implementierungsplan; Sound-Event-Design festzulegen |
| `harvest_shear_cut` | 1 | 0 | 1 | S04/Post-Harvest: sichtbarer Schnitt mit Ernteschere | FEHLT – MVP-Ziel umfasst vollständigen Grow bis Ernte; Animation/Trigger mit CHAR-01 abgleichen |
| `harvest_plant_handling` | 1 | 0 | 1 | S04/Post-Harvest: sichtbares Aufnehmen/Ablegen der Ernte | FEHLT – MVP-Ziel/Animationsclips carry/place; nur bei tatsächlicher Animation |
| `curing_jar_lid` | 1 | 0 | 1 | Post-Harvest: Glas öffnen/schließen bzw. Curing-Burp | FEHLT – optionale physische Verfeinerung; generisches UI-Feedback allein ist bereits vorhanden |

**Zählhinweis:** Die Tabelle enthält 39 Dateien. Die gemeinsame Papiertüten-Datei deckt S06 und S08 ab; es wird kein zweites Tüten-Sample gezählt. Laminat und Kies sind zwei Takes je Material. Für die vier bereits vorhandenen Footsteps gilt weiterhin: keine weiteren Footstep-Varianten beschaffen, bevor der vorhandene Bestand konsolidiert und gehört wurde.

## 3. Vorläufige Ambience-Liste (nicht vollständig, Zählung ausgesetzt)

Je Szene wird ein wiederverwendbarer, sauber loopender Grundraumklang angesetzt. S08 hat zwei klar dokumentierte Tageszustände und deshalb zwei getrennte Loops. Die Übergangsszenen S05/S06 erhalten keinen eigenen Dauerloop: laut City-Map-Spezifikation sind sie kurze Durchlauf-/Übergangsbilder.

| Ambience-ID | Anzahl | Szene / Klangbild | Ist | Fehlt |
|---|---:|---|---:|---:|
| `AMB_GROWSHOP` | 1 | S01: Innenraum/Shop, dezente Ladenatmosphäre | 0 | 1 |
| `AMB_SEEDSHOP_CLEANROOM` | 1 | S02: Reinraum-/Growraum-Grundton, leise Lüftung | 0 | 1 |
| `AMB_LIVINGROOM` | 1 | S03: ruhiger Wohnraum-Grundton | 0 | 1 |
| `AMB_GROWTENT` | 1 | S04: Zelt-/Geräte-Grundton, dezente Lüftung | 0 | 1 |
| `AMB_BALCONY` | 1 | S07: Außenluft/Wind, dezente Stadtferne | 0 | 1 |
| `AMB_PARK_DAY` | 1 | S08: Tag, Vögel und leichter Wind | 0 | 1 |
| `AMB_PARK_NIGHT` | 1 | S08: Nacht, Grillen und nächtliche Außenatmosphäre | 0 | 1 |
| `AMB_JOB_WAREHOUSE` | 1 | S09: Warenlager/Logistik, Raumton | 0 | 1 |
| `AMB_DISPOSAL_YARD` | 1 | S10: Innenhof-/Entsorgungsbereich, Außenraumton | 0 | 1 |

**Status:** Alle neun Loops fehlen. S08 Day/Night sind im S08-Integrationsguide explizit als Audio-Triggers benannt. Die übrigen sieben Loops sind die minimale Grundraum-Abdeckung der kanonischen, als Spielorte registrierten Szenen; Klangbild und Lautstärke müssen je Szene bei der Umsetzung geprüft werden.

## 4. Nicht als eigene Dateien zählen

- Kauf, Equip, Unequip, Pflanzenpflege ohne sichtbare Foley-Animation, Academy-Bestätigung, Jobstart und Entsorgung verwenden vorhandene `ui_confirm`/`ui_error`; keine dedizierten Duplikate.
- Reine Navigation, Tabs, Slider, passive Simulations-Ticks und Statuswechsel bleiben stumm.
- Musik/Radio: fünf Senderprofile existieren, aber Track-IDs/Playlists sind leer. Erst nach Musik-Scope und Trackliste kann eine belastbare Track-Dateizahl ausgewiesen werden.
- TTS/Voice: erst nach Dialog-/Sprecherliste zählbar.
- Keine zusätzlichen Tür-, Auto-, Katzen-, Ventilator- oder Prop-Sounds nur aufgrund eines sichtbaren Bildobjekts. Sie werden erst aufgenommen, wenn eine konkrete, tatsächlich abgespielte Interaktion/Animation existiert.
- S05/S06/S08-Guide-Cues werden als Spiel-Soll geführt, obwohl die Runtime-Callsites noch nicht vollständig verdrahtet sind. Das ist eine Integrationslücke, kein Grund, diese dokumentierten Ereignisse aus der Bedarfsliste zu löschen.

## 5. Vorläufige Szenenabdeckung und offene Klärungen

| Szene | Audio-Soll aus belegten Aktionen/Dokumenten | Status |
|---|---|---|
| S01 Growshop | UI confirm/error; Shop-Aktionen teilen die generischen Cues; Growshop-Ambience | UI vorhanden; Ambience fehlt |
| S02 Seedshop/Mutterpflanzenraum | UI confirm/error; Lüfter-Cue wiederverwendbar; Cleanroom-Ambience | UI/Fan vorhanden; Ambience fehlt |
| S03 Wohnzimmer | UI confirm für Tablet/Journal; Laminat-Footsteps nur bei bestätigtem Boden; Wohnraum-Ambience | Confirm vorhanden; Boden/Ambience offen |
| S04 Schlafzimmer/Growzelt | Zipper open/close, Saat, Wasser, Fan, UI confirm/error; Ernte-Foley; Growtent-Ambience | Kern-SFX vorhanden; Ernte-Foley/Ambience fehlen |
| S05 Wohnstraße | Hundehaufen, Glasbruch, Mülleimer, Hundebellen, Tauben-Flattern | 5 Dateien fehlen; Guide dokumentiert alle Trigger |
| S06 Einkaufsstraße | Ausrutschen, Tütenrascheln, verstreute Gegenstände | 3 Dateien fehlen; Guide dokumentiert beide Comedy-Abläufe |
| S07 Balkon | Grow-Aktionen verwenden vorhandene Pflanzenpflege-Cues; Balkon-Ambience | Ambience fehlt; eigener Szenen-Interaktionsvertrag noch nicht vollständig dokumentiert |
| S08 Stadtpark | Day/Night-Ambience, Handy, Tüte, Münze, Kies-Footsteps, Stealth, Pfeifen, Taschenlampe, Vogel, Busch | 11 One-Shots + 2 Ambiences fehlen |
| S09 Job-Lager | Jobstart nutzt UI confirm; Lager-Ambience | Ambience fehlt; keine konkrete Arbeits-Foley-Aktion im aktuellen Interaktionskatalog belegt |
| S10 Entsorgung | Entsorgung nutzt UI confirm/error; Innenhof-Ambience | UI vorhanden; Ambience fehlt |

## 6. Ist-Bestand – Quelle der 14 QA-Dateien

- 10 projekt-eigene Original-SFX: `ui_confirm`, `ui_error`, `level_up`, `plant_seed`, `water_splash`, `fan_switch`, vier Growzelt-Zipper-Dateien.
- 4 Kenney-CC0-Footsteps: 2 Holz, 2 Beton.
- Dateigenauer Nachweis: `game_assets/audio/sfx/assets_meta.json`.
- Keine dieser 14 Dateien ist hörfreigegeben oder in Runtime promoted.
- 180 importierte WAV-Rohdateien im Quellenordner sind noch nicht gescreent und zählen nicht als erfüllte Soll-Dateien.

## 7. Verbindliche nächste Reihenfolge

1. **Bestand konsolidieren:** 14 QA-Dateien und 180 Rohkandidaten gegen diese Soll-Liste abgleichen; keine neuen Footsteps auf Verdacht importieren.
2. **Lücken nach Priorität:** S04/Post-Harvest und Smart-Controller-MVP-Lücken zuerst; danach die dokumentierten S05/S06/S08-Ereignisse; Ambiences als eigener Produktionsblock.
3. **Runtime-Integration:** Szenen-Cues mit WORLD-03/GAME-04-Triggern verbinden; keine Cue-ID ohne echten Trigger.
4. **QA und Hörfreigabe:** technische Prüfung und ein gemeinsamer Review-Mix je fertig kuratierter Gruppe; keine Runtime-Promotion ohne ausdrückliche Nutzerfreigabe.

## 8. Referenzen

- `docs/assets/SCENE_REGISTRY.md`
- `docs/assets/AUDIO_INVENTORY.md`
- `docs/assets/AUDIO_SPEC.md`
- `docs/implementation/MVP-Implementierungsplan.md`
- `docs/assets/CITY_MAP_NAVIGATION_SPEC.md`
- `game_assets/scenes/S05_stadtstrasse_01/INTEGRATION_GUIDE.md`
- `game_assets/scenes/S06_stadtstrasse_02/INTEGRATION_GUIDE.md`
- `game_assets/scenes/S08_stadtpark/INTEGRATION_GUIDE.md`
- `lib/app/audio_service.dart`
- `lib/game/gameplay_interaction.dart`
- `lib/ui/game/world_stage_screen.dart`
- `lib/ui/game/grow_room_screen.dart`
- `lib/ui/shop/dmi_growshop_screen.dart`
- `lib/ui/shop/seedshop_screen.dart`
- `lib/ui/harvest/harvest_screen.dart`
- `game_assets/audio/sfx/assets_meta.json`
