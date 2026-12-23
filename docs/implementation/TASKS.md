# Aktive Umsetzungs-Tasks (Spezialisten-Board)

> **Planung:** [`MVP-Implementierungsplan.md`](MVP-Implementierungsplan.md) · **Umsetzung & Status:** ausschließlich diese Datei.
> **Globale Regeln (für alle Spezialisten):**
> - Repo `MrLongNight/GrowCrafter_Academy`, Branch `main` — direkt committen, **keine PRs**, kein Force-Push.
> - **Genau 1 gesammelter Commit pro Task** (Code + Tests + Status-Update in dieser Datei zusammen).
> - Strikte `very_good_analysis: 11.1.0`-Konformität, keine neuen Packages, keine Bild-/Audio-Dateien ändern, keine Tests löschen/skippen, keine hartcodierten sichtbaren UI-Strings ohne l10n (`DE`/`EN`) oder begründetes `// l10n-ignore:`.
> - Nur innerhalb des eigenen `Scope` arbeiten. Nach Erledigung hier den eigenen `Status` auf `DONE` setzen + 1–2 Zeilen Kurznotiz (geänderte Dateien / Hinweise). Antigravity prüft danach in der VM (Analyzer, `tool/check.dart`, Tests, CI) und stellt den nächsten Task ein.

---

## CHAR — 3D-Charakter Renderer-Polish (Claude)
- **Status:** `OPEN`
- **Scope:** `lib/game/character/glb_character_model.dart`, `lib/game/character/modular_3d_character_sprite.dart`, `lib/game/walker_character.dart`, `lib/ui/onboarding/character_selection_screen.dart`, zugehörige Tests unter `test/`.
- **Aufgabe:**
  1. **GLB-Cache:** In `GlbCharacterModel.load(assetPath)` statischen Future-Cache (`Map<String, Future<GlbCharacterModel>>`) einbauen (Fehler wieder aus Cache entfernen) + `clearCacheForTesting()`.
  2. **Normal-Cel-Shading:** In `_HumanoidPainter` (`modular_3d_character_sprite.dart`) Höhenband-Shading durch 2-stufiges Cel-Shading aus der transformierten Dreiecks-Normale gegen feste Comic-Lichtquelle ersetzen; `#2C221E`-Kontur und `chestBadge`-Projektion beibehalten.
  3. **C01-Hack raus:** Unsichtbares `Opacity(opacity: 0.001, child: C01CharacterSprite(...))` aus `walker_character.dart` und `character_selection_screen.dart` entfernen, bestehende `Key`s (`c01-walker-character`, `c01-character-preview-viewport`) und `c01_character_sprite.dart` unangetastet lassen.
  4. Unit-Test für GLB-Cache (1 Load bei 2 parallelen Aufrufen) ergänzen; bestehende Character-Tests grün halten.
- **Ergebnis:** *(hier 1–2 Zeilen eintragen)*

---

## GAME — Interaktion & Growzelt-Equipment (ChatGPT)
- **Status:** `OPEN`
- **Scope:** `lib/game/interaction/**`, `lib/game/tent_interior_stage.dart`, `lib/ui/game/grow_room_screen.dart`, `game_assets/runtime/data/growshop_equipment_mapping.json`, `docs/gameplay/INTERACTION_MATRIX.md`, zugehörige Tests unter `test/`.
- **Aufgabe:**
  1. `InteractionDefinition` + `InteractionController` (`lib/game/interaction/`): Tap → Walk-to-target → Aktion erst nach Ankunft (`playAction` am 3D-Walker); Doppel-Tap, Abbruch, Screenwechsel und gesperrte Aktionen (mit lokalisiertem Grund) sauber behandeln.
  2. Kompakte `docs/gameplay/INTERACTION_MATRIX.md` für aktuelle MVP-Hotspots (S01, S02, S03, S04/Growzelt).
  3. Zelt-Equipment datengetrieben aus `growshop_catalog.json` / `growshop_equipment_mapping.json` + `GameState`-Inventar ableiten (`tent_interior_stage.dart`, `grow_room_screen.dart`): Abhängigkeitsregeln (z. B. Schlauch nur mit Lüfter+Filter) und neutrale beschriftete Platzhalter für fehlende Produkt-Sheets.
  4. Realismus-Regel absichern: Pflanzenstatus nur im geöffneten Zelt sichtbar, außer Smart-Controller im Inventar (dann Alarme über bestehenden SmartMonitor/Reminder).
  5. Tests für Walk→Action-Reihenfolge, Mapping-Validität gegen Katalog-IDs, Equip/Save/Load und Smart-Controller-Regel ergänzen.
- **Ergebnis:** *(hier 1–2 Zeilen eintragen)*

---

## WORLD — Szenen-Verdrahtung & Comic-UI (ChatGPT)
- **Status:** `OPEN`
- **Scope:** `lib/game/scene_manager.dart`, `lib/game/world_scene_stages.dart`, `lib/ui/game/city_map_screen.dart`, `lib/ui/home/home_screen.dart`, `lib/ui/shop/shop_screen.dart`, `lib/ui/settings/**`, `lib/ui/onboarding/**`, `docs/world/SCENE_RUNTIME_INVENTORY.md`, zugehörige Tests unter `test/`.
- **Aufgabe:**
  1. `SceneManager`-Status je `SceneId` sauber führen (`playable | transition | locked | assetsMissing`): `S08_stadtpark` (163 Runtime-Assets) verdrahten, `S07/S09/S10` (ohne `_OK`) sauber gesperrt ohne Fake-Hintergrund.
  2. Kompaktes Inventar `docs/world/SCENE_RUNTIME_INVENTORY.md` aus `game_assets/runtime/scenes/` + `manifest.json`.
  3. Prüfen, ob Legacy `home_screen.dart` und `shop_screen.dart` noch im echten Spiel genutzt werden; falls ungenutzt, samt toter Tests entfernen (sonst nur kurz vermerken).
  4. Verbleibende Material-Default-Elemente in Settings/Age-Gate an `lib/ui/comic/` angleichen (Touch-Targets ≥ 48 dp, 360×800 & 1280×720 ohne Overflow).
  5. Tests für Szenen-Status, S08-Routing und Layout-Overflow ergänzen.
- **Ergebnis:** *(hier 1–2 Zeilen eintragen)*

---

## AUDIO — MVP Sound-Bedarfsmatrix (Claude oder ChatGPT)
- **Status:** `OPEN`
- **Scope:** ausschließlich `docs/assets/AUDIO_NEEDS_MATRIX.md` (nur Doku, kein Code, keine Downloads).
- **Aufgabe:**
  1. Auf Basis von `docs/assets/AUDIO_INVENTORY.md` und `docs/assets/AUDIO_SPEC.md` eine kompakte, priorisierte Bedarfsmatrix erstellen: `soundId | Szene | Auslöser | Kategorie | Prio (P0/später) | Dauer | Varianten | Status | Datei | Methode`.
  2. Bestehende 14 QA-Datensätze zuordnen (keine Duplikate), inaktive Flächen (Laminat/Kies) als `später` markieren.
  3. Oben 3-Zeilen-Zusammenfassung (P0 vorhanden/fehlt), unten kurze Liste offener Nutzerentscheidungen.
- **Ergebnis:** *(hier 1–2 Zeilen eintragen)*

---

## TTS — Qwen3-TTS 1.7B CustomVoice CPU-Benchmark (ChatGPT oder Claude)
- **Status:** `OPEN`
- **Scope:** `audio/voice_samples/**`, `.github/workflows/tts-*.yml`, `docs/tts/**`.
- **Ist-Stand:** Grundgerüst mit 37 Jobs über Achsen 1–8 (`tts_benchmark_jobs.json`), `qwentts_cpp_backend.py`, `qwen_customvoice_benchmark.py` (`COMPOSITE_IDS`, 300 ms) und `.github/workflows/tts-benchmark-manual.yml` ist bereits auf `main` — aber 3 Unit-Tests schlagen fehl (`TTS · Runner and Backend Tests` rot).
- **Aufgabe:**
  1. **3 rote Tests fixen (`python3 -m unittest discover -s audio/voice_samples -p 'test_*.py'` → 30/30 grün):**
     - `test_qwen_customvoice_benchmark.py:24` (`BF16`-Job fehlt im Test-Fixture) & `include_reference_quant`-Flag in `qwen_customvoice_benchmark.py:split_manifest` sauber verdrahten (`BF16` nur bei `include_reference_quant=True`).
     - `test_tts_listening_packs.py` (2× `KeyError: 'de_voice_a_welcome_neutral'`) auf die neue CustomVoice-Job-Struktur (`tts_benchmark_jobs.json`) aktualisieren oder sauber vom alten VoiceDesign-Format entkoppeln.
  2. **Spec-Abgleich (Achsen 1–8, siehe `MVP-Implementierungsplan.md` → `TTS-05`):** Prüfen, ob alle 8 Achsen (inkl. 8a–8g Disfluencies, deutsche Texte, ausschließlich englische `--instruct`s), Composite-Reihenfolge (`neutral → joy → anger → fear → sadness → surprise → anger+strong → anger+very-strong → anger+multidimensional → 8b → 8c → 8d → 8e → 8f`, 300 ms Stille), `manifest.json` (RTF, Talker-ms/Frame, Audiodauer, Zeichenanzahl, Seed, Inline-Tags, Hochrechnung N = 50/100/250/500) und Ergebnis-README vollständig abgedeckt sind.
  3. **Upstream-Realität transparent halten:** Verifizieren, ob `Serveurperso/qwentts.cpp` natives `--emotion`/STEER, `--rate`/`--volume`/`--steer-weight` oder Inline-Tags (`[hmm]`, `[pause:500ms]`, `[sigh]`, `[huff]`) unterstützt; falls weiterhin nicht nativ, Dry-Run-Probe-Befund klar im Manifest dokumentieren (keine Schein-STEER-Messungen).
  4. **CI-Schutz:** Workflow bleibt `workflow_dispatch`-only mit `confirm_generation=false` & `include_reference_quant=false`, Cache + Resume aktiv; CI führt nur Syntax-/Unit-/Dry-run-Tests aus.
- **Ergebnis:** *(hier 1–2 Zeilen eintragen)*

---

## VM / Lokal (Antigravity — kein externer Chat)
- **CHAR-BLENDER:** `tools/character_factory/build_modular_glb.py` lokal mit Blender 4.2.21 auf stilisierte Comic-Proportionen, Smooth-Weights und Multi-Achs-Clips upgraden + `.glb` neu bauen & validieren (nach Nutzer-Go).
- **SEC-06:** `Pillow==13.0.0` (`GHSA-rr9w-vmjp-9cg9`, `ImageMath` ungenutzt) auf PyPI-Release `> 13.0.0` beobachten; nicht downgraden.
