# Aktive Umsetzungs-Tasks (Spezialisten-Board — Runde 2)

> **Planung:** [`MVP-Implementierungsplan.md`](MVP-Implementierungsplan.md) · **Umsetzung & Status:** ausschließlich diese Datei.
> **Globale Regeln (für alle Spezialisten):**
> - Repo `MrLongNight/GrowCrafter_Academy`, Branch `main` — direkt committen, **keine PRs**, kein Force-Push.
> - **Genau 1 gesammelter Commit pro Task** (Code + Tests + Status-Update in dieser Datei zusammen).
> - Strikte `very_good_analysis: 11.1.0`-Konformität, keine neuen Packages, keine Bild-/Audio-Dateien ändern, keine Tests löschen/skippen, keine hartcodierten sichtbaren UI-Strings ohne l10n (`DE`/`EN`) oder begründetes `// l10n-ignore:`.
> - Strikt innerhalb des eigenen `Scope` bleiben. Nach Erledigung hier `Status: DONE` + 1–2 Zeilen Ergebnis eintragen.

---

## Runde 1 — Abgeschlossen & QM-verifiziert
- **CHAR (`95e6bab`):** `DONE` — GLB-Cache, Normalen-Cel-Shading, C01-Hack entfernt, 4 Testsuiten grün.
- **GAME (`d8e8f4e`, `4b2ece5` + QM-Fix `Future.value()`):** `DONE` — `InteractionController` (3D-Walker/`onInteraction`), `INTERACTION_MATRIX.md`, Slot-Abhängigkeiten, 26/26 Tests grün.
- **WORLD (`cdfb003`):** `DONE` — `SceneManager`-Status, `S08_stadtpark` spielbar, `S07/S09/S10` gesperrt, Comic-UI, 6 Testsuiten grün.
- **AUDIO (`5642cff`):** `DONE` — Finale `AUDIO_NEEDS_MATRIX.md` (14 P0-QA-Dateien vorhanden, 0 neue P0-Dateien nötig, 39 gesamt).
- **TTS (`34308b8`, `778e852`):** `DONE` — 30/30 Tests grün; Benchmark-Lauf `#180` (`51421048855`) mit **37/37 Jobs erfolgreich** (Artifact `17700904376` zur Hörprüfung bereit).

---

## P0 · CHAR — 3D-Charakter-Renderer fixen (APK #128 Screenshots)
- **Status:** `OPEN`
- **Scope:** `lib/game/character/glb_character_model.dart`, `lib/game/character/modular_3d_character_sprite.dart`, `lib/ui/onboarding/character_selection_screen.dart`, `lib/ui/character/character_designer_screen.dart`, zugehörige Tests unter `test/`.
- **Problem (Screenshots `010138`, `010247`, `010434`, `010545`, `010550`):** Der 3D-Charakter rendert als komplett schwarzer, löchriger Wireframe-Klumpen und schwebt in allen Szenen über seinem Schatten.
- **Ursache & Aufgabe:**
  1. **Wireframe-Bug (`glb_character_model.dart:559`, `modular_3d_character_sprite.dart:530-549`):** `modular_humanoid_v1.glb` hat getrennte/ungeteilte Vertices (`verts > tris`, z. B. 395 Verts / 268 Tris). Deshalb markiert `_boundaryEdges` fast jede innere Dreieckskante als Rand und malt `2 px` `#2C221E` über den gesamten Körper. Fix: Vertices für `_boundaryEdges` über gerundete `(x,y,z)`-Positionen verschweißen (bzw. nur echte Silhouetten-/Faltkanten zeichnen) und Strichstärke an Figuren-Skalierung koppeln.
  2. **Schweben (`modular_3d_character_sprite.dart:459-473`):** `offsetY = 110 - (minY + maxY) * 0.5 * fitScale` zentriert vertikal statt die Füße (`maxY`) am Schatten-Oval (`y = 207`) auszurichten. Fix: `maxY` fest auf Fußlinie `y = 207` verankern.
  3. **Onboarding/Wardrobe-UI:** In `character_selection_screen.dart:328` verdeckt das Pill-Label `SPIELBARER CHARAKTER` den Kopf, und das Podest zeigt 2 überlappende Ellipsen. Im Kleiderschrank (`010247`) ist der 5. Tab abgeschnitten (Scroll-Hinweis/Layout prüfen).
  4. Unit-Test ergänzen: verschweißtes `_boundaryEdges` unterdrückt Innenkanten bei gesplitteten Vertices; Füße liegen auf `y = 207`.
- **Ergebnis:** *(hier 1–2 Zeilen eintragen)*

---

## P0 · WORLD — Screenshot-Bugs fixen (`S03`, `S05`, `S01`, `S02` — APK #128)
- **Status:** `OPEN`
- **Scope:** `lib/game/world_scene_stages.dart`, `lib/game/growshop_scene_stage.dart`, `lib/game/seedshop_scene_stage.dart`, `lib/ui/shop/seedshop_screen.dart`, `lib/ui/game/world_stage_screen.dart`, `game_assets/scenes/S01_growshop/S01_growshop_layout.json`, zugehörige Tests unter `test/`.
- **Problem (Screenshots `010355`, `010434`, `010545`, `010550`, `234916`):**
  1. **`S03_wohnzimmer` komplett leer:** Trotz **294 Runtime-Dateien** (`room_props_m_*`, `houseplants_set_*`, `decor_posters_*`, `tv_content_loops_*`, `ai_robot_actions_*`, `designer_ceiling_lamps_*`) gibt `world_scene_stages.dart` für `s03Wohnzimmer` in `_sceneStaticSprites`, `_sceneLoopSprites` und `_sceneForegroundSprites` nur `[]` zurück. Kern-Möbel/Props/Loops sinnvoll einhängen.
  2. **`S05_stadtstrasse_01` Positionen & Licht (`world_scene_stages.dart:317-326, 562-596`):** `parked_cars_01` schwebt auf OG-Fensterhöhe (`centerY: 0.68`); `street_foreground_01/02/03` blind auf `[0.14, 0.52, 0.90]` / `centerY: 0.66` setzt den Holzzaun schwebend über die Passantin mit Kinderwagen und den Baum mitten auf die Fahrbahn; `sunbeams_morning_full.webp` (`BlendMode.screen`) überstrahlt Dächer/Auto bei Tag. Anker auf reale Straßen-/Gehwegkanten (`bottom_center`) korrigieren, Tageslicht-Bloom stark dämpfen, fehlende HUD & graue Letterbox-Ränder (`0xFFD4DBD7`) prüfen.
  3. **`S01_growshop` (`growshop_scene_stage.dart:312, 327, 1711`, `S01_growshop_layout.json:891`):** Grünes Auto (`bottom: 0.70`) schwebt draußen im Fenster — Autos & Fußgänger (`bottom: 0.60`) auf reale Straßen-/Gehweglinie abgleichen; zu kleine/überlappende `shop_glass_door`-Position/Skalierung korrigieren; `tent_magenta_glow_full.webp`-Ausbluten links unten abschwächen; Bottom-Right-Dock innerhalb des 16:9-Stage-Rahmens halten (nicht in den schwarzen Rand ragen).
  4. **`S02_seedshop` (`seedshop_scene_stage.dart`, `seedshop_screen.dart`):** Schwebende `mother_plants` (`Rect.fromLTWH(0.06, 0.34, 0.24, 0.56)`) aus der Tür auf den Boden setzen; Bottom-Sheet verdeckt die untere Shop-Hälfte (kompakter/einklappbar machen); rohe IDs (`T1_E04, T8_E01, T8_E03` über `seedshop_unlock_via`) durch lesbare Kurstitel ersetzen; prüfen, warum in `#128` (`010355`) kein Charakter sichtbar ist (und `'Charakter anpassen'` in `world_stage_screen.dart:448` lokalisieren).
- **Ergebnis:** *(hier 1–2 Zeilen eintragen)*

---

## P0 · GAME — Simulations-Balance-Pass (ChatGPT)
- **Status:** `OPEN`
- **Scope:** `lib/core/sim/**`, `tool/sim_balance.dart`, `docs/quality/balance_report.md`, `docs/implementation/M3-simulation-status.md`, zugehörige Tests unter `test/core/sim/**`.
- **Problem:** Laut `docs/quality/balance_report.md` sterben bei 200 Seeds aktuell **71,0 %** der Pflanzen selbst bei `perfect`-Pflege (nur 58/200 Ernten) und **70,5 %** bei `solid`-Pflege — das macht den MVP-Kern-Grow praktisch unschaffbar.
- **Aufgabe:**
  1. Ursache der hohen Todesrate in `lib/core/sim/**` (Wasser-/Nährstoff-/Stress-/VPD-/Gesundheits-Koeffizienten) analysieren und gezielt so justieren, dass der 200-Seed-Harness (`SimBalanceHarness`) realistische MVP-Zielwerte erreicht: `perfect` Todesrate **≤ 10 %**, `solid` **≤ 25 %**, `neglect` weiterhin **≥ 80 %** (Fehler bleiben spürbar, gute Pflege führt verlässlich zur Ernte).
  2. Bestehende deterministische Simulations-Tests unter `test/core/sim/**` anpassen/erweitern, ohne Kernmechaniken (Über-/Unterwässerung, Licht-/Hitze-Stress, Nährstoffmangel, KCanG-Regeln) abzuschalten.
  3. Balance-Anpassung kurz in `docs/implementation/M3-simulation-status.md` vermerken *(Antigravity führt anschließend `dart run tool/sim_balance.dart` lokal in der VM aus und prüft das Coverage-Gate)*.
- **Ergebnis:** *(hier 1–2 Zeilen eintragen)*

---

## P0/P1 · AUDIO — Audio-Technik-Fixes & Harvest-Cues (Claude oder ChatGPT)
- **Status:** `OPEN`
- **Scope:** `tool/assets/process_audio.py`, `tool/assets/test_process_audio.py` (bzw. zugehörige Audio-Tool-Tests), `lib/app/audio_service.dart`, `lib/ui/harvest/harvest_screen.dart`, zugehörige Tests unter `test/`.
- **Aufgabe (direkt aus `AUDIO_NEEDS_MATRIX.md`):**
  1. **`process_audio.py` RMS-Bug fixen:** RMS-Messung hinter `silenceremove` verschieben (bisher davor gemessen) + gezielten Python-Regressionstest ergänzen.
  2. **Footstep-Material-Fallback korrigieren:** Falschen Holz-Fallback für `S03_wohnzimmer`/`S04_schlafzimmer_growzelt` und pauschalen Beton-Fallback für `S09`/`S10` gemäß `AUDIO_SPEC.md` aus dem Runtime-Mapping entfernen (Holz nur auf S01-Treppe, Beton nur auf bestätigten S01/S05/S06-Außenflächen).
  3. **HarvestScreen-Feedback schließen:** Vorhandene `AudioCue.uiConfirm` / `AudioCue.uiError` (keine neuen Dateien!) an Curing starten/abschließen, Ernte einlagern und Überschuss/verdorbene Ernte entsorgen in `harvest_screen.dart` verdrahten + Widget-Test ergänzen.
- **Ergebnis:** *(hier 1–2 Zeilen eintragen)*

---

## P1 · WORLD — S01-L3-Abgleich & Asset-Vertrag für fehlende MVP-Grafiken (ChatGPT)
- **Status:** `OPEN`
- **Scope:** `lib/game/growshop_scene_stage.dart`, `game_assets/scenes/S01_growshop/S01_growshop_layout.json`, `docs/assets/MVP_MISSING_ASSETS_SPEC.md`, zugehörige Tests unter `test/game/`.
- **Aufgabe:**
  1. Die bekannte `S01_growshop`-L3-Differenz (`door_states_01/02`, `terminal_display_bezel_02_trans_OK.webp`, Quelle 299 vs. Runtime 298) prüfen und entweder sauber im Layout/Manifest-Vertrag auflösen oder dokumentieren, warum 1 Datei bewusst außerhalb Runtime liegt.
  2. Eine kompakte, sofort für Gemini nutzbare Import-Spezifikation `docs/assets/MVP_MISSING_ASSETS_SPEC.md` erstellen: exakte Dateinamen, Raster, Layer und Anker für (a) **Pflanzenwachstums-Sprites** (Keimling → Blüte → Ernte), (b) **MVP-Kern-Produkt-Sheets** (Top-15-Starter-Equipment aus `growshop_equipment_mapping.json`) und (c) **`S10_entsorgung`** & **`S09_job_lager`**.
- **Ergebnis:** *(hier 1–2 Zeilen eintragen)*

---

## Nutzer-Freigaben & Content-Lieferungen (entscheidend für MVP-Abschluss)
1. **P0 · Kurse & Fragenpools (Gemini):** DE/EN-Lerninhalte & Prüfungsfragen für Kerntracks **T1, T8, T9** nach `game_assets/runtime/content/` liefern (aktuell nur 1 DE-Datei vorhanden).
2. **P0 · Audio-Hörfreigabe:** Die 14 fertigen MVP-P0-QA-SFX anhören + die 4 kurzen Entscheidungen aus `docs/assets/AUDIO_NEEDS_MATRIX.md` (Abschnitt 6) treffen → danach Promotion nach `runtime/audio/sfx/`.
3. **P0 · Fehlende MVP-Grafiken (Gemini):** Pflanzenwachstums-Sprites, Kern-Equipment-Sheets, `S10_entsorgung` & `S09_job_lager`.
4. **P2 · TTS-Hörprüfung:** Artifact `17700904376` aus Benchmark-Run `#180` anhören (`vivian_all_variants.wav` + `[hmm]`-Probe).

---

## VM / Lokal (Antigravity — kein externer Chat)
- **CHAR-BLENDER (P0):** `tools/character_factory/build_modular_glb.py` lokal mit Blender 4.2.21 auf stilisierte Comic-Proportionen, verschweißte Meshes (behebt Wireframe-Explosion), Smooth-Weights und Multi-Achs-Clips upgraden + `modular_humanoid_v1.glb` neu bauen & validieren (sobald du „Go“ gibst).
- **C01-LEGACY & WORKFLOWS (P1, nach CHAR-BLENDER):** 82 alte 2D-C01-Sprites, 4 `c01_*.dart`-Dateien, 3 alte C01-Workflows + `dev-build-pipeline.yml` (`cancel-in-progress: true`) & Legacy `home_screen`/`shop_screen` bereinigen.
- **RELEASE-QA (P1):** Android Release-Signing, Backup/Restore-CI-Lauf, `SEC-06` (`Pillow > 13.0.0` sobald auf PyPI).
