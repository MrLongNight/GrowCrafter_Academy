# AUDIO_NEEDS_MATRIX – vollständige Audio-Bedarfsmatrix

**Stand:** 29.12.2026 · P0 AUDIO – vollständige Szenen-/Gameplay-/UI-Erfassung · Branch `main`

## Zweck und verbindlicher Umfang

Diese Matrix ist die vollständige Bedarfsübersicht für **S01–S10, City-Map und globale UI-/System-Sounds**. Sie ersetzt die frühere, künstlich auf 14 One-Shots verengte Sicht. Erfasst sind Szenen-Ambiences, Wetter-/Tageszeitvarianten, Geräte-Dauerloops, Animationsereignisse, Spielerinteraktionen, Gameplay-Feedback, TV-/Radio-/Musikmedien und Footsteps. Einträge bleiben auch dann sichtbar, wenn eine Szene aktuell noch keine Assets/Animationen besitzt: dort ist der Bedarf als vorläufiger Szenenvertrag markiert und nicht stillschweigend ausgeschlossen.

**Spaltenvertrag:** exakt sechs Spalten je Sound-Eintrag: `sound_id` | `Typ` (`sfx` / `loop` / `ambience` / `ui` / `music` / `voice` / `media`) | `Szene / Auslöser` | `Prio` (`P0-MVP` / `P1-Polish` / `P2-Nice`) | `Bestand` (`QA vorhanden` / `CC0-Rohkandidat vorhanden` / `fehlt`) | `Quelle/Notiz`.

**Zählregel:** Eine Tabellenzeile ist ein Bedarfs-/Cue-Eintrag, keine einzelne Audiodatei oder Animationsframe. Wiederverwendbare Familien werden szenenübergreifend referenziert, bleiben aber je Szene/Trigger sichtbar. Varianten, Takes, Loop-Stems, Voice-/Musik-Tracks und Runtime-Callsites werden im nächsten Produktions-/Integrationsschritt konkretisiert. Rohkandidaten zählen nicht als QA oder Freigabe.

## Quellenabgleich und belastbare Grenzen

- Szenenprüfung: `game_assets/scenes/S01_growshop` bis `S10_*`, jeweils vorhandene `*_manifest.json`, `*_summary.md`, `INTEGRATION_GUIDE.md`, `l2_dynamic/**`; zusätzlich `city_map_manifest.json` und `IMPORT_SUMMARY.md`.
- Bewegungs-/Interaktionsprüfung: `docs/assets/AUDIO_SCENE_SEQUENCE_AUDIT.md`, `docs/gameplay/INTERACTION_MATRIX.md`, `docs/assets/AUDIO_INVENTORY.md`, `docs/assets/AUDIO_SPEC.md`.
- Das Animationsaudit zählt 76 Gruppen: S01 24, S02 3, S03 18, S04 3 plus Zipper-Sequenz/Zustände, S05 6, S06 5, S08 17. S07/S09/S10 haben aktuell keine Szenenmanifest-/Sequenzbestände (nur .gitkeep/Grundstruktur); diese fehlende Assetbasis wird als offene Bestandslage dokumentiert, nicht als Ausschluss.
- City-Map-Manifest: 15 Asset-Einträge einschließlich Stadt-LOD, Verkehrs-/Spezialfahrzeug-/Event-Overlays, Fußgänger-, Fahrrad-, Brunnen- und Dach-Dampf-Loops sowie Nacht-/Regen-FX.
- Die Interaktionsmatrix belegt u. a. Shop-/Seedshop-Öffnen, GrowLink, Journal, Zeltzonen/Lampe und die bestehenden Animationen. Der umfassendere Audio-Inventarvertrag belegt zusätzlich S09-Schichtstart, S10-Entsorgung, Shop-/GrowRoom-/Harvest-Aktionen und UI-Feedback.
- Statische Cleanplates, reine Licht-/LED-Overlays, Dampf als rein visueller Effekt, Idle-Posen, Status-Icons und Animationsframes erhalten nicht automatisch einen eigenen Sound. Der zugehörige Eintrag bleibt als stiller/bedingter Auslöser in der Notiz erkennbar, wenn er Teil einer hörbaren Sequenz ist.

## Vollständige Bedarfstabelle

| `sound_id` | Typ | Szene / Auslöser | Prio | Bestand | Quelle/Notiz |
|---|---|---|---|---|---|
| `s01.ambience.day` | ambience | S01 · Growshop tagsüber: Innenraum, Kundengeräuschbett, Straße gedämpft | P0-MVP | CC0-Rohkandidat vorhanden | Felix Blume, Freesound 710654 (CC0, 5:17, WAV 48 kHz/24-bit/Stereo): leerer Ladenraum mit entferntem Verkehr, Ventilator und AC. Hör-/Perspektiv-/Loop-Eignung vor QA prüfen; ersetzt keine separaten Pass-by-/Fan-Cues. https://freesound.org/people/felix.blume/sounds/710654/ |
| `s01.ambience.weather` | ambience | S01 · Fenster/Straße: Abend, Nacht, Regen, Schnee | P1-Polish | fehlt | Wetterbett je aktivem Zustand; Regen am Fenster separat layern, keine Licht-FX vertonen. |
| `s01.traffic.passby` | sfx | S01 · Auto, Transporter, Lastenrad passieren | P0-MVP | CC0-Rohkandidat vorhanden | „Car passing by“ (colorsCrimsonTears, Freesound 538687, CC0, 6.475 s, WAV 44.1 kHz/16-bit/Mono): möglicher einzelner Auto-Pass-by; deckt Transporter/Lastenrad nicht ab. Download, Perspektive, Pegel und Mixprüfung offen; keine QA-/Hör-/Runtime-Freigabe. https://freesound.org/people/colorsCrimsonTears/sounds/538687/ Zusätzlicher Stereo-Vergleichskandidat: „car_passing_by“ (zamoranqk, Freesound 808404, CC0, veröffentlicht 24.05.2025, 18.827 s, WAV 44.1 kHz/24-bit/Stereo); ebenfalls ungehört und nicht importiert, daher nur Rohkandidat, keine Freigabe. https://freesound.org/people/zamoranqk/sounds/808404/ |
| `s01.traffic.scooter` | sfx | S01 · Motorroller fährt vorbei (vehicle_scooter) | P1-Polish | fehlt | Eigenständiger kleiner Motor-/Reifen-Pass-by; nicht mit Fahrrad-/Auto-Foley verwechseln. |
| `s01.traffic.skateboard` | loop | S01 · Skater fährt vorbei | P1-Polish | fehlt | Roll-/Push-Loop mit kurzen Fugenimpulsen; nur während Fahrt. |
| `s01.pedestrian.foley` | sfx | S01 · Passanten/Dogwalker/Pflanzenwagen: Schritte, Leine, Rollen | P0-MVP | CC0-Rohkandidat vorhanden | FootstepsInCity.wav (zatar, Freesound 652426, CC0, 3:06, WAV 32 kHz/16-bit/Stereo): urbane Geh-/Schritte mit Verkehrskulisse; ungehört, Loop-/Perspektiv-/Materialprüfung offen, deckt Leine/Wagen nicht ab. https://freesound.org/people/zatar/sounds/652426/ |
| `s01.dwc.loop` | loop | S01 · DWC-Eimer: Wasser-/Luftblasen und Pumpe | P0-MVP | CC0-Rohkandidat vorhanden | pump_01.ogg (lavender-cc0-sounds/30-cc0-sfx-loops); Pumpenloop, Rohkandidat; Laufzeit-/Mixprüfung offen. |
| `s01.fan.loop` | loop | S01 · Clip-Ventilator: Rotor/Schwenkkopf | P0-MVP | CC0-Rohkandidat vorhanden | Gemeinsamer Ventilator-/Luftstrom-Rohkandidat: „Air vent (looped)“ (lfyaudio, Freesound 848969, CC0, 2:09, WAV 48 kHz/16-bit/Stereo), laut Quelle nahtlos loopbar; Gerätecharakter und Loop-Naht vor QA prüfen. https://freesound.org/people/lfyaudio/sounds/848969/ |
| `s01.humidifier.loop` | loop | S01 · Luftbefeuchter vernebelt | P1-Polish | fehlt | Ultraschall-Hum/feines Zischen; nur bei Betrieb. |
| `s01.cat.groom` | sfx | S01 · Katze putzt sich/legt sich hin | P1-Polish | fehlt | Lecken/Fellpflege als kurze Foley-Aktion. |
| `s01.cat.purr` | loop | S01 · Katze schläft/ruht | P1-Polish | fehlt | Leises Schnurren/Atmen, optional und nicht permanent dominant. |
| `s01.cat.meow` | sfx | S01 · Katze wacht auf und begrüßt | P1-Polish | fehlt | Miauen bei Wake-/Greet-Event. |
| `s01.shop.paper` | sfx | S01 · Shopkeeper prüft Klemmbrett/schreibt | P1-Polish | CC0-Rohkandidat vorhanden | foley-paper-slide.wav / foley-paper-touch.wav; Hör-/Lizenzprüfung vor QA. |
| `s01.shop.voice` | voice | S01 · Shopkeeper spricht/erklärt/reagiert | P1-Polish | fehlt | Voice/TTS-Dialogbestand, keine Lippenbewegungs-SFX pro Frame. |
| `s01.door.security` | sfx | S01 · Sicherheits-/Eingangstür, Öffnen/Schließen, Eintrittsgong | P0-MVP | CC0-Rohkandidat vorhanden | props-doorbell.wav / props-shop-bell.wav; Mechanik und Gong getrennt prüfen. |
| `s01.shop.transaction` | ui | S01 · Produkt kaufen/Inventar-Produkt ausrüsten | P0-MVP | QA vorhanden | ui.confirm_oneshot_QA.ogg / ui.error_oneshot_QA.ogg; generisches Feedback laut Service. Zusätzlicher Rohkandidat: cash-register-closing.wav (soundkit/sfx); generisches QA-Feedback bleibt unverändert. |
| `s02.ambience.cleanroom` | ambience | S02 · Seedshop/Reinraum: Raumton, Lüftung, Hygiene-Schleuse | P0-MVP | CC0-Rohkandidat vorhanden | CC0-Rohkandidat: „Room Tone, Deep Ventilation“ (Kinoton, Freisound 503255, veröffentlicht 23.01.2020, 3:05.414, WAV 48 kHz/24-bit/Stereo); tiefer, ruhiger Lüftungs-/Raumton als möglicher Seedshop-Reinraum-Bed-Kandidat. Akustische Hygiene-Schleuse/Vorraum-Perspektive nicht belegt; Download und Hör-/Mixprüfung offen, keine QA-/Nutzer-Hör-/Runtime-Freigabe. https://freesound.org/people/Kinoton/sounds/503255/ |
| `s02.airlock.door` | sfx | S02 · Schleusentür öffnet/schließt und dichtet ab | P0-MVP | CC0-Rohkandidat vorhanden | props-doorbell.wav nur prüfen, voraussichtlich Mechanik-Eigenproduktion; 4 Türzustände = ein Ereignis. |
| `s02.airlock.lock` | ui | S02 · Schleuse verriegelt/freigegeben | P1-Polish | CC0-Rohkandidat vorhanden | `mechanical-lock-light.wav` / `mechanical-lock-heavy.wav` als Mechanik-Kandidaten; Beep nur bei tatsächlichem Lock-State, kein Loop. |
| `s02.fan.loop` | loop | S02 · Clip-Fan / Pflanzenwind-Frames | P0-MVP | CC0-Rohkandidat vorhanden | Gemeinsamer Ventilator-/Luftstrom-Rohkandidat: „Air vent (looped)“ (lfyaudio, Freesound 848969, CC0, 2:09, WAV 48 kHz/16-bit/Stereo); Reinraum-/Clip-Fan-Perspektive und Loop-Naht vor QA prüfen. https://freesound.org/people/lfyaudio/sounds/848969/ |
| `s02.humidifier.loop` | loop | S02 · Luftbefeuchter in cellar_micro_loops | P1-Polish | fehlt | Geräte-Hum bei aktivem Betrieb. |
| `s02.aerocloner.loop` | loop | S02 · Aero-Kloner blubbert in cellar_micro_loops | P1-Polish | CC0-Rohkandidat vorhanden | pump_02.ogg (lavender-cc0-sounds/30-cc0-sfx-loops); Blubbern/Aerocloner, Rohkandidat; Laufzeit-/Mixprüfung offen. |
| `s02.climate.feedback` | ui | S02 · Klima-Controller-LEDs/Bedienung | P1-Polish | fehlt | Idle-LED stumm; Beep nur bei Eingabe/Alarm. |
| `s02.cat` | sfx | S02 · Zwei Katzen-Loops: neugierig an Schwelle / schlafend | P1-Polish | fehlt | Shared Katze aus S01: Miauen/Schnurren je Aktion. |
| `s02.purchase` | ui | S02 · Saatgut-Angebot kaufen | P0-MVP | QA vorhanden | ui.confirm / ui.error wiederverwenden; kein eigener Kassenklang belegt. |
| `s03.ambience.livingroom` | ambience | S03 · Wohnzimmer Tag/Abend/Nacht, Innenraum und Fensterstraße | P0-MVP | CC0-Rohkandidat vorhanden | fs-329533-room-tone-in-an-apartment-livi.ogg (barty-motion-graphics/ambience); Rohkandidat, Mix-/Hörprüfung offen. |
| `s03.robot.motor` | loop | S03 · Saugroboter fährt | P1-Polish | fehlt | Leiser Motor-/Rollenloop nur während Bewegung. |
| `s03.robot.wipe` | sfx | S03 · Roboter wischt/bürstet | P1-Polish | fehlt | Bürsten-/Wischkontakt als Aktion; Winken bleibt stumm. |
| `s03.robot.water` | sfx | S03 · Roboter gießt Pflanze | P1-Polish | QA vorhanden | water_splash_oneshot_QA.ogg wiederverwenden, wenn identischer Gießvorgang. |
| `s03.tea.kettle` | sfx | S03 · Tee: Kessel/Tasse wird tatsächlich bedient/abgestellt | P1-Polish | fehlt | Dampf-Loop selbst stumm; Foley nur für sichtbare Handhabung. |
| `s03.curtain.air` | loop | S03 · Vorhang bewegt sich im Luftzug | P1-Polish | fehlt | Sehr dezenter Luftzug optional; kein Sound pro Frame. |
| `s03.fan.loop` | loop | S03 · Decken-/Tischventilator rotiert | P1-Polish | fehlt | Gemeinsame Ventilatorfamilie, passende Distanz-/Drehzahlvariante. |
| `s03.plant.rustle` | loop | S03 · Pflanze bewegt sich | P1-Polish | fehlt | Leises Blätterrascheln; Kerzenflackern stumm. |
| `s03.traffic.window` | ambience | S03 · Auto/Passant hinter Fenster | P1-Polish | fehlt | Entferntes, stark gedämpftes Stadtbett; nicht Einzelpass-by voll laut. |
| `s03.phone.notification` | ui | S03 · Handy-/Tablet-Ping | P1-Polish | CC0-Rohkandidat vorhanden | digital-blip-clear.wav als Rohkandidat; QA fehlt. Zusätzlicher gemappter Kandidat: confirm-ui-beep.wav (soundkit/sfx). |
| `s03.phone.vibration` | sfx | S03 · Handy/Tablet vibriert sichtbar (battery_phone_notif) | P1-Polish | CC0-Rohkandidat vorhanden | `phone-vibrate-hand.wav` / `phone-vibrate-table.wav`; mechanisch-elektrisches Vibrationssummen getrennt vom Notification-Ping; nur bei tatsächlichem Vibrations-Event. |
| `s03.humidifier.loop` | loop | S03 · Luftbefeuchter läuft | P1-Polish | fehlt | Geräte-Hum während Betrieb. |
| `s03.zombie.sting` | sfx | S03 · Nacht-Zombie am Fenster: Jumpscare-Trigger | P1-Polish | fehlt | Einmaliger Schrecklaut/Sting, nicht an Idle-Animation koppeln. |
| `s03.tv.boot` | sfx | S03 · TV startet | P1-Polish | fehlt | Kurzer TV-Startton/Jingle. |
| `s03.tv.program` | media | S03 · TV-Inhalte: Nachrichten/Wetter/Musik/Sport/Sci-Fi/Kochshow/Spiel/Umwelt | P1-Polish | fehlt | Programmspezifischer Medienpool inkl. Sprache/Musik/Atmo; getrennte Rechte/Tracks. |
| `s03.tv.underwater` | media | S03 · TV-Karibik-/Unterwasserprogramm (tv_caribbean) | P1-Polish | fehlt | Eigenständige Wasser-/Unterwasser-Medienatmo, nur bei aktivem Programm; nicht mit Kamin-Loop doppeln. |
| `s03.fireplace.loop` | loop | S03 · TV-Kaminprogramm / sichtbarer Kamin | P1-Polish | fehlt | Knistern nur wenn Kamininhalt aktiv; nicht gleichzeitig mit anderem TV-Mix doppeln. |
| `s03.tv.jumpscare` | sfx | S03 · TV-Ring/Geistermädchen-Jumpscare | P1-Polish | fehlt | Eigenständiger Sting nur falls Timing/Charakter vom Zombie-Trigger verschieden. |
| `s03.phone.open` | ui | S03 · GrowLink-Handy öffnen / Benachrichtigung | P0-MVP | QA vorhanden | ui.confirm für Öffnen; Ping als separater Notification-Cue. |
| `s03.journal.open` | ui | S03 · Journal/Notebook öffnen, Papier umblättern | P0-MVP | CC0-Rohkandidat vorhanden | `book-page-flip.wav`, `props-page-turn.wav`, `foley-paper-slide.wav` / `foley-paper-touch.wav`; Paper-Flip getrennt prüfen. |
| `s03.world.doors` | sfx | S03 · Schlafzimmertür/Wohnungsausgang | P1-Polish | fehlt | Nur Tür-Foley wenn sichtbare Türanimation tatsächlich abgespielt wird; reine Navigation stumm. |
| `s04.ambience.bedroom` | ambience | S04 · Schlafzimmer Tag/Abend/Nacht, Fensterhof | P1-Polish | CC0-Rohkandidat vorhanden | fs-329569-roomtone-bedroom-yew.ogg (barty-motion-graphics/ambience); Rohkandidat, Mix-/Hörprüfung offen. |
| `s04.ambience.tent` | ambience | S04 · Growzelt-Innenraum Grundbett | P0-MVP | CC0-Rohkandidat vorhanden | Rohkandidat gemäß Nutzerentscheidung: „Air vent (looped)“ (lfyaudio, Freesound 848969, 2:09, WAV 48 kHz/16-bit/Stereo, CC0; https://freesound.org/people/lfyaudio/sounds/848969/). Leiser Grundbett-Kandidat; Innen-/Außenperspektive, Pegel und Loop-Naht vor QA prüfen. Nicht gehört, nicht importiert, keine QA-/Nutzer-Hör-/Runtime-Freigabe. |
| `s04.diffuser.loop` | loop | S04 · Aroma-Diffuser vernebelt | P1-Polish | fehlt | Leiser Geräte-Hum, solange aktiv. |
| `s04.alarm.clock` | sfx | S04 · Retro-Doppelglockenwecker klingelt | P1-Polish | fehlt | Weckerevent als One-shot/kurze Klingelphase; nur beim Trigger. |
| `s04.curtain.air` | loop | S04 · Gardine weht | P1-Polish | fehlt | Optionaler Luftzug; visuelle Bewegung allein kein Muss. |
| `s04.zipper.open` | sfx | S04 · Growzelt öffnen, 6-Frame-Sequenz | P0-MVP | QA vorhanden | tent_zipper_open_short/long_oneshot_QA.ogg; ein Ereignis über Sequenz, nicht sechs. |
| `s04.zipper.close` | sfx | S04 · Growzelt schließen | P0-MVP | QA vorhanden | tent_zipper_close_short/long_oneshot_QA.ogg; zwei Längen. |
| `s04.tent.fan.loop` | loop | S04 · Umluft-Luftstrom im Zelt | P0-MVP | CC0-Rohkandidat vorhanden | Gemeinsamer Ventilator-/Luftstrom-Rohkandidat: „Air vent (looped)“ (lfyaudio, Freesound 848969, CC0, 2:09, WAV 48 kHz/16-bit/Stereo); Zelt-Perspektive, Gerätecharakter und Loop-Naht vor QA prüfen. https://freesound.org/people/lfyaudio/sounds/848969/ Zusätzlicher alternativer Ventilator-Rohkandidat: „070916 Machine room air fan 1.wav“ (thaighaudio, Freesound 349686, CC0, veröffentlicht 11.07.2016, 60 s, WAV 48 kHz/16-bit/Mono, nah aufgenommener Lüfter mit leichtem Rasseln). Nur als alternative Lüftertextur für die gebündelte Hör-/Mixprüfung; Maschinenraum-Perspektive ist kein Beleg für die Zelt-Ambience und die Aufnahme ist nicht importiert oder freigegeben. https://freesound.org/people/thaighaudio/sounds/349686/ |
| `s04.tent.drip` | loop | S04 · Kondenswasser tropft / Drain-Pfütze | P1-Polish | CC0-Rohkandidat vorhanden | props-drip.wav als Rohkandidat; nur bei sichtbarem Tropfenereignis, QA fehlt. |
| `s04.tent.switch` | sfx | S04 · Lichtschalter / Lampen an-aus | P0-MVP | CC0-Rohkandidat vorhanden | `mechanical-switch-light.wav` / `mechanical-switch-heavy.wav`; Klick bei sichtbarer Bedienung, Licht-Overlays selbst stumm. |
| `s04.seed.plant` | sfx | S04 · Saat pflanzen | P0-MVP | QA vorhanden | plant_seed_oneshot_QA.ogg. |
| `s04.water` | sfx | S04 · Gießen | P0-MVP | QA vorhanden | water_splash_oneshot_QA.ogg. |
| `s04.feed` | sfx | S04 · Düngen / Dosieren | P1-Polish | fehlt | Generisches ui.confirm deckt Erfolg; Dosier-/Flaschen-Foley als eigener sichtbarer Vorgang. |
| `s04.harvest` | sfx | S04 · Ernte auslösen/Schere/Pflanzenkontakt | P1-Polish | fehlt | Ernteschere/Pflanzenschnitt nur bei tatsächlicher Animation; Harvest-UI hat eigenen Confirm. |
| `s04.fan.switch` | sfx | S04 · Lüftergeschwindigkeit ändern | P0-MVP | QA vorhanden | fan_switch_oneshot_QA.ogg; für Zuluft/Exhaust nur wiederverwenden wenn Bedienart passt. |
| `s04.equipment.loop` | loop | S04 · Zuluft/Abluft, Umluft, DWC-/Pumpe, Luftbefeuchter | P1-Polish | fehlt | Pro realem aktivem Gerät Loop; gemeinsame Ventilatorfamilie mit getrennten Mix-Varianten. |
| `s04.tent.klappe` | sfx | S04 · Zuluftklappe/Kabel/Seilzug/SCROG-Netz bedienen | P1-Polish | fehlt | Je physischer Interaktion passendes Mechanik-/Stoff-Foley, nicht für statische States. |
| `s04.curing.jar` | sfx | S04 · Curing-Glas öffnen/schließen/lüften | P1-Polish | CC0-Rohkandidat vorhanden | `foley-glass-touch.wav` / `foley-glass-slide.wav`; Deckel-/Glaspassung prüfen. |
| `s04.curing.workflow` | ui | S04/HarvestScreen · Curing starten/abschließen, Ernte einlagern | P0-MVP | QA vorhanden | ui.confirm für Erfolg, ui.error für Ablehnung; bekannte Runtime-Integrationslücke separat. |
| `s04.disposal` | ui | S04/HarvestScreen · Überschuss/verdorbene Ernte entsorgen | P1-Polish | QA vorhanden | ui.confirm / ui.error; kein neuer One-shot erforderlich. |
| `s05.ambience.day` | ambience | S05 · Wohnstraße Tag/Abend/Nacht | P1-Polish | fehlt | Straßenbett mit entfernter Stadt, Vögeln und Nachbarschaft. |
| `s05.ambience.weather` | ambience | S05 · Regen/Schnee und nasse Fahrbahn | P1-Polish | CC0-Rohkandidat vorhanden | rain.ogg (lavender-cc0-sounds/30-cc0-sfx-loops); Wetterloop, Rohkandidat; Mix-/Hörprüfung offen. |
| `s05.traffic.car` | sfx | S05 · Kombi fährt vorbei | P1-Polish | fehlt | Shared Auto-Pass-by; Fahrzeugloop nur bei aktiver Fahrt. |
| `s05.bike` | sfx | S05 · Radfahrerin fährt vorbei | P1-Polish | fehlt | Freilauf/Rollen/Tretbewegung als kurzer Pass-by. |
| `s05.jogger` | sfx | S05 · Jogger läuft | P1-Polish | fehlt | Lauf-Footsteps, materialabhängig. |
| `s05.stroller` | sfx | S05 · Person schiebt Kinderwagen | P1-Polish | fehlt | Schritte + leises Kinderwagenrollen. |
| `s05.pigeon` | sfx | S05 · Taube pickt/gurrt/fliegt auf | P1-Polish | fehlt | Picken/Gurren/Flügelschlag als gemeinsame Taubenfamilie. |
| `s05.bin` | sfx | S05 · Metall-Mülleimer klappt (COMEDY_TRASH_BIN_CLANG) | P1-Polish | fehlt | Metallklang, klar synchron zum Deckel-Frame. |
| `s05.dog` | sfx | S05 · Hund erschrickt/bellt (COMEDY_DOG_BARK_STARTLE) | P1-Polish | CC0-Rohkandidat vorhanden | barking_01.ogg (lavender-cc0-sounds/80-CC0-creature-SFX); Bellen als Rohkandidat, QA-/Hörfreigabe offen. |
| `s05.ball.glass` | sfx | S05 · COMEDY_BALL_WINDOW: Fußballaufprall und Fensterbruch | P1-Polish | fehlt | Zwei getrennte Transienten; nur bei tatsächlichem Event. |
| `s05.dogpile.contact` | sfx | S05 · Spieler tritt sichtbar in Hundehaufen (interaktives Zustandsbild) | P1-Polish | fehlt | Bedingter Schuh-/Kontakt-Foley ausschließlich beim tatsächlichen Treffer; kein Sound für statisches Prop. |
| `s05.weather.footing` | loop | S05 · Regenpfütze/Blätter und Wetterbett | P1-Polish | fehlt | Boden-/Wetterloop nur bei aktiver Szene und Zustand. |
| `s06.ambience.day` | ambience | S06 · Einkaufsstraße Tag/Abend/Nacht | P1-Polish | fehlt | Café-/Shop-/Straßenmix, Perspektive und Tageszeit. |
| `s06.ambience.weather` | ambience | S06 · Regen/Schnee, Straße und Zebrastreifen | P1-Polish | fehlt | Wettervarianten inkl. Spritz-/Reifenbett. |
| `s06.bus` | sfx | S06 · Elektrobus fährt vorbei / hält sichtbar | P1-Polish | fehlt | Busmotor/Reifen-Pass-by; Brems-/Türsignal nur bei Halt. |
| `s06.bike` | sfx | S06 · Fahrradkurier fährt vorbei | P1-Polish | fehlt | Freilauf/Rollen/Tretbewegung. |
| `s06.pedestrians` | sfx | S06 · Passanten gehen, Shopper mit Papiertüten | P1-Polish | CC0-Rohkandidat vorhanden | footstep_concrete_000.ogg (Kenney Impact Sounds/CC0); Beton-Footstep-Rohkandidat, QA-/Hörfreigabe offen. |
| `s06.slip` | sfx | S06 · COMEDY_SLIP_RECOVER: Ausrutschen und Recover | P1-Polish | fehlt | Schuh-Rutsch, Stolpern, Recover-Foley synchron über 4 Frames. |
| `s06.bag.spill` | sfx | S06 · COMEDY_BAG_SPILL: Tüte, Obst, Kaffee, Backwaren fallen | P1-Polish | CC0-Rohkandidat vorhanden | foley-paper-slide/touch.wav + props-splash.wav; Obst/Becher-Aufprall separat noch zu prüfen. |
| `s06.rollgate` | sfx | S06 · Growshop-Nachtrollgitter öffnet/schließt | P1-Polish | fehlt | Metall-/Motor-Mechanik nur bei echter Bedienanimation. |
| `s06.traffic.signal` | ui | S06 · Fußgängerampel ROT/GRÜN bei interaktiver Querung | P1-Polish | fehlt | Akustisches Signal nur wenn Querung Gameplay-Interaktion ist; reine Ampel-State stumm. |
| `s06.shop.door` | sfx | S06 · Café-/Growshop-Tür öffnet/schließt | P1-Polish | CC0-Rohkandidat vorhanden | props-doorbell.wav / props-shop-bell.wav prüfen; Mechanik separat. |
| `s07.ambience.balcony` | ambience | S07 · Balkon: Außenraum Tag/Abend/Nacht, Nachbarschaft | P1-Polish | fehlt | Szenenordner enthält nur .gitkeep; Bedarf als Szenenvertrag, Details nach Asset-Lieferung. |
| `s07.weather` | ambience | S07 · Balkon: Regen/Wind/Vögel nach Wetterzustand | P1-Polish | fehlt | Kein Manifest/Sequenzbestand aktuell; keine stillschweigende Auslassung. |
| `s07.plants` | loop | S07 · Balkonpflanzen bewegen sich bei Wind | P1-Polish | fehlt | Loop falls Pflanzen-/Windanimationen im Szenenaufbau aktiviert werden. |
| `s07.interactions` | sfx | S07 · Balkon-Tür, Pflanzenpflege, Gießkanne/Equipment | P1-Polish | fehlt | Tür-/Gieß-/Geräte-Foley bei konkreten Spieleraktionen; Szenenassets/Hotspots fehlen derzeit. |
| `s08.ambience.day` | ambience | S08 · Stadtpark Tag: Vögel, Wind, Blätter, entfernte Stadt | P1-Polish | fehlt | Park-Ambience-Loop mit Tagvariante. |
| `s08.ambience.night` | ambience | S08 · Stadtpark Abend/Nacht: Grillen, Nachtvögel, Wind | P1-Polish | CC0-Rohkandidat vorhanden | eerie_wind.ogg (redeclipse-ambience); Nacht-Atmo, Rohkandidat; Mix-/Hörprüfung offen. |
| `s08.leaves` | loop | S08 · Blätter/Motten und Hangout-Props bewegen sich | P1-Polish | fehlt | Blätterrascheln; Props nur wenn akustisch plausibel bewegt. |
| `s08.buddy.foley` | sfx | S08 · Alex/Marco/Sam gehen, laufen, ducken, übergeben Gegenstand | P1-Polish | CC0-Rohkandidat vorhanden | footstep_grass_000.ogg (Kenney Impact Sounds/CC0); Materialzuordnung zum Grasweg, QA-/Hörfreigabe offen. |
| `s08.patrol.foley` | sfx | S08 · Polizei geht/prüft, Uniform/Ausrüstung | P1-Polish | fehlt | Schritte, Stoff, Funk/Ausrüstung nur bei sichtbarer Bedienung. |
| `s08.flashlight` | sfx | S08 · Nachtstreife schaltet Taschenlampe | P1-Polish | fehlt | Klick beim Ein-/Ausschalten; Lichtkegel selbst stumm. |
| `s08.animals` | sfx | S08 · Eichhörnchen/Vogel/Tauben/Hund in Parksequenzen | P1-Polish | fehlt | Picken, Flügelschlag, Rufe, Pfoten; Shared Nature-/Animal-Familien. |
| `s08.stealth` | ui | S08 · Stealth-/Risiko-Status wechselt Verdacht/Alarm | P1-Polish | fehlt | Kurze Status-Cues nur bei Stufenwechsel; kein Ton pro Icon/Frame. |
| `s08.stealth.foley` | sfx | S08 · Buddy duckt sich/bleibt verborgen (buddy_alex_sit_stealth) | P1-Polish | fehlt | Dezentes Gras-/Kleidungsrascheln beim tatsächlichen Bewegungs-Event; getrennt vom UI-Risiko-Cue. |
| `s08.handover` | sfx | S08 · Buddy-Übergabe-Props: Papier/Gegenstand/Münze | P1-Polish | CC0-Rohkandidat vorhanden | paper_01.ogg (lavender-cc0-sounds/100-CC0-SFX), paper-crumple.wav (soundkit/sfx), money-coin-drop.wav (sfx-kit/money); Materialvarianten als Rohkandidaten, QA-/Hörfreigabe offen. |
| `s08.voice` | voice | S08 · Buddy-/Zeugen-/Polizei-Dialoge | P1-Polish | fehlt | Voice/TTS-/Dialogbestand; getrennt von Foley. |
| `s08.witness.binocular` | sfx | S08 · Vogelbeobachter benutzt Fernglas (witness_birdwatcher) | P1-Polish | fehlt | Leises Handling-/Fokussierrad-Foley nur bei sichtbarer Bedienung; Idle-Pose bleibt stumm. |
| `s09.ambience.warehouse` | ambience | S09 · Job-Lager: Hall, Lüftung, Lagergrundton | P1-Polish | fehlt | Szenenordner aktuell nur .gitkeep; Bedarf aus Job-/Schicht-Interaktion. |
| `s09.equipment.loop` | loop | S09 · Lagerlüftung/Transport-/Arbeitsgeräte sofern vorhanden | P1-Polish | fehlt | Keine Asset-Belege vorhanden; zu konkretisieren, aber Bedarf explizit erfasst. |
| `s09.job.start` | ui | S09 · Schicht starten/fortsetzen (job.start_shift) | P1-Polish | QA vorhanden | ui.confirm; Audio-Event im Gameplay-Interaktionsvertrag. |
| `s09.job.work` | sfx | S09 · Arbeitsaktion/Tool-use während Schicht | P1-Polish | fehlt | use_tool-Animation belegt; konkrete Werkzeug-/Objekt-Foley nach Szenenasset. |
| `s09.job.complete` | ui | S09 · Schichtende/Ergebnis/Auszahlung | P1-Polish | fehlt | Nur wenn eigener aktiver Eventpfad; Erfolgs-/Fehlerfeedback wiederverwenden. |
| `s10.ambience.disposal` | ambience | S10 · Entsorgungsbereich: Außen-/Innenraum, Lüftung/Behälter | P1-Polish | fehlt | Szenenordner aktuell nur .gitkeep; Bedarf aus Entsorgungs-Gameplay. |
| `s10.disposal.container` | sfx | S10 · Behälter/Deckel/Material wird entsorgt | P1-Polish | fehlt | Physisches Einwerfen/Deckel nur wenn im Spiel sichtbar; nicht aus UI-Aktion ableiten. |
| `s10.disposal.action` | ui | S10 · Überschuss entsorgen (inventory.dispose_surplus) | P1-Polish | QA vorhanden | ui.confirm; Audio-Event im Gameplay-Interaktionsvertrag. |
| `s10.disposal.harvest` | ui | S10/HarvestScreen · verdorbene Ernte entsorgen | P1-Polish | QA vorhanden | ui.confirm / ui.error; derzeitige Integrationslücke nutzt vorhandene Cues. |
| `city.ambience.day` | ambience | City-Map · Stadtgrundbett tagsüber: Verkehr, Fußgänger, Stadtleben | P1-Polish | CC0-Rohkandidat vorhanden | city_15.ogg (redeclipse-ambience); Stadtbett tagsüber, Rohkandidat; Mix-/Hörprüfung offen. |
| `city.ambience.night` | ambience | City-Map · Nacht: reduzierter Verkehr, entfernte Stadt, Nachtvögel | P1-Polish | CC0-Rohkandidat vorhanden | city_16.ogg (redeclipse-ambience); Nachtvariante, Rohkandidat; Mix-/Hörprüfung offen. |
| `city.ambience.weather` | ambience | City-Map · Regen/Nacht-FX und Wetterzustand | P1-Polish | fehlt | Manifest enthält l4_fx_rain/l4_fx_night; Regen-/Windbett je Zustand. |
| `city.traffic` | loop | City-Map · l2_traffic/l2_special_vehicles, Passanten-/Rad-Loops | P1-Polish | fehlt | city_pedestrians_walk, city_cyclist_ride plus Fahrzeugbewegung; gedämpfter Kartenmix. |
| `city.fountain` | loop | City-Map · city_fountain_loop (6 Frames) | P1-Polish | fehlt | Wasserplätschern, räumlich klein und optional nach Nähe/Zoom. |
| `city.rooftop.steam` | loop | City-Map · city_rooftop_steam (6 Frames) | P1-Polish | fehlt | Leiser Abluft-/Dampf-Loop nur wenn Quelle als Gerät/Entlüftung sichtbar ist. |
| `city.map.navigation` | ui | City-Map · Pin/POI auswählen, Reise/Ort öffnen, gesperrte Ziele | P1-Polish | fehlt | Select/Confirm/Locked-Feedback; UI global wiederverwendbar, kein Karten-Ambience-Click pro Pin. |
| `global.ui.button` | ui | Global · Button/Primary Action/Confirm/Cancel | P0-MVP | QA vorhanden | ui.confirm_oneshot_QA.ogg als Bestätigung; dedizierter Click optional nur wenn UX unterscheidet. |
| `global.ui.error` | ui | Global · Fehler/gesperrt/abgelehnte Aktion | P0-MVP | QA vorhanden | ui.error_oneshot_QA.ogg. |
| `global.ui.panel` | ui | Global · Tab/Sheet/Dialog öffnen und schließen | P1-Polish | CC0-Rohkandidat vorhanden | click-toggle-on-medium.wav / click-toggle-off-medium.wav (sfx-kit/interface); getrennte Öffnen-/Schließen-Kandidaten, QA-/Hörfreigabe offen. |
| `global.ui.tab` | ui | Global · Tab-/Navigation-Select | P1-Polish | fehlt | Leiser Select nur wenn bewusstes Feedback; nicht zusätzlich zu jedem Tap. |
| `global.notification` | ui | Global · GrowLink-Handy-Ping/Benachrichtigung | P1-Polish | CC0-Rohkandidat vorhanden | digital-blip-clear.wav Rohkandidat; QA fehlt. Zusätzlicher gemappter Kandidat: notification-message-in-clear.wav (sfx-kit/notifications). |
| `global.alarm.warning` | ui | Global · Warnung VPD/Schimmel/Trockenheit | P1-Polish | CC0-Rohkandidat vorhanden | notification-alert-soft.wav (sfx-kit/notifications); Rohkandidat, QA-/Hörfreigabe offen. |
| `global.alarm.critical` | ui | Global · kritischer Alarm | P1-Polish | CC0-Rohkandidat vorhanden | notification-alert-clear.wav (sfx-kit/notifications) / error-notification-tone.wav (soundkit/sfx); alternative Rohkandidaten, QA-/Hörfreigabe offen. |
| `global.academy.pass` | ui | Global · Prüfung bestanden/nicht bestanden | P1-Polish | QA vorhanden | level_up_oneshot_QA.ogg für Level-up/Erfolg; ui.error für Ablehnung nur soweit semantisch passend. |
| `global.progress.unlock` | ui | Global · Level-up/Freischaltung | P1-Polish | QA vorhanden | level_up_oneshot_QA.ogg; Freischaltung ggf. kurzer Zusatzton erst nach Hörprüfung. |
| `global.wardrobe` | ui | Global · Kleiderschrank-/Charakter-Outfit-Wechsel | P1-Polish | fehlt | Kurzes Equip/cloth feedback; kein Sound je Vorschau-Frame. |
| `global.camera.scan` | ui | Global · Foto/Scan/Bestätigung | P1-Polish | CC0-Rohkandidat vorhanden | `camera-shutter-click.wav` / `camera-flash-clicks.wav`; Shutter/Scan-Beep nur bei tatsächlichem Aufnahme-/Scan-Event. |
| `global.music.menu` | music | Global · Hauptmenü / Academy-Start | P1-Polish | fehlt | Optionale kurze Theme-/Loop-Musik, separat regelbar. |
| `global.music.radio` | music | S01 Shopradio / S03 Wohnzimmer-TV-Musik / S08 Park-Radio falls aktiviert | P1-Polish | fehlt | Optionale Musik-/Radio-Inhalte, Trackliste und Rechte separat; keine SFX-Zählung. |
| `global.music.game` | music | Global · Gameplay-Grundmusik / City-Map | P1-Polish | fehlt | Optionale adaptive Musik, mute/volume settings berücksichtigen. |
| `global.footstep.wood` | sfx | Global Material · Holz ausschließlich Growshop-Treppe | P1-Polish | QA vorhanden | 2 QA Takes footstep_wood_006/007; keine Holz-Fallbacks in S03/S04. |
| `global.footstep.concrete` | sfx | Global Material · bestätigte harte Außenflächen S01/S05/S06 | P1-Polish | QA vorhanden | 2 QA Takes footstep_concrete_006/007; nur nach Materialnachweis. |
| `global.footstep.laminate` | sfx | Global Material · bestätigte Innenräume S03/S04 | P1-Polish | fehlt | 2 Takes laut AUDIO_SPEC; Holz nicht als Ersatz. |
| `global.footstep.gravel` | sfx | Global Material · S08 Stadtparkwege | P1-Polish | fehlt | 2 Takes laut AUDIO_SPEC; Kies erst nach bestätigtem Wegmaterial. |
| `global.footstep.other` | sfx | S07/S09/S10 · Material-Footsteps nach tatsächlichem Bodenbeleg | P1-Polish | fehlt | Keine pauschalen Holz-/Beton-Fallbacks; Boden je Szene bestätigen. |

## Bestand und Freigabestatus

- **14 QA-Dateien registriert:** 10 projekt-eigene Synthese-SFX und 4 Kenney-CC0-Footsteps. QA ist nur technischer Kandidatenstatus; **0 Nutzer-Hörfreigaben und 0 Runtime-Freigaben**.
- **Review-Map-Abgleich (29.12.2026):** 32 Quellen-Zuordnungen treffen 27 `sound_id`s. Davon wurden 15 zuvor fehlende Cue-Zeilen als `CC0-Rohkandidat vorhanden` ergänzt; 11 weitere waren bereits als Rohkandidat und eine als QA-Bestand erfasst. Alternative Kandidaten je Cue bleiben unfreigegeben, bis die gebündelte Hör-/Mixprüfung erfolgt.
- **180 importierte WAV-Rohkandidaten** sind ungeprüft und nicht als erfüllter Bedarf zu zählen. Aus dem Bestand sind dateinamensbasierte Kandidaten für Papier, Stoff, Glas, Tropfen, Splash, Türgong und Digital-Ping bekannt; sie müssen einzeln angehört und lizenz-/technisch geprüft werden.
- Die in den Tabellenzeilen aufgeführten CC0-Dateien sind als Quellen-Cue-Zuordnung dokumentierte Rohkandidaten, aber noch keine QA-, Nutzer-Hör- oder Runtime-Freigaben. Fehlende passende Samples werden neu produziert/beschafft.
- Keine QA-Datei ist als Nutzerfreigabe oder Runtime-Promotion zu interpretieren. Die frühere 14-Dateien-Aussage beschreibt nur den aktuellen SFX-QA-Bestand, niemals den vollständigen Spielbedarf.

## Stückzahl-Zusammenfassung

**Cue-/Bedarfszeilen:** 139 gesamt.

| Kennzahl | Anzahl |
|---|---:|
| P0-MVP | 25 |
| P1-Polish | 114 |
| P2-Nice | 0 |
| QA vorhanden | 20 |
| CC0-Rohkandidat vorhanden (ungeprüft) | 10 |
| Fehlt / muss beschafft oder erzeugt werden | 109 |
| Nutzer-Hörfreigaben | 0 |
| Runtime-Freigaben | 0 |

**P0-Abgleich für AUDIO-02 (30.12.2026):** 25/25 P0-Cues sind zugeordnet: 11 `QA vorhanden`, 14 `CC0-Rohkandidat vorhanden`, 0 `fehlt`. Die 14 Rohkandidaten bleiben ungeprüft; diese Zuordnung ist weder Hörfreigabe noch Runtime-Freigabe. Die übrigen Bestandszahlen oben beziehen sich weiterhin auf alle 139 Cue-Zeilen.

**Interpretation:** Die Matrix zählt Anforderungen/Cue-Familien, nicht fertige Dateien. Eine Tabellenzeile mit QA-Bestand kann mehrere Varianten/Takes benötigen; eine CC0-Zeile bleibt bis zur Hör-/Lizenzprüfung fehlend im Sinne eines freigegebenen Assets. Die 14 vorhandenen QA-Dateien sind gegen die Matrix zuzuordnen; alle anderen fehlenden Einträge erfordern Produktion/Beschaffung oder bewusste spätere Priorisierung. Die konkrete Dateistückzahl wird pro Cue-Familie, Variante, Loop-Stem und Medien-Track im Produktionsplan festgelegt.

## Technische, kreative und Integrationsregeln

1. **Keine künstlichen Scope-Ausschlüsse:** Ambience, Geräte-Loops, Animationen, Interaktionen, Voice-/TV-/Musikmedien, City-Map, S07/S09/S10 und allgemeine UI-Sounds bleiben Bestandteil dieser Matrix. Nicht belegte Assets werden ausdrücklich als offene Szenenbasis gekennzeichnet.
2. **Trigger statt Dauerbeschallung:** One-shots synchron zum tatsächlichen Animations-/Gameplay-Event; Loops nur solange das zugehörige Gerät/Objekt aktiv ist; Ambience je Szene, Tageszeit und Wetter mit Crossfade.
3. **Gemeinsame Familien statt Duplikate:** Ventilatoren, Schritte, Verkehr, Tiere, Papier, Türmechanik und UI-Feedback szenenübergreifend wiederverwenden; Varianten nur bei hörbarem Material-/Perspektiv-/Geräteunterschied.
4. **Footsteps:** Holz ausschließlich Growshop-Treppe; Beton nur belegte Außenflächen; Laminat nur belegte Innenräume; Kies für belegte Parkwege. Niemals pauschale Fallback-Zuordnung.
5. **UI:** Bestätigen/Fehler/Gesperrt, Tabs/Sheets/Dialoge, Benachrichtigung, Warnung/kritischer Alarm, Prüfung/Level-up/Freischaltung, Outfit, Foto/Scan abdecken. Slider, Scroll, Idle-Icons und rein passive Simulation bleiben ohne Einzelton.
6. **TV/Radio/Musik:** Als `music`-Einträge in derselben Gesamtmatrix erfasst, aber eigene Track-/Voice-/Rechte-/Lautstärkeplanung. Shopradio, Wohnzimmer-TV und optionale Hauptmenü-/Gameplay-Musik sind sichtbar und priorisiert.
7. **Bestandsstatus & Hörprobe:** QA ≠ Nutzer-Hörfreigabe ≠ Runtime-Freigabe; CC0-Rohkandidat ≠ QA. **QA-Hörfreigaben sind KEINE Blocker** für Folge-Tasks — der Nutzer entscheidet selbst, wann er probehört. Probehören erfolgt **immer gebündelt als eine Sammel-Aufnahme pro Szene/Kategorie inkl. Tracklist**, nie als zig Einzeldateien. Stil: **realistisch/natürlich**, Quelle egal (CC0 oder generiert).
8. **Keine Audio-Dateien oder Runtime-Code geändert:** Dieser Task aktualisiert ausschließlich die dokumentarische Bedarfsmatrix sowie seinen Status in `TASKS.md`.
