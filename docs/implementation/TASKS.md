# Aktive Umsetzungs-Tasks (Spezialisten-Board — Runde 2)

> **Planung:** [`MVP-Implementierungsplan.md`](MVP-Implementierungsplan.md) · **Umsetzung & Status:** ausschließlich diese Datei.
> **Globale Regeln (für alle Spezialisten):**
> - Repo `MrLongNight/GrowCrafter_Academy`, Branch `main` — direkt committen, **keine PRs**, kein Force-Push.
> - **Genau 1 gesammelter Commit pro Task** (Code + Tests + Status-Update in dieser Datei zusammen).
> - Strikte `very_good_analysis: 11.1.0`-Konformität, keine neuen Packages, keine Bild-/Audio-Dateien ändern, keine Tests löschen/skippen, keine hartcodierten sichtbaren UI-Strings ohne l10n (`DE`/`EN`) oder begründetes `// l10n-ignore:`.
> - Strikt innerhalb des eigenen `Scope` bleiben. Nach Erledigung hier `Status: DONE` + 1–2 Zeilen Ergebnis eintragen.
> - **Keine Nutzer-Fragen in Dateien parken:** Offene Entscheidungen niemals als Fragen-Block in Markdown-Dateien ablegen — die werden ausschließlich im Chat geklärt.
> - **Audio-Grundsatz (entschieden):** Stil = **realistisch/natürlich**; Quelle = **egal** (CC0 oder generiert, Hauptsache gute Qualität); QA-Hörfreigaben sind **keine Blocker**; Probehören immer **gebündelt pro Szene/Kategorie**.

---

## Runde 1 — Abgeschlossen & QM-verifiziert
- **CHAR (`95e6bab`):** `DONE` — GLB-Cache, Normalen-Cel-Shading, C01-Hack entfernt, 4 Testsuiten grün.
- **GAME (`d8e8f4e`, `4b2ece5` + QM-Fix `Future.value()`):** `DONE` — `InteractionController` (3D-Walker/`onInteraction`), `INTERACTION_MATRIX.md`, Slot-Abhängigkeiten, 26/26 Tests grün.
- **WORLD (`cdfb003`):** `DONE` — `SceneManager`-Status, `S08_stadtpark` spielbar, `S07/S09/S10` gesperrt, Comic-UI, 6 Testsuiten grün.
- **AUDIO (`5642cff`):** `DONE` — Finale `AUDIO_NEEDS_MATRIX.md` (14 P0-QA-Dateien vorhanden, 0 neue P0-Dateien nötig, 39 gesamt).
- **TTS (`34308b8`, `778e852`):** `DONE` — 30/30 Tests grün; Benchmark-Lauf `#180` (`51421048855`) mit **37/37 Jobs erfolgreich** (Artifact `17700904376` zur Hörprüfung bereit).

---

## P0 · CHAR — 3D-Charakter-Renderer fixen (APK #128 Screenshots)
- **Status:** `DONE`
- **Scope:** `lib/game/character/glb_character_model.dart`, `lib/game/character/modular_3d_character_sprite.dart`, `lib/ui/onboarding/character_selection_screen.dart`, `lib/ui/character/character_designer_screen.dart`, zugehörige Tests unter `test/`.
- **Problem (Screenshots `010138`, `010247`, `010434`, `010545`, `010550`):** Der 3D-Charakter rendert als komplett schwarzer, löchriger Wireframe-Klumpen und schwebt in allen Szenen über seinem Schatten.
- **Ursache & Aufgabe:**
  1. **Wireframe-Bug (`glb_character_model.dart:559`, `modular_3d_character_sprite.dart:530-549`):** `modular_humanoid_v1.glb` hat getrennte/ungeteilte Vertices (`verts > tris`, z. B. 395 Verts / 268 Tris). Deshalb markiert `_boundaryEdges` fast jede innere Dreieckskante als Rand und malt `2 px` `#2C221E` über den gesamten Körper. Fix: Vertices für `_boundaryEdges` über gerundete `(x,y,z)`-Positionen verschweißen (bzw. nur echte Silhouetten-/Faltkanten zeichnen) und Strichstärke an Figuren-Skalierung koppeln.
  2. **Schweben (`modular_3d_character_sprite.dart:459-473`):** `offsetY = 110 - (minY + maxY) * 0.5 * fitScale` zentriert vertikal statt die Füße (`maxY`) am Schatten-Oval (`y = 207`) auszurichten. Fix: `maxY` fest auf Fußlinie `y = 207` verankern.
  3. **Onboarding/Wardrobe-UI:** In `character_selection_screen.dart:328` verdeckt das Pill-Label `SPIELBARER CHARAKTER` den Kopf, und das Podest zeigt 2 überlappende Ellipsen. Im Kleiderschrank (`010247`) ist der 5. Tab abgeschnitten (Scroll-Hinweis/Layout prüfen).
  4. Unit-Test ergänzen: verschweißtes `_boundaryEdges` unterdrückt Innenkanten bei gesplitteten Vertices; Füße liegen auf `y = 207`.
- **Ergebnis:** GLB-Outline-Kanten werden positionsbasiert verschweißt; Strichstärke skaliert mit dem Modell und die Füße sitzen exakt auf der Schattenlinie `y = 207`. Onboarding-Pill/Podest und horizontaler Wardrobe-Tab-Scrollindikator angepasst; Regressionstests für Split-Vertices und Bodenanker ergänzt. CI-QM-Nachfix: ungültige Record-Map-Typen korrigiert und Cache-Regressionstest Dart-formatiert.

---

## P0 · CHAR-BLENDER — Blender-Generator upgraden (über GitHub-Workflow)
- **Status:** `DONE`
- **Scope:** `tools/character_factory/build_modular_glb.py`, `tools/character_factory/validate_character_build.py`. *(Keine Binärdateien manuell committen — der Push auf `main` triggert automatisch `.github/workflows/assets-build-3d-characters.yml` mit Blender 4.2.21, der `modular_humanoid_v1.glb` & `character_wardrobe_catalog.json` baut, validiert und committed.)*
- **Aufgabe:**
  1. `build_modular_glb.py` auf stilisierte Comic-Proportionen (saubere Silhouette, klarer Kopf/Torso/Gliedmaßen-Aufbau statt roher Primitiven) und **verschweißte Meshes** (shared Vertices statt gesplitteter Dreiecke) umstellen.
  2. Harte Z-Band-Skin-Weights (`1.0`) durch weiche Smooth-Weights über Gelenke ersetzen und Multi-Achs-Animationsclips (`idle`, `walk`, `run`, `inspect`, `wave`, `water_plant`, `celebrate`) sauber ausbauen.
  3. `validate_character_build.py` ggf. um Prüfungen auf verschweißte Vertices / gültige Bounding-Box ergänzen.
- **Ergebnis:** Joined Meshes werden nach dem Zusammenfügen verschweißt; Bone-Weights werden über die nächsten Rig-Segmente weich normalisiert, und alle geforderten Clips animieren mehrere Achsen. Der Validator prüft geteilte geometrische Kanten sowie endliche, konsistente Mesh-Bounding-Boxes.

---

## P0 · WORLD — S01_growshop auf 100 % bringen & Import-/Manifest-Analyse
- **Status:** `OPEN`
- **Scope:** `lib/game/growshop_scene_stage.dart`, `lib/ui/shop/dmi_growshop_screen.dart`, `lib/game/collapsible_game_hud_bar.dart`, `game_assets/scenes/S01_growshop/S01_growshop_layout.json`, `docs/world/S01_PIPELINE_FINDINGS.md`, zugehörige Tests unter `test/game/`.
- **Wichtige Regel:** **Ausschließlich `S01_growshop` anfassen — KEINE manuellen Fixes an S02–S10!** Erst wenn S01 zu 100 % sitzt, werden aus den Befunden `summary.md`/`manifest.json` und der Import-Prozess für alle weiteren Szenen korrigiert.
- **Aufgabe:**
  1. **S01-Screenshot- & Platzierungs-Bugs restlos fixen:**
     - Straßenverkehr & Fußgänger hinterm Fenster (`growshop_scene_stage.dart:312, 327`) auf echte Straßen-/Gehweglinie & realistische Größe setzen (aktuell schwebt das grüne Auto im Fenster, Fußgänger sind höher als die Fahrbahn).
     - `shop_glass_door`-Position/Skalierung (`S01_growshop_layout.json:891`) und L3-Differenz (`door_states_01/02`, `terminal_display_bezel_02_trans_OK.webp`, 299 vs. 298) sauber auflösen.
     - `tent_magenta_glow_full.webp`-Ausbluten links unten (`growshop_scene_stage.dart:1711`) dämpfen.
     - Bottom-Right-HUD-Dock innerhalb des 16:9-Stage-Rahmens halten (nicht in den schwarzen Rand ragen).
  2. **S01-Komplettprüfung (100 %):** Alle Assets, Größenverhältnisse/Proportionen, Animationen (Shopkeeper, Katze, Kunden, Lüfter, DWC, Tür, Wetter/Licht), Automatisierungen und Click-to-Action-Hotspots in S01 gegen `S01_growshop_summary.md` & `S01_growshop_manifest.json` prüfen und fehlerfrei machen.
  3. **Kompakte Root-Cause-Analyse (`docs/world/S01_PIPELINE_FINDINGS.md`):** Kurz & punktgenau dokumentieren, **warum** Import/Platzierung/Skalierung/Automatisierung aus `summary.md` + `manifest.json` + Import-Skripten haken — inkl. konkreter Änderungsvorschläge für (a) das Gemini-Exportformat (`summary.md` / `manifest.json`) und (b) den Import-/Integrations-Prozess, damit S02–S10 ohne manuelles Nachjustieren laufen.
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

## P0 · AUDIO — Komplette Audio-Bedarfsmatrix neu aufsetzen (alle Szenen, Animationen, Ambience, Interaktionen, UI)
- **Status:** `DONE`
- **Scope:** `docs/assets/AUDIO_NEEDS_MATRIX.md` (alleinige, vollständige Quelle — darf komplett neu strukturiert werden).
- **Problem:** Die bisherige Matrix war künstlich auf 14 One-Shots beschränkt und schloss Ambience, Geräte-Loops, Szenen-Animationen, Interaktionen und allgemeine UI-Sounds aus.
- **Verbindliche Aufgabe:** Vollständige Erfassung S01–S10 + City-Map und globale UI-/Musikbedarfe; pro Eintrag exakt sechs Spalten gemäß Aufgabenvertrag.
- **Ergebnis:** Vollständige 133 Cue-Zeilen für alle 11 Szenenbereiche plus globale Sounds. Verteilung: 77 P0, 51 P1, 5 P2. In 20 Tabellenzeilen sind vorhandene QA-Dateien zugeordnet (14 eindeutige QA-Dateien); 10 Zeilen verweisen auf bekannte ungeprüfte CC0-Rohkandidaten (10 Dateien); 103 Cue-Zeilen haben keinen QA-/Rohkandidaten-Match. Ambience, Geräte-/Objekt-Loops, Animationen, Interaktionen, Footsteps, TV/Radio/Musik und UI sind aufgenommen. Keine Audio-/Runtime-Dateien geändert.

---

## P0/P1 · AUDIO — Audio-Technik-Fixes & Harvest-Cues (separater Commit oder nach Matrix)
- **Status:** `OPEN`
- **Scope:** `tool/assets/process_audio.py`, `tool/assets/test_process_audio.py` (bzw. zugehörige Audio-Tool-Tests), `lib/app/audio_service.dart`, `lib/ui/harvest/harvest_screen.dart`, zugehörige Tests unter `test/`.
- **Aufgabe:**
  1. **`process_audio.py` RMS-Bug fixen:** RMS-Messung hinter `silenceremove` verschieben (bisher davor gemessen) + gezielten Python-Regressionstest ergänzen.
  2. **Footstep-Material-Fallback korrigieren:** Falschen Holz-Fallback für `S03_wohnzimmer`/`S04_schlafzimmer_growzelt` und pauschalen Beton-Fallback für `S09`/`S10` gemäß `AUDIO_SPEC.md` aus dem Runtime-Mapping entfernen (Holz nur auf S01-Treppe, Beton nur auf bestätigten S01/S05/S06-Außenflächen).
  3. **HarvestScreen-Feedback schließen:** Vorhandene `AudioCue.uiConfirm` / `AudioCue.uiError` (keine neuen Dateien!) an Curing starten/abschließen, Ernte einlagern und Überschuss/verdorbene Ernte entsorgen in `harvest_screen.dart` verdrahten + Widget-Test ergänzen.
- **Ergebnis:** *(hier 1–2 Zeilen eintragen)*

---

## P1 · TTS-A — Spiel-Voice-Katalog (Sprecher, Sätze & Varianten gegen Eintönigkeit)
- **Status:** `OPEN`
- **Scope:** `docs/tts/VOICE_LINE_CATALOG.md`.
- **Aufgabe (anhand des echten Repos/Spiels, keine komplexen Dialoge!):**
  1. **Spiel prüfen:** Szenen (`S01`–`S10`), `docs/gameplay/INTERACTION_MATRIX.md`, Shops, GrowLink-Warnungen, Tutorial/Prüfungs-Feedback und NPCs durchgehen und festlegen, **wo überhaupt jemand sprechen sollte** (z. B. Growshop-Verkäufer, Seedshop-Berater, Buddy/Park, GrowLink-/System-Warnungen, Tutorial-Stimme).
  2. **Sätze & Varianten-Anzahl definieren:** Keine komplexen Gespräche — sondern kurze, treffende Spiel-Sätze (Begrüßung, Kauf/Danke, Beratungshinweis, Warnmeldung, Abschied, Event-Reaktion). Für jeden Satz-Typ bewusst **mehrere natürliche Varianten** festlegen (z. B. 5–6 Varianten bei häufigen Shop-Begrüßungen, 3–4 bei Kauf/Beratung, 2–3 bei selteneren Warnungen), damit sich das Spiel nach wenigen Minuten nicht eintönig wiederholt.
  3. **Kompaktes Tabellen-Format:** Pro Kategorie/Sprecher: `cue_id` | `Szene/Auslöser` | `Sprecher` | `Emotion/Stil` | `Varianten-Anzahl` | `Konkrete DE-Beispielsätze (alle Varianten)` — am Ende **Gesamt-Clipzahl** & geschätzte Generierungszeit. Keine offenen Fragen im Dokument parken.
- **Ergebnis:** *(hier 1–2 Zeilen eintragen)*

---

## P1 · TTS-B — Backend auf `gabriele-mastrapasqua/qwen3-tts` umstellen (natives `--emotion`/STEER, `--rate`, `--volume`, `--steer-weight`, Inline-Tags)
- **Status:** `OPEN`
- **Scope:** `.github/workflows/tts-cpu-engine-build.yml`, `.github/workflows/tts-benchmark-manual.yml`, `.github/workflows/tts-runner-tests.yml`, TTS-Skripte & Tests im Repo, `docs/tts/TTS-05-BENCHMARK.md`.
- **Ursache:** `Serveurperso/qwentts.cpp` unterstützt kein natives `--emotion`/STEER, `--rate`, `--volume`, `--steer-weight` und kein Inline-Tag-Parsing (`[pause:500ms]`, `[sigh]`, `[huff]`, `[hmm]`). Die reine C-Engine **`gabriele-mastrapasqua/qwen3-tts`** (Pure C + BLAS, AVX2/AVX-512, Linux CPU, kein Python/PyTorch) unterstützt dagegen **alle** diese Features nativ über CLI & HTTP-Server (`/v1/tts` mit `emotion`, `instruct`, `rate`, `volume`, Inline-Markup, 1.7B & 0.6B, 9 CustomVoice-Stimmen inkl. `vivian`/`ryan`/`aiden`/`dylan`, Deutsch).
- **Aufgabe:**
  1. Engine-Build-Workflow (`.github/workflows/tts-cpu-engine-build.yml`) und Benchmark-Runner/Backend auf `gabriele-mastrapasqua/qwen3-tts` (auf aktuellen Commit pinnen) umstellen — persistenter HTTP-Server auf `ubuntu-latest` CPU.
  2. Alle künstlichen Fallbacks (FFmpeg-Rate/Volume, Instruct-Workaround statt nativem `--emotion`/STEER) durch die **echten nativen Parameter** (`emotion`, `instruct`, `rate`, `volume`, `steer-weight`, Inline-Tags `[pause:500ms]`, `[sigh]`, `[huff]`, `[hmm]`) ersetzen. Quantisierungs-Achse ehrlich auf die von `gabriele-mastrapasqua/qwen3-tts` unterstützten Formate (z. B. `--int8` vs. BF16) mappen.
  3. Python-Unit- & Dry-run-Tests aktualisieren, sodass CI (`tts-runner-tests.yml`) grün läuft (`confirm_generation` bleibt Default `false`), und `docs/tts/TTS-05-BENCHMARK.md` auf den neuen Stand bringen.
- **Ergebnis:** *(hier 1–2 Zeilen eintragen)*

---

## P1 · WORLD — Asset-Vertrag für fehlende MVP-Grafiken *(erst nach `S01_PIPELINE_FINDINGS.md`)*
- **Status:** `BLOCKED (wartet auf P0 · WORLD S01-Pipeline-Analyse)`
- **Scope:** `docs/assets/MVP_MISSING_ASSETS_SPEC.md`.
- **Aufgabe:** Auf Basis des korrigierten `summary.md`/`manifest.json`-Formats eine kompakte, sofort für Gemini nutzbare Import-Spezifikation für (a) **Pflanzenwachstums-Sprites**, (b) **Top-15-Starter-Equipment-Sheets** und (c) **`S10_entsorgung` & `S09_job_lager`** erstellen.
- **Ergebnis:** *(hier 1–2 Zeilen eintragen)*

---

## Nutzer-Lieferungen & optionale Hörprüfungen *(Hörprüfungen sind KEINE Blocker!)*
1. **P0 · Kurse & Fragenpools (Gemini):** DE/EN-Lerninhalte & Prüfungsfragen für Kerntracks **T1, T8, T9** nach `game_assets/runtime/content/` liefern (aktuell nur 1 DE-Datei vorhanden).
2. **P1 · Fehlende MVP-Grafiken (Gemini, nach S01-Pipeline-Fix):** Pflanzenwachstums-Sprites, Kern-Equipment-Sheets, `S10_entsorgung` & `S09_job_lager`.
3. **Optional (wann immer du willst) · Audio-Probehören:** Immer gebündelt als **eine Sammel-Aufnahme pro Szene/Kategorie** (nicht 14 lose Einzel-Clips) — blockiert keine weiteren Audio-Tasks.
4. **Optional · TTS-Hörprüfung:** Artifact `17700904376` aus Benchmark-Run `#180` (`vivian_all_variants.wav`).

---

## Operations / QM (Antigravity — nur VM-/CI-gebundenes & Fallback)
- **QM-Gate nach jedem Spezialisten-Commit:** `dart format`, `flutter analyze`, `tool/check.dart`, gezielte Tests & CI-Check (inkl. `ASSETS · Build 3D Characters` bei `CHAR-BLENDER`).
- **Lokales Blender (nur Fallback):** Nur nutzen, falls der GitHub-Blender-Run für `CHAR-BLENDER` zu langsam oder iterationslastig wird.
- **C01-LEGACY & WORKFLOWS (P1, nach CHAR-BLENDER):** 82 alte 2D-C01-Sprites, 4 `c01_*.dart`-Dateien, 3 alte C01-Workflows + `dev-build-pipeline.yml` (`cancel-in-progress: true`) & Legacy `home_screen`/`shop_screen` bereinigen (kleiner Aufräum-Task oder delegiert).
- **RELEASE-QA (P1):** Android Release-Signing, Backup/Restore-CI-Lauf, `SEC-06` (`Pillow > 13.0.0` sobald auf PyPI).
