# Lane `WORLD` — Szenen, Assets, 3D-Pflanzen & Charakter

> Vereint `WORLD` + `ASSETS` + `CHAR`. **Scope:** `lib/game/**`, `lib/ui/game/**`, `tool/assets/**`, `tools/**`, `assets/shaders/**`, `game_assets/scenes/**`, `game_assets/runtime/scenes/**`, `game_assets/runtime/characters/**`, `game_assets/runtime/plants/**`, `.github/workflows/assets-build-hero-plant.yml`, `pubspec.yaml`, `test_screenshots/**`. **Lese-Quelle:** `docs/architecture/PLANT_3D_TIMELAPSE_SPEC.md` (explizit freigegeben).
> **Hinweis:** `pre-commit.ci - push: error during ci config` ignorieren (keine `.pre-commit-config.yaml`) — maßgeblich ist nur `DEV · Build Pipeline`.
> **Batch- & Entblockungs-Regel:** Alle in dieser Lane referenzierten Docs/Specs unter `docs/` sind ausdrücklich zum **Lesen** freigegeben. Pro Stundenlauf **möglichst mehrere unabhängige `OPEN`-Tasks** abarbeiten — ist ein Task blockiert, Blocker in 1 Bullet dokumentieren und **sofort mit dem nächsten unblockierten `OPEN`-Task fortfahren** (nie den Lauf still beenden).

## `ASSETS-08` · `P0` · `IN_PROGRESS` — Generische Szenen-Pipeline & Renderer für S01–S10 (kein manuelles Nachfummeln!)
- **Schritte 1–3 erledigt** (`1f733766`–`f6b568a2` + S01-Layout `wall_chalkboard`/`wall_order_terminal` + `resolveVisibleSpriteBox` in S02).
- **Noch offen (Schritt 4):** `tool/assets/import_scene_documents.py` + `scene_action.py` — Drive-Schema-2.0-Manifest übernehmen, `cell:`→`asset:` bei `mode: trans` abfangen, Warnung bei überlappenden `l2_dynamic`-Slots.
- Abnahme nach Code-Push: `[ci:screenshots=s01_growshop,s02_seedshop]` grün.
- **Ausführungsblocker:** Diese Session hat keinen lokalen Git-Checkout bzw. keine Shell für `git pull --rebase`; der GitHub-Connector kann Dateien lesen und direkt per Contents-API committen, erfüllt aber den vorgeschriebenen Rebase-vor-Push-Ablauf nicht. Der aktuelle `main`-HEAD `3762839e6dcf7e0d9027173e744140b63e3ad896` ist ein reiner Dokumentations-Commit; dafür existiert kein Push-Workflow-Lauf. Die in `scene_action.py` und den Regressionstests sichtbaren `mode: trans`-Konvertierungen und `l2_dynamic`-Überlappungswarnungen können daher hier nicht als ausgeführter DEV-Nachweis bestätigt werden. **Nächster Schritt:** Repository in einer Git-fähigen Umgebung auf `main` öffnen, `git pull --rebase` ausführen, den ASSETS-08-Stand samt Importer-/Action-Regressionstests verifizieren und nur belegte Restlücken direkt auf `main` committen; anschließend `DEV · Build Pipeline` für den resultierenden Code-SHA prüfen.

## `WORLD-13` · `P0` · `OPEN` — Szenen-Verdrahtung S03: Tür zum Schlafzimmer (S04) + Balkontür (S07)
- S03 braucht sichtbare, funktionierende Tür → S04 (Grow-Raum) und Balkontür → S07; Positionen gegen echtes `S03.../cleanplate_full.webp` prüfen (ggf. Tür-Asset/Layout via Szenen-Pipeline). S04 nur über S03, S07 nur über S03 (kein eigenes Gebäude). `[ci:screenshots=s03_wohnzimmer]`

## `WORLD-14` · `P0` · `OPEN` — Stadtkarte: Pins korrekt, keine gesperrten Szenen, kein 7-Icon-Menü
- Pins an `city_master.webp` kalibrieren (Stadtpark liegt oben links im Park), S07-Pin entfernen, gesperrte Szenen nicht anzeigen, Aktions-Toolbar aus `CityMapScreen` entfernen (Funktionen über Welt-HUD erreichbar). Startpunkt: [`qm-draft-world13-15.patch`](../qm-draft-world13-15.patch) (`git apply`, QM-Entwurf; Analyzer sauber, nur 1 Test rot: `my_app_navigation_test` „wires default warehouse job…“ – Szenenwechsel nach S03 greift bei gesetzter Arbeitsschicht nicht, Karte bleibt oben; Ursache klären, Test nicht abschwächen). Tests in `city_map_screen_test`, `widget_test`, `my_app_navigation_test` anpassen. `[ci:screenshots=city_map]`

## `WORLD-15` · `P0` · `OPEN` — S04 Grow-Raum: echte Szene statt Code-Zelt, Tagebuch-Panel prüfen
- `TentInteriorStage` nutzt `S04.../cleanplate_full.webp` / `tent_interior_cleanplate_full.webp` statt `_TentRoomPainter` (nur Fallback). Platzhalter-Panel „Grow-Tagebuch" im `GrowRoomScreen` entfernen oder mit echten Daten füllen (siehe `WORLD-04`). 3D-Pflanzen sichtbar sobald gepflanzt. `[ci:screenshots=s04_schlafzimmer]`

## `CHAR` — Ausgelagert nach [`CHAR.md`](CHAR.md)
- `CHAR-08`, `CHAR-09`, `CHAR-12`, `CHAR-13`, `CHAR-14` wurden durch **`CHAR-15A`–`15E`** in [`docs/implementation/tasks/CHAR.md`](CHAR.md) ersetzt (aktuell `CHAR-15A` `DONE`; die Bestands- und Lizenzdokumentation liegt vor).

## `WORLD-12` · `P1` · `OPEN` — 360°-Pflanzen-Inspektor (Lupe) für Diagnose & Ernte-Check
- Freigegeben (`WORLD-06` grün in `52599987400` & `52771808261`): Beim Antippen einer Pflanze im Growzelt öffnet sich eine Zoom-Ansicht, die nur die gewählte 3D-Pflanze mit `OrbitCameraController` (360° drehbar) und Raycast-Picking auf Blätter/Buds zeigt (trotz fester 2D-Töpfe im Zelt). Abnahme: Widget-Test + `[ci:screenshots=s04_grow_room_open]`.

## `WORLD-06B` · `P2` · `OPEN` — Optionales Custom-`.fmat`-Shader-Upgrade für 3D-Pflanzen
- Basis-Integration (`Plant3DTentOverlay` via `flutter_scene` 0.25.1, 3-Clip-Blending, 3 Morph-Targets, PBR-Tint, 2D-Topf-Feuchte-Sync & Headless-Fallback) ist abgeschlossen (`4a4f6c6`–`dad5ade`, grün in `52599987400` & `52771808261`). Optionales Upgrade: `assets/shaders/plant_comic.fmat` mit `plant_symptom_mask.webp` + Vertex-Color `Col` (lokale Blattspitzen-Verbrennung, Mehltau-Rauschen, Herbst-Fade) und `.fsceneb`-Build-Hook.

## `WORLD-01` · `P0` · `OPEN` — S02 Seedshop (separates Gebäude, 3 Subszenen)
- **Nutzer-Entscheidung (29.12.2026):** Seedshop wird als **separates Gebäude** getrennt (kein Hinterzimmer im Growshop) mit **3 Subszenen**:
  1. **Tresen** (Verkaufs-/Beratungsbereich),
  2. **Blick Mutterpflanzenraum von außen** (Schaufenster/Schleuse),
  3. **Mutterpflanzenraum innen** (Mutterpflanzen/Stecklinge).
- `S02_seedshop`-Übergänge, Assets & 16:9/20:9-Screenshots entsprechend aufsetzen (`[ci:screenshots=s02_seedshop]`, `[ci:android=03_s02_seedshop]`).

## `WORLD-04` · `P1` · `OPEN` — S04 Zelt-HUD/Tagebuch
- HUD/Tagebuchhöhe + `[ci:screenshots=s04_grow_room]` `[ci:viewport=phone_20_9]` + `[ci:android=05_s04_grow_room]` prüfen.

## `WORLD-03` · `P1` · `OPEN` — `S10` Entsorgung anbinden
- Layout, Freigabe-Flag und Entsorgungs-Flow (`GAME-09`); mit `[ci:screenshots=s10_entsorgung]`.

## `CHAR-10` · `P1` · `OPEN` — Touch-Steuerung & persistenter Kleiderschrank
- Lücken bei Laufwegen und Outfit-Persistenz schließen (`[ci:screenshots=s03_wohnzimmer]`).

## `ASSETS-06` · `P1` · `OPEN` — Grafik-Lückenliste
- `docs/implementation/assets/ASSET_GAPS.md`: fehlende Grafiken getrennt nach 1.0 vs. v1.1+.

## `WORLD-10` · `P2` · `OPEN` — Hotspot-/Viewport-Durchgang aller 1.0-Szenen
- Hotspots ≥ 48 dp, keine Sackgassen, `[ci:viewport=all]`.

## `CHAR-11` · `P2` · `BLOCKED` — 2D-C01-Altlasten entfernen
- Erst nach Referenzsuche + Nutzer-`JA`.
