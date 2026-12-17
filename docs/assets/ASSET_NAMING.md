> ARCHIVIERT – abgelöst durch docs/assets/ASSET_SPEC.md und game_assets/README.md

# Pflanzen-Assets: verbindliche Ordner- und Namenskonvention

Stand: 09.12.2026. Diese Konvention gilt für alle neuen Pflanzen-, Stecklings-, Gefäß- und Erntegrafiken.

## Grundregeln

- Dateinamen bestehen aus kleingeschriebenen ASCII-Begriffen, getrennt durch Unterstriche; Umlaute werden transliteriert (`ae`, `oe`, `ue`, `ss`).
- PNG-Dateinamen enthalten mindestens drei semantische Bestandteile und erfüllen damit den Projekt-Guardrail.
- Jedes einzelne freigestellte Laufzeit-Asset endet verbindlich auf _final.png. Das Suffix bedeutet: genau ein Motiv, echter Alpha-Hintergrund, keine eingebrannte Checkerboard-Fläche und kein äußerer Schlagschatten. Es ersetzt nicht die separate visuelle Freigabe im Manifest.
- Nicht freigegebene oder fehlerhafte Generierungen werden mit _draft.png in game_assets/runtime/draft/ archiviert und niemals als Laufzeit-Asset referenziert.
- Keine wechselnden Sprachmischungen, Abkürzungen wie `veg1` oder unklare Variantenbezeichnungen wie `refine_v1` in Laufzeitnamen.
- Die Wachstumsnummer ist eine feste Sortiernummer im Lebenszyklus und wird nicht bei jedem neuen Export neu vergeben.
- `gesund` kennzeichnet nur den symptomfreien Basiszustand. Zustände stehen immer am Ende des Namens.
- Versionsnummern gehören ausschließlich an Quell-Master (`_master_v02`), niemals an Laufzeit-Sprites.
- Quellen und Laufzeit-Sprites liegen strikt getrennt. Pflanzenkörper und große Props nutzen 512×512 RGBA; Equipment und UI-Icons nutzen ihre festgelegten 256×256 RGBA-Canvases. Alle finalen Einzelmotive haben transparente Außenbereiche.
- Dateien werden erst dann in die aktiven Ordner übernommen, wenn Kontur, Transparenz, Maßstab und Schattenfreiheit visuell geprüft und die GitHub-Action erfolgreich war.

## Ziel-Ordnerstruktur

```text
game_assets/runtime/
  source/generated/pflanzen/
    wachstum/
    stecklinge/
    zustaende/
      vegetativ/
      bluete/
    gefaesse/
    ernte/
  sprites/pflanzen/
    wachstum/
    stecklinge/
    zustaende/
      vegetativ/
      bluete/
    gefaesse/
    ernte/
```

Die Quellordner enthalten ausschließlich unveränderte Generierungs-Master und Referenzquellen. Die Sprite-Ordner enthalten ausschließlich daraus abgeleitete, normalisierte Laufzeit-PNGs. Kontaktbögen und QA-Berichte gehören in GitHub-Action-Artefakte, nicht zwischen die Laufzeit-Sprites.

## Pflanzen-Lebenszyklus

Alle Stufen zeigen dieselbe Pflanzenidentität mit gemeinsamem Basispunkt und gleicher Kamera. Die Stufen steigen optisch und botanisch schrittweise an; Stammstärke, Internodien, Nodien, Blattgröße und Seitenäste entwickeln sich kontinuierlich.

| Reihenfolge | Phase | Laufzeit-Dateiname |
|---:|---|---|
| 00 | Samen | `pflanze_00_samen_gesund_final.png` |
| 01 | Keimung | `pflanze_01_keimung_gesund_final.png` |
| 02 | Keimling | `pflanze_02_keimling_gesund_final.png` |
| 03 | Jungpflanze | `pflanze_03_jungpflanze_gesund_final.png` |
| 04 | Vegetation früh | `pflanze_04_vegetativ_frueh_gesund_final.png` |
| 05 | Vegetation mittel | `pflanze_05_vegetativ_mittel_gesund_final.png` |
| 06 | Vegetation spät | `pflanze_06_vegetativ_spaet_gesund_final.png` |
| 07 | Vorblüte | `pflanze_07_vorbluete_gesund_final.png` |
| 08 | Blüte früh | `pflanze_08_bluete_frueh_gesund_final.png` |
| 09 | Blüte mittel | `pflanze_09_bluete_mittel_gesund_final.png` |
| 10 | Blüte spät | `pflanze_10_bluete_spaet_gesund_final.png` |
| 11 | Erntereif | `pflanze_11_erntereif_gesund_final.png` |

Pfad aller Basisphasen: `game_assets/runtime/sprites/pflanzen/wachstum/`. Die korrespondierenden Master-Dateien liegen in `game_assets/runtime/source/generated/pflanzen/wachstum/`, zum Beispiel `pflanzen_wachstum_master_v02.png`.

## Stecklings-Start

Der Stecklingsweg ergänzt nur die frühen Phasen und mündet anschließend in denselben Lebenszyklus ab der Jungpflanzen-/frühen Vegetationsphase. Es wird kein zweiter vollständiger Zyklus angelegt.

| Reihenfolge | Stecklingszustand | Laufzeit-Dateiname |
|---:|---|---|
| 00 | Frisch geschnittener Steckling | `pflanze_steckling_00_frisch_geschnitten_final.png` |
| 01 | Steckling in Bewurzelung | `pflanze_steckling_01_in_bewurzelung_final.png` |
| 02 | Bewurzelter Steckling | `pflanze_steckling_02_bewurzelt_final.png` |

Pfad: `game_assets/runtime/sprites/pflanzen/stecklinge/`; Quell-Master: `game_assets/runtime/source/generated/pflanzen/stecklinge/pflanzen_stecklinge_master_v01.png`.

## Zustände und Schäden

Zustandsbilder erhalten den gesunden Referenzkörper exakt in Kamera, Größe, Position, Stamm-/Astverlauf und Außenkontur. Nur das definierte Symptom wird verändert. Das Muster lautet:

`pflanze_<stufennummer>_<phase>_<zustand>_final.png`

Beispiele:
- `pflanze_05_vegetativ_mittel_welk_final.png`
- `pflanze_05_vegetativ_mittel_mangel_final.png`
- `pflanze_09_bluete_mittel_schimmel_final.png`

Vegetative Zustände liegen in `game_assets/runtime/sprites/pflanzen/zustaende/vegetativ/`, Blütezustände in `game_assets/runtime/sprites/pflanzen/zustaende/bluete/`. Die entsprechenden Quell-Master liegen unter den gleichnamigen Unterordnern von `game_assets/runtime/source/generated/pflanzen/zustaende/`.

## Gefäße und Medien

Pflanzenkörper bleiben topf- und substratfrei. Gefäße werden als eigene vollständige Layer geführt. Das Muster lautet:

`topf_<material>_<groesse>_<medium-oder-leer>_final.png`

Beispiele:
- `topf_kunststoff_klein_leer_final.png`
- `topf_stoff_gross_leer_final.png`
- `topf_stoff_gross_perlit_erde_final.png`

Pfad: `game_assets/runtime/sprites/pflanzen/gefaesse/`; Quell-Master: `game_assets/runtime/source/generated/pflanzen/gefaesse/pflanzen_gefaesse_master_v02.png`.

## Ernte und Nachernte-Props

| Motiv | Laufzeit-Dateiname |
|---|---|
| Hängende Trocknung | `ernte_trocknung_haengend_final.png` |
| Trockennetz-Rahmen | `ernte_trockennetz_rahmen_final.png` |
| Leeres Vorratsglas | `ernte_vorratsglas_leer_final.png` |
| Volles Vorratsglas | `ernte_vorratsglas_voll_final.png` |

Pfad: `game_assets/runtime/sprites/pflanzen/ernte/`; Quell-Master: `game_assets/runtime/source/generated/pflanzen/ernte/pflanzen_ernte_master_v02.png`.

## Qualitätsregeln für Pflanzenbilder

1. Kein Boden, keine Plattform, kein Bodenschatten, kein Kontaktschatten und kein Objekt-/Außenschatten. Die Pflanze bzw. das Objekt muss vollständig isoliert sein.
2. Master-Hintergrund muss nach dem tatsächlichen Rendern geprüft werden. Der im Prompt genannte RGB-Key ist kein Nachweis der realen Farbe.
3. Keine automatische Lockerung der Chroma-Key-Schwellen, um einen fehlgeschlagenen Import zu erzwingen. Ein falscher oder unzuverlässiger Hintergrund-Key führt zur Zurückweisung der Quelle.
4. Bei sichtbaren Schatten, Farbhalos oder zerstörten dunklen Blatt-/Stielkonturen wird das Motiv verworfen und neu erstellt.
5. Cannabis-Blüten müssen als kompakte, unregelmäßige Calyx-/Pistillen-Cluster mit erkennbaren Zuckerblättern lesbar sein, nicht als Hopfen-Zapfen oder Getreideähren.
6. Jedes neue Wachstumsbild wird gegen seine direkte Vor- und Nachstufe verglichen. Nodien, Internodien, Seitentriebe, Stängelstärke, Höhe und Blattform müssen zusammenpassen.

## Migrationsregel für den aktuellen Altbestand

Die vorhandenen Dateien im bisherigen flachen Ordner `game_assets/runtime/sprites/pflanzen/` sind Altbestand und keine freigegebene Vorlage für die Neugenerierung. Sie werden bei vollständiger Lieferung des neuen Satzes in einem atomaren Schritt in die oben definierten Unterordner verschoben bzw. ersetzt. Dabei werden Manifest, `game_assets/runtime/processing.json`, Dokumentation und alle Code-/Konfigurationsreferenzen gemeinsam aktualisiert. Bis dahin werden bestehende Pfade nicht halbseitig umbenannt.

## Quell-Master-Benennung

- `pflanzen_wachstum_master_v02.png`
- `pflanzen_stecklinge_master_v01.png`
- `pflanzen_zustand_vegetativ_master_v01.png`
- `pflanzen_zustand_bluete_master_v01.png`
- `pflanzen_gefaesse_master_v02.png`
- `pflanzen_ernte_master_v02.png`
