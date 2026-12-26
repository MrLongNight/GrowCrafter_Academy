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

## `CHAR-07` · `P2` · `IN_PROGRESS` — Weitere 3D-Pflanzenmodelle (`sativa_plant_mods.blend`, `sativa_plant_fixed.blend`) per Blender-Action auswerten
- **Scope:** `.github/workflows/char-06-inspect-hemp-plant.yml`, `tools/plant_factory/inspect_plant_blend.py` (ohne Roh-`.blend` ins Git zu committen!).
- **Quellen (gleicher Google-Drive-Ordner `1oMDRlh3lT0jID0uW-rYg5fuGXAXGVZG_`):**
  - `sativa_plant_mods.blend` (33,1 MB, File-ID `1Rxvz6Gyy0cv1sQPjFz8S2qp1XZX_I0DT`)
  - `sativa_plant_fixed.blend` (65,9 MB, File-ID `1k-Q57k2zoNv4yE7zh9dvvJgf8PThefYI`)
- **Status / Umsetzung:** CHAR-06 wurde auf Wunsch zurückgestellt; keine weitere Optimierung der alten 150–600-KB-Probe. CHAR-07 lädt alle drei Quellen parallel und exportiert Qualitätsproben mit 1024-px-Texturen und Decimate 1.0. Erster Vergleichsrun [52012987151](https://github.com/MrLongNight/GrowCrafter_Academy/actions/runs/52012987151) ist grün; alle drei Reports/GLBs wurden heruntergeladen und geprüft:
  - `hemp_bs`: 13 Objekte / 10 Meshes, 30.390 eval. Vertices, 57.962 Dreiecke inkl. 51.842 Terrain; 83 Deform-Bones; GLB 1.868,4 KB; 2 Bilder, 6 Textur-Refs, 1 Animation. `windAction` zeigt 166 F-Curves, aber 0 Keyframe-Punkte und keine NLA-Tracks; das GLB enthält dennoch eine Animation. Vier Emitter-Objekte besitzen Partikelsysteme. Das `tree`-Mesh ist an `HempAnimated` geparentet und hat einen Armature-Modifier.
  - `sativa_plant_mods`: 9 Meshes, 6.672 eval. Vertices, 11.364 Dreiecke; keine Armature/Actions; 3 gepackte 4096²-Texturen; 1 fehlende externe Studio-Light-Datei (kein Materialbild); GLB 2.369,4 KB, 2 Bilder / 6 Textur-Refs / keine Animation. `stem.001` hat zwei Partikelsysteme und sieben Child-Objekte (Top-Meshes).
  - `sativa_plant_fixed`: 2 Meshes, 27.543 eval. Vertices, 40.780 Dreiecke; keine Armature/Actions; 6 gepackte 4096²-Materialtexturen; 1 fehlende externe Studio-Light-Datei; GLB 5.623,3 KB, 4 Bilder / 4 Textur-Refs / keine Animation.
  - Alle drei GLBs führen Base-Color- und Normal-Textur-Referenzen; bei den Blattmaterialien ist Alpha `BLEND`. Der aktuelle Export ist noch ein Vollmodellvergleich, keine finalen Hero-Pflanzen-GLBs.
  - Exporter erweitert: Hero-Objektfilter schließt jetzt rekursiv Children sowie Parent-/Armature-Abhängigkeiten ein; Partikelsysteme und Action-Layer/Strips werden zusätzlich protokolliert.
  - Commit-Basis: `40a317995de9f2f90ea535d0849a713e1e2f593c`; Folgeänderungen `c5dc62241bbbc1aad9125a41fb85a9335883b48d`, `f4c354fbf1e6dacfa1fe0d81adea95326816a850`, `1ed46ab84e62d33bfba4041489199601360816b7`. Hero-Probe-Run #4: [52013387586](https://github.com/MrLongNight/GrowCrafter_Academy/actions/runs/52013387586), wartet auf Runner.
  - Vorläufige Empfehlung: `sativa_plant_mods` als leichteste geometrische Basis ohne Terrain; `hemp_bs` bleibt interessant wegen vorhandenem Rig/Animation, aber Partikel-Foliage und Action-Kurven müssen vor einer Freigabe geklärt werden. `sativa_plant_fixed` ist für Android in der aktuellen Vollmodellform die schwerste Option.
- **Aufgabe:** Dieselbe Blender-Action (erweitert um direkte `.blend`-Drive-IDs neben `.zip`, `unzip` für `.blend` überspringen) auf beide Dateien laufen lassen und im Markdown-/JSON-Bericht direkt mit `hemp_bs.blend` vergleichen:
  1. Objekte, Vertices/Dreiecke pro Objekt & gesamt (mit/ohne Terrain/Dummies).
  2. Materialien, Shader-Nodes, eingebettete/externe Texturen & Auflösungen.
  3. Rig/Armature, Shape-Keys, Modifier und eingebettete Animationen (inkl. realer Frame-Range).
  4. Qualitäts-Test-GLB der Einzelpflanze (kein aggressives Decimate, **1024 px** Texturen; optional 512 px zum Vergleich) → reale Dateigröße vs. **~0,5–2 MB** für eine Hero-Pflanze.
  5. Kurze Empfehlung, welche der 3 Quellen (`hemp_bs`, `sativa_plant_mods`, `sativa_plant_fixed`) sich als Basis für `flutter_scene` auf Android am besten eignet.
- **Wichtig:** Keine Roh-`.blend`-Dateien ins Repo committen! Kein Umbau an `lib/` oder `android/`.



