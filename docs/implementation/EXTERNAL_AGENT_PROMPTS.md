# Externe Agenten-Prompts — Operations- & QM-Workflow (Stand 23.12.2026)

Basis: `main` @ `a36d7b3+`, `DEV · Build Pipeline #117` grün (Quality + Android-APK).
Plan & Ownership: `docs/implementation/MVP-Implementierungsplan.md` (Abschnitte 4–7).

## Operations- & Quality-Manager-Workflow (Antigravity + ChatGPT Free / Claude Free)

1. **Antigravity (Operations & Quality Manager / VM-Umgebung):**
   - Steuert Prioritäten, schneidet kleine, klar abgegrenzte Arbeitspakete für **ChatGPT Free** und **Claude Free** (max. 2–4 Dateien pro Chat, damit Free-Kontextlimits nicht gesprengt werden).
   - Übernimmt selbst komplexe Aufgaben, Multi-File-Refactors, **Blender-4.2.21-Builds**, lokale Flutter-/Python-Tests, `tool/check.dart`, Git-Integration und CI-Freigabe.
2. **Nutzer (Schnittstelle):**
   - Kopiert den jeweiligen Prompt + die genannten Dateien in ChatGPT Free / Claude Free und kopiert die Antwort (Code-Blöcke oder Unified Diff + Kurzreport) zurück an Antigravity.
   - *(Hinweis: Direktes automatisches Verteilen über den Sandbox-Browser ist in Remote-Sessions wegen fehlender Login-Übernahme & Cloudflare/Anti-Bot-Regeln nicht möglich.)*
3. **Antigravity (Review & Integration):**
   - Prüft jede externe Lieferung gegen Architektur, Guardrails (`tool/check.dart`), Formatierung, Analyzer, Tests und Coverage, integriert sie sauber auf `main` und aktualisiert den Plan.

| Paket | Empfohlener Agent | Task-IDs | Benötigte Dateien für Free-Chat | Status / Fokus |
| --- | --- | --- | --- | --- |
| **P1a** | **Claude Free** (Code-Patch) | CHAR-01 (3D Phase B – Renderer-Polish) | `glb_character_model.dart`, `modular_3d_character_sprite.dart`, `walker_character.dart`, `character_selection_screen.dart` | **SOFORT** – GLB-Cache, Normal-Cel-Shading, `Opacity(0.001, C01)` entfernen (Phase A & C sind bereits fertig!) |
| **P1b** | **Antigravity lokal (Blender 4.2.21)** | CHAR-01 (3D Phase B – Mesh/Rig/Clips) | lokal in VM (`tools/character_factory/build_modular_glb.py`) | **LOKAL** – stilisierte Cartoon-Proportionen, Smooth-Weights, Multi-Achs-Clips, `.glb`-Rebuild & Validierung |
| **P2** | **ChatGPT Free / Codex** | GAME-04-A01/A03/A04 | `growshop_catalog.json` (Auszug), `tent_interior_stage.dart`, `grow_room_screen.dart`, `walker_character.dart` | Interaktions-Vertrag (Walk→Action), Zelt-Equipment-Mapping mit Abhängigkeitsregeln, Smart-Controller-Regel |
| **P3** | **ChatGPT Free / Codex** | WORLD-03-A02/A03 | `scene_manager.dart`, `world_scene_stages.dart`, `my_app.dart` (Routing-Block) | `S08_stadtpark` verdrahten, `S07/S09/S10` sauber sperren, Comic-Stil-Lücken schließen, Legacy-Screens prüfen |
| **P4** | **ChatGPT Free** (Doku/Struktur) | AUDIO-02-A01 | `AUDIO_INVENTORY.md`, `AUDIO_SPEC.md` | Vollständige priorisierte Sound-Bedarfsmatrix (`AUDIO_NEEDS_MATRIX.md`) |
| **P5** | **ChatGPT Free / Codex** | SEC-06 (Dependabot #2 & Workflows) | `tool/assets/requirements.txt`, `.github/workflows/*.yml` | Wartung: `Pillow > 13.0.0` sobald auf PyPI (GHSA-rr9w-vmjp-9cg9) + Actions-Major-Versionen vereinheitlichen |

P1a, P2, P3, P4 und P5 betreffen disjunkte Dateien und können in beliebiger Reihenfolge bearbeitet werden.

---

## Gemeinsamer Vorspann (jedem Free-Chat-Prompt voranstellen)

```text
Projekt: GrowCrafter Academy (Flutter/Flame-Lernspiel, 2D-Adult-Comic/Cartoon-Stil, Game-First, 16:9-Querformat).
Charakter-Standard: Modular3DCharacterSprite (reiner Dart-GLB-Toon-Renderer via CustomPainter/drawVertices) ist bereits Standard (Phase A & C umgesetzt).
Harte Regeln:
- Strikte Konformität mit `very_good_analysis: 11.1.0`, `dart format`, `flutter analyze --no-fatal-infos` (0 Errors/Warnings) und `tool/check.dart`.
- Keine neuen Packages, keine hartcodierten sichtbaren UI-Strings ohne l10n (oder begründetes `// l10n-ignore:`), keine Bild-/Audio-Dateien verändern.
- Keine bestehenden Tests löschen oder schwächen; Coverage-Gate und WCAG AA (48 dp Touch-Targets, Kontrast) einhalten.
Ausgabeformat (wichtig für Free-Account ohne Repo-Push):
- Wenn du keinen direkten Repo-Zugriff hast: Gib für jede geänderte Datei entweder einen sauberen Unified Diff ODER die vollständige neue Datei im Codeblock mit exaktem Pfad aus + am Ende einen kurzen 5-Punkte-Report (geänderte Pfade, Zusammenfassung, neue/geänderte Tests, offene Risiken, nächster Schritt).
- Wenn du direkten Repo-Zugriff hast: Direkt auf `main` committen (keine PRs, kein Force-Push) und Report im Format von Abschnitt 5 des MVP-Plans liefern.
```

---

## P1a — Claude Free · CHAR-01 Phase B (3D-Renderer-Polish & C01-Altlast raus)

**Dateien beilegen:** `lib/game/character/glb_character_model.dart`, `lib/game/character/modular_3d_character_sprite.dart`, `lib/game/walker_character.dart`, `lib/ui/onboarding/character_selection_screen.dart`

```text
Task: CHAR-01 Phase B (Renderer-Polish auf Basis der fertigen Phase A & C).
Kontext: Modular3DCharacterSprite, CharacterWardrobeModels, PlayerControlMode (3 Modi) und CharacterDesignerScreen sind bereits umgesetzt und live.
Ziele (genau 3 gezielte Verbesserungen):
1. GLB-Cache in `GlbCharacterModel.load(assetPath)`: Statischen Future-Cache (`Map<String, Future<GlbCharacterModel>>`) einbauen, damit `modular_humanoid_v1.glb` (1,79 MB) nur einmal pro Asset-Pfad geparst wird; bei Fehler aus dem Cache entfernen, plus `clearCacheForTesting()`.
2. Echtes 2-stufiges Cel-Shading nach Flächennormalen in `_HumanoidPainter` (`modular_3d_character_sprite.dart`): Statt Höhenband-Shading die transformierte Dreiecks-Normale gegen eine feste Comic-Lichtquelle (z. B. oben-links-vorne) per Skalarprodukt berechnen und in 2 klare matte Toon-Stufen (Licht/Schatten) quantisieren — dunkle Außenkontur `#2C221E` und `chestBadge`-Projektion bleiben erhalten.
3. Unsichtbaren `Opacity(opacity: 0.001, child: C01CharacterSprite(...))`-Workaround in `walker_character.dart` und `character_selection_screen.dart` sauber entfernen, ohne `Key('c01-walker-character')` / `Key('c01-character-preview-viewport')` oder bestehende Widget-Tests zu brechen (`C01CharacterSprite`-Datei selbst für Alt-Tests unangetastet lassen).
Tests: Unit-Test für GLB-Cache (ein Load bei 2 parallelen Aufrufen) + bestehende Phase-A-/Character-Selection-Tests grün halten.
Nicht anfassen: Routing, Shop, Audio, `build_modular_glb.py`, Bild-Assets.
```

## P2 — ChatGPT Free / Codex · GAME-04 Interaktion & Zelt-Equipment

**Dateien beilegen:** `lib/game/tent_interior_stage.dart`, `lib/ui/game/grow_room_screen.dart`, `game_assets/runtime/data/growshop_equipment_mapping.json` (und Auszug `growshop_catalog.json`)

```text
Task: GAME-04-A01, A03, A04 (A02 Shop-UI existiert, nur Lücken schließen).
Source of Truth: `game_assets/runtime/data/growshop_catalog.json`, `seedshop_catalog.json`, `docs/product/GROWSHOP_PRODUKTE.md`, `SEEDSHOP_PRODUKTE.md`. Keine zweite Produktliste.
Ziel:
1. `lib/game/interaction/`: `InteractionDefinition` (actionId, sceneId, targetId, prerequisites, result, saveMutation, audioCueId, animationActionId) + `InteractionController`: Tap → Walk-to-target → Aktion erst nach Ankunft (`playAction` auf dem 3D-Walker); Doppel-Tap, Abbruch, Screenwechsel, gesperrte Aktion mit lokalisiertem Grund.
2. Interaktionsmatrix `docs/gameplay/INTERACTION_MATRIX.md` für die MVP-Hotspots (S01, S02, S03, S04/Growzelt).
3. Equipment-Mapping `game_assets/runtime/data/tent_equipment_map.json` (oder Erweiterung von `growshop_equipment_mapping.json`): productId → equipmentSlot (tent, light, exhaust_fan, carbon_filter, duct, pot, substrate, controller, meter, post_harvest) → anchorId → runtimeAssetId|null. Zelt-Darstellung in `tent_interior_stage.dart` / `grow_room_screen.dart` rein aus GameState-Inventar ableiten; fehlende Assets = neutraler beschrifteter Platzhalter; Abhängigkeiten (Schlauch nur bei Lüfter+Filter, Filter oben am Gestänge) als Datenregeln.
4. Realismus: Pflanzenzustand nur im geöffneten Zelt sichtbar, außer Smart-Grow-Controller im Inventar (dann Warn-Benachrichtigungen über bestehenden Reminder-/SmartMonitor-Service).
Tests: Katalog-ID-Stabilität, Unlock/KCanG, Kauf/Coins, Equip/Unequip, Save/Load, Mapping-Validierung, Reihenfolge Walk→Action, Controller-Benachrichtigung.
Nicht anfassen: `city_map_screen.dart`, `world_stage_screen.dart`, `scene_manager.dart`, `my_app.dart`, Charakter-Renderer, Bild/Audio.
```

## P3 — ChatGPT Free / Codex · WORLD-03 Szenen-Verdrahtung & Comic-Konsistenz

**Dateien beilegen:** `lib/game/scene_manager.dart`, `lib/game/world_scene_stages.dart`, `lib/ui/game/city_map_screen.dart` (Auszug)

```text
Task: WORLD-03-A02, A03.
Ziel:
1. Prüfen, ob Legacy `lib/ui/home/home_screen.dart` und `lib/ui/shop/shop_screen.dart` noch im echten Spiel erreichbar sind; wenn nicht, sauberen Entfernungsplan (inkl. Tests) liefern.
2. Szenen-Inventar `docs/world/SCENE_RUNTIME_INVENTORY.md` auf Basis von `game_assets/runtime/scenes/` + `manifest.json` (S01 298, S02 124, S03 294, S04 89, S05 76, S06 72, S08 163; S07/S09/S10 ohne `_OK`).
3. `SceneManager`-Status je `SceneId`: `playable | transition | locked | assetsMissing`. `S08_stadtpark` (163 Runtime-Assets vorhanden) sauber verdrahten; `S07/S09/S10` als sauber gesperrt ohne Fake-Hintergrund.
4. Comic-Stil-Konsistenz: Verbleibende Material-Default-Elemente in Settings, Age-Gate und Shop-Screens auf `lib/ui/comic/` umstellen.
Tests: Start-Routing, Rückkehrkontext, Status je Szene, 360×800 & 1280×720 ohne Overflow, Touch-Targets ≥ 48 dp.
Nicht anfassen: `lib/core/economy/**`, Charakter-Renderer, Audio, Workflows.
```

## P4 — ChatGPT Free · AUDIO-02 Sound-Bedarfsmatrix

**Dateien beilegen:** `docs/assets/AUDIO_INVENTORY.md`, `docs/assets/AUDIO_SPEC.md`

```text
Task: AUDIO-02-A01 (nur Dokumentation, kein Code, keine Downloads).
Ziel: `docs/assets/AUDIO_NEEDS_MATRIX.md` mit Tabelle:
soundId | Szene | Auslöser | Kategorie (UI/Interaktion/Gerät/Schritte/Ambience-später) | Prio (MVP-P0/später) | Dauer | Varianten | Stilziel | Status (vorhanden/QA/freigegeben/fehlt) | bestehende Datei | Produktionsmethode.
Regeln: vorhandene 14 QA-Datensätze einordnen, keine Duplikate; Laminat/Kies = später; Zusammenfassung oben (Zähler P0 vorhanden/fehlt); am Ende Abschnitt „Entscheidungen für Nutzer“.
```

## P5 — ChatGPT Free / Codex · SEC-06 Sicherheitslücke (Pillow GHSA-rr9w-vmjp-9cg9) & Workflow-Hygiene

**Dateien beilegen:** `tool/assets/requirements.txt`, relevante `.github/workflows/*.yml`

```text
Task: SEC-06 (Dependabot #2 / Wartung, nicht release-blockierend).
Befund (Stand 23.12.2026):
- Betroffen: `Pillow==13.0.0` in `tool/assets/requirements.txt` (nur Offline-Python-Asset-Tooling, NICHT Teil der App).
- Advisory: `GHSA-rr9w-vmjp-9cg9` / `CVE-2026-137940` (medium/moderate, CVSS 4.0 `5.7`, CWE-190: `ImageMath` Division/Modulo-Overflow bei präparierten Mode-`I`-TIFFs).
- Aktuell: `ImageMath` wird im Repo 0× genutzt; PyPI latest ist noch `13.0.0` (Upstream-Fix in `python-pillow/Pillow#10641` gemerged, Release > `13.0.0` steht aus).
- WICHTIG: Niemals auf `Pillow <= 12.3.0` downgraden (kritische/hohe CVEs).
Ziel:
1. Sobald ein gepatchtes Pillow-Release `> 13.0.0` auf PyPI erscheint: `tool/assets/requirements.txt` anheben; sonst `ImageMath`-Nutzung = 0 prüfen und auf `13.0.0` lassen.
2. Uneinheitliche GitHub-Actions-Major-Versionen in `.github/workflows/*.yml` vereinheitlichen (`actions/checkout`, `actions/upload-artifact`, `actions/setup-python`) und `actions/download-artifact >= 4.1.3` sicherstellen (`GHSA-cxww-7g56-2vh6`).
Nicht anfassen: `lib/**`, `pubspec.yaml`, Bild-/Audio-Assets.
```

---

## Rückmeldung an Antigravity (QM-Gate)
Antwort/Diff/Report des Free-Chats einfach hier in den Antigravity-Chat kopieren. Antigravity übernimmt Einbau, `dart format`, `flutter analyze`, `dart run tool/check.dart`, Tests, Commit auf `main` und Status-Update im Plan.
