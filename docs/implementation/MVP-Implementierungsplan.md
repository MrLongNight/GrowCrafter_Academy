# MVP-Implementierungsplan (v3 – Großes Datenmodell, Game-First 2D-Comic-Umbau & Multi-AI-Workflow)
**Stand: 18.12.2026 · Status: Verbindlicher MVP-Arbeitsplan (v3; aktualisiert nach Live-Audit 11:08 CET, fünf Fach-Workstreams plus zentrale Koordination)**
> **MVP-Ziel (Release 1.0): Ein begehbarer 2D-Adult-Comic-Life-Sim im 16:9-Querformat: MVP-Kerntracks (T1, T8, T9 aus skill_tree.json) abschließbar, ein vollständiger Indoor-Grow (Keimung bis Curing) direkt an Zelt/Pflanze inkl. Vollbild-S01_growshop und S02_seedshop (Saatgut) spielbar, hardwareabhängige Smart-Controller-Alarme, KCanG-Entsorgung in S10_entsorgung, Speichern/Laden/Offline.**

## 1. Verbindliche Architektur- & Prozessentscheidungen (Stand 16.12.2026)
| Thema | Verbindliche Festlegung |
| --- | --- |
| Datenmodell (exklusiv) | Es wird ausschließlich das große Datenmodell genutzt: game_assets/runtime/data/skill_tree.json (1.1.0), game_assets/runtime/data/growshop_catalog.json (1.0.0, S01_growshop) und game_assets/runtime/data/seedshop_catalog.json (1.1.0, S02_seedshop). Die alten MVP-Altdateien (catalog.json, course_unlock_map.json, altes strains.json) sind abgelöst. |
| MVP-Zuschnitt (v1.0) | Aktiv im MVP sind die als is_mvp_core: true markierten Kerntracks T1 (Erde & Indoor), T8 (Genetik, Samen & Stecklinge) und T9 (Ernte, Trocknung & Curing) sowie S01_growshop und S02_seedshop (nur Saatgut; die 15 Klone bleiben gemäß DMI-ADR-05 bis F1 + Legal-Review deaktiviert). Tracks T2–T7 und die 8 Seminare (SEM_01–SEM_08) bleiben im Schema vorbereitet für v1.1+. |
| Visual- & Audio-MVP | Kanonische IDs gemäß docs/assets/SCENE_REGISTRY.md: S01_growshop, S02_seedshop, S03_wohnzimmer, S04_schlafzimmer_growzelt, S09_job_lager, S10_entsorgung + Pflanzenkörper-Sprites + 1 MVP-Charakter + P0-Interaktions-SFX. Übrige Szenen (S05–S08) folgen in v1.1. |
| Game-First 2D-Spielwelt (Welle G) | Begehbare 16:9-Szenen mit Tap-to-Walk (Point-&-Click) statt Material-3-Statistik-Dashboard als Hauptscreen. 1 fester MVP-Charakter (Datenmodell characterId für spätere Auswahl vorbereitet). Wer wissen will, wie es den Pflanzen geht, muss ins Spiel und ans Growzelt gehen – sofern kein Funksensor/Controller verbaut ist. |
| Ausrichtung (D-023-Präzisierung) | App startet und läuft durchgehend im 16:9-Querformat + Vollbild, außer in der schriftlichen eBook-POV (AcademyScreen-Lesemodus): nur dort wird Hochformat/Drehen erlaubt und beim Verlassen sofort wieder auf Querformat gesperrt. |
| Hardware-abhängige Smart-Controller-Alarme | Kein Fernwissen ohne Hardware: Ohne Funksensor/Controller keine Fern-Pflanzenwerte und keine Klima-/Pflanzen-Pushs (met_t1_01/met_t1_02 nur lokal im geöffneten Zelt ablesbar). Produktabhängige Erweiterung: met_t1_03 (Temp/rH-Funk + Alarme), sem01_01/sem01_02 (+ VPD/Lüfter/Licht), met_t2_04/met_t3_02/sem01_03/sem06_03/ha_t3_02 (+ Substratfeuchte, pH/EC, Blatt-Temp, CO₂/Strom). Im In-Game-Handy („GrowLink“) wählt und konfiguriert der Spieler Kanäle, Min/Max-Schwellwerte und Ruhezeiten individuell (optionaler manueller Wecker bleibt). |
| 2D-Adult-Comic-/Cartoon-UI überall | Einheitliches Comic-Designsystem (lib/ui/comic/) gemäß docs/assets/ASSET_SPEC.md (#3B2A20 Tusche-Outlines, harte Cel-Schatten, warmes Papier-Beige #F2D9B3/#FFF5E1, Holz #B67B4B, Grün #5FAE4B, WCAG AA) vom Hauptmenü über Age-Gate/Einstellungen bis zu Tablet, Handy, Shop und Notizbuch. |
| Content- & Bild-Quelle | Gemini liefert sämtliche Kursinhalte, Fragenpools sowie sämtliche neuen Bild-Assets (Import via GitHub Action ASSETS · Process One Scene). Game Asset Studio / NebulaCafe ist abgekündigt; Altbestände unter game_assets/archive/old_assets/ bleiben ungenutzt. |
| Lokale Vorab-Checks | Antigravity führt dart format, flutter analyze --no-fatal-infos, flutter test --coverage, tool/check_coverage.py, tool/check.dart, Audio-SHA-256-Check und Python-Tests lokal in der VM vor jedem Push aus (D-014-Update). GitHub Actions auf main bleibt verbindlicher End- & APK-Nachweis. |
| Git-Workflow | Weiterhin direkt auf main, kleine logische Commits nach Schema [<Welle/Akteur>] <TaskID>: <kurz was> (z. B. [W0] W0.2: CI requirements fixen, [GPT] GPT-G1: Smart-Controller-Engine). |

## 2. Technische Basis & behobene Altlasten
Vorhandene technische Basis (Bestandsbeschreibung; kein aktueller CI-Nachweis): Core-Fundament (lib/core/, ≥ 90 % Coverage), SimClock/SeededRng, atomares SaveRepository (Schema v9), Offline-Catch-up im Isolate, Klimamodell, Pflanzenphysiologie, Diagnose, Ernte/Trocknung/Curing, CanG-Besitzlogik, Wallet/Ledger, AcademySkillTree/ProductCatalog/GrowshopService/SeedshopService, AudioService, ReminderController, WCAG-AA-Audit-Fundament sowie 422 importierte S01_growshop- & S02_seedshop-WebP-Assets.
Kritische Alt-Defekte B1–B10: In Welle W0, W1 und W2.2 vollständig behoben (W0.3, W1.1–W1.4, W2.2 = ABGENOMMEN). Offener Architektur-Befund aus dem Handy-Praxistest (16.12.2026) → wird durch Welle G (GPT-G1–GPT-G5 + AGY-G6) behoben: die bisherige Material-3-Statistik-Oberfläche (AcademyShellScreen, HomeScreen, GrowRoomScreen-Overlay) muss einer begehbaren 2D-Comic-Spielwelt weichen.

## 3. Rollenabgrenzung & Kontingent-schonende Orchestrierung
| Akteur | Exklusive Verantwortung | Tabu / Out-of-Scope |
| --- | --- | --- |
| Antigravity (Review, Endintegration & CI) | Architektur-Plan, gebündeltes Code-Review & MyApp-Endintegration (AGY-G6), komplexe Core-/Simulations-Freigabe, lokale Quality-Gates und GitHub-Actions-Quality-/APK-Nachweis auf identischem HEAD. | Keine Vorab-Implementierung ausgelagerter Pakete; keine erfundenen Kurstexte/Bilder/Audio-Freigaben (_OK). |
| ChatGPT (Extern, GPT-01–GPT-06 & Welle G GPT-G1–GPT-G5) | Daten-Mappings, brand_registry.json, DE→EN-Übersetzungen, Doku-Sync, Store-/Beta-Texte sowie in Welle G die abgegrenzten Code-/UI-/Test-Pakete GPT-G1 bis GPT-G5 streng innerhalb der jeweils zugewiesenen Dateipfade + Status-Updates in dieser Datei. | Keine Dateien außerhalb des eigenen Task-Scopes anfassen; lib/core/ strikt reines Dart (kein flutter, flame, dart:io, dart:ui, Random()); keine _t()-Aufrufe; keine Wörter aus tool/forbidden_words.txt (inkl. 420); keine deutschen Kurstexte/Fragenpools/Bild-Assets; keine Audio-Freigaben (*_OK); niemals selbst ABGENOMMEN setzen. |
| Gemini (Extern) | Fachliche Kursinhalte (DE), Fragenpools (DE) sowie neue 2D-Bild-Assets; Import via geprüfte Asset-Pipeline. | Kein Dart-Code, keine CI-Änderungen. |
| TTS-Fachchat (Workstream 5) | Kartoffelbox-/Chatterbox-Pipeline, Modell-/Lizenz-/Zugangsprüfung, reproduzierbare Hörproben, Ausdrucks-/Emotionsvarianten, technische Audio-QA und Übergabepaket. | Keine SFX-Freigabe, keine Runtime-Promotion, keine kostenpflichtige Generierung ohne ausdrückliche Freigabe; keine ungeprüften Modell- oder Download-Alternativen. |
| Projektverantwortlicher (Nutzer) | Freigabe von Entscheidungen, Fakten-Review (approved), Sicht-/Hörprüfung (*_OK), App-Test am Smartphone & Closed-Beta-Steuerung. | – |

Antigravity Subagenten- & Kontingent-Spar-Strategie
Klare Auslagerung in Welle G: Die 5 disjunkten Pakete GPT-G1–GPT-G5 besitzen strikt getrennte Datei-Ownership und exakte Verträge, sodass ChatGPT (GPT-G1 & GPT-G2 parallel, danach GPT-G3, GPT-G4, GPT-G5) die Hauptlast der Neuimplementierung übernimmt.
Gebündelte Endabnahme (AGY-G6): Antigravity prüft die gelieferten Pakete, führt die Endverdrahtung in MyApp und Tests aus, lässt das komplette lokale Gate (analyze, test, coverage, check.dart, A11y) genau einmal durchlaufen und verifiziert die fertige APK in GitHub Actions.

## 4. Arbeitsplan nach Wellen (W0–W5 & Game-First-Welle G)
### Master-Status-Übersicht (von Antigravity & ChatGPT aktuell zu halten)
| Task-ID | Welle | Akteur | Thema | Status | Zuletzt aktualisiert |
| --- | --- | --- | --- | --- | --- |
| TTS-01 | W3 (parallel, isoliert) | TTS-Fachchat | Kartoffelbox-/Chatterbox-Pipeline, Emotions-/Ausdruckstags, reproduzierbare Hörproben und Modellzugangsprüfung | IN_ARBEIT | 2026-12-18 |
| W3.3 | W3 | AGY + ChatGPT | MVP-P0-SFX: kompakte Hörprobe; deterministische Foley-Synthese, RMS-basiertes One-Shot-Gain-Staging (-22 dBFS Ziel, max. +18 dB, -3 dBFS Peak-Ceiling) und CI-Regressionstests für Generator + Audio-Prozessor | IN_ARBEIT | 2026-12-18 |
| W0.4 | W0 | AGY (flash) | Manuelle QA-Workflows ausführen: 200-Seed-Balancing (dev-qa-simulation-balance.yml → docs/balance_report.md ✅) & API-30/35-Backup-Restore (API-30-Emulator-Boot-Race in CI offen) | IN_ARBEIT | 2026-12-16 |
| W2.1 | W2 | Gemini + Nutzer + AGY | Gemini-Content-Import (DE): Kurse inhaltlich fertig; aktuell Erstellung von eBook-PDFs, Podcast-Audio & WeedTube-Videos, anschließend Einbindung in die App + Fakten-Freigabe (approved) | IN_ARBEIT | 2026-12-16 |
| GPT-03 | W2 | ChatGPT | DE→EN-Übersetzung: EN-Übersetzung der freigegebenen Gemini-Kursteile & Fragenpools | OFFEN | 2026-12-16 |
| W3.1 | W3 | Gemini + Nutzer | Gemini-Asset-Import (MVP-Szenen): S01_growshop ✅ (298 *_OK.webp) & S02_seedshop ✅ (124 *_OK.webp) in game_assets/runtime/manifest.json (422 gesamt); GEM-01 Produktsheet-Prompt ✅ in docs/assets/GEMINI_GROWSHOP_PRODUCT_SHEETS_PROMPT.md; S01–S04 mit 805 freigegebenen _OK.webp-Assets in game_assets/scenes/ integriert; Runtime-Sync nach game_assets/runtime/ ist ein separater Schritt; S09_job_lager, S10_entsorgung und Pflanzenkörper offen; C01 ist mit 81 modularen Rig-Frames plus einem vollständigen Front-Referenzsprite in Runtime integriert | IN_ARBEIT | 2026-12-16 |
| W3.2 | W3 | AGY (Flame) | M9.1–M9.6 Szenen-Basis: AssetRegistry (manifest.json), SceneViewport, GrowshopSceneStage (S01_growshop) & SeedshopSceneStage (S02_seedshop) live ✅; Weiterentwicklung als Vollbild-Tap-to-Walk in GPT-G3/GPT-G4 | IN_ARBEIT | 2026-12-16 |
| W4.2 | W4 | AGY (flutter_a11y_agent) | M8.11 Barrierefreiheit (Basis): WCAG-AA-Kontraste in AcademyTheme, Farbenblind-Check, ≥ 48 dp Hotspots, a11y_audit_test.dart (1,3× / 640×360) ✅ & docs/a11y.md (Geräte-TalkBack-Lauf offen) | IN_ARBEIT | 2026-12-16 |
| C01-VISUAL | G | ChatGPT | C01-Referenzdarstellung: vollständiger transparenter Front-Sprite aus Nutzer-Vorlage; ersetzt die fehleranfällige freie Montage der 81 Rig-Einzelteile in Onboarding und Tap-to-Walk | GELIEFERT_REVIEW_OFFEN | 2026-12-17 |
| C01-ANIM | G | ChatGPT | Animierte Charakterauswahl: C01 spielt im Auswahlbildschirm automatisch eine wiederholbare Idle-Animation (Atmung, Gewichtsverlagerung und dezentes Schwingen) auf dem vollständigen Front-Sprite; modulare Rig-Frames bleiben bis zur verifizierten Gelenk-Ausrichtung unangetastet | GELIEFERT_CI_OFFEN | 2026-12-17 |
| ANIM-A0-WALK | G | AGY + ChatGPT + Nutzer-QA | Modulares C01-Cutout-Rig: freigegebene Einzelteile werden in C01CharacterSprite zu Kopf/Gesicht, Torso/Becken, Armen/Unterarmen/Händen sowie Beinen/Schuhen zusammengesetzt. Dieselbe Rig-Komponente animiert Idle in der Charakterauswahl und gegenphasige Arm-/Beinbewegung im Walker. Geometrie/Pivots und Sichtprüfung sind noch zu kalibrieren; keine Freigabe als finaler Walkcycle. | IN_ARBEIT | 2026-12-18 |
| ANIM-A1-GROW | G | AGY + Gemini | Pflanzen-/Gerätefeedback: diskrete Wachstumsphasen, Wind nur bei aktiver Umluft, LED off/on und drehzahlabhängiger Rotor; Runtime-Freigabe je Asset | IN_ARBEIT | 2026-12-17 |
| ANIM-A2-AMBIENCE | W3 | Gemini + AGY | Ausgewählte Szenen-Micro-Loops: nur freigegebene Katze/Dampf/Vogel/Umgebungs-Overlays; Tween vor Bildsequenz; Reduced-Motion- und Loop-QA | IN_ARBEIT | 2026-12-17 |
| MAP-01 | G | AGY + Gemini + Nutzer-QA | Interaktive Stadtkarte: separater 16:9-Navigationsscreen über der bestehenden WorldStage-Spielwelt. Master + vier LOD-Quadranten und sechs Overlay-Bilder laut Nutzer vorhanden/generiert. Overlay-Sandwich festgelegt (Y-sortierte l2_dynamic, pixelgenaue l3_occlusion, Vögel/Wolkenschatten darüber, l4-Nacht/Regen mit screen). Manifest-Template und Import-Summary angelegt. Bestehende Action ASSETS · Process One Scene um isolierten city_map-Job erweitert; tool/assets/import_city_map.py validiert elf Assets, erzeugt Runtime-Varianten und SHA-256-Bericht; Tests ergänzt. Drive-Lauf/echte Quelldaten und visuelle Freigabe stehen noch aus. | IN_ARBEIT | 2026-12-18 |
| AGY-G6 | G | AGY (Review/QA) | Gebündeltes Review & MyApp-Endintegration: Teil 1 (Review, Compile-/l10n-/Format-/A11y-/Test-Absicherung aller GPT-G1–GPT-G5-Module, 491/491 Tests & 93,7 % Core-Coverage) ✅; Teil 2 (WorldStage als Hauptscreen, Landscape-Startlock, Smart-Monitor-/Reminder-Verdrahtung und S03/S04-Runtime-Sync) umgesetzt; Teil 3 (S10-Entsorgungshotspot aus gespeichertem Trockengewicht stored/completed gegen KCanG-50-g-Grenze aktiviert; aktive Drying-/Curing-Batches ausgeschlossen; Core- und UI-Regressionstests ergänzt) implementiert; Teil 4 (Backpack öffnet bestehende Inventar-Ansicht des großen Growshop-Datenmodells; GrowLink öffnet direkt die bestehende GrowLink-Phone-Sheet-UI; Navigationstest ergänzt) implementiert; Quality-CI/APK für den Gesamtstand ausstehend | IN_ARBEIT | 2026-12-18 |
| W4.3 | W4 | AGY (QA) | M11.1 E2E-Tests & M11.2 Performance: 2 Android-Emulator-Integrationstests (Erfolg + Tod), 30-Tage-Catch-up & Frame-Timing in docs/quality/perf.md | OFFEN | 2026-12-15 |
| GPT-05 | W4/W5 | ChatGPT | Store-Listing, Compliance-Texte & Beta-Plan (M11.3/M11.4): docs/beta_plan.md, Store-Texte DE/EN, Data-Safety-/IARC-Entwurf, Impressum-/Datenschutz-Rohfassung | OFFEN | 2026-12-15 |
| W5.1 | W5 | Nutzer + AGY | M11.4 Compliance & Release-Signing: Finale Rechts-URLs einbinden, Release-Keystore in CI, docs/compliance_report.md, kEnableIllegalPath = false, Play Closed Beta (20 Tester) | OFFEN | 2026-12-15 |
| GPT-06 | Post-MVP | ChatGPT | Vorbereitung v1.1: Struktur-Entwurf der 24 fehlenden Seminar-Units (SEM_01–SEM_08) + CC0-Audio-Lizenz-Tabelle in docs/legal/licenses.md | OFFEN | 2026-12-15 |

### Kompakter Detail-Überblick je Welle
Welle W0–W2 (abgeschlossen / Content in Arbeit): Datenmodell, Runtime-Kerne, 314 ARB-Keys, Audio-/Notification-Fundament und A11y-Basis stehen und bleiben unverändert nutzbar.
Welle G (Game-First 2D-Comic-Umbau, jetzt priorisiert vor W4.3/Beta): Verwandelt die Material-3-Oberfläche in eine durchgängige 2D-Adult-Comic-Spielwelt: immer 16:9-Landscape (nur eBook-POV darf drehen), Tap-to-Walk mit 1 MVP-Charakter, direktes Arbeiten am offenen Growzelt (S04_schlafzimmer_growzelt), Vollbild-S01/S02 und produktabhängig konfigurierbare Smart-Controller-Alarme statt pauschaler Fern-Statistik. Zur Kontingent-Schonung an GPT-G1–GPT-G5 ausgelagert, gebündelt abgenommen in AGY-G6.
Welle W3–W5 (parallel / danach): Gemini-Assets (GEM-01 10er-Batches, restliche Szenen, Pflanzen/Charakter), Audio-Hörfreigabe, E2E/Perf (W4.3), Store-/Beta-Texte (GPT-05) & Closed Beta (W5.1).
### 4.1 Verbindlicher MVP-Animationsplan (konsolidiert, Stand 2026-12-17)
Ziel: Die Spielwelt wirkt lebendig und die Spielfigur ist beim Bewegen als animierter Charakter erkennbar. Animationen werden nach sichtbarem Gameplay-Nutzen priorisiert. Keine Vollanimationen oder neuen Frame-Serien ohne konkrete Spielaktion.
Technische Bestandsaufnahme (Ist-Zustand):
C01 wird in Charakterauswahl und WorldStage als vollständiger transparenter Front-Sprite gerendert. Die Charakterauswahl besitzt bereits eine codebasierte Idle-Bewegung (Atmung/kleine Gewichtsverlagerung, 2,8-s-Loop); das ist keine Frame-Sequenz.
Tap-to-Walk interpoliert die Position. Der C01-Renderer erhält währenddessen eine phasengesteuerte Zwischenbewegung (Schrittimpuls, seitliche Gewichtsverlagerung, minimale Neigung und vertikale Kompression). Sie bewegt weiterhin den vollständigen Einzel-Sprite; getrennte Arm-/Beinposen und ein alternierender Laufzyklus sind noch nicht vorhanden.
Die 81 modularen C01-Rig-Assets und der Rig-Blueprint sind vorhanden, aber die Gelenk-/Perspektiven-Kalibrierung ist nicht abgenommen. Sie sind kein Produktionszwang für den MVP und dürfen nicht ungeprüft zusammengesetzt werden.
S02 besitzt bereits codegesteuerte Frame-Wechsel für Ventilator, Katze und Mutterpflanzen-Wind. Die Szene berücksichtigt Reduced Motion. Die tatsächliche Laufzeitverfügbarkeit muss je Frame anhand Runtime-Manifest und Dateipfad geprüft werden.
Pflanzenwachstumsstufen und Schadbilder sind Zustands-Sprites, keine kontinuierliche Animation. Szenen-Overlays mit Status draft oder ohne visuelle Loop-QA bleiben außerhalb des Runtime-Builds.
Prio / Task
MVP-Verhalten
Umsetzung
Abnahmekriterium
Status
A0 – C01 Idle
Spielfigur lebt in Charakterauswahl und ruhigen Spielsituationen
Bestehender vollständiger C01-Sprite + codebasierter, subtiler Idle-Tween; kein neues Frame-Sheet
Keine sichtbare Größen-/Ankerdrift; Reduced-Motion respektiert; Animation pausiert bei inaktivem Screen/App
Implementiert, CI-/Geräte-QA offen
A0 – C01 Walk
Beim Tap-to-Walk klar erkennbarer, alternierender Arm-/Bein-Gehzyklus statt schwebendem Sprite
Bevorzugt 4–6 vollständige C01-Frames aus derselben Referenz; verbindliche Vorgaben in docs/assets/C01_WALK_CYCLE_SPEC.md. Keine freie Montage der 81 Rig-Teile, solange renderReady=false gilt. Die codebasierte Ganzkörper-Zwischenbewegung bleibt nur Fallback.
Richtung links/rechts korrekt; Füße bleiben am Bodenanker; alternierende Arme/Beine; Loop-Naht sauber; Synchronität mit Laufdauer; Idle beim Anhalten; Hotspot-Callback weiterhin erst bei Ankunft
Zwischenstufe implementiert; echter Frame-Laufzyklus offen – MVP-Blocker
A1 – Interaktion
Kurze Reaktion bei Zeltöffnung, Gerätebedienung und Objektaktion
Minimaler 1–2-Zustands-Overlay-/Tween-Effekt; nur bei klarer Lesbarkeit, sonst statische Pose + Audio/Comic-Sprechblase
Kein verzögerter oder doppelter Gameplay-Callback; Interaktion bleibt auch mit Reduced Motion verständlich
Offen – nach A0
A1 – Pflanzen & Growroom
Wachstum wird als Fortschritt erkennbar; Wind nur bei aktiver Umluft
12 diskrete Wachstumsstufen und Zustands-Sprites; optional kurzer Crossfade beim Phasenwechsel. Mutterpflanzen-Wind nur bei eingeschaltetem Ventilator
Identität, Topfanker und Skalierung bleiben zwischen Stufen konsistent; Ventilator aus = Windanimation aus
Teilweise: Zustands-Assets geplant; S02-Wind-Code vorhanden, QA/Integration je Asset offen
A1 – Equipment
Geräte-Zustände sind sofort erkennbar
LED: 2 deckungsgleiche off/on-Zustände bzw. Code-Glow; Umluftventilator: 6 Rotorframes, Gehäuse/Halterung pixelstabil; Rest statisch
Ventilator-Drehzahl steuert FPS/Stillstand; keine Rotation des gesamten Gehäuses; Zustand entspricht Simulations-/Gerätestatus
Teilweise: Frame-/Codebasis vorhanden, vollständige Zelt-Integration offen
A2 – Szenen-Ambience
Kleine Bewegungen für Atmosphäre, ohne die Spielbarkeit zu überladen
Vorrangig Tween/Sinus auf statischen Einzel-Sprites; 4–6-Frame-Micro-Loops nur bei echter Formänderung (z. B. Katze, Dampf, Vogel)
Nur freigegebene Runtime-Assets; Loop-Naht, Anker und Reduced Motion geprüft; keine dauerhafte Animation unsichtbarer Szenen
Teilweise: S02-Loops vorhanden; weitere Szenen-Overlays nicht pauschal freigegeben
A3 – Nebenfiguren / Cinematics
Zusätzliche NPC-Posen, Emotes, Intro-/Szeneninszenierung
1 Basispose + höchstens 2–3 Zustände je NPC; aufwendige Rig-/Frame-Animationen erst nach MVP
Kein Einfluss auf Kernloop, Performance oder Release-Abnahme
Nicht MVP / v1.1+

Verbindliche Scope-Entscheidungen:
Für Release 1.0 gibt es genau einen spielbaren Charakter: C01 / mvp_grower. Keine Geschlechts-/Kleidungsvarianten, kein Charaktereditor und kein vollständiges Skelett-Rig im MVP.
Charakteranimation hat Vorrang vor dekorativen Szenen-Loops. A0 umfasst Idle und einen tatsächlich erkennbaren alternierenden Laufzyklus. Die codebasierte Ganzkörper-Gehbewegung ist nur eine Zwischenstufe und erfüllt dieses Abnahmekriterium noch nicht.
Pflanzenphasen sind diskrete Spielzustände, keine ständig wachsende Echtzeit-Animation. Die Simulation bleibt maßgeblich; Animation darf keine Pflanzenwerte verändern.
Animationen werden nur für sichtbare, aktive Szenen gestartet. Beim Szenenwechsel, App-Hintergrund und bei Reduced Motion werden sie pausiert bzw. auf einen statischen Frame reduziert.
Einheitliche technische Leitplanken: 4–6 Frames pro Micro-Loop, in der Regel 4–8 FPS; gleiche Canvas-Größe, stabiler Pivot/Anker und deklarierte Playback-Art im Manifest. Code-Tweens sind für reine Position-/Glow-/Atmungsbewegungen vorzuziehen.
Asset-Lifecycle bleibt strikt: Quelle → QA → visuelle Freigabe → Runtime-Manifest approved → pubspec.yaml/Registry → Integrationstest. Importiert, vorhanden oder *_OK bedeutet nicht automatisch visuell abgenommen oder im Spiel verdrahtet.
Jede Animation muss einen Reduced-Motion-Fallback und Tests für Start/Stop, Szenenwechsel und App-Lifecycle haben. Keine Timer oder Controller dürfen nach Dispose weiterlaufen.
MVP-Abnahmereihenfolge: A0 C01 Idle + Walk → A1 Pflanzen-/Gerätefeedback → A1 Interaktionsreaktionen → A2 ausgewählte Ambience-Loops. A3 ist ausdrücklich nachgelagert. W4.3 Performance prüft zusätzlich stabile Frametimes auf einem realistischen Android-Gerät; Geräte-Sichtprüfung bleibt ein eigenes Freigabetor.

### 4.2 Verbindliche Audio-Priorisierung für den MVP (W3.3)
MVP-Ziel: Die Spielaktionen und Animationen erhalten unmittelbares, verständliches akustisches Feedback. Musik ist keine Voraussetzung für Release 1.0.
P0 – Animation & Bewegung: Schritte passend zur Bewegung und zum Untergrund; kurze Start-/Stopp- und Bewegungsakzente nur dort, wo sie das Feedback verbessern. Pflanzen-/Ernteaktionen mit Gießen, Sprühen, Schneiden und Objektbewegungen.
P0 – Game-Interaktionen: Zelt-Reißverschluss und Stoff/Klett, UI-Klick/Bestätigung/Abbruch/Fehler, Shop-Eintritt/Kauf, Inventar- und Objektinteraktionen sowie Level-/Quest-/Belohnungsfeedback.
P0 – Geräte: getrennte Klangfamilien für Clip-Umluft und Rohr-Abluft; Schalt-/Tasten-/Reglergeräusche und kurze Zustandswechsel. Dauerhafte Geräte-Loops nur, wenn sie im MVP tatsächlich benötigt werden und sich am Simulationszustand orientieren.
P1 – ausgewählte Atmosphäre: sehr leise Roomtone-/Außen-Events für tatsächlich aktive MVP-Szenen; keine durchgehenden lauten Geräuschteppiche und keine zufälligen Sounds ohne Cooldown.
Technische Mindestbasis: One-Shots dürfen einander nicht grundsätzlich abschneiden; kleiner SFX-Voice-Pool, getrennte Lautstärke und Lifecycle, kontrollierte Priorität/Cooldowns sowie Tests für parallele Ereignisse. Keine vollständige Mehrbus-/Radio-Architektur vorziehen.
TTS als paralleler Entwicklungs-Workstream: Der fünfte Fach-Chat darf Pipeline, Modellzugang, Aussprache, Emotionstags und Hörproben parallel entwickeln. Er arbeitet zunächst in einem isolierten Review-Bereich; keine Runtime-Integration und keine Behauptung von MVP-Fertigstellung. Übergabe an AUDIO erst nach erfolgreicher reproduzierbarer Generierung, Modell-/Lizenzprüfung, technischer QA und Nutzer-Hörfreigabe. TTS darf SFX-Arbeit nicht blockieren.
Post-MVP – Musik & Radio: Hintergrundmusik, Musikkatalog, Sender, Jingles, RadioService, Shuffle/No-Repeat, Crossfade und optionale Downloads sind ausdrücklich aus Release 1.0 ausgeschlossen. Vorhandene Radio-Katalog-/Planungsarbeit bleibt als spätere Grundlage erhalten.
Freigabe: Kein Asset wird allein durch Import oder technische Verarbeitung runtime-fähig. Erst technische Prüfung, eindeutiger Lizenz-/Herkunftsnachweis und Hörprüfung des Nutzers erlauben _QA → _OK.
## 5. Verbindliches Arbeits- & Status-Update-Protokoll für ChatGPT
[!IMPORTANT] Gilt für jede ChatGPT-Aufgabe (GPT-01–GPT-06 sowie Welle G GPT-G1–GPT-G5):
Strikte Dateigrenzen: In GPT-01–GPT-06 kein Dart-/Flutter-Code (lib/**, test/**, .github/**). In Welle G (GPT-G1–GPT-G5) bearbeitet jeder Task ausschließlich die in seinem In-Scope benannten Dateien (lib/app/my_app.dart & .github/** bleiben ausschließlich Antigravity-Hoheit in AGY-G6).
Architektur- & Guardrail-Gesetze (werden in AGY-G6 hart geprüft):
lib/core/ bleibt reines Dart (kein package:flutter, kein package:flame, kein dart:io, kein dart:ui, kein Random()).
Keine _t(...)-Hilfsfunktionen, keine hartkodierten sichtbaren Text-Literale in UI-Widgets (immer über ARB/AppLocalizations), keine Wörter/Zahlen aus tool/forbidden_words.txt (auch kein Zahlenliteral 420).
Keine erfundenen Kurstexte, Fragen, Marken, Bilder oder Audio-Freigaben (*_OK).
Bestehende Widget-Keys in UI/Tests möglichst bewahren; alle neuen Klassen/Widgets mit Unit-/Widget-Tests absichern.
Pflicht-Status-Update im Plan nach jeder Erledigung:
In Abschnitt 4 (Master-Status-Übersicht) die Zeile der eigenen Aufgabe aktualisieren:
Erlaubte Statuswerte: OFFEN → IN_ARBEIT → GELIEFERT_REVIEW_OFFEN (ChatGPT darf niemals selbst ABGENOMMEN setzen; das macht nur Nutzer/Antigravity nach Review & CI-Prüfung).
Spalte Zuletzt aktualisiert auf YYYY-MM-DD setzen.
In Abschnitt 7 (ChatGPT-Status- & Übergabeprotokoll) unten eine neue Zeile mit Datum, Task-ID, erzeugten/geänderten Dateien, Prüfergebnis und offenen Hinweisen für Antigravity (AGY-G6) anhängen.
Wenn ChatGPT direkten Repo-Zugriff hat: direkt auf main mit Commit-Message [GPT] <TaskID>: <kurze Beschreibung> committen; ohne Repo-Zugriff vollständige Dateiinhalte plus exakten Patch für Abschnitt 4 & 7 ausgeben.

## 6. Detail-Aufgaben & Optimale Copy-Paste-Prompts für ChatGPT
GPT-01 – Growshop Equipment-Placement-Matrix & Starter-Setup-Konfiguration
Welle / Abhängigkeit: Startet sofort in W0 (Voraussetzung für W1.1 Growshop-Runtime).
In-Scope: Erstellt game_assets/runtime/data/growshop_equipment_mapping.json (Zuordnung aller 148 Produkte aus game_assets/runtime/data/growshop_catalog.json) und game_assets/runtime/data/starter_setup.json (MVP-Starter-Ausstattung für 500 Startcoins).
Out-of-Scope: Keine Änderung an growshop_catalog.json selbst, kein Dart-Code.
Ziel-Schema (growshop_equipment_mapping.json):
{
  "schema_version": "1.0.0",
  "source_catalog": "game_assets/runtime/data/growshop_catalog.json",
  "entries": [
    {
      "product_id": "string (exakte ID aus growshop_catalog.json)",
      "placement_kind": "installable | multi_slot_bundle | consumable | utility_item | non_installable",
      "equipment_slots": ["tent | lamp | exhaust | carbon_filter | circulation | measurement | timer | security | pot | utility"],
      "max_installed": 1,
      "consumable_unit_type": "none | liters | ml | pieces | grows",
      "consumable_units_per_pack": 0,
      "mvp_active": true,
      "notes": "kurze fachliche Begründung bei Bundles/Sonderfällen"
    }
  ]
}
Optimaler Prompt für ChatGPT (GPT-01):
Du bearbeitest Task GPT-01 für das Projekt GrowCrafter Academy gemäß docs/implementation/MVP-Implementierungsplan.md. Lies zuerst game_assets/runtime/data/growshop_catalog.json, docs/implementation/DMI-03-GROWSHOP-MAPPING.md, docs/implementation/DATENMODELL-ADR-VORSCHLAEGE.md (DMI-ADR-04 & DMI-ADR-06) sowie tool/forbidden_words.txt.
Aufgabe:
Erstelle game_assets/runtime/data/growshop_equipment_mapping.json im exakt definierten Ziel-Schema aus MVP-Implementierungsplan.md §6 (GPT-01). Alle 148 Produkte aus growshop_catalog.json müssen exakt einmal vorkommen (keine fehlenden IDs, keine Duplikate, keine erfundenen IDs).
Klassifiziere jedes Produkt fachlich sauber:
Unterstützte Slots: tent, lamp, exhaust, carbon_filter, circulation, measurement, timer, security, pot, utility.
Töpfe erhalten max_installed: 3. Kombi-Bundles (z. B. Lüftungsset mit AKF) erhalten placement_kind: "multi_slot_bundle" mit allen betroffenen Slots.
Die 35 Produkte mit consumable: true erhalten plausible consumable_unit_type + consumable_units_per_pack (ohne Heuristik-Raten bei Unklarheit → in notes markieren).
Produkte aus Nicht-MVP-Tracks (T2–T7, Seminare SEM_01–SEM_08) erhalten mvp_active: false, alle Tier-1/MVP-Kern-Produkte (T1, T9) mvp_active: true.
Erstelle game_assets/runtime/data/starter_setup.json (schema_version: "1.0.0") mit einem vollständigen Tier-1-MVP-Starter-Setup aus ausschließlich existierenden growshop_catalog.json-IDs (Zelt, Lampe, Abluft/AKF, Umluft, Thermo/Hygro, Zeitschaltuhr, Schloss, Töpfe, Erde, Dünger, Ernte-Basis), dessen price_coins-Summe ≤ 480 Coins beträgt (passend zu 500 Startcoins inkl. Reserve für erste Samen im Seedshop). Falls eine Gießkanne im Katalog fehlt, explizit unter missing_catalog_items vermerken, statt eine ID zu erfinden.
Regeln: Kein Dart-Code, keine Änderung an growshop_catalog.json, keine Wörter aus tool/forbidden_words.txt. Prüfe die JSON-Syntax vollständig. Pflicht-Abschluss: Aktualisiere nach Fertigstellung in docs/implementation/MVP-Implementierungsplan.md den Status von GPT-01 auf GELIEFERT_REVIEW_OFFEN (Abschnitt 4) und trage Ergebnis, Dateipfade und offene Fragen in Abschnitt 7 ein.

GPT-02 – Seedshop-zu-Strain-Mapping & Zentrale brand_registry.json
Welle / Abhängigkeit: Startet sofort in W0 (Voraussetzung für W1.1 Seedshop-Runtime & COMPLIANCE.md §4).
In-Scope: Erstellt game_assets/runtime/data/seedshop_strain_mapping.json (Brücke für alle 34 Angebote aus seedshop_catalog.json) und game_assets/runtime/data/brand_registry.json (alle 28 Growshop-Marken, 6 Breeder & Easter-Eggs GrowTube/Weedify).
Out-of-Scope: Keine Änderung an seedshop_catalog.json, keine Aktivierung von Klonen, keine Rechtsberatung.
Optimaler Prompt für ChatGPT (GPT-02):
Du bearbeitest Task GPT-02 für GrowCrafter Academy gemäß docs/implementation/MVP-Implementierungsplan.md. Lies zuerst game_assets/runtime/data/seedshop_catalog.json, game_assets/runtime/data/growshop_catalog.json, game_assets/runtime/data/strains.json (als Referenz für bestehende Simulations-Bandbreiten), docs/implementation/DMI-04-SEEDSHOP-MAPPING.md, docs/legal/COMPLIANCE.md (§1, §4, §5) und tool/forbidden_words.txt.
Aufgabe:
Erstelle game_assets/runtime/data/seedshop_strain_mapping.json (schema_version: "1.0.0") mit einem Eintrag für alle 34 Produkte aus seedshop_catalog.json:
Pflichtfelder je Eintrag: product_id, unit_type (seeds | clone), mvp_playable (true nur für seeds mit Typ feminized/auto; false für alle 15 clone und ggf. regular-Samen mit Begründung locked_reason), strain_type (feminized | auto | regular), flowering_days, veg_recommended_days, yield_factor, potency_factor, height_factor, stress_tolerance, mold_susceptibility, germination_rate_min, germination_rate_max, review_status (needsReview), review_note.
Werte aus genetics & agronomic_specs des Katalogs ableiten und in den plausiblen Wertebereichen von game_assets/runtime/data/strains.json halten.
Wichtig (KCanG-Widerspruch): Für alle 15 Klone mvp_playable: false und locked_reason: "f1_and_legal_review_pending" setzen; keine Pflanzenzählung beim Kauf annehmen.
Erstelle game_assets/runtime/data/brand_registry.json (schema_version: "1.0.0") gemäß COMPLIANCE.md §4:
Alle 28 Marken aus growshop_catalog.json, alle 6 Breeder aus seedshop_catalog.json sowie die Parodie-Plattformen (video_platform → GrowTube, podcast_player → Weedify).
Je Eintrag: id, kind (hardware_brand | breeder | inhouse_nursery | media_easter_egg), display_name, is_fictional, review_status (needsReview), trademark_risk_note, replaceable_at_runtime: true.
Markiere jeden Namen kritisch, der echten Marken/Sorten gefährlich nahekommt!
Regeln: Kein Dart-Code, keine Wörter aus tool/forbidden_words.txt, valides JSON. Pflicht-Abschluss: Aktualisiere in docs/implementation/MVP-Implementierungsplan.md den Status von GPT-02 auf GELIEFERT_REVIEW_OFFEN (Abschnitt 4) und trage Ergebnis + Risiken in Abschnitt 7 ein.

GPT-03 – Zentrale DE → EN Übersetzung (UI-ARB-Batch + Gemini-Kurse & Fragenpools)
Welle / Abhängigkeit: Startet nach W2.1 (freigegebene Gemini-DE-Kurse) und W2.2 (bereinigte app_de.arb).
In-Scope: Ergänzt lib/l10n/app_en.arb auf 100 % Key-Parität zu app_de.arb und übersetzt alle freigegebenen DE-Dateien unter game_assets/runtime/content/de/ nach game_assets/runtime/content/en/ (inkl. Fragenpools).
Out-of-Scope: Keine neuen Keys erfinden, keine Änderung an DE-Dateien, kein Dart-Code.
Optimaler Prompt für ChatGPT (GPT-03):
Du bearbeitest Task GPT-03 für GrowCrafter Academy gemäß docs/implementation/MVP-Implementierungsplan.md. Lies lib/l10n/app_de.arb, lib/l10n/app_en.arb, alle als approved markierten Dateien unter game_assets/runtime/content/de/, docs/legal/COMPLIANCE.md (§5) und tool/forbidden_words.txt.
Aufgabe:
Gleiche lib/l10n/app_en.arb vollständig an lib/l10n/app_de.arb an:
Jeder Key aus app_de.arb muss exakt gleich benannt in app_en.arb existieren.
Alle ICU-Platzhalter ({count}, {grams}, {percent}, Plural-Syntax) müssen unverändert erhalten bleiben.
Ton: klar, fachlich korrekt, locker-humorvoll passend zu einem 2D-Comic-Lernspiel für Erwachsene (18+), ohne Slang aus tool/forbidden_words.txt.
Übersetze alle freigegebenen DE-Lerneinheiten und Fragenpools nach game_assets/runtime/content/en/ unter exakt identischer Ordnerstruktur, Dateinamen, Frontmatter-IDs, sectionRef-IDs und correctIndex-Werten.
Setze im EN-Frontmatter reviewStatus: needsReview (Freigabe erfolgt durch den Nutzer).
Behalte alle KCanG-Bezüge als „German law (KCanG)“ bei (kein Rechtsvergleich mit US/UK!).
Regeln: Keine Wörter aus tool/forbidden_words.txt, keine Änderung an DE-Dateien oder Dart-Code. Pflicht-Abschluss: Aktualisiere in docs/implementation/MVP-Implementierungsplan.md den Status von GPT-03 auf GELIEFERT_REVIEW_OFFEN (Abschnitt 4) und dokumentiere Anzahl übersetzter Keys/Dateien in Abschnitt 7.

GPT-04 – Dokumentations-Sync & Bereinigung (docs/)
Welle / Abhängigkeit: Kann parallel ab W2 laufen (sobald W0.1, W0.4 und W1.1 abgeschlossen sind).
In-Scope: Bereinigt dokumentierte Inkonsistenzen in docs/ (ohne Code oder DECISIONS.md-Inhalte eigenmächtig umzudeuten).
Out-of-Scope: Kein Dart-Code, keine Änderung an game_assets/runtime/data/*.json oder .github/workflows/.
Optimaler Prompt für ChatGPT (GPT-04):
Du bearbeitest Task GPT-04 für GrowCrafter Academy gemäß docs/implementation/MVP-Implementierungsplan.md. Lies lib/core/legal/cang_rules.dart (nur zum Ablesen des verbindlichen legalStatusDate), docs/legal/legal_status.md, docs/legal/COMPLIANCE.md, docs/M3-simulation-status.md, docs/balance_report.md, docs/assets/ASSET_STATUS.md, docs/architecture/save_schema.md und docs/README.md.
Aufgabe:
Rechtsstand vereinheitlichen: Gleiche das Rechtsstand-Datum in docs/legal/COMPLIANCE.md, docs/legal/legal_status.md und docs/M3-simulation-status.md an den verbindlichen Stand in cang_rules.dart an; repariere defekte Links (docs/licenses.md → docs/legal/licenses.md, docs/legal_status.md → docs/legal/legal_status.md).
Veraltete Dokumente bereinigen:
Markiere in docs/assets/ASSET_STATUS.md das alte NebulaCafe-/PNG-Inventar eindeutig als archiviert/obsolet und ersetze die aktive Status-Tabelle durch eine schlanke Gemini-MVP-Asset-Tracking-Tabelle für die 5 Kern-Szenen (S01, S02, S03, S05, S11), Pflanzenkörper, Charakter und P0-SFX (Format WebP/OGG, Pipeline ASSETS · Process One Scene).
Aktualisiere in docs/balance_report.md den falschen Workflow-Link sim-balance.yml auf .github/workflows/dev-qa-simulation-balance.yml.
Aktualisiere docs/M3-simulation-status.md (aktuelles Save-Schema statt v6) und ergänze in docs/architecture/save_schema.md die bisher undokumentierten Felder (ageConfirmedAtUtc, legalNoticeAcceptedAtUtc sowie den neuen Save-Namespace aus W1.1).
Regeln: Nur Markdown-Dateien unter docs/ anfassen; keine fachlichen Entscheidungen erfinden (bei Lücken [TBD – Nutzer prüfen] markieren). Pflicht-Abschluss: Aktualisiere in docs/implementation/MVP-Implementierungsplan.md den Status von GPT-04 auf GELIEFERT_REVIEW_OFFEN (Abschnitt 4) und liste alle geänderten Dateien in Abschnitt 7.

GPT-05 – Store-Listing, Datenschutz-/Impressums-Rohfassung & Beta-Plan (M11.3/M11.4)
Welle / Abhängigkeit: Startet ab W4 (rechtzeitig vor Closed Beta in W5).
In-Scope: Erstellt docs/beta_plan.md, docs/store/play_store_listing_de_en.md und docs/legal/privacy_and_imprint_draft.md (klar als Entwurf für Nutzer-/Anwaltsprüfung markiert).
Out-of-Scope: Keine finale Rechtsberatung, keine echten Kontaktdaten erfinden (Platzhalter [EINTRAGEN: ...]).
Optimaler Prompt für ChatGPT (GPT-05):
Du bearbeitest Task GPT-05 für GrowCrafter Academy gemäß docs/implementation/MVP-Implementierungsplan.md. Lies docs/legal/COMPLIANCE.md (§2, §3, §5, §6, §8), docs/product/ANFORDERUNGEN.md und tool/forbidden_words.txt.
Aufgabe:
Erstelle docs/beta_plan.md für die verpflichtende Closed Beta (20 Tester: Mischung aus Anfängern, Fortgeschrittenen und mindestens 3 Personen mit echter Grow-Erfahrung):
Ablaufplan Play Console Closed Testing Track, Onboarding-Anleitung für Tester, Schritt-für-Schritt-Anleitung zum In-App-Log-Export, strukturierter Feedback-Fragebogen (Verständlichkeit Kurse, Balancing, UI/Bedienung, Bugs, Barrierefreiheit) und Auswertungs-Matrix.
Erstelle docs/store/play_store_listing_de_en.md:
Kurze Beschreibung (≤ 80 Zeichen) und lange Beschreibung (≤ 4.000 Zeichen) in DE und EN, strikt konform zu COMPLIANCE.md §6 (Lernspiel & Anbausimulation, 18+, KCanG, kein Konsum, keine Wirkversprechen, keine Bezugsquellen, 0 Wörter aus tool/forbidden_words.txt).
Entwurf für Google Play Data Safety (kein Account, kein Server, keine Analytics, lokaler Spielstand + Android Auto Backup) und IARC-Fragebogen-Antworten.
Erstelle docs/legal/privacy_and_imprint_draft.md als klar gekennzeichnete Rohfassung für anwaltliche/Nutzer-Prüfung:
Datenschutzerklärung (DE/EN) für eine Offline-App ohne Account/Analytics inkl. Hinweis auf lokales Savegame, Android Auto Backup (bis 25 MB im Google-Konto) und optionalen Log-Export.
Impressums-Struktur (§ 5 DDG) mit expliziten [EINTRAGEN: ...]-Feldern.
Regeln: Keine Rechtsberatung vortäuschen, keine erfundenen Namen/Adressen, Wortlisten-Check gegen tool/forbidden_words.txt bestehen. Pflicht-Abschluss: Aktualisiere in docs/implementation/MVP-Implementierungsplan.md den Status von GPT-05 auf GELIEFERT_REVIEW_OFFEN (Abschnitt 4) und trage Ergebnis + Prüfpunkte in Abschnitt 7 ein.

GPT-06 – Post-MVP Vorbereitung (v1.1): 24 Seminar-Unit-Strukturen & Audio-Lizenz-Tabelle
Welle / Abhängigkeit: Niedrige Priorität (nach MVP-Kern / parallel zu W5).
In-Scope: Erstellt docs/implementation/seminar_units_proposal.json (Struktur-Vorschlag für die 24 fehlenden Units der 8 Seminare SEM_01–SEM_08, als Input für spätere Gemini-Texterstellung) und vervollständigt die CC0-Quellen-Tabelle in docs/legal/licenses.md anhand der tatsächlich vorhandenen Dateien unter game_assets/audio/.
Out-of-Scope: Keine Änderung an game_assets/runtime/data/skill_tree.json, keine Audio-Dateien freigeben (*_OK).
Optimaler Prompt für ChatGPT (GPT-06):
Du bearbeitest Task GPT-06 für GrowCrafter Academy gemäß docs/implementation/MVP-Implementierungsplan.md. Lies game_assets/runtime/data/skill_tree.json (special_seminars), docs/implementation/DMI-02-KURSSTRUKTUR-MAPPING.md (§4), docs/legal/licenses.md und die Audio-Inventare unter game_assets/runtime/audio/ bzw. game_assets/audio/.
Aufgabe:
Erstelle docs/implementation/seminar_units_proposal.json (schema_version: "1.0.0", status: "draft_proposal"):
Für jedes der 8 Seminare (SEM_01 bis SEM_08) exakt 3 strukturierte Unit-Metadatensätze (= 24 Units total) mit unit_id (z. B. SEM_01_U1), seminar_id, title_de, title_en, learning_goals (3–4 Stichpunkte), linked_unlock_categories (abgeleitet aus special_seminars) und recommended_prerequisites.
Keine langen Fließtexte schreiben (die Erstellung der Lerntexte übernimmt später Gemini).
Ergänze in docs/legal/licenses.md eine übersichtliche Prüf-Tabelle für alle vorhandenen CC0-Audio-Kandidaten (Dateiname, Quelle/URL, deklarierte Lizenz, SHA-256-Status [Offen: lokal prüfen], Hörprüfungs-Status [Offen]) und kennzeichne veraltete NebulaCafe-Einträge als „Abgekündigt / nicht im Release“.
Regeln: Keine Änderung an skill_tree.json, kein Dart-Code, keine approved-Markierungen. Pflicht-Abschluss: Aktualisiere in docs/implementation/MVP-Implementierungsplan.md den Status von GPT-06 auf GELIEFERT_REVIEW_OFFEN (Abschnitt 4) und trage Ergebnis in Abschnitt 7 ein.

6.B Detail-Aufgaben & Copy-Paste-Prompts für ChatGPT – Welle G (Game-First 2D-Comic-Umbau)
Kontingent-optimierte Reihenfolge:
Sofort parallel starten: GPT-G1 (Pure-Dart Hardware-/Alarm-Core) + GPT-G2 (Orientierung & 2D-Comic-UI-Kit).
Danach parallel oder nacheinander: GPT-G3 (Begehbare 2D-Spielwelt + Vollbild-Szenen) + GPT-G4 (Schlafzimmer/Growzelt S04 + In-Game-Handy „GrowLink“ + eBook-POV).
Abschluss vor Übergabe an Antigravity: GPT-G5 (100 % DE/EN-ARB-Parität, Comic-Dialoge & Doku-Sync).
Einmaliges Review & APK-Build: AGY-G6 durch Antigravity (MyApp-Endintegration, volle lokale Tests & grüne GitHub-Actions-APK).

GPT-G1 – Smart-Controller-Hardware-Matrix, Alarm-Engine (lib/core/automation/) & Save v10
Welle / Parallelität: Startet sofort in Welle G (parallel zu GPT-G2).
In-Scope (exklusive Dateirechte):
game_assets/runtime/data/smart_monitor_capabilities.json (neu)
lib/core/automation/smart_monitor_capabilities.dart, smart_monitor_config.dart, smart_monitor_evaluator.dart (neu)
lib/core/state/save_migrator.dart, lib/core/state/game_state.dart, lib/core/state/game_state_models.dart
pubspec.yaml (nur game_assets/runtime/data/smart_monitor_capabilities.json registrieren)
test/core/automation/smart_monitor_test.dart, test/core/state/save_migrator_v10_test.dart, ggf. test/core/state/game_state_test.dart
Out-of-Scope: lib/ui/**, lib/game/**, lib/l10n/**, lib/app/my_app.dart.
Optimaler Prompt für ChatGPT (GPT-G1):
Du bearbeitest Task GPT-G1 für GrowCrafter Academy gemäß docs/implementation/MVP-Implementierungsplan.md (§3, §5, §6.B). Lies zuerst: game_assets/runtime/data/growshop_catalog.json, game_assets/runtime/data/growshop_equipment_mapping.json, lib/core/sim/equipment_setup.dart, lib/core/sim/climate/tent_climate.dart, lib/core/state/save_migrator.dart (aktueller Stand auf main: currentVersion = 10; Ist-Stand prüfen, nicht von einer festen Version ausgehen), lib/core/state/game_state.dart, lib/core/state/game_state_models.dart, pubspec.yaml und tool/forbidden_words.txt.
Aufgabe:
Hardware-Fähigkeiten-Matrix (game_assets/runtime/data/smart_monitor_capabilities.json):
Ordne reale Katalog-IDs ihren Telemetrie- & Alarm-Fähigkeiten zu (nur exakte IDs aus growshop_catalog.json!):
Nur lokal im offenen Zelt (kein Fernzugriff, keine Klima-Pushs): met_t1_01 (KlimaMini), met_t1_02 (DualCheck Digital).
Basis-Funk (met_t1_03 KlimaFunksensor Duo, MVP T1, 34 Coins): Fern-Status temperatureCelsius & relativeHumidityPercent; Alarm-Kanäle tempHigh, tempLow, humidityHigh, humidityLow.
Smart-Controller (sem01_01 VPD-Mini, sem01_02 ProHub PID): zusätzlich VPD-Fernwert, Lichtstatus, Lüfterstatus & Kanäle vpdOutOfRange, lightCycleAnomaly, fanFailure.
Profi-Sensoren (met_t2_04, met_t3_02, sem01_03, sem06_03, ha_t3_02, ls_t3_03): modular zusätzlich substrateMoistureLow („Gießen fällig“), phDrift, ecDrift, leafTempAlert, co2Warning, powerOutage.
Registriere game_assets/runtime/data/smart_monitor_capabilities.json unter flutter.assets in pubspec.yaml.
Pure-Dart Automation-Paket (lib/core/automation/):
Definiere unveränderliche Value-Klassen inkl. toJson/fromJson:
SmartTelemetryChannel (Enum aller Kanäle), SmartMonitorCapabilities (ermittelt aus installiertem EquipmentSetup + geladener Capabilities-Map, welche Kanäle überhaupt fernüberwacht & alarmfähig sind – ohne verbaute Funkhardware gibt es keinen Remote-Feed!).
SmartAlertRule (channel, enabled, minThreshold, maxThreshold, cooldownMinutes), SmartMonitorConfig (rules, quietHoursStartHour, quietHoursEndHour, manualCheckReminderHours für optionalen manuellen Wecker).
SmartMonitorEvaluator: pure deterministische Funktion evaluate(nowUtc, equipment, roomClimate, tentClimate, plants, config, lastFiredAt) → liefert ausgelöste SmartAlertEvents unter Beachtung von Hardware-Verfügbarkeit, individuellen Min/Max-Grenzen, Cooldown und Ruhezeiten.
Save-Schema v10 (save_migrator.dart, game_state.dart, game_state_models.dart):
Erhöhe SaveMigrator.currentVersion auf 10, ergänze _migrateV9ToV10 (setzt Standard-smartMonitor-Objekt falls fehlt), speichere SmartMonitorConfig typsicher in GameState (alle bestehenden GameSettings-/GameState-Felder bleiben unverändert kompatibel!).
Tests: Schreibe test/core/automation/smart_monitor_test.dart und test/core/state/save_migrator_v10_test.dart (testen: kein Funksensor → 0 Fernwerte/0 Klima-Pushs; met_t1_03 → Temp/rH-Alarme respektieren Min/Max, Cooldown, Ruhezeit; sem01_01/t3_02 erweitern Kanäle; v9→v10-Migration verlustfrei; JSON-Round-Trip).
Harte Regeln: lib/core/ strikt reines Dart (KEIN flutter, flame, dart:io, dart:ui, Random()), tool/forbidden_words.txt beachten (auch kein Literal 420). Keine UI-Dateien ändern. Pflicht-Abschluss: Aktualisiere in docs/implementation/MVP-Implementierungsplan.md den Status von GPT-G1 auf GELIEFERT_REVIEW_OFFEN (§4) + Protokollzeile (§7).

GPT-G2 – Orientierung (16:9-Lock + eBook-POV) & 2D-Adult-Comic-UI-System
Welle / Parallelität: Startet sofort in Welle G (parallel zu GPT-G1).
In-Scope (exklusive Dateirechte):
lib/app/orientation_controller.dart (neu)
lib/ui/comic/comic_palette.dart, comic_panel.dart, comic_button.dart, comic_speech_bubble.dart, comic_device_frames.dart (neu)
lib/ui/theme/academy_theme.dart
lib/ui/menu/intro_screen.dart, lib/ui/menu/main_menu_screen.dart
lib/ui/onboarding/age_gate_screen.dart, lib/ui/onboarding/legal_notice_screen.dart, lib/ui/onboarding/character_selection_screen.dart
lib/ui/settings/settings_screen.dart
test/app/orientation_controller_test.dart, test/ui/comic/comic_widgets_test.dart (neu)
Out-of-Scope: lib/core/**, lib/game/**, lib/l10n/*.arb, lib/app/my_app.dart, pubspec.yaml (keine leeren/erfundenen Font-Binärdateien anlegen!).
Optimaler Prompt für ChatGPT (GPT-G2):
Du bearbeitest Task GPT-G2 für GrowCrafter Academy gemäß docs/implementation/MVP-Implementierungsplan.md (§1, §3, §5, §6.B). Lies zuerst: docs/assets/ASSET_SPEC.md (§1 Stilbibel), lib/ui/theme/academy_theme.dart, lib/ui/menu/intro_screen.dart, lib/ui/menu/main_menu_screen.dart, lib/ui/onboarding/age_gate_screen.dart, lib/ui/onboarding/legal_notice_screen.dart, lib/ui/onboarding/character_selection_screen.dart, lib/ui/settings/settings_screen.dart, lib/l10n/app_de.arb und tool/forbidden_words.txt.
Aufgabe:
lib/app/orientation_controller.dart (AppOrientationController):
Kapselt SystemChrome.setPreferredOrientations + SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky) hinter einer in Widget-Tests fakebaren Abstraktion:
lockLandscapeFullscreen(): erzwingt landscapeLeft/landscapeRight + Vollbild (Spielstandard ab App-Start).
allowPortraitForEbook(): gibt portraitUp/landscapeLeft/landscapeRight frei (nur für die schriftliche eBook-POV!).
restoreLandscapeAfterEbook(): sperrt sofort zurück auf lockLandscapeFullscreen().
2D-Adult-Comic-Komponenten (lib/ui/comic/ & academy_theme.dart):
Setze die Farb- und Stilbibel aus ASSET_SPEC.md §1 konsequent in UI-Komponenten um (#3B2A20 Tusche-Outlines 2.5–3 px, harter versetzter Cel-Schatten statt weichem Material-3-Blur, warmes Papier-Beige #F2D9B3 / #FFF5E1, Holz #B67B4B, Grün #5FAE4B/#336B30, Akzent-Orange #F28C28, Blau #1F65AD/#4C9BE8, Mindest-Touchfläche 48×48 dp, WCAG-AA-Kontrast ≥ 4,5:1):
ComicPanel (gerundetes Comic-Panel mit #3B2A20-Outline & Cel-Schatten),
ComicButton (taktiler Comic-Button mit gedrückter Schatten-Animation),
ComicSpeechBubble (Sprechblase mit Richtungspfeil für Charakter-Monologe/NPCs),
ComicTabletFrame (für eBook/Academy), ComicPhoneFrame (für Smartphone/GrowLink/Settings), ComicNotebookFrame (für Tagebuch).
Schärfe AcademyTheme mit markanter Comic-Headline-/Body-Typografie (ohne nicht existierende Font-Binärdateien einzubinden) und WCAG-AA-Farbkontrasten.
Comic-Umbau von Menü, Onboarding & Einstellungen:
Baue intro_screen.dart, main_menu_screen.dart, age_gate_screen.dart, legal_notice_screen.dart und settings_screen.dart vollständig in den 2D-Adult-Comic-Stil um (16:9-Landscape-optimiertes Layout, kein weißes Standard-Formular-Feeling).
character_selection_screen.dart: Im MVP gibt es genau 1 festen spielbaren 2D-Comic-Charakter (characterId: 'mvp_grower', dargestellt in einer Comic-Charakterkarte mit Hinweis über AppLocalizations oder Parameter + sichtbarem „Weitere Charaktere folgen in v1.1“-Slot, Datenmodell bleibt kompatibel für spätere Charakterwahl). Bewahre alle vorhandenen Widget-Keys (menu-continue, menu-new-game, menu-settings, character-selection-continue usw.).
Tests: test/app/orientation_controller_test.dart und test/ui/comic/comic_widgets_test.dart.
Harte Regeln: Keine _t(...)-Aufrufe, keine harten String-Literale außerhalb von ARB/AppLocalizations (Texte, die noch keinen ARB-Key haben, über optionale Widget-Parameter + klar dokumentierte TODO_ARB-Liste für GPT-G5 übergeben oder vorhandene Keys in AppLocalizations verwenden), keine Wörter aus tool/forbidden_words.txt (inkl. 420). my_app.dart & .arb-Dateien nicht verändern. Pflicht-Abschluss: Status von GPT-G2 in §4 auf GELIEFERT_REVIEW_OFFEN setzen + Zeile in §7 anhängen.

GPT-G3 – Begehbare 2D-Spielwelt (Tap-to-Walk, Kanonische Szenen & Vollbild-Shop)
Welle / Abhängigkeit: Welle G, nutzt lib/ui/comic/ aus GPT-G2.
In-Scope (exklusive Dateirechte):
lib/game/scene_manager.dart, lib/game/growshop_scene_stage.dart, lib/game/seedshop_scene_stage.dart
lib/game/walker_character.dart, lib/game/world_scene_stages.dart (neu)
lib/ui/game/world_stage_screen.dart (neu; löst academy_shell_screen.dart/home_screen.dart als Haupt-Spielscreen ab)
lib/ui/shop/dmi_growshop_screen.dart, lib/ui/shop/seedshop_screen.dart
test/game/scene_and_registry_test.dart, test/game/walker_and_world_stage_test.dart (neu)
Out-of-Scope: lib/core/**, lib/ui/comic/**, lib/l10n/*.arb, lib/app/my_app.dart.
Optimaler Prompt für ChatGPT (GPT-G3):
Du bearbeitest Task GPT-G3 für GrowCrafter Academy gemäß docs/implementation/MVP-Implementierungsplan.md (§1, §3, §5, §6.B). Lies zuerst: docs/assets/SCENE_REGISTRY.md (S01–S10), docs/assets/ASSET_SPEC.md, lib/game/asset_registry.dart, lib/game/scene_manager.dart, lib/game/growshop_scene_stage.dart, lib/game/seedshop_scene_stage.dart, lib/ui/shop/dmi_growshop_screen.dart, lib/ui/shop/seedshop_screen.dart, lib/ui/comic/ (GPT-G2) und tool/forbidden_words.txt.
Aufgabe:
Kanonische Szenen-IDs (lib/game/scene_manager.dart):
Gleiche SceneId exakt an docs/assets/SCENE_REGISTRY.md an: s01Growshop('S01_growshop'), s02Seedshop('S02_seedshop'), s03Wohnzimmer('S03_wohnzimmer'), s04SchlafzimmerGrowzelt('S04_schlafzimmer_growzelt'), s09JobLager('S09_job_lager'), s10Entsorgung('S10_entsorgung').
Tap-to-Walk Charakter (lib/game/walker_character.dart):
Normierte 16:9-Lauffläche (Boden-Polygon/Walkbox pro Szene), Tippen auf freien Boden → Charakter läuft flüssig (Laufzyklus, flipX nach Richtung, leichte Tiefenskalierung); Tippen auf Hotspot/Tür/Gerät → Charakter läuft zum Zielpunkt, zeigt bei Bedarf kurze ComicSpeechBubble, und löst erst bei Ankunft den Interaktions-Callback aus (mind. 48×48 dp Touch-Ziele!). Rendert geladene Charakter-Sprites aus AssetRegistry oder nahtlos einen gestylten 2D-Comic-Platzhalter im ASSET_SPEC-Look (#3B2A20).
Vollbild-Welt-Bühne (lib/game/world_scene_stages.dart & lib/ui/game/world_stage_screen.dart):
Implementiere WorldSceneStages für S03_wohnzimmer (Startraum: Tablet → Academy, Notizbuch → Tagebuch, Tür → S04 Schlafzimmer/Zelt, Wohnungstür → Stadt-Zielwahl S01/S02/S09/S10), S09_job_lager (Schicht starten/Status) und S10_entsorgung (KCanG-Überschuss > 50 g entsorgen) – immer zuerst mit echten AssetRegistry-WebPs falls vorhanden, sonst stimmige 2D-Comic-Bühne im 16:9-Vollbild.
Schlankes Comic-HUD auf WorldStageScreen: Zeigt nur Ort/Karten-Shortcut, Coins, Uhrzeit/Speed, Rucksack (Inventar), Smartphone („GrowLink“) und Einstellungen. WICHTIGE REALISMUS-REGEL: Zeige im HUD/Hauptraum niemals live Pflanzen-Gesundheit/Feuchte oder das alte gelbe Ausrufezeichen (needsAttention), solange kein aktiver Funksensor/Smart-Controller (hasRemoteTelemetry) im Zelt verbaut ist!
Vollbild-S01_growshop & S02_seedshop:
Refaktoriere DmiGrowshopScreen (S01, 298 WebP-Assets) und SeedshopScreen (S02, 124 WebP-Assets) vom 200-px-Streifen-über-Liste zu einer 100 %-Vollbild-16:9-Comic-Szene mit Tap-to-Walk: Theke / Regal / Demo-Zelt antippen → Charakter läuft hin → erst beim Ankommen öffnet sich ein schlankes Comic-Kaufmenü-Drawer/Modal mit dem Produktkatalog (alle bestehenden Katalog-/Kauf-Widget-Keys bewahren!).
Tests: scene_and_registry_test.dart auf kanonische SceneIds aktualisieren + test/game/walker_and_world_stage_test.dart (Tap-to-Walk Ankunft → Callback, Vollbild-S01/S02, HUD versteckt Fernwerte ohne Controller).
Harte Regeln: Keine _t()-Aufrufe; fehlende neue ARB-Texte als dokumentierte Liste für GPT-G5 + konfigurierbare Parameter/bestehende Keys bereitstellen; keine Wörter aus tool/forbidden_words.txt (inkl. 420). Pflicht-Abschluss: Status von GPT-G3 in §4 auf GELIEFERT_REVIEW_OFFEN setzen + Zeile in §7 anhängen.

GPT-G4 – Schlafzimmer/Growzelt (S04), „GrowLink“-Handy-Alarme & eBook-POV
Welle / Abhängigkeit: Welle G, nutzt lib/core/automation/ (GPT-G1) und lib/ui/comic/ (GPT-G2).
In-Scope (exklusive Dateirechte):
lib/game/tent_interior_stage.dart (neu)
lib/ui/game/grow_room_screen.dart
lib/ui/phone/growlink_phone_sheet.dart (neu)
lib/app/reminder_service.dart
lib/ui/academy/academy_screen.dart, lib/ui/journal/journal_screen.dart, lib/ui/harvest/harvest_screen.dart, lib/ui/events/death_report_dialog.dart, lib/ui/events/offline_summary_dialog.dart
test/game/tent_interior_stage_test.dart, test/ui/phone/growlink_phone_sheet_test.dart (neu)
Out-of-Scope: lib/core/**, lib/ui/comic/**, lib/game/scene_manager.dart, lib/l10n/*.arb, lib/app/my_app.dart.
Optimaler Prompt für ChatGPT (GPT-G4):
Du bearbeitest Task GPT-G4 für GrowCrafter Academy gemäß docs/implementation/MVP-Implementierungsplan.md (§1, §3, §5, §6.B). Lies zuerst: docs/assets/GEMINI_GROWSHOP_PRODUCT_SHEETS_PROMPT.md (§A/§B 5 normierte Zelt-Zonen), lib/core/automation/ (GPT-G1), lib/ui/comic/ (GPT-G2), lib/app/orientation_controller.dart, lib/app/reminder_service.dart, lib/ui/game/grow_room_screen.dart, lib/ui/academy/academy_screen.dart, lib/ui/journal/journal_screen.dart, lib/ui/harvest/harvest_screen.dart, lib/ui/events/death_report_dialog.dart und tool/forbidden_words.txt.
Aufgabe:
Interaktives Schlafzimmer & Growzelt (lib/game/tent_interior_stage.dart & grow_room_screen.dart):
Ersetze das bisherige 90-%-Daten-Overlay über GrowRoomGame durch echte räumliche Zelt-Interaktion (S04_schlafzimmer_growzelt):
Stufe 1 (Schlafzimmer): Das Growzelt steht geschlossen im Raum. Tippt der Spieler darauf, läuft der Charakter hin, Reißverschluss öffnet (AudioCue.tentZip) → Übergang zur 16:9-Zelt-Innenansicht.
Stufe 2 (Offenes Zelt – exakt auf die 5 GEM-01-Zonen ausgerichtet): zone_ceiling (AKF/Abluft), zone_lamp (Lampe + dynamisch gezeichnete Ratschenseile zur Deckenstange), zone_pole_wall (Clip-Fan, Thermo-/Hygrometer, Timer/Controller), zone_floor_pots (bis zu 3 Töpfe + visuell erkennbare Pflanzenphasen/Schadbilder), zone_floor_utility (Flaschen, Werkzeuge). Dynamische Kabelverbindungen zu den Ports sauber in Flutter/Canvas zeichnen.
Direkte Objekt-Interaktion statt Statistik-Wand: Topf/Pflanze antippen → Fingerprobe-Kommentar in ComicSpeechBubble + kompaktes Comic-Aktionsmenü (plantSeed, Gießen, Düngen, Ernten, Entfernen); Hygrometer/Controller antippen → gezoomtes LCD-Geräte-Display; Lampe/Timer/Lüfter antippen → diegetische Gerätesteuerung; Rucksack-Equipment direkt in Zelt-Slots einbauen.
In-Game-Smartphone „GrowLink“ (lib/ui/phone/growlink_phone_sheet.dart & reminder_service.dart):
Render im ComicPhoneFrame:
Ohne Funksensor/Smart-Controller im Zelt: zeigt realistisch „Kein Funksensor / Smart-Controller gekoppelt – Zelt manuell prüfen!“ (plus optionalen manuellen Erinnerungswecker).
Mit verbautem Produkt (met_t1_03, sem01_01/02, met_t2_04/t3_02 usw.): zeigt ausschließlich die von dieser Hardware gelieferten Live-Werte + lässt jeden Alarmkanal einzeln an-/ausschalten, Min/Max-Schwellwerte, Cooldown & Ruhezeit konfigurieren.
Ergänze in ReminderController / LocalNotificationsScheduler eine saubere showSmartAlert(SmartAlertEvent)-Methode (POST_NOTIFICATIONS auch hier nur bei explizitem Nutzer-Opt-in).
Comic-Design & eBook-POV-Hochformat (academy_screen.dart, journal_screen.dart, harvest_screen.dart, death_report_dialog.dart, offline_summary_dialog.dart):
AcademyScreen im ComicTabletFrame im Landscape; sobald der Nutzer die schriftliche eBook-Lese-POV (_selectedUnit != null) öffnet, rufe AppOrientationController.allowPortraitForEbook(), beim Verlassen/Dispose sofort restoreLandscapeAfterEbook().
Style JournalScreen im ComicNotebookFrame, HarvestScreen & Dialoge im ComicPanel-Look (≥ 48 dp Touch-Ziele, bestehende Keys erhalten).
Tests: test/game/tent_interior_stage_test.dart und test/ui/phone/growlink_phone_sheet_test.dart.
Harte Regeln: Keine _t()-Aufrufe; fehlende ARB-Texte sauber für GPT-G5 ausweisen; keine Wörter aus tool/forbidden_words.txt (inkl. 420). Pflicht-Abschluss: Status von GPT-G4 in §4 auf GELIEFERT_REVIEW_OFFEN setzen + Zeile in §7 anhängen.

GPT-G5 – Zentrale DE/EN-ARB-Parität, Comic-Dialoge & Dokumentations-Sync
Welle / Abhängigkeit: Welle G, startet direkt nach GPT-G2–GPT-G4.
In-Scope (exklusive Dateirechte):
lib/l10n/app_de.arb, lib/l10n/app_en.arb (und falls GPT-G2–GPT-G4 markierte TODO_ARB-Stellen hinterlassen haben: deren Austausch gegen die neuen AppLocalizations-Getter in den UI-Screens)
docs/architecture/save_schema.md (Schema v10 um smartMonitor & characterId-MVP-Stand ergänzen)
docs/a11y.md (Landscape-Comic-UI + eBook-POV-Ausnahme dokumentieren)
docs/assets/ASSET_STATUS.md (Szenen-IDs auf S01–S10 gemäß SCENE_REGISTRY.md aktualisieren)
Out-of-Scope: lib/core/**, lib/app/my_app.dart, android/**, .github/**.
Optimaler Prompt für ChatGPT (GPT-G5):
Du bearbeitest Task GPT-G5 für GrowCrafter Academy gemäß docs/implementation/MVP-Implementierungsplan.md (§3, §5, §6.B). Lies zuerst: alle offenen TODO_ARB/Parameter-Hinweise aus GPT-G2, GPT-G3 und GPT-G4, lib/l10n/app_de.arb, lib/l10n/app_en.arb, docs/architecture/save_schema.md, docs/a11y.md, docs/assets/ASSET_STATUS.md und tool/forbidden_words.txt.
Aufgabe:
100 % ARB-Parität (lib/l10n/app_de.arb & app_en.arb):
Ergänze alle neuen Texte für GPT-G2–GPT-G4 (1-MVP-Charakter + Vorschau-Hinweis, Tap-to-Walk-Hinweise, Raum-/Tür-Labels für S03/S04/S09/S10, Zelt-Reißverschluss & Fingerprobe-Sprechblasen, GrowLink-Handy-Alarme & fehlender-Sensor-Hinweis, eBook-POV-Hochformat-Hinweis) als saubere DE- und EN-Keys mit exakt gleichen Platzhaltern.
Verdrahte evtl. verbliebene TODO_ARB/Fallback-Parameter aus GPT-G2–GPT-G4 auf AppLocalizations.of(context)!. Stelle sicher: 0 _t(...)-Aufrufe, 0 fehlende EN-Keys, 0 Wörter aus tool/forbidden_words.txt (auch nicht in ARB-Kommentaren).
Dokumentations-Sync: Aktualisiere docs/architecture/save_schema.md (v10 + smartMonitor), docs/a11y.md (Comic-Kontraste + Landscape/eBook-Orientierung) und docs/assets/ASSET_STATUS.md (SCENE_REGISTRY.md S01–S10).
Pflicht-Abschluss: Status von GPT-G5 in §4 auf GELIEFERT_REVIEW_OFFEN setzen + ausführliche Übergabezeile für AGY-G6 in §7 anhängen.

## 7. Aktueller Status & Übergabeprotokoll
Dieser Abschnitt enthält ausschließlich den aktuellen Arbeitsstand. Abgeschlossene Einzelmeldungen, alte CI-Läufe und historische Zwischenstände werden nicht fortgeschrieben; maßgeblich sind die Master-Status-Übersicht und der aktuelle Koordinationsstand in Abschnitt 8.

### Aktuelle offene Abnahmepunkte
- **Gameplay / AGY-G6:** Gesamtintegration ist erst nach Quality-Checks und APK-Build auf demselben aktuellen Commit-SHA technisch nachgewiesen. Danach Save-/S03-S04-/S10-Regressionen und Smartphone-QA.
- **Character Animation:** Der vollständige alternierende C01-Walkcycle fehlt weiterhin. Die codebasierte Ganzkörperbewegung ist nur ein Fallback; sechs finale Frames, Anker/Loop und Sichtprüfung sind offen.
- **Audio / W3.3:** SFX bleiben bis zur technischen QA und Nutzer-Hörfreigabe Review-Material. Keine alten Radio-/Musikarbeiten in den MVP-Scope ziehen.
- **World & Scenes:** S08 bleibt gesperrt, bis alle Manifest-Quellen vorhanden sind und Verarbeitung, QA sowie Veröffentlichung erfolgreich nachgewiesen sind. Die Stadtkarte MAP-01 bleibt getrennt und nicht release-blockierend.
- **TTS / TTS-01:** Pipeline und Hörproben laufen isoliert. Modellzugang und Lizenz müssen vor einer reproduzierbaren Generierung geklärt sein; keine Runtime-Promotion ohne technische QA und Nutzer-Hörfreigabe.

### Update-Regeln
- Nur Änderungen am tatsächlichen Status, an Ergebnissen, Blockern oder Entscheidungen dokumentieren. Keine täglichen Wiederholungen und keine reinen Zwischenmeldungen.
- Pro Workstream nur den neuesten belastbaren Stand in der Master-Status-Übersicht pflegen. Veraltete Run-IDs, erledigte Meldungen und überholte Diagnosen entfernen.
- Status nur anhand überprüfter Ergebnisse ändern. `ABGENOMMEN` setzt erfüllte Kriterien und erforderliche Nutzer-/Antigravity-Freigabe voraus; keine Selbstabnahme.
- Jede Übergabe nennt knapp: Task-ID, Status, Commit-SHA, relevante Test-/Workflow-Run-IDs, tatsächliches Ergebnis, Blocker und nächsten konkreten Schritt.
## 8. Zentrale Koordinationsprüfung & Strategie-Update (2026-12-18, 11:08 CET)
Geprüfter Code-Stand vor diesem Plan-Commit: ceb2bab8dae0b9d76ce5eb8ca01d371d27787186. Dieser Audit wurde anschließend als reiner Dokumentations-Commit f00fb63475e264ac0b989457b9ee73cd312a70e8 auf main gesichert; dieser ist der aktuelle HEAD. Die letzten Code-Änderungen vor dem Audit betreffen vor allem S08-Transfer-/Importer-Korrekturen und die TTS-/SFX-Workflows. Der Plan ist die verbindliche Statusquelle; ältere Einträge darunter sind Verlauf und werden durch diesen aktuellen Audit überschrieben, nicht rückwirkend gelöscht.
### 8.1 Aktueller belastbarer Stand
| Workstream | Status | Nachweis / Blocker | Nächster konkreter Schritt |
| --- | --- | --- | --- |
| 1 Character Animation | IN_ARBEIT | C01-Idle-/Reduced-Motion-Basis vorhanden; echter alternierender Walkcycle bleibt Abnahmekriterium. Vorhandene Konzepte/Fremdexports sind nicht automatisch Runtime-Frames. | Nur die sechs benötigten Walk-Frames aus der freigegebenen Referenz fertigstellen; Canvas, Fußanker, Loop, Links/Rechts und Reduced Motion prüfen; dann gezielter CI-Lauf. Rig-Teile nicht neu montieren. |
| 2 Audio Assets / SFX | IN_ARBEIT | SFX-Import-Run 50266935583 scheiterte beim Download: erwartetes ZIP war tatsächlich eine 28.783-Byte-HTML-Seite. Das ist kein erfolgreicher Asset-Import; das Pack wird nicht als Quelle vorausgesetzt. Runtime-Freigabe/Hörfreigabe bleibt aus. | Den fehlerhaften Download-Endpunkt nicht weiter blind wiederholen. Erst einen tatsächlich erreichbaren, lizenzrechtlich belastbaren Direktdownload verifizieren; danach Archivtyp, Größe, Lizenzdatei und Hash prüfen, erst dann Import. Parallel vorhandene geeignete CC0-Quellen weiter nutzen. |
| 3 World & Scenes | IN_ARBEIT | S08-Korrekturcommits sind auf main; Lauf 50272291458 auf HEAD ceb2bab erreichte Download, Dokumentimport, Manifestauflösung und Verarbeitungsplan, scheiterte aber in PROCESS_IMAGES; QA/Veröffentlichung wurden übersprungen. Der zugehörige Asset-Tool-Testlauf 50272291623 ist grün. Damit ist S08 noch nicht importiert/veröffentlicht. | Den konkreten Fehler aus build/process_images.log bzw. den QA-Artefakten auslesen und genau diesen Verarbeitungsschritt korrigieren. Keine weitere Transfer-Änderung, solange der Fehler nach dem Transfer liegt. Danach einen einzelnen gezielten S08-Lauf mit expliziter Szenenauswahl; Erfolg erst bei QA + Veröffentlichung melden. |
| 4 Gameplay & Integration | IN_ARBEIT | WorldStage-/HUD-/Smart-Monitor-/S10-Verdrahtung ist implementiert dokumentiert. Quality-Run 50272209709 ist grün auf e4a905d, aber nicht auf dem aktuellen HEAD ceb2bab; kein passender APK-Nachweis auf exakt demselben SHA. | Zuerst Character-/S08-/Audio-Änderungen integrieren und einfrieren; dann vollständigen Quality-Lauf und APK-Build auf demselben SHA. Erst danach die offenen Save-/S03-S04-Integrationstests und Smartphone-QA. |
| 5 TTS / Voice Pipeline | IN_ARBEIT, Modellzugang blockiert | Smoke-Test 50265093871 lief erfolgreich, belegt aber nur Workflow-Scheduling. Die eigentliche Hörprobengenerierung 50265203687 scheiterte mit Hugging Face 403 GatedRepoError: SebastianBodza/Kartoffelbox-v0.1 ist für den verwendeten Token nicht freigeschaltet. Es wurden keine Hörproben erzeugt. | Keine weiteren identischen Retries. Zuerst Modellzugang/Tokenberechtigung und Lizenzbedingungen klären. Nur wenn rechtlich und technisch verifiziert, gezielter erneuter Einzeltest. Alternativen erst nach vollständiger Prüfung von Modell, Lizenz, Gewichtszugriff, Runtime, Hardwarebedarf und reproduzierbarem Output vorschlagen. |

### 8.2 CI-/Release-Gate
Der geprüfte Code-HEAD ist ceb2bab8dae0b9d76ce5eb8ca01d371d27787186; aktueller main-HEAD nach dem Plan-Update ist f00fb63475e264ac0b989457b9ee73cd312a70e8 (nur Dokumentation).
DEV · Asset Tool Tests 50272291623 ist auf diesem HEAD erfolgreich.
DEV · Quality Checks 50272209709 ist erfolgreich, aber auf dem Vorgänger e4a905d43c5d8457cb1eebabe2c092b4506410e2; nicht als Nachweis für den aktuellen HEAD werten.
ASSETS · Process One Scene 50272291458 ist auf aktuellem HEAD fehlgeschlagen.
Der TTS-Smoke-Test ist kein Nachweis für generierte Audioausgabe; die echte Generierung ist wegen 403 fehlgeschlagen.
Kein Smartphone-Test und keine Release-Freigabe, bis Quality und APK auf exakt demselben aktuellen integrierten SHA erfolgreich sind und die jeweiligen Nutzer-Sicht-/Hörfreigaben vorliegen.
### 8.3 Überarbeitete Arbeitsstrategie
Fünf Fach-Chats, ein Koordinations-Chat. Jeder Fach-Chat besitzt nur seine klar abgegrenzten Dateien/Assets und liefert Status, Commit-SHA, Test-/Workflow-Run-IDs, konkrete Blocker und nächsten Schritt. Dieser Chat konsolidiert den Master-Plan und löst Scope-Konflikte.
Keine konkurrierenden Änderungen an gemeinsamen Dateien. docs/implementation/MVP-Implementierungsplan.md wird zentral koordiniert. Fach-Chats melden Statusänderungen als Update-Block; parallele Plan-Edits nur nach vorheriger Abstimmung.
Fehlerursache vor erneutem Lauf. Fehlgeschlagene Pipeline nicht mit identischen Parametern wiederholen. Zuerst den fehlgeschlagenen Job, Step, Log und das konkrete Artefakt auswerten. Danach genau eine gezielte Korrektur und ein isolierter Test.
Technische Gates getrennt halten: Quelle/Lizenz → Download/Integrität → Import/Verarbeitung → technische QA → Runtime-Integration → Nutzer-Sicht-/Hörfreigabe. Ein früheres Gate ersetzt kein späteres.
CI sparsam und aussagekräftig: Kleine, abgeschlossene Änderungspakete; lokale Formatter-/Unit-Checks vor Push; keine Push-Schleifen, die Quality-Läufe gegenseitig abbrechen. Quality und APK am Ende auf demselben SHA ausführen.
TTS parallel, aber isoliert. Hörproben und Emotionstags sind ein eigenständiges Entwicklungsziel. Keine Abhängigkeit für SFX- oder Gameplay-Fortschritt; keine Integration ins Spiel vor erfolgreicher Zugangs-, Lizenz-, Qualitäts- und Nutzerprüfung.
MVP zuerst, Dekoration später. Priorität bleibt: Gameplay-Kern und Stabilität → C01-Walkcycle → S08-/MVP-Szenen-Import → P0-SFX → TTS-Freigabe/Integration → E2E/Performance → Store/Beta. MAP-01 und dekorative Ambience dürfen den Kernloop nicht blockieren, sofern sie nicht als MVP-Abnahmekriterium festgelegt sind.
### 8.4 Zentrale Koordinationsentscheidung
Die bisherigen fünf ChatGPT-Pakete der Welle G sind Implementierungspakete und nicht mit den fünf laufenden Fach-Workstreams gleichzusetzen. Die Workstream-Aufteilung lautet verbindlich: Character Animation / Audio Assets / World & Scenes / Gameplay & Integration / TTS. Der aktuelle TTS-Chat wird als fünfter Workstream geführt. W3.3 bleibt der zentrale SFX-Task; TTS erhält TTS-01 als Arbeitskennung, ohne neue Verwaltungsdatei oder separate Statusverwaltung.
### 8.5 Korrektur und Priorisierung (2026-12-18)
Korrektur S08: Run 50272291458 (Nr. 117) scheiterte in process_images: --keying-pipeline bekam bei push-Events einen leeren Wert (inputs.keying_pipeline ohne Default). Es ist ein Konfigurationsfehler im Workflow, nicht in den Bildern oder im Drive-Transfer. Korrektur: Default 'two-pass' auch in process_images und im Summary-Schritt. tool/assets/test_one_scene_workflow.py (Commit eb9eb32) sichert das ab. Der Workflow-Commit steht noch aus, weil der GitHub-Connector keine workflows-Berechtigung hat (Nutzeraktion, WARTET_AUF_NUTZER). S08 bleibt nicht importiert und nicht veröffentlicht, bis ein neuer Run Verarbeitung, QA und Veröffentlichung belegt.
Prioritäten
P0: WS4 Save-/S03-S04-/S10-Regressionstests, danach Quality und APK auf demselben SHA; WS1 C01-Walkcycle (6 Frames); WS2 P0-SFX nur für im Code verdrahtete Cues.
P1: WS3 S08 (nicht im WorldStage-Hauptflow), WS5 TTS (isoliert, nicht release-blockierend).
P2 / Post-MVP: Musik, Radio, MAP-01, dekorative Ambience.
Parallelität: Alle fünf Workstreams laufen unabhängig. Einzige echte Abhängigkeit: Smartphone-Test setzt Quality und APK auf demselben SHA voraus.
Wartet auf Nutzer: Workflow-Edit, Hörfreigaben, Hugging-Face-Modellzugang, Sichtfreigabe Walkcycle.
