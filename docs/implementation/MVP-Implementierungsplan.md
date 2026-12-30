# GrowCrafter Academy — Stufenplan bis Play Store 1.0

**Stand:** 30.12.2026 · **Tasks:** [`TASKS.md`](TASKS.md) → [`tasks/`](tasks/)

> **Ziel:** Spielbares **2D-Adult-Comic-Lernspiel** (16:9, DE/EN, Life-Sim-Gefühl, **0 % Pay-to-Win**) — nichts wird gestrichen, sondern in klaren Stufen umgesetzt.

## Leitplanken
- **Daten:** `skill_tree.json`, `growshop_catalog.json`, `seedshop_catalog.json`, `growshop_equipment_mapping.json`. Kerntracks **T1, T8 (ohne Klone vor Legal-Review), T9**. XP-Werte fest aus `skill_tree.json` (**`+60 XP`** Teilprüfung / **`+250 XP`** Abschlussprüfung).
- **Kurs-Architektur (Single Source of Truth):** Pro Kursbaustein existiert genau **eine** kanonische Basisdatei — daraus werden **eBook** (Markdown + SVG/WebP), **Podcast „Weedify“** und **Video „WeedTube“** inhaltsgleich abgeleitet (PDF nur optional als Workflow-Export, sonst ganz ohne PDF).
- **3D im echten Growzelt (`D-074`, `PLANT_3D_TIMELAPSE_SPEC.md`):** `flutter_scene: ^0.25.0` (`^0.25.1` Ziel) bleibt im Hauptspiel. `ASSETS-05` (`hero_cannabis_v1.glb` + WebP-Maske) ist erledigt, `GAME-12` (`PlantVisualParams`) und `WORLD-06` (`Plant3DTentOverlay` + lazy-init Fallback) sind implementiert; offen sind `DEV-05` (Android-GPU-Abnahme) und `WORLD-12` (360°-Lupe).
- **3D-Charakter (`CHAR.md`):** Ausgelagert in `CHAR-15A`–`15E` (Bestand/Lizenzen erledigt; `CHAR-15B` Kaggle `GPU T4 x2` aktuell auf `QUEUED`-Timeout > 32 Min. → Colab-Fallback möglich).
- **Szenen-Pipeline (`D-073`):** `ASSETS-08` (Schema-2.0-Manifest-Sync, `resolveVisibleSpriteBox`, Z-Sortierung, Türsensor, `trans`-Normalisierung) — **erst `S01` zu 100 % fehlerfrei abnehmen, danach `S02`–`S10` neu importieren**. `WORLD-11` (Scene Inspector Drawer) ist erledigt und in der DEV-APK aktiv.
- **Seedshop (`S02`):** Separates Gebäude mit **3 Subszenen**: (1) Tresen, (2) Blick Mutterpflanzenraum von außen, (3) Mutterpflanzenraum innen (`WORLD-01`).
- **Schlanker Workflow (`D-075`):** Keine Extra-Steuerungsdateien, keine CI-Tagebücher in `tasks/<LANE>.md`. Abgeschlossene Einmal-Audits liegen in `docs/archive/` (`gca_clean`). Löschungen, Recht/Lizenzen, Optik-Abnahmen und Release nur mit Nutzer-`JA`.

## 5 Stufen bis 1.0 (und Ausbau)
| Stufe | Fokus | Kern-Tasks |
| --- | --- | --- |
| **Stufe 1** | Fundament, Scene-Inspector & 3D-Pflanzen im echten Growzelt | `ASSETS-08`, `WORLD-06`, `DEV-05`, `CHAR-15B`–`15E` *(erledigt: `DEV-07`, `WORLD-11`, `ASSETS-05`, `CHAR-15A`)* |
| **Stufe 2** | Spielbarer Kern-Loop & Sim-Bibel (T1 → Kauf → Grow → Ernte → Curing → Entsorgung) | `GAME-11`, `GAME-12`, `GAME-03`, `GAME-04`, `CONTENT-02`, `WORLD-01`, `WORLD-03` (`S10`), `GAME-09` *(erledigt: `GAME-07`)* |
| **Stufe 3** | Voller Lerninhalt T1/T8/T9 (eBook / Weedify / WeedTube), Audio & TTS | `CONTENT-03/04/05/06`, `AUDIO-02/05`, `AUDIO-03` (`qwen3-tts`) *(erledigt: `AUDIO-04`)* |
| **Stufe 4** | Kosmetik-IAP-Flag, Release-Signing `.aab`, Größe & Recht | `GAME-08` (`kEnableCosmeticIap`), `DEV-09`, `DEV-11`, `DEV-12` |
| **Stufe 5** | Closed Test & Play Store 1.0 + Ausbau | `S07`, `S09`, `T2–T7` (`02_..05_`-Dossiers vorhanden), Klone nach Legal-Review (`D-065`) |

## Aktueller Ist-Stand (30.12.2026)
- **CI & Guardrails:** `tool/check.dart` **PASS**. Letzter `DEV · Build Pipeline`-Lauf (`52733108269` auf `ca9a09f3`) scheiterte nur im **Android E2E (`default_smoke`, Exit-Code 10)**; zuvor scheiterte `52683980001` (`GAME-11`) an einem einzigen Widget-Test (`grow_room_screen_test.dart`: `plant-seed-option-seed_t1_01`). Beide müssen vor dem nächsten grünen Release-Checkpoint behoben/geklärt werden.
- **3D & Szenen:** `hero_cannabis_v1.glb` + `plant_symptom_mask.webp` fertig (`ASSETS-05`), `Plant3DTentOverlay` in `TentInteriorStage` integriert (`WORLD-06`), `ASSETS-08` Schritt 4 (`trans`-Referenzen) auf `main`. **`CHAR-15B`** wartet extern auf Kaggle-GPU (`QUEUED`, `0.00h` verbraucht).
- **Simulation:** `GAME-12` (`PlantVisualParams`) implementiert; `GAME-11` (`climate_physics`, Remote-VPD, Temp-/rH-Stressgrenzen) ist weit — offen sind nur Substrat-pH (neues Medium-Feld vs. Legacy `light/preFertilized`) und Tag/Nacht-DIF.
- **Content & Audio:** `AUDIO-02` steht bei **24/25 P0-Cues** mit QA oder CC0-Rohkandidat (nur **`s04.ambience.tent`** offen — bitte nicht länger endlos suchen, sondern pragmatisch entscheiden: eigenen leisen Loop erzeugen oder vorhandenen Lüfter-Loop nutzen). `CONTENT-02/03/04` warten auf die Deep-Research-Dossiers `01_`/`08_`/`09_`.
- **Hygiene (`gca_clean`):** `20` unreferenzierte Einmal-Audits/Mappings nach `docs/archive/` verschoben (0 getrackte Temp-Reste, 0 falsche Runtime-Formate).
