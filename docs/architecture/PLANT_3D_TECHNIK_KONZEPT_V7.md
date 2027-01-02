# GrowCrafter – 3D-Pflanzen: Technisches Konzept und Vorplanung (v7, final)

Stand 02.01.2027. Ersetzt alle früheren Fassungen. Konzept und Vorplanung; die Aufgaben schneidet Antigravity (Teil D).

## Teil A – Rahmen

### Entscheidungen (`D-085` — Option 1: 100 % CC0, Repo bleibt `PUBLIC`)
- Echtes Echtzeit-3D. Keine vorgerenderten Bilder als Pflanzendarstellung.
- Keine Kaufmodelle und **kein CGTrader** (`sativa_plant_mods.blend` / `sativa_plant_fixed.blend` verworfen per `D-085`).
- Blender per Skript lokal bei Freebuff Chat 3 (`/gca_fb_3d`, Blender 4.2.21 LTS, Cycles CPU).
- Die Simulation ist führend und **begrenzt die Blühdauer nicht**.
- 35 Produkte: 25 Saatgut, 10 Stecklinge.

### Ausgangsmaterial (`D-085`: 100 % frei / CC0 + Eigenleistung)
| Quelle | Lizenz | Nutzung |
| --- | --- | --- |
| https://blendswap.com/blend/17492 (`hemp_bs.blend`) | **CC0 1.0 Universal** | frei; Haltung, Basis-Struktur & Wind-Referenz |
| Eigene prozedurale Blender-Geometrie & Comic-Textur (`tools/plant_factory/`) | Eigenwerk | Blätter (3/5/7/9 Finger), Keimblatt, 5 Bud-Cluster, Atlas |

### Lizenzregeln (`D-085` — Repo bleibt `PUBLIC`)
- Durch den kompletten Verzicht auf CGTrader bleibt **`MrLongNight/GrowCrafter_Academy` dauerhaft `PUBLIC`** (unbegrenzte GitHub-Actions-Minuten + kostenlose Control-PWA auf GitHub Pages).
- Das alte `hero_cannabis_v1.glb` (mit `sativa_plant_mods.blend`-Teilen) wird über `D3D-PLANT-01` durch einen **100 % CC0 + prozeduralen Neuaufbau** ersetzt; danach optionaler History-Clean des alten Blobs bei pausierter Pipeline.
- `game_assets/runtime/plants/LICENSE.txt` dokumentiert ausschließlich CC0 (`hemp_bs.blend`, BlendSwap #84220 / #17492) + die eigene prozedurale Pipeline.

## Teil B – Technik

### B1 Prinzip
**Baukasten zur Laufzeit.** Blender liefert wenige Bauteile. Die App setzt daraus jede Pflanze zusammen.

```
Simulation -> Bauplan (Dart) -> Renderer (flutter_scene) -> Shader
Profil + Seed + Alter + Eingriffe  => Nodien, Triebe, Blätter, Blüten
```
Keine fertigen Modelle je Sorte oder Stadium. Wachstum ist stufenlos, Eingriffe ändern nur den Bauplan.

### B2 Bauteile aus Blender (GLB)
| Teil | Varianten | Dreiecke (LOD0 / LOD1, Richtwert) |
| --- | --- | --- |
| Fächerblatt | 3/5/7/9 Finger; Breite per Skalierung | 80–150 / 30–60 |
| Keimblatt, erstes Blattpaar | je 1 | 40 / 20 |
| Blüte | 5 Typen (`bud_type`) | 400–700 / 120–250 |
| Steckling-Fuß, männliche Blüte | je 1 | klein |
| Stiele | zur Laufzeit als Röhren erzeugt | nach Länge |

Ein gemeinsamer Textur-Atlas (1024 px, komprimiert).

**Vertex-Daten:** R Blattbasis→Spitze, G Mittelader→Rand, B Windgewicht, A Organ. Die Höhe in der Pflanze berechnet der Shader aus der Position.

### B3 Bauplan (reines Dart, `lib/core`)
Deterministisch, ohne GPU testbar. Gespeichert werden Profil-ID, Seed und Eingriffe, keine Geometrie. Eingriffe (Topping, LST, Entlauben, Netz) sind Operationen auf Nodien.

### B4 Darstellung der Simulationsfaktoren (in jedem Stadium)
| Faktor | Umsetzung |
| --- | --- |
| Wachstum, Stretch | Längen und Skalierung je Organ, stufenlos |
| Wind | Vertex-Shader, Phase je Blatt, schwere Blüten träger |
| Welken, Überwässerung, Kralle | getrennte Verformungen über Blattdrehung und Vertex-Shader |
| Taco, Hitze | Vertex-Shader |
| Mangel, Verbrennung | Fragment-Shader: Höhe, Rand, Spitze, zwischen den Adern |
| Schimmel, Schädlinge | Maske bzw. Zusatzschicht an Blüte und Blatt |
| Licht | Nodienabstand, Ausrichtung, Bleichen; Schlafstellung nach Lampe |
| Reife | Narbenfarbe, Harz-Glanz; Trichome in eigener Lupenszene |
| Ernte, Trocknung | Aufhängen, Schrumpfen, Nachdunkeln |

Faktoren ohne Simulationswert: zuerst Simulation, dann Grafik.

### B5 Profilwerte (`plant_3d_profiles_v3_1.json`)
Grundform setzt die Verzweigung; Höhe, Stretch, Nodienabstand, Astwinkel, Blattbreite, Fingerzahl, Blütentyp und -dichte, Farbe, Narbenfarbe, Harz und Streuung unterscheiden die Sorten. `variant_seeds` verhindert identische Nachbarpflanzen. Alle Werte sind Schätzungen (`photo_checked: false`) und werden gegen `photo_references` im Katalog geprüft.

### B6 Leistung [Vorschlag, auf Gerät messen]
- 3 Pflanzen zusammen ≤ 30.000 Dreiecke, etwa 15 Draw Calls, 30 fps auf einem Referenz-Android.
- LOD, reduzierte Renderauflösung, Kontaktschatten als Bild, keine aufwendigen Nachbearbeitungseffekte.
- Rendern pausiert bei verdecktem Zelt.

### B7 Technisches Risiko und Rückfallebene
Noch ungeprüft: Instancing mit Werten je Blatt und eigene Shader in `flutter_scene` 0.25 auf Android. Das ist der erste technische Task (Tor G3). Rückfallebene: ein zusammengefügtes Mesh je Pflanze, neu erzeugt bei sichtbaren Änderungen, Wind und Symptome weiter im Shader.

### B8 Bekannte Fehler (aus dem Code, nicht am Gerät geprüft)
Geteilte Materialien zwischen Klonen; Sortenfarben an alten IDs; Symptome färben die ganze Pflanze; Welken und Überwässerung identisch; Pflanzen nicht an die Töpfe gekoppelt; Tagesrhythmus nach Uhrzeit; kein LOD; kein Kontaktschatten.

### B9 Katalog
`seedshop_catalog.json` und `seedshop_strain_mapping.json` gemeinsam nach `game_assets/runtime/data/`. Anpassen: 17→23 spielbare Sorten und 15→10 Stecklinge in `test/core/economy/dmi_shop_services_test.dart`, `clone_t1_01`→`clone_t2_01` in `test/ui/shop/dmi_shops_screen_test.dart` sowie `34`→`35` Produkte und `clone_t1_01`→`clone_t2_01` in `test/core/academy/academy_data_catalog_test.dart` (Hinweistext in `tool/assets/import_asset_package.py`). Tests noch nicht ausgeführt.

### B10 Blühdauer
Keine Begrenzung. Jede Sorte nutzt ihren Wert aus dem Mapping (40–74 Tage). Feste Grenzen oder Annahmen in Code, Tests, `strains.json` und Werkzeugen entfernen, auch bei Autoflowern. Reife und Trichome laufen anteilig zur Dauer.

## Teil C – Vorarbeit mit Freebuff Chat 3 (`/gca_fb_3d`, Blender 4.2.21 LTS lokal)

Grundlage: **`hemp_bs.blend` (CC0 1.0)** + **eigene prozedurale Blender-Geometrie & Comic-Textur** (`D-085` — **kein CGTrader!**).

```text
/gca_fb_3d
Auftrag (`D3D-PLANT-01`): 100 % CC0-Neuaufbau & Bauteile für den Pflanzen-Baukasten (ohne CGTrader, D-085).
1. Lies `hemp_bs.blend` (CC0) und erstelle ein kurzes Inventar (Objekte, Dreiecke, Pose, Wind-Referenz).
2. Baue prozedural in Blender 4.2.21 LTS die Teilebibliothek nach B2 (3/5/7/9-Finger-Blatt, Keimblatt, 5 Bud-Typen, Vertex-Daten, LOD0/LOD1, eigener Comic-Atlas).
3. Setze daraus White Widow (`seed_t1_04`) als Keimling, späte Vegetation und reife Blüte zusammen und rendere Vorschaubilder zur Abnahme (`REVIEW`).
4. Aktualisiere `game_assets/runtime/plants/LICENSE.txt` auf 100 % CC0 + Eigenleistung.
```

- **G1:** Inventar & CC0-Nachweis liegen vor.
- **G2:** Die Vorschaubilder gefallen dir neben den Fotos. Höchstens drei Korrekturrunden, dann neu planen.

## Teil D – Auftrag zur Aufgabenplanung (nach G2)

```text
/gca_agy_ctrl plan

Plane die Umsetzung von docs/architecture/PLANT_3D_TECHNIK_KONZEPT_V7.md (Stand D-085: 100 % CC0, Repo bleibt PUBLIC).
Lies WORKFLOW_PLAYBOOK.md, BACKLOG.md, MILESTONES.md, DECISIONS.md,
docs/implementation/tasks/, PLANT_3D_TIMELAPSE_SPEC.md, 3D_MODELS_MASTER_PLAN.md
und den Bericht der Vorarbeit.

WICHTIG: Die Simulation darf KEINE Begrenzung der Blühzeit haben (B10).

1. Nenne zuerst Widersprüche und veraltete Dokumente.
2. Entscheidungen in DECISIONS.md, Phasen und Tore in MILESTONES.md.
3. Phasen:
   P0 100 % CC0-Ersatz für hero_cannabis_v1.glb (kein CGTrader, Repo bleibt PUBLIC per D-085)
   P1 Katalog (B9) und Blühdauer (B10)
   P2 Technik-Spike auf Android (B7, Tor G3 -> WLD-PLANT-05)
   P3 Bauplan-Generator (ENG-PLANT-01), Renderer, Shader für seed_t1_04, Fehler aus B8
   P4 Wind, Symptome, Verformungen in allen Stadien (Tor G4 auf Gerät)
   P5 eine Sorte je Grundform, dann alle 35 (Foto-Abgleich)
   P6 Lupe, Training, männliche Pflanzen, Trichome: je erst Simulation
4. Kleine Tasks im BACKLOG.md-Format (`<AGENT>-<BEREICH>-<NR>`). main bleibt grün.
5. Vorhandene PLANT-01..04 / D3D-PLANT-01..02 anpassen statt doppelt anlegen.
6. Nichts freigeben. Höchstens 30 Zeilen Übersicht und offene Fragen, auf "JA" warten.
```

## Teil E – Noch offen
1. ~~Repo privat stellen~~ — **erledigt/entfällt per `D-085` (100 % CC0, Repo bleibt `PUBLIC`).**
2. ~~Echte Sortennamen oder `display_name_safe_proposal`~~ — **entschieden per `D-086`: echte Sortennamen nutzen (Katalog v2.1.2 + Mapping übernommen).**
3. Referenz-Android für die Leistungstests.
4. Visuelle Abnahme der ersten CC0-Vorschaubilder (`D3D-PLANT-01`).
