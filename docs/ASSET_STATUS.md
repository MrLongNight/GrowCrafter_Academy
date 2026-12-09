# MVP Asset Status

Stand: 08.12.2026  
Verbindliche Spezifikation und vollständige Zielplanung: [ASSETS.md](ASSETS.md). Dieses Dokument ist die operative Sichtprüfungsliste und trennt Rohgenerierung, Pipeline-Verarbeitung und manuelle Freigabe.

## Status-Legende

- **Quelle vorhanden** – ein Rohbild oder Master-Sheet ist im Repository bzw. als gespeicherte Generierung vorhanden.
- **Pipeline konfiguriert** – Download, Freistellung, Zuschnitt und Zielnamen sind in `assets/downloads.json` und `assets/processing.json` hinterlegt.
- **Importiert** – die Laufzeit-PNGs liegen im vorgesehenen Zielordner und sind im Manifest verknüpft.
- **Sichtprüfung offen** – das Bild muss visuell auf Stil, Silhouette, Ränder, Schattenreste und Transparenz geprüft werden.
- **Freigegeben** – erst nach bewusster Sichtprüfung. Ein erfolgreicher Pipeline-Lauf allein ist keine Freigabe.

## Verifizierter Transparenz- und Fortschrittsstand

**Stand: 09.12.2026 · Repository-Head: `f452557`**

- **20 PNG-Dateien mit echter Alpha-Transparenz liegen im Repository.**
- Davon **18 aufbereitete PNGs** unter `assets/sprites/equipment/`: 9 statische Equipment-Sprites, 8 Rotorframes und 1 Thermo-Hygrometer-QA-Test.
- Zusätzlich liegen **2 transparente Growzelt-Originale** unter `assets/source/generated/`; sie sind noch nicht zu den normierten Laufzeit-Sprites verarbeitet.
- Von den 18 aufbereiteten PNGs sind **9 reguläre Equipment-Sprite-Kandidaten**. Die 8 Rotorframes sind im Manifest zugleich als `draft` und in `rejected` geführt; sie zählen deshalb nicht als freigegeben. Der Thermo-Hygrometer ist ausdrücklich nur ein QA-Test.
- **Formell freigegeben: 0 von 23 Manifest-Einträgen.** Der Manifest-Status aller 23 aktiven Einträge ist derzeit `draft`.

Die 12 einzeln gespeicherten alten UI-Icons sowie die Pflanzen-, UI- und Gegenstands-Master-Sheets sind RGB-/opake Dateien ohne Alpha-Transparenz. Sie werden nicht in die 20 transparenten PNGs eingerechnet. Das neue Gegenstands-Sheet ist heruntergeladen, aber seine vier Laufzeit-Sprites sind noch nicht ausgeschnitten.

**Letzter Importversuch:** [GitHub Action #72](https://github.com/MrLongNight/GrowCrafter_Academy/actions/runs/48150744346) – fehlgeschlagen, weil der bestehende Pflanzen-Master vollständig opak ist und der Sicherheitscheck den vollständigen Import vor dem Schreiben von Ausgaben abbricht. Die Pipeline-Unit-Tests waren zuvor erfolgreich. Vor dem nächsten Vollimport müssen die opaken Alt-Master aus dem Importlauf ausgeschlossen oder neu als saubere transparente Quellen erstellt werden.

## Aktueller Stand nach Asset-Gruppe

| Gruppe | Vorhanden / Umfang | Pipeline / Ablage | Sichtprüfung / Freigabe |
|---|---|---|---|
| Kleine Gegenstände | Neues 4er-Master-Sheet: Lernbuch, voller Stern, leerer Stern, Klemmbrett | Import ist konfiguriert; Ziel: `assets/sprites/gegenstaende/`; 4 Dateien à 256×256 | **Offen** – Master und vier Zuschnitte prüfen; keine Freigabe vor Sichtkontrolle |
| UI-Statussymbole | 12er-Master-Sheet vorhanden: Wasser, Nährstoffe, Licht, Temperatur, Luftfeuchte, Gesundheit, Stress, Coins, Prüfung, Tagebuch, Stern voll/leer | 3×4-Zuschnitt nach `assets/ui/icons/` konfiguriert | **Offen** – Zellzuordnung, Lesbarkeit in 64 px und Alpha prüfen |
| Pflanzen-Wachstum | 5-Zellen-Master-Sheet vorhanden | 1×5-Zuschnitt nach `assets/sprites/pflanzen/` konfiguriert; gemeinsame Skalierung | **Offen** – Anatomie, Topfgleichheit und Stufenabstände prüfen. Die Asset-Spezifikation sieht insgesamt 10 gesunde Phasen sowie 12 Zustandsvarianten vor; das Sheet deckt nicht den gesamten Pflanzenumfang ab |
| Growzelt | Geschlossene und offene Rohbilder vorhanden | Einzelverarbeitung nach `assets/sprites/equipment/growzelt_geschlossen_leer.png` und `growzelt_offen_leer.png` konfiguriert | **Offen** – Geometrie, Variantenkonsistenz und Alpha prüfen |
| Equipment | LED-Shop + Ingame AUS/EIN; Abluftventilator-Shop; Aktivkohlefilter-Shop; Umluftventilator-Shop + Ingame-Basis; Flexschlauch-Shop + Ingame-Form vorhanden | Laufzeitdateien liegen unter `assets/sprites/equipment/`; Umluft-Rotorframes sind über die Pipeline aus der Ingame-Basis vorgesehen | **Gemischt / offen** – die vorhandenen Manifest-Einträge sind überwiegend noch `draft`; Rotorframes nicht ohne erneute Sichtprüfung freigeben. Der Thermo-Hygrometer ist bisher nur ein Hintergrundentfernungs-Test, kein finaler Shop-/Ingame-Sprite |
| Wohnung / Szenen | Noch kein freigegebener Satz für Tag/Abend/Nacht und Wohnungsdekoration im aktiven Manifest | Zielstruktur laut ASSETS.md | **Fehlt / nicht begonnen** |
| Charakter | Noch kein freigegebenes Teile- oder Frameset im aktiven Manifest | Asset-Spike A1 (Teile-Puppe vs. Frame-Sets) ist laut ASSETS.md separat zu entscheiden | **Fehlt / nicht begonnen** |
| Growshop | Innenraum, Theke, Kategorie-Icons und Verkäufer-Portraits noch nicht als freigegebener Satz vorhanden | Zielstruktur laut ASSETS.md | **Fehlt / nicht begonnen** |
| Ernte / Entsorgung | Trocknung, Gläser, Trockennetz und Entsorgungs-Props noch nicht als freigegebener Satz vorhanden | Zielstruktur laut ASSETS.md | **Fehlt / nicht begonnen** |
| Kurse / Lernen | Cover, Kursteil-Icons und Stempel/Abzeichen noch nicht als freigegebener Satz vorhanden | Zielstruktur laut ASSETS.md | **Fehlt / nicht begonnen** |
| Job-Szene | Lagerhintergrund und Props noch nicht als freigegebener Satz vorhanden | Zielstruktur laut ASSETS.md | **Fehlt / nicht begonnen** |

## Sichtprüfung – neu hinzugefügte Gegenstände

| ID | Erwartete Datei | Rohquelle | Import | Sichtprüfung |
|---|---|---|---|---|
| `gegenstand_buch_lernen` | `assets/sprites/gegenstaende/gegenstand_buch_lernen.png` | 4er-Master, Zelle 1 | Konfiguriert | Offen |
| `gegenstand_stern_voll` | `assets/sprites/gegenstaende/gegenstand_stern_voll.png` | 4er-Master, Zelle 2 | Konfiguriert | Offen |
| `gegenstand_stern_leer` | `assets/sprites/gegenstaende/gegenstand_stern_leer.png` | 4er-Master, Zelle 3 | Konfiguriert | Offen |
| `gegenstand_klemmbrett` | `assets/sprites/gegenstaende/gegenstand_klemmbrett.png` | 4er-Master, Zelle 4 | Konfiguriert | Offen |

**Prüfkriterien:** Comic-Stil passend zu den vorhandenen Szenen; keine Außen-/Kontaktschatten; keine Magenta-Reste; echte Transparenz außerhalb der Objektkontur; vollständige Silhouette; zentriert und bei Zielgröße lesbar. Erst nach dieser Prüfung Status in `assets/manifest.json` auf `approved` setzen.

## Nächste Asset-Pakete

1. Gegenstände importieren und vier Zuschnitte visuell prüfen.
2. Bestehende UI- und Pflanzen-Master-Sheets durch die vorhandene Action laufen lassen; alle daraus erzeugten Sprites einzeln prüfen.
3. Fehlende Pflanzenphasen und Zustände gemäß ASSETS.md ergänzen.
4. Restliches MVP-Equipment priorisiert nach tatsächlichem Bedarf der Shop- und Wohnungsszene ergänzen.
5. Wohnung, Charakter, Growshop, Ernte/Entsorgung, Kurse und Job-Szene nach den Vorgaben aus ASSETS.md vervollständigen.

**Wichtig:** Die Angabe „ca. 140 Laufzeit-Sprites“ in ASSETS.md ist die grobe MVP-Zielgröße, kein bereits erreichter Fertigstellungsgrad. Dieses Statusdokument zählt nur nachweislich vorhandene Quellen und Ausgaben; nicht erzeugte Assets werden nicht als fertig gezählt.
