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

**Stand: 09.12.2026 · letzter erfolgreicher Asset-Import: `5bf072c`**

- **46 PNG-Dateien mit echter Alpha-Transparenz liegen im Repository.**
- Davon **44 aufbereitete Laufzeit-Sprites**: 18 Equipment-Dateien, 4 Gegenstands-Sprites, 12 UI-Statussymbole und 10 gesunde Pflanzen-Wachstumsphasen.
- Die 18 Equipment-Dateien umfassen 9 reguläre Sprite-Kandidaten, 8 Rotorframes aus einem verworfenen Animationssatz und 1 Thermo-Hygrometer-QA-Test. Rotorframes bleiben verworfen; der Thermo-Hygrometer ist kein finales Shop-/Ingame-Asset.
- Zusätzlich liegen **2 transparente Growzelt-Originale** unter `assets/source/generated/`; sie sind noch nicht zu normierten Laufzeit-Sprites verarbeitet.
- **Formell freigegeben: 0 von 51 Manifest-Einträgen.** Alle 51 Einträge bleiben `draft`; erfolgreiche Verarbeitung und Alpha-Transparenz ersetzen keine manuelle Sichtfreigabe.

Die 26 neuen MVP-Kandidaten, die auf dem kombinierten Kontaktbogen zu sehen sind, bestehen aus 4 Gegenständen, 12 UI-Symbolen und 10 Pflanzenphasen. Die zehn gesunden Pflanzenphasen sind vollständig vorhanden: Samen, Keimling, Sämling, Vegetation 1, Vegetation 2, Vorblüte, Blüte 1, Blüte 2, Blüte 3 und Erntereife. Alle Pflanzen-Sprites liegen als 512×512-RGBA-PNGs vor.

Die neue UI-Quelle liefert elf Statussymbole aus dem 4×3-Sheet; der leere Stern wird aus dem passenden Gegenstands-Sprite wiederverwendet. Das alte opake Statussymbol-Sheet bleibt als Altquelle archiviert. Das alte ungleichmäßige Pflanzen-Master ist ebenfalls archiviert; die neue 1×5-Quelle wurde mit expliziten Zellkoordinaten, Randbereinigung und Chroma-Key verarbeitet.

**Letzte erfolgreiche gezielte Importe:**
- Kleine Gegenstände: [GitHub Action #48216598536](https://github.com/MrLongNight/GrowCrafter_Academy/actions/runs/48216598536), Import-Commit [d82bc6e](https://github.com/MrLongNight/GrowCrafter_Academy/commit/d82bc6e7933bf8f521f42c4a52da3c25ca858245).
- UI-Statussymbole: [GitHub Action #48218171745](https://github.com/MrLongNight/GrowCrafter_Academy/actions/runs/48218171745).
- Erste fünf Pflanzenphasen: [GitHub Action #48219958928](https://github.com/MrLongNight/GrowCrafter_Academy/actions/runs/48219958928).
- Fünf ergänzte Pflanzenphasen und Bereinigung der Alpha-Ränder: [GitHub Action #48221194458](https://github.com/MrLongNight/GrowCrafter_Academy/actions/runs/48221194458). Das QA-Artefakt `growcrafter-asset-qa` ist bis **23.12.2026** verfügbar.

**Separates Projekt-CI:** Die Flutter-Qualitätsprüfung [#48221194451](https://github.com/MrLongNight/GrowCrafter_Academy/actions/runs/48221194451) ist unabhängig von der Asset-Pipeline fehlgeschlagen: `dart format --set-exit-if-changed .` würde `test/data/save/android_backup_config_test.dart` ändern. Analyze, Tests und Guardrails wurden deshalb in diesem Lauf übersprungen; der Asset-Import selbst ist erfolgreich. Der Android-APK-Build [#48221194456](https://github.com/MrLongNight/GrowCrafter_Academy/actions/runs/48221194456) läuft separat.

## Aktueller Stand nach Asset-Gruppe

| Gruppe | Vorhanden / Umfang | Pipeline / Ablage | Sichtprüfung / Freigabe |
|---|---|---|---|
| Kleine Gegenstände | Neues 4er-Master-Sheet: Lernbuch, voller Stern, leerer Stern, Klemmbrett (2×2) | **Importiert** nach `assets/sprites/gegenstaende/`; 4 Dateien à 256×256, Alpha-Kanal technisch geprüft | **Sichtprüfung offen** – die Kontaktbogen-Vorschau ist sauber; finale Freigabe bleibt beim Nutzer |
| UI-Statussymbole | Neue 4×3-Generierung (`cmxfjmxdf0009lc084hbyf916`); elf Symbole aus dem Sheet, leerer Stern aus dem Gegenstands-Asset | **Importiert** nach `assets/ui/icons/`; 12 PNGs à 256×256, Alpha-Kanal technisch geprüft | **Sichtprüfung offen** – die 12 Symbole sind importiert und im Kontaktbogen geprüft; finale Freigabe bleibt beim Nutzer |
| Pflanzen-Wachstum | Zehn gesunde Phasen vollständig vorhanden; 5 aus dem 1×5-Master, 5 als Einzel-Sprites | **Importiert** nach `assets/sprites/pflanzen/`; 10 Dateien à 512×512, RGBA mit echtem Alpha-Kanal | **Sichtprüfung offen** – Silhouetten, Stufenabstände, identische Topfgröße und Blütenprogression prüfen |
| Pflanzen-Zustände | 12 Varianten generiert: 6 Zustände für `veg2`, 6 Zustände für `bluete2` (welk, ueberwaessert, mangel, brand, hitze, schimmel) | **In Pipeline vorbereitet** als Einzelbilder mit Referenz auf die jeweilige gesunde Phase; Ziel `assets/sprites/pflanzen/` | **Pipeline-Lauf ausstehend** – Alpha-Kanal, identische Pose/Topf und die jeweils einzige Zustandsänderung prüfen |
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
 
**Prüfkriterien:** Comic-Stil passend zu den vorhandenen Szenen; keine Außen-/Kontaktschatten; keine Magenta-Reste; echte Transparenz außerhalb der Objektkontur; vollständige Silhouette; zentriert und bei Zielgröße lesbar. Erst nach dieser Prüfung Status in `assets/manifest.json` auf `approved` setzen.

## Nächste Asset-Pakete

1. Den kombinierten 26er-Kontaktbogen (4 Gegenstände, 12 UI-Symbole, 10 Pflanzenphasen) durch den Nutzer sichtprüfen lassen; bis dahin bleiben alle Einträge `draft`.
2. Die 12 geplanten Pflanzen-Zustandsvarianten gemäß `ASSETS.md` generieren und gezielt importieren.
3. Growzelt-Quellbilder als normierte Laufzeit-Sprites verarbeiten und die Variantenkonsistenz prüfen.
4. Restliches MVP-Equipment priorisiert nach tatsächlichem Bedarf der Shop- und Wohnungsszene ergänzen.
5. Wohnung, Charakter, Growshop, Ernte/Entsorgung, Kurse und Job-Szene nach den Vorgaben aus `ASSETS.md` vervollständigen.


**Wichtig:** Die Angabe „ca. 140 Laufzeit-Sprites“ in ASSETS.md ist die grobe MVP-Zielgröße, kein bereits erreichter Fertigstellungsgrad. Dieses Statusdokument zählt nur nachweislich vorhandene Quellen und Ausgaben; nicht erzeugte Assets werden nicht als fertig gezählt.
