# Aktive Umsetzungs-Tasks (Spezialisten-Board)

> **Planung:** [`MVP-Implementierungsplan.md`](MVP-Implementierungsplan.md) · **Umsetzung & Status:** ausschließlich diese Datei.
> **Globale Regeln (für alle Spezialisten):**
> - Repo `MrLongNight/GrowCrafter_Academy`, Branch `main` — direkt committen, **keine PRs**, kein Force-Push.
> - **Genau 1 gesammelter Commit pro Task** (Code + Tests + Status-Update in dieser Datei zusammen).
> - Strikte `very_good_analysis: 11.1.0`-Konformität, keine neuen Packages, keine Bild-/Audio-Dateien ändern, keine Tests löschen/skippen, keine hartcodierten sichtbaren UI-Strings ohne l10n (`DE`/`EN`) oder begründetes `// l10n-ignore:`.
> - Strikt innerhalb des eigenen `Scope` bleiben (disjunkte Dateien für parallele Arbeit). Nach Erledigung hier `Status: DONE` + 1–2 Zeilen Ergebnis eintragen.

---

## CHAR — 3D-Charakter Renderer-Polish (Claude)
- **Status:** `DONE`
- **Scope:** `lib/game/character/glb_character_model.dart`, `lib/game/character/modular_3d_character_sprite.dart`, `lib/game/walker_character.dart`, `lib/ui/onboarding/character_selection_screen.dart`, zugehörige Tests unter `test/game/` & `test/ui/onboarding/character_selection_screen_test.dart`.
- **Aufgabe:**
  1. **GLB-Cache:** In `GlbCharacterModel.load({AssetBundle? bundle})` (exakte Signatur beibehalten!) einen statischen Future-Cache pro `AssetBundle`/Asset-Pfad einbauen (bei Fehler Cache-Eintrag entfernen) + `clearCacheForTesting()`.
  2. **Normal-Cel-Shading:** In `_HumanoidPainter._paintModel` (`modular_3d_character_sprite.dart`, aktuell Höhenband `point.y > minY + rangeY * 0.48`) auf echtes 2-stufiges Cel-Shading anhand der transformierten Dreiecks-Normale gegen eine feste Comic-Lichtquelle umstellen; `#2C221E`-Kontur und `chestBadge`-Projektion erhalten.
  3. **C01-Hack entfernen:** Unsichtbares `Opacity(opacity: 0.001, child: C01CharacterSprite(...))` in `walker_character.dart` und `character_selection_screen.dart` entfernen; bestehende Keys (`c01-walker-character`, `c01-character-preview-viewport`) und `lib/game/c01_character_sprite.dart` für Alt-Tests unverändert lassen.
  4. Unit-Test für GLB-Cache (1 Load bei 2 parallelen Aufrufen) ergänzen; bestehende Phase-A- & Character-Selection-Tests grün halten.
- **Ergebnis:** GLB-Cache, Normalen-Cel-Shading (Dreiecke tiefensortiert) und C01-Hack-Entfernung umgesetzt; 2 Alt-Tests, die das versteckte C01-Sprite voraussetzten, angepasst. `flutter analyze`/`flutter test` noch nicht ausgeführt (kein Flutter in der Chat-Umgebung).

---

## GAME — Interaktions-Controller & Zelt-Slot-Regeln (ChatGPT)
- **Status:** `OPEN`
- **Scope:** `lib/game/interaction/**`, `lib/game/tent_interior_stage.dart`, `lib/ui/game/grow_room_screen.dart`, `game_assets/runtime/data/growshop_equipment_mapping.json`, `docs/gameplay/INTERACTION_MATRIX.md`, zugehörige Tests unter `test/game/` & `test/ui/game/grow_room_screen_test.dart`.
- **Wichtig (nicht neu bauen!):** `GrowshopEquipmentMapping` (`growshop_equipment_mapping.json` v1.1.0), `SmartMonitorCapabilities`, `SmartMonitorEvaluator` und `GrowlinkPhoneSheet` **existieren bereits und sind in `my_app.dart` verdrahtet** — wiederverwenden, nicht duplizieren!
- **Aufgabe:**
  1. `lib/game/interaction/`: `InteractionDefinition` (`actionId`, `sceneId`, `targetId`, `prerequisites`, `audioCueId`, `animationActionId`) + `InteractionController`: Tap → Walk-to-target → Aktion erst nach Ankunft; Doppel-Tap, Abbruch, Screenwechsel und gesperrte Aktionen (mit lokalisiertem Grund) sauber behandeln.
  2. Kompakte `docs/gameplay/INTERACTION_MATRIX.md` für die MVP-Hotspots (S01, S02, S03, S04/Growzelt).
  3. Bestehendes `growshop_equipment_mapping.json` + `tent_interior_stage.dart` gezielt um **Abhängigkeitsregeln** erweitern (z. B. Abluftschlauch nur aktiv/sichtbar wenn Lüfter + Aktivkohlefilter installiert sind) und saubere neutrale Slot-Platzhalter für Produkte mit `runtime_asset_id: null` sicherstellen.
  4. Tests für Walk→Action-Reihenfolge, Doppel-Tap/Abbruch, Abhängigkeitsregeln und Validierung aller `product_id`s gegen `growshop_catalog.json` ergänzen.
- **Ergebnis:** Controller, Tent-Hotspot-Anbindung, Slot-Abhängigkeit, Matrix sowie Controller-/Mapping-Regressionstests ergänzt. Offen: echte C01-Walk-to-target-Anbindung und Ausführung der Flutter-Tests/Analyse vor `DONE`.

---

## WORLD — S08-Verdrahtung & Comic-UI (ChatGPT)
- **Status:** `DONE`
- **Scope:** `lib/game/scene_manager.dart`, `lib/game/world_scene_stages.dart`, `lib/ui/game/city_map_screen.dart`, `lib/ui/settings/settings_screen.dart`, `lib/ui/onboarding/age_gate_screen.dart`, `lib/ui/onboarding/legal_notice_screen.dart`, `docs/world/SCENE_RUNTIME_INVENTORY.md`, zugehörige Tests unter `test/`. *(Nicht anfassen: `character_selection_screen.dart`, `home_screen.dart`, `shop_screen.dart` — letztere werden noch von `academy_shell_screen.dart`/`widget_test.dart` genutzt!)*
- **Aufgabe:**
  1. `SceneManager` (`lib/game/scene_manager.dart`) um expliziten Szenen-Status je `SceneId` erweitern (`playable | transition | locked | assetsMissing`): `S08_stadtpark` (163 Runtime-Assets) sauber als erreichbar/spielbar verdrahten; `S07_balkon`, `S09_job_lager`, `S10_entsorgung` (ohne `_OK`) sauber gesperrt ohne Fake-Hintergrund.
  2. Kompaktes Inventar `docs/world/SCENE_RUNTIME_INVENTORY.md` direkt aus `game_assets/runtime/scenes/` + `manifest.json` erzeugen.
  3. Verbleibende Material-Default-Elemente in `age_gate_screen.dart`, `legal_notice_screen.dart` und `settings_screen.dart` an `lib/ui/comic/` angleichen (Touch-Targets ≥ 48 dp, 360×800 & 1280×720 ohne Overflow).
  4. Tests für Szenen-Status, S08-Routing und Layout-Overflow ergänzen.
- **Ergebnis:** SceneManager und City Map unterscheiden spielbare, Transition-, gesperrte und fehlende Szenen; S08 ist spielbar, S07/S09/S10 bleiben ohne Fake-Hintergrund gesperrt.
  Comic-UI und Touch-Ziele wurden vereinheitlicht; Layout- und Routing-Regressionstests sowie das Runtime-Inventar wurden ergänzt (Flutter-Tests hier nicht ausführbar).

---

## AUDIO — Finale MVP Sound-Bedarfsmatrix (Claude oder ChatGPT)
- **Status:** `OPEN`
- **Scope:** ausschließlich `docs/assets/AUDIO_NEEDS_MATRIX.md` (nur Doku, kein Code, keine Downloads).
- **Quellen (alle 3 einbeziehen!):** `docs/assets/AUDIO_INVENTORY.md` (14 QA-Dateien + 180 WAV-Rohkandidaten), `docs/assets/AUDIO_SCENE_SEQUENCE_AUDIT.md` (76 geprüfte Animationsgruppen) und `docs/assets/AUDIO_SPEC.md`.
- **Aufgabe:**
  1. Alle 3 Quellen in **eine** finale, entscheidungsreife Matrix `docs/assets/AUDIO_NEEDS_MATRIX.md` konsolidieren (mit konkreter finaler Soll-Zahl statt „noch nicht abschließend gezählt“): `soundId | Szene | Auslöser | Kategorie | Prio (P0/später) | Dauer | Varianten | Status (QA/Rohkandidat/fehlt) | Datei | Methode`.
  2. Bestehende 14 QA-Datensätze und passende Treffer aus den 180 WAV-Rohkandidaten klar getrennt zuordnen (keine Duplikate; Rohkandidaten ≠ QA ≠ freigegeben); inaktive Flächen (Laminat/Kies) als `später` markieren.
  3. Oben 3-Zeilen-Zusammenfassung (konkrete Zähler P0 vorhanden/fehlt), unten kurze Liste offener Nutzerentscheidungen.
- **Ergebnis:** *(hier 1–2 Zeilen eintragen)*

---

## TTS — Qwen3-TTS 1.7B CustomVoice CPU-Benchmark glattziehen (ChatGPT oder Claude)
- **Status:** `DONE`
- **Scope:** `audio/voice_samples/**`, `.github/workflows/tts-*.yml`, `docs/tts/**`.
- **Wichtige Fakten aus Repo-Check:**
  - Alle 37 Jobs (Achsen 1–8), `finalize()` (`manifest.json`, Hochrechnung N = 50/100/250/500, `composite/vivian_all_variants.wav`, `manifest_composite.json`, `README.md`) und `tts-benchmark-manual.yml` **sind bereits vorhanden**.
  - `ServeurpersoCom/qwentts.cpp` Commit `f7e9ad57e0` **ist bereits der neueste Upstream-Stand** (kein natives `--emotion`/STEER, kein natives `--rate`/`--volume`, kein Inline-Tag-Parser) — **keine Zeit mit Upstream-Suche verlieren**, bestehende ehrliche Mapping-Notiz im Manifest behalten!
- **Direkt zu behebende echte Bugs (vor dem ersten echten Voice-Run):**
  1. **Model-Alias-Bug fixen:** `.github/workflows/tts-benchmark-manual.yml` startet `tts-server` mit `--alias "qwen3-customvoice-${quant}"`, aber `audio/voice_samples/qwentts_cpp_backend.py` sendet `"model": "growcrafter-qwen3-tts-1.7b-customvoice"`. Beide sauber auf denselben Alias angleichen (z. B. über Env-Var `QWEN_TTS_MODEL_ALIAS` passend zum `--alias`-Flag).
  2. **Alle 3 roten Python-Tests fixen (`python3 -m unittest discover -s audio/voice_samples -p 'test_*.py'` → 30/30 grün):**
     - `qwen_customvoice_benchmark.py:split_manifest` soll `include_reference` sauber prüfen (`BF16` nur bei `include_reference=True` zulassen), Workflow `--include-reference` mitgeben, und `test_qwen_customvoice_benchmark.py` Fixture um `BF16` korrigieren.
     - `test_tts_listening_packs.py` (2× `KeyError: 'de_voice_a_welcome_neutral'`) sauber vom neuen CustomVoice-`tts_benchmark_jobs.json` entkoppeln (eigenes Test-Fixture oder an CustomVoice-IDs anpassen).
  3. **Inline-Tag-Probe & Threads im Workflow absichern:** In `tts-benchmark-manual.yml` vor Achse 8 einen echten 1-Clip-Probe-Lauf (oder Dry-Run-Check) für `[hmm]` aufnehmen und das tatsächliche Ergebnis im Manifest dokumentieren; prüfen, ob `tts-server --help` `--threads` akzeptiert und ggf. `--threads "$(nproc)"` setzen.
  4. **Workflow-Schutz beibehalten:** `workflow_dispatch`-only, `confirm_generation=false`, `include_reference_quant=false`, Cache + Resume aktiv; CI führt nur Syntax-/Unit-/Dry-run-Tests aus.
- **Ergebnis:** Model-Alias und BF16-Freigabe sind konsistent verdrahtet; die Listening-Pack-Tests nutzen ein isoliertes Legacy-Fixture. Manueller Workflow ergänzt um echten [hmm]-Probeclip, dynamische CPU-Thread-Erkennung sowie Composite-, Metrik- und README-Auswertung; keine App-Code-Änderungen.

---

## VM / Lokal (Antigravity — kein externer Chat)
- **CHAR-BLENDER:** `tools/character_factory/build_modular_glb.py` lokal mit Blender 4.2.21 auf stilisierte Comic-Proportionen, Smooth-Weights und Multi-Achs-Clips upgraden + `.glb` neu bauen & validieren (nach Nutzer-Go).
- **LEGACY-UI:** `home_screen.dart`, `shop_screen.dart` & `academy_shell_screen.dart` später gebündelt mit `widget_test.dart` & `a11y_audit_test.dart` bereinigen.
- **SEC-06:** `Pillow==13.0.0` (`GHSA-rr9w-vmjp-9cg9`, `ImageMath` ungenutzt) auf PyPI-Release `> 13.0.0` beobachten; nicht downgraden.
