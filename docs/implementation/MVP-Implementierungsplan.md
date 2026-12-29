# GrowCrafter Academy — Stufenplan bis Play Store 1.0

**Stand:** 29.12.2026 · **Tasks:** [`TASKS.md`](TASKS.md) → [`tasks/`](tasks/)

> **Ziel:** Spielbares **2D-Adult-Comic-Lernspiel** (16:9, DE/EN, Life-Sim-Gefühl, **0 % Pay-to-Win**) — nichts wird gestrichen, sondern in klaren Stufen umgesetzt.

## Leitplanken
- **Daten:** `skill_tree.json`, `growshop_catalog.json`, `seedshop_catalog.json`, `growshop_equipment_mapping.json`. Kerntracks **T1, T8 (ohne Klone vor Legal-Review), T9**. XP-Werte fest aus `skill_tree.json` (**`+60 XP`** Teilprüfung / **`+250 XP`** Abschlussprüfung).
- **Kurs-Architektur (Single Source of Truth):** Pro Kursbaustein existiert genau **eine** kanonische Basisdatei — daraus werden **eBook** (Markdown + SVG/WebP), **Podcast „Weedify“** und **Video „WeedTube“** inhaltsgleich abgeleitet (PDF nur optional als Workflow-Export, sonst ganz ohne PDF).
- **3D im echten Growzelt (`D-074`, `PLANT_3D_TIMELAPSE_SPEC.md`):** `flutter_scene: ^0.25.0` (`^0.25.1` Ziel) bleibt im Hauptspiel. Reihenfolge (ohne Zirkelbezug): `GAME-12` (`PlantVisualParams`-Brücke) + `ASSETS-05` (Hero-Timelapse-GLB `hero_cannabis_v1.glb` ohne Topf) → `WORLD-06` (`TentInteriorStage` + 2D-Shop-Töpfe + Headless-Fallback) → `DEV-05` (Android-GPU-Abnahme) → `WORLD-12` (360°-Lupe).
- **Szenen-Pipeline (`D-073`):** `ASSETS-08` (3-Dateien-Importer, gemeinsamer Maßstab, `bottom_center`, Z-Sortierung & Proximity-Tür) — **erst `S01` zu 100 % fehlerfrei abnehmen, danach `S02`–`S10` neu importieren**. `WORLD-11` (Scene Inspector Drawer) ist erledigt und in der DEV-APK aktiv.
- **Seedshop (`S02`):** Separates Gebäude mit **3 Subszenen**: (1) Tresen, (2) Blick Mutterpflanzenraum von außen, (3) Mutterpflanzenraum innen (`WORLD-01`).
- **Schlanker Workflow (`D-075`):** Keine Extra-Steuerungsdateien, keine CI-Tagebücher in `tasks/<LANE>.md`. Jeder Spezialist liest seine `tasks/<LANE>.md`, verlinkte `docs/architecture/*.md` und den Code; Einzeldatei-Commits nacheinander sind erlaubt. Löschungen, Recht/Lizenzen, Optik-Abnahmen und Release nur mit Nutzer-`JA`.

## 5 Stufen bis 1.0 (und Ausbau)
| Stufe | Fokus | Kern-Tasks |
| --- | --- | --- |
| **Stufe 1** | Fundament, Scene-Inspector & 3D-Pflanzen im echten Growzelt | `ASSETS-08`, `GAME-12`, `ASSETS-05`, `WORLD-06`, `DEV-05` *(erledigt: `DEV-07`, `WORLD-11`)* |
| **Stufe 2** | Spielbarer Kern-Loop & Sim-Bibel (T1 → Kauf → Grow → Ernte → Curing → Entsorgung) | `GAME-11`, `GAME-03`, `GAME-04`, `CONTENT-02`, `WORLD-03` (`S10`), `GAME-09` *(erledigt: `GAME-07`)* |
| **Stufe 3** | Voller Lerninhalt T1/T8/T9 (eBook / Weedify / WeedTube), Audio & TTS | `CONTENT-03/04/05/06`, `AUDIO-02/05`, `AUDIO-03` (`qwen3-tts`) *(erledigt: `AUDIO-04`)* |
| **Stufe 4** | Kosmetik-IAP-Flag, Release-Signing `.aab`, Größe & Recht | `GAME-08` (`kEnableCosmeticIap`), `DEV-09`, `DEV-11`, `DEV-12` |
| **Stufe 5** | Closed Test & Play Store 1.0 + Ausbau | `S07`, `S09`, `T2–T7` (`02_..05_`-Dossiers vorhanden), Klone nach Legal-Review (`D-065`) |

## Aktueller Ist-Stand (29.12.2026)
- **Durchbruch im Dev-Workflow:** Nach Bereinigung von `TASKS.md` (`15b72194`) liefern alle 3 Lanes wieder echten Code: `WORLD` hat Schritt 1 von `ASSETS-08` (S01 Z-Sortierung, Türsensor, Moving-Track-Box) gepusht (`1f733766`–`59d678a2`), `ENGINE` hat Magnus-Physik + Remote-VPD/Taupunkt-Alarme in `GAME-11` gebaut (`58dfc359`), `WORLD-11` (Scene Inspector Drawer) ist live (`76d613f7`).
- **3D-Architektur:** `PLANT_3D_TIMELAPSE_SPEC.md` steht (`44bec19a`). Neben dem EU-sauberen 3D-Charakter `c01_trellis2_v1.glb` (`TRELLIS.2-Turbo MIT`, `CHAR-13`) ist der Weg für stufenlose 3D-Timelapse-Pflanzen in den 2D-Shop-Töpfen definiert (`ASSETS-05` + `GAME-12` → `WORLD-06`).
- **Content & Audio:** `AUDIO-02` steht bei **24/25 P0-Cues** mit QA oder CC0-Rohkandidat (nur `s04.ambience.tent` offen). `CONTENT-06` (T1-Übersicht + 2 SVGs) ist offen; `CONTENT-02/03/04` warten auf die Deep-Research-Dossiers `01_`/`08_`/`09_` (vorzeitige `t1_e01_*`-Entwürfe wurden gelöscht).
- **Wichtigster Engpass für die nächste Test-APK:** `ASSETS-08` (S01-Layout + S02-Renderer/Re-Import), `ASSETS-05` + `WORLD-06` (3D-Pflanzen im Growzelt) und `CHAR-13` (3D-Charakter im Spiel sichtbar machen).
