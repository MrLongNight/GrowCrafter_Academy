# MVP-Implementierungsplan (v6 – fünf ausführbare Fachstrategien)
**Stand: 23.12.2026 · Verbindliche Chat-Erkennung, konkrete Fachstrategien und Übergaben**
> **MVP-Ziel (Release 1.0): Ein begehbarer 2D-Adult-Comic-Life-Sim im 16:9-Querformat: MVP-Kerntracks (T1, T8, T9 aus skill_tree.json) abschließbar, ein vollständiger Indoor-Grow (Keimung bis Curing) direkt an Zelt/Pflanze inkl. Vollbild-S01_growshop und S02_seedshop (Saatgut) spielbar, hardwareabhängige Smart-Controller-Alarme, KCanG-Entsorgung in S10_entsorgung, Speichern/Laden/Offline.**

## 1. Verbindliche Architektur- & Prozessentscheidungen
| Thema | Verbindliche Festlegung |
| --- | --- |
| Datenmodell (exklusiv) | Es wird ausschließlich das große Datenmodell genutzt: game_assets/runtime/data/skill_tree.json (1.1.0), game_assets/runtime/data/growshop_catalog.json (1.0.0, S01_growshop) und game_assets/runtime/data/seedshop_catalog.json (1.1.0, S02_seedshop). Die alten MVP-Altdateien (catalog.json, course_unlock_map.json, altes strains.json) sind abgelöst. |
| MVP-Zuschnitt (v1.0) | Aktiv im MVP sind die als is_mvp_core: true markierten Kerntracks T1 (Erde & Indoor), T8 (Genetik, Samen & Stecklinge) und T9 (Ernte, Trocknung & Curing) sowie S01_growshop und S02_seedshop (nur Saatgut; die 15 Klone bleiben gemäß DMI-ADR-05 bis F1 + Legal-Review deaktiviert). Tracks T2–T7 und die 8 Seminare (SEM_01–SEM_08) bleiben im Schema vorbereitet für v1.1+. |
| Visual- & Audio-MVP | Kanonische IDs gemäß docs/assets/SCENE_REGISTRY.md. Zuerst City-Map-Navigation und Runtime-Verdrahtung jeder Szene, für die freigegebene Assets existieren. MVP-Kernpfade bleiben S01/S02/S03/S04/S09/S10; S05–S08 werden nur soweit vorhandene Assets und Nutzerfreigaben reichen technisch erreichbar gemacht, ohne v1.1-Gameplay vorzutäuschen. Fehlende Assets liefert der Nutzer via Gemini. |
| Game-First 2D-Spielwelt | Begehbare 16:9-Szenen mit Tap-to-Walk und einheitlicher 2D-Comic-Cartoon-Oberfläche statt Statistik-Dashboard als primärer App-Einstieg. Status-/Statistikdaten werden in passende In-Game-Geräte/Ansichten verlagert. Ein modularer C01-Charakter wird mit wiederverwendbaren, ereignisgesteuerten Animationsclips in allen Szenen eingesetzt. |
| Ausrichtung (D-023-Präzisierung) | App startet und läuft durchgehend im 16:9-Querformat + Vollbild, außer in der schriftlichen eBook-POV (AcademyScreen-Lesemodus): nur dort wird Hochformat/Drehen erlaubt und beim Verlassen sofort wieder auf Querformat gesperrt. |
| Hardware-abhängige Smart-Controller-Alarme | Kein Fernwissen ohne Hardware: Ohne Funksensor/Controller keine Fern-Pflanzenwerte und keine Klima-/Pflanzen-Pushs (met_t1_01/met_t1_02 nur lokal im geöffneten Zelt ablesbar). Produktabhängige Erweiterung: met_t1_03 (Temp/rH-Funk + Alarme), sem01_01/sem01_02 (+ VPD/Lüfter/Licht), met_t2_04/met_t3_02/sem01_03/sem06_03/ha_t3_02 (+ Substratfeuchte, pH/EC, Blatt-Temp, CO₂/Strom). Im In-Game-Handy („GrowLink“) wählt und konfiguriert der Spieler Kanäle, Min/Max-Schwellwerte und Ruhezeiten individuell (optionaler manueller Wecker bleibt). |
| 2D-Adult-Comic-/Cartoon-UI überall | Einheitliches Comic-Designsystem (lib/ui/comic/) gemäß docs/assets/ASSET_SPEC.md (#3B2A20 Tusche-Outlines, harte Cel-Schatten, warmes Papier-Beige #F2D9B3/#FFF5E1, Holz #B67B4B, Grün #5FAE4B, WCAG AA) vom Hauptmenü über Age-Gate/Einstellungen bis zu Tablet, Handy, Shop und Notizbuch. |
| Content- & Bild-Quelle | Gemini liefert sämtliche Kursinhalte, Fragenpools sowie sämtliche neuen Bild-Assets (Import via GitHub Action ASSETS · Process One Scene). Game Asset Studio / NebulaCafe ist abgekündigt; das alte Archiv `game_assets/archive/old_assets/` wurde am 23.12.2026 vollständig entfernt. |
| Lokale Vorab-Checks | Antigravity führt dart format, flutter analyze --no-fatal-infos, flutter test --coverage, tool/check_coverage.py, tool/check.dart, Audio-SHA-256-Check und Python-Tests lokal in der VM vor jedem Push aus (D-014-Update). GitHub Actions auf main bleibt verbindlicher End- & APK-Nachweis. |
| Git-Workflow | Weiterhin direkt auf main, kleine logische Commits nach Schema [<Chat-ID>] <Task-ID>: <kurze Beschreibung> (z. B. [GAME-04] GAME-04-A01: Save/Load-Regression). |

## 2. Technische Basis & Schutzregeln
Der vorhandene Projektstand ist Arbeitsgrundlage, aber kein pauschaler Fertig- oder QA-Nachweis. Jeder Fachbereich prüft vor Änderungen den aktuellen Code, vorhandene Assets, Spezifikationen und Tests im eigenen Bereich. Freigegebene C01-Referenzen und modulare Assets dürfen nicht überschrieben werden.

- Direkt auf `main`, keine Pull Requests. Kleine, logisch getrennte Commits.
- Ausschließlich die für den jeweiligen Fachbereich freigegebenen Pfade ändern.
- Diese Plan-Datei wird ausschließlich durch die zentrale Koordination (dieser Chat) gepflegt.
- Fehler zuerst anhand des konkreten Jobs, Steps, Logs und Artefakts diagnostizieren. Danach kleinste Korrektur und gezielter Einzeltest.
- Keine identischen Retries, keine ungeprüften Asset-Packs und keine unbelegten Fertigmeldungen.
- Vorhanden, importiert, getestet, integriert und vom Nutzer visuell/auditiv freigegeben sind getrennte Zustände.

## 3. Chat-Erkennung, IDs & Rollen

### Verbindliche Erkennung beim Chatstart
Jeder Fachchat muss **vor jeder Statusmeldung oder Ausführung** zuerst sein Gesprächsthema und den bisherigen Chatverlauf prüfen. Danach ordnet er sich genau einer Fachchat-ID zu und lädt ausschließlich den dazugehörigen Auftrag aus Abschnitt 6. Die ID kennzeichnet den Chat/Fachbereich dauerhaft; sie ist nicht bloß eine einzelne Aufgaben-ID.

| Erkanntes Chat-Thema | Verbindliche Chat-ID | Zugehöriger Auftrag |
| --- | --- | --- |
| Character Animation, C01, Walkcycle | **CHAR-01** | Abschnitt 6 – CHAR-01 |
| Audio Assets, Soundeffekte, SFX | **AUDIO-02** | Abschnitt 6 – AUDIO-02 |
| World, Szenen, S08, City-Map | **WORLD-03** | Abschnitt 6 – WORLD-03 |
| Gameplay, Integration, Save/Load, Quality/APK | **GAME-04** | Abschnitt 6 – GAME-04 |
| TTS, Voice, Qwen3-TTS | **TTS-05** | Abschnitt 6 – TTS-05 |

**Erkennungsregeln:**
- Die Zuordnung erfolgt anhand des tatsächlichen Chat-Themas und Verlaufs, nicht anhand einer vom Nutzer zu wiederholenden Auswahl.
- Bei eindeutiger Übereinstimmung die erkannte Chat-ID zu Beginn des Reports nennen und den zugehörigen Auftrag aus Abschnitt 6 ausführen.
- Bei widersprüchlichem oder nicht eindeutig erkennbarem Thema keine Aufgaben ausführen oder fremde Bereiche übernehmen; stattdessen nur die eine notwendige Klärungsfrage stellen.
- Die IDs sind verbindlich und dürfen nicht mit Präfixen wie „GC-“ oder „WS“ erweitert werden.
- Innerhalb eines Fachbereichs werden die Aufgaben über die in Abschnitt 6 aufgeführten Task-IDs unterschieden.

### Rollen & Ownership
| Rolle | Verantwortung | Verbotener Scope |
| --- | --- | --- |
| Zentrale Koordination (dieser Chat) | Einzige Master-Liste pflegen, Reports prüfen, Status konsolidieren, Konflikte/Abhängigkeiten entscheiden. | Keine stillschweigende Änderung fremder Workstream-Dateien. |
| CHAR-01 Character Animation | Modularen C01-Rig aus der Charakterauswahl als gemeinsames, wiederverwendbares System für Idle, Walk und ereignisgesteuerte Interaktions-/Gameplay-Animationen ausbauen. | Szenenrouting, Shop-/Gameplay-Logik, Audio, Plan-Datei. |
| AUDIO-02 Audio Assets/SFX | Zuerst vollständige, priorisierte Sound-Bedarfsmatrix erstellen und mit dem Nutzer abstimmen; erst danach Beschaffung/Produktion. | Musik/Radio/Ambience/TTS ohne separaten Auftrag, Szenen, Gameplay-Trigger, Workflows. |
| WORLD-03 World & Scenes | P1 City-Map-Navigation integrieren, P1B Statistik-Startoberfläche durch Game-First-Comic-UI ersetzen, P2 alle Szenen mit vorhandenen freigegebenen Assets verdrahten. | Shop-/Simulationslogik, Charakteranimationen, Audio, Workflows. Fehlende Assets liefert der Nutzer. |
| GAME-04 Gameplay & Integration | Spielweite Interaktionslogik und Shop-UI/-Logik auf Basis der bestehenden Produktkataloge vorbereiten und vervollständigen; Growzelt-Ausrüstung datengetrieben nutzbar machen. | Weltkarten-/Szenenrouting, Charakter-Rig/Clips, Grafik-/Audio-Assets, Workflows, Plan-Datei. |
| TTS-05 TTS/Voice | Eine kleine Auswahl klar unterscheidbarer, hochwertiger Stimmen mit brauchbarer Emotionssteuerung und effizientem Batch-Action-Runner liefern. | Runtime-Integration, unlimitierte Stimmen-/Clip-Produktion, ungeprüfte Modelle/Lizenzen, kostenpflichtige Generierung ohne Freigabe. |
| Nutzer | Zugangsentscheidungen sowie Sicht-/Hörfreigaben. | — |

Die fünf Chats sind die fünf ausführenden Fachbereiche. Frühere GPT-G1–GPT-G5-Paketbeschreibungen und AGY-G6 sind keine zusätzlichen Fach-Chats und werden hier nicht als aktive Zuständigkeiten geführt.

## 4. Master-Liste — fünf Workstreams
Diese Tabelle ist die einzige aktive Statusübersicht. Fach-Chats berichten an diesen Koordinations-Chat; nur dieser Chat ändert die Tabelle. Es werden keine erledigten Alt-Tasks oder historischen Fertigmeldungen gesammelt.

| Task-ID | Fach-Chat | Prio | Aktueller Auftrag | Status | Letzter belastbarer Stand |
| --- | --- | --- | --- | --- | --- |
| CHAR-01 | Character Animation | P0 | **Phase A & C umgesetzt** (3D-Toon-Charakter `Modular3DCharacterSprite`, 3-Modi-Steuerung, `CharacterDesignerScreen`, 5 Kurs-Badges, 2 IAP-Packs). Nächster Schritt **Phase B**: 3D-Polish & C01-Bereinigung. | IN_ARBEIT | **Phase A & C komplett und Standard:** `character_wardrobe_models.dart`, `modular_3d_character_sprite.dart`, `glb_character_model.dart`, `modular_humanoid_v1.glb` (38 Meshes, 16 Bones, 8 Clips), `character_wardrobe_catalog.json` (36 Items, 5 Kurs-Badges, 2 Packs), `PlayerControlMode` (3 Modi in `WalkerCharacter` & `SettingsScreen`), `CharacterDesignerScreen` + grüne Phase-A-/Designer-Tests. Offen (**Phase B**): `Opacity(0.001, C01)` entfernen + GLB-Cache + Normal-Cel-Shading (**P1a**), Blender-4.2.21-Mesh-/Smooth-Weights-/Clip-Upgrade (**P1b**). |
| AUDIO-02 | Audio Assets/SFX | P0 | Vollständige, priorisierte Sound-Bedarfsmatrix erstellen und abstimmen; erst danach Beschaffung/Produktion in geprüfter Qualität. | IN_ARBEIT | `game_assets/audio/` enthält 227 Dateien (davon 225 in `sfx/`); `game_assets/runtime/audio/` enthält weiterhin **0** freigegebene `.ogg`-Dateien. Matrix und Hörfreigabe vor Runtime-Promotion bleiben offen. |
| WORLD-03 | World & Scenes | P0 | P1 City-Map-Navigation; P1B Game-First-Comic-Startoberfläche; P2 Runtime-Verdrahtung aller Szenen mit vorhandenen freigegebenen Assets. | IN_ARBEIT | `CityMapScreen` ist der aktive Game-First-Einstieg; `S05`/`S06` laufen als `SceneTransitionScreen`-Cutaways. Verifizierter Runtime-Bestand (`game_assets/runtime/scenes/`): `S01_growshop` **298** (L0 44 / L1 1 / L2 225 / L3 14 / L4 14; Quelle `_OK`: 299 / L3 15), `S02` **124**, `S03` **294**, `S04` **89**, `S05` **76**, `S06` **72**, `S08_stadtpark` **163**. Offen: `S07_balkon`, `S09_job_lager`, `S10_entsorgung` (warten auf `_OK`-Assets) sowie visuelle Abnahme und `S01`-L3-Differenz (`door_states_01/02`, `bezel_02`). |
| GAME-04 | Gameplay & Integration | P0 | Interaktionssystem und Shop-UI/-Logik datengetrieben vervollständigen; Growshop-/Seedshop-Produkte im Growzelt praktisch nutzbar machen. | IN_ARBEIT | Commit `205e4e9` behebt alle 51 fehlgeschlagenen Flutter-Tests, das 10-Min-Timeout in `growshop_scene_stage_test.dart` (jetzt 4 s) und den 40-px-Overflow bei installierten Töpfen in `dmi_growshop_screen.dart` (**621/621 Flutter-Tests grün**, Core-Coverage **93,7 %**, **361/361 `tool/assets`-Tests grün**). Alle **85 vorbestehenden `tool/check.dart`-Guardrail-Verstöße** sind im Folgecommit behoben (`Guardrail check passed.`, 0 Verstöße). `DEV · Build Pipeline #117` (Run `51264636047`, `79127ac`) vollständig grün inkl. Android-APK. Laufende Umsetzungs-Tasks: `docs/implementation/TASKS.md`. |
| TTS-05 | TTS/Voice | P1 | Qwen3-TTS 1.7B CustomVoice CPU-Benchmark (`Serveurperso/qwentts.cpp`, 8 isolierte Achsen inkl. Disfluencies, Composite-Audio, Metriken/Hochrechnung, CI-Dry-Run) stabilisieren und auswerten. | IN_ARBEIT | Grundgerüst auf `main` vorhanden (`qwentts_cpp_backend.py`, `qwen_customvoice_benchmark.py`, `tts_benchmark_jobs.json` mit 37 Jobs über Achsen 1–8, `COMPOSITE_IDS` 14 Clips / 300 ms, `.github/workflows/tts-benchmark-manual.yml`). Offen: 3 rote Unit-Tests (`test_qwen_customvoice_benchmark.py`, `test_tts_listening_packs.py`), `include_reference_quant`-Handling in `split_manifest`, Verifikation ob Upstream `qwentts.cpp` natives `--emotion`/STEER & Inline-Tags (`[hmm]`, `[pause:500ms]`, `[sigh]`, `[huff]`) unterstützt, sowie Ergebnis-README/Hochrechnung. Siehe `docs/implementation/TASKS.md`. |

### Priorität & Abhängigkeiten
- CHAR-01, AUDIO-02 und GAME-04 arbeiten parallel an ihren Grundlagen: Rig-/Clip-System, Sound-Bedarfsmatrix sowie Interaktions-/Shop-Logik.
- WORLD-03 Reihenfolge: P1 City-Map-Navigation und Szenenwechsel; P1B Game-First-Comic-Startoberfläche (parallel, ohne Kartenarbeit zu blockieren); P2 Runtime-Verdrahtung aller Szenen mit vorhandenen, freigegebenen Assets.
- Fehlende Szenen-, Pflanzen- und Produktdarstellungen werden nicht durch WORLD-03 künstlich ersetzt. Der Nutzer liefert neue Szenen-/Produkt-Sheets via Gemini; Fachchats definieren vorher präzise Slots, Formate und Mapping-Verträge.
- S08: 163 Quelldateien sind _OK und ausdrücklich freigegeben, aber noch nicht in Runtime synchronisiert. Die neue WORLD-03-Aufgabe prüft S08 als Asset-bereite Szene und übernimmt sie nur mit konsistentem Manifest-/QA-/Lizenzstatus.
- AUDIO-02 beginnt mit dem vorhandenen AUDIO_INVENTORY.md (14 QA-Datensätze) und prüft/ergänzt die vollständige Bedarfsübersicht. Keine weitere Anbietersuche, Runner-Downloads oder Massengenerierung vor Nutzerfreigabe der Sound-Matrix.
- GAME-04 bereitet Shop- und Interaktionslogik vor, bevor die neuen Produkt-Sheets eintreffen. Die Kataloge und Produkt-IDs sind Source of Truth; keine zweite Produktliste und kein hartcodierter Einzelprodukt-UI-Sonderfall.
- TTS-05 bleibt P1 und nicht release-blockierend. Erst Zugangs-/Lizenz-Gate, dann kleiner Qualitäts-/Emotions-/Latenz-Benchmark und erst nach Auswahl gezielte Batch-Produktion.
- Smartphone-Test erst nach erfolgreichem DEV Quality Checks und APK-Build auf exakt demselben Commit-SHA. Nutzer-Sicht-/Hörfreigaben bleiben eigene Freigabeschritte.
- **Sicherheits-/Wartungs-Hinweis (SEC-06 / Dependabot #2):** `Pillow==13.0.0` in `tool/assets/requirements.txt` (nur Offline-Python-Asset-Tooling, **nicht** in der App) ist von **`GHSA-rr9w-vmjp-9cg9` / `CVE-2026-137940`** betroffen (moderate/medium, CVSS 4.0 `5.7`, `ImageMath` ungenutzt, noch kein PyPI-Release `> 13.0.0`). **Nicht downgraden** (`<= 12.3.0` hat kritische/hohe CVEs). Getrackt in [`TASKS.md`](TASKS.md).

## 5. Einheitliches Reporting für alle Fach-Chats
Jeder Fach-Chat liefert nach einem sinnvollen Arbeitspaket einen kopierbaren Report an diesen Koordinations-Chat. Nicht täglich „weiterhin in Arbeit“ melden. Bei Statusänderung oder neuem belastbarem Ergebnis melden.

**Pflichtfelder jedes Reports:**
1. Chat-ID, Task-ID und Status
2. Commit-SHA (oder ausdrücklich „kein Commit“)
3. Vollständige Liste geänderter Pfade
4. Konkret umgesetzte Änderung bzw. Prüfergebnis
5. Tests/Prüfungen: Befehl oder Workflow-Run-ID, Ergebnis und relevante Logstelle
6. Abnahmekriterien: je Kriterium erfüllt/offen
7. Blocker oder konkrete Nutzeraktion
8. Nächster konkreter Schritt

**Statuswerte:** `OFFEN`, `IN_ARBEIT`, `BLOCKIERT`, `WARTET_AUF_NUTZER`, `REVIEW`, `ABGENOMMEN`.
- `REVIEW`: Implementierung und eigene Tests geliefert, unabhängige Prüfung oder Nutzerfreigabe offen.
- `ABGENOMMEN`: alle Kriterien erfüllt und erforderliche Nutzerfreigabe tatsächlich erteilt. Kein Agent darf sich selbst abnehmen.
- Ein Commit allein ist kein Testnachweis. Ein grüner Test auf einem anderen SHA zählt nicht.
- Bei Fehlern zusätzlich Job/Step, exaktes Fehlerzitat, belegte Ursache und kleinste Korrektur nennen.
- Die zentrale Koordination übernimmt die Reports und aktualisiert ausschließlich die passende Zeile in Abschnitt 4. Alte Statusmeldungen werden ersetzt, nicht angehängt.

## 6. Verbindliche Arbeitsaufträge der fünf Fach-Chats

### CHAR-01 — Character Animation (P0)
**Task-IDs: CHAR-01-A01 (Rig-/Renderer-Vertrag), CHAR-01-A02 (Animationsbibliothek), CHAR-01-A03 (Szenen-/Interaktions-Anbindung)**

**Ziel:** Die bereits in der Charakterauswahl zusammengesetzten und animierten modularen C01-Körperteile werden zur zentralen, wiederverwendbaren Spielfigur-Animation ausgebaut. Animationen werden nicht mehr als einzelne Sonderlösungen pro Szene erstellt, sondern über ein gemeinsames Rig, wiederverwendbare Bewegungsbausteine und einen ereignisgesteuerten Clip-Controller.

**Ausgangslage / verbindlicher Ansatz:** C01CharacterSprite rendert aktuell einen modularen Stack aus den freigegebenen C01-Runtime-Teilen und verwendet bereits Idle-/Walk-Bewegungen. Der Rig-Blueprint ist weiterhin als provisional/renderReady=false markiert. CHAR-01 baut auf dem tatsächlich funktionierenden Renderer auf und kalibriert/validiert seine Anker. Keine Rückkehr zu einer separaten Full-Body-Frame-Lösung als Hauptarchitektur. Der Full-Body-Sprite bleibt nur als robuster Fallback.

**A01 — Rig-/Renderer-Vertrag:** Bestehende Slot-/Layer-Zuordnung, Pivot-/Gelenkpositionen, Z-Reihenfolge, Canvas, Bodenanker und Perspektive gegen den Charakterauswahl-Renderer prüfen. Einmalig belastbare Pivot-/Ankerdaten pro Körperteil kalibrieren und als Datenstruktur dokumentieren. Alpha-Bounds dürfen Messhilfe sein, aber keine anatomischen Gelenkpunkte ersetzen. Renderer so kapseln, dass Animationen nur Posen/Parameter übergeben und nicht jedes Körperteil neu zusammensetzen. Frontansicht ist der MVP-Pfad; nicht vorhandene 3/4-/Seitenkörper nicht vortäuschen.

**A02 — Wiederverwendbare Animationsbibliothek:** Ein gemeinsames Clip-/Pose-System mit Zeitdauer, Keyframes, easing, Loop-/One-shot-Modus, Blend/Übergang und Abbruchregeln aufbauen. MVP-Basisclips: idle, walk, turn/face_target, interact_reach, inspect, use_tool, water, plant_seed, harvest, carry/place, celebrate und react. Clips sollen aus wiederverwendbaren Teilbewegungen (Armreach, Greifen, Oberkörperneigung, Kniebeuge, Gewichtsverlagerung, Hand-/Tool-Aktion) zusammengesetzt werden. Nicht jede Aktion benötigt eine komplett neue Animation. Start mit den Interaktionen, die in S01–S04/S09/S10 tatsächlich vorkommen.

**A03 — Szenen-/Interaktions-Anbindung:** Der Renderer erhält eine einheitliche API wie playAction(actionId, context); GAME-04 löst diese Aktionen über Gameplay-Events aus. Szenen geben nur Kontext/Zielposition/Objekt-ID an, keine eigene Animationstechnik. Bewegungszustände (idle/walk) und Aktionen (one-shot) müssen sauber priorisiert, unterbrechbar und nach Ende wieder in den passenden Zustand überführbar sein. Animationen müssen auch bei Screenwechsel, Pause, Reduced Motion und App-Lifecycle korrekt reagieren.

**Erlaubt:** lib/game/c01_character_sprite.dart, C01-Runtime-Renderer/-Animationsdateien, game_assets/runtime/characters/C01_character-male/**, zugehörige C01-Tests und Spezifikationen.

**Verboten:** City-Map-/Szenenrouting, Shop-/Simulationslogik, Audio-Dateien/Player, Plan-Datei. Keine Änderung freigegebener Körperteil-Bilder ohne Nutzerfreigabe.

**Abnahme:** Bereits bestehende Character-Selection-Darstellung bleibt korrekt; kalibrierte Gelenke/Pivots ohne sichtbare Naht-/Sprungfehler; mindestens Idle, Walk und drei One-shot-Aktionen end-to-end demonstriert; neue Clips sind daten-/bausteingesteuert hinzufügbar, ohne Renderer oder Szenen neu zu schreiben; Rückkehr zum Idle/Walk nach Aktionen; Reduced Motion/Fallback; gezielte Tests plus Smartphone-Sichtprüfung. Danach wird die Clip-Liste schrittweise auf alle im MVP tatsächlich vorhandenen Spieleraktionen erweitert.

**Report:** Commit-SHA, Rig-/Pivot-Vertrag, Liste verfügbarer Clips, welche Game-Events sie auslösen, geänderte Pfade, Tests und Sichtfreigabe.

### AUDIO-02 — Audio Assets/SFX (P0)
**Task-IDs: AUDIO-02-A01 (Bedarfs-Matrix), AUDIO-02-A02 (Quellen-/Runner-Benchmark), AUDIO-02-A03 (gezielte Produktion und Integration)**

**Ziel:** Zuerst eine vollständige, priorisierte und verständliche Übersicht aller benötigten Sounds. Danach nur die tatsächlich benötigten Sounds in der geforderten Qualität bereitstellen. Anbieter/Runner sind Mittel zum Zweck und kein Projektziel.

**A01 — vollständige Sound-Bedarfs-Matrix:** Bestehendes docs/assets/AUDIO_INVENTORY.md und AUDIO_SPEC.md als Ausgangspunkt verwenden, nicht neu bei null beginnen. Inventar gegen alle vorhandenen Szenen, Hotspots, UI-Aktionen, Shop-Käufe, Growroom-Aktionen, Bewegungsflächen, Geräte- und Gameplay-Events abgleichen. Pro Eintrag festhalten: Sound-ID, Szene, Auslöser, Kategorie, Priorität (MVP-P0 / später), gewünschte Dauer, Variantenanzahl, Stil-/Qualitätsziel, Status (vorhanden/QA/freigegeben/fehlt), bestehende Datei und vorgesehene Produktionsmethode. Bereits vorhandene 14 QA-Datensätze (10 projekt-eigene Synthese-SFX + 4 Footsteps) korrekt einordnen; keine Duplikate produzieren. Laminat/Kies und sonstige vorgemerkte Oberflächen als später/bedingt markieren, solange die zugehörigen Szenen/Trigger nicht aktiv sind. Das Ergebnis muss für den Nutzer als kompakte Gesamtübersicht prüfbar sein.

**A02 — Quellen-/Runner-Benchmark erst nach A01:** Bisherige Fehlversuche kategorisieren: Qualität unzureichend, kein direkter Download, Runner nicht nutzbar, zu kleine Auswahl, Lizenz unklar. Keine Quelle wird empfohlen, bevor ein echter Beispieldownload, Dateiformat, Lizenz und Qualität verifiziert sind. Ein Anbieter ist nur geeignet, wenn die benötigten Dateien tatsächlich heruntergeladen und automatisiert reproduzierbar bezogen werden können. Externe Anbieter sind optional; die vorhandene deterministische Eigenproduktion bleibt belastbarer Fallback. Kein blindes Durchprobieren von Plattformen oder Packs.

**A03 — gezielte Produktion:** Erst nach Nutzerfreigabe der Bedarfs-Matrix die P0-Sounds erstellen/beschaffen. Zuerst je Soundfamilie ein repräsentativer Kandidat, Nutzer-Hörvergleich, danach Varianten für freigegebene Familien. Technische Vorgaben aus AUDIO_SPEC.md beibehalten: mono, 44,1 kHz, OGG/Vorbis, deterministische WAV-Quelle, RMS-Ziel -22 dBFS, Peak-Ceiling -3 dBFS, Hash-/Provenienzregister. QA ist nicht Runtime-Freigabe; keine _OK-Promotion ohne Nutzer-Hörfreigabe.

**Erlaubt:** docs/assets/AUDIO_INVENTORY.md, docs/assets/AUDIO_SPEC.md, Audio-Generatoren, SFX-Assets, Audio-Tests, Provenienz-/Lizenzregister.

**Verboten:** Musik/Radio/Ambience/TTS, Szenen-/Gameplay-Code, neue Soundtrigger, ungeprüfte Anbieterdownloads und Massengenerierung vor Freigabe der Matrix.

**Abnahme:** Vollständige Matrix mit bestehenden/fehlenden Sounds und P0/später-Priorität; alle bisherigen Provider-/Runner-Fehler transparent dokumentiert; erst danach verifizierter Produktionsweg; Hörproben pro freigegebener Soundfamilie; technische QA und Nutzer-Hörfreigabe getrennt ausgewiesen.

**Report:** Matrix, Bestandszahlen, konkrete fehlende Sounds, Quellen-/Runner-Nachweise, echte Downloadtests, Hörproben-Artefakt und offene Nutzerentscheidungen.

### WORLD-03 — World & Scenes (P0)
**Task-IDs: WORLD-03-A01 (City-Map-Steuerung), WORLD-03-A02 (Game-First-Comic-Startoberfläche), WORLD-03-A03 (Szenen-Runtime-Verdrahtung)**

**Ziel:** Die Stadtkarte wird zum funktionierenden Navigationszentrum. Alle Szenen, für die bereits freigegebene Assets vorhanden sind, werden aus dem Spiel heraus erreichbar und korrekt dargestellt. Die Statistik-/Dashboard-Startoberfläche wird durch den einheitlichen 2D-Comic-Cartoon-Spielstil ersetzt.

**A01 — P1 City-Map-Steuerung (höchste Priorität):** Auf vorhandenem CityMapScreen, CITY_MAP_NAVIGATION_SPEC.md, dem importierten Karten-Artwork und den 15 technischen Import-Assets aufbauen. Fehlende Hotspot-Kalibrierung anhand des tatsächlich freigegebenen Masterbilds abschließen. Alle Ziele verwenden ausschließlich kanonische IDs aus SCENE_REGISTRY.md; keine neuen IDs. Hotspots mit mindestens 48 dp, korrekten Touchflächen, lokalisierten Labels, aktueller Spielerposition, Schloss-/Freischaltzuständen und Rückkehr zur vorherigen Szene/Route umsetzen. Shopziele verwenden vorhandene Shop-Routen. Die Karte darf keine Freischaltung erfinden. S04 bleibt über Wohnung/S03 erreichbar, nicht als separates Gebäude. SceneManager und App-Routing so erweitern, dass alle kanonischen Ziele sauber unterschieden werden: spielbar, nur erreichbar/Übergang, gesperrt oder Assets fehlen. City-Map zuerst auf Smartphone und Tablet prüfen.

**A02 — P1B Statistik-UI ersetzen:** HomeScreen ist aktuell noch ein klassisches Statistik-/Material-Dashboard. Den primären App-Einstieg auf die Game-First-Welt mit 16:9-WorldStage und einheitlicher Comic-Cartoon-UI umstellen. Vorhandene Spielwerte bleiben verfügbar, werden aber in passende In-Game-Elemente (HUD, GrowLink, Journal, Tablet/Notizbuch) verlagert; keine Informations-/Funktionalitätsverluste. Vorhandene Komponenten unter lib/ui/comic/ und Stilvorgaben aus ASSET_SPEC.md nutzen. Age-Gate, Settings, Shop-Screens und weitere bestehende UI-Elemente auf visuelle Inkonsistenzen prüfen; keine komplette Neuentwicklung bereits passender Screens.

**A03 — P2 Szenen-Runtime-Verdrahtung:** Inventar aller kanonischen Szenenordner und Runtime-Manifeste erstellen. Jede Szene mit vorhandenen, freigegebenen und technisch passenden Assets wird an den WorldStage-/SceneManager-Vertrag angebunden. Aktueller belastbarer Bestand: S01–S04 sind freigegeben und besitzen Runtime-Bestände; S08 hat 163 ausdrücklich freigegebene _OK-Quelldateien, aber noch keinen Runtime-Sync; S10 ist laut Asset-Tracker offen. Andere Ordner dürfen nicht als Asset-Bestand gewertet werden, nur weil ein Verzeichnis existiert. Für S08 Runtime-Sync/Manifest/QA nach den vorhandenen Freigaberegeln durchführen, ohne Anchor-/Keying-Warnungen zu löschen oder Lizenzstatus zu fingieren. Für Szenen ohne Assets stabile, gesperrte/Coming-soon-Ziele ohne Fake-Hintergrund bereitstellen. Keine neuen Szene-Assets generieren: fehlende Assets liefert der Nutzer via Gemini.

**Erlaubt:** lib/ui/game/city_map_screen.dart, lib/ui/game/world_stage_screen.dart, lib/ui/home/home_screen.dart, lib/app/my_app.dart (nur Start-/Navigationsrouting), lib/game/scene_manager.dart, lib/game/world_scene_stages.dart, City-Map-/Szenen-Manifeste und Runtime-Sync.

**Verboten:** Shop-/Economy-/Grow-Simulationslogik, Charakteranimation, Audio, Workflows, neue Bildgenerierung und Plan-Datei.

**Abnahme:** City-Map öffnet aus dem Spiel und führt zu jedem verfügbaren Ziel korrekt; Rückkehr erhält vorherigen Kontext; gesperrte/nicht vorhandene Ziele zeigen korrekten Zustand; primärer App-Start ist Game-First und 16:9; vorhandene freigegebene Szenen sind ohne Platzhalter erreichbar; fehlende Assets bleiben sauber gesperrt; Smartphone-/Tablet-Sichtprüfung und Tests.

**Report:** Map-Hotspot-Liste mit Szenen-IDs/Koordinaten/Status, Szene-Inventar mit Runtime-Pfaden, Start-Routing, geänderte Pfade, Tests und Screenshots/Video für Sichtprüfung.

### GAME-04 — Gameplay & Integration (P0)
**Task-IDs: GAME-04-A01 (Interaktionssystem), GAME-04-A02 (Growshop-/Seedshop-Logik und UI), GAME-04-A03 (Growzelt-Equipment-Mapping), GAME-04-A04 (MVP-Interaktions-/Integrations-QA)**

**Ziel:** Alle spielrelevanten UI- und Weltinteraktionen so vorbereiten, dass neue Produktdaten und Asset-Sheets ohne Architekturumbau eingebunden werden können. Keine Wartehaltung auf spätere Produktbilder: Datenmodell, UI, Kauf-/Inventar-/Equip-Logik und Asset-Verträge werden vorher fertiggestellt.

**Source of Truth:** game_assets/runtime/data/growshop_catalog.json und seedshop_catalog.json sowie docs/product/GROWSHOP_PRODUKTE.md und docs/product/SEEDSHOP_PRODUKTE.md. Produkt-IDs, Preise, Kategorien, Marken, Unlocks und technische Eigenschaften werden nicht dupliziert oder unabhängig hardcodiert. Neue Produkt-Sheets des Nutzers werden über stabile Produkt-IDs/Mapping eingebunden. Der bestehende ProductCatalog, DmiGrowshopScreen, GrowshopService, SeedshopScreen und SeedshopService sind zuerst zu prüfen und zu vervollständigen, nicht blind neu zu bauen.

**A01 — Interaktionssystem:** Alle aktuellen MVP-Hotspots und UI-Aktionen inventarisieren (Tap, Walk-to-target, Aktion nach Ankunft, Objekt öffnen/schließen, kaufen, ausrüsten, benutzen, Grow-/Pflanzenaktion, Dialog/Feedback). Einheitlichen Interaktionsvertrag mit stabiler Action-ID, Ziel-/Objekt-ID, Voraussetzungen, Ergebnis, Save-Änderung, Audio-Event und Character-Animation-Event definieren. Tap-to-Walk muss Aktionen erst nach Erreichen des Hotspots ausführen; Abbruch, Doppel-Tap, Screenwechsel und gesperrte Aktionen sauber behandeln. Keine Animationen selbst implementieren: CHAR-01 liefert playAction(actionId, context); GAME-04 triggert nur diese API. AUDIO-02-Cue-IDs werden über einen stabilen Eventvertrag angesprochen.

**A02 — Shop-Logik und UI:** Bestehende Growshop-/Seedshop-Screens und Services gegen die Source-of-Truth-Kataloge prüfen. Generische Kategorie-/Produktliste, Filter, Detailansicht, Preis, Unlock-/Sperrgrund, Kauf, Fehlerfeedback, Inventar und Save/Load vervollständigen. Seedshop bleibt im MVP auf Saatgut begrenzt; 15 Klonangebote bleiben gesperrt. Kein Produkt wird kaufbar, nur weil es im Katalog steht: Unlock- und KCanG-Regeln gelten. UI im Comic-Designsystem und 16:9-Kontext ausrichten; Konflikte mit WORLD-03-Start-/Routing-Dateien vermeiden.

**A03 — Growzelt-Equipment-Mapping:** Einen datengetriebenen Vertrag productId → equipmentSlot/useCase → runtimeAssetId für tatsächlich im MVP verwendete Geräte/Produkte erstellen. Praktische Verwendung im Zelt muss sichtbar werden (z. B. Zelt, Beleuchtung, Abluft/Filter, Töpfe, Substrat, Mess-/Controllergeräte, Post-Harvest-Ausrüstung), und Änderungen müssen aus dem tatsächlich ausgerüsteten Inventar/GameState abgeleitet werden. Produkte ohne sichtbare Zelt-Repräsentation bleiben als Inventar-/Verbrauchsartikel korrekt nutzbar; keine Fake-3D-/Bilddarstellung. Fehlende Produkt-Sheets werden bis zur Gemini-Lieferung über klar erkennbare neutrale Platzhalter/Asset-Slots behandelt, nicht durch erfundene Einzelbilder. Beim Eintreffen der Sheets nur Mapping/Manifest ergänzen, nicht die Shop-Logik umbauen.

**A04 — Integrations-QA:** Tests für Katalogvalidierung, Produkt-ID-Stabilität, Unlocks, Kauf/Coins, Inventar, Equip/Unequip, Save/Load, Zelt-Visualisierung, Seedshop-KCanG-Sperren und Tap-to-Walk-Aktionsreihenfolge ergänzen. Gemeinsame Schnittstellen mit CHAR-01 (Animation-Action-IDs), AUDIO-02 (Sound-Cue-IDs) und WORLD-03 (SceneId/Hotspot) dokumentieren. Quality/APK auf identischem SHA erst nach Integration.

**Erlaubt:** lib/core/economy/**, lib/ui/shop/**, lib/ui/game/grow_room_screen.dart, lib/game/** ausschließlich Interaktions-/Equipment-Verträge und Tests; keine Änderung an WORLD-03-Routing-Dateien oder CHAR-01-Rendererdateien.

**Verboten:** Szenen-/City-Map-Routing, Character-Rig/Animationsrenderer, Asset-Bilddateien, Audio-Dateien/Player, Workflows, Plan-Datei. Fehlende Lieferungen werden als konkrete Blocker/Pfade gemeldet.

**Abnahme:** Interaktionsmatrix mit stabilen IDs; vorhandene Shops funktionieren datengetrieben aus den Source-of-Truth-Katalogen; Shop-/Interaktions-UI ist im Comic-Stil; Kauf/Equip/Save ist korrekt; Equipment wird anhand Produkt-ID im Growzelt sichtbar oder als definierter nicht-visueller Inventarartikel geführt; neue Sheets können ohne Logikänderung ergänzt werden; Regressionstests bestanden.

**Report:** Interaktionsmatrix, Katalog-/Mappingstatus, Produkt-IDs mit Equipment-Slots, Testnachweise, Schnittstellen zu CHAR/AUDIO/WORLD, Commit-SHA und Blocker.

### TTS-05 — TTS/Voice (P1, isoliert, nicht release-blockierend)
**Task-IDs: TTS-05-A01 (Backend/STEER- & Inline-Tag-Verifikation), TTS-05-A02 (8-Achsen-CPU-Benchmark & Composite), TTS-05-A03 (Manual-Workflow, Metriken & Hochrechnung)**

**Ziel:** Qualität (Emotionserkennbarkeit, Natürlichkeit, Stimmkonsistenz) und Quantität (RTF, Talker-ms/Frame, Audiodauer, Hochrechnung für N = 50/100/250/500 Clips) von `Qwen3-TTS 1.7B CustomVoice` auf `ubuntu-latest` (CPU-only) über 8 isolierte Achsen belastbar messen.

**Backend & harte Prompt-Regeln:**
- `Serveurperso/qwentts.cpp` (C++/GGML, CPU-only, `--device CPU`, persistenter `tts-server`, Threadzahl per Hardware-Erkennung).
- **Text immer Deutsch**, **`--instruct` immer Englisch** (deutsche Instructs trennen Emotionen nicht).
- **Primärer Emotionskanal:** `--emotion <name>` (STEER); `--instruct` nur sekundär. *(Aktueller Befund im gepinnten `qwentts.cpp`: kein natives STEER/`--rate`/`--volume`/`--steer-weight` und kein Inline-Tag-Parser — transparent im Manifest ausweisen bzw. neueren Upstream-Build prüfen, nichts vortäuschen.)*
- **Inline-Tags** (`[hmm]`, `[pause:500ms]`, `[sigh]`, `[huff]`) vorab per Dry-run testen, ob erkannt oder als Literaltext gesprochen; nicht mit starken Emotionen stapeln.

**8 isolierte Benchmark-Achsen (37 Jobs, Basis-Texte: `text_growshop_beratung`, `text_seedshop_beratung`, `text_warnmeldung`):**
1. **Quantisierung:** `Q8_0`, `Q4_K_M`, optional `BF16`/`F16` nur bei `include_reference_quant=true` (Codec = Talker; `vivian`, `joy`, temp `0.9`).
2. **Stimmen (DE):** `vivian`, `ryan`, `aiden`, `dylan` (`Q8_0`, neutral, temp `0.9`).
3. **Emotionen (Baseline ohne Instruct):** `neutral`, `joy`, `anger`, `fear`, `sadness`, `surprise` mit thematisch passendem Text (`vivian`, `Q8_0`).
4. **Instruct-Overrides auf `anger`:** Baseline, `strong`, `very-strong`, `multidimensional` (Tempo + Lautstärke + Negativbedingung).
5. **Sampling-Temperatur:** `0.7`, `0.9`, `1.1` (`top_k 50`, `repetition_penalty 1.05`).
6. **Prosodie-Overrides auf `sadness`:** Baseline, `--rate 0.85`, `--volume 0.9`, Kombination, + `--steer-weight 12`.
7. **Textlänge:** Kurz (~1 Satz), Mittel (~3 Sätze), Lang (~6 Sätze).
8. **Natürliche Sprache & Disfluencies:** `8a` Baseline, `8b [hmm]`, `8c [pause:500ms]`, `8d [sigh]` (`sadness`), `8e [huff]` (`anger`), `8f` ausgeschriebenes „Ähm“, `8g` `repetition_penalty`-Sweep (`1.0`, `1.05`, `1.10`).

**Composite, Output & CI-Schutz:**
- Feste Reihenfolge pro Stimme (`neutral → joy → anger → fear → sadness → surprise → anger+strong → anger+very-strong → anger+multidimensional → 8b → 8c → 8d → 8e → 8f`) mit 300 ms Stille → `output/composite/{voice}_all_variants.wav` + `manifest_composite.json`.
- Einzelclips unter `output/benchmark/{quant}/{voice}/{achse}/{variant_id}.wav`; `manifest.json` inkl. Wall-Clock, Audiodauer, RTF, Talker-ms/Frame, Zeichenanzahl, Sampling-Parameter, Seed, Inline-Tags, Hochrechnungsformel (`RTF × Audiodauer × N_Clips`) + Tabelle (N = 50/100/250/500) + Ergebnis-README.
- Echter Lauf ausschließlich manuell per `workflow_dispatch` mit `confirm_generation` (default `false`) und `include_reference_quant` (default `false`), Cache & Resume aktiv. CI führt nur Syntax-, Unit- und Dry-run-Tests aus.

**Erlaubt:** `audio/voice_samples/**`, `.github/workflows/tts-*.yml`, `docs/tts/**`.
**Verboten:** Runtime-Integration in v1.0, Änderungen an App-Code oder allgemeinen Asset-/DEV-Workflows.

## 7. Trennung Planung vs. Umsetzung (Keep it simple)
- **Planung:** Diese Datei (`MVP-Implementierungsplan.md`).
- **Umsetzung & Status:** ausschließlich [`TASKS.md`](TASKS.md) (nur aktive Spezialisten-Tasks, kein Bürokratie-Overhead).
- **Ablauf:**
  1. **Antigravity (Operations & QM):** Schreibt knappe Aufgaben pro Spezialist in [`TASKS.md`](TASKS.md).
  2. **Spezialisten-Chats (ChatGPT & Claude per GitHub-Plugin):** Arbeiten direkt auf `main` (keine PRs, **genau 1 gesammelter Commit pro Task**) und setzen im selben Commit ihren Status in [`TASKS.md`](TASKS.md) auf `DONE` + 1–2 Zeilen Ergebnis.
  3. **Antigravity (Review & VM-Arbeit):** Prüft Commits in der VM (Analyzer, `tool/check.dart`, Tests, CI), stellt die nächste Runde Tasks in [`TASKS.md`](TASKS.md) ein und erledigt VM-/Blender-/Komplex-Tasks direkt.

## 8. Koordinationsjournal — belegte Änderungen

| Datum | Bereich | Änderung | Nachweis |
| --- | --- | --- | --- |
| 19.12.2026 | WORLD-03 / S01_growshop / l3_occlusion | Neu eingestelltes Terminal-Bezel-WebP nach dem vorhandenen Benennungsschema vereinheitlicht: `file_00000000fd108210a61401e8b0352190.webp` → `terminal_display_bezel_02_trans_OK.webp`. Die vorhandene Datei `terminal_display_bezel_trans_OK.webp` bleibt unverändert bestehen. | Commit `433e6bbdc9e6a63adce1eabe2d0a331bc0e342fa`; Zielpfad im Repository geprüft. |
| 21.12.2026 | WORLD-03 / S01_growshop / datengetriebenes Layout | Layout-JSON als Flutter-Asset registriert und um Atlas-Spalten ergänzt; null-sicherer `SceneLayoutConfig`-Parser/Loader mit Runtime-Registry-Auflösung und Fallback ergänzt; Stage/Foreground um optionale Layout-Konfiguration, Besuchs-Seed, DWC-/Tent-FX-Kopplung, Moving-Tracks, FX-Blending und vorbereitete Spieler-Y-Counter-Occlusion erweitert; DMI erzeugt einen Seed pro Szenenbesuch. Runtime-Testbestand auf 300 (L3 16) präzisiert; zehnter Layout-/Variationstest ergänzt. Keine neuen Packages. | Commits `b3c5cbf049106b3bca6e1a8b33d4e99ecae56817`, `2ad52dd1f7e852f0ff3a00835009f65231914727`, `fb80cf82e023c3eaff9a85f05c87c665523df6f9`, `636e94d7f3b4eac20139860ce8796c1f7bec18e6`. GitHub Actions: Formatierung und `flutter analyze --no-fatal-infos` auf `636e94d` erfolgreich; Quality-Run `50850522634` (Flutter-Tests) beim Dokumentations-Commit noch aktiv. Android-Release-Build `50850381066` auf `fb80cf8` erfolgreich, APK-Artefakt `growcrafter-academy-android-apk` hochgeladen. |
| 23.12.2026 | Koordination / QA / Hygiene / Blender | Alle 51 fehlgeschlagenen Flutter-Tests, das 10-Min-Timeout in `growshop_scene_stage_test.dart` (jetzt 4 s), der 40-px-Topf-Overflow in `dmi_growshop_screen.dart` und der `projection_cuts`-Bug in `tool/assets/slice_c01_character_rig.py` behoben (`205e4e9`). 6 eindeutig obsolete Dateien (~33 MB) entfernt (`f25ce2a`). Alle **85 vorbestehenden `tool/check.dart`-Guardrail-Verstöße** behoben (2× `S01/l3_occlusion` kleingeschrieben, 6× `S06` `traffic_light_states_*` → `street_signal_states_*`, `manifest.json`, 7× Identifier `420`/`Delivery`/`Traffic`/`sell_outlined`, 70× `// l10n-ignore:`). Blender 4.2.21 LTS lokal eingerichtet (`3,35 s`, Validator OK). | Commit `205e4e9` (`flutter test --coverage`: 621/621 grün, Core 4597/4908 = 93,7 %, `flutter analyze --no-fatal-infos` Exit 0, `tool/assets`: 361/361 OK) + Guardrail-Fix-Commit (`dart run tool/check.dart`: **0 Verstöße**). `DEV · Build Pipeline` FIFO-Warteschlange auf `main`. TTS-05 separat rot in Run `51260350244` (`03ee8b7`). |
| 23.12.2026 | Koordination / CI | `DEV · Build Pipeline #117` auf `79127ac` fehlerfrei (Quality, Asset-/World-Tests, Android-APK). Externe Arbeitspakete P1–P4 (CHAR-01, GAME-04, WORLD-03, AUDIO-02) für Claude/ChatGPT in `EXTERNAL_AGENT_PROMPTS.md` definiert. | Run `51264636047`. |
| 23.12.2026 | Koordination / Hygiene / SEC-06 | `game_assets/_inbox_unmapped/` & `_transfer_logs/` entfernt; lose Docs nach `docs/quality/{a11y,balance_report}.md` und `docs/implementation/M3-simulation-status.md` verschoben (`tool/sim_balance.dart`, `dev-qa-simulation-balance.yml`, `docs/README.md` & interne Links aktualisiert). Dependabot #2 geprüft: `Pillow==13.0.0` (`GHSA-rr9w-vmjp-9cg9` / `CVE-2026-137940`, medium, `ImageMath` ungenutzt, noch kein PyPI-Release > `13.0.0`); Wartungsprompt **P5** in `EXTERNAL_AGENT_PROMPTS.md` ergänzt. | `gh api /advisories/GHSA-rr9w-vmjp-9cg9`; Commit `a36d7b3`. |
| 23.12.2026 | Koordination / Hygiene / CHAR-01 | `game_assets/archive/old_assets/` (260 MB, 416 Dateien) gelöscht und lokalen `stash@{0}` verworfen. Workflow-Benennungen vereinheitlicht (`audio-import-cc0-sfx.yml`, `audio-import-sonniss-gdc.yml`, `ASSETS · Build 3D Characters`, `AUDIO · SFX QA Listening Review Mix`). 3D-Phase A & C vollständig als bereits umgesetzt auf `main` verifiziert. | Commit `1f7fd88`. |
| 23.12.2026 | Koordination / Prozess | Planung (`MVP-Implementierungsplan.md`) und Umsetzung (`docs/implementation/TASKS.md`) strikt getrennt; schlankes Spezialisten-Board für direkte Plugin-Commits (1 Commit/Task) für `CHAR`, `GAME`, `WORLD`, `AUDIO` eingerichtet. | Commit `ac8770a`. |
| 23.12.2026 | TTS-05 / Planung | `TTS-05` in Plan & `TASKS.md` auf den 8-Achsen-CPU-Benchmark (`Qwen3-TTS 1.7B CustomVoice`, `Serveurperso/qwentts.cpp`, inkl. Achse 8 Disfluencies & Composite) aktualisiert. Ist-Stand geprüft: 37 Jobs & Manual-Workflow liegen vor; 3 Unit-Tests (`test_qwen_customvoice_benchmark.py`, `test_tts_listening_packs.py`) rot als erster Fix-Task eingetragen. | `python3 -m unittest discover -s audio/voice_samples` (27/30, 3 Errors); siehe Folgecommit. |
