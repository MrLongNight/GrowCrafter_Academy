# GrowCrafter Academy — Vollständiger Stufenplan bis Play Store 1.0

**Stand:** 29.12.2026 · **Koordination:** [`COORDINATION.md`](COORDINATION.md) · **Tasks:** [`TASKS.md`](TASKS.md) → [`tasks/`](tasks/)

> **Ziel:** Spielbares **2D-Adult-Comic-Lernspiel** (16:9, DE/EN, Life-Sim-Gefühl, **0 % Pay-to-Win**) — kein Thema wird gestrichen, sondern in klaren, prüfbaren Stufen umgesetzt.

## 1. Verbindliche Leitplanken
- **Daten:** `skill_tree.json`, `growshop_catalog.json`, `seedshop_catalog.json`, `growshop_equipment_mapping.json`. Kerntracks **T1, T8 (ohne Klone vor Legal-Review), T9**.
- **Stil:** 2D-Comic (`#3B2A20`-Outlines, Cel-Shading), 16:9 (Hochformat nur eBook-Modus).
- **Realismus:** Pflanzenstatus nur im geöffneten Zelt; Fernwerte/Alarme nur mit `GrowLink`.
- **Quellen-Rangfolge:** (1) `COMPLIANCE.md` > (2) neueste Nutzer-Anweisung im Chat > (3) `agents.md` / `DECISIONS.md` > (4) dieser Plan > (5) `TASKS.md` / `tasks/<LANE>.md`.

## 2. Verbindliche Produkt- & Technik-Strategie (29.12.2026 — nichts gestrichen, klar gestuft)
- **3D-Pflanzen & `flutter_scene` (`LAB-01` → `WORLD-06` / Fallback `ASSETS-07`):** `flutter_scene` wird **aktiv** in der separaten Test-App `tools/scene_lab/` auf echter Android-GPU geprüft (beide 3D-Pflanzenmodelle, Comic-Look, stufenloses Wachstum, Mangelfarbe je Blattebene, 3 Pflanzen gleichzeitig, FPS, Speicher, APK-Größe, geriggter Charakter). Das Hauptspiel bleibt bis zur Nutzer-Abnahme ohne `flutter_scene` (`DEV-10`). `ASSETS-07` (2D-Sprites) wartet als Fallback auf das `LAB-01`-Urteil. (`D-074`)
- **Szenen-Pipeline (`ASSETS-08`):** 3-Dateien-Importer (`manifest.json`, `summary.md`, `layout.json`), gemeinsamer Maßstab je Sheet bzw. Animationsgruppe statt je Zelle, Anker `bottom_center`, **Padding-Tabellen im Dart-Renderer entfernen**, **erst `S01` abnehmen**. (`D-073`)
- **Spielfigur (`CHAR-12` + `CHAR-08`):** `CHAR-12` (2D-Figuren aus NPC-Bogen ohne Nike-Logo) steht auf `BLOCKED` bis Nutzer-`JA`; parallel sucht `CHAR-08` weiter nach 3D-Kandidaten.
- **TTS-Voices, faire Kosmetik-IAPs & weitere Szenen/Tracks:** Bleiben fester Bestandteil der Roadmap (Stufen 3–5 unten) — nichts wird verworfen.

## 3. Gestufte Meilensteine (Reihenfolge verbindlich)
| Stufe | Ziel | Kern-Tasks |
| --- | --- | --- |
| **Stufe 1 — Fundament & 3D-Lab (`M-A`)** | CI verlässlich, Doku konsistent, S01-Pipeline sauber, `flutter_scene` isoliert evaluieren | `DEV-07`, `DEV-10`, `DEV-08`, `ASSETS-08`, `LAB-01` |
| **Stufe 2 — Vertical Slice (`M-B`)** | Ein kompletter Durchlauf am Handy: T1 → Kauf → Grow → Ernte → Curing → Entsorgung | `GAME-05`, `GAME-07`, `CONTENT-01/02`, Pflanzen (`WORLD-06` 3D oder `ASSETS-07`/`WORLD-09` 2D), `WORLD-03` (`S10`), `GAME-09` |
| **Stufe 3 — Voller Lerninhalt, Audio & TTS (`M-C`)** | T1/T8/T9 DE+EN `approved`, P0-Audio & optionale TTS-Stimmen | `CONTENT-03/04/05`, `AUDIO-01/02/04/05`, TTS-Paket (`qwen3-tts` + `VOICE_LINE_CATALOG.md` als kompaktes OGG/Opus) |
| **Stufe 4 — Monetarisierung, Diagnose & Store-Reife (`M-D`)** | Kosmetik-IAP hinter Interface/Flag (`0 % P2W`), Release-Signing `.aab`, App-Größe & Recht | `GAME-08` (Flag `kEnableCosmeticIap`), `DEV-09`, `DEV-11` (inkl. Log-Export & Android Vitals), `DEV-12` |
| **Stufe 5 — Closed Testing, Release 1.0 & Ausbau (`M-E` / `v1.1+`)** | Closed Test (12 Tester × 14 Tage bei Privatkonto), Rollout DE/AT/CH, Folge-Inhalte | `S07_balkon`, `S09_job_lager`, Tracks `T2–T7` & Seminare, Klone nach Legal-Review (`D-065`) |

## 4. Aktueller Ist-Stand (gemessen am 29.12.2026)
- **Lerninhalte (kritischster Pfad):** 1 DE-Kursdatei (`seeds_genetics.md`, `needsReview`), 0 EN-Dateien; alle `CONTENT-01..05` noch `OPEN`.
- **Fundament (`M-A`):** `DEV-07`, `DEV-08`, `DEV-10`, `ASSETS-08`, `LAB-01` offen.
- **Simulation:** `GAME-01`-Todesraten erreicht (`perfect` 9,5 %, `solid` 11,5 %, `neglect` 100 %); `GAME-05`-Fix (`preflower` 12/12, `9f67c537`) im Code, bestätigender 200-Seed-Run offen.
- **Szenen & Assets:** 120 px/m Global-Scale + S02-Visual-Review-Artifact (`52427139410`, 12,4 MB) bereit; 0 Pflanzen-Wachstumssprites im Zelt; CI-Fehler `test_s01_growshop_scene_manifest.py:65` wird in `ASSETS-08` behoben.
- **Audio:** 130 Dateien (~13 MB), 25 CC0-Imports verarbeitet (`52182589257`), P0-Kürzung (`AUDIO-04`) noch `OPEN`.
- **App-Größe:** Roh-Asset-Ordner ~86 MB (`runtime` 42 MB, `equipment/frames` 20 MB, `S10` 11 MB, `audio` 13 MB).

## 5. Steuerung & Semi-Automatisierung (`D-075`)
- **`COORDINATION.md` (≤ 40 Zeilen):** Einzige Schaltzentrale für `PIPELINE_STATE` (`ACTIVE` / `PAUSED` / `PAUSED:<LANE>`), `LAST_CHECKED_COMMIT`, `ACTIVE_CHECK`-Lock (30 Min.) und `WAITING_ON_USER`.
- **Rollen:** Koordinator/QM (`gca_check`) prüft, vergibt `[QM][<TASK-ID>]` oder `REWORK`, füllt Lanes nach (≤ 5 offene Tasks). Spezialisten bearbeiten nur ihre eigene Lane (`docs/implementation/tasks/<LANE>.md`).
- **NUR MIT NUTZER-JA:** Löschen von Assets/Funktionen, neue Abhängigkeiten im Hauptspiel, Architektur-/Planänderungen, Kosten, Lizenzen, Recht, Kurse auf `approved`, Optik-Abnahmen (Stil, Figuren, Pflanzen) und Release.
