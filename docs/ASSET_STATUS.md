# MVP Asset Status

Stand: 09.12.2026  
Verbindliche Spezifikation und vollständige Zielplanung: [ASSETS.md](ASSETS.md). Dieses Dokument ist die operative Sichtprüfungsliste und trennt Rohgenerierung, Pipeline-Verarbeitung und manuelle Freigabe.

## Status-Legende

- **Quelle vorhanden** – ein Rohbild oder Master-Sheet ist im Repository bzw. als gespeicherte Generierung vorhanden.
- **Pipeline konfiguriert** – Download, Freistellung, Zuschnitt und Zielnamen sind in `assets/downloads.json` und `assets/processing.json` hinterlegt.
- **Importiert** – die Laufzeit-PNGs liegen im vorgesehenen Zielordner und sind im Manifest verknüpft.
- **Sichtprüfung offen** – das Bild muss visuell auf Stil, Silhouette, Ränder, Schattenreste und Transparenz geprüft werden.
- **Freigegeben** – erst nach bewusster Sichtprüfung. Ein erfolgreicher Pipeline-Lauf allein ist keine Freigabe.

## Verifizierter Transparenz- und Fortschrittsstand

**Stand: 09.12.2026 · Repository-Head: `d82bc6e`**

- **24 PNG-Dateien mit echter Alpha-Transparenz liegen im Repository.**
- Davon **22 aufbereitete PNGs** unter `assets/sprites/`: 18 Equipment-Dateien unter `assets/sprites/equipment/` und 4 neue Gegenstands-Sprites unter `assets/sprites/gegenstaende/`.
- Zusätzlich liegen **2 transparente Growzelt-Originale** unter `assets/source/generated/`; sie sind noch nicht zu normierten Laufzeit-Sprites verarbeitet.
- Von den 18 Equipment-Dateien sind 9 reguläre Equipment-Sprite-Kandidaten, 8 Rotorframes aus einem verworfenen Animationssatz und 1 Thermo-Hygrometer-QA-Test. Die Rotorframes bleiben verworfen; der Thermo-Hygrometer ist kein finales Shop-/Ingame-Asset.
- **Formell freigegeben: 0 von 27 Manifest-Einträgen.** Der Status aller 27 aktiven Einträge ist weiterhin `draft`; Import und Alpha-Transparenz ersetzen keine Sichtfreigabe.

Die beiden vorhandenen Pflanzen-/Status-Master-Sheets sind weiterhin opake RGB-Quellen und werden nicht als transparente Assets gezählt. Das neue Gegenstands-Master-Sheet wurde erfolgreich als 2×2-Raster verarbeitet. Die vier Ausgaben sind 256×256-PNGs mit Alpha-Kanal; Zellränder und Magenta-Hintergrund werden entfernt.

**Letzter erfolgreicher gezielter Import:** [GitHub Action #48216598536](https://github.com/MrLongNight/GrowCrafter_Academy/actions/runs/48216598536). Pipeline-Unit-Tests, Quell-Download, Verarbeitung, QA-Kontaktbogen und Commit waren erfolgreich. Der Import-Commit ist [d82bc6e](https://github.com/MrLongNight/GrowCrafter_Academy/commit/d82bc6e7933bf8f521f42c4a52da3c25ca858245). Das QA-Artefakt `growcrafter-asset-qa` ist bis **23.12.2026** verfügbar.

**Hinweis zum separaten Projekt-CI:** Die Flutter-Qualitätsprüfung desselben Commits ist unabhängig von der Asset-Pipeline fehlgeschlagen, weil `dart format --set-exit-if-changed .` die bestehende Datei `test/data/save/android_backup_config_test.dart` ändern würde. Analyze und Dart-Tests wurden in diesem Lauf dadurch übersprungen; der Android-APK-Build lief separat weiter. Die Asset-Import-Action selbst ist erfolgreich.

## Aktueller Stand nach Asset-Gruppe

| Gruppe | Vorhanden / Umfang | Pipeline / Ablage | Sichtprüfung / Freigabe |
|---|---|---|---|
| Kleine Gegenstände | Neues 4er-Master-Sheet: Lernbuch, voller Stern, leerer Stern, Klemmbrett (2×2) | **Importiert** nach `assets/sprites/gegenstaende/`; 4 Dateien à 256×256, Alpha-Kanal technisch geprüft | **Sichtprüfung offen** – die Kontaktbogen-Vorschau ist sauber; finale Freigabe bleibt beim Nutzer |
| UI-Statussymbole | Neue 4×3-Generierung in Game Asset Studio gespeichert (`cmxfjb4i90001lc08fbo6d3p2`); alte opake RGB-Quelle wird archiviert | Neue Quelle und 3×4-Keying in `assets/downloads.json`/`assets/processing.json` konfiguriert; Ziel: `assets/ui/icons/` | **Pipeline-Lauf ausstehend** – Zellzuordnung, Lesbarkeit in 64 px, Stil und Alpha anschließend prüfen |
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
| `gegenstand_buch_lernen` | `assets/sprites/gegenstaende/gegenstand_buch_lernen.png` | 2×2-Master, Zelle 1 | **Importiert**, 256×256, Alpha geprüft | Offen – Form und Lesbarkeit prüfen |
| `gegenstand_stern_voll` | `assets/sprites/gegenstaende/gegenstand_stern_voll.png` | 2×2-Master, Zelle 2 | **Importiert**, 256×256, Alpha geprüft | Offen – gleiche Sternform wie leerer Stern prüfen |
| `gegenstand_stern_leer` | `assets/sprites/gegenstaende/gegenstand_stern_leer.png` | 2×2-Master, Zelle 3 | **Importiert**, 256×256, Alpha geprüft | Offen – gleiche Sternform wie voller Stern prüfen |
| `gegenstand_klemmbrett` | `assets/sprites/gegenstaende/gegenstand_klemmbrett.png` | 2×2-Master, Zelle 4 | **Importiert**, 256×256, Alpha geprüft | Offen – Silhouette und Klammer prüfen |

**Prüfkriterien:** Comic-Stil passend zu den vorhandenen Szenen; keine Außen-/Kontaktschatten; keine Magenta-Reste; echte Transparenz außerhalb der Objektkontur; vollständige Silhouette; zentriert und bei Zielgröße lesbar. Erst nach dieser Prüfung Status in `assets/manifest.json` auf `approved` setzen.

## Nächste Asset-Pakete

1. Vier Gegenstands-Sprites durch den Nutzer sichtprüfen lassen; bis dahin bleiben alle vier `draft`.
2. Neues UI-Status-Icon-Sheet aus Game Asset Studio validieren, Raster/Key-Farbe ermitteln und gezielt importieren; das alte opake Sheet nicht ungeprüft verwenden.
3. Pflanzen-Master neu prüfen bzw. eine saubere freistellbare Version erzeugen; danach fünf Phasen gezielt importieren und einzeln prüfen.
4. Fehlende Pflanzenphasen und Zustände gemäß ASSETS.md ergänzen.
5. Restliches MVP-Equipment priorisiert nach tatsächlichem Bedarf der Shop- und Wohnungsszene ergänzen.
6. Wohnung, Charakter, Growshop, Ernte/Entsorgung, Kurse und Job-Szene nach den Vorgaben aus ASSETS.md vervollständigen.

**Wichtig:** Die Angabe „ca. 140 Laufzeit-Sprites“ in ASSETS.md ist die grobe MVP-Zielgröße, kein bereits erreichter Fertigstellungsgrad. Dieses Statusdokument zählt nur nachweislich vorhandene Quellen und Ausgaben; nicht erzeugte Assets werden nicht als fertig gezählt.
