# Aktive Umsetzungs-Tasks (Arbeitsvorrat & QM-Board)

> **Planung:** [`MVP-Implementierungsplan.md`](MVP-Implementierungsplan.md) · **Umsetzung & Status:** ausschließlich diese Datei.
>
> **Schlanker Workflow (ohne Bürokratie):**
> - **Branch & Commits:** Direkt auf `main`, **keine PRs**, kein Force-Push. **1 gesammelter Commit pro Task-ID**.
> - **Pflicht-Commit-Präfix:** Immer `[<TASK-ID>] ...` (z. B. `[DEV-01] ...`, `[GAME-01] ...`). Das ist das primäre Fertig-Signal für Antigravity — selbst wenn `TASKS.md` nicht editiert wird, erkennt die QM-Prüfung die Task-ID sofort im `git log`.
> - **2-Stufen-Status:**
>   - `OPEN` = bereit im Arbeitsvorrat (Spezialist nimmt die nächste `OPEN`-Aufgabe seiner Lane).
>   - `IN_PROGRESS` = in Arbeit.
>   - `READY_FOR_QM` = vom Spezialisten erledigt (optional hier setzen; `[TASK-ID]` im Commit reicht als Trigger).
>   - `REWORK` = QM hat Fehler/Lücken gefunden (kurzer Befund steht direkt darunter).
>   - `DONE (QM)` = **setzt ausschließlich Antigravity** nach Prüfung (Diff, Tests, CI, ggf. Screenshots).
> - **Globale Code-Regeln:** `very_good_analysis: 11.1.0`, `dart format`, keine neuen Packages, keine Tests löschen/skippen, keine sichtbaren UI-Strings ohne l10n (`DE`/`EN`) oder `// l10n-ignore:`, keine Nutzer-Fragen in `.md`-Dateien parken (nur im Chat).
> - **Audio-Grundsatz:** Stil = realistisch/natürlich. Download (CC0 / sauber dokumentiertes CC-BY) zuerst; Eigenproduktion nur Plan B nach dokumentierter Suche. QA-Hörproben sind **keine Blocker** und immer **gebündelt pro Szene/Kategorie**.

---

## Lane `DEV` — CI, Visual-QA & Repo-Hygiene (ChatGPT)

### `DEV-01` · `P0` · `REWORK` — Screenshot-Harness härten & S02-Ladebug fixen
- **Scope:** `lib/ui/shop/seedshop_screen.dart`, `test_screenshots/capture_screens_test.dart`, `test_screenshots/screenshot_harness.dart`.
- **Problem:** In CI Run `#173` (`51844112114`) zeigt `s02_seedshop.png` (27 KB) nur den `CircularProgressIndicator`.
- **QM-Befund (`0b40f0b8`, CI `51869895048`):** Parallelisierung (`Future.wait`) und harter Fehler bei Spinner/Timeout sind gut — **aber** `60 × 25 ms` reale Wartezeit sind nur **~1,5 s** (die Fehlermeldung zeigt fälschlich `3000 ms`). Deshalb laufen in der CI jetzt **beide** Screens (`s01_growshop` und `s02_seedshop`) in den Timeout.
- **Nacharbeit:**
  1. In `test_screenshots/capture_screens_test.dart` (`setUpAll`) die großen JSONs vorwärmen (analog `dmi_shops_screen_test.dart`: `growshop_catalog.json`, `growshop_equipment_mapping.json`, `equipment_frames_index.json`, `seedshop_catalog.json`, `seedshop_strain_mapping.json`, `S01_growshop_layout.json`, `S02_seedshop_layout.json`, `starter_setup.json`) **und** in `_waitForFinder()` ein echtes `Stopwatch`-Timeout (z. B. `10 s` Wall-Time) statt `maxAttempts * 50` verwenden.
  2. Prüfen, dass `Visual · Stage A Screenshots` komplett grün durchläuft und echte `s01_growshop.png` / `s02_seedshop.png` (> 500 KB) erzeugt.

### `DEV-02` · `P1` · `OPEN` — C01-2D-Altlasten & alte Workflows aufräumen
- **Scope:** Alte 2D-C01-Sprites, `c01_*.dart`, 3 alte C01-Workflows (`.github/workflows/assets-approve-character.yml`, `assets-c01-two-pass-candidates.yml`, `assets-normalize-c01-masters-webp.yml`), `.github/workflows/dev-build-pipeline.yml`, ggf. ungenutzte Legacy-Screens (`home_screen`/`shop_screen`).
- **Aufgabe:**
  1. Prüfen, welche 2D-C01-Dateien/Sprites/Workflows noch referenziert werden; alles vollständig Ungenutzte sauber entfernen (keine `.trigger`-Dateien anfassen).
  2. In `dev-build-pipeline.yml` `concurrency` mit `cancel-in-progress: true` prüfen/ergänzen, damit alte Push-Runs nicht unnötig CI-Zeit blockieren.

### `DEV-03` · `P1` · `OPEN` — Stage-A Screenshot für geöffnetes Zelt (`s04_grow_room_open`)
- **Scope:** `test_screenshots/capture_screens_test.dart`, `test_screenshots/screenshot_harness.dart`.
- **Aufgabe:**
  1. Zusätzlichen Screen `s04_grow_room_open` (Zelt per Tap auf `tent-open` geöffnet, mit repräsentativem Starter-Equipment) ergänzen, damit die 514 Equipment-Frames im Zelt in CI visuell prüfbar sind.

---

## Lane `GAME` — Simulation, Balance & Core-Loop (ChatGPT)

### `GAME-01` · `P0` · `OPEN` — Simulations-Balance-Pass (71 % Todesrate fixen)
- **Scope:** `lib/core/sim/**`, `tool/sim_balance.dart`, `docs/quality/balance_report.md`, `docs/implementation/M3-simulation-status.md`, `test/core/sim/**`.
- **Problem:** Bei 200 Seeds sterben aktuell **71,0 %** bei `perfect`-Pflege und **70,5 %** bei `solid`-Pflege — der MVP-Kern-Grow ist praktisch unschaffbar.
- **Aufgabe:**
  1. Wasser-/Nährstoff-/Stress-/VPD-/Gesundheits-Koeffizienten in `lib/core/sim/**` justieren, bis `SimBalanceHarness` (200 Seeds) erreicht: `perfect` Todesrate **≤ 10 %**, `solid` **≤ 25 %**, `neglect` **≥ 80 %**.
  2. Deterministische Tests unter `test/core/sim/**` anpassen/erweitern, ohne Kernmechaniken abzuschalten.
  3. Kurznotiz in `docs/implementation/M3-simulation-status.md` ergänzen *(Antigravity prüft anschließend `dart run tool/sim_balance.dart` lokal)*.

### `GAME-02` · `P1` · `OPEN` — Economy- & Spieltempo-Balance prüfen
- **Scope:** `game_assets/runtime/data/starter_setup.json`, `lib/core/economy/**`, `docs/quality/balance_report.md`, zugehörige Tests unter `test/core/economy/**`.
- **Aufgabe:**
  1. Start-Coins, Starter-Setup-Kosten, Samenpreise, Job-Verdienst und Ernte-Belohnung durchrechnen: Kann ein neuer Spieler den ersten Durchlauf ohne Sackgasse finanzieren?
  2. Engpässe beheben und mit gezielten Unit-Tests absichern.

### `GAME-03` · `P1` · `OPEN` — First-5-Minutes-Onboarding (Guided First Grow)
- **Scope:** `lib/core/state/**`, `lib/ui/game/**`, `lib/l10n/**`, zugehörige Tests unter `test/`.
- **Aufgabe:**
  1. Schlanke, nicht-blockierende Onboarding-Checkliste für die ersten 5 Minuten (Samen kaufen → Zelt öffnen → Pflanze starten → erste Pflege → erster Kurs) mit DE/EN-l10n und Abschluss-Status im Savegame umsetzen.

---

## Lane `WORLD` — Szenen, Layout & Animationen (ChatGPT)

### `WORLD-01` · `P0` · `OPEN` — S02 Seedshop nach `DEV-01` visuell prüfen & feinschleifen
- **Scope:** `lib/game/seedshop_scene_stage.dart`, `lib/ui/shop/seedshop_screen.dart`, `game_assets/scenes/S02_seedshop/S02_seedshop_layout.json`, `test/game/**`, `test/ui/shop/**`.
- **Aufgabe:**
  1. Sobald `DEV-01` einen echten S02-Screenshot liefert: Proportionen, Tür-Occlusion, Walker-Polygon und Überlappung des kompakten Offers-Sheets mit den Hotspots prüfen und ggf. korrigieren.

### `WORLD-02` · `P1` · `REWORK` — S03/S04/S08 Szenen-Feinschliff (Walkable, Occlusion, Animation)
- **Scope:** `lib/game/world_scene_stages.dart`, `lib/ui/game/world_stage_screen.dart`, `lib/game/tent_interior_stage.dart`, `game_assets/scenes/S08_stadtpark/S08_stadtpark_layout.json`, zugehörige Tests unter `test/game/**`.
- **QM-Befund (`3075ee72`, CI `51869895048`):**
  1. `dart format` schlägt fehl in `test/game/world_scene_layer_composition_test.dart`.
  2. Test `S08 composes L2 and L3 layers` schlägt fehl: `world-stage-l2-patrol` height ist **`102.0`** (`0.34 × 300 px`), Assertion erwartet **`< 100`**. Assertion auf realistischen Wert (z. B. `<= 110`) oder Sprite-Höhe anpassen + Datei formatieren.

### `WORLD-03` · `P1` · `OPEN` — `S10_entsorgung` (133 importierte WebPs) für Runtime vorbereiten
- **Scope:** `game_assets/scenes/S10_entsorgung/**` (read-only), `lib/game/scene_manager.dart`, `pubspec.yaml`, zugehörige Tests unter `test/game/**`.
- **Aufgabe:**
  1. Prüfen, was zur Einbindung der bereits importierten 133 `S10_entsorgung`-WebPs in `AssetRegistry` / `WorldStageScreen` fehlt (inkl. `S10_processed_index.json`), und sauber verdrahten (Szene bleibt gemäß Unlock-Regel bis Entsorgungsbedarf gesperrt).

---

## Lane `ASSETS` — Asset-Pipeline & Keying (ChatGPT)

### `ASSETS-01` · `P1` · `OPEN` — `out_sh_t3_02` nachkeyen (Weißrahmen entfernen)
- **Scope:** `game_assets/sprites/equipment/frames/out_sh_t3_02_*.webp`, `game_assets/sprites/equipment/equipment_frames_index.json`. *(Ausnahme: genau diese 4 WebPs dürfen ersetzt werden.)*
- **Problem:** `game_assets/sprites/equipment/out_sh_t3_02__grid2x2__m_NEW.jpg` (`1152×864`) hat einen **18 px reinweißen Außenrahmen** rundum + **16 px Mittelkreuz-Trenner** (`x=568..583`, `y=424..439`), innen normales Magenta (`RGB [255, 10, 255]`).
- **Aufgabe:**
  1. Weißränder/Trenner der 4 Zellen auf `#FF00FF` füllen oder wegschneiden (18 px außen / 8 px innen), mit `tool/assets/two_pass_keyer.py` (`remove_key_two_pass(..., background='magenta_#FF00FF')`) freistellen und mit 6 px Rand trimmen.
  2. Die 4 WebPs ersetzen, `UNKEYED`-Hinweis in `equipment_frames_index.json` entfernen und Größen aktualisieren (kein Dart-Code nötig).

### `ASSETS-02` · `P1` · `OPEN` — S01-Pipeline-Findings in Import-Skripte überführen
- **Scope:** `docs/world/S01_PIPELINE_FINDINGS.md` (read-only), `tool/assets/**`.
- **Aufgabe:**
  1. Die in `S01_PIPELINE_FINDINGS.md` benannten Import-Gates in die Asset-Skripte übernehmen: harte Prüfung `total_assets == len(items)`, Abweisung veralteter L3-Referenzen und automatische Erkennung von Weißrahmen um Magenta-Sheets vor dem Keying (damit Fälle wie `out_sh_t3_02` künftig automatisch abgefangen werden).
  2. Python-Unit-Tests unter `tool/assets/test_*.py` ergänzen.

---

## Lane `AUDIO` — Sound-Beschaffung & Mix (ChatGPT / Claude)

### `AUDIO-01` · `P0` · `IN_PROGRESS` — 58 vorsortierte WAV-Kandidaten final prüfen & verarbeiten
- **Scope:** `docs/assets/AUDIO_SOURCE_SCREENING.md`, `docs/assets/AUDIO_NEEDS_MATRIX.md` (6-Spalten-Vertrag unverändert), `game_assets/audio/source_candidates/**`, `game_assets/audio/sfx/**`.
- **Stand (26.12.2026):** Metadata-/Provenienz-Audit (`cdecbad8`) fertig: alle **58/58 WAVs** gegen `SOURCE_CATALOG.csv` gematcht. **Noch offen:** lokale Lizenztexte (`licenses/sfx-kit/`, `licenses/soundkit/`) ergänzen, passende Treffer via `process_audio.py` als QA-OGG ableiten und `AUDIO_NEEDS_MATRIX.md` aktualisieren.
- **Aufgabe:**
  1. Fehlende Lizenzbelege vendorn (oder dokumentieren), bestätigte Kandidaten gegen konkrete `sound_id`-Zeilen in `AUDIO_NEEDS_MATRIX.md` zuordnen und über `process_audio.py` als QA-OGG erzeugen.

### `AUDIO-02` · `P0` · `OPEN` — Fehlende P0-Cue-Familien beschaffen & gebündelte Hörproben bauen
- **Scope:** `docs/assets/AUDIO_ASSET_ACQUISITION_PLAN.md`, `docs/assets/FREESOUND_SOURCES.md`, `docs/assets/AUDIO_NEEDS_MATRIX.md`, `game_assets/audio/**`.
- **Aufgabe:**
  1. Für alle nach `AUDIO-01` noch offenen P0-Cue-Familien passende Originalaufnahmen beschaffen (CC0 zuerst, sonst dokumentiertes CC-BY; Plan B erst nach dokumentierter Suche).
  2. Nach Abschluss pro Szene/Kategorie je **eine gebündelte Sammel-Hörprobe** (über `audio-qa-review-mix.yml`) erzeugen.

---

## Lane `CHAR` — 3D-Charakter & Steuerung (ChatGPT)

### `CHAR-02` · `P1` · `OPEN` — 30 neue Quaternius-UAL-Animationen an Spielaktionen anbinden
- **Scope:** `lib/game/character/**`, `lib/game/walker_character.dart`, `lib/game/gameplay_interaction.dart`, zugehörige Tests unter `test/game/**`.
- **Aufgabe:**
  1. Prüfen, welche der 30 neuen retargeteten Clips in `modular_humanoid_v1.glb` (`739a9be9` / `f79d9648`) sinnvoll auf echte Spielmomente (`idle`, `walk`, `run`, `inspect`, `water_plant`, `celebrate`, Warten/Interaktion) gemappt werden können, und fehlende Übergänge sauber verdrahten.

### `CHAR-03` · `P1` · `OPEN` — Kleiderschrank- & Touch-Steuerungs-Feinschliff
- **Scope:** `lib/ui/character/character_designer_screen.dart`, `lib/game/walker_character.dart`, `test/game/**`.
- **Aufgabe:**
  1. Anhand der neuesten Stage-A-Screenshots (`character_designer.png`) und der 3 Steuerungsmodi (`hybridTap`, `clickToActionOnly`, `floatingJoystick`) Proportionen, Lesbarkeit und Zielindikator-Verhalten prüfen und verfeinern.

---

## Nutzer-Lieferungen & optionale Hörprüfungen *(KEINE Blocker!)*
1. **P0 · Kurse & Fragenpools (Gemini):** DE/EN-Lerninhalte & Prüfungsfragen für Kerntracks **T1, T8, T9** nach `game_assets/runtime/content/` liefern.
2. **P1 · Fehlende MVP-Grafiken (Gemini):** Pflanzenwachstums-Sequenzen (`sprites/pflanzen/`), Ernte/UI, `S09_job_lager`-Bilder, 21 fehlende `sem*`-Equipment-Sheets, 9 fehlende `clone_*`-Sheets sowie lesbare Dateinamen für `seedshop_products` und `S07_balkon`.
3. **Optional · Audio-/TTS-Probehören:** Gebündelte Hörprobe pro Szene/Kategorie bzw. TTS-Benchmark `#180` (`vivian_all_variants.wav`) / nativer `qwen3-tts`-Lauf (`confirm_generation=true`).

---

## Abgeschlossen & QM-verifiziert (Kurzarchiv)
- **Runde 1 (`95e6bab`, `4b2ece5`, `cdfb003`, `5642cff`, `778e852`):** `DONE (QM)` — GLB-Cache/Cel-Shading, `InteractionController`, S08 spielbar, Basis-Audio-Matrix, TTS-Benchmark `#180`.
- **Runde 2 (`7d09a2f`, `bebe577`, `05a8129`, `f5fbe8f`, `7ade01c`, `6cd13ab`, `378fa1f`, `6fa08a6`):** `DONE (QM)` — 3D-Renderer/Blender-Upgrade, S01 auf 100 % + `S01_PIPELINE_FINDINGS.md`, 139-Cue-Audio-Matrix, Audio-RMS/Harvest/Footstep-Fixes, Voice-Katalog, natives `qwen3-tts`-Backend, `MVP_MISSING_ASSETS_SPEC.md`.
- **Asset-Import & Wiring (`68878bf`, `f5db0d6`, `8c1e415`, `dec6054`, `c2c668f`, `d8d1632`):** `DONE (QM)` — 128 Equipment-Sheets → 514 WebP-Frames, `S10_entsorgung` (133 WebP), `S08_stadtpark_layout.json`, Equipment-Frames an Shop & Zelt angebunden.
- **25.12. Batch (`3c350a7`, `49b08a3`, `abd86ff`, `b5cb349`, `8286357`, `ce08e7e`):** `DONE (QM)` — Quaternius-CC0-Charaktere + 2D-Ligne-Claire-Stil, S01 Bottom-Edge-Alignment, S02 datengetriebenes Layout + Offers-Sheet, Stage-A-Screenshot-Workflow (`DEV · Build Pipeline` `51844112114` komplett grün).
- **26.12. `CHAR-01` & UAL (`90d7d52c`, `739a9be9`, `0025b7f0`, `f79d9648`):** `DONE (QM)` — weiche kürzeste Drehung (`interpolateYawDegrees`) + `walker-target-indicator` (alle `CHAR-01`-Tests grün); Quaternius CC0 Universal Animation Library (30 retargetete Clips), `ASSETS · Build 3D Characters` (`51869895114`) grün, `modular_humanoid_v1.glb` neu gebaut.
