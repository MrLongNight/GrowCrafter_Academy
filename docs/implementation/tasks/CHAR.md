# Lane `CHAR` — 3D-Charakter & Steuerung

> **Chat-Ausgabe:** Im Chat nur kurz (Task-ID, Commit-Hash, 1–2 Zeilen Ergebnis). Alle Details/Probleme hier in die Datei schreiben.

## `CHAR-04` · `P1` · `READY_FOR_QM` — 3D-Comic-Stil (`3c47bf2f`) visuell gegen Goldens prüfen
- **Scope:** `lib/game/character/modular_3d_character_sprite.dart`, `tools/character_factory/build_modular_glb.py`, `test/game/**`.
- **Ergebnis:** Stage-A-Growshop-Golden geprüft. Außenkonturen sind bei kleinen Rendergrößen kräftiger; der Bodenschatten skaliert mit der projizierten Figurbreite und bleibt am festen Bodenanker. Regressionstests decken Konturgrenzen, Schattenbreite und Bodenanker ab.
- **CI-Prüfung (Commit-Tag):** Bei Nacharbeit Commit-Message um `[ci:screenshots=character_designer,s01_growshop]` und/oder `[ci:android=02_s01_growshop]` ergänzen; Ergebnis-Artifact vor Abschluss prüfen.

## `CHAR-05` · `P2` · `READY_FOR_QM` — Emote-/Idle-Varianz in Szenen einbinden
- **Scope:** `lib/game/walker_character.dart`, `lib/game/character/**`, `test/game/**`.
- **Ergebnis:** Normale Floor-Tap-Ankünfte spielen einmalig `idle_talking`.
- Danach kehrt die Figur automatisch zu `idle` zurück.
- Interaktionsanimationen behalten Vorrang und werden zurückgesetzt.
- Regressionstest prüft Start und Rückkehr der Ankunftsgeste.
- **CI-Prüfung (Commit-Tag):** Commit-Message um `[ci:screenshots=s01_growshop,s08_stadtpark]` und/oder `[ci:android=02_s01_growshop]` ergänzen; Ergebnis-Artifact vor Abschluss prüfen.

## `CHAR-06` · `P2` · `DEFERRED` — CC0-3D-Cannabis-Pflanze (`hemp_bs.blend`) per Blender-Action auswerten
- **Scope:** `.github/workflows/char-06-inspect-hemp-plant.yml`, `tools/plant_factory/inspect_plant_blend.py` (ohne Roh-`.blend` ins Git zu committen!).
- **Quelle (Google Drive, NICHT ins Repo legen):** `https://drive.google.com/drive/folders/1oMDRlh3lT0jID0uW-rYg5fuGXAXGVZG_`
  - `Hemp Weed Cannabis Sativa.zip` (16,4 MB, File-ID `1kvoVZsbrScWqA7Tl3ecvf2hOjRSf89xw`) → enthält `hemp_bs.blend` (21,5 MB) + `84220 - LICENSE.html` (**CC0 1.0** bestätigt).
- **Ergebnis erster Run (`52008407158`, grün):**
  - 57.962 Dreiecke gesamt — davon sind **51.842 (89 %) nur das unnötige `Terrain`-Mesh**.
  - Einzelpflanzen sind sehr leicht: `HempBush1` / `HempBush2` / `tree` je **996 Dreiecke** (600 Vertices), `HempBush3` / `HempBush3.002` je **990 Dreiecke**, Blatt-Vorlagen **381–386 Dreiecke**.
  - Armature `HempAnimated` (83 Deform-Bones), Action `windAction` (166 F-Curves, aber `frame_start=0.0, frame_end=0.0` gemeldet).
  - 3 gepackte Blatt-Texturen (je **2000×2164 px**), 0 fehlende Dateien.
  - `plant_probe.glb` (noch *mit* `Terrain`): **813,8 KB**.
- **Nächster Schritt (bitte umsetzen):**
  1. `Terrain`, `Material_Preview_Dummy`, `Camera` und `Sun` beim Test-Export ausschließen.
  2. Nur **`HempBush1`** (inkl. `HempAnimated`) **ohne aggressives Decimate** auf dem Pflanzen-Mesh und mit gepackten Texturen in **1024 px** (Vergleich optional **512 px**) als sauberes Test-GLB exportieren. Zielkorridor für eine Hero-Pflanze im Growzelt: **~0,5–2 MB** bei voller Qualität.
  3. Kurz prüfen, warum `windAction` `frame_start=0.0, frame_end=0.0` liefert (NLA-Strip / Driver / Keyframe-Modifier?), und das Ergebnis im Markdown-Bericht festhalten.
- **Wichtig:** Keine 16–66 MB `.blend`-Dateien ins Git-Repo committen! Kein Umbau an `lib/` oder `android/`.

## `CHAR-07` · `P2` · `READY_FOR_QM` — Weitere 3D-Pflanzenmodelle (`sativa_plant_mods.blend`, `sativa_plant_fixed.blend`) per Blender-Action auswerten
- **Scope:** `.github/workflows/char-06-inspect-hemp-plant.yml`, `tools/plant_factory/inspect_plant_blend.py` (ohne Roh-`.blend` ins Git zu committen!).
- **Quellen (gleicher Google-Drive-Ordner `1oMDRlh3lT0jID0uW-rYg5fuGXAXGVZG_`):**
  - `sativa_plant_mods.blend` (33,1 MB, File-ID `1Rxvz6Gyy0cv1sQPjFz8S2qp1XZX_I0DT`)
  - `sativa_plant_fixed.blend` (65,9 MB, File-ID `1k-Q57k2zoNv4yE7zh9dvvJgf8PThefYI`)
- **Status / Umsetzung:** CHAR-06 wurde auf Wunsch zurückgestellt; keine weitere Optimierung der alten 150–600-KB-Probe. CHAR-07 lädt alle drei Quellen parallel und exportiert Qualitätsproben mit 1024-px-Texturen und Decimate 1.0. Erster Vergleichsrun [52012987151](https://github.com/MrLongNight/GrowCrafter_Academy/actions/runs/52012987151) ist grün; alle drei Reports/GLBs wurden heruntergeladen und geprüft:
  - `hemp_bs`: 13 Objekte / 10 Meshes, 30.390 eval. Vertices, 57.962 Dreiecke inkl. 51.842 Terrain; 83 Deform-Bones; GLB 1.868,4 KB; 2 Bilder, 6 Textur-Refs, 1 Animation. `windAction` zeigt 166 F-Curves, aber 0 Keyframe-Punkte und keine NLA-Tracks; das GLB enthält dennoch eine Animation. Vier Emitter-Objekte besitzen Partikelsysteme. Das `tree`-Mesh ist an `HempAnimated` geparentet und hat einen Armature-Modifier.
  - `sativa_plant_mods`: 9 Meshes, 6.672 eval. Vertices, 11.364 Dreiecke; keine Armature/Actions; 3 gepackte 4096²-Texturen; 1 fehlende externe Studio-Light-Datei (kein Materialbild); GLB 2.369,4 KB, 2 Bilder / 6 Textur-Refs / keine Animation. `stem.001` hat zwei Partikelsysteme und sieben Child-Objekte (Top-Meshes).
  - `sativa_plant_fixed`: 2 Meshes, 27.543 eval. Vertices, 40.780 Dreiecke; keine Armature/Actions; 6 gepackte 4096²-Materialtexturen; 1 fehlende externe Studio-Light-Datei; GLB 5.623,3 KB, 4 Bilder / 4 Textur-Refs / keine Animation.
  - Alle drei GLBs führen Base-Color- und Normal-Textur-Referenzen; bei den Blattmaterialien ist Alpha `BLEND`. Der aktuelle Export ist noch ein Vollmodellvergleich, keine finalen Hero-Pflanzen-GLBs.
  - Hero-Export korrigiert: Partikel-Instanzen werden über `EXT_mesh_gpu_instancing` als geteilte Mesh-Geometrie ausgegeben; Modifikatoren werden einmal auf der Blattvorlage angewendet. Run [52014175442](https://github.com/MrLongNight/GrowCrafter_Academy/actions/runs/52014175442) ist grün; alle drei Hero-GLBs geprüft:
    - `hemp_bs` / `HempBush1` + `HempAnimated`: **1.294,9 KB**, 3 Meshes, 2 Bilder / 2 Texturen, Alpha `BLEND`, 83 Skin-Joints, 1 Animation mit 249 Channels; 360 Blatt-Instanzen via GPU-Instancing. Liegt im Zielkorridor 0,5–2 MB.
    - `sativa_plant_mods` / `stem.001` inkl. Children: **2.403,6 KB**, 3 Meshes, 2 Bilder / 6 Textur-Refs, 850 Blatt-/Top-Instanzen via GPU-Instancing; kein Rig/keine Animation.
    - `sativa_plant_fixed` / `sativa_plant`: **3.921,6 KB**, 1 Mesh, 2 Bilder / 2 Textur-Refs; 39.304 Dreiecke, kein Rig/keine Animation.
  - Empfehlung für `flutter_scene` auf Android: **`hemp_bs` als Basis** – einziger Kandidat im 0,5–2-MB-Hero-Korridor mit 83-Bone-Rig, GLB-Animation und instanzierter Blattgeometrie. `sativa_plant_mods` ist die statische Alternative, aber größer und ohne Rig; `sativa_plant_fixed` ist am schwersten.
  - `windAction`-Ursache geklärt: 166 F-Curves, 0 Keyframe-Punkte, 0 Sampled Points, keine NLA-Tracks und 0 Driver. Die Kurven besitzen stattdessen `FNGENERATOR`-Modifier (Built-In Function); die Action ist prozedural/generatorbasiert. `frame_range=0–0` entsteht, weil keine Keyframe-Punkte den Bereich definieren. Der glTF-Exporter sampelt die Generator-Kurven trotzdem und erzeugt 249 Animations-Channels. Damit ist der Null-Frame-Bereich kein fehlender NLA-Strip und kein fehlender Driver.
  - Commits: `40a317995de9f2f90ea535d0849a713e1e2f593c`, `c5dc62241bbbc1aad9125a41fb85a9335883b48d`, `f4c354fbf1e6dacfa1fe0d81adea95326816a850`, `1ed46ab84e62d33bfba4041489199601360816b7`, `b41fb94f7506cfdfc811f344ca15e6c9c3875b94`, `2e634d879fb3b42f550daf2fcc701b8ba729360d`, `a54879bac3ab9cf9051f7d3746b2eace24f62238`, `4ff97ad80282043371ac1605c4984564a95dc487`, `ca7c771ddefe6d0377c68b0b684c04789b90627c`, `683694d529d4b8ac7ee67b4abfcf8dc65448970b`, `a2a6a5471cfc49207879aa7608f55a791723fe23`, `f999d807aa6ebd7f4ceb7091e0138fdbbd96e08b`. Abschließender Diagnose-Run [52014387815](https://github.com/MrLongNight/GrowCrafter_Academy/actions/runs/52014387815) grün; alle drei Reports/GLBs als Artefakte hochgeladen und geprüft. CHAR-07 ist für QM bereit.
- **Wichtige Einordnung:** Die technische Empfehlung `hemp_bs` ist nur eine Kandidaten-Empfehlung. Sie ist **keine visuelle Auswahl oder Freigabe**. Alle drei Modelle bleiben bis zur In-Game-Sichtprüfung Kandidaten.

## `CHAR-08` · `P1` · `IN_PROGRESS` — Bessere 3D-Charaktermodelle im Stil der 2D-Assets evaluieren
- **Ausgangslage:** Die bisherigen 3D-Charaktermodelle sollen durch optisch bessere Modelle ersetzt werden, deren Proportionen, Silhouette, Materialien, Farben und Comic-Anmutung zu den bestehenden 2D-Assets passen. Ein konkretes Modell wurde vom Nutzer ausdrücklich noch nicht ausgewählt.
- **Aufgabe:** Bestehende Charakterdarstellung als visuelle Referenz dokumentieren; geeignete Modellkandidaten recherchieren/prüfen und eine vergleichbare In-Game-Testdarstellung vorbereiten. Kandidaten nicht allein nach Polygonzahl oder technischer Qualität auswählen.
- **Zwischenstand (2026-12-28):** Visuelle Referenz aus `C01_character-male` und Renderer-Vorgaben dokumentiert; Quaternius Universal Base Characters und Modular Character Outfits - Fantasy als vorläufige CC0-Kandidaten recherchiert. Bestehendes Quaternius-Humanoid bleibt Baseline. Bewertungsraster und In-Game-Vergleichsablauf (Character Designer, 16:9 + 20:9) stehen in `docs/implementation/char/CHAR-08-model-evaluation.md`. Noch keine Kandidatenpakete technisch/visuell geprüft und kein Modell ausgewählt.
- **Bewertung:** Stiltreue zu 2D-Hintergründen, Silhouette/Lesbarkeit in typischer Spielgröße, Gesicht und Ausdruck, Kleidung/Modularität, Rig/Animation, Material-/Outline-Kompatibilität, Lizenz/Provenienz, Performance.
- **In-Game-QM:** Kandidaten in einer realen Spielszene vor den vorhandenen 2D-Szenenassets darstellen. 16:9 und 20:9 prüfen; Nutzer entscheidet anhand der tatsächlichen Spielansicht. Keine Blender-Preview als Ersatz.
- **Abgrenzung:** Bis zur Auswahl bleiben bestehende Charaktermodelle und Renderer unverändert. Kein bestimmtes GLB als gesetzt behandeln.

## `CHAR-09` · `P2` · `BLOCKED` — Ausgewähltes Charaktermodell in gemeinsame 3D-Rendering-Schicht migrieren
- **Abhängig von:** Nutzerfreigabe eines konkreten Charaktermodells aus CHAR-08 **und** Freigabe von `flutter_scene` durch DEV-05/DEV-06.
- **Aufgabe:** Erst nach beiden Freigaben ausgewähltes Modell, Rig, Animationen, modulare Kleidung und Interaktionszustände in die freigegebene gemeinsame 3D-Rendering-Schicht integrieren.
- **Wichtig:** Die 2D-Szenenhintergründe, Props und UI bleiben erhalten. Keine globale 2D-zu-3D-Migration.
- **Abnahme:** In-Game-Sichtprüfung in mehreren Szenen und Viewports; Animation, Skalierung, Occlusion, Beleuchtung, Performance und Lifecycle prüfen.

