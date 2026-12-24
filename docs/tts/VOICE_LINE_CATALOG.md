# Spiel-Voice-Katalog (DE)

**Stand:** 24.12.2026 · **Scope:** kurze, einzeln auslösbare Voice-Lines; keine Dialogbäume.  
**Ziel:** natürliche Abwechslung ohne Dauerbeschallung. Pro Ereignis genau einen zufälligen, zuletzt nicht verwendeten Clip aus der jeweiligen Cue-Gruppe wählen. Bei Wiederholung desselben Ereignisses erst nach Ausschöpfen des Pools wiederholen. Keine Voice-Line bei jedem Tap oder jeder Statusaktualisierung.

## Spielprüfung und Sprecherentscheidung

Geprüft wurden die zehn SceneIds, docs/gameplay/INTERACTION_MATRIX.md, die Shop-Screens und Scene-Stages, GrowLink, Grow-Room-Events, Academy-/Exam-UI sowie die Szenenverfügbarkeit in SceneManager.

| Bereich | Befund im aktuellen Spiel | Voice-Entscheidung |
| --- | --- | --- |
| **S01_growshop** | Spielbare Szene; echter shopkeeper_behind_counter im Szenenlayout, Counter-Hotspot, Kauf/Ausrüsten/Entfernen. | **Shopkeeper** spricht Begrüßung, knappe Beratung, Kaufreaktion und Verabschiedung. |
| **S02_seedshop** | Spielbare Szene; Angebotsfenster/Counter-Hotspot und Saatgutkäufe, aber kein belegter sichtbarer NPC im Stage-Code. | **Seedshop-Berater (Off-Stimme)**; keine erfundene sichtbare Figur. |
| **S03_wohnzimmer** | Spielbarer Hub mit Tablet, Notizbuch und Türen; keine NPC-Interaktion. Die Tablet-Sprechblase ist ein UI-Label. | Keine NPC-Stimme und keine vorgelesenen HUD-/Hotspot-Labels. |
| **S04_schlafzimmer_growzelt** | Spielbares Zelt-Close-up; Pflanzenpflege, Geräteaktionen, GrowLink, Ernte-/Pflanzenereignisse. | **Neutrale Systemstimme** nur bei wichtigen Resultaten oder aktivierten GrowLink-Alarmen; nicht bei jedem Pflege-Tap. |
| **S05_stadtstrasse_01 / S06_stadtstrasse_02** | Reine Übergangsszenen. | Keine Lines. |
| **S07_balkon** | In SceneManager gesperrt. | Keine Lines. |
| **S08_stadtpark** | Spielbare Szene mit Hintergrund-Passanten/Animationen, aber ohne Hotspots oder NPC-Dialoge in WorldStageScreen. | Keine Passanten-Rufe oder erfundenen Parkdialoge. Später nur bei echten Interaktionspunkten. |
| **S09_job_lager / S10_entsorgung** | In SceneManager standardmäßig gesperrt; vorhandene Hotspot-Callbacks sind kein Beleg für aktuell zugängliche NPC-Szenen. | Noch keine Sprecher-Lines. |
| **GrowLink** | Fernwerte nur mit kompatibler installierter Hardware; Alarmkanäle sind konfigurierbar. Ohne Hardware zeigt die App ausdrücklich keine Fernwerte. | Systemstimme nur für tatsächlich ausgelöste, konfigurierte Alarme und mit installierter Hardware. Keine erfundenen Messwerte. |
| **Academy / Prüfung** | Exam-Dialog und bestanden/nicht-bestanden-Ergebnis sind implementiert; verifizierte Fragenpools sind derzeit nicht flächendeckend vorhanden. | Kurze Ergebnis-Voice erst bei echtem Exam-Ergebnis, nicht jede Frage vorlesen. |
| **Tutorial** | Kein eigenständiger First-Run-Tutorial-Flow oder Tutorial-Voice-Trigger im geprüften Runtime-Code gefunden. | Bewusst keine künstlichen Tutorial-Sätze oder Clip-Slots anlegen. Erst bei implementiertem Tutorial ergänzen. |

**Wichtige technische Abgrenzung:** AudioService enthält derzeit One-Shot-SFX und Musik, keine Voice-Line-Wiedergabe oder Voice-Cue-Registry. Dieser Katalog ist der kompakte Content-Vertrag für eine spätere TTS-Integration; er behauptet keine bereits verdrahtete Sprachausgabe. Die vorhandenen UI-Texte bleiben sichtbar und lokalisiert.

## Sprecher- und Produktionsregeln

- **Shopkeeper S01:** warm, bodenständig, aufmerksam; kurze Sätze, leicht variierende Betonung, keine Marktschreier-Stimme.
- **Seedshop-Berater S02:** ruhig, kenntnisreich, freundlich; keine übertriebene Begeisterung.
- **Systemstimme:** klar, sachlich, ruhig; Warnungen deutlich, aber nicht dramatisch.
- **Prüfungsstimme:** freundlich und motivierend; kein Lob bei nicht bestandenem Versuch.
- Die Beispielsätze sind deutsche Mastertexte. Zahlen, Produktnamen und Grammatik-Platzhalter werden zur Laufzeit eingesetzt; die Beispielsätze bleiben ohne lange Erklärungen.
- Jede Tabellenzeile ist eine eigene Cue-Gruppe. Alle angegebenen Varianten werden produziert; DE-Beispiele sind vollständig ausgeschrieben.

## Voice-Line-Katalog

| cue_id | Szene / Auslöser | Sprecher | Emotion / Stil | Varianten-Anzahl | Konkrete DE-Beispielsätze (alle Varianten) |
| --- | --- | --- | --- | ---: | --- |
| S01_GREETING | S01 · Shop betreten / erste Ansprache, mit Cooldown | Shopkeeper | herzlich, locker | **6** | 1. „Hey, schön dich zu sehen!“<br>2. „Willkommen! Was brauchst du heute?“<br>3. „Na, wieder auf Tour?“<br>4. „Moin! Schau dich in Ruhe um.“<br>5. „Hi! Wenn du Hilfe brauchst, sag Bescheid.“<br>6. „Gut, dass du da bist. Was steht an?“ |
| S01_ADVICE | S01 · Spieler öffnet Produktdetails oder fragt Beratung an | Shopkeeper | kompetent, unkompliziert | **4** | 1. „Achte darauf, dass das Zubehör zu deinem Setup passt.“<br>2. „Für den Start reicht eine solide Grundausstattung.“<br>3. „Vergleich kurz die Werte, dann findest du das Passende.“<br>4. „Lieber passend auswählen als einfach alles mitnehmen.“ |
| S01_PURCHASE | S01 · erfolgreicher Kauf / Ausrüsten / Entfernen, maximal eine Line je Transaktion | Shopkeeper | zufrieden, knapp | **4** | 1. „Gute Wahl. Viel Erfolg damit!“<br>2. „Alles klar, das gehört jetzt dir.“<br>3. „Ist verbucht. Viel Spaß beim Einrichten!“<br>4. „Passt! Damit bist du einen Schritt weiter.“ |
| S01_BLOCKED | S01 · Kauf scheitert an Coins oder Freischaltung | Shopkeeper | verständnisvoll, sachlich | **3** | 1. „Dafür fehlen dir noch ein paar Coins.“<br>2. „Das wird erst später freigeschaltet.“<br>3. „Noch nicht ganz so weit. Schau dir die Voraussetzungen an.“ |
| S01_FAREWELL | S01 · Shop verlassen | Shopkeeper | freundlich, beiläufig | **4** | 1. „Bis bald und gutes Gelingen!“<br>2. „Mach's gut, bis zum nächsten Mal.“<br>3. „Viel Erfolg mit deinem Setup!“<br>4. „Dann bis später. Lass es wachsen!“ |
| S02_GREETING | S02 · Seedshop betreten / Angebotsansicht öffnen | Seedshop-Berater (Off) | ruhig, einladend | **5** | 1. „Willkommen im Seedshop!“<br>2. „Schön, dass du da bist. Suchst du etwas Bestimmtes?“<br>3. „Hier findest du Saatgut für deinen nächsten Durchgang.“<br>4. „Schau dich um, ich helfe dir gern bei der Auswahl.“<br>5. „Hey! Bereit für den nächsten Schritt?“ |
| S02_ADVICE | S02 · Saatgut-Produktdetails öffnen | Seedshop-Berater (Off) | sachkundig, verständlich | **4** | 1. „Achte auf die Eigenschaften und die Freischaltung der Sorte.“<br>2. „Wähle Saatgut passend zu deinem Lern- und Grow-Fortschritt.“<br>3. „Die Angaben im Angebot helfen dir beim Vergleichen.“<br>4. „Prüf vor dem Kauf, ob die Sorte in dieser Phase verfügbar ist.“ |
| S02_PURCHASE | S02 · Saatgutpack erfolgreich gekauft | Seedshop-Berater (Off) | freundlich, positiv | **4** | 1. „Alles klar, dein Saatgut ist im Inventar.“<br>2. „Gute Wahl. Viel Erfolg beim Start!“<br>3. „Der Kauf hat geklappt. Auf geht's!“<br>4. „Dein nächster Grow kann vorbereitet werden.“ |
| S02_LOCKED | S02 · deaktivierte Klone oder nicht freigeschaltete Sorte ausgewählt | Seedshop-Berater (Off) | neutral, erklärend | **2** | 1. „Diese Option ist in der aktuellen Spielphase noch nicht verfügbar.“<br>2. „Dafür musst du erst den passenden Fortschritt erreichen.“ |
| S02_FAREWELL | S02 · Seedshop verlassen | Seedshop-Berater (Off) | freundlich, ruhig | **3** | 1. „Viel Erfolg mit deiner Auswahl!“<br>2. „Bis bald im Seedshop!“<br>3. „Dann bis zum nächsten Mal!“ |
| S04_ACTION_RESULT | S04 · erfolgreiche, relevante Pflege-/Geräteaktion; nicht bei jedem Tap | Systemstimme | kurz, bestätigend | **4** | 1. „Aktion gespeichert.“<br>2. „Alles klar, die Änderung ist übernommen.“<br>3. „Einstellung aktualisiert.“<br>4. „Erledigt. Du kannst weitermachen.“ |
| S04_HARVEST_READY | S04 · echtes HarvestReady-Event | Systemstimme | positiv, ruhig | **3** | 1. „Deine Ernte ist bereit.“<br>2. „Der nächste Schritt wartet: Die Ernte kann beginnen.“<br>3. „Guter Fortschritt. Deine Pflanze ist erntereif.“ |
| S04_PLANT_DIED | S04 · echtes PlantDied-Event; nur einmal pro Ereignis | Systemstimme | ernst, nicht vorwurfsvoll | **3** | 1. „Deine Pflanze hat es leider nicht geschafft. Schau dir den Bericht an.“<br>2. „Ein Problem hat die Pflanze zu stark belastet. Die Ursache findest du im Bericht.“<br>3. „Dieser Durchgang ist beendet. Der Bericht zeigt dir, was passiert ist.“ |
| GROWLINK_TEMP | S04 / GrowLink · konfigurierter Temperatur-Alarm bei verbundener Hardware | Systemstimme | klar, dringlich ohne Panik | **3** | 1. „GrowLink meldet: Die Temperatur liegt außerhalb deines Grenzwerts.“<br>2. „Achtung, die Temperatur braucht deine Aufmerksamkeit.“<br>3. „Temperatur-Alarm. Bitte prüfe dein Setup.“ |
| GROWLINK_HUMIDITY | S04 / GrowLink · konfigurierter Luftfeuchte-Alarm | Systemstimme | klar, sachlich | **3** | 1. „GrowLink meldet eine auffällige Luftfeuchtigkeit.“<br>2. „Die Luftfeuchtigkeit liegt außerhalb deines eingestellten Bereichs.“<br>3. „Bitte prüfe die Luftfeuchtigkeit im Zelt.“ |
| GROWLINK_VPD | S04 / GrowLink · konfigurierter VPD-Alarm | Systemstimme | präzise, ruhig | **3** | 1. „Der VPD-Wert liegt außerhalb deines Zielbereichs.“<br>2. „GrowLink meldet einen VPD-Alarm.“<br>3. „Bitte kontrolliere die aktuellen Klimawerte.“ |
| GROWLINK_MOISTURE | S04 / GrowLink · konfigurierter Substratfeuchte-Alarm | Systemstimme | aufmerksam, nicht alarmistisch | **3** | 1. „Die Substratfeuchte liegt außerhalb deines Grenzbereichs.“<br>2. „GrowLink meldet: Bitte prüfe die Feuchtigkeit im Substrat.“<br>3. „Die Feuchtigkeit braucht deine Aufmerksamkeit.“ |
| GROWLINK_POWER | S04 / GrowLink · konfigurierter Stromausfall-Alarm | Systemstimme | deutlich, dringlich | **3** | 1. „Achtung, GrowLink meldet einen Ausfall der Stromversorgung.“<br>2. „Die Stromversorgung ist unterbrochen. Bitte prüfe die Anlage.“<br>3. „Stromausfall erkannt. Kontrolliere dein Setup.“ |
| ACADEMY_EXAM_PASS | Academy · echtes bestandenes Prüfungsergebnis | Prüfungsstimme | motivierend, glaubwürdig | **3** | 1. „Bestanden! Gute Arbeit.“<br>2. „Sehr gut, du hast die Prüfung geschafft.“<br>3. „Geschafft! Dein Lernfortschritt ist gesichert.“ |
| ACADEMY_EXAM_RETRY | Academy · echtes nicht bestandenes Prüfungsergebnis | Prüfungsstimme | ermutigend, respektvoll | **3** | 1. „Diesmal hat es noch nicht gereicht. Versuch es gern erneut.“<br>2. „Knapp daneben. Wiederhole den Stoff und probier es noch einmal.“<br>3. „Noch nicht bestanden. Du kannst es mit einem neuen Versuch schaffen.“ |

## Umfang und Generierungsaufwand

| Kennzahl | Wert |
| --- | ---: |
| Cue-Gruppen | **20** |
| DE-Voice-Clips (alle Varianten) | **70** |
| Geplante Sprecherprofile | **4** (Shopkeeper, Seedshop-Off, System, Prüfung) |
| Geschätzte mittlere Clipdauer | **2,5 s** |
| Geschätzte Gesamtaudiodauer | **175 s** (2 min 55 s) |
| Gemessene CPU-Benchmark-Basis | gewichteter RTF **2,54001** aus TTS-Lauf #180 |
| Geschätzte reine Generierungszeit | **ca. 7,4 min** (175 s × 2,54001; Modellstart, Datei-I/O und Nachbearbeitung nicht enthalten) |

Die Zeit ist eine Planungsrechnung auf Basis des gemessenen Benchmark-RTF, keine gemessene Laufzeit für diese noch nicht generierten Sätze. Die Clipdauer ist ein Richtwert; finale WAV-Längen hängen von Stimme, Sprechtempo und Pausen ab.
