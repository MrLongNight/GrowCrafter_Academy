# Game Assets – neue, einheitliche Ablage

Diese Struktur ist der neue, saubere Zielbereich für Spielgrafiken. Alle Dateien einer Szene liegen gemeinsam im jeweiligen Szenenordner – unabhängig davon, ob es ein unverändertes Quellbild, ein bearbeitetes Bild oder eine Animationssequenz ist. Es gibt keine getrennten Ordner für Quellen, Exporte oder QA-Stufen.

## Status-Präfixe (verbindlich)

Jeder Asset-Dateiname beginnt mit genau einem dieser Präfixe:

- `NEW_` – frisch heruntergeladen/übernommen, noch unbearbeitet.
- `QA_` – von ChatGPT im Rahmen der verfügbaren technischen und visuellen Prüfungen bearbeitet/geprüft; bereit zur Qualitätssicherung durch den Nutzer.
- `FAIL_` – bei QA beanstandet; Nacharbeit erforderlich. Beanstandungsgrund wird im QA-Protokoll festgehalten.
- `OK_` – vom Nutzer final freigegeben und bereit für das Spiel.

Statuswechsel erfolgen durch Umbenennen derselben Datei. Keine parallelen Kopien mit unterschiedlichen Status-Präfixen anlegen, sofern nicht ausdrücklich ein Vergleich benötigt wird. `OK_` darf ausschließlich nach ausdrücklicher Nutzerfreigabe vergeben werden.

## Dateinamensschema

`<STATUS>_<szene>_<motiv-oder-sequenz>_<variante>[_f<bildnummer>].<ext>`

Regeln:
- Status-Präfix in Großbuchstaben: `NEW`, `QA`, `FAIL`, `OK`.
- Alle übrigen Bestandteile in kleingeschriebenem ASCII, mit Unterstrichen getrennt; Umlaute transliterieren.
- Sequenzframes erhalten eine dreistellige, bei Bedarf vierstellige, fortlaufende Nummer: `_f001`, `_f002` usw.
- Keine zufälligen Generator-IDs, Versionsreste oder unverständlichen Kürzel im Dateinamen.
- Eine Sequenz verwendet für alle Frames denselben Stammnamen und dieselbe Nummerierung.
- Dateiendung beschreibt das tatsächliche Format. Transparenz wird technisch geprüft und nicht aus dem Dateinamen abgeleitet.

Beispiele:
- `NEW_stadtpark_hintergrund_basis_v01.png`
- `QA_stadtpark_hintergrund_loop_v01_f001.png`
- `QA_stadtpark_hintergrund_loop_v01_f002.png`
- `FAIL_stadtpark_vogel_flug_v01_f003.png`
- `OK_stadtpark_ambient_windblaetter_v01_f004.png`

## Ordnerprinzip

`game_assets/scenes/<szene>/`

Alle Assets einer Szene liegen direkt in diesem Ordner. Nicht nach Quelle, Bearbeitungszustand, Dateityp oder Generator aufteilen. Status wird ausschließlich über das Dateinamen-Präfix geführt.

- `stadtpark/`
- `stadt_strasse_01/`
- `stadt_strasse_02/`
- `schlafzimmer/`
- `balkon_terrasse/`
- `wohnzimmer/`
- `growshop/`
- `mutterpflanzen_growroom/`
- `job/`
- `entsorgung/`
- `gemeinschaftsgarten/`
- `_shared/` – nur wirklich szenenübergreifend verwendete Assets.

## Status- und QA-Regeln

1. `NEW_` bleibt unverändert als Eingangszustand erhalten, bis die Bearbeitung beginnt.
2. Nach Bearbeitung und dokumentierter Prüfung wird die Datei `QA_`.
3. Bei einem Fehler wird sie `FAIL_`; der konkrete Grund muss dokumentiert werden.
4. Erst nach Nutzerfreigabe wird sie `OK_`.
5. Hintergrundbilder bleiben opak, sofern die Szene keine ausdrücklich geplante Transparenz benötigt.
6. Overlays müssen einen echten Alpha-Kanal besitzen; ein sichtbarer Magenta-Key-Hintergrund gilt nicht als Transparenz.
7. Frames einer Sequenz müssen einheitliche Abmessungen, Canvas-Ausrichtung und Nummerierung besitzen.
8. Vorhandene Altbestände unter `assets/` werden durch diese Neustrukturierung nicht verschoben, gelöscht oder umbenannt. Eine Migration erfolgt nur als separat abgestimmter Schritt.

## Szenenordner

Die Szenenordner sind derzeit absichtlich leer und enthalten nur `.gitkeep`, damit GitHub die Struktur anzeigt. Es wurden bei dieser Einrichtung keine Bilder erzeugt, kopiert, verschoben, gelöscht oder umbenannt.
