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

**Stand: 09.12.2026 · letzter erfolgreicher Asset-Import: `a1d8f03`**

- **60 PNG-Dateien mit echter Alpha-Transparenz liegen im Repository.**
- Davon **58 aufbereitete Laufzeit-Sprites**: 20 Equipment-Dateien, 4 Gegenstands-Sprites, 12 UI-Statussymbole, 10 gesunde Pflanzenphasen und 12 Pflanzen-Zustandsvarianten.
- Die 20 Equipment-Dateien umfassen 11 reguläre Sprite-Kandidaten, 8 Rotorframes aus einem verworfenen Animationssatz und 1 Thermo-Hygrometer-QA-Test. Rotorframes bleiben verworfen; der Thermo-Hygrometer ist kein finales Shop-/Ingame-Asset.
- Zusätzlich liegen **2 transparente Growzelt-Originale** unter `assets/source/generated/`; sie bleiben als unveränderte Quellen erhalten.
- Das Manifest enthält **63 aktive Einträge**; alle 63 sind im Repository. **Formell freigegeben: 0 von 63.** Transparenz und erfolgreicher Import ersetzen keine manuelle Sichtfreigabe.

Die **40 Sichtprüfungs-Kandidaten** bestehen aus 4 Gegenständen, 12 UI-Symbolen, 10 gesunden Pflanzenphasen, 12 Pflanzen-Zustandsvarianten und 2 Growzelt-Ansichten. Alle 58 Laufzeit-Sprites sind technisch als RGBA-PNG mit echtem Alpha-Kanal geprüft: 34 Dateien à 256×256 und 24 Dateien à 512×512.

Die zwölf Zustandsvarianten sind für `veg2` und `bluete2` vorhanden. Vier Motive wurden neu generiert, die `veg2_welk`-Grafik erhielt einen Crop-Box-Zuschnitt gegen schwarze Randstreifen. Überwässerung, Mangel und Blütenschimmel sind visuell klar; die beiden Hitze-Varianten sind weiterhin zu subtil und müssen vor einer Freigabe nachgebessert werden. Alle zwölf bleiben `draft`.

Die beiden Growzelt-Originale wurden zusätzlich auf 512×512-RGBA-Laufzeitdateien normiert. Die geschlossene und geöffnete Ansicht liegen im Equipment-Ordner; die Varianten müssen noch auf gleiche Grundhöhe, Bodenlinie und plausible Öffnungsgeometrie geprüft werden.

Die neue UI-Quelle liefert elf Statussymbole aus dem 4×3-Sheet; der leere Stern wird aus dem passenden Gegenstands-Sprite wiederverwendet. Das alte opake Statussymbol-Sheet bleibt als Altquelle archiviert. Das alte ungleichmäßige Pflanzen-Master ist ebenfalls archiviert; die neue 1×5-Quelle wurde mit expliziten Zellkoordinaten, Randbereinigung und Chroma-Key verarbeitet.

**Letzte erfolgreiche gezielte Importe:**
- Kleine Gegenstände: [GitHub Action #48216598536](https://github.com/MrLongNight/GrowCrafter_Academy/actions/runs/48216598536).
- UI-Statussymbole: [GitHub Action #48218171745](https://github.com/MrLongNight/GrowCrafter_Academy/actions/runs/48218171745).
- Gesunde Pflanzenphasen: [GitHub Action #48221194458](https://github.com/MrLongNight/GrowCrafter_Academy/actions/runs/48221194458).
- Zwölf Zustandsvarianten, einschließlich nachgeschärfter Versionen: [GitHub Action #48223401589](https://github.com/MrLongNight/GrowCrafter_Academy/actions/runs/48223401589).
- Schwarze Randstreifen aus `veg2_welk` entfernt; Crop-Box-Regressionstest und erneuter Import erfolgreich: [GitHub Action #48223948195](https://github.com/MrLongNight/GrowCrafter_Academy/actions/runs/48223948195).
- Growzelt geschlossen/offen: [GitHub Action #48224462733](https://github.com/MrLongNight/GrowCrafter_Academy/actions/runs/48224462733).

## Aktueller Stand nach Asset-Gruppe

| Gruppe | Vorhanden / Umfang | Pipeline / Ablage | Sichtprüfung / Freigabe |
|---|---|---|---|
| Kleine Gegenstände | Neues 4er-Master-Sheet: Lernbuch, voller Stern, leerer Stern, Klemmbrett (2×2) | **Importiert** nach `assets/sprites/gegenstaende/`; 4 Dateien à 256×256, Alpha-Kanal technisch geprüft | **Sichtprüfung offen** – die Kontaktbogen-Vorschau ist sauber; finale Freigabe bleibt beim Nutzer |
| UI-Statussymbole | Neue 4×3-Generierung (`cmxfjmxdf0009lc084hbyf916`); elf Symbole aus dem Sheet, leerer Stern aus dem Gegenstands-Asset | **Importiert** nach `assets/ui/icons/`; 12 PNGs à 256×256, Alpha-Kanal technisch geprüft | **Sichtprüfung offen** – die 12 Symbole sind importiert und im Kontaktbogen geprüft; finale Freigabe bleibt beim Nutzer |
| Pflanzen-Wachstum | Zehn gesunde Phasen vollständig vorhanden; 5 aus dem 1×5-Master, 5 als Einzel-Sprites | **Importiert** nach `assets/sprites/pflanzen/`; 10 Dateien à 512×512, RGBA mit echtem Alpha-Kanal | **Sichtprüfung offen** – Silhouetten, Stufenabstände, identische Topfgröße und Blütenprogression prüfen |
| Pflanzen-Zustände | 12 Varianten vorhanden: 6 Zustände für `veg2`, 6 Zustände für `bluete2` (welk, ueberwaessert, mangel, brand, hitze, schimmel) | **Importiert** nach `assets/sprites/pflanzen/`; 12 Dateien à 512×512, RGBA mit echtem Alpha-Kanal | **Sichtprüfung offen** – Überwässerung, Mangel und Blütenschimmel klar; beide Hitze-Varianten noch zu subtil und nachzubessern |
| Growzelt | Geschlossene und offene Ansicht vorhanden | **Importiert** nach `assets/sprites/equipment/`; 2 Dateien à 512×512, RGBA mit echtem Alpha-Kanal | **Sichtprüfung offen** – Grundhöhe, Bodenlinie und Öffnungsgeometrie zwischen beiden Varianten vergleichen |
| Equipment | 20 Laufzeitdateien im Ordner, darunter 2 Growzelt-Ansichten; LED, Lüfter, Filter und Flexschlauch | `assets/sprites/equipment/`; 11 reguläre Kandidaten, 8 verworfene Rotorframes, 1 Thermo-Hygrometer-QA-Test | **Gemischt / offen** – 8 Rotorframes nicht freigeben; Thermo-Hygrometer ist kein finales Shop-/Ingame-Asset; übrige Silhouetten und Größen prüfen |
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

## Sichtprüfung – UI-Statussymbole

| ID | Datei | Rohquelle | Import | Sichtprüfung |
|---|---|---|---|---|
| `ui_icon_wasser` | `assets/ui/icons/ui_icon_wasser.png` | UI-Master, Reihe 1 Spalte 1 | Importiert, 256×256, Alpha geprüft | Offen |
| `ui_icon_naehrstoffe` | `assets/ui/icons/ui_icon_naehrstoffe.png` | UI-Master, Reihe 1 Spalte 2 | Importiert, 256×256, Alpha geprüft | Offen |
| `ui_icon_licht` | `assets/ui/icons/ui_icon_licht.png` | UI-Master, Reihe 1 Spalte 3 | Importiert, 256×256, Alpha geprüft | Offen |
| `ui_icon_temperatur` | `assets/ui/icons/ui_icon_temperatur.png` | UI-Master, Reihe 1 Spalte 4 | Importiert, 256×256, Alpha geprüft | Offen |
| `ui_icon_luftfeuchte` | `assets/ui/icons/ui_icon_luftfeuchte.png` | UI-Master, Reihe 2 Spalte 1 | Importiert, 256×256, Alpha geprüft | Offen |
| `ui_icon_gesundheit` | `assets/ui/icons/ui_icon_gesundheit.png` | UI-Master, Reihe 2 Spalte 2 | Importiert, 256×256, Alpha geprüft | Offen |
| `ui_icon_stress` | `assets/ui/icons/ui_icon_stress.png` | UI-Master, Reihe 2 Spalte 3 | Importiert, 256×256, Alpha geprüft | Offen |
| `ui_icon_coin` | `assets/ui/icons/ui_icon_coin.png` | UI-Master, Reihe 2 Spalte 4 | Importiert, 256×256, Alpha geprüft | Offen |
| `ui_icon_pruefung` | `assets/ui/icons/ui_icon_pruefung.png` | UI-Master, Reihe 3 Spalte 1 | Importiert, 256×256, Alpha geprüft | Offen |
| `ui_icon_tagebuch` | `assets/ui/icons/ui_icon_tagebuch.png` | UI-Master, Reihe 3 Spalte 2 | Importiert, 256×256, Alpha geprüft | Offen |
| `ui_icon_stern_voll` | `assets/ui/icons/ui_icon_stern_voll.png` | UI-Master, Reihe 3 Spalte 3 | Importiert, 256×256, Alpha geprüft | Offen |
| `ui_icon_stern_leer` | `assets/ui/icons/ui_icon_stern_leer.png` | Wiederverwendet aus `gegenstand_stern_leer` | Importiert, 256×256, Alpha geprüft | Offen |

## Sichtprüfung – gesunde Pflanzen-Wachstumsphasen

| ID | Datei | Quelle | Import | Sichtprüfung |
|---|---|---|---|---|
| `pflanze_samen_gesund` | `assets/sprites/pflanzen/pflanze_samen_gesund.png` | Einzel-Sprite | Importiert, 512×512, Alpha geprüft; Inhaltsskalierung angepasst | Offen – Topfgröße gegen übrige Phasen prüfen |
| `pflanze_keimling_gesund` | `assets/sprites/pflanzen/pflanze_keimling_gesund.png` | 1×5-Master, Zelle 1 | Importiert, 512×512, Alpha geprüft | Offen – Blatt-/Keimform prüfen |
| `pflanze_saemling_gesund` | `assets/sprites/pflanzen/pflanze_saemling_gesund.png` | 1×5-Master, Zelle 2 | Importiert, 512×512, Alpha geprüft | Offen – Übergang zum Keimling prüfen |
| `pflanze_veg1_gesund` | `assets/sprites/pflanzen/pflanze_veg1_gesund.png` | 1×5-Master, Zelle 3 | Importiert, 512×512, Alpha geprüft | Offen – erste Verzweigungen prüfen |
| `pflanze_veg2_gesund` | `assets/sprites/pflanzen/pflanze_veg2_gesund.png` | 1×5-Master, Zelle 4 | Importiert, 512×512, Alpha geprüft | Offen – Vergleichsreferenz für Topf und Stil |
| `pflanze_vorbluete_gesund` | `assets/sprites/pflanzen/pflanze_vorbluete_gesund.png` | Einzel-Sprite | Importiert, 512×512, Alpha geprüft; isolierte Partikel entfernt | Offen – Vorblüte ohne entwickelte Buds prüfen |
| `pflanze_bluete1_gesund` | `assets/sprites/pflanzen/pflanze_bluete1_gesund.png` | Einzel-Sprite | Importiert, 512×512, Alpha geprüft; isolierte Hintergrundpartikel entfernt | Offen – frühe Blüte gegen Vorblüte abgrenzen |
| `pflanze_bluete2_gesund` | `assets/sprites/pflanzen/pflanze_bluete2_gesund.png` | 1×5-Master, Zelle 5 | Importiert, 512×512, Alpha geprüft | Offen – mittlere Blüte prüfen |
| `pflanze_bluete3_gesund` | `assets/sprites/pflanzen/pflanze_bluete3_gesund.png` | Einzel-Sprite | Importiert, 512×512, Alpha geprüft; isolierte Partikel entfernt | Offen – Blütendichte und Blattanteil prüfen |
| `pflanze_erntereif_gesund` | `assets/sprites/pflanzen/pflanze_erntereif_gesund.png` | Einzel-Sprite | Importiert, 512×512, Alpha geprüft; isolierte Partikel entfernt | Offen – Ernte-Reife klar von Blüte 3 trennen |
 
## Sichtprüfung – Pflanzen-Zustandsvarianten

| ID | Datei | Referenz | Import | Sichtprüfung |
|---|---|---|---|---|
| `pflanze_veg2_welk` | `assets/sprites/pflanzen/pflanze_veg2_welk.png` | Vegetation 2 gesund | Importiert, 512×512, Alpha geprüft; schwarze Randstreifen per Crop-Box entfernt | Offen – stärkere Blatt-Hängung gegen gesund prüfen |
| `pflanze_veg2_ueberwaessert` | `assets/sprites/pflanzen/pflanze_veg2_ueberwaessert.png` | Vegetation 2 gesund | Importiert, 512×512, Alpha geprüft | Offen – abgesenkte Blätter und nasse Erde gut erkennbar |
| `pflanze_veg2_mangel` | `assets/sprites/pflanzen/pflanze_veg2_mangel.png` | Vegetation 2 gesund | Importiert, 512×512, Alpha geprüft | Offen – gelbe untere Blätter klar erkennbar |
| `pflanze_veg2_brand` | `assets/sprites/pflanzen/pflanze_veg2_brand.png` | Vegetation 2 gesund | Importiert, 512×512, Alpha geprüft | Offen – braune Blattspitzen bei Zielgröße prüfen |
| `pflanze_veg2_hitze` | `assets/sprites/pflanzen/pflanze_veg2_hitze.png` | Vegetation 2 gesund | Importiert, 512×512, Alpha geprüft | **Nachbesserung** – Blatt-Curling im Kontaktbogen zu schwach |
| `pflanze_veg2_schimmel` | `assets/sprites/pflanzen/pflanze_veg2_schimmel.png` | Vegetation 2 gesund | Importiert, 512×512, Alpha geprüft | Offen – weiße/graue Blattbeläge sichtbar |
| `pflanze_bluete2_welk` | `assets/sprites/pflanzen/pflanze_bluete2_welk.png` | Blüte 2 gesund | Importiert, 512×512, Alpha geprüft | Offen – Blatt-Hängung gegen gesund prüfen |
| `pflanze_bluete2_ueberwaessert` | `assets/sprites/pflanzen/pflanze_bluete2_ueberwaessert.png` | Blüte 2 gesund | Importiert, 512×512, Alpha geprüft | Offen – hängende Fächerblätter gut erkennbar |
| `pflanze_bluete2_mangel` | `assets/sprites/pflanzen/pflanze_bluete2_mangel.png` | Blüte 2 gesund | Importiert, 512×512, Alpha geprüft | Offen – gelbe untere Blätter klar erkennbar |
| `pflanze_bluete2_brand` | `assets/sprites/pflanzen/pflanze_bluete2_brand.png` | Blüte 2 gesund | Importiert, 512×512, Alpha geprüft | Offen – braune Blattspitzen bei Zielgröße prüfen |
| `pflanze_bluete2_hitze` | `assets/sprites/pflanzen/pflanze_bluete2_hitze.png` | Blüte 2 gesund | Importiert, 512×512, Alpha geprüft | **Nachbesserung** – Blatt-Curling im Kontaktbogen zu schwach |
| `pflanze_bluete2_schimmel` | `assets/sprites/pflanzen/pflanze_bluete2_schimmel.png` | Blüte 2 gesund | Importiert, 512×512, Alpha geprüft | Offen – weiße/graue Blütenbeläge deutlich sichtbar |
 
## Sichtprüfung – Growzelt-Varianten

| ID | Datei | Quelle | Import | Sichtprüfung |
|---|---|---|---|---|
| `grow_tent_closed` | `assets/sprites/equipment/growzelt_geschlossen_leer.png` | Transparentes Original, geschlossen | Importiert, 512×512, RGBA mit Alpha geprüft | Offen – Grundhöhe, Bodenlinie und Größenverhältnis zur offenen Variante prüfen |
| `grow_tent_open` | `assets/sprites/equipment/growzelt_offen_leer.png` | Transparentes Original, geöffnet | Importiert, 512×512, RGBA mit Alpha geprüft | Offen – Türgeometrie und Grundhöhe zur geschlossenen Variante prüfen |

**Prüfkriterien:** Comic-Stil passend zu den vorhandenen Szenen; keine Außen-/Kontaktschatten; keine Magenta-Reste; echte Transparenz außerhalb der Objektkontur; vollständige Silhouette; zentriert und bei Zielgröße lesbar. Erst nach dieser Prüfung Status in `assets/manifest.json` auf `approved` setzen.

## Nächste Asset-Pakete

1. Den kombinierten **40er-Kontaktbogen** und den separaten 12er-Zustandsbogen sichtprüfen; bis dahin bleiben alle 63 Manifest-Einträge `draft`.
2. Die Grundhöhe und Bodenlinie der beiden Growzelt-Ansichten angleichen, falls die Sichtprüfung einen Größenversatz bestätigt.
3. Die beiden Hitze-Zustände visuell verstärken und erneut importieren.
4. Restliches MVP-Equipment priorisiert nach tatsächlichem Bedarf der Shop- und Wohnungsszene ergänzen.
5. Wohnung, Charakter, Growshop, Ernte/Entsorgung, Kurse und Job-Szene nach den Vorgaben aus `ASSETS.md` vervollständigen.


**Wichtig:** Die Angabe „ca. 140 Laufzeit-Sprites“ in ASSETS.md ist die grobe MVP-Zielgröße, kein bereits erreichter Fertigstellungsgrad. Dieses Statusdokument zählt nur nachweislich vorhandene Quellen und Ausgaben; nicht erzeugte Assets werden nicht als fertig gezählt.
