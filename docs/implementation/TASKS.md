# Aktive Umsetzungs-Tasks (Spezialisten-Board)

> **Planung:** [`MVP-Implementierungsplan.md`](MVP-Implementierungsplan.md) · **Umsetzung & Status:** ausschließlich diese Datei.
> **Globale Regeln (für alle Spezialisten):**
> - Repo `MrLongNight/GrowCrafter_Academy`, Branch `main` — direkt committen, **keine PRs**, kein Force-Push.
> - **Genau 1 gesammelter Commit pro Task** (Code + Tests + Status-Update in dieser Datei zusammen).
> - Strikte `very_good_analysis: 11.1.0`-Konformität, keine neuen Packages, keine Bild-/Audio-Dateien ändern, keine Tests löschen/skippen, keine hartcodierten sichtbaren UI-Strings ohne l10n (`DE`/`EN`) oder begründetes `// l10n-ignore:`.
> - Strikt innerhalb des eigenen `Scope` bleiben (disjunkte Dateien für parallele Arbeit). Nach Erledigung hier `Status: DONE` + 1–2 Zeilen Ergebnis eintragen.

---

## CHAR — 3D-Charakter Renderer-Polish (Claude)
- **Status:** `DONE` *(QM: Code & Tests grün; `dart format` übernimmt Antigravity im Sammel-QM-Commit)*
- **Scope:** `lib/game/character/glb_character_model.dart`, `lib/game/character/modular_3d_character_sprite.dart`, `lib/game/walker_character.dart`, `lib/ui/onboarding/character_selection_screen.dart`, zugehörige Tests unter `test/game/` & `test/ui/onboarding/character_selection_screen_test.dart`.
- **Ergebnis:** GLB-Cache, Normalen-Cel-Shading (Dreiecke tiefensortiert) und C01-Hack-Entfernung umgesetzt (`95e6bab`); alle 4 Character-Testsuiten lokal grün.

---

## GAME — Interaktions-Controller & Zelt-Slot-Regeln (ChatGPT)
- **Status:** `DONE`
- **Scope:** `lib/game/interaction/**`, `lib/game/tent_interior_stage.dart`, `lib/ui/game/grow_room_screen.dart`, `game_assets/runtime/data/growshop_equipment_mapping.json`, `docs/gameplay/INTERACTION_MATRIX.md`, zugehörige Tests unter `test/game/` & `test/ui/game/grow_room_screen_test.dart`.
- **Wichtig (Update nach `CHAR` `95e6bab`):** `WalkerCharacter` rendert nur noch `Modular3DCharacterSprite` und reicht **keinen** Kontext mehr an `C01CharacterSprite` weiter. Die Walk-to-target-Anbindung muss daher über den **3D-Charakter (`Modular3DCharacterSprite`) bzw. `WalkerCharacter.onInteraction`** laufen — **nicht** mehr über C01!
- **Direkt fertigstellen (1 Abschluss-Commit → `Status: DONE`):**
  1. **Analyzer-Fehler fixen:** In `test/game/tent_interior_stage_test.dart:131` steht `test(` statt `testWidgets(` → auf `testWidgets(` ändern.
  2. **3 rote Tests in `test/ui/game/grow_room_screen_test.dart` beheben:** Der feste `Future.delayed(Duration(milliseconds: 350))` in `lib/ui/game/grow_room_screen.dart:91-93` lässt 3 bestehende Tests scheitern (`exposes local climate readings...`, `health and stress use accessible labels...`, `emits tentZip, waterSplash and fanSwitch audio cues`), weil dort die Zelt-Interaktion sofort nach Tap/`pump` erwartet wird. Im Zelt-Close-up (`GrowRoomScreen`) ohne Laufweg `Duration.zero` bzw. injizierbaren `onWalkToTarget`-Adapter verwenden (echter Laufweg läuft über `WalkerCharacter.onInteraction` + 3D-Charakter-`animationActionId` in begehbaren Szenen).
  3. **3D-Walk-to-target-Anbindung sauber dokumentieren/verdrahten:** In `docs/gameplay/INTERACTION_MATRIX.md` und `InteractionController`-Adapter klar auf `WalkerCharacter.onInteraction` / `Modular3DCharacterSprite` (statt C01) ausrichten.
- **Ergebnis:** Analyzer-Fehler durch `testWidgets` behoben und Zelt-Close-up auf Zero-Duration gesetzt; 3D-Szenen validieren `WalkerCharacter.onInteraction` und führen nach Ankunft `interactAfterArrival` mit der `Modular3DCharacterSprite`-Animation aus. Controller-Regression ergänzt.

---

## WORLD — S08-Verdrahtung & Comic-UI (ChatGPT)
- **Status:** `DONE` *(QM: Code & 6 Testsuiten lokal grün; `dart format` übernimmt Antigravity im Sammel-QM-Commit)*
- **Scope:** `lib/game/scene_manager.dart`, `lib/game/world_scene_stages.dart`, `lib/ui/game/city_map_screen.dart`, `lib/ui/settings/settings_screen.dart`, `lib/ui/onboarding/age_gate_screen.dart`, `lib/ui/onboarding/legal_notice_screen.dart`, `docs/world/SCENE_RUNTIME_INVENTORY.md`, zugehörige Tests unter `test/`.
- **Ergebnis:** `SceneManager` + City Map unterscheiden `playable`/`transition`/`locked`/`assetsMissing`, `S08_stadtpark` spielbar, `S07/S09/S10` gesperrt, Comic-UI + Tests + Runtime-Inventar ergänzt (`cdfb003`); lokal grün.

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
- **Status:** `DONE` *(QM: **30/30 Python-Tests grün**, CI `TTS · Runner and Backend Tests #28` & `TTS · Native CPU Engine Build #11` grün, manueller Benchmark-Lauf `#180` läuft aktiv)*
- **Scope:** `audio/voice_samples/**`, `.github/workflows/tts-*.yml`, `docs/tts/**`.
- **Ergebnis:** Model-Alias, BF16-Freigabe, Listening-Pack-Fixture, `[hmm]`-Probeclip, dynamische Threads & Composite/README-Auswertung umgesetzt (`34308b8`); 30/30 Tests grün.

---

## VM / Lokal (Antigravity — kein externer Chat)
- **CHAR-BLENDER:** `tools/character_factory/build_modular_glb.py` lokal mit Blender 4.2.21 auf stilisierte Comic-Proportionen, Smooth-Weights und Multi-Achs-Clips upgraden + `.glb` neu bauen & validieren (nach Nutzer-Go).
- **LEGACY-UI:** `home_screen.dart`, `shop_screen.dart` & `academy_shell_screen.dart` später gebündelt mit `widget_test.dart` & `a11y_audit_test.dart` bereinigen.
- **SEC-06:** `Pillow==13.0.0` (`GHSA-rr9w-vmjp-9cg9`, `ImageMath` ungenutzt) auf PyPI-Release `> 13.0.0` beobachten; nicht downgraden.
