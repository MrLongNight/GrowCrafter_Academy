# Lane `WORLD` — Szenen, Assets, 3D-Pflanzen & Charakter

> **Eine von genau drei Spezialisten-Lanes:** `ENGINE`, `WORLD`, `CONTENT`. Diese Lane bündelt bewusst `WORLD` + `ASSETS` + `CHAR`; daraus werden keine zusätzlichen parallelen Lanes gebildet. Es gilt **maximal 1 aktiver Task je Lane und maximal 3 aktive Tasks insgesamt**.
> **Scope:** `lib/game/**`, `lib/ui/game/**`, `tool/assets/**`, `tools/**`, `assets/shaders/**`, `game_assets/scenes/**`, `game_assets/runtime/scenes/**`, `game_assets/runtime/characters/**`, `game_assets/runtime/plants/**`, `.github/workflows/assets-build-hero-plant.yml`, `pubspec.yaml`, `test_screenshots/**`.
> **Lese-Quellen:** `docs/architecture/PLANT_3D_TIMELAPSE_SPEC.md`, `docs/implementation/char/CHAR-15-bestand.md`, `docs/implementation/char/CHAR-08-model-evaluation.md` (jeweils nur lesend).
> **CI:** `pre-commit.ci - push: error during ci config` ignorieren; maßgeblich ist `DEV · Build Pipeline`. Kaggle-Aufgaben verwenden zusätzlich `CHAR · Kaggle GPU Pipeline`.
> **Reihenfolge:** zuerst `REWORK`, dann laufende CI-Prüfungen zu `IN_PROGRESS`, danach höchster `OPEN`-Task mit kollisionsfreien Ziel-Dateien. `OPEN` ist Backlog, nicht automatisch ein gestarteter Parallel-Task. Die globale Grenze von 3 aktiven Tasks darf nicht überschritten werden.
> **Arbeitsregeln:** Direkt auf `main` per GitHub-Connector committen; keine PRs, kein lokales Git/Flutter/Rebase, keine Feature-/Asset-Löschungen ohne ausdrückliches Nutzer-`JA`. Bei UI-/Szenenänderungen passende CI-Tags setzen.

## 1. REWORK — Aufgaben fachlich neu abgrenzen

### `CHAR-10` · `P1` · `REWORK` — Persistenzprüfung statt doppelter Kleiderschrank-Implementierung
- **Bisheriger Auftrag:** neue `wardrobe_persistence.dart` samt Test anlegen und Touch-Steuerung/Persistenz kapseln.
- **Codeprüfung:** Bereits vorhanden sind `CharacterAppearanceProfile.toJson/fromJson`, `characterAppearanceProvider`, das Schreiben unter `player.appearance['modular']` und `session.scheduleSave()` in `lib/game/character/character_wardrobe_models.dart`. Touch-to-Walk ist in `lib/game/walker_character.dart` implementiert. Bewegungs-/Hotspottests liegen in `test/game/walker_and_world_stage_test.dart`; Designer-Tests in `test/ui/character_designer_screen_test.dart`.
- **Korrektur:** Keine zweite Persistenz-Abstraktion bauen. Den fehlenden End-to-End-Nachweis ergänzen: Outfit speichern, Spielstand sichern/laden und Auswahl nach Wiederherstellung verifizieren. Bereits vorhandene Touch-Steuerung nicht erneut implementieren.
- **Ziel-Dateien (neu/gezielt):** `test/game/character_appearance_persistence_test.dart` und nur falls nötig der vorhandene Save-/Provider-Testpfad; Produktionsprovider bleibt zunächst unverändert.

### `WORLD-17` · `P2` · `REWORK` — Tests für tatsächliche `SceneLayoutConfig`-Invarianten
- **Bisheriger Auftrag ist falsch:** Er fordert normierte Koordinaten, Hitbox-Größen, Hotspot-IDs und Walkline-Grenzen. Diese Felder existieren nicht im genannten Modell.
- **Codeprüfung:** `SceneLayoutSlot.x/y` und `SceneLayoutMovingTrack.startX/endX/y` sind Referenz-Pixelwerte. Slots besitzen `slotId`, `scale`, `spawnChance`, `pickMode`, `pool` und `stateChain`; Moving-Tracks besitzen Pixelgeschwindigkeit, Sprite-Abmessungen, Spawn-Intervalle und `maxActive`. Occlusion-Crops und `SceneLayoutRect` verwenden ebenfalls Pixelmaße.
- **Korrektur:** Tests und Parser-Validierung auf diese realen Felder begrenzen: positive Canvas-/Crop-Abmessungen, eindeutige Slot-/Crop-IDs, positive finite Skalierung, Spawn-Chance im zulässigen Bereich, konsistente Track-Intervalle/Größen/Geschwindigkeiten und gültige Pixel-Referenzen. Keine erfundenen Hotspot-/Walkline-Tests.
- **Ziel-Dateien:** `lib/game/scene_layout_config.dart`, `test/game/scene_layout_config_test.dart`; die bestehende Pixel-Koordinaten-Konvention bleibt erhalten.

### `WORLD-06B` · `P2` · `REWORK` — Custom-Shader tatsächlich in der 3D-Pflanze verwenden
- **Bisheriger Auftrag:** `.fmat`-Datei, statischer Validator und Build-Hook für das optionale Shader-Upgrade.
- **Bereits umgesetzt:** `assets/shaders/plant_comic.fmat`, Validator/Regressionstests unter `tool/assets/`, `hook/build.dart`, `hooks`-Dependency und Registrierung von `flutter_scene_generated/`.
- **Fehler-/CI-Verlauf:** DEV-Run #649 (`53067621036`) schlug fehl. Der Shader-Validator hatte einen fehlerhaften Variablen-Unpack; korrigiert in Commit `22138c45814d012c7de7db14900b720fb637ccef`. Run #650 (`53068114883`): Format, Analyze, Unit-/Widget-/UI-/Game-/App-Tests, Coverage, Asset-Tooling einschließlich Shader-Validator und App-Journey sind SUCCESS; `tool/check.dart` scheitert an der Root-Asset-Guardrail, World Scenes und nachgelagerte Schichten sind SKIPPED.
- **Aktueller CI-Blocker (01.01.2027):** DEV-Run #650 (`53068114883`, SHA `22138c45814d012c7de7db14900b720fb637ccef`) scheitert nach grünen Format-/Analyze-/Test-/Asset-Schritten an `tool/check.dart`: Das vorhandene Root-Verzeichnis `assets/` verletzt die Guardrail „all asset content under game_assets/ only“; darin liegt `assets/shaders/plant_comic.fmat`. Eine regelkonforme Verlagerung erfordert abgestimmte Pfad-/Build-Hook-Änderungen und ist kein sicherer Einzeldatei-Fix.
- **Offene fachliche Lücke:** `lib/game/plant_3d_tent_overlay.dart` lädt/zuweist `PlantComic` derzeit nicht. Der Renderer sammelt weiterhin `PhysicallyBasedMaterial` und setzt `baseColorFactor`; der neue Shader ist daher noch kein nachgewiesenes Laufzeit-Upgrade.
- **Korrektur / Abnahmekriterium:** Laufzeitmaterial im tatsächlichen Pflanzenrenderer laden und zuweisen, bestehende PBR-Fallbacks erhalten und einen Test/Validator ergänzen, der die Materialbindung nachweist. Erst nach Laufzeitintegration plus grünem DEV-Run `READY_FOR_QM`.
- **Ziel-Dateien:** `assets/shaders/plant_comic.fmat`, `lib/game/plant_3d_tent_overlay.dart`, passende Tests sowie `hook/build.dart`, `pubspec.yaml`, `tool/assets/*shader*`.

## 2. IN_PROGRESS — laufende Implementierung / externe Prüfung

### `CHAR-15I` · `P0` · `IN_PROGRESS` — TRELLIS.2-Parameter optimieren & zweiter Testlauf
- **Ziel-Datei:** `tools/character_factory/kaggle/trellis2_infer.py`.
- **Code-SHA:** `4b3a261d9a1e505921df2855c31ce27c0bcd9a80`.
- **Stand:** Qualitätsparameter wurden erhöht. Ein zweiter `CHAR · Kaggle GPU Pipeline`-Run für `game_assets/source/characters/c07_frau_dutt_bomberjacke/apose.jpg` ist noch nicht nachgewiesen; letzter dokumentierter Lauf ist `52791613073`.
- **Abnahme:** Zweiten Lauf ausführen, Artefakte/Report prüfen und Ergebnis gegen die vereinbarten Qualitätsmetriken bewerten. Parameter-Commit allein ist kein Abschluss.

## 3. OPEN — geordneter Backlog, noch nicht gestartet

### `CHAR-15F` · `P0` · `OPEN` — CPU-Gesichts-Cleanup und Frontalprojektion
- **Ziel-Dateien:** `.github/workflows/char-kaggle.yml`, `tools/character_factory/cleanup_and_compare.py` (additiver Modus), gezielte Tests.
- **Vorhandene Basis:** `cleanup_and_compare.py` implementiert bereits GLB-Cleanup, Decimation, UV-Rebake und ein 6-Panel-Vergleichsblatt für CHAR-15D. Der neue Modus `cleanup_and_face` ist darin noch nicht vorhanden.
- **Eingaben geprüft:** `game_assets/source/characters/test/apose.png` existiert (1500×2000 RGB laut Aufgabenstand); die Crop-Messung liegt bei x=660–840 und y=240–410. Das GLB stammt aus dem Artifact `char-15c-trellis2-output` (Run `52791613073`).
- **Umfang:** CPU-only, 0 s Kaggle-GPU; Gesichtsregion isolieren, kontrolliert glätten, frontal projizieren (`tex_size=2048`) und Vorher/Nachher-Artifact erzeugen. Bestehenden CHAR-15D-Standardlauf unverändert lassen.

### `CHAR-15H` · `P1` · `OPEN` — Batch-Manifest und Hash-Cache
- **Ziel-Dateien (neu):** `tools/character_factory/kaggle/batch_manifest.py`, `tools/character_factory/kaggle/test_batch_manifest.py`.
- **Umfang:** stabile `character_id`, reproduzierbarer Input-Hash-Cache-Key und deterministische Batch-Partitionierung; optionale T4-Slots 0/1 nur als Datenmodell vorbereiten.
- **Abhängigkeit:** isoliertes Modul kollisionsfrei entwickeln; Workflow-/Inference-Anbindung erst nach CHAR-15I und CHAR-15F.

### `CHAR-15G` · `P1` · `OPEN` — Gesichts-Blendshapes
- **Ziel-Dateien (neu):** `tools/character_factory/face_blendshapes.py`, `tools/character_factory/test_face_blendshapes.py`.
- **Umfang:** reproduzierbare Definitionen für Viseme A/E/I/O/U/M, Blinzeln, Lächeln und Brauen sowie GLB-Morph-Target-Export. Keine Änderung am produktiven Rig ohne separaten Integrationsnachweis.
- **Abhängigkeit:** Geometrie-/Exportvertrag mit CHAR-15F und CHAR-15H abstimmen; Workflow-Integration nach CHAR-15F.

## 4. BLOCKED — externe Freigabe oder Voraussetzung fehlt

### `CHAR-15E` · `P1` · `BLOCKED` — Rig und Animation
- **Voraussetzung:** ausdrückliches Nutzer-`JA` zu CHAR-15D. Bis dahin keine Umstellung des produktiven Charaktermodells.
- **Geplanter Umfang nach Freigabe:** `tools/character_factory/rig_image_to_3d_glb.py` und `lib/game/character/glb_character_model.dart`; Rig-/Clip-Vertrag, Textur-/Materialdarstellung und Lauf-/Interaktionsanimation nachweisen.

### `CHAR-15J` · `P2` · `BLOCKED` — Optionale A-Pose-Generierung via Nano Banana 3
- **Voraussetzung:** Gemini-API-Guthaben; letzter dokumentierter API-Fehler war HTTP 402 am 30.12.2026. Bis dahin geparkt, keine wiederholten kostenpflichtigen Versuche.

### `CHAR-11` · `P2` · `BLOCKED` — 2D-C01-Altlasten
- **Voraussetzung:** vollständige Referenzsuche und ausdrückliches Nutzer-`JA`. Keine Assets oder Features ohne Freigabe löschen.

## 5. READY_FOR_QM — Implementierung und CI-Nachweis vorhanden

### `WORLD-04` · `P1` · `READY_FOR_QM` — S04 Zelt-HUD/Tagebuch
- **Ziel-Dateien:** `lib/ui/game/grow_room_screen.dart`, `test/ui/game/grow_room_screen_test.dart`.
- **Code-SHA:** `5d0d4b99ded52faa4d96be3dbc76dcadabc35f87`.
- **DEV · Build Pipeline:** Run #613, ID `52987873271`, SUCCESS (31.12.2026).
- **Nachweis:** HUD-/Tagebuchhöhe auf 16:9 und 20:9 geprüft; Statuspanel bleibt im Viewport und die Zelt-/Pflanzenansicht wird nicht überdeckt. CI-Tags: `[ci:screenshots=s04_grow_room]` `[ci:viewport=phone_20_9]` `[ci:android=05_s04_grow_room]`.

## 6. REVIEW — Nutzerentscheidung erforderlich

### `CHAR-15D` · `P0` · `REVIEW` — Bereinigen und prüfen
- **Vorhanden:** `cleanup_and_compare.py`-Ergebnis (20,58 s CPU, 14.999 Tris, 1,29 MB) und 6-Panel-Vergleichsblatt.
- **Offener Befund:** Gesichts-Nahaufnahme zeigt dunkle Brauen/Augenhöhlen aus der Einzelansicht.
- **Nächster Schritt:** Nutzer-Ja/Nein zur vorliegenden visuellen Qualität abwarten. CHAR-15E bleibt davon abhängig.

## Backlog-Status und Konsistenz

- **OPEN:** 3 Tasks (`CHAR-15F`, `CHAR-15H`, `CHAR-15G`). Das frühere Ziel von mindestens 6 offenen Backlog-Tasks ist derzeit **nicht erfüllt**. Keine künstlichen Platzhalteraufgaben hinzufügen; erst nach fachlich bestätigter Ableitung aus dem MVP-Plan ergänzen.
- **REWORK:** 3 Tasks (`CHAR-10`, `WORLD-17`, `WORLD-06B`); ihre alten Anforderungen waren redundant, modellfremd bzw. ohne Laufzeitintegration.
- **IN_PROGRESS:** 1 Task (`CHAR-15I`).
- **BLOCKED:** 3 Tasks (`CHAR-15E`, `CHAR-15J`, `CHAR-11`).
- **READY_FOR_QM:** 1 Task (`WORLD-04`).
- **REVIEW:** 1 Task (`CHAR-15D`).
- Die drei globalen Lanes bleiben unverändert `ENGINE` / `WORLD` / `CONTENT`; diese Datei ist nur die zusammengeführte WORLD-/ASSETS-/CHAR-Lane.