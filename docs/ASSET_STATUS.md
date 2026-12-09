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

**Stand: 09.12.2026 · letzter erfolgreicher Asset-Import: `f63aea9`**

- **36 PNG-Dateien mit echter Alpha-Transparenz liegen im Repository.**
- Davon **34 aufbereitete Sprite-PNGs**: 18 Equipment-Dateien, 4 Gegenstands-Sprites und 12 UI-Statussymbole.
- Die 18 Equipment-Dateien bestehen aus 9 regulären Sprite-Kandidaten, 8 Rotorframes aus einem verworfenen Animationssatz und 1 Thermo-Hygrometer-QA-Test. Rotorframes bleiben verworfen; der Thermo-Hygrometer ist kein finales Shop-/Ingame-Asset.
- Zusätzlich liegen **2 transparente Growzelt-Originale** unter `assets/source/generated/`; sie sind noch nicht zu normierten Laufzeit-Sprites verarbeitet.
- **Formell freigegeben: 0 von 40 Manifest-Einträgen.** Alle 40 Einträge bleiben `draft`; technische Transparenz und erfolgreicher Import ersetzen keine Sichtfreigabe.

Die alten Pflanzen- und Statussymbol-Master-Quellen sind opake RGB-Bilder; das alte Statussymbol-Sheet ist als Altquelle archiviert. Die neue UI-Quelle wurde mit Magenta-Keying verarbeitet: elf Icons stammen aus dem 4×3-Sheet, der leere Stern wurde aus dem passenden Gegenstands-Sprite wiederverwendet. Alle zwölf UI-Ausgaben liegen als 256×256-PNGs mit echtem Alpha-Kanal unter `assets/ui/icons/`.

**Letzte erfolgreiche gezielte Importe:**
- Kleine Gegenstände: [GitHub Action #48216598536](https://github.com/MrLongNight/GrowCrafter_Academy/actions/runs/48216598536), Import-Commit [d82bc6e](https://github.com/MrLongNight/GrowCrafter_Academy/commit/d82bc6e7933bf8f521f42c4a52da3c25ca858245).
- UI-Statussymbole: [GitHub Action #48218171745](https://github.com/MrLongNight/GrowCrafter_Academy/actions/runs/48218171745), Laufzeitdateien und Manifest erfolgreich auf `main` geschrieben. Das QA-Artefakt `growcrafter-asset-qa` ist bis **23.12.2026** verfügbar.

**Separates Projekt-CI:** Die Flutter-Qualitätsprüfung [#48218171724](https://github.com/MrLongNight/GrowCrafter_Academy/actions/runs/48218171724) ist unabhängig von der Asset-Pipeline fehlgeschlagen: `dart format --set-exit-if-changed .` würde `test/data/save/android_backup_config_test.dart` ändern. Analyze und Dart-Tests wurden in diesem Lauf dadurch übersprungen; der Asset-Import selbst ist erfolgreich. Der Android-APK-Build läuft separat.

## Aktueller Stand nach Asset-Gruppe

| Gruppe | Vorhanden / Umfang | Pipeline / Ablage | Sichtprüfung / Freigabe |
|---|---|---|---|
| Kleine Gegenstände | Neues 4er-Master-Sheet: Lernbuch, voller Stern, leerer Stern, Klemmbrett (2×2) | **Importiert** nach `assets/sprites/gegenstaende/`; 4 Dateien à 256×256, Alpha-Kanal technisch geprüft | **Sichtprüfung offen** – die Kontaktbogen-Vorschau ist sauber; finale Freigabe bleibt beim Nutzer |
| UI-Statussymbole | Neue 4×3-Generierung (`cmxfjmxdf0009lc084hbyf916`); elf Symbole aus dem Sheet, leerer Stern aus dem Gegenstands-Asset | **Importiert** nach `assets/ui/icons/`; 12 PNGs à 256×256, Alpha-Kanal technisch geprüft | **Sichtprüfung offen** – die 12 Symbole sind importiert und im Kontaktbogen geprüft; finale Freigabe bleibt beim Nutzer |
| Pflanzen-Wachstum | Neues 1×5-Master-Sheet aus Game Asset Studio (`cmxfjw3am000blc08ems5px4k`); altes ungleichmäßiges Sheet bleibt als Altquelle erhalten | **Gezielt konfiguriert** als `plant_growth_master_sheet_v2`; Ziel `assets/sprites/pflanzen/`, 5 konkrete Phasen-IDs, 512×512 mit gemeinsamer Skalierung | **Pipeline-Lauf ausstehend** – Zellraster, Cannabis-Anatomie, identische Topfgröße und Schattenfreiheit anschließend prüfen. Die Spezifikation umfasst 10 gesunde Phasen plus 12 Zustandsvarianten; dieses Sheet deckt nur 5 ab |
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

**Prüfkriterien:** Comic-Stil passend zu den vorhandenen Szenen; keine Außen-/Kontaktschatten; keine Magenta-Reste; echte Transparenz außerhalb der Objektkontur; vollständige Silhouette; zentriert und bei Zielgröße lesbar. Erst nach dieser Prüfung Status in `assets/manifest.json` auf `approved` setzen.

## Nächste Asset-Pakete

1. Die 16 Gegenstands- und UI-Sprites durch den Nutzer sichtprüfen lassen; bis dahin bleiben sie alle `draft`.
2. Das opake Pflanzen-Master-Sheet prüfen und eine sauber freistellbare 1×5-Quelle erzeugen oder die vorhandene Quelle kontrolliert neu keyen; fünf Phasen gezielt importieren und einzeln prüfen.
3. Fehlende Pflanzenphasen und Zustände gemäß ASSETS.md ergänzen.
5. Restliches MVP-Equipment priorisiert nach tatsächlichem Bedarf der Shop- und Wohnungsszene ergänzen.
6. Wohnung, Charakter, Growshop, Ernte/Entsorgung, Kurse und Job-Szene nach den Vorgaben aus ASSETS.md vervollständigen.

**Wichtig:** Die Angabe „ca. 140 Laufzeit-Sprites“ in ASSETS.md ist die grobe MVP-Zielgröße, kein bereits erreichter Fertigstellungsgrad. Dieses Statusdokument zählt nur nachweislich vorhandene Quellen und Ausgaben; nicht erzeugte Assets werden nicht als fertig gezählt.
