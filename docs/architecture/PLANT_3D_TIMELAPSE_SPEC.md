# 3D-Pflanzen- & Timelapse-Architektur (`flutter_scene` 0.25.1)

> Kanonische Referenz für `ASSETS-05`, `GAME-12`, `WORLD-06`, `DEV-05` und `WORLD-12`.
> Erstellt auf Basis der lokalen Blender-Analyse der 3 Drive-Quellen, des visuellen Growzelt-Vergleichs (2D-Topf vs. 3D-Topf) und der offiziellen `flutter_scene` 0.25.x Entwickler-Dokumentation.

---

## 1. Verbindliche Architektur-Entscheidungen

1. **2D-Shop-Töpfe + 3D-Pflanze (Hybrid, kein fest eingebauter Topf im GLB):**
   - Die 43 vorhandenen 2D-Comic-Gefäße (`game_assets/sprites/equipment/{soil,ls,sl,hr,ha}_*` inkl. trocken/normal/nass+Untersetzer) bleiben erhalten und werden im Growzelt weiterverwendet.
   - Die 3D-Pflanze endet sauber am Stammfuß auf `Z = 0.0` (ohne Topf-Mesh), damit sie per Kontakt-Schatten direkt in jeder 2D-Topf-Erde steht und jederzeit für 360°-Lupen-Ansichten oder spätere 3D-Töpfe wiederverwendet werden kann.
2. **Stufenlose Parameter (`0.0 → 1.0`) statt starrer Stufen-Modelle:**
   - Zielbild ist ein flüssiger **Echtzeit-Zeitraffer (Timelapse)** bei extremer Spielbeschleunigung — vom Samen oder Steckling bis zur erntereifen Pflanze.
   - Alle Wachstums-, Reife-, Sorten- und Symptomwerte laufen stufenlos von `0.0` bis `1.0`, sodass neue Wachstumsphasen, Krankheiten, Schädlinge oder Trainingstechniken jederzeit ohne Umbau des Grundsystems ergänzt werden können.
3. **Comic-Harmonisierung am Pflanzen-Material:**
   - Die 3D-Pflanze wird optisch leicht an das 2D-Comic-Growzelt angepasst (frischeres Grün, klarer Kontrast, dezente Kantenbetonung), statt kühl-fotorealistisch gegen die Comic-Wände herauszustechen.

---

## 2. Blender-Plant-Factory (`ASSETS-05` · `tools/plant_factory/build_hero_plant.py`)

Ein reproduzierbares Blender-Skript + GitHub-Actions-Workflow (Analogie zu `.github/workflows/char-07-compare-plant-sources.yml`, Blender 4.2.x) erzeugt **ein kombiniertes Hero-Master-Asset** statt 3 roher Einzeldateien:

### Quellen (Google Drive IDs)
- **`sativa_plant_mods.blend`** (`1Rxvz6Gyy0cv1sQPjFz8S2qp1XZX_I0DT`) — Modulare Hauptbasis:
  - `stem.001` (Hauptstamm), instanziierte 40-Dreieck-Fächerblätter (`leaf`, ausgedünnt auf ~200–240 Blätter → ~8–10k Tris) und 6 einzeln abgetrennte 3D-Buds (`top.003`, `top.006`–`top.010`, zusammen ~4–5k Tris).
  - Einheitlicher UV-Atlas (`sativa_plant_color/normal/roughness.png`) auf `1024×1024` herunterskaliert, Alpha `MASK` (`alphaCutoff = 0.5`), Comic-Farbabstimmung (Saturation `~1.24`, Value `~1.18`, Contrast `+0.16`).
  - **Lizenz-Hinweis:** Für `sativa_plant_mods.blend` vor Store-Release kommerzielle Quelle/Lizenz in `game_assets/runtime/plants/LICENSE.txt` dokumentieren (`hemp_bs.blend` ist bereits als CC0 1.0 bestätigt).
- **`hemp_bs.blend`** (`1kvoVZsbrScWqA7Tl3ecvf2hOjRSf89xw`, CC0 1.0):
  - Vorlage für die aufrechte gesunde Blattstellung (statt durchhängender Ruhepose) sowie das phasenverschobene Sinus-Wind-Prinzip.
- **Prozedural in Blender ergänzt:**
  - `stage_seedling` (~220 Tris: Keimstängel, 2 Keimblätter, erstes kleines Blattpaar).
  - `cutting_base` (~180 Tris: kurzer Stecklings-Stängel mit 2 kleinen Blattpaaren, ohne Keimblätter).

### Rig, Morph Targets & Vertex-Attribute
- **16-Bone-Skelett (statt 83 Bones aus `hemp_bs`):**
  - `Root` → `Stem_0`, `Stem_1`, `Stem_2`, `Stem_3` → `Branch_1..6` → `BudSocket_1..6`.
- **3 Morph Targets (Shape Keys — nativ in `flutter_scene` 0.25 unterstützt):**
  - `droop`: schlaff herabhängende Blätter (`PlantSymptom.droopy`).
  - `taco_curl`: nach oben eingerollte Blattränder (`PlantSymptom.curledUp` / Hitzestress).
  - `bud_swell`: kompakte vs. voll angeschwollene Blütenkelche (`budMaturity` / `yieldFactor`).
- **Vertex-Color-Kanal (`Col`):**
  - `R` = normalisierte Höhe (`0.0` unten am Stamm → `1.0` Krone, für `yellowLowerLeaves` & Herbst-Fade).
  - `G` = Wind-Flexibilität (`0.0` Stammbasis → `1.0` Blattspitzen).
  - `B` = Zonen-ID (`0.0` Stängel, `0.5` Fächerblatt, `1.0` Bud/Blüte).
- **Automatisch erzeugte 512×512 Maske (`plant_symptom_mask.png`):**
  - `R` = Blattspitzen & -ränder (`crispyTips`), `G` = Blattfläche/Interveinal (`yellowLowerLeaves`, künftig CalMag/pH), `B` = Blüten/Pistillen (Reife-Farbwechsel weiß → bernstein, Mehltau-Fokus).

### 3 gebackene glTF-Animations-Clips (für `AnimationPlayer`-Blending)
1. **`grow_cycle` (durchgehende Timelapse-Timeline `0.0 → 1.0`):**
   - `0.00–0.12`: Samen bricht durch die Erde, Keimstängel richtet sich auf, Keimblätter klappen auf (`stage_seedling` aktiv).
   - `0.12–0.55`: Nodie-für-Nodie-Ausfaltung der unteren bis oberen Blatt-Etagen & Seitentriebe, Internodien-Streckung (bei `originMode == cutting` werden Keimblätter per `KHR_node_visibility` ausgeblendet, `cutting_base` eingeblendet und `grow_cycle` startet bei `0.18`).
   - `0.55–0.90`: Blüte-Stretch + `BudSocket_1..6` fahren stufenlos von `0.0` auf `1.0` aus (`bud_swell`), obere Äste neigen sich unter dem Blütengewicht minimal realistischer.
   - `0.90–1.00`: Vollreife, maximale Bud-Dichte.
2. **`circadian_breath` (Tag/Nacht-„Atmen“):**
   - Zyklisches Heben der Blätter zum Licht („Praying“) und sanftes Absenken in der Dunkelphase („Sleeping“). Wird per `AnimationPlayer`-Weight synchron zum Zelt-Lichtzyklus über `grow_cycle` gemischt — sorgt bei hoher Zeitbeschleunigung für authentisches Timelapse-Leben.
3. **`wind_sway` (Umluft-Loop):**
   - Nahtloser Sinus-Wind-Loop über `Stem`/`Branch`-Bones; Geschwindigkeit & Gewicht folgen der realen Zelt-Umluft (`airExchangeEffectiveness`).

### Ziel-Budget & Ablage
- `game_assets/runtime/plants/hero_cannabis_v1.glb` (**≤ 1,8 MB**, ~14–18k Tris, 1–2 Draw Calls)
- `game_assets/runtime/plants/plant_symptom_mask.png` (512×512 PNG)
- `game_assets/runtime/plants/LICENSE.txt`

---

## 3. Simulations-Brücke (`GAME-12` · `lib/core/sim/plant/plant_visual_params.dart`)

Deterministische, reine Dart-Schicht ohne Flutter-UI-Abhängigkeit, die `(PlantState, TentClimate, StrainDef, List<DiagnosisFinding>)` in stufenlose Rendering-Parameter übersetzt:

- **Wachstum & Herkunft:** `growthProgress (0..1)`, `budMaturity (0..1)`, `originMode (seed | cutting)` (Default `seed`, kompatibel mit bestehenden Saves).
- **Genetik & Proportionen:** `heightScale`, `widthScale`, `budScale` (aus `StrainDef.heightFactor`, `yieldFactor`, `phenotype`), `strainTintRgb`, `purpleFade (0..1)` (z. B. `night_market` / kühle Nachtphasen), `autumnFade (0..1)` (Spätblüte/`ripe`).
- **Animationen:** `circadianPhase (0..1)` (aus Simulations-Tageszeit/Lichtstatus), `circadianWeight (0..1)`, `windSpeed`, `windWeight`.
- **Stufenlose Symptom-Intensitäten (`0.0..1.0` statt nur binär):**
  - `droopy`, `yellowLowerLeaves`, `crispyTips`, `curledUp`, `whiteFuzz` (kontinuierlich aus `moisture`, `nutrients`, `temperatureCelsius`, `relativeHumidityPercent`, `airExchangeEffectiveness` & `DiagnosisFinding` berechnet, damit frühe Warnzeichen sichtbar werden).
  - Erweiterbare `Map<String, double> extraSymptoms` für künftige Faktoren aus `docs/architecture/SIM_PARAMS_REFERENCE.md` Teil 2.4/2.5 (CalMag, pH-Lockout, Budrot, Schädlinge).
- **2D-Topf-Synchronisation:** `potMoistureState (dry | normal | wet)` zur automatischen Umschaltung der vorhandenen 2D-Equipment-Frames.

---

## 4. `flutter_scene` 0.25.1 Integration (`WORLD-06` & `DEV-05`)

- **Paketversion:** `flutter_scene: ^0.25.1` (Mindestversion Flutter `3.47.6`, kompatibel mit Android Impeller + Flutter GPU + WebGL2). Optional/empfohlen: Build-Hook (`hook/build.dart`) für vorkompilierte `.fsceneb` & ETC1S/KTX2-Texturen sowie `dart run flutter_scene:skills` als Referenz.
- **Custom-Material (`game_assets/shaders/plant_comic.fmat`):**
  - Nutzt `loadFmatMaterial` + typisierte `parameters.setFloat(...)` für Comic-Farbstufen, Kantenkontrast, Sorten-Tint, Reife-/Herbst-Fade, `yellow_lower` (via Vertex-Color `R`), `crispy_tips` (via Maske `R`), `white_fuzz` (prozedurales Rauschen + Maske `B`) und optionales `Vertex()`-Blattspitzen-Flattern.
- **Growzelt-Compositing (`lib/game/tent_interior_stage.dart`):**
  - `SceneView` ist kein `PlatformView`, sondern rendert direkt in den Flutter-Canvas: `2D-Zelt` → `2D-Shop-Töpfe (dry/normal/wet)` + Kontakt-Schatten → `3D-Pflanzen (1–3 Slots)` → `HUD / Zelt-Tür-Overlay`.
  - Sauberer **Headless-Test-Fallback** unter `flutter test` (kein GPU-Context in Widget-Tests).

---

## 5. Geplante Ausbaustufen (ohne Umbau des Grundsystems)

1. **`WORLD-12` (360°-Pflanzen-Inspektor / Lupe):** Beim Antippen einer Pflanze öffnet sich eine Zoom-Ansicht mit `OrbitCameraController` und Raycast-Picking auf Blätter/Buds (Diagnose & Trichom-/Ernte-Check).
2. **Erweiterte Pathogene & Training (v1.1+):** Weitere Einträge in `extraSymptoms` (CalMag-Rostflecken, Budrot, Spinnmilben) + LST-Astwinkel/Lollipopping über das Bone-Rig; bei Bedarf später prozedurales Nodie-für-Nodie-Wachstum über `TubeGeometry` + `InstancedMesh` mit exakt denselben 40-Tri-Blatt- und 3D-Bud-Bausteinen.
