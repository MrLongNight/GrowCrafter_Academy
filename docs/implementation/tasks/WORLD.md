# Lane `WORLD` — Szenen, Assets, 3D-Pflanzen & Charakter

> Vereint `WORLD` + `ASSETS` + `CHAR`. **Scope:** `lib/game/**`, `lib/ui/game/**`, `tool/assets/**`, `tools/**`, `assets/shaders/**`, `game_assets/scenes/**`, `game_assets/runtime/scenes/**`, `game_assets/runtime/characters/**`, `game_assets/runtime/plants/**`, `.github/workflows/assets-build-hero-plant.yml`, `pubspec.yaml`, `test_screenshots/**`. **Lese-Quelle:** `docs/architecture/PLANT_3D_TIMELAPSE_SPEC.md` (explizit freigegeben).
> **Hinweis:** `pre-commit.ci - push: error during ci config` ignorieren (keine `.pre-commit-config.yaml`) — maßgeblich ist nur `DEV · Build Pipeline`.
> **10-Min.-Takt & Entblockungs-Regel (1 Task/Lauf):** Alle referenzierten `docs/**` sind zum **Lesen** freigegeben. Pro Lauf **genau einen** Task direkt per GitHub-Connector auf `main` umsetzen (1 bis wenige Einzeldatei-Commits `[<TASK-ID>]`, kein lokales Git/Flutter/Rebase nötig; `pre-commit.ci` ignorieren). Läuft `DEV · Build Pipeline` für einen vorigen Task noch, direkt nächsten `OPEN`-Task mit anderen Ziel-Dateien starten; bei echtem Blocker max. 1 Bullet (`BLOCKED`) und sofort nächsten `OPEN`-Task wählen.

## `WORLD-13` · `P0` · `OPEN` — Szenen-Verdrahtung S03: Tür zum Schlafzimmer (S04) + Balkontür (S07)
- BLOCKED: Die geforderte Türpositionierung kann ohne visuelle Prüfung von `S03_wohnzimmer/cleanplate_full.webp` nicht belastbar festgelegt werden; der Connector liefert dafür hier keinen Bildinhalt.
- **Ziel-Dateien:** `lib/ui/game/world_stage_screen.dart`, `lib/game/walker_character.dart`, `test/game/walker_and_world_stage_test.dart`
- S03 braucht sichtbare, funktionierende Tür → S04 (Grow-Raum) und Balkontür → S07; Positionen gegen echtes `S03.../cleanplate_full.webp` prüfen (Badges sichtbar). S04 nur über S03, S07 nur über S03 (kein eigenes Gebäude). `[ci:screenshots=s03_wohnzimmer]`

## `WORLD-14` · `P0` · `IN_PROGRESS` — Stadtkarte: Pins korrekt, keine gesperrten Szenen, kein 7-Icon-Menü
- BLOCKED: Die im Task verbindlich referenzierte `docs/qm-draft-world13-15.patch` ist auf `main` nicht vorhanden (GitHub Contents API: 404); der darin dokumentierte Soll-/Test-Fix kann deshalb nicht geprüft werden.
- Code-SHA: `1658b15721c946e543557d01a873e2efb3621c58`
- **Ziel-Dateien:** `lib/ui/game/city_map_screen.dart`, `lib/app/my_app.dart`, `test/ui/game/city_map_screen_test.dart`, `test/widget_test.dart`, `test/app/my_app_navigation_test.dart`
- Pins an `city_master.webp` kalibrieren (Stadtpark oben links im Park), S07-Pin entfernen, gesperrte Szenen ausblenden, Aktions-Toolbar entfernen (Funktionen über Welt-HUD). Referenz-Entwurf: [`qm-draft-world13-15.patch`](../qm-draft-world13-15.patch) (dort nur 1 Test offen: `my_app_navigation_test` „wires default warehouse job…“ — Ursache sauber lösen, Test nicht abschwächen). `[ci:screenshots=city_map]`

## `WORLD-15` · `P0` · `IN_PROGRESS` — S04 Grow-Raum: echte Szene statt Code-Zelt, Tagebuch-Panel prüfen
- Code-SHA: `b20ae5a59a17628d81d675c0efdff0e5ececc5aa`
- **Ziel-Dateien:** `lib/game/tent_interior_stage.dart`, `lib/ui/game/grow_room_screen.dart`, `test/ui/game/grow_room_screen_test.dart`
- `TentInteriorStage` nutzt `S04.../cleanplate_full.webp` / `tent_interior_cleanplate_full.webp` statt `_TentRoomPainter` (nur Fallback). Platzhalter-Panel „Grow-Tagebuch“ im `GrowRoomScreen` entfernen oder mit echten Verlaufsdaten füllen (`WORLD-04`). 3D-Pflanzen sichtbar sobald gepflanzt. `[ci:screenshots=s04_grow_room]`

## `WORLD-01` · `P0` · `OPEN` — S02 Seedshop (separates Gebäude, 3 Subszenen)
- BLOCKED: Für die geforderten Ansichten „Mutterpflanzenraum von außen“ und „Mutterpflanzenraum innen“ ist in den geprüften S02-Quellen kein freigegebenes eigenständiges Raum-Cleanplate nachgewiesen; vorhandene Mutterpflanzen-Sprites allein belegen keine passende Raumansicht.
- **Ziel-Dateien:** `lib/ui/shop/dmi_seedshop_screen.dart`, `lib/game/seedshop_scene_stage.dart`, `test/ui/shop/seedshop_screen_test.dart`
- Seedshop als **separates Gebäude** (kein Hinterzimmer im Growshop) mit **3 Subszenen**: (1) Tresen, (2) Blick Mutterpflanzenraum von außen, (3) Mutterpflanzenraum innen; Übergänge, Hotspots & 16:9/20:9-Screenshots aufsetzen (`[ci:screenshots=s02_seedshop]`, `[ci:android=03_s02_seedshop]`).

## `WORLD-12` · `P1` · `READY_FOR_QM` — 360°-Pflanzen-Inspektor (Lupe) für Diagnose & Ernte-Check
- Code-SHA: `62fef55ab8958678e32114be146c6c74a2d04ed8`
- DEV · Build Pipeline: Run #514 / Run-ID `52920012362` SUCCESS (Push-Run für den exakten Code-SHA)
- Commits: `de2c193a6e718782f065692d3a48826fe6b820b8`, `9d3eaf87b048bf2ad35bdbee34e9f734d42f354b`, `2ebcf22f9fcb849cf5532523bede38e65d137e02`, `4b9b05a35ddec0e35cc292c18c5b02cca57f4daf`, `fabcad9ceefbcb4ffa44e91aa1deb4a16a5ce905`, `e337cc6f11a756f6de9d2bba1b84f75ffec90861`
- **Ziel-Dateien:** `lib/game/plant_3d_inspector_modal.dart`, `test/game/plant_3d_inspector_modal_test.dart`
- Beim Antippen einer Pflanze im Growzelt öffnet sich eine Zoom-Ansicht der gewählten 3D-Pflanze mit `OrbitCameraController` (360° drehbar) und Raycast-Picking auf Blätter/Buds (mit Headless-Fallback für Tests). Widget-Test + `[ci:screenshots=s04_grow_room_open]`.

## `WORLD-03` · `P1` · `OPEN` — `S10` Entsorgung anbinden
- BLOCKED: Die im Task benannten Dateien `lib/ui/game/disposal_screen.dart` und `test/ui/game/disposal_screen_test.dart` fehlen auf `main`; auch `docs/implementation/tasks/GAME.md` (Referenz für `GAME-09`) ist nicht vorhanden. Vor einer belastbaren Integration muss der tatsächliche GAME-09-Vertrag identifiziert werden.
- **Ziel-Dateien:** `lib/ui/game/disposal_screen.dart`, `test/ui/game/disposal_screen_test.dart`
- Layout, Freigabe-Flag und Entsorgungs-Flow (`GAME-09`) mit Widget-Test + `[ci:screenshots=s10_entsorgung]`.

## `ASSETS-06` · `P1` · `IN_PROGRESS` — Grafik-Lückenliste
- Code-/Dokumentations-SHA: `868383c2d6680f3e6485e82c50b448a11c3f0ec1`
- **Ziel-Dateien:** `docs/implementation/assets/ASSET_GAPS.md`
- Fehlende Grafiken über S01–S10 und Charaktere getrennt nach 1.0 vs. v1.1+ erfasst; offene Detail-QA und Asset-Lieferungen bleiben als solche gekennzeichnet.

## `CHAR-10` · `P1` · `OPEN` — Touch-Steuerung & persistenter Kleiderschrank
- BLOCKED: Beide verbindlichen Ziel-Dateien (`lib/game/character/wardrobe_persistence.dart`, `test/game/character/wardrobe_persistence_test.dart`) fehlen auf `main` (GitHub Contents API: 404); eine Implementierung ohne vorhandenen Touch-/Outfit-Vertrag wäre spekulativ.
- **Ziel-Dateien:** `lib/game/character/wardrobe_persistence.dart`, `test/game/character/wardrobe_persistence_test.dart`
- Lücken bei Laufwegen und Outfit-Persistenz schließen (`[ci:screenshots=s03_wohnzimmer]`).

## `WORLD-04` · `P1` · `OPEN` — S04 Zelt-HUD/Tagebuch
- **Ziel-Dateien:** `lib/ui/game/grow_room_screen.dart`, `test/ui/game/grow_room_screen_test.dart` *(nach `WORLD-15`)*
- HUD-/Tagebuchhöhe auf 16:9 & 20:9 prüfen (`[ci:screenshots=s04_grow_room]` `[ci:viewport=phone_20_9]` `[ci:android=05_s04_grow_room]`).

## `WORLD-10` · `P2` · `READY_FOR_QM` — Hotspot-/Viewport-Durchgang aller 1.0-Szenen
- Code-SHA: `66006e61b35aebf285a604f4655e28d58f357e5b`
- DEV · Build Pipeline: Run #517 / Run-ID `52926926267` SUCCESS (Push-Run für den exakten Code-SHA).
- **Ziel-Dateien:** `test/ui/game/scene_hotspots_accessibility_test.dart`
- Automatisierter Check: Mindest-Hitfläche ≥ 48 dp in Phone-Portrait, Phone-Landscape und Tablet-Landscape sowie Button-Semantics/Label; `[ci:viewport=all]`.

## `WORLD-06B` · `P2` · `OPEN` — Optionales Custom-`.fmat`-Shader-Upgrade für 3D-Pflanzen
- **Ziel-Dateien:** `assets/shaders/plant_comic.fmat`, `tool/assets/*shader*`
- Optionales Upgrade auf `plant_comic.fmat` mit `plant_symptom_mask.webp` + Vertex-Color `Col` (Blattspitzen-Verbrennung, Mehltau-Rauschen, Herbst-Fade) und `.fsceneb`-Build-Hook.

## `CHAR` — Ausgelagert nach [`CHAR.md`](CHAR.md)
- 3D-Charakter-Pipeline: `CHAR-15I` **IN_PROGRESS** (Code-SHA `4b3a261d9a1e505921df2855c31ce27c0bcd9a80`); `CHAR-15F`, `CHAR-15G`, `CHAR-15H` offen in [`docs/implementation/tasks/CHAR.md`](CHAR.md).
- BLOCKED: `CHAR-15F` — die Frontalprojektion muss anhand des echten `apose.png` pixelgenau auf die Gesichtsregion kalibriert werden; der GitHub-Datei-Connector liefert für das binäre PNG hier keinen visuellen Bildinhalt, daher wäre eine unüberprüfte UV-/Crop-Zuordnung spekulativ.

## `CHAR-11` · `P2` · `BLOCKED` — 2D-C01-Altlasten entfernen
- Erst nach Referenzsuche + Nutzer-`JA`.
