# Aktive Umsetzungs-Tasks (Spezialisten-Board — Runde 2)

> **Planung:** [`MVP-Implementierungsplan.md`](MVP-Implementierungsplan.md) · **Umsetzung & Status:** ausschließlich diese Datei.
> **Globale Regeln (für alle Spezialisten):**
> - Repo `MrLongNight/GrowCrafter_Academy`, Branch `main` — direkt committen, **keine PRs**, kein Force-Push.
> - **Genau 1 gesammelter Commit pro Task** (Code + Tests + Status-Update in dieser Datei zusammen).
> - Strikte `very_good_analysis: 11.1.0`-Konformität, keine neuen Packages, keine Bild-/Audio-Dateien ändern, keine Tests löschen/skippen, keine hartcodierten sichtbaren UI-Strings ohne l10n (`DE`/`EN`) oder begründetes `// l10n-ignore:`.
> - Strikt innerhalb des eigenen `Scope` bleiben. Nach Erledigung hier `Status: DONE` + 1–2 Zeilen Ergebnis eintragen.
> - **Keine Nutzer-Fragen in Dateien parken:** Offene Entscheidungen niemals als Fragen-Block in Markdown-Dateien ablegen — die werden ausschließlich im Chat geklärt.
> - **Audio-Grundsatz (verbindlich):** Stil = **realistisch/natürlich**. Quelle-Priorität = **passende Sounds zuerst herunterladen/beschaffen** (bevorzugt CC0, sonst geeignete kommerziell nutzbare Lizenz mit dokumentierter Attribution); **Eigenproduktion/Generierung ist Plan B** und erst zulässig, wenn eine dokumentierte Suche keinen passenden Treffer liefert oder die gefundenen Aufnahmen qualitativ ungeeignet sind. QA-Hörfreigaben sind **keine Blocker**; Probehören immer **gebündelt pro Szene/Kategorie**. Keine zufälligen Runtime-Einbindungen während der Asset-Beschaffung.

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
- **Status:** `DONE`
- **Scope:** `lib/game/growshop_scene_stage.dart`, `lib/ui/shop/dmi_growshop_screen.dart`, `lib/game/collapsible_game_hud_bar.dart`, `game_assets/scenes/S01_growshop/S01_growshop_layout.json`, `docs/world/S01_PIPELINE_FINDINGS.md`, zugehörige Tests unter `test/game/`.
- **Wichtige Regel:** **Ausschließlich `S01_growshop` bearbeitet — S02–S10 wurden nicht verändert.** Gemeinsame Importskripte und Gemini-Quellmanifest bleiben bis zum separaten Pipeline-Task unverändert.
- **Ergebnis:** S01-Fallback-Verkehrslanes und Größen an die Layout-Baselines angeglichen; beide HUD-Docks auf den 16:9-Stage-Rahmen begrenzt; Magenta-Glow von 0,80 auf 0,45 reduziert; Türkoordinaten/Scale gegen Glasmitte und Schwellenlinie verifiziert. Tests sichern Verkehr, Tür, FX und 298 Runtime-Einträge. Root-Cause-Analyse dokumentiert: 54 Quell-Assets vs. inkonsistente 55er-Metadaten, 298 Runtime-Einträge, veraltete L3-Referenzen, 56 Legacy-Markdown-Warnungen und konkrete Gemini-/Import-Gates.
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
- **Ergebnis:** Vollständige 139 Cue-Zeilen für alle 11 Szenenbereiche plus globale Sounds. Verteilung: 78 P0, 55 P1, 6 P2. In 20 Tabellenzeilen sind vorhandene QA-Dateien zugeordnet (14 eindeutige QA-Dateien); 10 Zeilen verweisen auf bekannte ungeprüfte CC0-Rohkandidaten (10 Dateien); 109 Cue-Zeilen haben keinen QA-/Rohkandidaten-Match. Ergänzt wurden explizite Motorroller-, Handy-Vibrations-, Unterwasser-TV-, bedingte Hundehaufen-Kontakt-, Stealth-Foley- und Fernglas-Handling-Cues. Voice und TV-/sonstige Medien sind als eigene Typen von Musik getrennt. Ambience, Geräte-/Objekt-Loops, Animationen, Interaktionen, Footsteps und UI bleiben vollständig enthalten. Keine Audio-/Runtime-Dateien geändert.

---

## P0 · AUDIO-ASSETS — Fehlenden Audio-Bestand vollständig beschaffen (Download zuerst, Eigenproduktion nur Plan B)
- **Status:** `IN_PROGRESS`
- **Scope:** `docs/assets/AUDIO_ASSET_ACQUISITION_PLAN.md` (neu), `docs/assets/AUDIO_SOURCE_SCREENING.md`, `docs/assets/FREESOUND_SOURCES.md`, `docs/assets/AUDIO_SPEC.md`, Status-/Bestandsabgleich in `docs/assets/AUDIO_NEEDS_MATRIX.md` (der Sechs-Spalten-Vertrag bleibt unverändert), Originaldateien unter `game_assets/audio/source/**`, daraus abgeleitete QA-Kandidaten unter `game_assets/audio/sfx/**`, Provenienz-/Lizenzregister, Download-/Importskripte und zugehörige Tests/Workflows.
- **Ausgangslage (Matrix vom 24.12.2026):** 139 Cue-Zeilen: 78 P0, 55 P1, 6 P2. Davon 20 Zeilen mit QA-Zuordnung (14 eindeutige QA-Dateien), 10 Zeilen mit ungeprüften CC0-Rohkandidaten und **109 Zeilen ohne Kandidaten-Match**. Die 109 sind Cue-Bedarfe, nicht automatisch 109 verschiedene Dateien: gemeinsame Soundfamilien, Varianten und Takes müssen vor dem Download dedupliziert werden. Zusätzlich existieren 180 importierte WAV-Rohkandidaten. Der technische Batch ist abgeschlossen: 180 WAV-Originale wurden per SHA-256 gegen den Upstream-Katalog geprüft und als 180 OGG/Vorbis-QA-Kopien (mono, 44,1 kHz) in 16 Quell-/Kategoriegruppen einsortiert; 0 identische SHA-256-Dubletten-Gruppen. Originale blieben unverändert. Technische QA ist keine Hörfreigabe und kein Cue-Match; die Dateien bleiben `UNHEARD_NOT_CUE_MATCHED` und zählen noch nicht als bestätigte Cue-Abdeckung.
- **Verbindliche Reihenfolge:**
  1. **Bestand prüfen (technischer Importbatch erledigt):** Alle 180 WAV-Quellen und die 180 abgeleiteten QA-Kopien sind mit Pfad, Dauer, Format, SHA-256 und Katalogkategorie in `game_assets/audio/sfx/source_candidates/free-sfx-library/processed_qa/AUDIO_CANDIDATE_CATALOG.csv` erfasst. Offen bleibt die tatsächliche Hörprüfung und Zuordnung jeder Datei zu passenden `sound_id`-Einträgen der Matrix. Keine vorhandene Datei erneut beschaffen oder durch einen ähnlich benannten Treffer ersetzen.
  2. **Download-Recherche pro gemeinsamer Cue-Familie:** Zuerst konkrete Originalaufnahmen aus geeigneten Bibliotheken suchen und herunterladen. Priorität: CC0-Packs/-Einzeldateien (u. a. UntamedPixels 800-SFX-Pack nach Prüfung der enthaltenen `LICENSES.txt`, Kaino CC0 Library, BVKER CC0 Foley, Kenney/OpenGameArt CC0, passende Freesound-CC0-Originale); danach CC-BY/andere kommerziell nutzbare Lizenzen nur mit eindeutigem Einbettungsrecht und vollständiger Attribution. Pixabay/Mixkit nur dateiweise nach Prüfung ihrer Lizenz- und Weitergabebedingungen. Ein fehlender automatisierter API-/Runner-Zugang ist **kein Ausschlussgrund**: manuelle Originaldownloads sind zulässig, wenn sie reproduzierbar dokumentiert werden können.
  3. **Treffer fachlich prüfen:** Jede Datei tatsächlich anhören und auf realistische Klangfarbe, Perspektive, Aktion, Material, Dauer, Loop-Fähigkeit und technische Qualität prüfen. Dateiname, Tags oder Lizenz allein sind kein Qualitätsnachweis. Keine falschen Material-/Aktionszuordnungen und keine bloßen Duplikate als Varianten.
  4. **Originale sichern und verarbeiten:** Originaldatei unverändert behalten; Urheber, exakte Quelle/URL, Lizenzversion/-text, Abrufdatum, Originalname/-format/-dauer/-größe und SHA-256 erfassen. Erlaubte Schnitte/Varianten und Bearbeitungen dokumentieren; danach mit der bestehenden Audio-QA-Pipeline auf mono 44,1 kHz OGG/Vorbis verarbeiten. Rohdatei, QA-Datei und Provenienz bleiben eindeutig verknüpft.
  5. **Plan B erst nach erfolgloser Suche:** Wenn für einen konkreten Cue nach dokumentierter Suche kein passender Download existiert oder alle Treffer hörbar ungeeignet sind, den Grund samt geprüften Quellen festhalten und erst dann selbst produzieren/generieren. Keine zufälligen Synthese-Sounds als Lückenfüller und keine bloße Umbenennung unpassender Dateien.
  6. **Vollständigkeits-Gate:** Für jede der 109 offenen Cue-Zeilen muss ein passender heruntergeladener Originalkandidat mit Provenienz/QA vorliegen oder eine begründete Plan-B-Produktion dokumentiert sein. Gemeinsame Familien und benötigte Takes/Loop-Stems werden dedupliziert, ohne Szenenbedarfe still zu streichen.
  7. **Erst nach Asset-Vollständigkeit integrieren:** Keine weitere szenenweise/random Runtime-Vertonung, bis der Gesamtbestand beschafft/produziert, technisch geprüft und katalogisiert ist. Danach die fertigen Assets gesammelt pro Szene/Familie integrieren und Sounddesign/Mix durchführen. Nutzer-Hörproben bleiben gebündelt pro Szene/Kategorie; QA ist keine Runtime-Freigabe.
- **Bisheriger Recherchefortschritt (24.12.2026):** Geeignete Download-Ansätze identifiziert: UntamedPixels (800 WAV-SFX, CC0-Angabe, 252 MB; enthaltene Einzelquellen/Lizenzen prüfen), Kaino (1.397 CC0-Sounds, WAV/MP3-Download, u. a. Ambience/City/Factory/Nature/Footsteps), BVKER (CC0-Foley-/Footsteps-Bibliothek) sowie mehrere einzeln als CC0 gekennzeichnete OpenGameArt-Packs. Bestehende Freesound-CC0-Kandidaten bleiben nutzbar, sobald Originaldownloads rechtmäßig verfügbar sind. Die Quellen sind Shortlist-Kandidaten, noch keine heruntergeladenen oder QA-geprüften Projektdateien.
- **Zwischenergebnis (25.12.2026):** Der vorhandene 180-WAV-Bestand ist technisch vollständig inventarisiert und konvertiert: 180 Originale unverändert, 180 OGG/Vorbis-QA-Kopien in 16 Kategorien, SHA-256 gegen Upstream-Katalog geprüft, 0 exakte Inhaltsdubletten. Manifest und technische Dokumentation liegen unter `game_assets/audio/sfx/source_candidates/free-sfx-library/processed_qa/`. Hörprüfung, Einzeldatei-Lizenzprüfung und Cue-Matching bleiben offen; deshalb bleibt der Gesamt-Task `IN_PROGRESS`.

---

## P0/P1 · AUDIO — Audio-Technik-Fixes & Harvest-Cues (separater Commit oder nach Matrix)
- **Status:** `DONE`
- **Scope:** `tool/assets/process_audio.py`, `tool/assets/test_process_audio.py`, `lib/ui/game/world_stage_screen.dart`, `lib/ui/harvest/harvest_screen.dart`, `lib/app/my_app.dart` und zugehörige Tests unter `test/`.
- **Aufgabe:**
  1. **`process_audio.py` RMS-Bug fixen:** RMS-Messung hinter `silenceremove` verschieben (bisher davor gemessen) + gezielten Python-Regressionstest ergänzen.
  2. **Footstep-Material-Fallback korrigieren:** Falschen Holz-Fallback für `S03_wohnzimmer`/`S04_schlafzimmer_growzelt` und pauschalen Beton-Fallback für `S09`/`S10` gemäß `AUDIO_SPEC.md` aus dem Runtime-Mapping entfernen (Holz nur auf S01-Treppe, Beton nur auf bestätigten S01/S05/S06-Außenflächen).
  3. **HarvestScreen-Feedback schließen:** Vorhandene `AudioCue.uiConfirm` / `AudioCue.uiError` (keine neuen Dateien!) an Curing starten/abschließen, Ernte einlagern und Überschuss/verdorbene Ernte entsorgen in `harvest_screen.dart` verdrahten + Widget-Test ergänzen.
- **Ergebnis:** One-Shot-RMS/Peak werden nach `silenceremove` auf temporärem PCM gemessen (Processor 1.3.0); Python-Regressionstest ergänzt. Footsteps sind auf S01-Holz und S05/S06-Beton begrenzt; S03/S04/S09/S10 und unbelegte Flächen bleiben stumm. Harvest-Aktionen verwenden die vorhandenen `uiConfirm`-/`uiError`-Cues; App-Callback und Widget-Test für Entsorgungs-/Abschlussfeedback ergänzt. Keine neuen Audio-Dateien.

---

## P1 · TTS-A — Spiel-Voice-Katalog (Sprecher, Sätze & Varianten gegen Eintönigkeit)
- **Status:** `DONE`
- **Scope:** `docs/tts/VOICE_LINE_CATALOG.md`.
- **Ergebnis:** 10 Szenen und reale Interaktions-/UI-Flows geprüft; Sprecher nur für belegte Spielmomente festgelegt (Shopkeeper S01, Seedshop-Off, System-/GrowLink-Ereignisse, Exam-Ergebnis). Nicht vorhandene Tutorial- und Park-NPC-Dialoge sowie gesperrte/Übergangsszenen bewusst ausgeschlossen. Katalog enthält 20 Cue-Gruppen mit 70 kurzen DE-Varianten; CPU-Generierungsaufwand aus Benchmark-RTF #180 auf ca. 7,4 min geschätzt.
---

## P1 · TTS-B — Backend auf `gabriele-mastrapasqua/qwen3-tts` umstellen (natives `--emotion`/STEER, `--rate`, `--volume`, `--steer-weight`, Inline-Tags)
- **Status:** `DONE`
- **Scope:** `.github/workflows/tts-cpu-engine-build.yml`, `.github/workflows/tts-benchmark-manual.yml`, `.github/workflows/tts-runner-tests.yml`, nativer TTS-JSONL-Adapter/Runner, Benchmark-Matrix & Tests, `docs/tts/TTS-05-BENCHMARK.md`.
- **Technische Entscheidung:** Der Upstream-HTTP-Request-Vertrag dokumentiert kein `steer_weight`; deshalb verwendet der persistente JSONL-Runner die native CLI pro nicht gecachtem Job. So werden alle geforderten Controls ohne HTTP-/Instruct-Workaround nativ übergeben.
- **Ergebnis:** Build, Runner, Benchmark und Tests auf `gabriele-mastrapasqua/qwen3-tts` (`ef339be58a778b062e1c14382347964552eae007`) umgestellt. Pure-C/OpenBLAS-Build und Safetensors-Modell; native `--emotion`, `--steer-weight`, `--rate`, `--volume`, `--instruct`, Inline-Markup sowie INT8/INT4/BF16. GGUF-Quantisierungen und der Serveurperso-Backend-Fallback samt Tests entfernt; keine FFmpeg-Prosodie-Nachbearbeitung und keine englischen Emotion-Instruct-Fallbacks. Neue native Backend-Regressionstests und 37-Job-Dry-Run-Gate; CI läuft beim Push.

---

## P1 · WORLD — Asset-Vertrag für fehlende MVP-Grafiken
- **Status:** `DONE`
- **Scope:** `docs/assets/MVP_MISSING_ASSETS_SPEC.md` (ausschließlich Spezifikation + dieses Status-Update; keine Bild-/Runtime-Dateien).
- **Ergebnis:** Sofort nutzbarer Gemini-Vertrag für 6 Pflanzensorten × 6 Wachstumszustände, exakt 15 katalog-/mappinggebundene Starter-Equipment-Produkte sowie S09_job_lager und S10_entsorgung erstellt. Kanonisches Manifest-/Summary-Schema, Pfad-/Layer-/Raster-/Sequenzregeln und harte Import-/QA-Gates definiert; bestehende Assets und Gameplay-Daten bleiben unverändert.

---

## P1 · ASSETS — `out_sh_t3_02` nachkeyen (Weißrahmen entfernen)
- **Status:** `OPEN`
- **Scope:** `game_assets/sprites/equipment/frames/out_sh_t3_02_*.webp`, `game_assets/sprites/equipment/equipment_frames_index.json`. *(Ausnahme von der Bild-Regel: genau diese 4 WebP-Frames dürfen ersetzt werden.)*
- **Problem:** Die Quelldatei `game_assets/sprites/equipment/out_sh_t3_02__grid2x2__m_NEW.jpg` (`1152×864`, 4 Zellen: `shop_card`, `tent_active`, `tent_off`, `tent_alt`) wurde mit einem reinweißen Rahmen geliefert: **18 px Außenrahmen** rundum + **16 px Mittelkreuz-Trenner** (`x=568..583`, `y=424..439`). Innen liegt normales Magenta (`RGB [255, 10, 255]`). Weil `two_pass_keyer` vom Bildrand aus flutet, hat der Weißrahmen das Keying blockiert.
- **Aufgabe:**
  1. Vor dem Keying entweder die reinweißen Ränder/Trenner der 4 Zellen auf **#FF00FF** füllen **oder** pro Zelle die **18 px Außen- / 8 px Innenkanten** wegschneiden (z. B. direkt mit `tool/assets/two_pass_keyer.py` → `remove_key_two_pass(..., background='magenta_#FF00FF')`, anschließend mit 6 px Rand trimmen).
  2. Die 4 WebPs (`out_sh_t3_02_shop_card_trans_QA.webp`, `tent_active`, `tent_off`, `tent_alt`) ersetzen und den `UNKEYED`-Hinweis in `equipment_frames_index.json` entfernen sowie die neuen Dateigrößen aktualisieren.
  3. **Hinweis:** Die 4 Frames werden in `equipment_frames_catalog.dart` danach automatisch genutzt (kein Dart-Code nötig).
- **Ergebnis:** *(hier 1–2 Zeilen eintragen)*

---

## P1 · WORLD/GAME — Importierte Equipment-Frames an Shop & Zelt anbinden
- **Status:** `DONE`
- **Scope:** `game_assets/sprites/equipment/equipment_frames_index.json` (read-only), `lib/game/**`, `lib/ui/shop/**` (inkl. `growshop_equipment_mapping.json` falls vorhanden) und zugehörige Tests unter `test/`.
- **Problem:** 128 Growshop-Equipment-Sheets sind jetzt als 514 transparente WebP-Frames in `game_assets/sprites/equipment/frames/` samt `equipment_frames_index.json` im Repo, aber noch nicht in das Shop- und Zelt-Rendering verdrahtet.
- **Aufgabe:**
  1. Bestehendes Equipment-Mapping/Rendering im Shop (`shop_card`) und im Growzelt (`tent_active`, `tent_off`, `tent_alt`) prüfen.
  2. `equipment_frames_index.json` sauber anbinden (sauberer Fallback, falls für ein Produkt wie die 21 fehlenden `sem*`-Items noch kein Frame existiert).
  3. Kurze gezielte Unit-/Widget-Tests für Mapping + Fallback ergänzen (`very_good_analysis` grün).
- **Ergebnis:** Read-only-Index und Frame-Verzeichnis als Flutter-Assets registriert; Shop-Karten verwenden `shop_card`, das Zelt `tent_off`/`tent_active` und unterstützt `tent_alt`.
  Produkt-ID-Mapping, fehlende `sem*`-Frames und die vier UNKEYED-Frames behalten sichere Fallbacks; Parser-, Coverage- und Widget-Regressionstests ergänzt.

---

## Nutzer-Lieferungen & optionale Hörprüfungen *(Hörprüfungen sind KEINE Blocker!)*
1. **P0 · Kurse & Fragenpools (Gemini):** DE/EN-Lerninhalte & Prüfungsfragen für Kerntracks **T1, T8, T9** nach `game_assets/runtime/content/` liefern (aktuell nur 1 DE-Datei vorhanden).
2. **P1 · Fehlende MVP-Grafiken (Gemini):** Pflanzenwachstums-Sequenzen (`sprites/pflanzen/`), Ernte/UI, `S09_job_lager`-Bilder, 21 fehlende `sem*`-Equipment-Sheets, 9 fehlende `clone_*`-Sheets sowie lesbare Dateinamen für `seedshop_products` und `S07_balkon`.
3. **Optional (wann immer du willst) · Audio-Probehören:** Immer gebündelt als **eine Sammel-Aufnahme pro Szene/Kategorie** (nicht 14 lose Einzel-Clips) — blockiert keine weiteren Audio-Tasks.
4. **Optional · TTS-Hörprüfung:** Artifact `17700904376` aus Benchmark-Run `#180` (`vivian_all_variants.wav`).

---

## Operations / QM (Antigravity — nur VM-/CI-gebundenes & Fallback)
- **QM-Gate nach jedem Spezialisten-Commit:** `dart format`, `flutter analyze`, `tool/check.dart`, gezielte Tests & CI-Check (inkl. `ASSETS · Build 3D Characters` bei `CHAR-BLENDER`).
- **Lokales Blender (nur Fallback):** Nur nutzen, falls der GitHub-Blender-Run für `CHAR-BLENDER` zu langsam oder iterationslastig wird.
- **C01-LEGACY & WORKFLOWS (P1, nach CHAR-BLENDER):** 82 alte 2D-C01-Sprites, 4 `c01_*.dart`-Dateien, 3 alte C01-Workflows + `dev-build-pipeline.yml` (`cancel-in-progress: true`) & Legacy `home_screen`/`shop_screen` bereinigen (kleiner Aufräum-Task oder delegiert).
- **RELEASE-QA (P1):** Android Release-Signing, Backup/Restore-CI-Lauf, `SEC-06` (`Pillow > 13.0.0` sobald auf PyPI).
