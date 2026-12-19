# AUDIO_SCENE_SEQUENCE_AUDIT – Audio-Bedarf aus Szenen-Animationen

**Stand:** 19.12.2026  
**Quelle:** Reale Bildsequenzen und Szenen-Manifeste in `game_assets/scenes/`.  
**Zweck:** Sichtbare Bewegungen und Zustandswechsel in konkrete Audio-Ereignisse übersetzen. Nicht jedes animierte Bild braucht einen eigenen Sound: identische Foley-Ereignisse werden geteilt, reine Licht-/UI-/Zustandsanimationen bleiben stumm, Voice/Musik werden separat geführt.

## 1. Scan-Ergebnis

In den vorhandenen Szenenordnern wurden **76 benannte Animationsgruppen** gefunden:

| Szene | Animationsgruppen | Schwerpunkte |
|---|---:|---|
| S01 Growshop | 24 | 4 Fußgänger-/Fahrzeugtypen, Shopkeeper/Kunden, Katze, Türgong, Geräte-Loops |
| S02 Seedshop | 3 | Katze, Reinraum-Mikroanimationen, Clip-Ventilator |
| S03 Wohnzimmer | 18 | Haushaltsroboter, Telefon, TV, Kamin, Ventilatoren, Pflanzen, Tee |
| S04 Schlafzimmer/Growzelt | 3 | Schlafzimmer-/Zelt-Loops, Zeltöffnung; zusätzliche 6-Frame-Zipper-Sequenz und Zustandsbilder |
| S05 Wohnstraße | 6 | Jogger, Kinderwagen, Autos/Fahrrad, Tauben, Mülleimer/Hund |
| S06 Einkaufsstraße | 5 | Passanten, Ausrutschen, Tütenunfall, Bus/Fahrradkurier |
| S08 Stadtpark | 17 | Buddy-Aktionen, Stealth, Polizei, Zeugen, Tiere, Park-Ambience |
| **Summe** | **76** | zuzüglich interaktiver Zustands-Sprites und statischer Szenenereignisse |

S07, S09 und S10 enthalten im aktuellen Szenenordner keine entsprechenden Bildsequenzbestände (jeweils nur wenige Begleitdateien). Aus ihnen lassen sich daher derzeit keine zusätzlichen visuellen Animations-Cues ableiten. Das ist kein Beweis, dass diese Szenen später keine Sounds brauchen.

## 2. Sequenz-für-Sequenz-Abgleich

Status:
- **SFX:** sichtbare Aktion braucht ein konkretes Foley-/Mechanik-Ereignis.
- **LOOP:** sichtbare Dauerbewegung braucht bei aktiver Wiedergabe einen passenden Loop.
- **VOICE/MEDIA:** Sprach-/TV-/Musikinhalt; separate Voice-/Musikliste, nicht als SFX zählen.
- **SHARED:** vorhandener oder neu anzulegender gemeinsamer Cue deckt mehrere Sequenzen ab.
- **STUMM/OPTIONAL:** reine Deko-/Licht-/Statusanimation ohne zwingenden Ton; nur bei tatsächlichem Gameplay-Feedback vertonen.

### S01 – Growshop (24 Gruppen)

| Bildsequenz | Sichtbarer Vorgang | Audio-Anforderung |
|---|---|---|
| pedestrian_coffee | Passant geht mit Kaffee | SHARED: normale Gehschritte; Tasse nur bei sichtbarer Handhabung |
| pedestrian_dogwalker | Hund und Halter gehen | SHARED: Gehschritte + optional Hundepfoten/Leine; Bellen nur bei Aktion |
| pedestrian_skater | Skateboarder fährt vorbei | SFX/LOOP: Skateboard-Rollen und optional kurze Fugen-/Push-Impulse |
| pedestrian_wagon3pots | Person zieht Pflanzenwagen | SHARED: Gehschritte + Wagenrollen |
| vehicle_car_mint | Auto fährt vorbei | SHARED: Stadtverkehr/Auto-Pass-by |
| vehicle_van_white | Transporter fährt vorbei | SHARED: Auto-/Transporter-Pass-by |
| vehicle_cargobike | Lastenrad fährt vorbei | SHARED: Fahrrad-Freilauf/Rollen |
| vehicle_scooter | Roller fährt vorbei | SFX: kleiner Motor-Pass-by |
| animated_props – DWC-Eimer | Wasser-/Luftblasen-Loop | LOOP: leises Blubbern/Pumpe |
| animated_props – Clip-Ventilator | Rotor und Schwenkkopf | LOOP: Ventilator-Motor/Luft |
| animated_props – Klima-Controller | LED/Balkenanzeige | STUMM im Idle; kurzer UI-Beep nur bei Interaktion/Alarm |
| animated_props – Luftbefeuchter | Nebel-/Dampf-Loop | LOOP: Ultraschall-Hum/feines Zischen |
| cat_groom_settle | Katze putzt sich und legt sich hin | SFX/LOOP: Lecken/Fellpflege, Schnurren |
| cat_sleep | Katze schläft | LOOP: leises Schnurren/Atmen, optional |
| cat_wake_greet | Katze wacht auf und begrüßt | SFX: Miauen |
| customer_hoodie_browse | Kunde schaut sich um | VOICE/OPTIONAL: kein Pflicht-SFX; Schritte bei Positionswechsel |
| customer_tote_browse | Kundin stöbert | VOICE/OPTIONAL: kein Pflicht-SFX; Schritte bei Positionswechsel |
| mug_steam | Heißgetränk dampft | STUMM als Dampf; Kessel-/Tassen-SFX nur bei Zubereitung/Abstellen |
| shopkeeper_clipboard | Verkäufer schreibt/prüft Klemmbrett | SFX: kurzes Stift-/Papier-Foley, wenn die Bewegung tatsächlich abgespielt wird |
| shopkeeper_idle | Verkäufer steht/atmet | STUMM |
| shopkeeper_talk | Verkäufer spricht | VOICE/TTS |
| shopkeeper_upper_explain | Verkäufer erklärt | VOICE/TTS |
| shopkeeper_upper_idle | Verkäufer-Idle | STUMM |
| shopkeeper_upper_react | Verkäufer reagiert | VOICE/TTS oder kurzer Reaktions-SFX je nach Dialog |
| shopkeeper_upper_talk | Verkäufer spricht | VOICE/TTS |
| shopkeeper_wave | Verkäufer winkt | STUMM oder VOICE-Gruß; kein zwingender Foley |
| door_security | Tür-/Sicherheitszustände | SFX: Türmechanik + Türgong/Eintrittssignal; vorhandene Bell-State-Grafik beachten |

### S02 – Seedshop / Mutterpflanzen-Reinraum (3 Animationsgruppen + Zustandsbilder)

| Bildsequenz | Sichtbarer Vorgang | Audio-Anforderung |
|---|---|---|
| airlock_door_states | Schleusentür schließt/öffnet in 4 Zuständen | SFX: gedämpfte Türmechanik/Dichtung; optional kurzer Schleusen-Piep bei tatsächlicher Verriegelung |
| cellar_cat_sequence | Katze in 2 unabhängigen Loops | SHARED: Schnurren/Miauen aus S01, je nach dargestellter Aktion |
| cellar_micro_loops | 3 unabhängige Mikro-Loops | je nach Zeile: Geräusch nur für tatsächlich bewegtes Gerät/Objekt; statische Deko stumm |
| clip_fan_loop | Ventilator läuft, Pflanzen bewegen sich im Luftstrom | SHARED LOOP: Ventilator-/Luftstrom, Pflanzenrascheln nur dezent |

### S03 – Wohnzimmer (18 Gruppen)

| Bildsequenz | Sichtbarer Vorgang | Audio-Anforderung |
|---|---|---|
| ai_robot_actions_a | Saugroboter läuft / winkt | LOOP/SFX: leiser Motor-/Rollenloop; Winken stumm |
| ai_robot_actions_b | Roboter wischt / gießt | SFX: Bürsten-/Wischgeräusch und Wasser-Gießen |
| anim_curtains_tea | Tee dampft / Gardine bewegt sich | SFX: Teekessel-/Tassen-Foley nur bei Bedienung; LOOP: sehr leiser Luftzug für Gardine optional |
| anim_fan_ceiling | Decken-/Tischventilator rotiert | LOOP: Ventilator-Motor/Luftstrom |
| anim_plant_clock | Pflanze bewegt sich / Kerze flackert | LOOP: dezentes Blätterrascheln; Kerzenflackern STUMM |
| anim_window_street | Auto und Passant ziehen am Fenster vorbei | SHARED: Stadtverkehr und entfernte Schritte, stark gedämpft |
| battery_phone_notif | Handy vibriert/Benachrichtigung, Tablet-Notification, Laden | SFX: Benachrichtigungston + Vibrationssummen; Ladestatus selbst stumm |
| robot_humidifier_zombie | Luftbefeuchter / Nacht-Zombie am Fenster | LOOP: Luftbefeuchter-Hum; SFX: kurzer Jumpscare-Sting/Schrecklaut nur beim Zombie-Trigger |
| tv_boot_langdumm | TV startet | SFX: TV-Startton/Jingle |
| tv_caribbean | Karibik-Unterwasser-TV-Loop | MEDIA: TV-Programmton/Wasseratmo; als TV-Medienmix, nicht globaler SFX |
| tv_content_loops | TV-Inhalte inkl. Kamin/Botanik/UFO | MEDIA: programmspezifischer TV-Ton; Kamin-Knistern ggf. als Shared Loop |
| tv_content_loops_b | TV-Inhalte inkl. Fußball/Sci-Fi/Kochshow | MEDIA: Sportkommentar, Sci-Fi-/Showton; eigener TV-Medienpool |
| tv_content_loops_c | TV-Wetter, Musikkanal, Platformer | MEDIA: Sprache/Musik/Spielton; separate Track-/Dialogliste |
| tv_content_loops_d | weitere TV-Inhalte | MEDIA: pro tatsächlich aktivem Programm zuordnen |
| tv_fireplace_caribbean | Kamin-/Karibik-Loop | MEDIA/LOOP: Kamin-Knistern bzw. Wasser-/Unterwasseratmo |
| tv_news_weather | Nachrichten-/Wettermoderation | VOICE/TTS bzw. TV-Media |
| tv_ring_jumpscare | Geistermädchen-Jumpscare | SFX: kurzer Schreck-/Sting-Cue, getrennt vom S03-Nacht-Zombie nur falls anderes Timing/Charakter |
| tv_weather | Wettermoderation | VOICE/TTS bzw. TV-Media |

### S04 – Schlafzimmer / Growzelt (3 Loop-Gruppen + interaktive Sequenzen)

| Bildsequenz | Sichtbarer Vorgang | Audio-Anforderung |
|---|---|---|
| bedroom_loops | Gardine, Aroma-Diffuser, klingelnder Retro-Wecker | LOOP: Luftzug/Diffuser-Hum; SFX: Weckerklingeln |
| growtent_outside_seq | Growzelt-Tür öffnet sich | SHARED: Zipper öffnen/schließen; Timing mit Sequenz synchronisieren |
| tent_micro_loops | Kondenswasser tropft / Umluft strömt | LOOP: Tropfen bei Kondensation; SHARED: Ventilator-/Luftstrom |
| tent_zipper_seq_f01–f06 | 6-Frame-Reißverschluss-/Türöffnung | SFX: Zipper-Foley synchron über Öffnungsbewegung; nicht zusätzlich pro Frame zählen |
| tent_interior_states | Zuluftklappe, Kabel, Drain-Pfütze, Netz, Seilzüge | SFX nur bei tatsächlicher Bedienung: Klappe/Kabel/Seilzug; Pfütze kann Tropf-/Wassergeräusch auslösen |
| tent_led_* / tent_light_spill_* | Lichtzustände/LED-Overlays | STUMM im Dauerzustand; kurzer Schalterklick nur bei Ein-/Ausschalten |

### S05 – Wohnstraße (6 Gruppen)

| Bildsequenz | Sichtbarer Vorgang | Audio-Anforderung |
|---|---|---|
| comedy_bin_dog_loops | Metall-Mülleimer klappt; Hund erschrickt/bellt | SFX: Mülleimerdeckel + Hundebellen (beide explizit im Manifest) |
| pedestrian_jogger | Jogger läuft | SHARED: Lauf-Footsteps |
| pedestrian_stroller | Person schiebt Kinderwagen | SHARED: Gehschritte + Kinderwagenrollen |
| pigeon_bird_loops | Taube pickt und fliegt auf | SFX/LOOP: Picken/Gurren + Flügelschlag |
| vehicle_bike_commuter | Radfahrerin fährt vorbei | SHARED: Fahrrad-Freilauf/Rollen |
| vehicle_kombi_blue | Auto fährt vorbei | SHARED: Auto-Pass-by |

Zusätzliche interaktive Zustandsbilder: Fußball/Fensterbruch (`COMEDY_BALL_WINDOW`) braucht Ballaufprall + Glasbruch; Hundehaufen-Prop braucht nur dann einen Tritt-/Slip-Cue, wenn Spielerfigur sichtbar darauf tritt. Regen-/Schnee-Overlays brauchen passende Wetter-Ambience-Loops, wenn diese Wetterzustände im Spiel aktiv sind.

### S06 – Einkaufsstraße (5 Gruppen)

| Bildsequenz | Sichtbarer Vorgang | Audio-Anforderung |
|---|---|---|
| pedestrian_business | Passant geht mit Tasche/Smartphone | SHARED: Gehschritte; Smartphone-SFX nur bei aktiver Benachrichtigung |
| pedestrian_shopper | Passantin geht mit Papiertüten | SHARED: Gehschritte; Tütenrascheln bei Bewegung/Übergabe |
| pedestrian_slip_gag | Passant rutscht aus und fängt sich | SFX: Schuh-Rutsch, Stolper-/Recover-Foley |
| urban_small_props_xs | Tüte kippt, Obst, Becher, Backwaren fallen | SFX: Papiertüte + Obst-/Gegenstands-Aufprall + Flüssigkeits-/Becher-SFX; ein kuratierter Spill-Mix darf mehrere Props abdecken |
| vehicle_bikecourier | Fahrradkurier fährt vorbei | SHARED: Fahrrad-/Freilauf-SFX |
| vehicle_citybus | Elektrobus fährt vorbei | SFX/LOOP: Busmotor-/Reifen-Pass-by, Brems-/Türsignal nur bei sichtbarem Halt |

Zusätzliche Zustandsbilder: Ampel ROT/GRÜN kann ein akustisches Fußgänger-Signal erfordern, wenn eine Querung interaktiv ist. Rollgitter/Türen brauchen Mechanik-SFX nur bei tatsächlicher Öffnungs-/Schließanimation.

### S08 – Stadtpark (17 Gruppen)

| Bildsequenz | Sichtbarer Vorgang | Audio-Anforderung |
|---|---|---|
| buddy_alex_idle_handover | Alex übergibt Gegenstand | SFX: Übergabe-/Papier-/Objekt-Foley; Dialog als VOICE |
| buddy_alex_sit_stealth | Alex duckt sich/bleibt verborgen | SFX: Kleidung-/Grasrascheln; Stealth-Spannung nur bei aktiver Risikostufe |
| buddy_alex_walk | Alex geht | SHARED: Gehschritte passend zum Parkboden |
| buddy_marco_sit_run | Marco sitzt/läuft los | SHARED: Geh-/Lauf-Footsteps, Kleidung |
| buddy_marco_states | Marco wechselt Zustände | VOICE/SHARED: Dialogreaktion je nach Aktion; kein eigener Sound pro Pose |
| buddy_sam_sit_walk | Sam sitzt/geht | SHARED: Gehschritte |
| buddy_sam_states | Sam wechselt Zustände | VOICE/SHARED: Dialogreaktion je nach Aktion |
| hangout_prop_loops | Treffpunkt-Props bewegen sich | je tatsächlichem Objekt: leise Loop-Foley; keine pauschalen Propsounds |
| park_ambient_leaves_moths | Blätter/Motten bewegen sich | LOOP: Blätterrascheln; Flügelschlag optional nur bei klarer Nahaufnahme |
| park_ambient_loops | Park-Ambience-Loops | LOOP: Tag-/Nacht-Ambience, Vögel/Wind bzw. Grillen |
| park_animals_squirrel_bird | Eichhörnchen/Vogel | SFX: Tierbewegung/Picken/Flügelschlag; Vogelruf als Shared Nature Cue |
| patrol_officer_inspect | Streife inspiziert | SFX: Schritte/Uniform-Foley; Funk-/Ausrüstungsgeräusch nur bei sichtbarer Aktion |
| patrol_officer_night_walk | Nachtstreife läuft mit Taschenlampe | SHARED: Polizeischritte; SFX: Taschenlampenklick |
| patrol_officer_walk | Streife läuft | SHARED: Polizeischritte |
| witness_birdwatcher | Vogelbeobachter | SFX: Fernglas/Bewegung nur bei sichtbarer Bedienung; VOICE nur bei Dialog |
| witness_dogwalker_park | Hund und Halter laufen | SHARED: Gehschritte + Hundepfoten; Bellen nur bei Aktion |
| witness_neighbor_walk | Nachbar geht | SHARED: Gehschritte |

Zusätzliche Interaktionsgrafiken: Übergabe-Props enthalten Gegenstände für Handover; dafür konkrete Einzelsounds wie Münzklirren/Papiertüte nur nach Zuordnung des jeweiligen Props. Taschenlampen-Lichtkegel ist selbst stumm; der Schaltvorgang braucht einen Klick. Risiko-/Stealth-Icons sind UI-Zustände; Cue nur beim Stufenwechsel (Verdacht/Alarm), nicht als Loop pro Icon.

## 3. Abgeleitete gemeinsame Cue-Familien

Diese Liste ersetzt keine Dateivarianten-/Takeplanung, macht aber sichtbar, welche Klangfamilien die Animationen tatsächlich verlangen:

1. **Schritte/Foley:** normales Gehen, Laufen/Joggen, Polizeischritte, Hundepfoten; Materialien je bestätigtem Boden. Nicht für jede Figur eigene Fußschritte produzieren.
2. **Verkehr:** Auto-Pass-by, Transporter, Elektrobus, Motorroller, Fahrrad/Freilauf, Skateboard, Kinderwagen-/Pflanzenwagenrollen.
3. **Shop/Haustür:** Tür öffnen/schließen, Türgong, Sicherheits-/Schleusenmechanik, Rollgitter, Klemmbrett/Papier, Kunden-/Shopkeeper-Voice.
4. **Tiere:** Katze schnurren/lecken/miauen; Hund bellen/hecheln/Pfoten; Taube gurren/picken/auffliegen; Parkvögel; Eichhörnchen nur wenn Nahaktion sichtbar.
5. **Geräte/Haushalt:** DWC-Blubbern/Pumpe, Ventilator (Clip/Decke/Tisch/Zelt – ein Loop mit ggf. Varianten), Klima-Controller-Feedback, Luftbefeuchter/Diffuser, Saugroboter-Motor, Wischbürste, Wasser-Gießen, Teekessel/Tasse, Retro-Wecker, Kamin.
6. **Telefon/TV:** Handy-Ping und Vibration, TV-Start-Jingle, TV-Programmton (Nachrichten/Wetter/Musik/Sport/Spiel/Film/Umwelt), Jumpscare-Sting. TV-Programmton und Sprecher gehören in die separate Medien-/Voice-Liste.
7. **Stadt-/Wetter-Foley:** Regen, Schnee, Straßenverkehr-Grundbett, Ampel-Fußgängersignal (nur bei interaktiver Querung), Glasbruch, Ballaufprall, Metall-Mülleimer, Papiertüte/Spill, Obst-/Becher-Aufprall, Rutsch-/Recover.
8. **Park/Stealth:** Tag-/Nacht-Park-Ambience, Blätter/Wind, Gras-/Kleidungsrascheln, Handover-Objekte, Münze/Papier, Polizei-Funk/Ausrüstung, Taschenlampenklick, Verdachts-/Alarm-Stufenwechsel, Buddy-/Zeugen-Voice.

## 4. Was ausdrücklich nicht automatisch einen Sound bekommt

- Licht-Overlays, LED-Farben, Status-Icons, UI-Balken, statische Varianten, reine Idle-Posen.
- Alle Shopkeeper-/Buddy-Lipsyncs als einzelne SFX: Sprache gehört in Voice/TTS mit Dialog-/Sprecherliste.
- Jede einzelne Fahrzeug-/Fußgängeranimation mit eigenem Sample: wiederverwendbare Foley-/Verkehrsgruppen statt Dubletten.
- TV-Bildschirminhalte als globale SFX: je Programm Medien-/Musik-/Voice-Bestand.
- Dampf, Lichtstrahlen, Nebel oder Partikel nur wegen ihrer Visualisierung, sofern kein reales Gerät/Objekt hörbar ist.

## 5. Korrektur der bisherigen Soll-Zählung

Die frühere **48-Dateien-Zahl** wurde vor dieser visuellen Szenenprüfung erstellt und ist **nicht als vollständiger Spiel-Audio-Sollbestand bestätigt**. Sie darf nicht als finale Gesamtzahl verwendet werden.

Der bisherige registrierte Ist-Bestand bleibt **14 QA-Dateien**, davon 10 projekt-eigene SFX und 4 Footsteps. Die 180 importierten WAV-Rohkandidaten bleiben ungeprüft und werden nicht als erfüllter Bedarf gezählt.

**Nächster Zählschritt:** Die gemeinsamen Cue-Familien aus Abschnitt 3 in konkrete One-Shot-Dateien, Loops, Take-Anzahlen und Voice-/TV-Medien auflösen; danach die 14 vorhandenen Dateien dagegen abgleichen. So wird jede Bildsequenz abgedeckt, ohne 76 Animationen fälschlich in 76 unterschiedliche Sounds umzuwandeln.
