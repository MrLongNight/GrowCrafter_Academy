# Externe Agenten-Prompts — nächste MVP-Pakete (Stand 23.12.2026)

Basis: `main` @ `79127ac`, `DEV · Build Pipeline #117` grün (Quality + Android-APK).
Plan & Ownership: `docs/implementation/MVP-Implementierungsplan.md` (Abschnitte 4–6).
Prüfung jeder Lieferung erfolgt anschließend durch Antigravity (Koordination).

| Paket | Agent | Task-IDs | Abhängigkeit |
| --- | --- | --- | --- |
| P1 | **Claude** (Repo-Zugriff, Code) | CHAR-01-A01/A02/A03 | keine |
| P2 | **ChatGPT Codex** (Repo-Zugriff, Code) | GAME-04-A01/A03/A04 | nutzt `playAction`-Vertrag aus P1 nur als Interface |
| P3 | **ChatGPT Codex** | WORLD-03-A02/A03 | keine |
| P4 | **ChatGPT** (Deep Research, Doku) | AUDIO-02-A01 | keine |
| P5 | **ChatGPT Codex** (Repo-Zugriff, Wartung) | SEC-06 (Dependabot #2 / Pillow & Actions-Hygiene) | wartet auf Pillow-Release > 13.0.0 |

P1–P5 können parallel laufen (disjunkte Dateien).

---

## Gemeinsamer Vorspann (jedem Prompt voranstellen)

```text
Repository: github.com/MrLongNight/GrowCrafter_Academy, Branch main (direkt committen, kein Force-Push, keine PRs).
Projekt: Flutter/Flame-Lernspiel, 2D-Adult-Comic/Cartoon-Stil, Game-First (Spieler erledigt alles mit seinem Charakter in der Spielwelt).
Lies zuerst: docs/implementation/MVP-Implementierungsplan.md (Abschnitte 3–6) und arbeite NUR in den dort für deine Task-ID erlaubten Pfaden.
Harte Regeln:
- Vor jedem Commit lokal grün: `dart format --output=none --set-exit-if-changed .`, `flutter analyze --no-fatal-infos` (0 Errors/Warnings), `dart run tool/check.dart` (0 Verstöße), betroffene `flutter test`-Suites. Coverage-Gate (Core ≥ aktueller Wert) und WCAG-AA nicht absenken.
- Keine neuen Packages ohne Begründung, keine hartcodierten UI-Strings ohne l10n (DE/EN ARB), keine Bild-/Audio-Assets erzeugen oder verändern.
- Keine Tests löschen/skippen, um grün zu werden.
- Kleine, thematische Commits mit Präfix `feat(<task-id>)`/`fix(<task-id>)`.
Abschluss-Pflicht (Status-Update):
1. In docs/implementation/MVP-Implementierungsplan.md AUSSCHLIESSLICH deine Zeile in Abschnitt 4 aktualisieren (Status: REVIEW, letzter Stand mit Commit-SHA) und eine Zeile im Journal (Abschnitt 8) anhängen.
2. Report im Format von Abschnitt 5 (8 Pflichtfelder) als Antwort ausgeben. Niemals ABGENOMMEN setzen.
```

---

## P1 — Claude · CHAR-01 Charakter-Animationssystem

```text
Task: CHAR-01-A01..A03 (siehe Plan Abschnitt 6).
Ausgangslage: Zwei parallele Pfade existieren:
 (a) 2D-C01-Rig: lib/game/c01_character_sprite.dart, lib/game/c01_animation.dart, game_assets/C01_character-male_import_package/ (Rig-JSON aktiv),
 (b) 3D-Modular: tools/character_factory/build_modular_glb.py → game_assets/.../modular_humanoid_v1.glb, Modular3DCharacterSprite, CharacterDesignerScreen.
Bekannte Mängel aus Review: GlbCharacterModel.load() ohne Cache; Opacity(0.001, C01CharacterSprite)-Hack in lib/ui/onboarding/character_selection_screen.dart (~Z.338); harte 1.0-Gewichte; Shading über Höhenbänder statt Normalen.
Ziel:
1. Einheitliches Interface `CharacterAnimator` mit `playAction(String actionId, {ActionContext? context})`, `setLocomotion(idle|walk, facing)`, Stream/Callback `onActionComplete`. Beide Renderer (2D/3D) implementieren es; 2D bleibt MVP-Standard, 3D hinter Flag.
2. Datengetriebene Clip-Bibliothek (JSON unter game_assets/runtime/characters/C01_character-male/clips/): idle, walk, face_target, interact_reach, inspect, use_tool, water, plant_seed, harvest, carry_place, celebrate, react. Clips aus wiederverwendbaren Teilbewegungen (reach, grip, lean, squat, weight_shift). Felder: durationMs, loop|oneShot, keyframes, easing, blendInMs, interruptible.
3. Priorität: One-shot > Locomotion; nach Ende Rückkehr in vorherigen Zustand; Abbruch bei Screenwechsel/Pause/AppLifecycle; Reduced Motion → statische Schlüsselpose.
4. GLB-Cache (einmal laden, Futures teilen) und Entfernen des Opacity-Hacks ohne Darstellungsänderung.
5. Datei docs/character/ACTION_IDS.md: Tabelle actionId → Clip → erwarteter Gameplay-Trigger (für GAME-04).
Tests: Clip-Parser, Zustandsautomat (Priorität/Rückkehr/Abbruch/ReducedMotion), Cache (ein Load), Golden/Widget-Test Charakterauswahl unverändert.
Abnahme: siehe Plan CHAR-01 „Abnahme“. Nicht anfassen: Routing, Shop, Audio, Bild-Assets.
```

## P2 — ChatGPT Codex · GAME-04 Interaktion & Zelt-Equipment

```text
Task: GAME-04-A01, A03, A04 (A02 Shop-UI existiert, nur Lücken schließen).
Source of Truth: game_assets/runtime/data/growshop_catalog.json, seedshop_catalog.json, docs/product/GROWSHOP_PRODUKTE.md, SEEDSHOP_PRODUKTE.md. Keine zweite Produktliste.
Ziel:
1. lib/game/interaction/: `InteractionDefinition` (actionId, sceneId, targetId, prerequisites, result, saveMutation, audioCueId, animationActionId) + `InteractionController`: Tap → Walk-to-target → Aktion erst nach Ankunft; Doppel-Tap, Abbruch, Screenwechsel, gesperrte Aktion mit lokalisiertem Grund. Animation nur über abstraktes Interface `CharacterAnimator.playAction` (falls P1 noch nicht gemerged: lokales Interface + Fake im Test, gleiche Signatur wie in docs/character/ACTION_IDS.md bzw. Plan).
2. Interaktionsmatrix docs/gameplay/INTERACTION_MATRIX.md für alle aktuellen MVP-Hotspots (S01, S02, S03, S05 Growzelt).
3. Equipment-Mapping game_assets/runtime/data/tent_equipment_map.json: productId → equipmentSlot (tent, light, exhaust_fan, carbon_filter, duct, pot, substrate, controller, meter, post_harvest) → anchorId → runtimeAssetId|null. Zelt-Darstellung in lib/game/tent_interior_stage.dart / grow_room_screen.dart rein aus GameState-Inventar ableiten; fehlende Assets = neutraler, beschrifteter Slot-Platzhalter. Abhängigkeiten (Schlauch nur bei Lüfter+Filter, Filter oben am Zeltgestänge) als Regeln im Mapping.
4. Realismus: Pflanzenzustand nur sichtbar, wenn Spieler im Zelt ist, außer Smart-Grow-Controller im Inventar (dann Warn-Benachrichtigungen Temperatur/Feuchte über bestehenden Notification-Service).
Tests: Katalog-ID-Stabilität, Unlock/KCanG, Kauf/Coins, Equip/Unequip, Save/Load, Mapping-Validierung (jede productId existiert), Reihenfolge Walk→Action, Controller-Benachrichtigung.
Nicht anfassen: city_map_screen.dart, world_stage_screen.dart, scene_manager.dart, my_app.dart, Charakter-Renderer, Bild/Audio.
```

## P3 — ChatGPT Codex · WORLD-03 Game-First-Start & Szenen-Verdrahtung

```text
Task: WORLD-03-A02, A03.
Ziel:
1. App-Start (nach Age-Gate/Onboarding) direkt in CityMapScreen bzw. letzte Szene; HomeScreen-Statistiken in In-Game-HUD/Tablet-Overlay (lib/ui/comic/) überführen, ohne Funktionsverlust. Legacy lib/ui/home/home_screen.dart und lib/ui/shop/shop_screen.dart: prüfen, ob noch erreichbar; wenn nicht, entfernen inkl. Tests (im Report auflisten).
2. Szenen-Inventar docs/world/SCENE_RUNTIME_INVENTORY.md aus game_assets/runtime/scenes/ + manifest.json (S01 298, S02 124, S03 294, S04 89, S05 76, S06 72, S08 163; S07/S09/S10 ohne _OK).
3. SceneManager-Status je SceneId: playable | transition | locked | assetsMissing. S08_stadtpark verdrahten; S07/S09/S10 als sauber gesperrt ohne Fake-Hintergrund.
4. Comic-Stil-Konsistenz: Settings, Age-Gate, Shop-Screens auf Komponenten aus lib/ui/comic/ umstellen, wo noch Material-Default-Look.
Tests: Start-Routing, Rückkehrkontext, Status je Szene, 360×800 & 1280×720 ohne Overflow, Touch-Targets ≥ 48 dp.
Nicht anfassen: lib/core/economy/**, Charakter-Renderer, Audio, Workflows.
```

## P4 — ChatGPT (Deep Research) · AUDIO-02 Sound-Bedarfsmatrix

```text
Task: AUDIO-02-A01 (nur Dokumentation, kein Code, keine Downloads).
Eingaben (aus Repo lesen oder vom Nutzer anhängen lassen): docs/assets/AUDIO_INVENTORY.md, docs/assets/AUDIO_SPEC.md, docs/gameplay/INTERACTION_MATRIX.md (falls vorhanden), Liste game_assets/audio/sfx/ (225 Dateien).
Ziel: docs/assets/AUDIO_NEEDS_MATRIX.md mit Tabelle: soundId | Szene | Auslöser | Kategorie (UI/Interaktion/Gerät/Schritte/Ambience-später) | Prio (MVP-P0/später) | Dauer | Varianten | Stilziel | Status (vorhanden/QA/freigegeben/fehlt) | bestehende Datei | Produktionsmethode.
Regeln: vorhandene 14 QA-Datensätze und 225 sfx-Dateien zuordnen, keine Duplikate; Laminat/Kies = später; Zusammenfassung oben (Zähler P0 vorhanden/fehlt). Am Ende Liste „Entscheidungen für Nutzer“.
Status-Update wie im Vorspann (AUDIO-02-Zeile → REVIEW).
```

## P5 — ChatGPT Codex · SEC-06 Sicherheitslücke (Pillow GHSA-rr9w-vmjp-9cg9) & Workflow-Hygiene

```text
Task: SEC-06 (Dependabot #2 / Wartung, nicht release-blockierend).
Befund (Stand 23.12.2026):
- Betroffen: `Pillow==13.0.0` in `tool/assets/requirements.txt` (nur Offline-Python-Asset-Tooling, NICHT Teil der Flutter-/Android-App).
- Advisory: `GHSA-rr9w-vmjp-9cg9` / `CVE-2026-137940` (medium/moderate, CVSS 4.0 `5.7`, veröffentlicht 22.12.2026, CWE-190: `ImageMath`-Integer-Division/Modulo-Overflow bei präparierten Mode-`I`-TIFFs → SIGFPE).
- Aktueller Status: `ImageMath` wird im Repo 0× genutzt. Auf PyPI ist `13.0.0` noch die neueste Version (`first_patched_version: null`; Upstream-Fix in `python-pillow/Pillow#10641` gemerged, Release > `13.0.0` steht noch aus).
- WICHTIG: Niemals auf `Pillow <= 12.3.0` downgraden (dort liegen kritische/hohe CVEs).
Ziel:
1. PyPI prüfen (`python3 -m pip index versions Pillow`). Sobald ein gepatchtes Release `> 13.0.0` verfügbar ist: `Pillow==...` in `tool/assets/requirements.txt` anheben und alle Asset-Tooling-Tests ausführen (`python3 -m unittest discover -s tool/assets -p 'test_*.py'`). Falls noch kein Release `> 13.0.0` erschienen ist: `rg -n "ImageMath" tool/ tools/ audio/ .github/` prüfen (muss 0 Treffer liefern), Status dokumentieren und Pillow auf `13.0.0` belassen.
2. Uneinheitliche GitHub-Actions-Major-Versionen in `.github/workflows/*.yml` vereinheitlichen (`actions/checkout@v4`/`v5`, `actions/upload-artifact@v4`/`v6`, `actions/setup-python@v5`/`v6`) und sicherstellen, dass `actions/download-artifact` auf `>= 4.1.3` auflöst (`GHSA-cxww-7g56-2vh6`).
3. `dart run tool/check.dart` und `python3 -m unittest discover -s tool/assets -p 'test_*.py'` grün nachweisen; Ergebnis im Journal von `docs/implementation/MVP-Implementierungsplan.md` (Abschnitt 8) anhängen und Report im Format von Abschnitt 5 (8 Pflichtfelder) liefern.
Nicht anfassen: `lib/**`, `pubspec.yaml`, Bild-/Audio-Assets, `tool/assets/*.py` (außer wenn ein Pillow-Upgrade eine kleine API-Anpassung erfordert).
```

---

## Rückmeldung an Antigravity
Report (Abschnitt 5) + Commit-SHAs in diesen Chat kopieren. Antigravity prüft Diff, lokale Tests, `tool/check.dart` und CI-Run auf demselben SHA und setzt danach den Status.
