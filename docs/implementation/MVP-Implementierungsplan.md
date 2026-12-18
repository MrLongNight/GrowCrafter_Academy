# MVP-Implementierungsplan (v3 – Großes Datenmodell, Game-First 2D-Comic-Umbau & Multi-AI-Workflow)

**Stand:** 18.12.2026 · **Status:** Verbindlicher MVP-Arbeitsplan (v3; aktualisiert nach Live-Audit 11:08 CET, fünf Fach-Workstreams plus zentrale Koordination)  
**MVP-Ziel (Release 1.0):** Ein begehbarer 2D-Adult-Comic-Life-Sim im 16:9-Querformat: MVP-Kerntracks (`T1`, `T8`, `T9` aus `skill_tree.json`) abschließbar, ein vollständiger Indoor-Grow (Keimung bis Curing) direkt an Zelt/Pflanze inkl. Vollbild-`S01_growshop` und `S02_seedshop` (Saatgut) spielbar, hardwareabhängige Smart-Controller-Alarme, KCanG-Entsorgung in `S10_entsorgung`, Speichern/Laden/Offline.

---

## 1. Verbindliche Architektur- & Prozessentscheidungen (Stand 16.12.2026)

| Thema | Verbindliche Festlegung |
|---|---|
| **Datenmodell (exklusiv)** | Es wird **ausschließlich das große Datenmodell** genutzt: `game_assets/runtime/data/skill_tree.json` (`1.1.0`), `game_assets/runtime/data/growshop_catalog.json` (`1.0.0`, `S01_growshop`) und `game_assets/runtime/data/seedshop_catalog.json` (`1.1.0`, `S02_seedshop`). Die alten MVP-Altdateien (`catalog.json`, `course_unlock_map.json`, altes `strains.json`) sind abgelöst. |
| **MVP-Zuschnitt (v1.0)** | Aktiv im MVP sind die als `is_mvp_core: true` markierten Kerntracks **T1** (Erde & Indoor), **T8** (Genetik, Samen & Stecklinge) und **T9** (Ernte, Trocknung & Curing) sowie **`S01_growshop`** und **`S02_seedshop`** (nur Saatgut; die 15 Klone bleiben gemäß `DMI-ADR-05` bis F1 + Legal-Review deaktiviert). Tracks `T2–T7` und die 8 Seminare (`SEM_01–SEM_08`) bleiben im Schema vorbereitet für v1.1+. |
| **Visual- & Audio-MVP** | Kanonische IDs gemäß `docs/assets/SCENE_REGISTRY.md`: **`S01_growshop`**, **`S02_seedshop`**, **`S03_wohnzimmer`**, **`S04_schlafzimmer_growzelt`**, **`S09_job_lager`**, **`S10_entsorgung`** + Pflanzenkörper-Sprites + 1 MVP-Charakter + P0-Interaktions-SFX. Übrige Szenen (`S05–S08`) folgen in v1.1. |
| **Game-First 2D-Spielwelt (Welle G)** | Begehbare 16:9-Szenen mit **Tap-to-Walk (Point-&-Click)** statt Material-3-Statistik-Dashboard als Hauptscreen. **1 fester MVP-Charakter** (Datenmodell `characterId` für spätere Auswahl vorbereitet). Wer wissen will, wie es den Pflanzen geht, muss ins Spiel und ans Growzelt gehen – sofern kein Funksensor/Controller verbaut ist. |
| **Ausrichtung (`D-023`-Präzisierung)** | App startet und läuft durchgehend im **16:9-Querformat + Vollbild**, **außer** in der schriftlichen **eBook-POV** (`AcademyScreen`-Lesemodus): nur dort wird Hochformat/Drehen erlaubt und beim Verlassen sofort wieder auf Querformat gesperrt. |
| **Hardware-abhängige Smart-Controller-Alarme** | **Kein Fernwissen ohne Hardware:** Ohne Funksensor/Controller keine Fern-Pflanzenwerte und keine Klima-/Pflanzen-Pushs (`met_t1_01`/`met_t1_02` nur lokal im geöffneten Zelt ablesbar). Produktabhängige Erweiterung: `met_t1_03` (Temp/rH-Funk + Alarme), `sem01_01`/`sem01_02` (+ VPD/Lüfter/Licht), `met_t2_04`/`met_t3_02`/`sem01_03`/`sem06_03`/`ha_t3_02` (+ Substratfeuchte, pH/EC, Blatt-Temp, CO₂/Strom). Im In-Game-Handy („GrowLink“) wählt und konfiguriert der Spieler Kanäle, Min/Max-Schwellwerte und Ruhezeiten individuell (optionaler manueller Wecker bleibt). |
| **2D-Adult-Comic-/Cartoon-UI überall** | Einheitliches Comic-Designsystem (`lib/ui/comic/`) gemäß `docs/assets/ASSET_SPEC.md` (`#3B2A20` Tusche-Outlines, harte Cel-Schatten, warmes Papier-Beige `#F2D9B3`/`#FFF5E1`, Holz `#B67B4B`, Grün `#5FAE4B`, WCAG AA) vom Hauptmenü über Age-Gate/Einstellungen bis zu Tablet, Handy, Shop und Notizbuch. |
| **Content- & Bild-Quelle** | **Gemini** liefert sämtliche Kursinhalte, Fragenpools sowie sämtliche neuen Bild-Assets (Import via GitHub Action `ASSETS · Process One Scene`). **Game Asset Studio / NebulaCafe ist abgekündigt**; Altbestände unter `game_assets/archive/old_assets/` bleiben ungenutzt. |
| **Lokale Vorab-Checks** | **Antigravity** führt `dart format`, `flutter analyze --no-fatal-infos`, `flutter test --coverage`, `tool/check_coverage.py`, `tool/check.dart`, Audio-SHA-256-Check und Python-Tests **lokal in der VM vor jedem Push** aus (`D-014`-Update). GitHub Actions auf `main` bleibt verbindlicher End- & APK-Nachweis. |
| **Git-Workflow** | Weiterhin direkt auf `main`, kleine logische Commits nach Schema `[<Welle/Akteur>] <TaskID>: <kurz was>` (z. B. `[W0] W0.2: CI requirements fixen`, `[GPT] GPT-G1: Smart-Controller-Engine`). |

---

## 2. Status Quo & Kritische Altlasten (Audit-Stand Commit `33bf610`, behoben in W0/W1)

**Bereits stabil vorhanden:** Core-Fundament (`lib/core/`, ≥ 90 % Coverage), `SimClock`/`SeededRng`, atomares `SaveRepository` (Schema v9), Offline-Catch-up im Isolate, Klimamodell, Pflanzenphysiologie, Diagnose, Ernte/Trocknung/Curing, CanG-Besitzlogik, Wallet/Ledger, `AcademySkillTree`/`ProductCatalog`/`GrowshopService`/`SeedshopService`, `AudioService`, `ReminderController`, WCAG-AA-Audit-Fundament sowie 422 importierte `S01_growshop`- & `S02_seedshop`-WebP-Assets.

**Kritische Alt-Defekte B1–B10:** In Welle `W0`, `W1` und `W2.2` vollständig behoben (`W0.3`, `W1.1–W1.4`, `W2.2 = ABGENOMMEN`). Offener Architektur-Befund aus dem Handy-Praxistest (16.12.2026) → wird durch **Welle G (`GPT-G1`–`GPT-G5` + `AGY-G6`)** behoben: die bisherige Material-3-Statistik-Oberfläche (`AcademyShellScreen`, `HomeScreen`, `GrowRoomScreen`-Overlay) muss einer begehbaren 2D-Comic-Spielwelt weichen.

---

## 3. Rollenabgrenzung & Kontingent-schonende Orchestrierung

| Akteur | Exklusive Verantwortung | Tabu / Out-of-Scope |
|---|---|---|
| **Antigravity (Review, Endintegration & CI)** | Architektur-Plan, gebündeltes Code-Review & `MyApp`-Endintegration (`AGY-G6`), komplexe Core-/Simulations-Freigabe, lokale Quality-Gates und GitHub-Actions-Quality-/APK-Nachweis auf identischem HEAD. | Keine Vorab-Implementierung ausgelagerter Pakete; keine erfundenen Kurstexte/Bilder/Audio-Freigaben (`_OK`). |
| **ChatGPT (Extern, `GPT-01`–`GPT-06` & Welle G `GPT-G1`–`GPT-G5`)** | Daten-Mappings, `brand_registry.json`, DE→EN-Übersetzungen, Doku-Sync, Store-/Beta-Texte **sowie in Welle G die abgegrenzten Code-/UI-/Test-Pakete `GPT-G1` bis `GPT-G5` streng innerhalb der jeweils zugewiesenen Dateipfade** + **Status-Updates in dieser Datei**. | **Keine** Dateien außerhalb des eigenen Task-Scopes anfassen; `lib/core/` strikt reines Dart (kein `flutter`, `flame`, `dart:io`, `dart:ui`, `Random()`); keine `_t()`-Aufrufe; keine Wörter aus `tool/forbidden_words.txt` (inkl. `420`); **keine** deutschen Kurstexte/Fragenpools/Bild-Assets; keine Audio-Freigaben (`*_OK`); niemals selbst `ABGENOMMEN` setzen. |
| **Gemini (Extern)** | Fachliche Kursinhalte (DE), Fragenpools (DE) sowie neue 2D-Bild-Assets; Import via geprüfte Asset-Pipeline. | Kein Dart-Code, keine CI-Änderungen. |
| **TTS-Fachchat (Workstream 5)** | Kartoffelbox-/Chatterbox-Pipeline, Modell-/Lizenz-/Zugangsprüfung, reproduzierbare Hörproben, Ausdrucks-/Emotionsvarianten, technische Audio-QA und Übergabepaket. | Keine SFX-Freigabe, keine Runtime-Promotion, keine kostenpflichtige Generierung ohne ausdrückliche Freigabe; keine ungeprüften Modell- oder Download-Alternativen. |
| **Projektverantwortlicher (Nutzer)** | Freigabe von Entscheidungen, Fakten-Review (`approved`), Sicht-/Hörprüfung (`*_OK`), App-Test am Smartphone & Closed-Beta-Steuerung. | – |

### Antigravity Subagenten- & Kontingent-Spar-Strategie
1. **Klare Auslagerung in Welle G:** Die 5 disjunkten Pakete `GPT-G1`–`GPT-G5` besitzen strikt getrennte Datei-Ownership und exakte Verträge, sodass ChatGPT (`GPT-G1` & `GPT-G2` parallel, danach `GPT-G3`, `GPT-G4`, `GPT-G5`) die Hauptlast der Neuimplementierung übernimmt.
2. **Gebündelte Endabnahme (`AGY-G6`):** Antigravity prüft die gelieferten Pakete, führt die Endverdrahtung in `MyApp` und Tests aus, lässt das komplette lokale Gate (`analyze`, `test`, `coverage`, `check.dart`, A11y) genau einmal durchlaufen und verifiziert die fertige APK in GitHub Actions.

---

## 4. Arbeitsplan nach Wellen (W0–W5 & Game-First-Welle G)

### Master-Status-Übersicht (von Antigravity & ChatGPT aktuell zu halten)

| Task-ID | Welle | Akteur | Thema | Status | Zuletzt aktualisiert |
|---|---|---|---|---|---|
| `TTS-01` | W3 (parallel, isoliert) | TTS-Fachchat | Kartoffelbox-/Chatterbox-Pipeline, Emotions-/Ausdruckstags, reproduzierbare Hörproben und Modellzugangsprüfung | `IN_ARBEIT` | 2026-12-18 |
| `W3.3` | W3 | AGY + ChatGPT | MVP-P0-SFX: kompakte Hörprobe; deterministische Foley-Synthese, RMS-basiertes One-Shot-Gain-Staging (-22 dBFS Ziel, max. +18 dB, -3 dBFS Peak-Ceiling) und CI-Regressionstests für Generator + Audio-Prozessor | `IN_ARBEIT` | 2026-12-18 |
| `W0.1` | W0 | Nutzer + AGY | `DMI-ADR-01..06` in `DECISIONS.md` festschreiben + `D-014` (lokale Checks) & `D-042` (Gemini-only Assets) aktualisieren | `ABGENOMMEN` | 2026-12-15 |
| `W0.2` | W0 | AGY (`flash`) | CI reparieren (`requirements.txt`, `test_sync_scene_direct.py`, `game_assets/runtime/data/**`-Trigger) + VM-SDK auf 3.50.3 aktualisiert | `ABGENOMMEN` | 2026-12-15 |
| `W0.3` | W0 | AGY (Core) | Core-Bugs B2 (Equipment-Alias) + B4 (`JobDef`/Offset-Wiring in `MyApp`) + B5 (`pubspec.yaml`) + B7 (Locale-Save) + B8 (`GrowRoomGame` nicht in `build()`) fixen | `ABGENOMMEN` | 2026-12-15 |
| `W0.4` | W0 | AGY (`flash`) | Manuelle QA-Workflows ausführen: 200-Seed-Balancing (`dev-qa-simulation-balance.yml` → `docs/balance_report.md` ✅) & API-30/35-Backup-Restore (API-30-Emulator-Boot-Race in CI offen) | `IN_ARBEIT` | 2026-12-16 |
| `GPT-01` | W0/W1 | **ChatGPT** | `growshop_equipment_mapping.json` (148 Produkte → Slots/Verbrauch) + `starter_setup.json` (`DMI-ADR-04/06`) | `ABGENOMMEN` | 2026-12-16 |
| `GPT-02` | W0/W1 | **ChatGPT** | `seedshop_strain_mapping.json` (34 Angebote → `StrainDef`, 15 Klone + 2 reguläre Samen gesperrt) + `brand_registry.json` (`COMPLIANCE §4`) | `ABGENOMMEN` | 2026-12-16 |
| `W1.1` | W1 | AGY (Core) | **DMI-Runtime-Kern:** Neuer `AcademyProgressService` + `UnlockService` (`unlock_any_of` OR-Semantik, Save-Schema v9) + `GrowshopService` & `SeedshopService` (Klone gesperrt, `price_coins`) + B1-Fix; Alt-Kataloge abgelöst | `ABGENOMMEN` | 2026-12-16 |
| `W1.2` | W1 | AGY (UI) | **Shop- & Grow-Room-Loop (B3):** `S01_growshop`- (`DmiGrowshopScreen`) & `S02_seedshop`-Screens (`SeedshopScreen`) auf neuem Datenmodell, Multi-Pot-Equip (3 Töpfe), `plantSeed`- & `removeDeadPlant`-UI, `JournalScreen` aktiviert | `ABGENOMMEN` | 2026-12-16 |
| `W1.3` | W1 | AGY (UI) | **Academy-Navigation, eBook-Reader (M8.4) & Prüfungs-UI (M8.5):** Track (`T1/T8/T9`) → Stage → Unit Navigation, eBook-Reader & `ExamEngine`-Prüfungs-UI gegen `skill_tree.json` | `ABGENOMMEN` | 2026-12-16 |
| `W1.4` | W1 | AGY (`flash`) | **M8.10 Restpunkte, M10.2 Debug-Menü & M10.3 Backup-UI:** Save Export/Import, Log-Export, App-Version, Debug-Menü (`isDebugBuild`) | `ABGENOMMEN` | 2026-12-16 |
| `W2.1` | W2 | Gemini + Nutzer + AGY | **Gemini-Content-Import (DE):** Kurse inhaltlich fertig; aktuell Erstellung von eBook-PDFs, Podcast-Audio & WeedTube-Videos, anschließend Einbindung in die App + Fakten-Freigabe (`approved`) | `IN_ARBEIT` | 2026-12-16 |
| `W2.2` | W2 | AGY (`flash`) | **l10n-Bereinigung (B9):** Alle 314 `_t()`-Aufrufe in `lib/ui/` mit 100 % DE/EN-Parität nach `app_de.arb`/`app_en.arb` migriert & `tool/check.dart` gegen `_t()` geschärft | `ABGENOMMEN` | 2026-12-16 |
| `GPT-03` | W2 | **ChatGPT** | **DE→EN-Übersetzung:** EN-Übersetzung der freigegebenen Gemini-Kursteile & Fragenpools | `OFFEN` | 2026-12-16 |
| `GPT-04` | W2 | **ChatGPT** | **Dokumentations-Sync:** Rechtsstand 2026-12-10 vereinheitlicht, aktiver Gemini-MVP-Asset-Tracker, Save-Schema v9 und Balance-Report-Verweise synchronisiert | `ABGENOMMEN` | 2026-12-16 |
| `BRAND-01` | W0 | **ChatGPT** | Original-SVGs integrieren: Android Launcher-App-Icon als VectorDrawable, offizielles Academy-Logo in Intro und Hauptmenü | `ABGENOMMEN` | 2026-12-16 |
| `W3.1` | W3 | Gemini + Nutzer | **Gemini-Asset-Import (MVP-Szenen):** `S01_growshop` ✅ (298 `*_OK.webp`) & `S02_seedshop` ✅ (124 `*_OK.webp`) in `game_assets/runtime/manifest.json` (422 gesamt); `GEM-01` Produktsheet-Prompt ✅ in `docs/assets/GEMINI_GROWSHOP_PRODUCT_SHEETS_PROMPT.md`; `S01`–`S04` mit 805 freigegebenen `_OK.webp`-Assets in `game_assets/scenes/` integriert; Runtime-Sync nach `game_assets/runtime/` ist ein separater Schritt; `S09_job_lager`, `S10_entsorgung` und Pflanzenkörper offen; C01 ist mit 81 modularen Rig-Frames plus einem vollständigen Front-Referenzsprite in Runtime integriert | `IN_ARBEIT` | 2026-12-16 |
| `W3.2` | W3 | AGY (Flame) | **M9.1–M9.6 Szenen-Basis:** `AssetRegistry` (`manifest.json`), `SceneViewport`, `GrowshopSceneStage` (`S01_growshop`) & `SeedshopSceneStage` (`S02_seedshop`) live ✅; Weiterentwicklung als Vollbild-Tap-to-Walk in `GPT-G3`/`GPT-G4` | `IN_ARBEIT` | 2026-12-16 |
| `W4.1` | W4 | AGY (`flash`) | **M10.1 Erinnerungs-Basis:** Opt-in-Erinnerungen mit `flutter_local_notifications`, Manifest/Desugaring, Permissions-on-Action & Tests ✅ (wird durch `GPT-G1`/`GPT-G4` auf Smart-Controller-Alarme erweitert) | `ABGENOMMEN` | 2026-12-16 |
| `W4.2` | W4 | AGY (`flutter_a11y_agent`) | **M8.11 Barrierefreiheit (Basis):** WCAG-AA-Kontraste in `AcademyTheme`, Farbenblind-Check, ≥ 48 dp Hotspots, `a11y_audit_test.dart` (1,3× / 640×360) ✅ & `docs/a11y.md` (Geräte-TalkBack-Lauf offen) | `IN_ARBEIT` | 2026-12-16 |
| **`G0`** | **G** | **AGY** | **Game-First 2D-Comic-Plan (`v3`) verankert**, `GEM-01`/`W3.3`/`W4.1`/`W4.2` geprüft auf `main` gesichert & Wave-G-Pakete (`GPT-G1`–`GPT-G5`) ausgearbeitet | `ABGENOMMEN` | 2026-12-16 |
| **`GPT-G1`** | **G** | **ChatGPT** | **Smart-Controller-Matrix & Alarm-Engine:** `game_assets/runtime/data/smart_monitor_capabilities.json`, Pure-Dart Alarm- & Konfig-Engine (`lib/core/automation/`), Save-Migration v10 + Unit-Tests (91,3–99,3 % Coverage) | `ABGENOMMEN` | 2026-12-17 |
| **`GPT-G2`** | **G** | **ChatGPT** | **Orientierung & 2D-Comic-UI-Kit:** `AppOrientationController` (16:9-Landscape + eBook-POV-Ausnahme), `lib/ui/comic/`-Komponenten nach `ASSET_SPEC.md`, `ComicTheme`, Menü/Onboarding & 1-MVP-Charakter-Screen | `ABGENOMMEN` | 2026-12-17 |
| **`GPT-G3`** | **G** | **ChatGPT** | **Begehbare 2D-Spielwelt (Tap-to-Walk):** Szenen-ID-Sync (`SCENE_REGISTRY.md`), Tap-to-Walk-Charakter-Engine & Vollbild-`WorldStageScreen` (`S03`, `S01` 298 Assets, `S02` 124 Assets, `S09`, `S10`, Comic-HUD ohne Fernwerte) | `ABGENOMMEN` | 2026-12-17 |
| **`GPT-G4`** | **G** | **ChatGPT** | **Interaktives Schlafzimmer/Zelt & „GrowLink“-Handy:** `S04_schlafzimmer_growzelt` (Schlafzimmer-Fallback, animierter Lauf, Reißverschluss, 5 Zonen, Pflanzen-/Geräteaktionen) + GrowLink-Konfiguration & Opt-in-Notification-API + eBook-POV/Comic-UI | `ABGENOMMEN` | 2026-12-17 |
| **`GPT-G5`** | **G** | **ChatGPT** | **Comic-Texte, ARB-Parität & Doku-Sync:** Alle DE/EN-ARB-Keys (505/505 Parität, `gen-l10n` generiert, 0 `_t()`), Comic-Sprechblasen-Dialoge, eBook-POV-Texte & Sync von `save_schema.md` (v10) / `docs/a11y.md` | `ABGENOMMEN` | 2026-12-17 |
| **`C01-VISUAL`** | **G** | **ChatGPT** | **C01-Referenzdarstellung:** vollständiger transparenter Front-Sprite aus Nutzer-Vorlage; ersetzt die fehleranfällige freie Montage der 81 Rig-Einzelteile in Onboarding und Tap-to-Walk | `GELIEFERT_REVIEW_OFFEN` | 2026-12-17 |
| **`C01-ANIM`** | **G** | **ChatGPT** | **Animierte Charakterauswahl:** C01 spielt im Auswahlbildschirm automatisch eine wiederholbare Idle-Animation (Atmung, Gewichtsverlagerung und dezentes Schwingen) auf dem vollständigen Front-Sprite; modulare Rig-Frames bleiben bis zur verifizierten Gelenk-Ausrichtung unangetastet | `GELIEFERT_CI_OFFEN` | 2026-12-17 |
| **`ANIM-A0-WALK`** | **G** | **AGY + ChatGPT + Nutzer-QA** | **Modulares C01-Cutout-Rig:** freigegebene Einzelteile werden in `C01CharacterSprite` zu Kopf/Gesicht, Torso/Becken, Armen/Unterarmen/Händen sowie Beinen/Schuhen zusammengesetzt. Dieselbe Rig-Komponente animiert Idle in der Charakterauswahl und gegenphasige Arm-/Beinbewegung im Walker. Geometrie/Pivots und Sichtprüfung sind noch zu kalibrieren; keine Freigabe als finaler Walkcycle. | `IN_ARBEIT` | 2026-12-18 |
| **`ANIM-A1-GROW`** | **G** | **AGY + Gemini** | **Pflanzen-/Gerätefeedback:** diskrete Wachstumsphasen, Wind nur bei aktiver Umluft, LED off/on und drehzahlabhängiger Rotor; Runtime-Freigabe je Asset | `IN_ARBEIT` | 2026-12-17 |
| **`ANIM-A2-AMBIENCE`** | **W3** | **Gemini + AGY** | **Ausgewählte Szenen-Micro-Loops:** nur freigegebene Katze/Dampf/Vogel/Umgebungs-Overlays; Tween vor Bildsequenz; Reduced-Motion- und Loop-QA | `IN_ARBEIT` | 2026-12-17 |
| **`MAP-01`** | **G** | **AGY + Gemini + Nutzer-QA** | **Interaktive Stadtkarte:** separater 16:9-Navigationsscreen über der bestehenden WorldStage-Spielwelt. Master + vier LOD-Quadranten und sechs Overlay-Bilder laut Nutzer vorhanden/generiert. Overlay-Sandwich festgelegt (Y-sortierte l2_dynamic, pixelgenaue l3_occlusion, Vögel/Wolkenschatten darüber, l4-Nacht/Regen mit screen). Manifest-Template und Import-Summary angelegt. Bestehende Action `ASSETS · Process One Scene` um isolierten `city_map`-Job erweitert; `tool/assets/import_city_map.py` validiert elf Assets, erzeugt Runtime-Varianten und SHA-256-Bericht; Tests ergänzt. Drive-Lauf/echte Quelldaten und visuelle Freigabe stehen noch aus. | `IN_ARBEIT` | 2026-12-18 |
| **`AGY-G6`** | **G** | **AGY (Review/QA)** | **Gebündeltes Review & `MyApp`-Endintegration:** Teil 1 (Review, Compile-/l10n-/Format-/A11y-/Test-Absicherung aller `GPT-G1`–`GPT-G5`-Module, 491/491 Tests & 93,7 % Core-Coverage) ✅; Teil 2 (WorldStage als Hauptscreen, Landscape-Startlock, Smart-Monitor-/Reminder-Verdrahtung und S03/S04-Runtime-Sync) umgesetzt; Teil 3 (S10-Entsorgungshotspot aus gespeichertem Trockengewicht `stored`/`completed` gegen KCanG-50-g-Grenze aktiviert; aktive Drying-/Curing-Batches ausgeschlossen; Core- und UI-Regressionstests ergänzt) implementiert; Teil 4 (Backpack öffnet bestehende Inventar-Ansicht des großen Growshop-Datenmodells; GrowLink öffnet direkt die bestehende GrowLink-Phone-Sheet-UI; Navigationstest ergänzt) implementiert; Quality-CI/APK für den Gesamtstand ausstehend | `IN_ARBEIT` | 2026-12-18 |
| `W4.3` | W4 | AGY (QA) | **M11.1 E2E-Tests & M11.2 Performance:** 2 Android-Emulator-Integrationstests (Erfolg + Tod), 30-Tage-Catch-up & Frame-Timing in `docs/quality/perf.md` | `OFFEN` | 2026-12-15 |
| `GPT-05` | W4/W5 | **ChatGPT** | **Store-Listing, Compliance-Texte & Beta-Plan (`M11.3`/`M11.4`):** `docs/beta_plan.md`, Store-Texte DE/EN, Data-Safety-/IARC-Entwurf, Impressum-/Datenschutz-Rohfassung | `OFFEN` | 2026-12-15 |
| `W5.1` | W5 | Nutzer + AGY | **M11.4 Compliance & Release-Signing:** Finale Rechts-URLs einbinden, Release-Keystore in CI, `docs/compliance_report.md`, `kEnableIllegalPath = false`, Play Closed Beta (20 Tester) | `OFFEN` | 2026-12-15 |
| `GPT-06` | Post-MVP | **ChatGPT** | **Vorbereitung v1.1:** Struktur-Entwurf der 24 fehlenden Seminar-Units (`SEM_01–SEM_08`) + CC0-Audio-Lizenz-Tabelle in `docs/legal/licenses.md` | `OFFEN` | 2026-12-15 |

### Kompakter Detail-Überblick je Welle
- **Welle W0–W2 (abgeschlossen / Content in Arbeit):** Datenmodell, Runtime-Kerne, 314 ARB-Keys, Audio-/Notification-Fundament und A11y-Basis stehen und bleiben unverändert nutzbar.
- **Welle G (Game-First 2D-Comic-Umbau, jetzt priorisiert vor `W4.3`/Beta):** Verwandelt die Material-3-Oberfläche in eine durchgängige **2D-Adult-Comic-Spielwelt**: **immer 16:9-Landscape** (nur eBook-POV darf drehen), **Tap-to-Walk** mit 1 MVP-Charakter, direktes Arbeiten am offenen Growzelt (`S04_schlafzimmer_growzelt`), Vollbild-`S01`/`S02` und **produktabhängig konfigurierbare Smart-Controller-Alarme** statt pauschaler Fern-Statistik. Zur Kontingent-Schonung an **`GPT-G1`–`GPT-G5`** ausgelagert, gebündelt abgenommen in **`AGY-G6`**.
- **Welle W3–W5 (parallel / danach):** Gemini-Assets (`GEM-01` 10er-Batches, restliche Szenen, Pflanzen/Charakter), Audio-Hörfreigabe, E2E/Perf (`W4.3`), Store-/Beta-Texte (`GPT-05`) & Closed Beta (`W5.1`).

### 4.1 Verbindlicher MVP-Animationsplan (konsolidiert, Stand 2026-12-17)

**Ziel:** Die Spielwelt wirkt lebendig und die Spielfigur ist beim Bewegen als animierter Charakter erkennbar. Animationen werden nach sichtbarem Gameplay-Nutzen priorisiert. Keine Vollanimationen oder neuen Frame-Serien ohne konkrete Spielaktion.

**Technische Bestandsaufnahme (Ist-Zustand):**
- C01 wird in Charakterauswahl und WorldStage als vollständiger transparenter Front-Sprite gerendert. Die Charakterauswahl besitzt bereits eine codebasierte Idle-Bewegung (Atmung/kleine Gewichtsverlagerung, 2,8-s-Loop); das ist keine Frame-Sequenz.
- Tap-to-Walk interpoliert die Position. Der C01-Renderer erhält währenddessen eine phasengesteuerte Zwischenbewegung (Schrittimpuls, seitliche Gewichtsverlagerung, minimale Neigung und vertikale Kompression). Sie bewegt weiterhin den vollständigen Einzel-Sprite; getrennte Arm-/Beinposen und ein alternierender Laufzyklus sind **noch nicht vorhanden**.
- Die 81 modularen C01-Rig-Assets und der Rig-Blueprint sind vorhanden, aber die Gelenk-/Perspektiven-Kalibrierung ist nicht abgenommen. Sie sind kein Produktionszwang für den MVP und dürfen nicht ungeprüft zusammengesetzt werden.
- S02 besitzt bereits codegesteuerte Frame-Wechsel für Ventilator, Katze und Mutterpflanzen-Wind. Die Szene berücksichtigt Reduced Motion. Die tatsächliche Laufzeitverfügbarkeit muss je Frame anhand Runtime-Manifest und Dateipfad geprüft werden.
- Pflanzenwachstumsstufen und Schadbilder sind Zustands-Sprites, keine kontinuierliche Animation. Szenen-Overlays mit Status `draft` oder ohne visuelle Loop-QA bleiben außerhalb des Runtime-Builds.

| Prio / Task | MVP-Verhalten | Umsetzung | Abnahmekriterium | Status |
|---|---|---|---|---|
| **A0 – C01 Idle** | Spielfigur lebt in Charakterauswahl und ruhigen Spielsituationen | Bestehender vollständiger C01-Sprite + codebasierter, subtiler Idle-Tween; kein neues Frame-Sheet | Keine sichtbare Größen-/Ankerdrift; Reduced-Motion respektiert; Animation pausiert bei inaktivem Screen/App | Implementiert, CI-/Geräte-QA offen |
| **A0 – C01 Walk** | Beim Tap-to-Walk klar erkennbarer, alternierender Arm-/Bein-Gehzyklus statt schwebendem Sprite | Bevorzugt 4–6 vollständige C01-Frames aus derselben Referenz; verbindliche Vorgaben in `docs/assets/C01_WALK_CYCLE_SPEC.md`. Keine freie Montage der 81 Rig-Teile, solange `renderReady=false` gilt. Die codebasierte Ganzkörper-Zwischenbewegung bleibt nur Fallback. | Richtung links/rechts korrekt; Füße bleiben am Bodenanker; alternierende Arme/Beine; Loop-Naht sauber; Synchronität mit Laufdauer; Idle beim Anhalten; Hotspot-Callback weiterhin erst bei Ankunft | Zwischenstufe implementiert; echter Frame-Laufzyklus offen – MVP-Blocker |
| **A1 – Interaktion** | Kurze Reaktion bei Zeltöffnung, Gerätebedienung und Objektaktion | Minimaler 1–2-Zustands-Overlay-/Tween-Effekt; nur bei klarer Lesbarkeit, sonst statische Pose + Audio/Comic-Sprechblase | Kein verzögerter oder doppelter Gameplay-Callback; Interaktion bleibt auch mit Reduced Motion verständlich | Offen – nach A0 |
| **A1 – Pflanzen & Growroom** | Wachstum wird als Fortschritt erkennbar; Wind nur bei aktiver Umluft | 12 diskrete Wachstumsstufen und Zustands-Sprites; optional kurzer Crossfade beim Phasenwechsel. Mutterpflanzen-Wind nur bei eingeschaltetem Ventilator | Identität, Topfanker und Skalierung bleiben zwischen Stufen konsistent; Ventilator aus = Windanimation aus | Teilweise: Zustands-Assets geplant; S02-Wind-Code vorhanden, QA/Integration je Asset offen |
| **A1 – Equipment** | Geräte-Zustände sind sofort erkennbar | LED: 2 deckungsgleiche off/on-Zustände bzw. Code-Glow; Umluftventilator: 6 Rotorframes, Gehäuse/Halterung pixelstabil; Rest statisch | Ventilator-Drehzahl steuert FPS/Stillstand; keine Rotation des gesamten Gehäuses; Zustand entspricht Simulations-/Gerätestatus | Teilweise: Frame-/Codebasis vorhanden, vollständige Zelt-Integration offen |
| **A2 – Szenen-Ambience** | Kleine Bewegungen für Atmosphäre, ohne die Spielbarkeit zu überladen | Vorrangig Tween/Sinus auf statischen Einzel-Sprites; 4–6-Frame-Micro-Loops nur bei echter Formänderung (z. B. Katze, Dampf, Vogel) | Nur freigegebene Runtime-Assets; Loop-Naht, Anker und Reduced Motion geprüft; keine dauerhafte Animation unsichtbarer Szenen | Teilweise: S02-Loops vorhanden; weitere Szenen-Overlays nicht pauschal freigegeben |
| **A3 – Nebenfiguren / Cinematics** | Zusätzliche NPC-Posen, Emotes, Intro-/Szeneninszenierung | 1 Basispose + höchstens 2–3 Zustände je NPC; aufwendige Rig-/Frame-Animationen erst nach MVP | Kein Einfluss auf Kernloop, Performance oder Release-Abnahme | Nicht MVP / v1.1+ |

**Verbindliche Scope-Entscheidungen:**
1. Für Release 1.0 gibt es genau einen spielbaren Charakter: C01 / `mvp_grower`. Keine Geschlechts-/Kleidungsvarianten, kein Charaktereditor und kein vollständiges Skelett-Rig im MVP.
2. Charakteranimation hat Vorrang vor dekorativen Szenen-Loops. A0 umfasst Idle und einen tatsächlich erkennbaren alternierenden Laufzyklus. Die codebasierte Ganzkörper-Gehbewegung ist nur eine Zwischenstufe und erfüllt dieses Abnahmekriterium noch nicht.
3. Pflanzenphasen sind diskrete Spielzustände, keine ständig wachsende Echtzeit-Animation. Die Simulation bleibt maßgeblich; Animation darf keine Pflanzenwerte verändern.
4. Animationen werden nur für sichtbare, aktive Szenen gestartet. Beim Szenenwechsel, App-Hintergrund und bei Reduced Motion werden sie pausiert bzw. auf einen statischen Frame reduziert.
5. Einheitliche technische Leitplanken: 4–6 Frames pro Micro-Loop, in der Regel 4–8 FPS; gleiche Canvas-Größe, stabiler Pivot/Anker und deklarierte Playback-Art im Manifest. Code-Tweens sind für reine Position-/Glow-/Atmungsbewegungen vorzuziehen.
6. Asset-Lifecycle bleibt strikt: Quelle → QA → visuelle Freigabe → Runtime-Manifest `approved` → `pubspec.yaml`/Registry → Integrationstest. Importiert, vorhanden oder `*_OK` bedeutet nicht automatisch visuell abgenommen oder im Spiel verdrahtet.
7. Jede Animation muss einen Reduced-Motion-Fallback und Tests für Start/Stop, Szenenwechsel und App-Lifecycle haben. Keine Timer oder Controller dürfen nach Dispose weiterlaufen.

**MVP-Abnahmereihenfolge:** A0 C01 Idle + Walk → A1 Pflanzen-/Gerätefeedback → A1 Interaktionsreaktionen → A2 ausgewählte Ambience-Loops. A3 ist ausdrücklich nachgelagert. W4.3 Performance prüft zusätzlich stabile Frametimes auf einem realistischen Android-Gerät; Geräte-Sichtprüfung bleibt ein eigenes Freigabetor.

---

### 4.2 Verbindliche Audio-Priorisierung für den MVP (W3.3)

**MVP-Ziel:** Die Spielaktionen und Animationen erhalten unmittelbares, verständliches akustisches Feedback. Musik ist keine Voraussetzung für Release 1.0.

1. **P0 – Animation & Bewegung:** Schritte passend zur Bewegung und zum Untergrund; kurze Start-/Stopp- und Bewegungsakzente nur dort, wo sie das Feedback verbessern. Pflanzen-/Ernteaktionen mit Gießen, Sprühen, Schneiden und Objektbewegungen.
2. **P0 – Game-Interaktionen:** Zelt-Reißverschluss und Stoff/Klett, UI-Klick/Bestätigung/Abbruch/Fehler, Shop-Eintritt/Kauf, Inventar- und Objektinteraktionen sowie Level-/Quest-/Belohnungsfeedback.
3. **P0 – Geräte:** getrennte Klangfamilien für Clip-Umluft und Rohr-Abluft; Schalt-/Tasten-/Reglergeräusche und kurze Zustandswechsel. Dauerhafte Geräte-Loops nur, wenn sie im MVP tatsächlich benötigt werden und sich am Simulationszustand orientieren.
4. **P1 – ausgewählte Atmosphäre:** sehr leise Roomtone-/Außen-Events für tatsächlich aktive MVP-Szenen; keine durchgehenden lauten Geräuschteppiche und keine zufälligen Sounds ohne Cooldown.
5. **Technische Mindestbasis:** One-Shots dürfen einander nicht grundsätzlich abschneiden; kleiner SFX-Voice-Pool, getrennte Lautstärke und Lifecycle, kontrollierte Priorität/Cooldowns sowie Tests für parallele Ereignisse. Keine vollständige Mehrbus-/Radio-Architektur vorziehen.
6. **TTS als paralleler Entwicklungs-Workstream:** Der fünfte Fach-Chat darf Pipeline, Modellzugang, Aussprache, Emotionstags und Hörproben parallel entwickeln. Er arbeitet zunächst in einem isolierten Review-Bereich; keine Runtime-Integration und keine Behauptung von MVP-Fertigstellung. Übergabe an AUDIO erst nach erfolgreicher reproduzierbarer Generierung, Modell-/Lizenzprüfung, technischer QA und Nutzer-Hörfreigabe. TTS darf SFX-Arbeit nicht blockieren.
7. **Post-MVP – Musik & Radio:** Hintergrundmusik, Musikkatalog, Sender, Jingles, RadioService, Shuffle/No-Repeat, Crossfade und optionale Downloads sind ausdrücklich aus Release 1.0 ausgeschlossen. Vorhandene Radio-Katalog-/Planungsarbeit bleibt als spätere Grundlage erhalten.

**Freigabe:** Kein Asset wird allein durch Import oder technische Verarbeitung runtime-fähig. Erst technische Prüfung, eindeutiger Lizenz-/Herkunftsnachweis und Hörprüfung des Nutzers erlauben `_QA → _OK`.

## 5. Verbindliches Arbeits- & Status-Update-Protokoll für ChatGPT

> [!IMPORTANT]
> **Gilt für jede ChatGPT-Aufgabe (`GPT-01`–`GPT-06` sowie Welle G `GPT-G1`–`GPT-G5`):**
> 1. **Strikte Dateigrenzen:** In `GPT-01`–`GPT-06` **kein** Dart-/Flutter-Code (`lib/**`, `test/**`, `.github/**`). In Welle G (`GPT-G1`–`GPT-G5`) bearbeitet jeder Task **ausschließlich die in seinem In-Scope benannten Dateien** (`lib/app/my_app.dart` & `.github/**` bleiben ausschließlich Antigravity-Hoheit in `AGY-G6`).
> 2. **Architektur- & Guardrail-Gesetze (werden in `AGY-G6` hart geprüft):**
>    - `lib/core/` bleibt **reines Dart** (kein `package:flutter`, kein `package:flame`, kein `dart:io`, kein `dart:ui`, kein `Random()`).
>    - **Keine** `_t(...)`-Hilfsfunktionen, **keine** hartkodierten sichtbaren Text-Literale in UI-Widgets (immer über ARB/`AppLocalizations`), **keine** Wörter/Zahlen aus `tool/forbidden_words.txt` (auch kein Zahlenliteral `420`).
>    - **Keine** erfundenen Kurstexte, Fragen, Marken, Bilder oder Audio-Freigaben (`*_OK`).
>    - Bestehende Widget-`Key`s in UI/Tests möglichst bewahren; alle neuen Klassen/Widgets mit Unit-/Widget-Tests absichern.
> 3. **Pflicht-Status-Update im Plan nach jeder Erledigung:**
>    - In **Abschnitt 4 (Master-Status-Übersicht)** die Zeile der eigenen Aufgabe aktualisieren:
>      - Erlaubte Statuswerte: `OFFEN` → `IN_ARBEIT` → `GELIEFERT_REVIEW_OFFEN` (ChatGPT darf **niemals** selbst `ABGENOMMEN` setzen; das macht nur Nutzer/Antigravity nach Review & CI-Prüfung).
>      - Spalte `Zuletzt aktualisiert` auf `YYYY-MM-DD` setzen.
>    - In **Abschnitt 7 (ChatGPT-Status- & Übergabeprotokoll)** unten eine neue Zeile mit Datum, `Task-ID`, erzeugten/geänderten Dateien, Prüfergebnis und offenen Hinweisen für Antigravity (`AGY-G6`) anhängen.
>    - Wenn ChatGPT direkten Repo-Zugriff hat: direkt auf `main` mit Commit-Message `[GPT] <TaskID>: <kurze Beschreibung>` committen; ohne Repo-Zugriff vollständige Dateiinhalte **plus** exakten Patch für Abschnitt 4 & 7 ausgeben.

---

## 6. Detail-Aufgaben & Optimale Copy-Paste-Prompts für ChatGPT

### `GPT-01` – Growshop Equipment-Placement-Matrix & Starter-Setup-Konfiguration

- **Welle / Abhängigkeit:** Startet sofort in **W0** (Voraussetzung für `W1.1` Growshop-Runtime).
- **In-Scope:** Erstellt `game_assets/runtime/data/growshop_equipment_mapping.json` (Zuordnung aller 148 Produkte aus `game_assets/runtime/data/growshop_catalog.json`) und `game_assets/runtime/data/starter_setup.json` (MVP-Starter-Ausstattung für 500 Startcoins).
- **Out-of-Scope:** Keine Änderung an `growshop_catalog.json` selbst, kein Dart-Code.
- **Ziel-Schema (`growshop_equipment_mapping.json`):**
  ```json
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
  ```

**Optimaler Prompt für ChatGPT (`GPT-01`):**
> Du bearbeitest Task **`GPT-01`** für das Projekt **GrowCrafter Academy** gemäß `docs/implementation/MVP-Implementierungsplan.md`.
> Lies zuerst `game_assets/runtime/data/growshop_catalog.json`, `docs/implementation/DMI-03-GROWSHOP-MAPPING.md`, `docs/implementation/DATENMODELL-ADR-VORSCHLAEGE.md` (DMI-ADR-04 & DMI-ADR-06) sowie `tool/forbidden_words.txt`.
>
> **Aufgabe:**
> 1. Erstelle `game_assets/runtime/data/growshop_equipment_mapping.json` im exakt definierten Ziel-Schema aus `MVP-Implementierungsplan.md` §6 (`GPT-01`). **Alle 148 Produkte** aus `growshop_catalog.json` müssen exakt einmal vorkommen (keine fehlenden IDs, keine Duplikate, keine erfundenen IDs).
> 2. Klassifiziere jedes Produkt fachlich sauber:
>    - Unterstützte Slots: `tent`, `lamp`, `exhaust`, `carbon_filter`, `circulation`, `measurement`, `timer`, `security`, `pot`, `utility`.
>    - Töpfe erhalten `max_installed: 3`. Kombi-Bundles (z. B. Lüftungsset mit AKF) erhalten `placement_kind: "multi_slot_bundle"` mit allen betroffenen Slots.
>    - Die 35 Produkte mit `consumable: true` erhalten plausible `consumable_unit_type` + `consumable_units_per_pack` (ohne Heuristik-Raten bei Unklarheit → in `notes` markieren).
>    - Produkte aus Nicht-MVP-Tracks (`T2–T7`, Seminare `SEM_01–SEM_08`) erhalten `mvp_active: false`, alle Tier-1/MVP-Kern-Produkte (`T1`, `T9`) `mvp_active: true`.
> 3. Erstelle `game_assets/runtime/data/starter_setup.json` (`schema_version: "1.0.0"`) mit einem **vollständigen Tier-1-MVP-Starter-Setup** aus ausschließlich existierenden `growshop_catalog.json`-IDs (Zelt, Lampe, Abluft/AKF, Umluft, Thermo/Hygro, Zeitschaltuhr, Schloss, Töpfe, Erde, Dünger, Ernte-Basis), dessen `price_coins`-Summe ≤ 480 Coins beträgt (passend zu 500 Startcoins inkl. Reserve für erste Samen im Seedshop). Falls eine Gießkanne im Katalog fehlt, explizit unter `missing_catalog_items` vermerken, statt eine ID zu erfinden.
>
> **Regeln:** Kein Dart-Code, keine Änderung an `growshop_catalog.json`, keine Wörter aus `tool/forbidden_words.txt`. Prüfe die JSON-Syntax vollständig.
> **Pflicht-Abschluss:** Aktualisiere nach Fertigstellung in `docs/implementation/MVP-Implementierungsplan.md` den Status von `GPT-01` auf `GELIEFERT_REVIEW_OFFEN` (Abschnitt 4) und trage Ergebnis, Dateipfade und offene Fragen in Abschnitt 7 ein.

---

### `GPT-02` – Seedshop-zu-Strain-Mapping & Zentrale `brand_registry.json`

- **Welle / Abhängigkeit:** Startet sofort in **W0** (Voraussetzung für `W1.1` Seedshop-Runtime & `COMPLIANCE.md §4`).
- **In-Scope:** Erstellt `game_assets/runtime/data/seedshop_strain_mapping.json` (Brücke für alle 34 Angebote aus `seedshop_catalog.json`) und `game_assets/runtime/data/brand_registry.json` (alle 28 Growshop-Marken, 6 Breeder & Easter-Eggs `GrowTube`/`Weedify`).
- **Out-of-Scope:** Keine Änderung an `seedshop_catalog.json`, keine Aktivierung von Klonen, keine Rechtsberatung.

**Optimaler Prompt für ChatGPT (`GPT-02`):**
> Du bearbeitest Task **`GPT-02`** für **GrowCrafter Academy** gemäß `docs/implementation/MVP-Implementierungsplan.md`.
> Lies zuerst `game_assets/runtime/data/seedshop_catalog.json`, `game_assets/runtime/data/growshop_catalog.json`, `game_assets/runtime/data/strains.json` (als Referenz für bestehende Simulations-Bandbreiten), `docs/implementation/DMI-04-SEEDSHOP-MAPPING.md`, `docs/legal/COMPLIANCE.md` (§1, §4, §5) und `tool/forbidden_words.txt`.
>
> **Aufgabe:**
> 1. Erstelle `game_assets/runtime/data/seedshop_strain_mapping.json` (`schema_version: "1.0.0"`) mit einem Eintrag für **alle 34 Produkte** aus `seedshop_catalog.json`:
>    - Pflichtfelder je Eintrag: `product_id`, `unit_type` (`seeds` | `clone`), `mvp_playable` (`true` nur für `seeds` mit Typ `feminized`/`auto`; `false` für alle 15 `clone` und ggf. `regular`-Samen mit Begründung `locked_reason`), `strain_type` (`feminized` | `auto` | `regular`), `flowering_days`, `veg_recommended_days`, `yield_factor`, `potency_factor`, `height_factor`, `stress_tolerance`, `mold_susceptibility`, `germination_rate_min`, `germination_rate_max`, `review_status` (`needsReview`), `review_note`.
>    - Werte aus `genetics` & `agronomic_specs` des Katalogs ableiten und in den plausiblen Wertebereichen von `game_assets/runtime/data/strains.json` halten.
>    - **Wichtig (KCanG-Widerspruch):** Für alle 15 Klone `mvp_playable: false` und `locked_reason: "f1_and_legal_review_pending"` setzen; keine Pflanzenzählung beim Kauf annehmen.
> 2. Erstelle `game_assets/runtime/data/brand_registry.json` (`schema_version: "1.0.0"`) gemäß `COMPLIANCE.md §4`:
>    - Alle 28 Marken aus `growshop_catalog.json`, alle 6 Breeder aus `seedshop_catalog.json` sowie die Parodie-Plattformen (`video_platform` → `GrowTube`, `podcast_player` → `Weedify`).
>    - Je Eintrag: `id`, `kind` (`hardware_brand` | `breeder` | `inhouse_nursery` | `media_easter_egg`), `display_name`, `is_fictional`, `review_status` (`needsReview`), `trademark_risk_note`, `replaceable_at_runtime: true`.
>    - Markiere jeden Namen kritisch, der echten Marken/Sorten gefährlich nahekommt!
>
> **Regeln:** Kein Dart-Code, keine Wörter aus `tool/forbidden_words.txt`, valides JSON.
> **Pflicht-Abschluss:** Aktualisiere in `docs/implementation/MVP-Implementierungsplan.md` den Status von `GPT-02` auf `GELIEFERT_REVIEW_OFFEN` (Abschnitt 4) und trage Ergebnis + Risiken in Abschnitt 7 ein.

---

### `GPT-03` – Zentrale DE → EN Übersetzung (UI-ARB-Batch + Gemini-Kurse & Fragenpools)

- **Welle / Abhängigkeit:** Startet nach `W2.1` (freigegebene Gemini-DE-Kurse) und `W2.2` (bereinigte `app_de.arb`).
- **In-Scope:** Ergänzt `lib/l10n/app_en.arb` auf 100 % Key-Parität zu `app_de.arb` und übersetzt alle freigegebenen DE-Dateien unter `game_assets/runtime/content/de/` nach `game_assets/runtime/content/en/` (inkl. Fragenpools).
- **Out-of-Scope:** Keine neuen Keys erfinden, keine Änderung an DE-Dateien, kein Dart-Code.

**Optimaler Prompt für ChatGPT (`GPT-03`):**
> Du bearbeitest Task **`GPT-03`** für **GrowCrafter Academy** gemäß `docs/implementation/MVP-Implementierungsplan.md`.
> Lies `lib/l10n/app_de.arb`, `lib/l10n/app_en.arb`, alle als `approved` markierten Dateien unter `game_assets/runtime/content/de/`, `docs/legal/COMPLIANCE.md` (§5) und `tool/forbidden_words.txt`.
>
> **Aufgabe:**
> 1. Gleiche `lib/l10n/app_en.arb` vollständig an `lib/l10n/app_de.arb` an:
>    - Jeder Key aus `app_de.arb` muss exakt gleich benannt in `app_en.arb` existieren.
>    - Alle ICU-Platzhalter (`{count}`, `{grams}`, `{percent}`, Plural-Syntax) müssen unverändert erhalten bleiben.
>    - Ton: klar, fachlich korrekt, locker-humorvoll passend zu einem 2D-Comic-Lernspiel für Erwachsene (18+), ohne Slang aus `tool/forbidden_words.txt`.
> 2. Übersetze alle freigegebenen DE-Lerneinheiten und Fragenpools nach `game_assets/runtime/content/en/` unter **exakt identischer Ordnerstruktur, Dateinamen, Frontmatter-IDs, `sectionRef`-IDs und `correctIndex`-Werten**.
>    - Setze im EN-Frontmatter `reviewStatus: needsReview` (Freigabe erfolgt durch den Nutzer).
>    - Behalte alle KCanG-Bezüge als „German law (KCanG)“ bei (kein Rechtsvergleich mit US/UK!).
>
> **Regeln:** Keine Wörter aus `tool/forbidden_words.txt`, keine Änderung an DE-Dateien oder Dart-Code.
> **Pflicht-Abschluss:** Aktualisiere in `docs/implementation/MVP-Implementierungsplan.md` den Status von `GPT-03` auf `GELIEFERT_REVIEW_OFFEN` (Abschnitt 4) und dokumentiere Anzahl übersetzter Keys/Dateien in Abschnitt 7.

---

### `GPT-04` – Dokumentations-Sync & Bereinigung (`docs/`)

- **Welle / Abhängigkeit:** Kann parallel ab **W2** laufen (sobald `W0.1`, `W0.4` und `W1.1` abgeschlossen sind).
- **In-Scope:** Bereinigt dokumentierte Inkonsistenzen in `docs/` (ohne Code oder `DECISIONS.md`-Inhalte eigenmächtig umzudeuten).
- **Out-of-Scope:** Kein Dart-Code, keine Änderung an `game_assets/runtime/data/*.json` oder `.github/workflows/`.

**Optimaler Prompt für ChatGPT (`GPT-04`):**
> Du bearbeitest Task **`GPT-04`** für **GrowCrafter Academy** gemäß `docs/implementation/MVP-Implementierungsplan.md`.
> Lies `lib/core/legal/cang_rules.dart` (nur zum Ablesen des verbindlichen `legalStatusDate`), `docs/legal/legal_status.md`, `docs/legal/COMPLIANCE.md`, `docs/M3-simulation-status.md`, `docs/balance_report.md`, `docs/assets/ASSET_STATUS.md`, `docs/architecture/save_schema.md` und `docs/README.md`.
>
> **Aufgabe:**
> 1. **Rechtsstand vereinheitlichen:** Gleiche das Rechtsstand-Datum in `docs/legal/COMPLIANCE.md`, `docs/legal/legal_status.md` und `docs/M3-simulation-status.md` an den verbindlichen Stand in `cang_rules.dart` an; repariere defekte Links (`docs/licenses.md` → `docs/legal/licenses.md`, `docs/legal_status.md` → `docs/legal/legal_status.md`).
> 2. **Veraltete Dokumente bereinigen:**
>    - Markiere in `docs/assets/ASSET_STATUS.md` das alte NebulaCafe-/PNG-Inventar eindeutig als archiviert/obsolet und ersetze die aktive Status-Tabelle durch eine schlanke **Gemini-MVP-Asset-Tracking-Tabelle** für die 5 Kern-Szenen (`S01`, `S02`, `S03`, `S05`, `S11`), Pflanzenkörper, Charakter und P0-SFX (Format WebP/OGG, Pipeline `ASSETS · Process One Scene`).
>    - Aktualisiere in `docs/balance_report.md` den falschen Workflow-Link `sim-balance.yml` auf `.github/workflows/dev-qa-simulation-balance.yml`.
>    - Aktualisiere `docs/M3-simulation-status.md` (aktuelles Save-Schema statt v6) und ergänze in `docs/architecture/save_schema.md` die bisher undokumentierten Felder (`ageConfirmedAtUtc`, `legalNoticeAcceptedAtUtc` sowie den neuen Save-Namespace aus `W1.1`).
>
> **Regeln:** Nur Markdown-Dateien unter `docs/` anfassen; keine fachlichen Entscheidungen erfinden (bei Lücken `[TBD – Nutzer prüfen]` markieren).
> **Pflicht-Abschluss:** Aktualisiere in `docs/implementation/MVP-Implementierungsplan.md` den Status von `GPT-04` auf `GELIEFERT_REVIEW_OFFEN` (Abschnitt 4) und liste alle geänderten Dateien in Abschnitt 7.

---

### `GPT-05` – Store-Listing, Datenschutz-/Impressums-Rohfassung & Beta-Plan (`M11.3`/`M11.4`)

- **Welle / Abhängigkeit:** Startet ab **W4** (rechtzeitig vor Closed Beta in W5).
- **In-Scope:** Erstellt `docs/beta_plan.md`, `docs/store/play_store_listing_de_en.md` und `docs/legal/privacy_and_imprint_draft.md` (klar als Entwurf für Nutzer-/Anwaltsprüfung markiert).
- **Out-of-Scope:** Keine finale Rechtsberatung, keine echten Kontaktdaten erfinden (Platzhalter `[EINTRAGEN: ...]`).

**Optimaler Prompt für ChatGPT (`GPT-05`):**
> Du bearbeitest Task **`GPT-05`** für **GrowCrafter Academy** gemäß `docs/implementation/MVP-Implementierungsplan.md`.
> Lies `docs/legal/COMPLIANCE.md` (§2, §3, §5, §6, §8), `docs/product/ANFORDERUNGEN.md` und `tool/forbidden_words.txt`.
>
> **Aufgabe:**
> 1. Erstelle `docs/beta_plan.md` für die verpflichtende Closed Beta (20 Tester: Mischung aus Anfängern, Fortgeschrittenen und mindestens 3 Personen mit echter Grow-Erfahrung):
>    - Ablaufplan Play Console Closed Testing Track, Onboarding-Anleitung für Tester, Schritt-für-Schritt-Anleitung zum In-App-Log-Export, strukturierter Feedback-Fragebogen (Verständlichkeit Kurse, Balancing, UI/Bedienung, Bugs, Barrierefreiheit) und Auswertungs-Matrix.
> 2. Erstelle `docs/store/play_store_listing_de_en.md`:
>    - Kurze Beschreibung (≤ 80 Zeichen) und lange Beschreibung (≤ 4.000 Zeichen) in DE und EN, strikt konform zu `COMPLIANCE.md §6` (Lernspiel & Anbausimulation, 18+, KCanG, kein Konsum, keine Wirkversprechen, keine Bezugsquellen, **0 Wörter** aus `tool/forbidden_words.txt`).
>    - Entwurf für Google Play **Data Safety** (kein Account, kein Server, keine Analytics, lokaler Spielstand + Android Auto Backup) und **IARC-Fragebogen**-Antworten.
> 3. Erstelle `docs/legal/privacy_and_imprint_draft.md` als klar gekennzeichnete **Rohfassung für anwaltliche/Nutzer-Prüfung**:
>    - Datenschutzerklärung (DE/EN) für eine Offline-App ohne Account/Analytics inkl. Hinweis auf lokales Savegame, Android Auto Backup (bis 25 MB im Google-Konto) und optionalen Log-Export.
>    - Impressums-Struktur (§ 5 DDG) mit expliziten `[EINTRAGEN: ...]`-Feldern.
>
> **Regeln:** Keine Rechtsberatung vortäuschen, keine erfundenen Namen/Adressen, Wortlisten-Check gegen `tool/forbidden_words.txt` bestehen.
> **Pflicht-Abschluss:** Aktualisiere in `docs/implementation/MVP-Implementierungsplan.md` den Status von `GPT-05` auf `GELIEFERT_REVIEW_OFFEN` (Abschnitt 4) und trage Ergebnis + Prüfpunkte in Abschnitt 7 ein.

---

### `GPT-06` – Post-MVP Vorbereitung (v1.1): 24 Seminar-Unit-Strukturen & Audio-Lizenz-Tabelle

- **Welle / Abhängigkeit:** Niedrige Priorität (nach MVP-Kern / parallel zu W5).
- **In-Scope:** Erstellt `docs/implementation/seminar_units_proposal.json` (Struktur-Vorschlag für die 24 fehlenden Units der 8 Seminare `SEM_01–SEM_08`, als Input für spätere Gemini-Texterstellung) und vervollständigt die CC0-Quellen-Tabelle in `docs/legal/licenses.md` anhand der tatsächlich vorhandenen Dateien unter `game_assets/audio/`.
- **Out-of-Scope:** Keine Änderung an `game_assets/runtime/data/skill_tree.json`, keine Audio-Dateien freigeben (`*_OK`).

**Optimaler Prompt für ChatGPT (`GPT-06`):**
> Du bearbeitest Task **`GPT-06`** für **GrowCrafter Academy** gemäß `docs/implementation/MVP-Implementierungsplan.md`.
> Lies `game_assets/runtime/data/skill_tree.json` (`special_seminars`), `docs/implementation/DMI-02-KURSSTRUKTUR-MAPPING.md` (§4), `docs/legal/licenses.md` und die Audio-Inventare unter `game_assets/runtime/audio/` bzw. `game_assets/audio/`.
>
> **Aufgabe:**
> 1. Erstelle `docs/implementation/seminar_units_proposal.json` (`schema_version: "1.0.0"`, `status: "draft_proposal"`):
>    - Für jedes der 8 Seminare (`SEM_01` bis `SEM_08`) exakt 3 strukturierte Unit-Metadatensätze (= 24 Units total) mit `unit_id` (z. B. `SEM_01_U1`), `seminar_id`, `title_de`, `title_en`, `learning_goals` (3–4 Stichpunkte), `linked_unlock_categories` (abgeleitet aus `special_seminars`) und `recommended_prerequisites`.
>    - Keine langen Fließtexte schreiben (die Erstellung der Lerntexte übernimmt später Gemini).
> 2. Ergänze in `docs/legal/licenses.md` eine übersichtliche Prüf-Tabelle für alle vorhandenen CC0-Audio-Kandidaten (Dateiname, Quelle/URL, deklarierte Lizenz, SHA-256-Status `[Offen: lokal prüfen]`, Hörprüfungs-Status `[Offen]`) und kennzeichne veraltete NebulaCafe-Einträge als „Abgekündigt / nicht im Release“.
>
> **Regeln:** Keine Änderung an `skill_tree.json`, kein Dart-Code, keine `approved`-Markierungen.
> **Pflicht-Abschluss:** Aktualisiere in `docs/implementation/MVP-Implementierungsplan.md` den Status von `GPT-06` auf `GELIEFERT_REVIEW_OFFEN` (Abschnitt 4) und trage Ergebnis in Abschnitt 7 ein.

---

## 6.B Detail-Aufgaben & Copy-Paste-Prompts für ChatGPT – Welle G (Game-First 2D-Comic-Umbau)

> **Kontingent-optimierte Reihenfolge:**
> 1. **Sofort parallel starten:** **`GPT-G1`** (Pure-Dart Hardware-/Alarm-Core) + **`GPT-G2`** (Orientierung & 2D-Comic-UI-Kit).
> 2. **Danach parallel oder nacheinander:** **`GPT-G3`** (Begehbare 2D-Spielwelt + Vollbild-Szenen) + **`GPT-G4`** (Schlafzimmer/Growzelt `S04` + In-Game-Handy „GrowLink“ + eBook-POV).
> 3. **Abschluss vor Übergabe an Antigravity:** **`GPT-G5`** (100 % DE/EN-ARB-Parität, Comic-Dialoge & Doku-Sync).
> 4. **Einmaliges Review & APK-Build:** **`AGY-G6`** durch Antigravity (`MyApp`-Endintegration, volle lokale Tests & grüne GitHub-Actions-APK).

---

### `GPT-G1` – Smart-Controller-Hardware-Matrix, Alarm-Engine (`lib/core/automation/`) & Save v10

- **Welle / Parallelität:** Startet sofort in **Welle G** (parallel zu `GPT-G2`).
- **In-Scope (exklusive Dateirechte):**
  - `game_assets/runtime/data/smart_monitor_capabilities.json` *(neu)*
  - `lib/core/automation/smart_monitor_capabilities.dart`, `smart_monitor_config.dart`, `smart_monitor_evaluator.dart` *(neu)*
  - `lib/core/state/save_migrator.dart`, `lib/core/state/game_state.dart`, `lib/core/state/game_state_models.dart`
  - `pubspec.yaml` *(nur `game_assets/runtime/data/smart_monitor_capabilities.json` registrieren)*
  - `test/core/automation/smart_monitor_test.dart`, `test/core/state/save_migrator_v10_test.dart`, ggf. `test/core/state/game_state_test.dart`
- **Out-of-Scope:** `lib/ui/**`, `lib/game/**`, `lib/l10n/**`, `lib/app/my_app.dart`.

**Optimaler Prompt für ChatGPT (`GPT-G1`):**
> Du bearbeitest Task **`GPT-G1`** für **GrowCrafter Academy** gemäß `docs/implementation/MVP-Implementierungsplan.md` (§3, §5, §6.B).
> Lies zuerst: `game_assets/runtime/data/growshop_catalog.json`, `game_assets/runtime/data/growshop_equipment_mapping.json`, `lib/core/sim/equipment_setup.dart`, `lib/core/sim/climate/tent_climate.dart`, `lib/core/state/save_migrator.dart` (aktueller Stand auf `main`: `currentVersion = 10`; Ist-Stand prüfen, nicht von einer festen Version ausgehen), `lib/core/state/game_state.dart`, `lib/core/state/game_state_models.dart`, `pubspec.yaml` und `tool/forbidden_words.txt`.
>
> **Aufgabe:**
> 1. **Hardware-Fähigkeiten-Matrix (`game_assets/runtime/data/smart_monitor_capabilities.json`):**
>    - Ordne reale Katalog-IDs ihren Telemetrie- & Alarm-Fähigkeiten zu (nur exakte IDs aus `growshop_catalog.json`!):
>      - **Nur lokal im offenen Zelt (kein Fernzugriff, keine Klima-Pushs):** `met_t1_01` (*KlimaMini*), `met_t1_02` (*DualCheck Digital*).
>      - **Basis-Funk (`met_t1_03` *KlimaFunksensor Duo*, MVP T1, 34 Coins):** Fern-Status `temperatureCelsius` & `relativeHumidityPercent`; Alarm-Kanäle `tempHigh`, `tempLow`, `humidityHigh`, `humidityLow`.
>      - **Smart-Controller (`sem01_01` *VPD-Mini*, `sem01_02` *ProHub PID*):** zusätzlich VPD-Fernwert, Lichtstatus, Lüfterstatus & Kanäle `vpdOutOfRange`, `lightCycleAnomaly`, `fanFailure`.
>      - **Profi-Sensoren (`met_t2_04`, `met_t3_02`, `sem01_03`, `sem06_03`, `ha_t3_02`, `ls_t3_03`):** modular zusätzlich `substrateMoistureLow` („Gießen fällig“), `phDrift`, `ecDrift`, `leafTempAlert`, `co2Warning`, `powerOutage`.
>    - Registriere `game_assets/runtime/data/smart_monitor_capabilities.json` unter `flutter.assets` in `pubspec.yaml`.
> 2. **Pure-Dart Automation-Paket (`lib/core/automation/`):**
>    - Definiere unveränderliche Value-Klassen inkl. `toJson`/`fromJson`:
>      - `SmartTelemetryChannel` (Enum aller Kanäle), `SmartMonitorCapabilities` (ermittelt aus installiertem `EquipmentSetup` + geladener Capabilities-Map, welche Kanäle **überhaupt** fernüberwacht & alarmfähig sind – ohne verbaute Funkhardware gibt es **keinen** Remote-Feed!).
>      - `SmartAlertRule` (`channel`, `enabled`, `minThreshold`, `maxThreshold`, `cooldownMinutes`), `SmartMonitorConfig` (`rules`, `quietHoursStartHour`, `quietHoursEndHour`, `manualCheckReminderHours` für optionalen manuellen Wecker).
>      - `SmartMonitorEvaluator`: pure deterministische Funktion `evaluate(nowUtc, equipment, roomClimate, tentClimate, plants, config, lastFiredAt)` → liefert ausgelöste `SmartAlertEvent`s unter Beachtung von Hardware-Verfügbarkeit, individuellen Min/Max-Grenzen, Cooldown und Ruhezeiten.
> 3. **Save-Schema v10 (`save_migrator.dart`, `game_state.dart`, `game_state_models.dart`):**
>    - Erhöhe `SaveMigrator.currentVersion` auf `10`, ergänze `_migrateV9ToV10` (setzt Standard-`smartMonitor`-Objekt falls fehlt), speichere `SmartMonitorConfig` typsicher in `GameState` (alle bestehenden `GameSettings`-/`GameState`-Felder bleiben unverändert kompatibel!).
> 4. **Tests:** Schreibe `test/core/automation/smart_monitor_test.dart` und `test/core/state/save_migrator_v10_test.dart` (testen: kein Funksensor → 0 Fernwerte/0 Klima-Pushs; `met_t1_03` → Temp/rH-Alarme respektieren Min/Max, Cooldown, Ruhezeit; `sem01_01`/`t3_02` erweitern Kanäle; v9→v10-Migration verlustfrei; JSON-Round-Trip).
>
> **Harte Regeln:** `lib/core/` strikt reines Dart (KEIN `flutter`, `flame`, `dart:io`, `dart:ui`, `Random()`), `tool/forbidden_words.txt` beachten (auch kein Literal `420`). Keine UI-Dateien ändern.
> **Pflicht-Abschluss:** Aktualisiere in `docs/implementation/MVP-Implementierungsplan.md` den Status von `GPT-G1` auf `GELIEFERT_REVIEW_OFFEN` (§4) + Protokollzeile (§7).

---

### `GPT-G2` – Orientierung (16:9-Lock + eBook-POV) & 2D-Adult-Comic-UI-System

- **Welle / Parallelität:** Startet sofort in **Welle G** (parallel zu `GPT-G1`).
- **In-Scope (exklusive Dateirechte):**
  - `lib/app/orientation_controller.dart` *(neu)*
  - `lib/ui/comic/comic_palette.dart`, `comic_panel.dart`, `comic_button.dart`, `comic_speech_bubble.dart`, `comic_device_frames.dart` *(neu)*
  - `lib/ui/theme/academy_theme.dart`
  - `lib/ui/menu/intro_screen.dart`, `lib/ui/menu/main_menu_screen.dart`
  - `lib/ui/onboarding/age_gate_screen.dart`, `lib/ui/onboarding/legal_notice_screen.dart`, `lib/ui/onboarding/character_selection_screen.dart`
  - `lib/ui/settings/settings_screen.dart`
  - `test/app/orientation_controller_test.dart`, `test/ui/comic/comic_widgets_test.dart` *(neu)*
- **Out-of-Scope:** `lib/core/**`, `lib/game/**`, `lib/l10n/*.arb`, `lib/app/my_app.dart`, `pubspec.yaml` (keine leeren/erfundenen Font-Binärdateien anlegen!).

**Optimaler Prompt für ChatGPT (`GPT-G2`):**
> Du bearbeitest Task **`GPT-G2`** für **GrowCrafter Academy** gemäß `docs/implementation/MVP-Implementierungsplan.md` (§1, §3, §5, §6.B).
> Lies zuerst: `docs/assets/ASSET_SPEC.md` (§1 Stilbibel), `lib/ui/theme/academy_theme.dart`, `lib/ui/menu/intro_screen.dart`, `lib/ui/menu/main_menu_screen.dart`, `lib/ui/onboarding/age_gate_screen.dart`, `lib/ui/onboarding/legal_notice_screen.dart`, `lib/ui/onboarding/character_selection_screen.dart`, `lib/ui/settings/settings_screen.dart`, `lib/l10n/app_de.arb` und `tool/forbidden_words.txt`.
>
> **Aufgabe:**
> 1. **`lib/app/orientation_controller.dart` (`AppOrientationController`):**
>    - Kapselt `SystemChrome.setPreferredOrientations` + `SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky)` hinter einer in Widget-Tests fakebaren Abstraktion:
>      - `lockLandscapeFullscreen()`: erzwingt `landscapeLeft`/`landscapeRight` + Vollbild (Spielstandard ab App-Start).
>      - `allowPortraitForEbook()`: gibt `portraitUp`/`landscapeLeft`/`landscapeRight` frei (nur für die schriftliche eBook-POV!).
>      - `restoreLandscapeAfterEbook()`: sperrt sofort zurück auf `lockLandscapeFullscreen()`.
> 2. **2D-Adult-Comic-Komponenten (`lib/ui/comic/` & `academy_theme.dart`):**
>    - Setze die Farb- und Stilbibel aus `ASSET_SPEC.md §1` konsequent in UI-Komponenten um (`#3B2A20` Tusche-Outlines `2.5–3 px`, harter versetzter Cel-Schatten statt weichem Material-3-Blur, warmes Papier-Beige `#F2D9B3` / `#FFF5E1`, Holz `#B67B4B`, Grün `#5FAE4B`/`#336B30`, Akzent-Orange `#F28C28`, Blau `#1F65AD`/`#4C9BE8`, Mindest-Touchfläche `48×48 dp`, WCAG-AA-Kontrast `≥ 4,5:1`):
>      - `ComicPanel` (gerundetes Comic-Panel mit `#3B2A20`-Outline & Cel-Schatten),
>      - `ComicButton` (taktiler Comic-Button mit gedrückter Schatten-Animation),
>      - `ComicSpeechBubble` (Sprechblase mit Richtungspfeil für Charakter-Monologe/NPCs),
>      - `ComicTabletFrame` (für eBook/Academy), `ComicPhoneFrame` (für Smartphone/GrowLink/Settings), `ComicNotebookFrame` (für Tagebuch).
>    - Schärfe `AcademyTheme` mit markanter Comic-Headline-/Body-Typografie (ohne nicht existierende Font-Binärdateien einzubinden) und WCAG-AA-Farbkontrasten.
> 3. **Comic-Umbau von Menü, Onboarding & Einstellungen:**
>    - Baue `intro_screen.dart`, `main_menu_screen.dart`, `age_gate_screen.dart`, `legal_notice_screen.dart` und `settings_screen.dart` vollständig in den 2D-Adult-Comic-Stil um (16:9-Landscape-optimiertes Layout, kein weißes Standard-Formular-Feeling).
>    - **`character_selection_screen.dart`:** Im MVP gibt es **genau 1 festen spielbaren 2D-Comic-Charakter** (`characterId: 'mvp_grower'`, dargestellt in einer Comic-Charakterkarte mit Hinweis über `AppLocalizations` oder Parameter + sichtbarem „Weitere Charaktere folgen in v1.1“-Slot, Datenmodell bleibt kompatibel für spätere Charakterwahl). Bewahre alle vorhandenen Widget-`Key`s (`menu-continue`, `menu-new-game`, `menu-settings`, `character-selection-continue` usw.).
> 4. **Tests:** `test/app/orientation_controller_test.dart` und `test/ui/comic/comic_widgets_test.dart`.
>
> **Harte Regeln:** Keine `_t(...)`-Aufrufe, keine harten String-Literale außerhalb von ARB/`AppLocalizations` (Texte, die noch keinen ARB-Key haben, über optionale Widget-Parameter + klar dokumentierte `TODO_ARB`-Liste für `GPT-G5` übergeben oder vorhandene Keys in `AppLocalizations` verwenden), keine Wörter aus `tool/forbidden_words.txt` (inkl. `420`). `my_app.dart` & `.arb`-Dateien **nicht** verändern.
> **Pflicht-Abschluss:** Status von `GPT-G2` in §4 auf `GELIEFERT_REVIEW_OFFEN` setzen + Zeile in §7 anhängen.

---

### `GPT-G3` – Begehbare 2D-Spielwelt (`Tap-to-Walk`, Kanonische Szenen & Vollbild-Shop)

- **Welle / Abhängigkeit:** Welle G, nutzt `lib/ui/comic/` aus `GPT-G2`.
- **In-Scope (exklusive Dateirechte):**
  - `lib/game/scene_manager.dart`, `lib/game/growshop_scene_stage.dart`, `lib/game/seedshop_scene_stage.dart`
  - `lib/game/walker_character.dart`, `lib/game/world_scene_stages.dart` *(neu)*
  - `lib/ui/game/world_stage_screen.dart` *(neu; löst `academy_shell_screen.dart`/`home_screen.dart` als Haupt-Spielscreen ab)*
  - `lib/ui/shop/dmi_growshop_screen.dart`, `lib/ui/shop/seedshop_screen.dart`
  - `test/game/scene_and_registry_test.dart`, `test/game/walker_and_world_stage_test.dart` *(neu)*
- **Out-of-Scope:** `lib/core/**`, `lib/ui/comic/**`, `lib/l10n/*.arb`, `lib/app/my_app.dart`.

**Optimaler Prompt für ChatGPT (`GPT-G3`):**
> Du bearbeitest Task **`GPT-G3`** für **GrowCrafter Academy** gemäß `docs/implementation/MVP-Implementierungsplan.md` (§1, §3, §5, §6.B).
> Lies zuerst: `docs/assets/SCENE_REGISTRY.md` (`S01`–`S10`), `docs/assets/ASSET_SPEC.md`, `lib/game/asset_registry.dart`, `lib/game/scene_manager.dart`, `lib/game/growshop_scene_stage.dart`, `lib/game/seedshop_scene_stage.dart`, `lib/ui/shop/dmi_growshop_screen.dart`, `lib/ui/shop/seedshop_screen.dart`, `lib/ui/comic/` (`GPT-G2`) und `tool/forbidden_words.txt`.
>
> **Aufgabe:**
> 1. **Kanonische Szenen-IDs (`lib/game/scene_manager.dart`):**
>    - Gleiche `SceneId` exakt an `docs/assets/SCENE_REGISTRY.md` an: `s01Growshop('S01_growshop')`, `s02Seedshop('S02_seedshop')`, `s03Wohnzimmer('S03_wohnzimmer')`, `s04SchlafzimmerGrowzelt('S04_schlafzimmer_growzelt')`, `s09JobLager('S09_job_lager')`, `s10Entsorgung('S10_entsorgung')`.
> 2. **Tap-to-Walk Charakter (`lib/game/walker_character.dart`):**
>    - Normierte 16:9-Lauffläche (Boden-Polygon/Walkbox pro Szene), Tippen auf freien Boden → Charakter läuft flüssig (Laufzyklus, `flipX` nach Richtung, leichte Tiefenskalierung); Tippen auf Hotspot/Tür/Gerät → Charakter läuft zum Zielpunkt, zeigt bei Bedarf kurze `ComicSpeechBubble`, und löst **erst bei Ankunft** den Interaktions-Callback aus (mind. `48×48 dp` Touch-Ziele!). Rendert geladene Charakter-Sprites aus `AssetRegistry` oder nahtlos einen gestylten 2D-Comic-Platzhalter im `ASSET_SPEC`-Look (`#3B2A20`).
> 3. **Vollbild-Welt-Bühne (`lib/game/world_scene_stages.dart` & `lib/ui/game/world_stage_screen.dart`):**
>    - Implementiere `WorldSceneStages` für `S03_wohnzimmer` (Startraum: Tablet → Academy, Notizbuch → Tagebuch, Tür → `S04` Schlafzimmer/Zelt, Wohnungstür → Stadt-Zielwahl `S01`/`S02`/`S09`/`S10`), `S09_job_lager` (Schicht starten/Status) und `S10_entsorgung` (KCanG-Überschuss > 50 g entsorgen) – **immer zuerst mit echten `AssetRegistry`-WebPs falls vorhanden, sonst stimmige 2D-Comic-Bühne im 16:9-Vollbild**.
>    - **Schlankes Comic-HUD auf `WorldStageScreen`:** Zeigt nur Ort/Karten-Shortcut, Coins, Uhrzeit/Speed, **Rucksack (Inventar)**, **Smartphone („GrowLink“)** und **Einstellungen**. **WICHTIGE REALISMUS-REGEL:** Zeige im HUD/Hauptraum **niemals** live Pflanzen-Gesundheit/Feuchte oder das alte gelbe Ausrufezeichen (`needsAttention`), solange kein aktiver Funksensor/Smart-Controller (`hasRemoteTelemetry`) im Zelt verbaut ist!
> 4. **Vollbild-`S01_growshop` & `S02_seedshop`:**
>    - Refaktoriere `DmiGrowshopScreen` (`S01`, 298 WebP-Assets) und `SeedshopScreen` (`S02`, 124 WebP-Assets) vom 200-px-Streifen-über-Liste zu einer **100 %-Vollbild-16:9-Comic-Szene** mit Tap-to-Walk: Theke / Regal / Demo-Zelt antippen → Charakter läuft hin → erst beim Ankommen öffnet sich ein schlankes **Comic-Kaufmenü-Drawer/Modal** mit dem Produktkatalog (alle bestehenden Katalog-/Kauf-Widget-Keys bewahren!).
> 5. **Tests:** `scene_and_registry_test.dart` auf kanonische `SceneId`s aktualisieren + `test/game/walker_and_world_stage_test.dart` (Tap-to-Walk Ankunft → Callback, Vollbild-S01/S02, HUD versteckt Fernwerte ohne Controller).
>
> **Harte Regeln:** Keine `_t()`-Aufrufe; fehlende neue ARB-Texte als dokumentierte Liste für `GPT-G5` + konfigurierbare Parameter/bestehende Keys bereitstellen; keine Wörter aus `tool/forbidden_words.txt` (inkl. `420`).
> **Pflicht-Abschluss:** Status von `GPT-G3` in §4 auf `GELIEFERT_REVIEW_OFFEN` setzen + Zeile in §7 anhängen.

---

### `GPT-G4` – Schlafzimmer/Growzelt (`S04`), „GrowLink“-Handy-Alarme & eBook-POV

- **Welle / Abhängigkeit:** Welle G, nutzt `lib/core/automation/` (`GPT-G1`) und `lib/ui/comic/` (`GPT-G2`).
- **In-Scope (exklusive Dateirechte):**
  - `lib/game/tent_interior_stage.dart` *(neu)*
  - `lib/ui/game/grow_room_screen.dart`
  - `lib/ui/phone/growlink_phone_sheet.dart` *(neu)*
  - `lib/app/reminder_service.dart`
  - `lib/ui/academy/academy_screen.dart`, `lib/ui/journal/journal_screen.dart`, `lib/ui/harvest/harvest_screen.dart`, `lib/ui/events/death_report_dialog.dart`, `lib/ui/events/offline_summary_dialog.dart`
  - `test/game/tent_interior_stage_test.dart`, `test/ui/phone/growlink_phone_sheet_test.dart` *(neu)*
- **Out-of-Scope:** `lib/core/**`, `lib/ui/comic/**`, `lib/game/scene_manager.dart`, `lib/l10n/*.arb`, `lib/app/my_app.dart`.

**Optimaler Prompt für ChatGPT (`GPT-G4`):**
> Du bearbeitest Task **`GPT-G4`** für **GrowCrafter Academy** gemäß `docs/implementation/MVP-Implementierungsplan.md` (§1, §3, §5, §6.B).
> Lies zuerst: `docs/assets/GEMINI_GROWSHOP_PRODUCT_SHEETS_PROMPT.md` (§A/§B 5 normierte Zelt-Zonen), `lib/core/automation/` (`GPT-G1`), `lib/ui/comic/` (`GPT-G2`), `lib/app/orientation_controller.dart`, `lib/app/reminder_service.dart`, `lib/ui/game/grow_room_screen.dart`, `lib/ui/academy/academy_screen.dart`, `lib/ui/journal/journal_screen.dart`, `lib/ui/harvest/harvest_screen.dart`, `lib/ui/events/death_report_dialog.dart` und `tool/forbidden_words.txt`.
>
> **Aufgabe:**
> 1. **Interaktives Schlafzimmer & Growzelt (`lib/game/tent_interior_stage.dart` & `grow_room_screen.dart`):**
>    - Ersetze das bisherige 90-%-Daten-Overlay über `GrowRoomGame` durch echte räumliche Zelt-Interaktion (`S04_schlafzimmer_growzelt`):
>      - **Stufe 1 (Schlafzimmer):** Das Growzelt steht geschlossen im Raum. Tippt der Spieler darauf, läuft der Charakter hin, Reißverschluss öffnet (`AudioCue.tentZip`) → Übergang zur **16:9-Zelt-Innenansicht**.
>      - **Stufe 2 (Offenes Zelt – exakt auf die 5 `GEM-01`-Zonen ausgerichtet):** `zone_ceiling` (AKF/Abluft), `zone_lamp` (Lampe + dynamisch gezeichnete Ratschenseile zur Deckenstange), `zone_pole_wall` (Clip-Fan, Thermo-/Hygrometer, Timer/Controller), `zone_floor_pots` (bis zu 3 Töpfe + visuell erkennbare Pflanzenphasen/Schadbilder), `zone_floor_utility` (Flaschen, Werkzeuge). Dynamische Kabelverbindungen zu den Ports sauber in Flutter/Canvas zeichnen.
>      - **Direkte Objekt-Interaktion statt Statistik-Wand:** Topf/Pflanze antippen → Fingerprobe-Kommentar in `ComicSpeechBubble` + kompaktes Comic-Aktionsmenü (`plantSeed`, Gießen, Düngen, Ernten, Entfernen); Hygrometer/Controller antippen → gezoomtes LCD-Geräte-Display; Lampe/Timer/Lüfter antippen → diegetische Gerätesteuerung; Rucksack-Equipment direkt in Zelt-Slots einbauen.
> 2. **In-Game-Smartphone „GrowLink“ (`lib/ui/phone/growlink_phone_sheet.dart` & `reminder_service.dart`):**
>    - Render im `ComicPhoneFrame`:
>      - **Ohne Funksensor/Smart-Controller im Zelt:** zeigt realistisch „Kein Funksensor / Smart-Controller gekoppelt – Zelt manuell prüfen!“ (plus optionalen manuellen Erinnerungswecker).
>      - **Mit verbautem Produkt (`met_t1_03`, `sem01_01/02`, `met_t2_04/t3_02` usw.):** zeigt ausschließlich die von dieser Hardware gelieferten Live-Werte + lässt jeden Alarmkanal einzeln an-/ausschalten, Min/Max-Schwellwerte, Cooldown & Ruhezeit konfigurieren.
>    - Ergänze in `ReminderController` / `LocalNotificationsScheduler` eine saubere `showSmartAlert(SmartAlertEvent)`-Methode (`POST_NOTIFICATIONS` auch hier nur bei explizitem Nutzer-Opt-in).
> 3. **Comic-Design & eBook-POV-Hochformat (`academy_screen.dart`, `journal_screen.dart`, `harvest_screen.dart`, `death_report_dialog.dart`, `offline_summary_dialog.dart`):**
>    - `AcademyScreen` im `ComicTabletFrame` im Landscape; **sobald der Nutzer die schriftliche eBook-Lese-POV (`_selectedUnit != null`) öffnet**, rufe `AppOrientationController.allowPortraitForEbook()`, beim Verlassen/Dispose sofort `restoreLandscapeAfterEbook()`.
>    - Style `JournalScreen` im `ComicNotebookFrame`, `HarvestScreen` & Dialoge im `ComicPanel`-Look (≥ 48 dp Touch-Ziele, bestehende Keys erhalten).
> 4. **Tests:** `test/game/tent_interior_stage_test.dart` und `test/ui/phone/growlink_phone_sheet_test.dart`.
>
> **Harte Regeln:** Keine `_t()`-Aufrufe; fehlende ARB-Texte sauber für `GPT-G5` ausweisen; keine Wörter aus `tool/forbidden_words.txt` (inkl. `420`).
> **Pflicht-Abschluss:** Status von `GPT-G4` in §4 auf `GELIEFERT_REVIEW_OFFEN` setzen + Zeile in §7 anhängen.

---

### `GPT-G5` – Zentrale DE/EN-ARB-Parität, Comic-Dialoge & Dokumentations-Sync

- **Welle / Abhängigkeit:** Welle G, startet direkt nach `GPT-G2`–`GPT-G4`.
- **In-Scope (exklusive Dateirechte):**
  - `lib/l10n/app_de.arb`, `lib/l10n/app_en.arb` *(und falls `GPT-G2`–`GPT-G4` markierte `TODO_ARB`-Stellen hinterlassen haben: deren Austausch gegen die neuen `AppLocalizations`-Getter in den UI-Screens)*
  - `docs/architecture/save_schema.md` (Schema v10 um `smartMonitor` & `characterId`-MVP-Stand ergänzen)
  - `docs/a11y.md` (Landscape-Comic-UI + eBook-POV-Ausnahme dokumentieren)
  - `docs/assets/ASSET_STATUS.md` (Szenen-IDs auf `S01`–`S10` gemäß `SCENE_REGISTRY.md` aktualisieren)
- **Out-of-Scope:** `lib/core/**`, `lib/app/my_app.dart`, `android/**`, `.github/**`.

**Optimaler Prompt für ChatGPT (`GPT-G5`):**
> Du bearbeitest Task **`GPT-G5`** für **GrowCrafter Academy** gemäß `docs/implementation/MVP-Implementierungsplan.md` (§3, §5, §6.B).
> Lies zuerst: alle offenen `TODO_ARB`/Parameter-Hinweise aus `GPT-G2`, `GPT-G3` und `GPT-G4`, `lib/l10n/app_de.arb`, `lib/l10n/app_en.arb`, `docs/architecture/save_schema.md`, `docs/a11y.md`, `docs/assets/ASSET_STATUS.md` und `tool/forbidden_words.txt`.
>
> **Aufgabe:**
> 1. **100 % ARB-Parität (`lib/l10n/app_de.arb` & `app_en.arb`):**
>    - Ergänze alle neuen Texte für `GPT-G2`–`GPT-G4` (1-MVP-Charakter + Vorschau-Hinweis, Tap-to-Walk-Hinweise, Raum-/Tür-Labels für `S03`/`S04`/`S09`/`S10`, Zelt-Reißverschluss & Fingerprobe-Sprechblasen, GrowLink-Handy-Alarme & fehlender-Sensor-Hinweis, eBook-POV-Hochformat-Hinweis) als saubere DE- und EN-Keys mit exakt gleichen Platzhaltern.
>    - Verdrahte evtl. verbliebene `TODO_ARB`/Fallback-Parameter aus `GPT-G2`–`GPT-G4` auf `AppLocalizations.of(context)!`. Stelle sicher: **0 `_t(...)`-Aufrufe, 0 fehlende EN-Keys, 0 Wörter aus `tool/forbidden_words.txt` (auch nicht in ARB-Kommentaren).**
> 2. **Dokumentations-Sync:** Aktualisiere `docs/architecture/save_schema.md` (v10 + `smartMonitor`), `docs/a11y.md` (Comic-Kontraste + Landscape/eBook-Orientierung) und `docs/assets/ASSET_STATUS.md` (`SCENE_REGISTRY.md` `S01`–`S10`).
>
> **Pflicht-Abschluss:** Status von `GPT-G5` in §4 auf `GELIEFERT_REVIEW_OFFEN` setzen + ausführliche Übergabezeile für `AGY-G6` in §7 anhängen.

---

## 7. ChatGPT-Status- & Übergabeprotokoll

*(ChatGPT hängt hier nach jeder erledigten oder aktualisierten Aufgabe genau eine Zeile an. Antigravity & Nutzer ergänzen die Abnahme.)*

| Datum | Task-ID | Neuer Status | Erzeugte / geänderte Dateien | Selbst-Check (JSON / Wortliste / Schema) | Offene Fragen / Hinweise an Nutzer & Antigravity |
|---|---|---|---|---|---|
| 2026-12-18 | `W3.3` (Game-SFX Runtime-Integration) | `IN_ARBEIT` | `lib/app/audio_service.dart`; `lib/game/walker_character.dart`; `lib/game/tent_interior_stage.dart`; `lib/ui/game/world_stage_screen.dart`; `lib/ui/game/grow_room_screen.dart`; `lib/app/my_app.dart`; zugehörige Tests; `docs/assets/AUDIO_INVENTORY.md` | Vierstimmige SFX-Wiedergabe, rotierende Footstep-Takes, Schritt-Events während des Walkers, Oberflächenzuordnung der aktiven MVP-Szenen, spezifische Cues für Pflanzenaktionen und Zelt-Zipper-Öffnen/Schließen umgesetzt. Regressionstests für Cue-Rotation, Wasser-Splash, Pflanz-Cue, Walker-Step-Events und Zelt-Schließen ergänzt. Quality-Run #772: Format erfolgreich; Analyze fand drei Compile-Fehler (inaktives S08-Enum, veralteter Test-Cue, fehlende Route-Namen für growLink/backpack); Korrekturen in diesem Commit. | Neuer Quality-/APK-Lauf nach diesem Commit erforderlich. Keine Nutzer-Hörprüfung: Runtime enthält keine `_OK`-Audiodateien. Korrektur Audio-Produktion: keine ElevenLabs-Nutzung und keine kostenpflichtige Generierung. Audio-Actions-Inventur in `docs/assets/AUDIO_INVENTORY.md` ergänzt; drei abweichende GitHub-Actions-Anzeigenamen auf `AUDIO · ...` vereinheitlicht (D-069). Vorhandene SFX-Importe: `audio-import-cc0-sfx.yml`, `audio-import-water-sfx.yml`, Quellen-Download `audio-download-cc0-sources.yml`, Kandidaten-Sammlung `audio-collect-review-candidates.yml`; kanonische QA über `tool/assets/process_audio.py`. Die Workflows `audio-build-original-music.yml` und `generate-music.yml` sind Musikpipelines und bleiben wegen Post-MVP-Scope unangetastet; ACE-Step bleibt wegen offener Modelllizenz ungeeignet für Freigabe. Für noch fehlende SFX wie Schritte, Zipper und Ernteschnitt zuerst vorhandene CC0-Quellen/Importpfade und deren Lizenznachweise prüfen; keine externe kostenpflichtige Generierung. |
| 2026-12-18 | `W3.3` (SFX-Voice-Pool) | `IN_ARBEIT` | `lib/app/audio_service.dart`; `test/app/audio_service_test.dart`; `docs/implementation/MVP-Implementierungsplan.md` | SFX-Wiedergabe auf vier unabhängige Low-Latency-Player umgestellt; Round-Robin-Allocator ergänzt, damit aufeinanderfolgende Schritte/UI-/Gameplay-Cues nicht mehr grundsätzlich den vorherigen Effekt stoppen. Tests für Round-Robin und ungültigen leeren Pool ergänzt. TDD-Test-Commit `5b58bbb`; Implementierung `fe3716e`. | `DEV · Quality Checks` #744 läuft noch; Android APK Build #304 läuft noch. Noch keine Geräte-/Hörprüfung: Runtime-Audioordner enthält keine freigegebenen SFX, daher ist die Änderung zunächst technische Überlappungsfähigkeit. Nach CI-Ergebnis ggf. Format-/Analysekorrektur. |
| 2026-12-18 | `W3.3` (Scope-Neupriorisierung) | `IN_ARBEIT` | `docs/implementation/MVP-Implementierungsplan.md`; `docs/assets/AUDIO_SPEC.md`; `docs/implementation/AUDIO_RADIO_IMPLEMENTATION_PLAN.md` | Nutzerentscheidung verbindlich übernommen: zuerst MVP-SFX für Animation, Bewegung, Interaktion, Pflanzen und Geräte; Voice Generation danach; Musik und komplexes Radio ausdrücklich Post-MVP. W3.3 und Audio-Startprompt entsprechend umgestellt. | Aktuell keine Hörprüfung erforderlich, bis ein konkretes SFX-Paket integriert und CI-/Build-geprüft ist. Bereits zuvor gestartete Radio-Generierungsläufe sind Altläufe; keine weiteren Radio-/Musik-Generierungen oder Playback-Arbeiten für den MVP starten. |
| 2026-12-18 | `W3.3` | `IN_ARBEIT` | `lib/app/radio_catalog.dart`; `test/app/radio_catalog_test.dart`; `tool/assets/verify_audio_checksums.py`; `tool/assets/test_verify_audio_checksums.py`; `.github/workflows/generate-radio-pack.yml`; `.github/workflows/generate-music.yml`; `docs/implementation/AUDIO_RADIO_IMPLEMENTATION_PLAN.md`; `docs/assets/AUDIO_INVENTORY.md`; `docs/assets/AUDIO_SPEC.md`; `docs/legal/licenses.md`; `docs/implementation/MVP-Implementierungsplan.md` | Radio-Katalog + No-Repeat-Rotation implementiert (`00da515`, Test-/Format-Fixes `c87719b`, `c96080c`, `94ecce4`). Checksum-Gate gibt seine Lizenzgrenze jetzt explizit aus (`37f9b2c` → absichtlich rot; `c00a504` → grün); `DEV · Asset Tool Tests` #267 erfolgreich: 256 Python-Tests, Alpha-Bounds-Report und Compile-Check. Flutter-Formatierung/Analyze für `c00a504` grün; vollständiger Quality-Run #742 (Flutter-Tests/Coverage/Guardrails) noch in Arbeit. Workflow-Doppeltrigger bereinigt (`b4c7004`); Lizenz- und Herkunftslücken dokumentiert (`651821c`, `8cfa8f1`, `4b11610`, `d083ecd`, `4e78460`, `0efc761`, `1d6fcd3`). Gemessene Audio-Größen und zwei laufende Radio-Batches dokumentiert (`741464b`, `305f0ff`); Night Shift als Melodic/Progressive Electronica klar von Afterglow (Downtempo/Trip-Hop) abgegrenzt (`87e09d4`). APK-Build #303 für den Radio-Katalog-Code-Commit `00da515` erfolgreich. | Zwei bereits ausgelöste 4-Job-Generierungsläufe laufen parallel (acht Jobs insgesamt); noch keine Artefakte verfügbar. Keine Audioinhalte freigegeben. Radio-Playback/Crossfade, SFX-Mixer, P0-Takes, per-file Lizenzzuordnung und Nutzer-Hörprüfung bleiben offen. |
| 2026-12-18 | `MAP-01` (Audit / Architektur-Gate) | `IN_ARBEIT` | `docs/assets/SCENE_REGISTRY.md`; `docs/assets/CITY_MAP_NAVIGATION_SPEC.md`; `lib/game/scene_manager.dart`; `lib/ui/game/world_stage_screen.dart`; `lib/game/world_scene_stages.dart`; `lib/app/my_app.dart`; `test/game/scene_and_registry_test.dart`; `test/game/world_scene_stages_test.dart` | Bestandsaufnahme gegen Registry und Hauptscreen-Integration: `WorldStageScreen` ist als Dashboard-Hauptscreen verdrahtet; der Map-Shortcut öffnet aktuell nur ein Bottom-Sheet; `SceneId` bildet sechs aktive IDs ab, während das kanonische Register zehn IDs enthält; kein freigegebenes Stadtbild ist als Runtime-Asset nachgewiesen. Keine IDs erfunden und keine Assets als freigegeben angenommen. | Vor UI-Fertigstellung: Quality-Gate wieder grün bekommen (aktueller Fehler außerhalb dieses Workstreams: Dart-Formatierung in `test/app/radio_catalog_test.dart` aus W3.3), kanonische SceneId-Abdeckung einschließlich S05–S08 technisch klären, Gemini-Masterbild generieren und vom Nutzer freigeben. Erst danach Hotspot-Koordinaten finalisieren. Keine Spieltest-Freigabe. |
| 2026-12-18 | `MAP-01` (Asset-Import-Vertrag) | `IN_ARBEIT` | `docs/assets/CITY_MAP_NAVIGATION_SPEC.md`; `docs/implementation/MVP-Implementierungsplan.md` | Assetpaket als globales World-Asset abgegrenzt; separate Import-Action statt `ASSETS · Process One Scene` festgelegt. Importvertrag definiert Drive-Ordnerquelle, Dateizuordnung, SHA-256-/Dimensions-/Alpha-Prüfung, Runtime-Konvertierung, `city_map_manifest.json`, LOD-Quadranten, pixelgenaue verlustfreie `l3_occlusion`-Maske und getrennte Night/Rain-FX-Layer. Dokumentiert, dass Importstatus keine visuelle oder Runtime-Freigabe bedeutet. | Benötigt wird ein dedizierter Google-Drive-Ordner mit den tatsächlichen Bilddateien und eindeutige Auswahl eines der zwei im Text genannten Master-/Quadranten-Sets. Die Bilddateien waren in der Unterhaltung nicht als Binär-Uploads auffindbar. Weitere Overlays können später ergänzt werden. Noch kein Code-Import, keine Runtime-Freigabe, keine Spieltest-Freigabe. |
| 2026-12-18 | `MAP-01` (Overlay-Sandwich + Manifest-Grundlage) | `IN_ARBEIT` | `docs/assets/CITY_MAP_NAVIGATION_SPEC.md`; `game_assets/scenes/city_map/city_map_manifest.json`; `game_assets/scenes/city_map/IMPORT_SUMMARY.md`; `docs/implementation/MVP-Implementierungsplan.md` | Sechs Overlay-Typen und Renderprioritäten dokumentiert; Chroma-Key nur für Magenta-Sheets/Occlusion, FX schwarz + `BlendMode.screen`; Tram-Schienen-Cleanup und verlustfreie pixelgenaue Occlusion festgelegt. Valides Manifest-Template mit elf Asset-Einträgen (Master, vier Quadranten, sechs Overlays), Sprite-Grid-Metadaten, Hash-/Dimensions-/Freigabefeldern angelegt. Import-Summary erstellt. Commits: `7d2d3ba`, `1f1a971`, `9d89ed3`. | Drive-Ordner-ID dokumentiert, aber kein Live-Drive-Download-Connector in dieser Sitzung verfügbar. Keine Quellbilder abgerufen; daher noch keine verifizierten Bildmaße, Hashes, Sprite-Zellgrößen oder Alignment-QA. Vor Runtime-Import Drive-Transfer aktivieren oder Dateien als Upload bereitstellen. Keine visuelle/Runtime-Freigabe und kein Spieltest. |
| 2026-12-15 | `INIT` | `ABGENOMMEN` | `docs/implementation/MVP-Implementierungsplan.md` | Plan v2 angelegt | Startbereit für Welle W0 (`W0.1–W0.4`, `GPT-01`, `GPT-02`). |
| 2026-12-16 | `GPT-01` | `ABGENOMMEN` | `game_assets/runtime/data/growshop_equipment_mapping.json`; `game_assets/runtime/data/starter_setup.json`; `docs/implementation/MVP-Implementierungsplan.md` | JSON-Syntax geprüft; 148/148 eindeutige Produkt-IDs; 35/35 Verbrauchsprodukte typisiert; 64 MVP-aktive Produkte nach T1/T9-Unlock-Referenzen; keine Treffer in `tool/forbidden_words.txt`; Starter-IDs kataloggültig, `price_coins`-Summe 317 (≤ 480), 183 Coins Reserve | Vom Nutzer und Antigravity abgenommen und in `W1.1`/`W1.2` (`GrowshopService`, `DmiGrowshopScreen`) produktiv eingebunden. `Gießkanne` als fehlender Katalogeintrag dokumentiert. |
| 2026-12-16 | `GPT-02` | `ABGENOMMEN` | `game_assets/runtime/data/seedshop_strain_mapping.json`; `game_assets/runtime/data/brand_registry.json`; `docs/implementation/MVP-Implementierungsplan.md` | JSON-Syntax geprüft; 34/34 eindeutige Produkt-IDs (19 Samen, 15 Klone); 17 spielbare feminisierte/Auto-Samen; 2 reguläre Samen gesperrt; 15 Klone mit `f1_and_legal_review_pending`; alle Simulationswerte in den Wertebereichen der vorhandenen `StrainDef`-Referenzen; 36 Registry-Einträge; keine Treffer in `tool/forbidden_words.txt` | Vom Nutzer und Antigravity abgenommen und in `W1.1`/`W1.2` (`SeedshopService`, `SeedshopScreen`, `MyApp`) produktiv eingebunden. Marken-/Legal-Review vor Release bleibt für `W5.1` vorgemerkt. |
| 2026-12-16 | `W1.1–W1.4` | `ABGENOMMEN` | `lib/core/academy/*`; `lib/core/economy/*`; `lib/core/state/save_migrator.dart` (v9); `lib/ui/shop/dmi_growshop_screen.dart`; `lib/ui/shop/seedshop_screen.dart`; `lib/ui/academy/academy_screen.dart`; `lib/ui/journal/journal_screen.dart`; `lib/ui/settings/backup_dialog.dart`; `lib/ui/debug/debug_menu_screen.dart`; `lib/app/my_app.dart`; `docs/balance_report.md` | Lokale CI-Checks (Format, Analyze, Unit-/Widget-Tests, Core-Coverage ≥ 90 %, `tool/check.dart`, 250 Python-Asset-Tests) bestanden | Welle W1 vollständig auf dem großen Datenmodell umgesetzt; `W0.4` 200-Seed-Report in `docs/balance_report.md` dokumentiert (Balance-Pass nötig: `perfect`/`solid` ~71 % Todesrate); API-30-Emulator-Boot-Race im Backup-Restore-Workflow offen. |
| 2026-12-16 | `GPT-04` | `GELIEFERT_REVIEW_OFFEN` | `docs/legal/legal_status.md`; `docs/legal/COMPLIANCE.md`; `docs/M3-simulation-status.md`; `docs/balance_report.md`; `docs/assets/ASSET_STATUS.md`; `docs/architecture/save_schema.md`; `docs/implementation/to-do-rework.md`; `docs/assets/ASSETS.md`; `docs/implementation/Nacharbeiten&Korrekturen.md`; `docs/implementation/MVP-Implementierungsplan.md` | Datumsabgleich gegen `legalStatusDate` 2026-12-10; Save-Schema v9 gegen `SaveMigrator.currentVersion` und `AcademyProgressState` geprüft; Balance-Report-Run/Workflow verlinkt; Asset-Tracker auf Gemini-MVP-Scope umgestellt; Markdown-Verweise korrigiert. Kein Code, keine JSON-Dateien, keine Workflows geändert. | Balance-Werte bleiben vorläufig (71,0 % / 70,5 % Todesrate bei `perfect`/`solid`); API-30/35-Backup-Restore weiterhin ohne erfolgreichen Nachweis; Gemini-Assets noch nicht als generiert/importiert/freigegeben behauptet. Nutzer-/Antigravity-Review erforderlich. |
| 2026-12-16 | `GEM-01`, `W3.3`, `W4.1`, `W4.2` | `IN_ARBEIT` / `ABGENOMMEN` | `docs/assets/GEMINI_GROWSHOP_PRODUCT_SHEETS_PROMPT.md`; `lib/app/audio_service.dart`; `lib/app/reminder_service.dart`; `lib/app/my_app.dart`; `lib/core/state/game_state*.dart`; `lib/ui/settings/settings_screen.dart`; `lib/ui/theme/academy_theme.dart`; `lib/game/*_scene_stage.dart`; `lib/ui/*`; `android/app/*`; `tool/assets/verify_audio_checksums.py`; `docs/a11y.md`; `test/ui/a11y_audit_test.dart` | Format, Analyze, komplette Flutter-Testsuite, Core-Coverage ≥ 90 %, `tool/check.dart`, Audio-SHA256 & Python-Asset-Tests bestanden; Play-Compliance `targetSdk = 36` mit `compileSdk = 37` für `flutter_local_notifications` | Offen beim Nutzer: Audio-Hörfreigabe (`_QA → _OK`) + fehlende P0-Takes (`tent_zipper`, Lüfter), manueller TalkBack-Gerätelauf (`docs/a11y.md`) sowie Generierung der 13 Growshop-Produkt-Batches nach `GEMINI_GROWSHOP_PRODUCT_SHEETS_PROMPT.md`. |
| 2026-12-16 | `G0` | `ABGENOMMEN` | `docs/implementation/MVP-Implementierungsplan.md` (v3) | Plan v3 inkl. Game-First 2D-Comic-Entscheidungen, `SCENE_REGISTRY.md`-Sync & Auslagerungspaketen `GPT-G1`–`GPT-G5` angelegt | Startbereit: `GPT-G1` & `GPT-G2` können sofort parallel an ChatGPT übergeben werden (Prompts in §6.B); danach `GPT-G3`–`GPT-G5` und gebündeltes Review/Build (`AGY-G6`). |
| 2026-12-16 | `GPT-G1` | `GELIEFERT_REVIEW_OFFEN` | `game_assets/runtime/data/smart_monitor_capabilities.json`; `lib/core/automation/smart_monitor_capabilities.dart`; `smart_monitor_config.dart`; `smart_monitor_evaluator.dart`; `lib/core/state/save_migrator.dart` (v10); `lib/core/state/game_state.dart`; `pubspec.yaml`; `test/core/automation/smart_monitor_test.dart`; `test/core/state/save_migrator_v10_test.dart`; `docs/implementation/MVP-Implementierungsplan.md` | Matrix-JSON aus Katalog-IDs aufgebaut; Konfigurations-/Evaluator- und Migrations-Tests hinzugefügt; Remote-Feed ausschließlich bei unterstützter installierter Hardware; Format/Analyze/Test lokal nicht ausführbar, CI nach Commit zu prüfen. | Repository-Audit am 16.12.2026 bestätigt: Smart-Monitor-Matrix, Pure-Dart-Core, Save-v10-Migration und die GPT-G1-Tests sind bereits auf `main` vorhanden. `test/core/academy/academy_progress_service_test.dart` enthält weiterhin feste Erwartungen an Save-Schema v9 außerhalb des GPT-G1-Datei-Scopes; Antigravity muss diese in AGY-G6 auf v10 synchronisieren. Keine lokale VM-/Flutter-Ausführung in dieser Umgebung; CI und Core-Coverage bleiben zu prüfen. Übergabe an Review; keine Abnahme behauptet. |
| 2026-12-16 | `GPT-G2` | `GELIEFERT_REVIEW_OFFEN` | `lib/app/orientation_controller.dart`; `lib/ui/comic/{comic_palette,comic_panel,comic_button,comic_speech_bubble,comic_device_frames}.dart`; `lib/ui/theme/academy_theme.dart`; Intro-/MainMenu-, AgeGate-, LegalNotice-, CharacterSelection- und Settings-Screens; `test/app/orientation_controller_test.dart`; `test/ui/comic/comic_widgets_test.dart`; `docs/implementation/MVP-Implementierungsplan.md` | Orientierung ist über injizierbare Plattformgrenze testbar; Comic-Panel/Button/Speech-Bubble/Device-Frames mit ≥48-dp-Zielgröße; neue Orientierungs-/Widget-/MVP-Charakter-Tests angelegt; CI-Format/Analyze/Widget-Tests noch nicht ausgewertet. | Repository-Audit am 16.12.2026 bestätigt: Orientierung-Controller samt Fake-Plattformtests, Comic-Komponenten, Theme sowie die Menü-/Onboarding-/Settings-Umbauten sind bereits auf `main` vorhanden. `test/ui/onboarding/character_selection_screen_test.dart` erwartet weiterhin die alte Drei-Preset-Auswahl und muss mit der festen ID `mvp_grower` synchronisiert werden (außerhalb GPT-G2-Datei-Scope). `AGY-G6` muss `lockLandscapeFullscreen()` am App-Einstieg aufrufen; die eBook-POV-Ausnahme bleibt Teil von GPT-G4. Kein `my_app.dart` verändert. Flutter-Format/Analyze/Widget-Tests konnten hier nicht ausgeführt werden; CI-Review erforderlich. |
| 2026-12-17 | `GPT-G5` | `GELIEFERT_REVIEW_OFFEN` | `lib/l10n/app_de.arb`; `lib/l10n/app_en.arb`; `lib/ui/onboarding/character_selection_screen.dart`; `docs/architecture/save_schema.md`; `docs/a11y.md`; `docs/assets/ASSET_STATUS.md`; `docs/implementation/MVP-Implementierungsplan.md` | JSON-Syntax geprüft; DE/EN-Key-Parität: 505/505; Platzhalter-Metadaten für dynamische Werte gespiegelt; `TODO_ARB` im Charakter-Screen ersetzt; Schema v10 gegen `SaveMigrator.currentVersion`, `GameState.smartMonitor` und `SmartMonitorConfig` abgeglichen; Szenen-Tracker auf kanonische `S10_entsorgung` korrigiert; neue ARB-Werte gegen `tool/forbidden_words.txt` geprüft. Flutter-Gen-L10n/Analyze/Widget-Tests konnten in dieser GitHub-only-Umgebung nicht ausgeführt werden. | Antigravity (`AGY-G6`): `flutter gen-l10n`, `dart format`, `flutter analyze` und Widget-Tests ausführen. Die übrigen sichtbaren Texte in `WorldStageScreen`, `TentInteriorStage` und `GrowLinkPhoneSheet` liegen außerhalb des GPT-G5-Datei-Scopes; die neuen ARB-Keys sind für die anschließende Verdrahtung vorgesehen. `player.characterId` wird als optionales `PlayerState.additionalFields`-Feld gespeichert; die bestehende Auswahl setzt `mvp_grower`; die sichtbare Charakterbezeichnung bleibt neutral (kein erfundener Eigenname). S10-Assets bleiben offen; S01–S04-Freigaben in `game_assets/` werden nicht als Runtime-Sync ausgegeben. Review erforderlich; keine Abnahme behauptet. |
| 2026-12-16 | `GPT-G4` | `GELIEFERT_REVIEW_OFFEN` | `lib/game/tent_interior_stage.dart`; `lib/ui/game/grow_room_screen.dart`; `lib/ui/phone/growlink_phone_sheet.dart`; `lib/app/reminder_service.dart`; `lib/ui/academy/academy_screen.dart`; `lib/ui/journal/journal_screen.dart`; `lib/ui/harvest/harvest_screen.dart`; `lib/ui/events/death_report_dialog.dart`; `lib/ui/events/offline_summary_dialog.dart`; `test/game/tent_interior_stage_test.dart`; `test/ui/phone/growlink_phone_sheet_test.dart`; `test/app/reminder_service_test.dart`; `test/ui/game/grow_room_screen_test.dart`; `docs/implementation/MVP-Implementierungsplan.md` | Zelt-Stage mit 16:9-Fallback, Laufanimation/Zip-Cue erst nach Ankunft, 5 Zonen & Canvas-Seile/Kabel; Zonen öffnen bestehende Pflanzen-/Geräteaktionen; GrowLink blendet Remote-Werte nur bei Hardware ein und speichert Kanal-/Grenz-/Cooldown-/Ruhezeit-Konfiguration; Notification-API fordert Berechtigung erst über explizites Opt-in an; eBook-POV-Orientierung und Comic-Frames ergänzt. Lokales Flutter/Dart fehlt. GitHub-Quality-Check für Commit `dfa16dc` stoppte ausschließlich an der Formatierung von `test/ui/phone/growlink_phone_sheet_test.dart`; Analyze/Tests wurden übersprungen. Die Formatkorrektur wurde in `926f246` committed; ein erneuter Workflow-Lauf ist für diesen Commit noch nicht sichtbar. | S01–S04 sind vom Nutzer für `game_assets/` freigegeben: 805 `_OK.webp`-Dateien (S01 298, S02 124, S03 294, S04 89). S03/S04 wurden in den jeweiligen Layer-Ordnern von `_QA.webp` nach `_OK.webp` umbenannt; die `assets_meta.json`-Freigabedaten sind synchronisiert. Keine Runtime-Kopien nach `game_assets/runtime/` im Rahmen dieses Tasks; Runtime-Sync bleibt separat. QA-Anchor-Hinweise bleiben dokumentiert, angewendete Ankerwerte unverändert. `licenseVerified=false` bleibt bis zur separaten Lizenzprüfung. `AGY-G6`: `MyApp` muss `onEnableSmartAlerts`/`onManualReminderChanged` mit `ReminderController` verbinden und `SmartMonitorEvaluator`-Events an `showSmartAlert` übergeben; Landscape-Lock am App-Einstieg setzen. `test/ui/game/grow_room_screen_test.dart` wurde auf Zeltöffnung nach Laufanimation und Zonen-Dialoge umgestellt. Fehlende DE/EN-ARB-Keys an `GPT-G5`: Schlafzimmer/Zelt/Reißverschluss/Laufhinweis, fünf Zonen, Fingerprobe, GrowLink-Sensorstatus/Alarmkanäle/Schwellwerte/Cooldown/Ruhezeit/manuelle Erinnerung, eBook-POV-Hinweis. Noch offen: vollständiger Sprite-Laufzyklus, gezoomtes LCD-Geräte-Display und direktes Drag-and-drop aus dem Rucksack. Review erforderlich; keine Abnahme behauptet. |
| 2026-12-16 | `GPT-G3` | `GELIEFERT_REVIEW_OFFEN` | `lib/game/scene_manager.dart`; `walker_character.dart`; `world_scene_stages.dart`; `lib/ui/game/world_stage_screen.dart`; `lib/ui/shop/dmi_growshop_screen.dart`; `lib/ui/shop/seedshop_screen.dart`; `lib/game/seedshop_scene_stage.dart`; `test/game/scene_and_registry_test.dart`; `walker_and_world_stage_test.dart`; `world_scene_stages_test.dart`; `docs/implementation/MVP-Implementierungsplan.md` | Kanonische SceneIds gegen `SCENE_REGISTRY.md`; Walker-Hotspots mit 48-dp-Mindesttrefferfläche und verzögertem Callback; S03/S09/S10-16:9-Stages mit AssetRegistry-Fallback; Shop-Kataloge als aufziehbare Vollbild-Drawer; Entsorgung nur mit `canDisposeSurplus` (muss >50-g-Grenze abbilden). Flutter-Format/Analyze/Tests noch nicht ausgewertet. | `WorldStageScreen` ist als Zielscreen implementiert, aber wegen GPT-G3-Out-of-Scope `lib/app/my_app.dart` noch nicht in `MyApp` verdrahtet; Endintegration durch `AGY-G6`. S03-Paket mit 294 freigegebenen `_OK.webp`-Assets ist unter `game_assets/scenes/S03_wohnzimmer/` integriert; Quell-Sheets und QA-/Integrationsmetadaten bleiben dort erhalten. Die Runtime-Übernahme nach `game_assets/runtime/` ist ausdrücklich separat. `AGY-G6` muss zusätzlich den veralteten Drei-Preset-Widgettest aus GPT-G2 auf `mvp_grower` aktualisieren. Nutzer-/Antigravity-Review erforderlich. |
| 2026-12-17 | `AGY-G6` (Teil 1) | `IN_ARBEIT` | `lib/app/audio_service.dart`; `lib/l10n/generated/*`; `lib/ui/comic/{comic_panel,comic_device_frames,comic_palette}.dart`; `lib/ui/onboarding/{age_gate_screen,character_selection_screen}.dart`; `lib/ui/game/grow_room_screen.dart`; `lib/ui/phone/growlink_phone_sheet.dart`; `lib/ui/events/death_report_dialog.dart`; Formatierung + Test-Sync (`audio_service_test`, `academy_progress_service_test`, `save_time_migration_test`, `game_state_test`, `character_selection_screen_test`, `comic_widgets_test`, `grow_room_screen_test`, `growlink_phone_sheet_test`, `a11y_audit_test`) | `flutter gen-l10n`, `dart format lib test`, `flutter analyze --no-fatal-infos` (0 Fehler/Warnungen), `dart run tool/check.dart` (0 Verstöße), `verify_audio_checksums.py` (40 SFX + 5 Musik), `491/491` Flutter-Tests, `93,7 %` Core-Line-Coverage (`4504/4806`) bestanden | `GPT-G1`–`GPT-G5` vollständig abgenommen und abgesichert. Offen für `AGY-G6` (Teil 2): `MyApp`-Endverdrahtung (`WorldStageScreen` als Hauptscreen, `AppOrientationController.lockLandscapeFullscreen()`, `mvp_grower` in `_characterPresetIds`, `SmartMonitorEvaluator` → `showSmartAlert`) sowie Runtime-Sync der bereits freigegebenen `S03`/`S04`-Assets nach `game_assets/runtime/`. |
| 2026-12-17 | `C01-VISUAL` | `GELIEFERT_REVIEW_OFFEN` | `lib/game/c01_character_sprite.dart`; `lib/game/walker_character.dart`; `game_assets/runtime/sprites/characters/C01_character-male/c01_character-male_full_front.webp`; `game_assets/runtime/manifest.json`; Character- und Walker-Tests | C01 wird als vollständige, transparente Frontansicht aus der vom Nutzer gelieferten Referenz gerendert; die 81 modularen Rig-Assets bleiben für spätere Animation erhalten. Walker-Größe folgt der Referenzproportion und einer 44-%-Bühnenhöhe. | Flutter-Format, Analyze, Tests und APK-Build nach Commit ausführen; Smartphone-Sichtprüfung durch Nutzer. Die zusätzlichen modularen Perspektiven und echte Gelenk-Animation bleiben separater Folgeumfang. |
| `C01-RIG-01` | G | ChatGPT | C01-Chroma-Key-/Kanten-QA, isolierter Zwei-Pass-Kandidatenexport aus sieben verlustfreien WebP-Mastern, Checkerboard-/Diagnosevergleich, Pivot-/Front-Overlay-Prüfung; 81 modulare Assets bis zur Kalibrierung gesperrt | `IN_ARBEIT` | 2026-12-18 |
| 2026-12-17 | `ANIM-A0-WALK` (Zwischenstufe) | `IN_ARBEIT` | `lib/game/c01_character_sprite.dart`; `lib/game/walker_character.dart`; `test/game/walker_and_world_stage_test.dart` | Phasengesteuerte C01-Gehbewegung an Tap-to-Walk angebunden; Test prüft sichtbaren Animationszustand während des Laufens und Rückkehr zum Standbild nach Ankunft. Quality-CI läuft; Android-APK-Build für Commit `d539a0b2` erfolgreich. Sechs externe Walkcycle-Konzepte F01–F06 dokumentiert; Alpha-Bounds-Messwerkzeug für 81 modulare Assets ergänzt. | Kein vollständiger Bein-/Armzyklus behauptet: Rig-Blueprint steht auf `renderReady=false`, Gelenke/Asset-Anker sind provisorisch; Frontalansicht hat keine unabhängigen linken/rechten Gliedmaßen und keine Front-Schuhpaare. Für finale A0-Abnahme müssen Lauf-Frames erzeugt/kalibriert und auf Gerät visuell geprüft werden. |
| 2026-12-17 | `ANIM-AUDIT` | `GELIEFERT_REVIEW_OFFEN` | `docs/implementation/MVP-Implementierungsplan.md`; `docs/assets/ASSET_SPEC.md`; `docs/product/ANFORDERUNGEN.md` | Animationsumfang über C01, Walker, S02-Loops, Pflanzenzustände und Equipment konsolidiert; Ist-/Soll-Abweichung C01-Laufzyklus dokumentiert; Prioritäten A0–A3, Runtime-Freigabetor, Reduced-Motion-/Lifecycle- und QA-Kriterien festgelegt. | Nachfolgende Zwischenstufe `ANIM-A0-WALK`: codebasierte Ganzkörper-Gehbewegung vorhanden, aber kein alternierender Bein-/Armzyklus. Rig-Blueprint bleibt bis Gelenk-/Pivot-Kalibrierung gesperrt. Verbindliche Frame-Anforderungen jetzt in `docs/assets/C01_WALK_CYCLE_SPEC.md`. Nutzer-/Antigravity-Review erforderlich. |
| 2026-12-17 | `AGY-G6` (Teil 2 – WorldStage, Smart Monitor & Runtime-Sync) | `IN_ARBEIT` | `lib/app/my_app.dart`; `lib/app/foreground_ticker.dart`; `lib/app/reminder_service.dart`; `test/app/my_app_navigation_test.dart`; `test/app/foreground_ticker_test.dart`; `test/app/reminder_service_test.dart`; `docs/implementation/WorldStageScreen-Integration.md`; `docs/implementation/MVP-Implementierungsplan.md` | `WorldStageScreen` ist die Dashboard-Route; Landscape-/Fullscreen-Lock gesetzt; Foreground-Ticker liefert committed State-Snapshots; Smart-Monitor-Evaluator ist an diese Snapshots gebunden und Smart Alerts bleiben bis zum expliziten Opt-in stumm; manuelle Zeltkontroll-Erinnerung nutzt eine eigene Notification-ID und wird beim Laden/Import eines Spielstands ohne erneute Berechtigungsabfrage wiederhergestellt; Tests decken Planung, Ablehnung und Restore ab. S03/S04-Runtime-Manifest enthält 294 + 89 freigegebene Einträge, alle 383 Pfade im Git-Tree vorhanden und `pubspec.yaml` bindet die Szenen rekursiv ein. CI fand zunächst einen ungenutzten Import, anschließend einen fehlenden Permission-Aufruf im optionalen Reminder-Interface; beide Befunde wurden korrigiert. Formatierung war im ersten Lauf erfolgreich; die Quality- und APK-Läufe für den letzten Stand müssen noch abgeschlossen werden. Analyze/Tests/Guardrails/APK noch nicht als bestanden behauptet. | Noch offen: grüne Quality-Checks und Android-APK-Build abwarten, danach S03/S04 auf Gerät im Landscape visuell prüfen. Backpack-/GrowLink-HUD-Shortcuts wurden im Teil 4 direkt verdrahtet; `canDisposeSurplus` wurde in Teil 3 an die gespeicherte 50-g-Schwelle gebunden. |
| 2026-12-18 | `AGY-G6` (Teil 3 – KCanG-Entsorgungsrouting) | `IN_ARBEIT` | `lib/core/legal/possession_policy.dart`; `lib/app/my_app.dart`; `test/core/legal/possession_policy_test.dart`; `test/game/world_scene_stages_test.dart`; `docs/implementation/MVP-Implementierungsplan.md` | Gemeinsame Pure-Dart-Auswertung `storedDryWeightFromSaveRecords` ergänzt: zählt nur `stored`/`completed`, bevorzugt `storedWeightGrams` und unterstützt den bestehenden Legacy-Fallback `dryWeightGrams`; MyApp aktiviert den S10-Hotspot erst oberhalb von 50 g. Tests für aktive Batch-Ausschlüsse, fehlerhafte Gewichte und tatsächlichen Hotspot-Callback ergänzt. Commits: `9a777b0`, `b773caf`, `a535357`, `0eccd42`. Tests lokal nicht ausführbar (GitHub-only); CI läuft nach Plan-Sync. | Offen: CI-Format/Analyze/Flutter-Tests und Android-APK für `0eccd421` abwarten; erst danach ggf. Gerätetest. Keine Save-Schema-Änderung. |
| 2026-12-18 | `AGY-G6` (Teil 4 – direkte HUD-Shortcuts) | `IN_ARBEIT` | `lib/app/my_app.dart`; `lib/ui/game/grow_room_screen.dart`; `lib/ui/shop/dmi_growshop_screen.dart`; `test/app/my_app_navigation_test.dart`; `docs/implementation/MVP-Implementierungsplan.md` | Backpack führt direkt in den Inventar-Tab des bestehenden `DmiGrowshopScreen` (großes `growshop_catalog.json`-/Mapping-Datenmodell, keine Legacy-`catalog.json`-Ansicht und kein neues Inventar); Inventarnamen werden sowohl aus Growshop- als auch Seedshop-Katalog aufgelöst. GrowLink führt über dieselbe `GrowRoomScreen`-Logik direkt in das bestehende `GrowLinkPhoneSheet`. `GrowRoomScreen.openGrowLinkOnEntry` öffnet die Sheet-UI einmalig nach dem ersten Frame. Navigationstest für beide HUD-Shortcuts ergänzt. Commits: `b0edae7`, `78f52b1`, `869a0ef`, `aefd811`, `bdaa35e`, `91de011`, `9c9aca2`, `c27ee6c`, `5385fed`. GitHub-only: lokale Flutter-Ausführung nicht verfügbar; CI/APK nach Plan-Sync prüfen. | Offen: Quality-Checks inkl. neuem Navigationstest und Android-APK abwarten. Keine Save-Schema-Änderung; bestehende Inventar- und GrowLink-Logik wiederverwendet. Smartphone-Test erst nach grüner CI/APK. |

### C01 Character Assets – Bestandsaufnahme (2026-12-18)

- [x] Runtime- und Quellbestand gegen Manifest und Git-Tree abgeglichen: 81 modulare WebP-Einzelassets + 1 vollständiger Front-Referenzsprite; 7 Master-Sheets und 81 freigegebene Quellkopien vorhanden.
- [x] Blueprint-Struktur geprüft: 17 vorläufige Gelenk-Landmarks, 10 Z-Layer, Perspektiven-Mapping und 81 Asset-Slots stimmen mit dem Runtime-Manifest überein; alle Slots bleiben deaktiviert.
- [x] Asset-Freigabe und Lizenzstatus getrennt dokumentiert: Runtime-Status approved, `licenseVerified=false`.
- [x] CI-Alpha-Bounds-Bericht technisch ausgewertet: 81/81 modulare Assets vermessen; 48 Gesichtsassets 120×90 px, 33 übrige Assets mit individuellen Abmessungen. Randberührung bei 34/48 Gesichtsassets links/rechts und 15/48 oben/unten dokumentiert (Prüfhinweis, kein Beweis für Clipping).
- [x] Alle 7 Master-Sheets visuell stichprobenartig geprüft und technisch vermessen: einheitlich 2720×1530 px (16:9); JPG-Quellen zeigen den dokumentierten Magenta-Chroma-Key-Hintergrund.
- [x] Full-Body-Referenz separat geprüft: `c01_character-male_full_front.webp` = 88×257 px, WebP-Extended-Header mit Alpha-Kanal; bleibt Runtime-Fallback. Maßstab im Spiel wird durch Widget-Größe bestimmt, nicht durch Blueprint-Canvas.
- [x] Repräsentative modulare Runtime-Sprites (Körper, Kopf, Gesicht) visuell geprüft: Alpha-Freistellung vorhanden; bei mehreren Stichproben ist ein grünlicher Kontursaum sichtbar und als Qualitätsprüfhinweis dokumentiert, nicht eigenmächtig retuschiert.
- [x] Alle 48 Face-Crops (16 Front, 16 Three-quarter, 16 Side) einzeln visuell geöffnet: kein eindeutiges Motiv-Clipping festgestellt; wiederkehrende grünliche bzw. rosafarbene Farbsäume an Augen-/Mundkonturen sichtbar. Alpha-Bounds-Randkontakt allein bleibt kein Clipping-Beweis.
- [ ] Nutzerentscheidung zur Behandlung der bereits freigegebenen modularen Exports: Farbsäume durch sauberen Alpha-Neuexport aus den Master-Quellen korrigieren oder den Bestand unverändert akzeptieren. Bis zur Entscheidung keine freigegebenen Quelldateien überschreiben oder retuschieren.
- [ ] Full-Body-Schärfe bei tatsächlicher Geräte-Ausgabegröße visuell prüfen; bei 480 px Zielhöhe würde die 88×257-px-Referenz rechnerisch ca. 1,87× hochskaliert.
- [ ] Anatomische Gelenkpunkte und per-Asset-Pivots gegen den freigegebenen Ganzkörper-Sprite visuell kalibrieren; danach erst Front-Overlay abnehmen.
- [ ] Keine Freigabe des modularen Renderers, bis alle Kalibrierungsschritte und Sichtprüfung abgeschlossen sind.

### C01 Chroma-Key-/Export-QA (2026-12-18)
- [x] Alle 48 Face-Crops visuell geprüft; keine eindeutige Motiv-Clipping-Stelle gefunden, aber wiederkehrende grünliche/rosafarbene Kantenartefakte an Augen-/Mundkonturen notiert.
- [x] Exportpipeline geprüft: `process_game_assets.py` unterstützt bereits `--keying-pipeline two-pass` und `--diagnostics-dir`; `two_pass_keyer.py` enthält Kanten-Despill und Diagnosepanels. Der CLI-Standard bleibt `legacy`; aus dem Runtime-Manifest ist das historische C01-Keying-Profil nicht rekonstruierbar.
- [x] Masterformat-Korrektur verifiziert: sieben verlustfreie `*_NEW.webp`-Master-Sheets (2720×1530 px) sind im Quellordner vorhanden; die früheren JPG-Konvertierungsvorlagen wurden entfernt. Das Quellmanifest und die Summary enthalten weiterhin historische `.png`-Pfadangaben und müssen separat synchronisiert werden; keine Master-Binärdatei wurde verändert.
- [x] Dedizierten Kandidatenworkflow `.github/workflows/assets-c01-two-pass-candidates.yml` auf die sieben WebP-Master umgestellt. Der Workflow kopiert den Charakterordner in ein isoliertes Workspace, führt `--keying-pipeline two-pass` mit Diagnosepanels aus und lädt Kandidaten/Checkerboards/Alpha-Bounds/Koordinatenplatte ausschließlich als Artefakt hoch.
- [x] Isolierten Kandidatenexport nach dem Workflow-Fix erfolgreich ausgeführt: Actions-Run #6 `50210347679` (Commit `db635542`), Artefakt `c01-two-pass-candidates-6` (ID `17188860677`, 11,7 MB); `processed=7`, `skipped=0`, `failed_sources=0`, `fail_frames=0`, `unwaived_fail_frames=0`; 81 `_QA.webp`, 81 Checkerboards je hell/dunkel, 7 Keying-Diagnosepanels, Alpha-Bounds-Bericht und Referenz-Koordinatenplatte erzeugt.
- [x] Alle 81 Kandidaten direkt gegen die vorhandenen 81 `_OK`-Exporte auf hellem und dunklem Checkerboard verglichen. Pixelvergleich der 81 A/B-Panels: **0 abweichende Pixel** auf beiden Hintergründen; Kandidaten sind visuell/pixelgenau identisch zum bisherigen Bestand. Damit ist kein messbarer Qualitätsgewinn oder Halo-Abbau belegt. Bestehende `_OK`-Assets bleiben unangetastet; Kandidaten werden nicht übernommen.
- [ ] Verlustfreien Vergleich mit den ursprünglichen PNG-Mastern nachholen, falls diese beschafft werden können; sie sind im aktuellen Git-Tree nicht vorhanden.

**Arbeitsregel:** Keine überschriebenen oder ersetzten C01-Freigaben ohne dokumentierten Bildvergleich und ausdrückliche Nutzerentscheidung. Der modulare Renderer bleibt bis Pivot-/Gelenkkalibrierung und Asset-QA gesperrt.
### C01 Rig – Alpha-Bounds-Messung

- [x] Asset-Inventar, Perspektiven und Z-Reihenfolge als Blueprint.
- [x] Generator/Validator und Regressionstest.
- [x] Automatische Alpha-Bounds-Messung für alle 81 modularen Assets.
- [ ] CI-Artefakt visuell auswerten und anatomische Pivot-/Anschlusskoordinaten kalibrieren.
- [ ] Front-Overlay gegen den freigegebenen Ganzkörper-Sprite abnehmen.
- [ ] Erst danach modularen Renderer und Idle/Walk-Rig freigeben.

Die Alpha-Bounds sind geometrische Transparenzmessungen und dürfen nicht als anatomische Gelenkpositionen verwendet werden.

---

## 5. Arbeitssteuerung über parallele Chats (verbindlich)

**Der MVP-Implementierungsplan ist die einzige Projektquelle der Wahrheit.** Es gibt keine zusätzlichen Workstream-Register, Statusdateien oder parallelen Backlogs. Jeder thematische Chat arbeitet direkt nach diesem Plan und meldet Änderungen hierher zurück.

### Regeln für jeden Arbeits-Chat

1. **Vor Arbeitsbeginn:** aktuellen Stand dieser Datei und die unmittelbar betroffenen Spezifikationen im Repository lesen. Bestehende Tasks, Entscheidungen, Pfade und Abhängigkeiten übernehmen; nichts bereits Erledigtes neu starten.
2. **Scope:** nur den zugewiesenen Themenbereich bearbeiten. Bei Überschneidungen zuerst Abhängigkeiten und Zuständigkeit im MVP-Plan prüfen; keine fremden Bereiche eigenmächtig ändern.
3. **Umsetzung:** konkrete nächste sinnvolle Arbeit selbstständig erledigen, soweit Repository-Zugriff und Auftrag es erlauben. Keine bloßen Planvorschläge liefern, wenn die Umsetzung möglich ist.
4. **Status:** nach jedem abgeschlossenen Arbeitspaket die betroffenen Zeilen in der Master-Status-Übersicht aktualisieren. Status und Datum nur anhand tatsächlich geprüfter Ergebnisse ändern. Keine Selbstabnahme: `ABGENOMMEN` nur nach den im Plan genannten Abnahmekriterien und erforderlicher QA/Freigabe.
5. **Rückmeldung:** am Ende jeder Arbeitseinheit im Chat kurz berichten: erledigt, geänderte Dateien/Commit, Statusänderung im MVP-Plan, offene Punkte/Blocker, nächster konkreter Schritt und ob eine Nutzerprüfung erforderlich ist.
6. **Kein Status ohne Repo-Sync:** Wenn ein Chat den Plan nicht direkt bearbeiten kann, liefert er einen fertig formulierten Update-Block mit Task-ID und genauer Änderung. Der Nutzer oder ein Chat mit Repo-Zugriff überträgt ihn in diese Datei. Nicht behaupten, der Plan sei aktualisiert, wenn das nicht geschehen ist.
7. **Testhinweis:** Den Nutzer erst dann zum Smartphone-/Spieltest auffordern, wenn der relevante Build/CI-Stand dafür geeignet ist. Immer genau sagen, was und auf welchem Stand getestet werden soll.

### Gemeinsames Statusformat

Die Master-Status-Übersicht oben bleibt maßgeblich. Zulässige Statuswerte:
- `OFFEN` – noch nicht begonnen
- `IN_ARBEIT` – Umsetzung läuft
- `REVIEW` – Ergebnis liegt zur fachlichen/visuellen Prüfung vor
- `INTEGRATION` – freigegebenes Ergebnis wird eingebunden
- `QA` – technische oder praktische Abnahme läuft
- `ABGENOMMEN` – Abnahmekriterien nachweislich erfüllt
- `BLOCKIERT` – konkrete externe Abhängigkeit verhindert Fortschritt
- `WARTET_AUF_NUTZER` – konkrete Entscheidung, Freigabe oder Sicht-/Hörprüfung fehlt

Bei jeder Statusänderung das Feld „Zuletzt aktualisiert“ auf das tatsächliche Änderungsdatum setzen. Bestehende spezifische Statuswerte in älteren Einträgen werden bei der nächsten Bearbeitung auf diese Werte normalisiert.

### Chat-Zuständigkeiten und Startprompts

Die folgenden Prompts jeweils als erste Nachricht in einem eigenen Chat verwenden. Der Chat muss zuerst den aktuellen Plan lesen; die nachstehenden Themenbeschreibungen ersetzen keine neueren Prioritäten im Plan.

#### 1. Audio: MVP-Sounds, danach Voice Generation, Musik erst Post-MVP

> Du bist für den Workstream Audio in GrowCrafter Academy zuständig. Lies zuerst den aktuellen `docs/implementation/MVP-Implementierungsplan.md` vollständig sowie die referenzierten Audio-Spezifikationen, Asset-Inventare und Lizenz-/Prüfdateien. Übernimm den tatsächlichen Ist-Stand; starte keine bereits erledigten Arbeiten neu.
>
> **Verbindliche Reihenfolge:** (1) MVP-Game-Sounds für Animationen, Charakterbewegung/Schritte, Pflanzenaktionen, UI- und Game-Interaktionen, Zelt, Geräte, Shops und Spielereignisse; (2) erst nach Abschluss dieses SFX-Pakets Voice Generation für Charaktere, Hinweise und Tutorials; (3) Musik und Radio ausschließlich Post-MVP. Das komplexe Radio-System ist kein MVP-Ziel und darf keine MVP-Aufgabe blockieren.
>
> Zuständigkeit im aktuellen MVP: P0-Game-SFX, erforderliche Audio-Runtime-Integration, überlappende One-Shots, minimale Prioritäts-/Cooldown-Logik, ausgewählte Geräte-/Ambience-Sounds, Audioformate, Ladeverhalten, Lautstärke/Lifecycle, Lizenznachweise und Hör-QA. Keine neue Musik-/Radio-Implementierung starten. Bestehende Musik-/Radio-Vorarbeiten nur dokumentieren und unangetastet als Post-MVP behalten. Erfinde keine Lizenzfreigaben.
>
> Arbeite die nächste sinnvolle MVP-SFX-Aufgabe konkret ab. Halte bestehende Task-ID `W3.3` bei, ergänze keine neue Verwaltungsstruktur. Aktualisiere nach jedem Arbeitspaket die betroffenen Statuszeilen und dieses Dokument direkt im GitHub-Repo. Berichte geänderte Dateien/Commit, Status, offene Punkte, Blocker und nächsten Schritt. Nutzer-Hörprüfung ausdrücklich als `WARTET_AUF_NUTZER` markieren; niemals selbst Hörfreigabe erteilen.

#### 2. Charaktere und Character Assets

> Du bist für Character Assets in GrowCrafter Academy zuständig. Lies zuerst den aktuellen `docs/implementation/MVP-Implementierungsplan.md` sowie alle referenzierten Character-Spezifikationen, Asset-Inventare und den C01-Rig-Blueprint. Übernimm den tatsächlichen Stand und die bestehenden Task-IDs.
>
> Zuständigkeit: kanonische Charakterdarstellung, Referenzsprites, Perspektiven, Asset-Auswahl und -Inventar, transparente Exporte, Größen/Canvas, Alpha-Bounds, Pivot-/Gelenk-Koordinaten, Z-Reihenfolge und eine belastbare Grundlage für spätere Animationen. C01 muss der freigegebenen Spielreferenz entsprechen. Modulare Rig-Teile nicht frei zusammensetzen oder als render-ready behandeln, solange der Blueprint bzw. die anatomischen Anker nicht ausdrücklich freigegeben sind.
>
> Arbeite die nächste sinnvolle Aufgabe aus dem MVP-Plan konkret ab. Vermeide doppelte Asset-Produktion und ändere keine fremden Workstreams. Synchronisiere nach jedem Arbeitspaket Status und Ergebnisse im MVP-Plan direkt im Repo oder liefere einen präzisen Update-Block. Berichte Dateien/Commit, Status, offene Punkte, Blocker und nächsten Schritt. Nutzer-Sichtprüfung als `WARTET_AUF_NUTZER` kennzeichnen.

#### 3. Animationen (Charakter, Pflanzen, Geräte und Ambiente)

> Du bist für Animationen in GrowCrafter Academy zuständig. Lies zuerst den aktuellen `docs/implementation/MVP-Implementierungsplan.md` und die referenzierten Animationsspezifikationen, insbesondere C01 Walkcycle, Rig-Blueprint und bestehende Animationstests.
>
> Zuständigkeit: MVP-Animationen für C01 (Idle und echter alternierender Walkcycle), Pflanzenwachstum, Gerätefeedback und ausgewählte Ambient-Loops. Priorisiere nach sichtbarem Gameplay-Nutzen. Nutze zuerst vorhandene Assets und codebasierte Tweens; produziere neue Frame-Serien nur, wenn der Plan sie vorsieht und die Bewegung damit erkennbar besser wird. Für C01 gilt die vorhandene Walkcycle-Spezifikation: gleiche Canvas/Proportionen/Bodenanker, klare Arm-/Beinalternation, Loop- und visuelle QA. Die 81 modularen Rig-Assets bleiben gesperrt, solange die dokumentierten Kalibrierungs- und Freigabeschritte offen sind.
>
> Arbeite die nächste priorisierte Aufgabe konkret ab. Aktualisiere nach jedem Paket die bestehenden Task-Status im MVP-Plan direkt im Repo oder liefere einen fertigen Update-Block. Trenne Konzept, erzeugte Frames, visuelle Freigabe, Runtime-Integration und CI-/Geräte-QA klar. Berichte Dateien/Commit, Status, offene Punkte, Blocker, nächsten Schritt und ob Nutzerprüfung erforderlich ist.

#### 4. Spielwelt, Stadtkarte und Szenen

> Du bist für Spielwelt, Szenen und Navigation in GrowCrafter Academy zuständig. Lies zuerst den aktuellen `docs/implementation/MVP-Implementierungsplan.md`, `docs/assets/SCENE_REGISTRY.md`, die Stadtkarte-Spezifikation und die relevanten WorldStage-/Szenen-Dokumente.
>
> Zuständigkeit: WorldStageScreen, begehbare Szenen, Szenenübergänge, Stadtkarte MAP-01, Hotspots und kanonische Scene IDs. Die WorldStageScreen bleibt der eigentliche Hauptscreen; die Stadtkarte ist ein zusätzlicher Navigationsscreen. Keine neuen Szenen-IDs erfinden, keine Navigation allein über Bildkoordinaten speichern und keine UI-Hotspots in das Hintergrundbild einbrennen. Beachte 16:9-Landscape, Touchflächen, Unlock-Status, Rücknavigation und vorhandene Shop-Routen.
>
> Arbeite die nächste priorisierte Aufgabe konkret ab und prüfe vor Änderungen die vorhandene Integration. Aktualisiere Task-Status und Fortschritt direkt im MVP-Plan im Repo oder liefere einen einfügbaren Update-Block. Berichte Dateien/Commit, Status, offene Punkte, Blocker, nächsten Schritt und den Zeitpunkt eines erforderlichen Spieltests.

#### 5. Gameplay, UI und technische Integration

> Du bist für Gameplay, UI und technische Integration in GrowCrafter Academy zuständig. Lies zuerst den aktuellen `docs/implementation/MVP-Implementierungsplan.md` sowie die direkt betroffenen Architektur-, Datenmodell-, UI- und Testdokumente.
>
> Zuständigkeit: Gameplay-Loops, Interaktionen, Screens, Daten-/Save-Anbindung, UI-Verhalten, technische Integration und Regressionstests. Halte dich an das große Datenmodell, die kanonischen IDs, das Comic-Designsystem und die bestehenden Task-Scopes. Änderungen an Core-Simulation, Save-Schema, CI oder fremden Modulen nur durchführen, wenn der Plan sie ausdrücklich zuweist oder die Abhängigkeit vorher geklärt wurde.
>
> Arbeite konkrete priorisierte Aufgaben ab, nicht nur Empfehlungen. Prüfe vorhandenen Code und Tests vor Änderungen. Synchronisiere nach jedem Arbeitspaket Status und Ergebnisse direkt in der Master-Status-Übersicht dieses MVP-Plans oder liefere einen präzisen Update-Block. Berichte Dateien/Commit, Tests mit tatsächlichem Ergebnis, Status, offene Punkte, Blocker und nächsten Schritt. Fordere keinen Smartphone-Test an, solange der relevante CI-/APK-Stand nicht geeignet ist.

#### 6. Projektstatus und MVP-Koordination

> Du bist der zentrale Koordinator für GrowCrafter Academy. Lies den aktuellen `docs/implementation/MVP-Implementierungsplan.md` und gleiche alle gemeldeten Chat-Ergebnisse mit dem Repository ab. Der MVP-Plan ist die einzige Aufgaben- und Statusquelle.
>
> Führe keine parallele Aufgabenliste ein. Ordne neue Meldungen bestehenden Task-IDs zu, aktualisiere Status und Datum nur bei belegten Änderungen und erkenne Abhängigkeiten oder widersprüchliche Änderungen zwischen Audio, Character Assets, Animation, Spielwelt und Gameplay. Fehlende Informationen als offen markieren, nicht erfinden. Prüfe bei Statusfragen auch den aktuellen GitHub-CI-/APK-Stand.
>
> Gib einen knappen, priorisierten Gesamtstatus aus: erledigt, aktuell in Arbeit, blockiert/wartet auf Nutzer, nächste empfohlene Schritte und ob ein Test durch den Nutzer sinnvoll bzw. bereits möglich ist. Schreibe bestätigte Statusänderungen direkt in diesen MVP-Plan zurück. Wenn ein Chat-Ergebnis nicht im Repo nachweisbar ist, kennzeichne es als gemeldet, aber nicht verifiziert.

### Wann ein Chat den MVP-Plan aktualisieren muss

Ein Update ist erforderlich, sobald ein Task begonnen, ein Arbeitspaket geliefert, ein Ergebnis verworfen/geändert, ein Blocker erkannt, eine Nutzerfreigabe benötigt oder ein Test bestanden/nicht bestanden wurde. Reine Zwischengedanken ohne Auswirkung auf Scope, Entscheidung oder Status benötigen kein Update.

### MAP-01 Workstream-Update (2026-12-18)
- Die bestehende Asset-Action bietet nun drei getrennte Quellen: `scene`, `characters` und `city_map`. Die Szenen- und Character-Zweige bleiben isoliert; der World-Import nutzt keine Scene-ID.
- Neuer Importer `tool/assets/import_city_map.py` mit eindeutiger Zuordnung der elf Asset-Keys, Bilddekodierung, 16:9-/Grid-/Vollbilddimension-Prüfung, SHA-256 und Runtime-Ausgabe (WebP/PNG, Magenta-Key nur für definierte Ebenen).
- Neuer Test `tool/assets/test_import_city_map.py` deckt vollständigen Import, Dry-Run, Chroma-Key, fehlende/mehrdeutige und unbekannte Quellen sowie falsches Master-Seitenverhältnis ab.
- Workflow veröffentlicht ausschließlich `game_assets/scenes/city_map/`; `visual_review` und `runtime_approved` bleiben false.
- Noch offen: erster echter Drive-Run, reale Quellmaße/Hashes, visuelle LOD-/Occlusion-/Pivot-QA und Runtime-Freigabe. Kein In-Game-Test angefordert.

### MAP-01 Update – Manifest, Summary und neue Animationen (2026-12-18)
- city_map_manifest.json um animation_overlays-Schema erweitert: Asset-IDs, Datei-/Hash-/Maßdaten, Grid/Frames/FPS/Loop, Pivot/Anchor, normalisierte Bounds, Layer/Sortierung und QA-Status.
- IMPORT_SUMMARY.md als verbindlichen menschenlesbaren Import-/QA-Bericht neu strukturiert; Status, Paketumfang, Manifest-Vorgaben, Import- und Freigabe-Gates dokumentiert.
- Einschränkung: aktueller Importer akzeptiert exakt elf Basisdateien. Neue Animationen dürfen erst nach Implementierung eines dynamischen animation_overlays-Importzweigs in denselben Importordner gelegt werden.

- Neue Animationen bleiben außerhalb des bestehenden elf-Dateien-Imports, bis der Importer um dynamische animation_overlays-Unterstützung erweitert ist.

### C01-Masterformat-Korrektur (2026-12-18)
- Die Konvertierungs-Action `ASSETS · Normalize C01 Master Sheets to WebP` ist erfolgreich durchgelaufen (Run `50192270422`). Alle sieben Master-Sheets wurden als verlustfreie WebP-Dateien mit identischer Auflösung und RGB-Pixeln erzeugt und verifiziert.
- Anschließend wurden die sieben JPG-Konvertierungsvorlagen aus `game_assets/sprites/characters/C01_character-male/` entfernt. Im C01-Quellordner sind damit nur noch WebP-Master sowie die separaten freigegebenen `*_OK.webp`-Runtime-Quellassets vorhanden.
- Manifest (`repo_master_format: webp_lossless`), Summary und Asset-Status dokumentieren WebP als alleiniges Masterformat. Runtime-Assets wurden nicht überschrieben.
- Keine In-Game-Prüfung erforderlich; dies ist eine Asset-Ablage-/Formatkorrektur.


| 2026-12-18 | `ANIM-A0-WALK` (Accessibility-/Lifecycle-Härtung) | `IN_ARBEIT` | `lib/game/c01_character_sprite.dart`; `test/game/walker_and_world_stage_test.dart` | C01-Idle-Animation respektiert jetzt `MediaQuery.disableAnimations` und `TickerMode`: bei Reduced Motion fällt Idle/Walk-Transform auf den statischen vollständigen Sprite zurück; bei deaktiviertem Ticker wird der Idle-Controller gestoppt. Regressionstest für Reduced Motion ergänzt. Commits: `d2488ca`, `3c51d7b`. | Echter alternierender 6-Frame-Walkcycle weiterhin offen: die vorhandenen F01–F06 sind nur externe Konzepte, keine versionierten Runtime-Frames. 81 modulare Rig-Assets bleiben gesperrt. Nächster Schritt: Frames aus der freigegebenen C01-Referenz produzieren und visuell/technisch prüfen; danach Renderer/Manifest und CI. Noch keine Nutzer-Geräteprüfung erforderlich. |


### Zentrale Koordinationsprüfung (2026-12-18)

**Geprüfter Repository-Stand:** `main` = `d4d2a1887a3b33b155b97076d43388699d875731`.

- **AGY-G6 / CI:** WorldStage-Hauptscreen, Landscape-Lock, Smart-Monitor-/Reminder-Verdrahtung, S03/S04-Runtime-Sync, S10-Entsorgungsrouting sowie Backpack-/GrowLink-Shortcuts sind laut den dokumentierten Implementierungen vorhanden. Gesamtintegration bleibt `IN_ARBEIT`. Quality-Run `50195566102` (Commit `7b6cb99`) hat Formatierung und Analyze bestanden; Flutter-Tests, Coverage, Asset-Tests und Guardrails waren bei der Prüfung noch nicht abgeschlossen. APK-Run `50195138236` (Commit `d2488ca`) war ebenfalls noch `in_progress`. Beide Läufe liegen vor dem aktuellen HEAD; kein grüner CI-/APK-Nachweis für den aktuellen Gesamtstand. Kein Smartphone-Test freigegeben.
- **W3.3 Audio:** SFX-Voice-Pool, Round-Robin, Walker-Step-Events und konkrete Interaktions-Cues sind implementiert; Runtime enthält weiterhin keine hörfreigegebenen Audio-Binaries. 40 SFX bleiben `_QA`, bei 30 älteren Takes ist die Herkunft ungeklärt. Die Audio-Actions-Inventur und die Vereinheitlichung der Workflow-Namen wurden zuletzt dokumentiert (Commits `85e374f`, `12d7097`, `d4d2a18`). Radio-Katalog-Code bleibt ausschließlich vorbereitende Post-MVP-Arbeit. In `AUDIO_RADIO_IMPLEMENTATION_PLAN.md` muss die Phasentabelle noch an die verbindliche Reihenfolge angepasst werden: MVP-SFX zuerst, Voice danach, Musik/Radio Post-MVP; die widersprüchliche Bezeichnung „Radio-MVP“ darf keine Release-1.0-Arbeit auslösen.
- **Character Assets / C01:** Bestandsaufnahme und WebP-Masterformat sind dokumentiert; 81 modulare Teile bleiben trotz technischer Manifest-Freigabe für den modularen Renderer gesperrt. Offene Entscheidungen: Farbsäume an C01-Exports, Schärfe des 88×257-Referenzsprites bei Zielgröße sowie Pivot-/Gelenk-Kalibrierung. Keine bestehenden `*_OK`-Assets überschreiben. Nächster Schritt ist ein isolierter Zwei-Pass-Keying-Kandidatenexport samt A/B-Diagnose aus den vorhandenen Mastern.
- **Animation:** Reduced-Motion-/Ticker-Lifecycle-Härtung und Regressionstest wurden ergänzt. Der echte alternierende 4–6-Frame-C01-Walkcycle bleibt MVP-Blocker; die sechs F01–F06-Konzepte sind keine Runtime-Frames. Erst saubere Referenz-/Exportfreigabe aus dem Character-Workstream, dann Frames, Fußanker-/Loop-QA, Renderer und CI. Pflanzen-/Gerätefeedback folgt danach; keine dekorativen Loops vor A0.
- **MAP-01 / Spielwelt:** Der isolierte Importer und Tests für elf Basisdateien sind vorhanden. Offen bleiben tatsächlicher Drive-Import mit realen Quelldateien, Dimensions-/Hash-Bericht, visuelle LOD-/Occlusion-/Pivot-QA und Nutzerfreigabe. Der Importer unterstützt noch keine dynamischen `animation_overlays`; diese daher nicht in den Basisimport mischen. Hotspots erst nach freigegebenem Master-Artwork finalisieren.
- **Gameplay / UI:** Keine parallele Neuentwicklung an `MyApp`, Navigation, Audio oder Stadtkarte starten. Bis zum grünen Gesamt-CI/APK nur vorhandene Spielabläufe gegen die Abnahmekriterien auditieren und konkrete Regressionsbefunde an AGY-G6 melden. Danach gezielter Geräte-/Gameplay-Test von Startscreen, Landscape, WorldStage, S03/S04, GrowLink, Backpack und S10.

**Nächste Reihenfolge:** (1) AGY-G6: Quality-/APK-Läufe auf dem aktuellen HEAD abschließen bzw. neu auslösen und Fehler beheben; (2) Character-Assets: isolierte C01-Exportdiagnose ohne Überschreiben; (3) Animation: echten C01-Walkcycle fertigstellen; (4) MAP-01: fehlende Quelldateien importieren und visuell abnehmen; (5) Audio: MVP-SFX-Quellen/Lizenzen und Runtime-Promotion abschließen; (6) erst danach Geräte-QA und nachgelagerte W4.3-Aufgaben.


### C01 Character-Assets QA – C01-QA-01 (2026-12-18)
- **Task-ID:** `C01-QA-01` · **Status:** `IN_ARBEIT` · **Commit:** `3f01ef9`.
- Neue isolierte Action `.github/workflows/assets-c01-two-pass-candidates.yml`: verarbeitet ausschließlich die sieben deklarierten JPG-Master in einem temporären Workspace über die vorhandene Two-Pass-Keying-Pipeline. Die existierenden Quellmaster, `*_OK`-Dateien, Runtime-Dateien und Produktionsmetadaten werden nicht verändert. Kandidaten werden als `*_QA.webp` exportiert; Diagnosepaket und helle/dunkle Checkerboard-Panels werden als Workflow-Artefakt (14 Tage) bereitgestellt. Kein automatischer Commit und keine Freigabe.
- **Exportlauf ausgeführt:** [ASSETS · C01 Two-Pass Candidate Export #2](https://github.com/MrLongNight/GrowCrafter_Academy/actions/runs/50197369665), Commit `39c64d9`. Erfolgreich: 7/7 JPG-Master verarbeitet, 81 isolierte `*_QA.webp`-Kandidaten, 81 helle/dunkle Checkerboard-Panels und 14 Diagnose-Dateien (7 JSON + 7 PNG); `failed_sources=[]`, `fail_frames=[]`, `unwaived_fail_frames=[]`. Zusätzlich bestand `DEV · Asset Tool Tests` (Run `50197369542`). Artefakt `c01-two-pass-candidates-2` (ID `17182566881`, 14 Tage Aufbewahrung). Alle Exporte liegen ausschließlich im Workflow-Artefakt/temporären Workspace; keine `*_OK`-, Runtime- oder Produktionsdatei wurde verändert.
- **Visuelle Erstprüfung:** Die hellen/dunklen Panels zeigen bei den geprüften Körper- und Gesichtsbeispielen keine großflächigen Magenta-Halos oder offensichtliche Löcher an den Silhouetten. Die Augen-/Brauenkandidaten wirken im Checkerboard-Screening sauber. Bei Mund-/Lippenvarianten bleiben farbige Antialias-Kanten sichtbar; ohne pixelgenaue Überlagerung mit dem passenden Kopf und vergrößerte Sichtprüfung ist nicht belastbar zu trennen, ob dies natürliche Lippenfarbe oder Keying-Restsaum ist. Daher keine pauschale Kantenfreigabe. Die 81 Kandidaten sind QA-only und nicht zur Übernahme freigegeben.

- **Alpha-/Kanten- und Größenbefund:** Alle 81 Kandidaten enthalten Alpha-Transparenz und wurden in hell/dunkel dargestellt. Die 48 Face-Parts sind als 120×90-Zellen exportiert; Körperteile liegen in individuellen, variierenden Bounds. Ein sauberer Checkerboard-Befund beweist weder anatomische Passung noch Lesbarkeit im zusammengesetzten Charakter bei 1920×1080 bzw. WorldStage-Zielhöhe. Dafür fehlt weiterhin ein kalibriertes Front-Overlay gegen den freigegebenen Ganzkörper-Referenzsprite.
- **Pivot-/Joints:** Keine Kalibrierung vorgenommen. Alpha-Bounds sind geometrische Sichtbarkeitsmaße, keine anatomischen Gelenkpunkte. `rig_blueprint.json` bleibt `renderReady=false`; 81 Asset-Anker bleiben nicht kalibriert und die 18 Gelenkpunkte bleiben Schätzwerte. Front-Overlay/Anschlussstellen sind deshalb nicht renderer-fähig. Die generischen Segmente und fehlenden unabhängigen linken/rechten Gliedmaßen begrenzen zusätzlich die Eignung als Walkcycle-Grundlage.
- **Runtime-/Lizenzstatus:** Kandidatenexporte wurden nicht in Runtime oder Manifest übernommen. Bestehende Ganzkörperreferenz bleibt der animationsbereite statische Fallback; neue modulare Kandidaten sind nicht animationsbereit. `licenseVerified=false` bleibt getrennt vom visuellen Importstatus und benötigt eine eigenständige Lizenzklärung.
- **Prüfergebnis / offene Punkte:** Two-pass-Export und Asset-Tool-Tests erfolgreich; Checkerboard-Erstprüfung bestanden ohne offensichtlichen großflächigen Keying-Fehler. Offen: vergrößerte Prüfung aller Mund-/Augenkonturen, Composite-Overlay am Front-Referenzsprite, anatomische Pivot-/Gelenk-Kalibrierung, Zielgrößenprüfung am vollständigen Charakter und separate Lizenzprüfung. Keine Selbstfreigabe und keine Runtime-Promotion.
- **Manifest-/Rig-Audit:** 81 Assets sind inventarisiert, aber alle 81 Blueprint-Anker stehen weiterhin auf `needs_alpha_bbox_calibration`; 18 Gelenkpunkte sind `provisional_reference_estimate`; `renderReady=false`. Die vorhandenen 9 Körperteile umfassen nur generische Arm-/Beinsegmente, nicht unabhängige linke/rechte Gliedmaßen; das Manifest kennzeichnet die Frontalansicht als partiell und die Perspektiven 3/4/Seite/Rücken als unvollständig. Alpha-Bounds dürfen nicht als anatomische Pivotpunkte missverstanden werden.
- **Referenz/Overlay:** Der Ganzkörper-Frontsprite bleibt der freigegebene visuelle Fallback. Ein Front-Overlay aus den modularen Teilen ist mangels verifizierter Pivot-/Gelenkwerte nicht belastbar und wird nicht als Renderer-Grundlage freigegeben.
- **Schärfe/Spielgröße:** Noch nicht bewertet; erforderlich ist ein visueller Vergleich des Kandidatenpakets in 1920×1080-Bühnenmaßstab und in tatsächlicher WorldStage-Skalierung (~44 % Bühnenhöhe), insbesondere Augen-/Mundkonturen.
- **Runtime-/Lizenzstatus:** Bestehende Runtime-Referenz ist im Runtime-Manifest als `approved` markiert, aber `licenseVerified=false`. Visuelle Importfreigabe und Lizenzprüfung sind getrennte Gates. Keine neue Runtime-Promotion.
- **Geänderte Dateien:** nur `.github/workflows/assets-c01-two-pass-candidates.yml` in diesem Paket; MVP-Plan wird mit diesem Statusnachtrag aktualisiert. Bestehende `*_OK`-Assets blieben unangetastet.
- **Offen/Nächste Schritte:** Action manuell starten und das Artefakt visuell auf Key-Halos, Augen-/Mund-Farbsäume, Checkerboard-Ränder und Zielgröße prüfen; danach Alpha-Bounds gegen die Ganzkörperreferenz überlagern und Gelenk-/Pivotkoordinaten anatomisch manuell kalibrieren. Erst nach Nutzerfreigabe dürfen ausgewählte QA-Kandidaten als neue freigegebene Assets übernommen werden.


### Gameplay-/UI-Audit (2026-12-18)

**Prüfumfang:** WorldStage-Hauptscreen/Landscape, Tap-to-Walk und Szenen-Hotspots, S03/S04-Runtime-Pfade, GrowLink/Smart Monitor, Backpack/Inventar, S10/50-g-Grenze, Pflanzen-/Geräteaktionen, Save-/Load-Anbindung, Trefferflächen/Comic-UI und vorhandene Accessibility-Tests.

- **Bestätigt im Code:** Dashboard baut `WorldStageScreen`; Startszene ist S03; Bedroom-Tür führt in den bestehenden S04-Grow-Room. Landscape-/Fullscreen-Lock wird beim App-Start aufgerufen. Tap-to-Walk begrenzt Ziele auf die begehbare Fläche und führt Hotspot-Aktionen nach Ankunft aus.
- **Bestätigt im Code:** GrowLink nutzt die bestehende `GrowRoomScreen`-/ `GrowLinkPhoneSheet`-Implementierung, Hardware-Capabilities und `GameState.smartMonitor`; Remote-Werte sind hardwaregebunden. Backpack nutzt `DmiGrowshopScreen` im Inventar-Tab und löst Namen über Growshop- und Seedshop-Katalog auf.
- **Bestätigt im Code:** S10 zählt ausschließlich gespeicherte/abgeschlossene Harvest-Batches; aktive Trocknungs-/Curing-Batches bleiben ausgeschlossen. Der Hotspot wird nur bei mehr als 50 g aktiviert und führt in den vorhandenen Harvest-Entsorgungsdialog. Kein neues Save-Schema.
- **Regressionstests vorhanden:** Orientation-Controller, Walker/Hotspot/Reduced-Motion, WorldSceneStages inkl. S10-Hotspot, Besitzgrenze, Backpack-/GrowLink-Navigation, Grow-Room-Pflanzenaktion und kompakter Accessibility-Audit.
- **P1-Abdeckungslücke:** Es gibt keinen eigenständigen vollständigen Widget-/E2E-Test für die gesamte WorldStage-Hauptscreen-Sequenz (S03 → S04 → Rückkehr, Shop-Routen und S10 mit realem Save-Datensatz). Die Einzelbausteine sind getestet; Integration über reale Save-Daten bleibt CI-/Geräte-QA-Aufgabe.
- **P2/offen:** Direkter Drag-and-drop-Transfer vom Backpack in Zelt-Slots fehlt weiterhin; Inventarinstallation und vorhandene Pflanzen-/Geräteaktionen funktionieren über die bestehenden UI-Flows. Kein zweites Inventar aufbauen.
- **Accessibility:** HUD-Buttons sind 52 dp; Walker-Hotspots besitzen Semantics-Labels und die Walker-Tests prüfen Reduced Motion. Der Geräte-TalkBack-Lauf und die manuelle Sichtprüfung bei 640×360/realer Display-Skalierung bleiben offen.
- **CI-/APK-Status:** Quality-Run `50197026105` war beim Audit noch `pending` auf SHA `35b8cd8`; der Main-HEAD war bereits `5d1c051`. Letzter erfolgreicher APK-Run `50195138236` ist auf `d2488ca` und damit veraltet. Kein grüner Gesamt-Nachweis für aktuellen HEAD; kein Smartphone-Test freigegeben.
- **Scope:** Keine Codeänderungen an `lib/app/my_app.dart`, Navigation, Save-Schema oder fremden Workstream-Modulen in diesem Audit. Es wurden nur Integrationsdokumentation und MVP-Statusprotokoll synchronisiert.

**Dokumentationsänderung:** `docs/implementation/WorldStageScreen-Integration.md` korrigiert die veralteten Angaben zu Backpack, GrowLink und S10 und beschreibt die tatsächlichen bestehenden Routen/Regressions-Tests. Der Workstream bleibt `AGY-G6 = IN_ARBEIT`, bis Quality Checks und APK auf demselben aktuellen Commit erfolgreich sind.

### C01 Asset-Inventur – Nutzerfreigabe (2026-12-18)
- **Task-ID:** `C01-QA-01-APPROVAL` · **Status:** `ASSET_INVENTORY_APPROVED / RIG_BLOCKED`.
- Der Nutzer hat ausdrücklich bestätigt: „Alle assets inventur C01 sind jetzt freigegeben.“ Gegenprüfung von `game_assets/sprites/characters/C01_character-male/assets_meta.json`: exakt **81/81 Inventur-Assets** sind mit `approval: approved` und `status: OK` geführt. Die Bestätigung ist damit für den vollständigen inventarisierten C01-Bestand dokumentiert.
- **Abgrenzung:** Diese Nutzerfreigabe hebt die visuelle/Inventurfreigabe der 81 vorhandenen Assets auf. Sie ersetzt nicht die technische Pivot-/Gelenkkalibrierung, die Renderer-Sperre oder die getrennte Lizenzprüfung. `rig_blueprint.json` bleibt `renderReady=false`; 81 Anker bleiben unkalibriert und 18 Gelenkpunkte provisorisch. Keine Freigabe des modularen Renderers.
- Die 81 neu erzeugten `*_QA.webp`-Kandidaten bleiben isolierte Diagnoseexporte und werden nicht automatisch als Runtime-Assets übernommen oder in bestehende `*_OK`-Dateien umbenannt. Siehe Exportartefakt aus Run `50197369665`.
- **Animationsübergabe:** Der freigegebene Ganzkörper-Frontsprite kann als visuelle Referenz/Fallback verwendet werden. Die modularen Teile sind noch keine verlässliche rig-basierte Animationsgrundlage, bis Pivots, Gelenke, Anschlussstellen und Composite-Front-Overlay kalibriert sind.
- **Geänderte Dateien:** nur dieser MVP-Plan-Eintrag; keine Asset-Binaries oder Manifest-Freigaben verändert. **Commit:** wird mit diesem Dokumentationsupdate erzeugt.
- **Nächster Schritt:** Pivot-/Gelenkkalibrierung gegen den Ganzkörper-Frontsprite beginnen; anschließend Front-Overlay und Zielgrößen-QA. Lizenzherkunft bleibt separat zu klären.


### C01 Pivot-Kalibrierung – Alpha-Bounds als Messgrundlage (2026-12-18)
- **Task-ID:** `C01-QA-02` · **Status:** `IN_ARBEIT` · **Workflow-Code-Commit:** `9bd17aa7a5738ceaf79000feaf5a17c6bdf9fd6b`.
- Die freigegebene 81er-Inventur und der bestehende Runtime-Bestand bleiben unverändert. Die vorhandene Messroutine `tool/assets/measure_c01_alpha_bounds.py` ermittelt ausschließlich die nichttransparenten Pixel-Bounds (inkl. Bildmaß und sichtbarem Pixelanteil); sie leitet ausdrücklich keine anatomischen Gelenk- oder Pivotpunkte ab.
- Die isolierte C01-Export-Action wurde erweitert: Sie erzeugt jetzt zusätzlich `build/c01-candidates/calibration/c01_alpha_bounds.json`, prüft automatisiert exakt 81 Datensätze und stellt sicher, dass jeder Eintrag den Status `not_inferred_requires_anatomical_review` trägt. Der Bericht wird zusammen mit den QA-Kandidaten als befristetes Workflow-Artefakt veröffentlicht.
- Der Push-Trigger umfasst die Workflow-Datei selbst, damit die Messung reproduzierbar auf GitHub Actions ausgeführt wird. Es werden weder Quellassets noch `*_OK`-Dateien, Runtime-Manifest oder Rig-Blueprint geschrieben.
- **Technischer Stand:** Die Blueprint-Prüfung bestätigt weiterhin `renderReady=false`, 81 nicht kalibrierte Asset-Anker und 18 nur geschätzte Gelenkpunkte. Der Frontal-Rig ist zudem inhaltlich partiell: unabhängige linke/rechte Arm- und Beinzeichnungen sowie ein Front-Schuhpaar fehlen. Alpha-Bounds sind daher nur die geometrische Vorstufe; anatomische Anschlussstellen müssen am Full-Body-Referenzsprite manuell visuell bestimmt werden.
- **Nächster Schritt:** Actions-Lauf abwarten, den erzeugten Bounds-Bericht und die zugehörigen Bilddateien auswerten, danach eine getrennte visuelle Kalibrierungsvorlage (Overlay/Anschlussstellen) erstellen. Keine Pivotwerte in `rig_blueprint.json` eintragen, solange die tatsächliche Anatomie nicht bildbasiert belegt ist. Keine Renderer-Freigabe und keine In-Game-Prüfung.


### C01-QA-02 – Alpha-Bounds-Auswertung (2026-12-18)
- **Status:** `PASS – Messbericht vollständig` · **Workflow:** [ASSETS · C01 Two-Pass Candidate Export #3](https://github.com/MrLongNight/GrowCrafter_Academy/actions/runs/50197975512) · **Commit:** `9bd17aa`.
- Workflow erfolgreich abgeschlossen: 7/7 Master verarbeitet, 81 isolierte QA-Exports, 81 Checkerboard-Panels, 14 Keying-Diagnose-Dateien sowie `c01_alpha_bounds.json` mit exakt 81 Runtime-Messdatensätzen. `process_result.json`: `processed=7`, `skipped=0`, `failed_sources=[]`, `fail_frames=[]`, `unwaived_fail_frames=[]`.
- Alpha-Bounds-Bericht validiert alle 81 Bilder; jeder Datensatz führt explizit `not_inferred_requires_anatomical_review`. Beispielmessungen: Torso 01 = 350×528 px, Pelvis 02 = 310×384 px, Oberarmsegment 04 = 164×316 px. Diese Werte beschreiben nur die sichtbare Alpha-Fläche und sind keine Gelenk-/Pivotpositionen.
- **Sichtprüfung des Artefakts:** Checkerboards von Torso, Pelvis, generischem Oberarm, Hosenbein und Kopf wurden vergrößert kontrolliert. In diesen Stichproben keine offensichtlichen großflächigen Magenta-Halos oder Transparenzlöcher; dunkle Konturen sind überwiegend konsistent mit der gezeichneten Outline. Mund-/Gesichtsvarianten zeigen weiterhin feine farbige Antialias-Kanten; ohne passgenaue Composite-Überlagerung ist keine endgültige Freigabe möglich. Dies ist eine Stichprobe, keine Vollfreigabe aller 81 Kandidaten.
- Artefakt `c01-two-pass-candidates-3` (ID `17183232597`, 11.4 MB, 14 Tage). Kein QA-Kandidat wurde in Runtime übernommen; kein `*_OK`-Asset, Manifest oder Blueprint verändert.
- **Rig-Entscheidung:** Die Inventurfreigabe bleibt bestehen, der modulare Renderer bleibt blockiert. Die Frontalansicht enthält weiterhin generische statt getrennt gezeichneter linker/rechter Arm-/Beinsegmente. Kein belastbarer Walkcycle-Rig aus diesen 81 Teilen ableitbar.

### C01-QA-03 – Referenz-Koordinatenplatte (2026-12-18)
- **Status:** `IMPLEMENTIERT – Workflow-Prüfung ausstehend` · Script-Commit `f1e650f` · Workflow-Commit `4e1f1d1`.
- Neues Tool `tool/assets/build_c01_reference_grid.py` erzeugt aus dem als approved geführten Full-Body-Frontsprite eine 1000×1000-Koordinatenplatte mit 10%-Raster, Pixelbeschriftung, Mittellinie und Groundline aus dem Blueprint. Das Bild dient der manuellen anatomischen Referenzierung; es setzt keine Gelenke oder Pivots und verändert keine Quelldatei.
- Die C01-Action veröffentlicht die Platte künftig zusammen mit Alpha-Bounds und isolierten QA-Exports. Der nächste Lauf muss Script-Ausführung und Artefaktinhalt bestätigen.
- **Nächster Schritt:** Koordinatenplatte gegen Ganzkörperreferenz prüfen und daraus ausschließlich manuell belegte Anschlussbereiche für Torso/Pelvis/Gliedmaßensegmente dokumentieren. Solange linke/rechte Gliedmaßen nicht getrennt vorliegen und kein Composite-Overlay visuell passt, bleiben alle Blueprint-Anker null, Gelenke provisorisch und `renderReady=false`. Keine In-Game-Prüfung.


### C01-QA-03 – Referenz-Koordinatenplatte (2026-12-18)
- **Status:** `PASS – Workflow und Artefakt geprüft` · Script-Fix-Commit `8d03c8d` · Retry-Trigger-Commit `38acb78`.
- Der erste Lauf `50198267054` scheiterte erwartungsgemäß an der Annahme, der Full-Body-Referenzsprite müsse selbst 1000×1000 px groß sein. Tatsächlich ist die freigegebene Datei eng auf den sichtbaren Inhalt zugeschnitten (88×257 px), während das Blueprint eine logische 1000×1000-Fläche vorgibt.
- Script korrigiert: proportionale `contain`-Skalierung auf die logische Blueprint-Fläche, horizontal zentriert und mit der Unterkante an der konfigurierten Groundline verankert. Es werden weder Quellbild noch Manifest oder Blueprint verändert; keine Gelenke/Pivots werden inferiert oder geschrieben.
- Retry-Workflow [ASSETS · C01 Two-Pass Candidate Export](https://github.com/MrLongNight/GrowCrafter_Academy/actions/runs/50198938106) erfolgreich. Artefakt `c01-two-pass-candidates-5`, ID `17182383170`, 11.7 MB, gültig bis 2027-01-01. Enthält Koordinatenplatte, Alpha-Bounds, isolierte QA-Exports und Checkerboard-Panels. `DEV · Asset Tool Tests` auf demselben Commit erfolgreich; `DEV · Quality Checks` wurde abgebrochen und ist damit kein grüner Qualitätsnachweis.
- **Sichtprüfung Koordinatenplatte:** 1000×1000-Raster, Mittellinie und Groundline korrekt sichtbar; Sprite proportional und vollständig innerhalb der Fläche platziert. Die Platte ist als visuelle Referenz brauchbar, aber kein Pivot-/Joint-Messnachweis. Die Koordinaten sind ab jetzt eine Grundlage für manuelle Anatomie-Review.
- Keine QA-Kandidaten nach Runtime übernommen; keine `*_OK`-Dateien, Manifestfreigaben oder Blueprint-Anker verändert. `renderReady=false`, 81 Anker unkalibriert, 18 Gelenkpunkte provisorisch. Frontal-Rig bleibt wegen fehlender unabhängig gezeichneter linker/rechter Arme und Beine sowie fehlendem Front-Schuhpaar strukturell unvollständig.
- **Nächster Schritt:** Referenzplatte und Alpha-Bounds assetweise zur visuellen Zuordnung tatsächlicher Anschlussbereiche nutzen. Erst danach Composite-Overlay erstellen und beurteilen. Keine Pivotwerte aus Alpha-Bounds ableiten; keine Renderer-Freigabe und keine In-Game-Prüfung.


### C01-QA-04 – Sichtprüfung der Frontal-Rig-Bauteile (2026-12-18)
- **Status:** `VISUELLE INVENTUR ERGÄNZT / PIVOT-KALIBRIERUNG BLOCKIERT` · Grundlage: isoliertes Artefakt `c01-two-pass-candidates-5` (ID `17182383170`).
- Checkerboard-Sichtprüfung der Body-Segmente 01–09 auf hellem und dunklem Hintergrund. Die sichtbaren Formen bestätigen die strukturelle Einschränkung des Front-Rigs:
  - Body 01: Fronttorso mit bereits integrierten Schulter-/Oberarmkonturen; kein neutraler Torso mit sauber getrennten Schulteranschlüssen.
  - Body 02: vordere Hose/Beckenpartie als zusammenhängendes Teil.
  - Body 03: Rückansicht des Oberkörpers.
  - Body 04/05: je ein generisch gezeichnetes Oberarm-/Unterarmsegment, nicht als anatomisch unterscheidbares linkes/rechtes Paar.
  - Body 06/07: je ein generisches Hosenbein-/Beinsegment; keine unabhängig gestalteten linken/rechten Gliedmaßen.
  - Body 08: einzelner Schuh; kein Front-Schuhpaar.
  - Body 09: rückwärtige Becken-/Hosenansicht.
- Daraus folgt: Ein Spiegeln der generischen Arm-/Beinteile würde eine nicht belegte anatomische Zuordnung erzeugen und kann asymmetrische Konturen/Details verfälschen. Die Teile lassen sich daher nicht seriös zu einem alternierenden 6-Frame-Walkcycle zusammensetzen. Kein Pivot aus diesen Stichproben abgeleitet.
- **Nächster Schritt:** Keine numerische Pivot-Kalibrierung auf Basis des aktuellen Frontalbestands. Stattdessen benötigte Asset-Ergänzung spezifizieren: getrennte linke/rechte Armsegmente, getrennte linke/rechte Beinsegmente und zweiter passender Frontschuh; außerdem neutraler Fronttorso mit definierten Schulter-/Hüftanschlüssen oder explizit dokumentierte Overlap-Regeln. Danach erst anatomische Anker und Composite-Overlay prüfen.
- Bestehende Ganzkörper-Frontreferenz und code-driven Bewegung bleiben Fallback. `renderReady=false`; Renderer bleibt gesperrt. Keine Runtime-Promotion, keine Manifeständerung, keine In-Game-Prüfung.


### MAP-01 – City-Map-Import auf kanonischen Szenenpfad (2026-12-18)
- **Status:** Importpipeline für 15 Assets angepasst; echter Drive-Import und CI-Nachweis noch ausstehend.
- Verbindlicher Zielpfad ist ausschließlich `game_assets/scenes/city_map/`. Das frühere `game_assets/world/city_map/`-Manifest und die dortige Summary wurden entfernt.
- `tool/assets/import_city_map.py` verarbeitet 15 deklarierte Assets: 5 Base/LOD, 7 dynamische Assets, 1 Occlusion-Maske und 2 Screen-FX. Die vier zusätzlichen Animationen müssen RGBA-Alpha enthalten; Magenta-Keying wird nicht auf sie oder die schwarzen Screen-FX angewendet.
- Die Action `.github/workflows/assets-process-one-scene.yml` veröffentlicht City-Map-Artefakte ausschließlich unter dem kanonischen Szenenpfad. Scene- und Character-Jobs bleiben unverändert.
- Regressionstests decken 15 Assets, Zielpfad, Dry-run, Alpha-/Keying-Trennung, 16:9-Master und fehlende/unerwartete Dateien ab.
- **Offen:** Unit-Tests in GitHub Actions ausführen; Drive-Download-Dateinamen gegen die 15 Manifest-Quelldateien abgleichen; Dry-run erfolgreich ausführen; danach Import, visuelle LOD-/Occlusion-Prüfung und separate Runtime-Freigabe. Die Metadaten enthalten bis zur Messung keine erfundenen Maße/Hashes/Bounds.


### MAP-01 – Korrektur der Google-Drive-Quelldateizuordnung (2026-12-18)
- **Befund:** Importlauf #89 lud 15 Runtime-Quellbilder plus eine zusätzliche Kontaktbogen-/Vorschau-JPG-Datei aus dem Drive-Ordner. Die 15 Quellbilder waren unter numerischen Zeitstempel-Dateinamen statt den logischen Manifestnamen abgelegt.
- **Verifiziert:** Workflow-Artefakt #89 wurde heruntergeladen und visuell geprüft. Die 5 Base-/LOD-Bilder, 3 dynamischen Magenta-Key-Sheets, Occlusion-Maske, 2 Screen-FX sowie 4 RGBA-Animations-Sheets sind anhand des Bildinhalts den 15 Asset-IDs zugeordnet. Die zusätzliche Datei `1797556934381.jpg` ist ein Kontaktbogen und kein Runtime-Asset.
- **Codekorrektur:** `tool/assets/import_city_map.py` kennt jetzt die 15 geprüften Drive-Dateinamen als explizite Aliase und ignoriert ausschließlich die bekannte Kontaktbogen-Datei. Unbekannte oder doppelte Bilddateien bleiben ein harter Fehler. Ein Regressionstest bildet genau den heruntergeladenen Dateibestand ab.
- **Commits:** Regressionstest `a0a0bf2`; Importer-Fix `5333b4f`.
- **Status:** CI-Läufe für den aktuellen Commit laufen. Der echte City-Map-Import wurde mit dem korrigierten Importer noch nicht erneut ausgeführt; technische Validierung und visuelle Freigabe bleiben bis zu diesem Lauf offen.

### C01-QA-05 – Produktionsbrief für sechs Full-Body-Walkcycle-Frames (2026-12-18)
- **Task-ID:** `C01-QA-05` · **Status:** `PRODUKTIONSBRIEF FESTGELEGT / FRAME-QUELLEN OFFEN`.
- Nach der visuellen Inventur der neun Frontal-Body-Segmente wurde der MVP-Pfad konkretisiert: sechs vollständige Frontansichten gemäß der bereits freigegebenen Walkcycle-Spezifikation statt eines vorgezogenen Ausbaus des unvollständigen modularen Rigs. Damit werden die fehlenden links/rechts-spezifischen Gliedmaßen und unkalibrierten Anschlussstellen nicht künstlich durch Spiegelung oder Schätzung ersetzt.
- `docs/assets/C01_WALK_CYCLE_SPEC.md` enthält jetzt die sechs konkreten Frame-IDs und Posen F01–F06, die konsistenten Canvas-/Alpha-/Bodenanker-Vorgaben, den QA-Ablagepfad sowie die Abnahmefolge. Die Lieferung soll als vollständige Figur je Frame erfolgen; bevorzugt verlustfreie PNG-Quellen mit Alpha, WebP erst im reproduzierbaren Export.
- Bestehende 81 Inventur-Assets bleiben unverändert und freigegeben. Keine Kandidaten erzeugt, keine `*_OK`-Dateien überschrieben, keine Runtime-Dateien oder Manifest-/Blueprint-Daten geändert. Das modulare Rig bleibt `renderReady=false`.
- **Geänderte Dateien:** `docs/assets/C01_WALK_CYCLE_SPEC.md`, `docs/implementation/MVP-Implementierungsplan.md`. **Spec-Commit:** `9c3bddfa24eeb11b86b2525f9f2d485c7c446094`; Plan-Commit folgt separat.
- **Nächster Schritt:** Sechs Full-Body-Frame-Quellen F01–F06 nach diesem Brief erstellen und zunächst ausschließlich als QA-Kandidaten prüfen. Erst nach Sichtfreigabe Runtime-Export und Renderer-Integration. Kein In-Game-Test, bis Quality-CI und Android-Build auf demselben Stand erfolgreich sind.

### MAP-01 – Korrektur der Atlas-Geometrie (2026-12-18)
- **Befund aus Importlauf #91:** Die 15 Drive-Quelldateien werden korrekt zugeordnet und heruntergeladen. Der Import scheiterte anschließend an einer falschen Annahme des Importers: Die drei magenta-gekeyten Objektbilder (`l2_traffic`, `l2_special_vehicles`, `l2_event_props`) sind gepackte Objektatlanten auf einer vollständigen 2720×1530-Leinwand, keine gleichmäßig gekachelten Frame-Grids. Insbesondere `l2_special_vehicles` ist deshalb trotz korrekter Quelle nicht durch 3×2 teilbar.
- **Korrektur auf main:** Die Teilbarkeitsprüfung gilt künftig ausschließlich für die vier RGBA-Animations-Sheets mit echten gleich großen Frames. Die drei Objektatlanten behalten ihre Objektanzahl-/Anordnungsmetadaten, erhalten aber `layout=packed_atlas` und keine erfundenen Frame-Abmessungen. Die Occlusion-Maske wird als `full_canvas` geführt.
- **Regressionstest:** Ergänzt wurde ein Test mit den realen 2720×1530-Maßen aller drei gepackten Objektatlanten. Der Test muss noch durch GitHub Actions bestätigt werden.
- **Status:** Codekorrektur committed; echter Importlauf #91 bleibt fehlgeschlagen und wird nicht nachträglich als erfolgreich gewertet. Nächster Nachweis ist ein grüner Asset-Testlauf und anschließend ein neuer manueller `ASSETS · Process One Scene`-Lauf. Technische Importfreigabe, visuelle Prüfung und Runtime-Freigabe bleiben bis dahin offen.


### GAMEPLAY & UI – CI-Nachprüfung und AUDIO-Abhängigkeit (2026-12-18)
- **Prüfgrundlage:** `main` zuletzt verifiziert auf `a0edd70106faa83e265a68d57e5c235c4e0373f4`; MVP-Plan-Blob vor diesem Nachtrag: `e2d8aeae4383557e3256b0802010635fff6cd0cc`.
- **Quality Checks:** Run [DEV · Quality Checks #816](https://github.com/MrLongNight/GrowCrafter_Academy/actions/runs/50206867941) auf SHA `998af8b8b4de54e17fc0022c00bfa8908ae9f418` ist fehlgeschlagen. Dart-Formatierung und Flutter-Analyse waren erfolgreich; der Unit-/Widget-Testschritt schlug fehl, daher wurden Coverage und Guardrails übersprungen. Der Lauf liegt nicht auf dem oben genannten Main-HEAD und ist kein gültiger Nachweis für dessen Qualität.
- **Konkreter Testfehler:** Einziger im Lauf ausgewiesener fehlgeschlagener Test: `test/ui/game/grow_room_screen_test.dart` – `emits tentZip, waterSplash and fanSwitch audio cues`. Im Test wird nach `tent-close` unmittelbar `tent-zone-lamp` angetippt, ohne das Zelt zuvor erneut zu öffnen. Der Lampen-Hotspot ist in geschlossenem Zustand nicht verfügbar. Das ist eine Testablauf-Korrektur im AUDIO-Workstream, keine bestätigte Gameplay-Runtime-Regression.
- **Abgrenzung:** GAMEPLAY & UI ändert diese AUDIO-eigene Testdatei nicht ohne Workstream-Abstimmung. `lib/app/my_app.dart`, Save-Schema und fremde Workstream-Dateien bleiben unangetastet.
- **Gameplay-Auditstatus:** Der zuvor dokumentierte Audit bleibt gültig; keine neue Gameplay-Codeänderung wurde vorgenommen. Die P1-End-to-End-Abdeckung der vollständigen WorldStage-/Save-Sequenz und manuelle Geräte-/TalkBack-Prüfungen bleiben offen. Backpack-Drag-and-drop bleibt P2 und ist keine Voraussetzung für die vorhandenen Inventar-/Pflanzabläufe.
- **Nächster Schritt:** AUDIO korrigiert den Testablauf (Zelt nach dem Schließen wieder öffnen, dann Lampenzone wählen) und lässt den fokussierten Test laufen. Danach muss AGY-G6 Quality Checks und APK auf demselben aktuellen integrierten HEAD erfolgreich nachweisen. Erst anschließend beginnt Gameplay-Geräte-QA; bis dahin keine Freigabe für Smartphone-Tests.


### AUDIO – Status des automatischen Kenney-Footstep-Imports (18.12.2026)

Der automatische Push-Run 50208748408 wurde gestartet, scheiterte jedoch beim Download des offiziellen Kenney-Impact-Sounds-Archivs mit HTTP 403. Der Importer, die Audioverarbeitung und die Importtests wurden nicht ausgeführt. Die Workflow-Downloadstufe wurde um Browser-User-Agent, offiziellen Kenney-Referer und Retry-Verhalten ergänzt. Der nächste Push-Lauf prüft diese Anpassung automatisch. Bis ein erfolgreicher Import mit Lizenzdatei, Hashes und 15 QA-Kandidaten nachgewiesen ist, bleibt der Import offen; es erfolgt keine Runtime-Übernahme und keine _OK-Freigabe. W3.3 bleibt IN_ARBEIT.


### AUDIO – Kenney-Import: Python-Abhängigkeiten ergänzt (18.12.2026)

Run 50209132215 lud das Kenney-Archiv erfolgreich und bestand den ZIP-Integritätstest. Die Verarbeitung brach danach mit `ModuleNotFoundError: No module named 'PIL'` ab, weil der Workflow die Asset-Python-Abhängigkeiten nicht installierte. Der Workflow installiert jetzt `tool/assets/requirements.txt` vor `process_audio.py` und reagiert bei Änderungen dieser Requirements-Datei ebenfalls automatisch. Kein Audioimport/Commit aus diesem Lauf; alle Assets bleiben QA-only. Quality-Run 50208958824 ist vollständig erfolgreich. W3.3 bleibt `IN_ARBEIT`.


### GAMEPLAY & UI – Accessibility-/WorldStage-Abdeckung und CI-Fortschritt (2026-12-18)
- **Repository-Stand:** `main` zuletzt über Commit `728bf35e8902f84dff0104aa126181d802d2c65e` geprüft. Der Vergleich ab `564c253` zeigt danach ausschließlich Änderungen an Kenney-Audio-Workflow/-Dokumentation und MVP-Plan; keine geänderten Dart-Produktions- oder Testdateien.
- **Quality Checks:** Run [DEV · Quality Checks #820](https://github.com/MrLongNight/GrowCrafter_Academy/actions/runs/50208958824) auf Commit `564c253852e8164aeaf29f9cbfda64534c3a5523` ist vollständig grün: Format, Analyze, Flutter-Unit-/Widget-Tests, Core-Coverage, Asset-Tool-Tests und Guardrails bestanden. Der zuvor fehlgeschlagene AUDIO-Test wurde in diesem Commit durch erneutes Öffnen des Zelts vor der Lampenzonen-Auswahl korrigiert. Da die drei nachfolgenden Commits keine Dart-Dateien ändern, ist der getestete Dart-Code in `main` unverändert; ein formal auf dem neuesten HEAD ausgeführter Quality-Run liegt jedoch nicht vor. APK-Nachweis für den neuesten HEAD bleibt offen.
- **Zusätzlicher Accessibility-Audit:** `test/ui/a11y_audit_test.dart` prüft 640×360 bei 1,3× Textskalierung für Home, Journal, Harvest, GrowRoom, Growshop, Seedshop, Academy, Settings und DeathReport. `WorldStageScreen` ist nicht Teil dieses Kompaktaudits. Der HUD-Code definiert 52×52-dp-Buttons und Tooltips, aber die Tests prüfen diese Maße und Semantics-Labels für Map/Backpack/GrowLink/Settings nicht explizit. Das ist eine konkrete P1-Testabdeckungslücke, keine reproduzierte Laufzeitstörung.
- **Konkreter Folgeauftrag innerhalb GAMEPLAY/UI:** Nach dem aktuellen Quality-/APK-Gate einen gezielten `WorldStageScreen`-Accessibility-/Compact-Widgettest ergänzen: 640×360, Textskalierung 1,3×, HUD-Button-Trefferflächen mindestens 48×48 dp, zugängliche Labels und keine Render-/Overflow-Exceptions; anschließend die HUD-Shortcuts einzeln auslösen. Keine Änderung an `lib/app/my_app.dart` erforderlich, sofern die Screen-Komponente isoliert getestet werden kann.
- **MAP-01-Abhängigkeit:** `WorldStageScreen._showMap` zeigt weiterhin ein Bottom-Sheet mit vier Zielen statt des separaten Stadt-Navigationsscreens. Dies ist bereits als MAP-01-Gap dokumentiert und gehört in den MAP-01-Workstream; GAMEPLAY/UI dupliziert diese Implementierung nicht.
- **Weiterer P1:** Vollständiger Save-basierter Ablauf S03 → S04 → Rückkehr und S10-Schwellenübergang bleibt als Integrationstest offen. P2 Backpack-Drag-and-drop bleibt nachrangig.
- **Arbeitsgrenze:** Bis Quality-/APK-Nachweis auf geeignetem integriertem HEAD nur Audit und Dokumentations-Sync; keine parallele Navigation, Save-Schema- oder fremde Workstream-Änderung.



### C01-RIG-01 – Zwei-Pass-Kandidatenpipeline auf WebP-Master umgestellt (2026-12-18)
- **Task-ID:** `C01-RIG-01` · **Status:** `IN_ARBEIT`.
- **Befund:** Die sieben kanonischen Masterdateien sind verlustfreie WebP-Dateien mit den erwarteten `*_NEW.webp`-Namen; Quellmanifest und Summary führen `.webp`. Die Kandidaten-Action wurde entsprechend umgestellt. Repository-Prüfung zeigt jedoch weiterhin sieben gleichnamige `*_NEW.jpg`-Dateien neben den WebP-Dateien. Diese JPG-Kopien sind nicht die Quelle des aktuellen Workflows und wurden nicht gelöscht oder verändert, da die Bereinigung nicht Teil der erteilten Freigabe war. Die sieben kanonischen WebP-Pfade wurden durch GitHub-Dateiabfragen bestätigt.
- **Geänderte Dateien:** `.github/workflows/assets-c01-two-pass-candidates.yml`; `tool/assets/requests/C01_TWO_PASS_CANDIDATES.request`; `game_assets/sprites/characters/C01_character-male/C01_character-male_manifest.json`; `game_assets/sprites/characters/C01_character-male/C01_character-male_summary.md`; `docs/assets/ASSET_STATUS.md`; `docs/implementation/MVP-Implementierungsplan.md`. Keine Bild-Binärdateien, `*_OK`-Assets, Runtime-Sprites oder Runtime-Manifest geändert.
- **Commits:** Workflow-Fix `db6355428559cafb0a38476f94b798e277c6afc3`; Request-Update `7b56268385d8e5bbc6ae05e92649210f555551d8`; A/B-Checkerboard-Erweiterung `08b572294fc3c220dce907313251f2a30e357cb2`; Manifest-Sync `524e70727ddb094ec8d301922b50bc44b4b4aaaf`; Summary-Sync `c7af7c10132d56c610c97839484664060a1bfd5a`; Asset-Status-Sync `710edacad6f66bb76b5ccbb76d7bd07e524333fd`; Zielgrößen-Preview-Workflow `e8f19a30743ac2c8d80f05d2458029850086ad8a`; Plan-Updates `17d0cf1746103b6f1d410b87d0eb348a9d46ad60` und `a7407da29f5062cfc5b2a52051e6a1d91f38849a`.
- **Prüfergebnisse:** Runs #6 `50210347679`, #8 `50210645202` und #9 `50210946285` erfolgreich; neuestes Artefakt `c01-two-pass-candidates-9` (ID `17188831446`, 12,3 MB). `process_result.json`: `processed=7`, `skipped=0`, `failed_sources=0`, `fail_frames=0`, `unwaived_fail_frames=0`. Artefakt #9 enthält 81 `_QA.webp`, 81 direkte A/B-Checkerboard-Panels, 7 Diagnosepanels, Alpha-Bounds, Referenz-Koordinatenplatte und 480-px-Zielgrößenpreview. A/B-Pixelvergleich über alle 81 Assets: Mean absolute RGB difference `0.0` auf hellem und dunklem Hintergrund; kein Pixelunterschied zwischen bestehendem `_OK` und neuem `_QA`. Die Zwei-Pass-Neuverarbeitung bringt gegenüber dem Bestand keinen messbaren Bildgewinn; Farbsäume werden dadurch nicht nachweislich behoben. Sichtprüfung der Gesichtspanels zeigt keine großflächigen Magenta-Halos oder Transparenzlöcher; einzelne diagnostisch markierte Kleinstkomponenten bleiben ohne Retusche als manuelle Prüfpunkte bestehen. Die Koordinatenplatte ist contain-fit und Groundline-ausgerichtet, jedoch kein anatomischer Pivotnachweis. Manifest und Summary wurden auf tatsächliche WebP-Quellpfade synchronisiert.
- **Pivot-/Gelenkstatus:** unverändert nicht kalibriert. Die 17 Gelenk-Landmarks bleiben `provisional_reference_estimate`, alle 81 Asset-Anker `null` / `needs_alpha_bbox_calibration`, `renderReady=false`, alle modularen Slots `enabled=false`. Alpha-Bounds und die Koordinatenplatte sind keine anatomische Pivotmessung.
- **Spielgröße/Schärfe:** Der freigegebene Full-Body-Sprite misst 88×257 px; bei der dokumentierten Ziel-Stehhöhe von 480 px ergibt sich eine Skalierung von ca. 1,87× und eine proportionale Breite von ca. 164 px. Run #9 erzeugte dazu die isolierte Vorschau `build/c01-candidates/calibration/c01_fullbody_reference_target_size.png` (164×480 px). Sichtprüfung: Gesamtsilhouette, Kleidung und Gliedmaßen bleiben erkennbar; Gesichts- und feine Konturdetails wirken bei 480 px sichtbar weich. Das ist eine proportionale Preview, kein Flutter-/WorldStage-Geräte-Screenshot. Der Renderer verwendet `FilterQuality.high`; die echte WorldStage-/Geräte-Sichtprüfung bleibt offen. Nutzerentscheidung erforderlich, ob die bestehende Referenz bei 1,87× Upscaling als Basis bestehen bleibt oder eine höher aufgelöste Referenz bereitgestellt wird.
- **Animationsübergabe:** Der Full-Body-Frontsprite `character_c01_full_front_reference` bleibt die einzige belastbare C01-Basis für statische Darstellung/Idle-Fallback. Die 81 modularen Assets sind trotz bestehendem Runtime-Approval nicht animationsbereit; es gibt keine freigegebenen Walkcycle-Frames F01–F06 und keine belastbaren modularen Gelenk-/Pivotwerte.
- **Offene Punkte:** (1) echte WorldStage-/Geräte-Sichtprüfung der Full-Body-Referenz bei ca. 480 px Zielhöhe; (2) anatomische Pivot-/Gelenkkalibrierung anhand vollständiger, passender Front-Ansichten; (3) Front-Overlay – derzeit durch fehlende links/rechts-spezifische Arme/Beine und Front-Schuhe blockiert; (4) getrennte Runtime- und Lizenzprüfung; (5) Walkcycle-Frames F01–F06 gemäß Animations-Workstream. Der Zwei-Pass-Export, 81er A/B-Checkerboard-Vergleich und Manifest-/Summary-Sync sind abgeschlossen.
- **Nächster Schritt:** Farbsäume an den unveränderten Augen-/Mundkonturen nicht per aggressiver Retusche entfernen. Ursache und möglicher Nutzen einer gezielten Kantenbehandlung müssen separat an einem isolierten, nachvollziehbaren Test belegt werden. Parallel bleibt die anatomische Pivot-/Gelenkprüfung blockiert, bis geeignete vollständige Front-Ansichten der fehlenden links/rechts-spezifischen Gliedmaßen und Schuhe vorliegen. Keine Pivotwerte schätzen, keine modularen Assets freigeben und keine `*_OK`- oder Runtime-Dateien ändern.

### C01-QA-05 – Übergabestatus CHARACTER ASSETS (2026-12-18)
- **Task-ID:** `C01-QA-05` · **Status:** `TEILWEISE TECHNISCH ABGESICHERT / VISUELLE UND ANATOMISCHE QA OFFEN`.
- **Verifizierte Kandidatenbasis:** Der erfolgreiche C01-Zwei-Pass-Workflow #5 (Commit `38acb78`, Run `50198938106`) stellt das Artefakt `c01-two-pass-candidates-5` (ID `17182383170`, 11.7 MB, gültig bis 2027-01-01) bereit. Es enthält isolierte QA-WebPs, 81 helle/dunkle Checkerboard-Panels, Keying-Diagnosen, Alpha-Bounds-Bericht und die 1000×1000-Referenz-Koordinatenplatte. Der vorherige QA-Lauf #3 dokumentiert zusätzlich `processed=7`, `skipped=0`, keine fehlgeschlagenen Quellen/Frames und 14 Diagnose-Dateien. Kein Kandidat wurde nach Runtime übernommen.
- **Kanten-/Gesichts-QA:** Die bestehende Sichtprüfung beschreibt bei Stichproben keine großflächigen Magenta-Halos oder Transparenzlöcher; feine farbige Antialias-Kanten an Mund-/Gesichtsvarianten bleiben sichtbar. Eine vollständige Einzelprüfung aller 48 Face-Crops und ein belastbarer A/B-Nachweis JPG gegen verlustfreie PNG-Master liegen nicht vor. Die sieben vorhandenen Master sind JPG; PNG-Master fehlen im Git-Tree.
- **Spielgröße:** Die bisherigen Checkerboards sind kein Nachweis der Lesbarkeit bei der tatsächlichen WorldStage-Ausgabegröße (ca. 44 % der Bühnenhöhe vor Tiefenskalierung). Eine dokumentierte Sichtabnahme dieser Zielgröße steht aus.
- **Pivot-/Front-Overlay:** Die Koordinatenplatte ist proportional auf 1000×1000 contain-fit und an der Groundline ausgerichtet; sie ist ausdrücklich kein Gelenk-/Pivot-Messnachweis. Die 81 Asset-Anker bleiben unkalibriert, die 17 Blueprint-Gelenkpunkte provisorisch und `renderReady=false`. Die vorhandenen Frontalteile besitzen keine getrennten linken/rechten Arm- und Beinpaare sowie kein Front-Schuhpaar; ein anatomisch belastbares Composite-Overlay lässt sich aus diesem Bestand nicht freigabefähig montieren. Keine Pivotwerte ergänzt.
- **Animationsübergabe:** Als statischer/Idle-Fallback ist ausschließlich der freigegebene Ganzkörper-Frontsprite `character_c01_full_front_reference` belastbar. Ein echter alternierender Walkcycle liegt nicht vor. Die 81 modularen Assets sind nicht animationsbereit; keine Runtime- oder Lizenzfreigabe wird aus diesem QA-Status abgeleitet. `licenseVerified=false` bleibt bestehen.
- **Geänderte Dateien in diesem Arbeitspaket:** nur dieser MVP-Plan-Eintrag. Keine `*_OK`-Dateien, Runtime-Dateien, Manifeste oder Blueprint-Koordinaten verändert.
- **Prüfergebnis:** Dokumenten-/Manifest-/Workflow-Audit gegen `main`; erfolgreicher Kandidatenlauf #5 und Artefaktmetadaten bestätigt. Die eigentlichen Binärbilder des GitHub-Artefakts konnten in dieser Prüfung nicht erneut pixelweise ausgelesen werden; daher keine neue Sichtabnahme behauptet.
- **Offene Punkte:** (1) vollständige visuelle Prüfung der 48 Face-Crops und Farbsäume, (2) Vorschau und Sichtprüfung bei echter Spielgröße, (3) manuelle anatomische Anschlussstellen anhand geeigneter vollständiger Referenzansichten, (4) Front-Overlay erst nach Ergänzung fehlender linker/rechter Rig-Teile, (5) Walkcycle-Frames F01–F06, (6) getrennte Runtime- und Lizenzprüfung.
- **Nächster Schritt:** keine numerische Pivot-Kalibrierung und kein Front-Overlay aus dem unvollständigen Rig erzwingen. Für den MVP zuerst sechs vollständige Front-Walkcycle-Frames aus derselben C01-Referenz nach `C01_WALK_CYCLE_SPEC.md` produzieren und visuell prüfen; modularen Rig-Ausbau separat blockiert lassen.


### C01-LICENSE-02 – Quellen- und Rechte-Gate für Walkcycle geklärt (2026-12-18)
- **Task-ID:** `C01-LICENSE-02` · **Status:** `IN ARBEIT – Nutzerfreigabe liegt vor; Produktionsweg/Technik offen`.
- **Manifestbefund:** Die Runtime-Referenz `character_c01_full_front_reference` ist als `source: user_supplied_reference` / `sourceFile: conversation_reference_front_view` eingetragen. Der Nutzer hat die C01-Assets bereits ausdrücklich freigegeben; diese Freigabe wurde im Projektgespräch bestätigt und wird nicht erneut angefragt. `licenseVerified=false` bleibt als separates Metadaten-/Nachweisfeld bestehen und darf nicht als Widerruf oder erneute Freigabesperre der bereits erteilten C01-Nutzerfreigabe interpretiert werden.
- **Konzeptbefund:** Die sechs in `docs/assets/C01_WALK_CYCLE_CONCEPTS.md` verlinkten F01–F06-Konzepte liegen nur auf externen NebulaCafe-URLs, sind nicht versioniert und besitzen keinen dokumentierten Einzel-Rechtenachweis. Sie werden als historisches Pose-Referenzmaterial markiert und ausdrücklich von Produktionsquelle, Pixelvorlage und Runtime-Import ausgeschlossen. Das entspricht der MVP-Quellenrichtlinie (Gemini; NebulaCafe/Game Asset Studio abgekündigt).
- **Dokumentationsänderungen:** `docs/legal/licenses.md` ergänzt um den offenen C01-Rechte-Gate; `docs/assets/C01_WALK_CYCLE_CONCEPTS.md` ergänzt um den Nicht-Produktionsstatus und Quellenwechsel. Keine Bilddatei, Runtime-Datei, Manifestfreigabe oder `licenseVerified`-Markierung geändert.
- **Prüfung:** Runtime-Manifest-Eintrag, Walkcycle-Konzeptdokument, Walkcycle-Spezifikation, MVP-Quellenrichtlinie und Lizenzregister direkt im Repository abgeglichen. Die sechs externen Konzeptbilder wurden nicht heruntergeladen oder als freigegeben behandelt.
- **Abhängigkeit / nächster Schritt:** Die Nutzerfreigabe für C01 liegt bereits vor; keine erneute Freigabe anfordern. Offen bleiben nur die technische Bereitstellung einer versionierten Referenz und die Erstellung der sechs Frames über den freigegebenen Gemini-Projektweg. Bis dahin keine externen Konzeptbilder verwenden, keine Runtime-Frames erzeugen und `licenseVerified` nicht ändern.


### C01-IMPLEMENT-02 – Bereits freigegebene _OK-Assets und Runtime-Integration bestätigt (2026-12-18)
- **Status:** `BESTAND BEREITS ERLEDIGT` für Asset-Promotion und Runtime-Sync; `ANIM-A0-WALK` bleibt für echten Walkcycle offen.
- **Direkte GitHub-Verifikation:** Quellverzeichnis `game_assets/sprites/characters/C01_character-male/`: 179 Einträge, davon exakt 81 `*_OK.webp`; Runtime-Verzeichnis `game_assets/runtime/sprites/characters/C01_character-male/`: 82 WebP-Dateien. Runtime-Manifest: 81 modulare Einträge plus 1 Full-Body-Referenz, alle `status: approved`; die 81 modularen Einträge zusätzlich `approval: approved`.
- **Implementierung im Flutter-Code:** `lib/game/c01_character_sprite.dart` lädt `c01_character-male_full_front.webp` aus Runtime und stellt Idle-/Reduced-Motion-Verhalten bereit. `lib/game/walker_character.dart` verwendet den Sprite im Tap-to-Walk-Flow und löst Hotspot-Aktionen erst nach Ankunft aus. `test/game/walker_and_world_stage_test.dart` deckt Bewegung, Footsteps, Hotspot-Ankunft und Reduced Motion ab.
- **Keine erneute Promotion:** Der neue Zwei-Pass-Export #9 ist für alle 81 Frames pixelidentisch zu den bestehenden `_OK`-Assets. Er wird daher nicht nochmals in `_OK` umbenannt und nicht als neue Runtime-Version dupliziert.
- **Echte Restarbeit:** Die 81 modularen Teile werden nicht ohne anatomisch kalibrierte Pivots montiert. Der vollständige alternierende F01–F06-Walkcycle benötigt sechs neue, konsistente Full-Body-Frames; die vorhandene codebasierte Ganzkörperbewegung bleibt ausdrücklich nur Fallback. Keine weitere Freigabe vom Nutzer erforderlich.


### CHARACTER ASSETS – C01 Walkcycle-Renderer vorbereitet (2026-12-18)
- **Umsetzung:** `C01CharacterSprite` unterstützt nun optional sechs geordnete Full-Body-Framepfade F01–F06. `WalkerCharacter` reicht diese Pfade an den Sprite-Renderer weiter; die Phasenberechnung ist auf einen 750-ms-Loop bei 8 FPS ausgelegt.
- **Fallback / Sicherheit:** Ohne exakt sechs Framepfade bleibt der freigegebene Full-Body-Referenzsprite samt bisheriger Zwischenbewegung aktiv. Reduced Motion gibt weiterhin den statischen Sprite aus. Die 81 modularen Assets und das Runtime-Manifest bleiben unverändert.
- **Regressionstest:** Ein Widgettest prüft die Auswahl aller sechs Frames in Spezifikationsreihenfolge. Die Änderung ist committed; ein zugehöriger Quality-Run wurde für die neuen Commits bislang nicht zurückgegeben.
- **Noch offen:** Es existieren weiterhin keine freigegebenen F01–F06-Bilddateien. Der Renderer ist daher vorbereitet, aber im Spiel noch nicht mit echten Walkcycle-Frames aktiviert. Erst nach Bildproduktion, Alpha-/Bodenanker-/Loop-QA und Sichtfreigabe werden Framepfade übergeben und Runtime-Dateien ergänzt.


### GAMEPLAY & UI – erneuter CI-/APK-Abgleich auf aktuellem Main (2026-12-18)
- **Repository-Stand:** `main` steht auf `f630d3d53ad4be507177901157770eae174d1497`. Seit dem vorherigen Gameplay-Audit wurden 55 Commits integriert. Die Änderungen betreffen u. a. MAP-01-Stadtatlas/-Importer, C01-Renderer und zugehörige Dokumentation; keine neuen Änderungen an den Gameplay-Routen `lib/app/my_app.dart`, `lib/ui/game/world_stage_screen.dart` oder den Save-/Besitzregeln sind im Vergleich enthalten. C01-Renderer und dessen Testdatei sind CHARACTER-ASSETS-Eigentum.
- **Quality-Gate aktuell rot:** Run [DEV · Quality Checks #835](https://github.com/MrLongNight/GrowCrafter_Academy/actions/runs/50233743991) auf `8ac62aae7fdb0545b4c8bdb07b3760b2211090be` scheitert bereits bei Dart-Formatierung in `test/game/walker_and_world_stage_test.dart`. Die CI meldet konkret, dass `dart format` diese Datei noch ändern würde; Analyze, Unit-/Widget-Tests, Coverage und Guardrails wurden deshalb übersprungen. Der Formatter-Diff betrifft Einrückung der `const frames`-Liste und eine zusätzliche Leerzeile. Diese Datei gehört CHARACTER ASSETS und wird von GAMEPLAY/UI nicht eigenmächtig geändert.
- **Folgeläufe:** Der spätere AUDIO-Importlauf #4 (Run `50233886165`, Commit `8e4deb3`) ist ebenfalls fehlgeschlagen, betrifft aber den AUDIO-Workflow. Für den aktuellen HEAD `f630d3d` liegt kein erfolgreicher Quality-Run vor.
- **APK-Gate:** Der jüngste in den letzten Actions-Runs sichtbare erfolgreiche Android-Build #335 (Run `50216409407`) lief auf dem älteren SHA `4d2d3bb2ddba03c0a94ebcce18285a6a3cf3a86b`; kein APK-Nachweis für den aktuellen integrierten HEAD. Damit ist das kombinierte Quality-/APK-Gate weiterhin nicht erfüllt.
- **Gameplay-Testabgleich:** `test/app/my_app_navigation_test.dart` prüft bereits neue Spielnavigation, Einstellungen, Backpack-Inventar und GrowLink-Shortcut. `test/core/legal/possession_policy_test.dart` prüft die gespeicherte Trockengewichtsaggregation isoliert (stored/completed zählen, drying/curing nicht) sowie die 50-g-Grenze. `test/game/world_scene_stages_test.dart` prüft den S10-Hotspot separat. Es fehlt weiterhin der durchgehende Integrationstest, der einen echten Save-/GameState-Datensatz über die S10-Schwelle in den WorldStage-Hotspot-/Entsorgungsflow führt; ebenso fehlt der S03→S04→Rückkehr-Ablauf mit persistiertem Zustand. Dies sind getrennte Abdeckungsdefizite, keine bestätigten Laufzeitfehler.
- **Nächster Schritt / Zuständigkeit:** CHARACTER ASSETS korrigiert die Formatierung seiner eigenen Testdatei und stellt einen grünen Quality-Run her; AGY-G6 weist anschließend Quality Checks und APK auf demselben aktuellen integrierten HEAD nach. GAMEPLAY/UI setzt bis dahin Audit/Dokumentations-Sync fort und beginnt danach mit dem WorldStage-Accessibility-Test sowie der save-basierten Integrationsabdeckung. Keine Änderungen an fremden Testdateien, `my_app.dart` oder Save-Schema vor dem Gate.

---

### Zentrale Koordinationsprüfung je Workstream (2026-12-18, 06:42 CET)

**Geprüfter Code-Stand vor den anschließenden reinen Koordinations-Doku-Commits:** `main` = `d2e0058720c1da65405ccc658c51bf23c4907b21` (05:41:30 UTC). Für diesen Code-Stand gibt es keinen erfolgreichen Quality- oder APK-Lauf; die nachfolgenden Commits dieses Abschnitts ändern ausschließlich den MVP-Plan.

#### Gemeinsames Integrations-Gate
- **Quality:** Run `50233743991` / #835 auf `8ac62aae` scheitert an `dart format` in `test/game/walker_and_world_stage_test.dart`. Analyze, Tests, Coverage und Guardrails wurden übersprungen. Die Datei ist auf dem geprüften Main weiterhin nicht formatiert. Zuständig ist CHARACTER ANIMATION / C01, nicht Gameplay.
- **APK:** Jüngster erfolgreicher Android-Build #335 (`50216409407`) lief auf dem älteren Commit `4d2d3bb2`; Build #331 auf `8865e7ef` wurde abgebrochen. Kein APK-Nachweis für den aktuellen Main.
- **Folge:** Zuerst Character-Formatfix committen, danach Quality vollständig grün bekommen. Anschließend AGY-G6 Quality und APK auf demselben aktuellen HEAD nachweisen. Bis dahin kein Smartphone-Test.

#### AUDIO – W3.3
- Kenney-Importlauf #4 (`50233886165`) hat das offizielle Archiv geladen, 15 Footstep-Quellen importiert, technische QA bestanden und Provenienz an 15 QA-Datensätze angehängt. Der Commit-Schritt scheiterte an einem Tab am Ende von Zeile 1 in `game_assets/audio/sfx/KENNEY-IMPACT-SOUNDS-LICENSE.txt` (`git diff --cached --check`). Das Normalisierungsskript entfernt den Tab derzeit nicht korrekt.
- **Nächster Schritt:** Whitespace-Normalisierung so korrigieren, dass echte Tabs und Leerzeichen entfernt werden; Lizenzdatei prüfen; Import-/Commit-Workflow erneut ausführen. Die 15 neuen Dateien bleiben QA-Kandidaten, keine `_OK`- oder Runtime-Freigabe. Danach weitere P0-SFX ergänzen: Zipper/Stoff/Klett, Clip- und Rohrlüfter mit Stufen, Controller-Relais/Piep, Wasser-Segmentierung, Schere/Ernte und Dünger-Dosierung. Voice erst nach vollständiger SFX-QA; Radio/Musik bleiben Post-MVP.

#### CHARACTER ANIMATION / C01
- Die 81 modularen C01-Assets und der Full-Body-Referenzsprite sind bereits im Repository/Runtime vorhanden und im Projektverlauf vom Nutzer freigegeben. Keine erneute Freigabe anfragen und keine bestehenden `_OK`-Assets überschreiben.
- Der Renderer unterstützt sechs optionale Full-Body-Walkcycle-Frames; die tatsächlichen F01–F06-Bilddateien liegen noch nicht als versionierte, runtime-fähige Assets vor. Bis dahin bleibt der bisherige Ganzkörper-Tween der Fallback und erfüllt den echten alternierenden Walkcycle nicht.
- **Nächster Schritt:** Zuerst `test/game/walker_and_world_stage_test.dart` mit Dart Formatter korrigieren und committen, damit Quality-CI weiterlaufen kann. Danach sechs konsistente Full-Body-Frames gemäß `docs/assets/C01_WALK_CYCLE_SPEC.md` über den freigegebenen Gemini-Projektweg erstellen; Alpha, Canvas, Identität, Fußanker und Loop visuell/technisch prüfen. Erst nach QA Runtime-Promotion und Renderer-Pfade ergänzen.

#### WORLD & SCENES – MAP-01 / S08
- S08-Lauf #99 (`50216750230`) lud 20 Drive-Dateien, kopierte 18 Bildquellen ohne unmapped sources und validierte die 28 Manifest-/Guide-Einträge. Der Dokumentimport stoppte jedoch bei 17 Loop-Sheets: `rows=2` ist angegeben, aber `layout` fehlt; der Importer verlangt `single_sequence` oder `row_groups`. Daher wurden weder Bildverarbeitung noch Veröffentlichung ausgeführt und `S08_stadtpark` wurde nicht nach Main übernommen.
- **Zusätzlicher ID-Abgleich:** Das kanonische Register definiert `S08_stadtpark`; im Szenenverzeichnis auf Main liegen stattdessen `S08_balkon` und `S09_stadtpark`. Diese Slugs müssen gegen das Register und die tatsächlichen Inhalte abgeglichen werden, bevor Ordner umbenannt oder überschrieben werden.
- **Nächster Schritt:** Für alle 17 Loop-Sheets anhand der tatsächlichen Frame-Semantik korrekt `layout` (`single_sequence` oder `row_groups`) und fehlende FPS-Metadaten festlegen; nicht pauschal einen Layoutwert setzen. Danach S08-Dokumentimport erneut laufen lassen, anschließend Bildverarbeitung/QA und Veröffentlichung. Separat City-Map-Manifest und Dateinamen synchronisieren: `l2_special_vehicles_ok.webp` und `l3_occlusion_ok.webp` weichen derzeit von den im Manifest genannten Runtime-Pfaden ohne `_ok` ab. Der City-Map-Import-Workflow ist nach den letzten Dateiaustauschen noch nicht als erfolgreich nachgewiesen. Die Manifest-Gates `visual_review` und `runtime_approval` bleiben bis zur jeweiligen Prüfung getrennt.

#### GAMEPLAY & INTEGRATION – AGY-G6
- WorldStage-Hauptscreen, Landscape-Startlock, Smart-Monitor-/Reminder-Verdrahtung, S03/S04-Runtime-Sync, S10-Hotspot sowie Backpack-/GrowLink-Shortcuts sind laut bisherigem Implementierungsstand integriert. Kein neuer Gameplay-Runtime-Fehler wurde in diesem Audit bestätigt.
- **Noch fehlende Testabdeckung:** ein durchgehender Save-/GameState-Test vom gespeicherten Trockengewicht über die 50-g-Prüfung bis zum S10-Entsorgungsflow sowie ein persistenter Ablauf S03 → S04 → Rückkehr. Bestehende isolierte Policy-, Hotspot- und Navigationstests ersetzen diese Integrationsfälle nicht.
- **Nächster Schritt:** Bis zum grünen Quality-Gate keine fremden Character-Testdateien ändern. Danach die beiden Integrationsfälle ergänzen und den WorldStage-Accessibility-/Trefferflächen-Test ausführen. `lib/app/my_app.dart` und Save-Schema nur bei reproduziertem Defekt ändern.

#### Reihenfolge und Abhängigkeiten
1. CHARACTER ANIMATION: Formatter-Fix im eigenen Testfile.
2. AUDIO: Tab-Normalisierung korrigieren und 15 CC0-Footsteps erfolgreich als QA-Kandidaten committen.
3. WORLD & SCENES: S08-Loop-Metadaten korrigieren, S08-Import wiederholen; City-Map-Pfade/Manifest synchronisieren und separaten Import nachweisen.
4. AGY-G6 / Gameplay: Quality + APK auf demselben aktuellen Main nachweisen; danach die zwei fehlenden End-to-End-Integrationsfälle schließen.
5. Nutzer-Sicht-/Hörprüfung erst nach vorliegendem, reproduzierbarem QA-Paket anfragen. Keine automatische `_OK`- oder `ABGENOMMEN`-Vergabe durch die Workstreams.



### CHARACTER ANIMATION – ANIM-A0-WALK Fortschritt (2026-12-18)
- **Task-ID:** `ANIM-A0-WALK` · **Status:** `FORMATFIX_COMMITTED / F01-F03_GENERIERT / F04-F06_VORBEREITET / QA_OFFEN`.
- **Formatfix:** Ausschließlich `test/game/walker_and_world_stage_test.dart` wurde im Commit `97c555ddb616f0e84b7bfeeb70d7b49fe2610f37` geändert. Der Testfile-Inhalt ist inzwischen sauber formatiert lesbar. Combined Status meldet dennoch `pre-commit.ci - push = error`; GitHub Actions Quality-Run `50235635137` / #837 auf exakt diesem Commit wurde `cancelled`. Kein grüner Formatter-/Analyze-/Test-/Coverage-/Guardrail-Nachweis.
- **Generierungsflow:** ElevenLabs-Flow `T5uqTmIjn3lKn4eeygYh`, Referenznode `qey3lgsmtBUVI8M16Ph2` aus `c01_character-male_full_front.webp`. Alle sechs Frame-Nodes sind angelegt und mit der Referenz verbunden.
- **Generierte Kandidaten:** F01 `QOyVQFNOaq37ZFgdaLsq`, F02 `IUbDPIbTuLKWNGSLYbAt` und F03 `HT4KWZgQ6vGB4K0HG1ID`. F01/F02 sind jeweils 1024×1024 px; F03-Generierung wurde gestartet und vom Provider als laufender Einzeljob angenommen.
- **Erstprüfung F01/F02:** Vorschauen zeigen ein Schachbrettmuster außerhalb der Figur. Da die Vorschauen als JPEG gerendert wurden, ist echte Transparenz daraus nicht nachweisbar; ein mitgenerierter Hintergrund ist möglich. Identität, Fußanker und Sequenzkonsistenz sind noch nicht technisch anhand der Original-PNGs verifiziert. Keine Freigabe.
- **Vorbereitete Restframes:** Nodes F04 `CTHyOxLmo6wMusOhBWSi`, F05 `TaWMDRvevfWd6CeXp5BR`, F06 `6EZu3c4bpsxGn0InCpij` sind angelegt und an die Referenz angeschlossen. Der Start ihrer Generierungen wurde mit Providerfehler `free_tier_image_limit_reached` / HTTP 429 abgewiesen. Es wurde keine erfolgreiche Generierung dieser drei Frames gemeldet.
- **QA / Integration:** Kein Frame ins Repository übernommen. Alpha, tatsächlicher Canvas-Inhalt, exakte Identität, Maßstab, Fußanker, Kontaktwechsel, F06→F01-Loop und WorldStage-Lesbarkeit bleiben offen. Keine Runtime-Assets, Manifeste oder vorhandenen `*_OK`-Dateien verändert. Renderer-Fallback bleibt aktiv.
- **Geänderte Dateien:** `test/game/walker_and_world_stage_test.dart` (Formatfix); dieser MVP-Plan (Arbeitsprotokoll).
- **Nächster Schritt:** F03-Resultat abrufen und Original-PNGs technisch prüfen; CI-Fehlerursache klären. F04–F06 nach Aufhebung des täglichen Generierungslimits erzeugen. Danach erst alle sechs Kandidaten als Sequenz prüfen und nach bestandener QA in `walkcycle_candidates/` versionieren.

#### Ergänzung – zeitbasierte Walker-Integration (2026-12-18)
- **Commits:** `21d9cf52d099cb6bdaa47862328d43c87fee86e1` (Integrationstest) und `326cc1cc86ee71b1ea830331e9f5db34d25aa992` (Formatbereinigung) – `test/game/walker_and_world_stage_test.dart` ergänzt einen Integrationstest über den echten `WalkerCharacter`: F01 am Start, F02 nach dem ersten 125-ms-Intervall, F06 im letzten Zyklusabschnitt und Rückkehr zum statischen Full-Body-Sprite nach Bewegungsende.
- **Bestehende Implementierung geprüft:** `C01CharacterSprite` wählt nur dann Frames, wenn exakt sechs Pfade übergeben werden; Reihenfolge F01–F06, reduced-motion Rückfall und statischer Stand nach Ende sind bereits implementiert. `WalkerCharacter` leitet die Phase aus der tatsächlichen Bewegungsdauer ab, entsprechend dem 8-FPS-Takt. Die sechs Pfade sind weiterhin nicht als Runtime-Assets vorhanden; der Standardaufruf verwendet daher weiterhin den Ganzkörper-Fallback.
- **CI:** Quality-Run `50242580684` / #855 auf diesem Commit wurde `cancelled`; Combined Status zeigte `pre-commit.ci - push = pending`. Damit liegt noch kein grüner Format-/Analyze-/Test-/Coverage-/Guardrail-Nachweis vor. Der neue Test ist committed, aber nicht als bestanden zu werten. Für den nachfolgenden Formatbereinigungs-Commit `326cc1c` wurde bislang kein Quality-Run bzw. Statuscheck gemeldet.
- **Rig-Entscheidung:** Die historische modulare Montage aus Commit `4b40df5` wurde gegen den verbindlichen Walkcycle-Spec geprüft. Der aktuelle `rig_blueprint.json` bleibt `renderReady=false` (nicht kalibrierte Alpha-Anker, provisorische Gelenke und fehlende unabhängige linke/rechte Gliedmaßen). Daher keine Reaktivierung dieser Montage für den Walkcycle; sie würde die aktuelle technische Freigabe umgehen.
- **Status:** Codepfad und zeitbasierter Integrationstest erweitert; visuelle Walkcycle-Produktion, Frame-Originale, Alpha-/Fußanker-/Loop-QA, Runtime-Manifest und CI bleiben offen. Keine Runtime-Dateien oder `*_OK`-Assets verändert.

### AGY-G6 – Integrationsstatus (Audit 2026-12-18, 06:55 CET)

- **Aktueller Main-HEAD:** `97c555ddb616f0e84b7bfeeb70d7b49fe2610f37` (`[GPT] ANIM-A0-WALK: format C01 walkcycle regression test`). Dieser Commit ändert ausschließlich `test/game/walker_and_world_stage_test.dart`; er formatiert den C01-Walkcycle-Test.
- **Quality #837:** Run `50235635137` läuft auf exakt diesem HEAD. Zum Auditzeitpunkt war der Job `Format, Analyze, Test and Guardrails` noch beim Setup; noch kein Ergebnis für Format, Analyze, Tests, Coverage oder Guardrails.
- **Quality #836:** Run `50235222418` schlug auf dem vorherigen Commit `afa9d34065fc04e56fd7dedde0462395a3cfd8b4` fehl. Die Logs belegen den Formatfehler in `lib/ui/onboarding/character_selection_screen.dart` (Dart-Formatter würde die Einrückung im Brand-HUD-Row-Block ändern). Analyze, Flutter-Tests, Coverage und Guardrails wurden übersprungen. Dieses Character-/Onboarding-File bleibt beim zuständigen Character-Workstream; AGY-G6 ändert es nicht.
- **APK #336:** Run `50235222368` läuft auf `afa9d34065fc04e56fd7dedde0462395a3cfd8b4`, also nicht auf dem aktuellen HEAD `97c555d`. Kein APK-Nachweis für den aktuellen HEAD. Der letzte ältere erfolgreiche Build #335 (`50216409407`) lief auf `4d2d3bb2ddba03c0a94ebcce18285a6a3cf3a86b`; nicht mit einem erfolgreichen Quality-Run auf demselben SHA belegt.
- **APK-Auslösung:** `.github/workflows/dev-build-android-apk.yml` läuft bei Push nur für Änderungen unter `lib/**`, `assets/**`, `android/**`, `pubspec.yaml`, `pubspec.lock` oder der Workflow-Datei; alternativ per `workflow_dispatch`. Der verfügbare GitHub-Zugriff bietet hier keinen Workflow-Dispatch-Aufruf. Ein Dokumentations-Commit allein löst daher keinen APK-Build aus.
- **Gate-Entscheidung:** AGY-G6 bleibt `IN_ARBEIT`. Ein grüner Quality-Lauf auf dem aktuellen HEAD und ein erfolgreicher APK-Lauf auf exakt demselben SHA sind noch nicht nachgewiesen. Kein Smartphone-Test anfordern.
- **Testlücken bleiben unverändert:** (1) Save-/GameState-Integration vom gespeicherten Trockengewicht über 50-g-Grenze und WorldStage-S10-Hotspot bis zur persistierten Rückkehr; (2) persistenter S03→S04→Rückkehr-Ablauf; (3) WorldStage-HUD-Trefferflächen/Accessibility bei 640×360 und 1,3× Textskalierung. Die isolierten Policy-, Harvest-, Hotspot- und Navigationstests werden nicht dupliziert.
- **Nächste Reihenfolge:** Character-Workstream behebt den konkret belegten Formatterfehler in `character_selection_screen.dart`; danach Quality vollständig auf dem neuen Main-HEAD prüfen. Sobald Quality grün ist, APK-Workflow auf demselben SHA auslösen und Nachweis abgleichen. Erst nach gemeinsamem Quality-/APK-Gate die drei Gameplay-Testpakete implementieren.


### WORLD & SCENES – MAP-01 / S08 Arbeitsfortschritt (2026-12-18, Audit nach Run #99)

- **S08-Run #99:** GitHub Actions Run `50216750230`, Attempt 3, Job `process` (`154929861915`), Commit-Basis `8807a2ce`. Unit-Tests und Drive-Download erfolgreich; Dokumentimport fehlgeschlagen. Die vollständigen Job-Logs und das QA-Artefakt `scene-S08_stadtpark-qa-99.zip` (Artifact ID `17198777475`, SHA-256 `b6efdfcc8baa14791b1850d6d45cabff47c65f3ea298e81b941cbba1a7b15780`) wurden geprüft.
- **Tatsächlicher Transfer:** 20 Dateien heruntergeladen (18 Bildquellen + Manifest + Guide), 18/18 Bildquellen zugeordnet, 0 unmapped sources. Die 18 Transfers umfassen 1 Cleanplate, 8 Loop-Sheets und 9 statische/FX-Sheets. Daher belegt der Lauf NICHT, dass alle 17 Loop-Sheets als Bildquellen vorhanden sind.
- **Dokumentenfehler:** Alle 17 Loop-Einträge im Manifest haben `rows=2`, aber kein `layout`; die Validierung stoppt vor Manifest-Auflösung, Bildverarbeitung, QA und Veröffentlichung. Das bestehende Inferenzverfahren erkennt das kompakte `grid_or_frames`-Format `4x2` / `3x2` nicht. Ein pauschaler Wert wäre fachlich falsch: Bei mindestens einigen sichtbaren Sheets stellen die zwei Reihen unterschiedliche Zustände/Sequenzen dar; andere Walk-Sheets können eine durchgehende Sequenz über beide Reihen sein. Layout und FPS dürfen erst assetweise nach Bild-/Frameprüfung eingetragen werden. Die 9 nicht als Loop-Sheets zugeordneten Quellbilder bzw. fehlenden Loop-Quellen bleiben zu klären.
- **S08-Bildprüfung:** Das Run-Artefakt enthält die 18 Quell-JPGs (alle 2688×1512 px) und den Snapshot des Manifests/Guides. Die Kontaktbogenprüfung bestätigt verschiedene Sheet-Typen; ein Layout-Fix für alle 17 ist damit noch nicht vollständig abgesichert. Kein Bildimport oder Runtime-Publish aus Run #99.
- **Szenenordner-Abgleich:** Das Register definiert `S07_balkon`, `S08_stadtpark`, `S09_job_lager`, `S10_entsorgung`. Im Repository stehen aktuell u. a. `S08_balkon`, `S09_stadtpark`, `S10_job_lager`, `S11_entsorgung`; zusätzlich sind die früheren `S05`/`S06`-Ordner inhaltlich falsch benannt. Keine Ordner wurden umbenannt oder überschrieben. Vor einer Korrektur müssen Inhalte/Verweise vollständig geprüft und ein konfliktfreier Umzugsplan erstellt werden.
- **City Map Importnachweis:** Run `50216517586` / Job `154873471654` war erfolgreich (Tests, Import und Publish). Commit `8807a2ce` importierte 15 Runtime-/Source-Assets; der Workflow-Report hält visuelle Prüfung und Runtime-Freigabe ausdrücklich offen. Der Run liegt vor dem späteren Austausch der zwei korrigierten WebPs und beweist daher nicht den Nachimport dieser Versionen.
- **City Map Pfadsync:** Manifestpfade für `l2_special_vehicles` und `l3_occlusion` wurden auf die tatsächlich vorhandenen `*_ok.webp`-Dateien aktualisiert. Commit: `704abfd7aac56a157976928db914fe5f4abed64e`. Die vorhandenen Runtime-Hashes im Manifest blieben erhalten; die Dateien wurden nicht neu verarbeitet. Damit ist die Pfadabweichung behoben, aber ein erneuter Import/Hashvergleich nach Dateiaustausch und visuelle QA stehen noch aus.
- **Status:** `MAP-01 = IN_ARBEIT`; S08-Import bleibt blockiert beim Dokumentimport. Keine visuelle QA, Runtime-Freigabe oder Nutzerfreigabe erteilt.
- **Nächster Schritt:** S08-Manifest und Guide aus Run-Artefakt als Grundlage verwenden; für alle 17 Loops tatsächliche Bildquellen/Frame-Semantik und FPS klären, fehlende 9 Loop-Quellen identifizieren, dann layout-/fps-Metadaten gezielt ergänzen und den Dokumentimport erneut testen. Erst nach erfolgreichem Dokumentimport Bildverarbeitung, QA und Veröffentlichung durchführen. Danach City-Map-Import auf den aktuellen `*_ok.webp`-Dateien erneut ausführen und technische Hashes/Abmessungen gegen Manifest prüfen; visuelle Prüfung und Runtime-Freigabe getrennt offen lassen.


### GAMEPLAY & UI – Nachtrag zum laufenden CI-Gate und S10-Testumfang (2026-12-18)
- **Main-HEAD bei Nachtrag:** `d3ceeffb2c2df9657001ef820672af2b41999b77`. Seit dem letzten Gameplay-Status wurden keine Gameplay-Runtime-Dateien geändert; der neueste Commit betrifft ausschließlich den AUDIO-eigenen Python-Importer-Test.
- **C01-Formatierungsfehler behoben:** Commit `97c555ddb616f0e84b7bfeeb70d7b49fe2610f37` formatiert `test/game/walker_and_world_stage_test.dart`. Quality #842 auf `9e549611bb110524cccbf9d6a4f73154a33ccfcd` hat Formatierung erfolgreich bestanden; Flutter-Analyse lief bei der letzten Abfrage noch. Quality #843 auf aktuellem HEAD `d3ceeff` ist eingereiht/pending. Daher noch kein grünes Gesamt-Gate behaupten.
- **APK:** Build #336 (Run `50235222368`) ist erfolgreich auf `afa9d34065fc04e56fd7dedde0462395a3cfd8b4`. Seit diesem APK-Commit wurde `lib/ui/onboarding/character_selection_screen.dart` nicht erneut geändert; die nachfolgenden Änderungen betreffen Tests, AUDIO-Tools/Workflows und MAP-01-Dokumentation/-Manifest. Das APK ist damit für den zuletzt geänderten Gameplay-Runtime-Code repräsentativ, aber kein exakt gleicher SHA wie Quality #842/#843. Kombiniertes Gate bleibt formal offen.
- **S10-Präzisierung:** Die Entsorgung im HarvestScreen ist bereits durch einen UI-Test mit 55-g-Ernte, Überschussdialog, Bestätigung und aktualisiertem GameState abgedeckt. Nicht erneut duplizieren. Offen ist ausschließlich die Integration der echten gespeicherten Harvest-Records in die WorldStage-Bedingung und der anschließende Hotspot-Aufruf zum HarvestScreen: Grenzfälle genau 50 g, über 50 g sowie aktive Drying-/Curing-Batches allein.
- **Gameplay-Arbeitsgrenze:** Bis Quality #843 (oder Nachfolger) vollständig grün und APK-Nachweis auf demselben integrierten Stand vorliegen, keine Gameplay-Codeänderung. Danach zuerst isolierter WorldStage-Accessibility-Test, anschließend gezielter S10-Save-zu-Hotspot-Integrationstest. Die bestehende HarvestScreen-Entsorgungsabdeckung bleibt wiederverwendet.


### AGY-G6 – Integrationsaudit / CI-Abgleich (2026-12-18, 07:04 CET)

- **Main-HEAD beim Audit:** `d7edec63d3fc5b05ee1a7c479d182b8cf436415d`. Letzter Commit: `Correct normalized license trailing blank line expectation` (Änderung nur in `tool/assets/test_import_kenney_footsteps.py`).
- **Quality #843:** Run `50236137153` auf exakt `d7edec63d3fc5b05ee1a7c479d182b8cf436415d`, beim letzten Abruf `pending`. Der vorherige Quality-Run #842 (`50236025178`) auf `9e549611bb110524cccbf9d6a4f73154a33ccfcd` ist noch `in_progress`, aber nicht mehr der aktuelle HEAD. Quality #837 auf `97c555d` wurde `cancelled`; Formatierung und Analyze waren erfolgreich, Flutter-Tests wurden abgebrochen, nachgelagerte Gates nicht ausgeführt. Kein vollständiger grüner Quality-Nachweis liegt vor.
- **APK:** Der zuletzt bekannte erfolgreiche APK-Run ist #336 (`50235222368`) auf `afa9d34065fc04e56fd7dedde0462395a3cfd8b4` (Run-Ergebnis: `success`). Er ist älter als der aktuelle HEAD. Für `d7edec63d3fc5b05ee1a7c479d182b8cf436415d` existiert kein APK-Lauf. Push-Trigger des APK-Workflows decken nur `lib/**`, `assets/**`, `android/**`, `pubspec.yaml`, `pubspec.lock` und die Workflow-Datei ab; reine Tests/Dokumentation starten keinen APK-Build. Im verfügbaren GitHub-Zugriff ist kein `workflow_dispatch`-Aufruf verfügbar.
- **S10-Abgleich:** Der HarvestScreen-Test deckt 55 g → 50 g und anschließenden Abschluss bereits ab. Es fehlt nur der Ende-zu-Ende-Pfad vom gespeicherten Save/GameState über die 50-g-Schwelle und S10-Hotspot/Entsorgung bis zur bestätigten Speicherung nach Rückkehr. Bestehende Policy-, Harvest-, Hotspot- und Navigationstests nicht duplizieren.
- **S03/S04-Abgleich:** `MyApp` öffnet vom Schlafzimmer-Hotspot die bestehende `GrowRoomScreen`-Route; die Zeltinteraktionen lesen und aktualisieren denselben `gameSessionProvider`-GameState und rufen `scheduleSave()` auf. Ein Integrationstest fehlt, der in S03 startet, im GrowRoom/S04-Zelt eine echte Zustandsänderung ausführt, zurückkehrt und denselben gespeicherten Zustand nachweist. `my_app.dart` bleibt unverändert, solange der Test keinen reproduzierbaren Fehler zeigt.
- **WorldStage-Accessibility:** `WorldStageScreen` ist im bestehenden `a11y_audit_test.dart` nicht enthalten. HUD-Schaltflächen sind aktuell 52×52 dp und verwenden `Tooltip` + `InkWell`; explizite Semantics-/Label-Prüfungen fehlen. Eigener Test bei 640×360 und 1,3× Textskalierung soll Overflow/Renderfehler, ≥48-dp-Ziele, zugängliche Labels und Shortcut-Aktionen abdecken.
- **Gate / nächster Schritt:** `AGY-G6 = IN_ARBEIT`. Zuerst Quality #843 auf aktuellem HEAD vollständig grün abwarten. Danach APK auf demselben SHA nachweisen. Falls die Workflow-Dispatch-Berechtigung weiterhin fehlt, APK-Gate als blockiert melden; keinen älteren Build als Ersatz werten. Bis zum gemeinsamen Quality-/APK-Nachweis keine Gameplay-Code-/Teständerungen und kein Smartphone-Test. Anschließend die drei abgegrenzten Testpakete ergänzen.


### AGY-G6 – Korrektur des CI-HEAD-Abgleichs (2026-12-18, 07:05 CET)

- **Korrektur zum vorherigen Nachtrag:** Der Run #843 (`50236137153`) lief auf `d3ceeffb2c2df9657001ef820672af2b41999b77` und wurde nach dem Folge-Push `d7edec6` abgebrochen. Er lief NICHT auf `d7edec6`.
- **Aktueller Code-Stand:** `d7edec63d3fc5b05ee1a7c479d182b8cf436415d` (Commit `Fix relay synthesis event alignment`, ausschließlich `tool/assets/generate_original_mvp_sfx.py`). Der aktuelle Main-HEAD zum Korrekturzeitpunkt ist `cfbe0f128658322e0d4f18cd92c85b319c46e92a`; der nachfolgende Commit `cfbe0f1` ist ausschließlich der AGY-G6-Dokumentationsnachtrag.
- **Quality #844:** Run `50236202151` läuft auf exakt Code-SHA `d7edec63d3fc5b05ee1a7c479d182b8cf436415d`. Letzter Jobstatus: `in_progress`; Setup Flutter läuft, Formatierung/Analyze/Tests/Coverage/Asset-Tests/Guardrails sind noch nicht ausgeführt bzw. ausstehend. Kein grünes Ergebnis behaupten.
- **APK:** Kein APK-Lauf für `d7edec6` oder den Dokumentations-HEAD `cfbe0f128658322e0d4f18cd92c85b319c46e92a`. Letzter erfolgreicher APK-Lauf bleibt #336 auf `afa9d34065fc04e56fd7dedde0462395a3cfd8b4`; nicht derselbe SHA wie Quality #844.
- **Gate:** Die vorstehenden Korrekturen ändern keine Gameplay-Testlücken und keine Zuständigkeiten. AGY-G6 bleibt `IN_ARBEIT`; Quality #844 vollständig abwarten, dann APK auf exakt demselben integrierten SHA nachweisen. Keine Gameplay-Code-/Teständerungen vor gemeinsamem Quality-/APK-Nachweis.


### AGY-G6 – CI-Ergebnis und Gameplay-Audit (2026-12-18, 07:07 CET)

- **Aktueller Main-HEAD:** `fd946f2322388d618bcdd5bbabe8b3d1558d5b00`. Letzter Commit `Import Kenney CC0 footsteps as QA candidates` ergänzt Audio-QA-Kandidaten/Provenienz; es wurden keine Gameplay-Runtime-Dateien geändert. Der vorherige Commit `f557242` korrigierte ausschließlich den AUDIO-QA-Workflow.
- **Quality #845:** Run `50236336052` auf `48bcf903e250eb70228f8aa8dfac4d9589089559` endete mit `failure`. Formatter-Schritt scheitert in `test/ui/game/grow_room_screen_test.dart`: eine einzelne Quellzeile enthält zwischen zwei `expect`-Aufrufen die wörtliche Zeichenfolge `\\n` statt eines Zeilenumbruchs. Der Formatter-Diff bestätigt genau diese Stelle; Analyze, Flutter-Tests, Coverage, Asset-Tests und Guardrails wurden nicht ausgeführt. Der Fehler stammt aus der Änderung zur AudioCue-Regression im Commit `48bcf90`; keine anderen Gameplay-Fehler sind damit belegt.
- **APK #337:** Run `50236335985` baut auf demselben SHA `48bcf903e250eb70228f8aa8dfac4d9589089559`; letzter Status `in_progress/—`, Build-Schritt noch nicht abgeschlossen. Kein APK-Erfolg behaupten, bis Upload und Run erfolgreich abgeschlossen sind.
- **HEAD-Abweichung:** Der aktuelle Main-HEAD `fd946f2322388d618bcdd5bbabe8b3d1558d5b00` liegt nach #845/#337. Die dazwischenliegenden Änderungen betreffen AUDIO-Workflow und Audio-QA-Quellen/Provenienz, nicht Gameplay-Runtime. Trotzdem ist der formale SHA-Nachweis für den aktuellen HEAD nicht erfüllt; ein erfolgreicher Build auf `48bcf90` darf nicht als exakt aktueller HEAD ausgegeben werden.
- **S10:** Vorhandener HarvestScreen-Test deckt 55 g → 50 g und Abschluss ab. Offen bleibt der vollständige Save/GameState→50-g-Grenze→WorldStage-S10-Hotspot→Entsorgung→Save/Restore-Pfad. Keine redundante Dialogkopie.
- **S03/S04:** GrowRoomScreen/TentInteriorStage nutzt denselben `gameSessionProvider`; Care-Aktionen schreiben den aktualisierten GameState und rufen `scheduleSave()` auf. Ein App-Integrationstest über Eintritt aus S03, echte Zeltaktion, Rückkehr und erneutes Laden/Wiederherstellen fehlt. Keine Änderung an `my_app.dart` oder Save-Schema ohne reproduzierten Defekt.
- **WorldStage-A11y:** WorldStage fehlt im bestehenden A11y-Audit. HUD-Flächen sind 52×52 dp; explizite Semantics-/Label-Prüfung fehlt. Geplanter Test: 640×360, Textskalierung 1,3×, keine Overflow-/Renderfehler, ≥48 dp, zugängliche Labels und Shortcut-Ausführung.
- **Gate / nächster Schritt:** `AGY-G6 = IN_ARBEIT`. Zuerst muss die fehlerhafte AUDIO-Cue-Testzeile durch den verantwortlichen Änderungs-Workstream korrigiert werden; danach vollständige Quality-CI auf dem aktuellen integrierten HEAD. APK muss anschließend auf exakt demselben SHA erfolgreich sein. Bis dahin keine Gameplay-Testpakete und kein Smartphone-Test. Die drei offenen Testpakete bleiben priorisiert und unverändert abgegrenzt.


### W3.3 – AUDIO MVP-P0-SFX Statusupdate (18.12.2026)

- **Taskstatus bleibt `IN_ARBEIT`**. Die technische Kandidatenlieferung ist umgesetzt; die abschließende Hörfreigabe liegt weiterhin ausschließlich beim Nutzer. Kein Kandidat ist Runtime- oder `_OK`-Asset.
- **Kenney CC0 Footsteps:** Import-Run [50236395697](https://github.com/MrLongNight/GrowCrafter_Academy/actions/runs/50236395697) erfolgreich. 15 neue Kandidaten (Beton/Holz/Gras × 5 Varianten) liegen als `__oneshot_NEW.ogg` und `_oneshot_QA.ogg` in `game_assets/audio/sfx/`. Alle 15 QA-Metadatensätze besitzen verifizierte Provenienz, Quell- und Output-SHA-256. Originalarchiv-SHA-256: `029d734af1582474edf3a694d1b0cebc97c1c152f2f39fa34d2c2bafc5de77f8`; normalisierte lokale Lizenzdatei: `KENNEY-IMPACT-SOUNDS-LICENSE.txt`, SHA-256 `94283f9120e58e6a1cae5762053df42ee280d37fe34be22589c92b7dbc7b2d39`; Original-Lizenzbytes SHA-256 `b49aa9c56b04528b95913de13e506a0f7c5e807b9925db9bfef86af1f91120db`. Lizenz: CC0-1.0, Nachweis liegt im Archiv und als normalisierte Datei im Repository.
- **Weitere P0-SFX:** Workflow [50236899053](https://github.com/MrLongNight/GrowCrafter_Academy/actions/runs/50236899053) erfolgreich. 38 reproduzierbare Original-Synthese-Kandidaten erzeugt, technisch verarbeitet, gehasht und mit Provenienz versehen: 32 One-Shots unter `game_assets/audio/sfx/` und 6 Lüfter-Loops unter `game_assets/audio/equipment/`. Enthalten sind Zipper kurz/lang auf/zu, Stoff/Klett, Clip- und Rohrlüfter (low/mid/high plus Start/Stopp/Übergänge), Wasserstart/-stopp, drei Gießsegmente, Bodenkontakt/Tropfen, Controller-Taster/Regler/Bestätigungs- und Warnpiep/Relais, drei Scheren-Snips und Dünger-Dosierung. Manifest: `game_assets/audio/sfx/original_mvp_sfx_sources.json`, SHA-256 `61937427240360f0c1ee7a9b182a75467af553fe7b00ed69356136e8084d54be`. Alle 38 Datensätze sind `QA`, Provenienz `verified`, inklusive SHA-256 von NEW-Quelle und verarbeitetem QA-Output. Quelle ist reproduzierbare, projekt-eigene Synthese ohne Drittanbieter-Samples; kein Lizenztransfer von externen Samples.
- **AudioCue-/Gameplay-Zuordnung:** `lib/app/audio_service.dart` ergänzt um getrennte Zipper-Open/Close-Cues, Stoff/Klett, Clip-/Rohrlüfter-Aktionen, Wassersegmente, Controller-Feedback; Ernte und Dünger priorisieren die neuen Takes. `lib/ui/game/grow_room_screen.dart` verwendet getrennte Öffnen-/Schließen-Cues. Regressionen in `test/app/audio_service_test.dart` und `test/ui/game/grow_room_screen_test.dart`.
- **Automatisierung/Regression:** Kenney-Importer-Tests: 4/4 erfolgreich im Run #9; Generator-Test: erfolgreich im Run #6. Asset-Tool-Run #319 und Quality-Run #848 werden separat ausgewertet; im Quality-Run sind Formatierung und Analyze bereits erfolgreich, der vollständige Flutter-Test-/Coverage-/Guardrail-Lauf ist zum Zeitpunkt dieses Eintrags noch nicht abgeschlossen.
- **Wesentliche Commits:** `80767e87` Kenney-QA-Import; `25b0a4a8` Lizenz-Bytevalidierung; `d3ceeffb` Whitespace-Regressionstest; `fc9faae2` Original-SFX-Generator; `fd946f23` Equipment-Loop-Ordner; `9b1bb11e` Fertilizer-Synthese-Fix; `f5e911da` 38 P0-Kandidaten; `48bcf903` AudioCue-Mappings; `67d34783` Formatierungs- und Grow-Room-Testfix.
- **Freigabestatus:** Keine Promotion nach `game_assets/runtime/audio/**`, kein `_OK`, keine Hörfreigabe. Musik/Radio und Voice bleiben Post-MVP. W3.3 bleibt bis Nutzer-Hörfreigabe und finaler Audio-QA `IN_ARBEIT`.


### Repository-Strukturabgleich – kanonische Szenenordner (18.12.2026)

- **Quelle der Soll-IDs:** `docs/assets/SCENE_REGISTRY.md`. Die dort definierten zehn unveränderlichen Szenen-IDs sind maßgeblich für `game_assets/scenes/<Szenen-ID>/`.
- **Korrektur der vorherigen Prüfung:** Die zuvor genannten abweichenden Ordnernamen stammten ausschließlich aus dem GitHub-Zielrepository. Sie waren kein Nachweis einer fehlerhaften Google-Drive-Transferstruktur. Die Drive-Struktur wurde damit nicht beanstandet.
- **GitHub-Struktur korrigiert:** `S06_stadtstrasse_01` → `S05_stadtstrasse_01`; `S07_stadtstrasse_02` → `S06_stadtstrasse_02`; `S08_balkon` → `S07_balkon`; `S09_stadtpark` → `S08_stadtpark`; `S10_job_lager` → `S09_job_lager`; `S11_entsorgung` → `S10_entsorgung`.
- Der verwaiste, leere Platzhalterordner `S05_schlafzimmer_growzelt` wurde entfernt. Die eigentliche Schlafzimmer-/Growzelt-Szene samt 134 Dateien verbleibt unverändert unter `S04_schlafzimmer_growzelt`.
- **Datenintegrität:** Die sechs verschobenen Szenenordner enthielten ausschließlich je sieben `.gitkeep`-Platzhalterdateien; keine Szenen-Assets wurden umbenannt oder überschrieben. Die Verschiebungen wurden als Git-Tree-Operation mit unveränderten Blob-SHAs durchgeführt.
- **Commit:** `d362456ec9ad373791ba015972ffa07453a3e702` – `Align scene asset folders with canonical scene registry IDs`.
- **Verifikation:** Der rekursive GitHub-Tree nach Commit enthält exakt die zehn kanonischen Szenenordner plus `_shared` und `city_map`; keine alten IDs `S11_entsorgung`, `S05_schlafzimmer_growzelt` oder die um eins verschobenen Altpfade sind verblieben.
- **Abgrenzung:** Dies korrigiert die GitHub-Verzeichnisstruktur. Ein vollständiger inhaltlicher Drive-Transfer-gegen-GitHub-Abgleich (Dateipfade, Größen und Hashes) ist davon unabhängig und bleibt offen.


### W3.3 – Loop-Cue-Abdeckung und Review-Artefakte (18.12.2026)

- `AudioLoopCue` ergänzt in `lib/app/audio_service.dart`: sechs explizite Pfadauflösungen für Clip-/Exhaust-Fan low/mid/high unter `game_assets/runtime/audio/equipment/`. Loop-Cues werden getrennt von One-Shot-SFX aufgelöst und nicht in den vierstimmigen Round-Robin-SFX-Pool gemischt. Regression in `test/app/audio_service_test.dart`.
- Die technischen Review-Pakete enthalten jetzt auch die verarbeiteten QA-OGGs:
  - [Originale P0-SFX – QA-Review-Paket](https://github.com/MrLongNight/GrowCrafter_Academy/actions/runs/50237721170/artifacts/17200337211) – 38 NEW-Quellen, 38 QA-OGGs, 6 Lüfter-Loops, Manifest.
  - [Kenney-Footsteps – QA-Review-Paket](https://github.com/MrLongNight/GrowCrafter_Academy/actions/runs/50237721242/artifacts/17199509408) – Originalarchiv, Lizenzdatei, 15 Footstep-QA-OGGs und Quellenmanifest.
- Beide Review-Workflows waren erfolgreich. Der Original-SFX-Import-Run #8 hat alle 38 Kandidaten erneut erzeugt, verarbeitet, Provenienz angehängt, Regression getestet, Artifact veröffentlicht und committed (`69159c17`). Der Kenney-Run #11 war ebenfalls vollständig erfolgreich.
- Quality-Run #849 (`50237625659`) auf dem Loop-Cue-Code: Formatierung und Analyze erfolgreich; Flutter-Tests/Coverage/Asset-Tests/Guardrails laufen noch. Vorheriger Quality-Run #848 (`50236899015`) war vollständig erfolgreich.
- Runtime-Audio enthält weiterhin ausschließlich die drei `.gitkeep`-Dateien in SFX/Music/Equipment; null neue Runtime-Binaries und null neue `_OK`-Dateien. Kein Fan-Loop wird abgespielt, bevor Assets freigegeben und eine passende Runtime-Loop-Steuerung freigegeben ist.
- **Freigabegate bleibt offen:** Die WAV-/OGG-Review-Pakete sind Kandidaten, keine bestätigte Foley-Qualität. Nutzer-Hörfreigabe bleibt erforderlich; W3.3 bleibt `IN_ARBEIT`.


### AGY-G6 – Quality #849 Ergebnis / APK #339 offen (2026-12-18, 07:12 CET)

- **Code-SHA der gemeinsamen Läufe:** `37fb91cef8c265f028a768494d1f2ad267f8026f` (AudioLoopCue-Pfadauflösung + Tests). Quality #849 / Run `50237625659` und APK #339 / Run `50237625581` wurden auf exakt diesem SHA gestartet. Main-HEAD zum Nachtrag: `f1c774fdb9562880b2e36bf52457bca469d070f4`; der zwischenzeitliche Commit `f2392cb` ist reine Dokumentation in AUDIO_INVENTORY und MVP-Plan, ohne Runtime-/Testcode-Änderung.
- **Quality #849:** `failure`. Formatierung, Analyze, sämtliche Flutter Unit-/Widget-Tests (333 Python asset tests? Hinweis: Flutter-Tests inkl. Coverage erfolgreich), Core-Coverage-Gate und Per-File-/Aggregate-Coverage erfolgreich. Fehler ausschließlich im Asset-Provenienztest: 38 Audio-QA-Einträge unter `game_assets/audio/sfx/assets_meta.json` und `game_assets/audio/equipment/assets_meta.json` haben keine erforderlichen `source_url`-/`license_url`-Angaben. Betroffene Tests: `test_repo_audio_tree_passes` und `test_summary_does_not_claim_per_file_license_verification` in `tool/assets/test_verify_audio_checksums.py`; erster Test listet exakt 38 fehlende Metadaten. Projekt-Guardrails wurden wegen dieses Fehlers übersprungen. Ursache liegt im AUDIO-/Asset-Provenienz-Scope; AGY-G6 ändert diese Dateien nicht.
- **APK #339:** Run `50237625581` auf demselben Code-SHA `37fb91c`; beim Nachtrag `in_progress/—`, Schritt `Build release APK` läuft, Upload steht noch aus. Noch kein erfolgreicher APK-Nachweis.
- **Testabdeckung – Präzisierung:** Der S10-Entsorgungsdialog 55 g → 50 g und Abschluss ist bereits in `test/ui/harvest/harvest_screen_test.dart` abgedeckt. Zusätzlich existieren isolierte Tests für Save-Record-Gewichtsaggregation und S10-Hotspot-Callback in `test/game/world_scene_stages_test.dart`. Offen bleibt der zusammengesetzte Save-/GameState-Pfad vom gespeicherten Gewicht (inkl. genau 50 g / über 50 g / aktive Batch-Ausschlüsse) über den WorldStage-S10-Hotspot bis zur Entsorgung und bestätigten Speicherung nach Rückkehr. Keine dieser vorhandenen Tests duplizieren.
- **S03/S04:** Runtime-Route und GameSession-Synchronisierung bestehen; Integrationstest fehlt für Eintritt aus S03, echte Zeltaktion in S04, Rückkehr und Nachweis desselben gespeicherten Zustands nach Restore. Keine Änderung an `my_app.dart` oder Save-Schema ohne reproduzierten Defekt.
- **WorldStage-Accessibility:** WorldStage ist im A11y-Audit weiterhin nicht enthalten. 52×52-dp-HUD-Controls sind vorhanden, aber Labels/Semantics, ≥48-dp-Zielgrößen und Shortcut-Aktionen sind nicht explizit geprüft. Geplanter kompakter Test bei 640×360 und 1,3× Textskalierung.
- **Gate / nächster Schritt:** `AGY-G6 = IN_ARBEIT`. AUDIO-Workstream muss die 38 Metadateneinträge anhand echter Quellen-/Lizenznachweise vervollständigen; keine URLs erfinden. Danach Quality vollständig erneut grün auf dem aktuellen integrierten Code-HEAD. APK #339 abwarten; falls es erfolgreich ist, gilt es nur für `37fb91c`, und Quality bleibt dennoch rot bis Provenienz behoben ist. Danach neuen Quality-/APK-Paarlauf auf exakt demselben SHA. Bis dahin keine Gameplay-Code-/Teständerungen und kein Smartphone-Test.


### W3.3 – Projekt-Lizenz- und Provenienzschema korrigiert (18.12.2026)

- Quality #849 (`50237625659`) führte Formatierung, Analyze, alle Flutter-Tests und Coverage erfolgreich aus, scheiterte danach im Audio-Validator: Die 38 projekt-eigenen Synthese-Datensätze hatten bislang leere `source_url`-/`license_url`-Felder. Es wurden keine Dateien freigegeben.
- Korrektur: `game_assets/audio/sfx/ORIGINAL-MVP-SFX-LICENSE.txt` dokumentiert die Projekt-eigene, deterministische Synthese ohne Drittanbieter-Samples. `source_url` verweist auf `tool/assets/generate_original_mvp_sfx.py`; `license_url` verweist auf die Projekt-Lizenzdatei. Der Generator schreibt beide URLs in das Quellenmanifest und jeden der 38 QA-Provenienznachweise.
- Verifiziert auf Main-HEAD `e6f6a88d62507e9e51bf5a5903a828b22ced52a9`: 38/38 Kandidaten weiterhin `QA`, Provenienz `verified`, 38/38 mit Quell- und Lizenz-URL. Neues Manifest SHA-256: `b3df4f746b082d60195531fa16354875ae8f58e6e5b36cfd5d6543a1529aa45b`.
- Import-Run #9 [50238243629](https://github.com/MrLongNight/GrowCrafter_Academy/actions/runs/50238243629) erfolgreich; Artifact [Original-SFX-Review-Paket](https://github.com/MrLongNight/GrowCrafter_Academy/actions/runs/50238243629/artifacts/17199913806) enthält Quellen, QA-OGGs, Manifest und Lizenzdatei.
- Regression ergänzt: `test_generate_original_mvp_sfx.py` prüft jetzt, dass `attach_provenance` alle 38 QA-Datensätze mit nichtleeren Quell- und Lizenz-URLs versieht.
- Quality #850 wurde vor dem Audio-Validator durch einen neueren Push abgebrochen; Quality #852 (`50238513551`) prüft den korrigierten Stand. W3.3 bleibt `IN_ARBEIT`, bis #852 grün ist und der Nutzer die Hörfreigabe erteilt.


### AUDIO – Sonniss-Quellenkatalog (18.12.2026)

Die Beschaffung der P0-SFX wird auf das offizielle Sonniss GDC 2026 Bundle als zentrale Sammelquelle fokussiert. Die GitHub Action `.github/workflows/audio-index-sonniss-gdc.yml` liest die Tracklist und indexiert die fünf ZIP-Central-Directories ausschließlich per HTTP Range; sie lädt keine Audio-Binaries und hat keinen Fallback auf vollständige Archive. Die semantische Vorauswahl umfasst Zipper, Stoff/Klett, Lüfter, Controller/Relais, Wasser, Schere/Ernte, Dünger und Footsteps (maximal vier Kandidaten je Kategorie). Tests liegen unter `tool/assets/test_sonniss_audio_catalog.py`, der Katalog unter `docs/assets/sonniss_gdc2026_catalog.json`.

**Lizenzgrenze:** Das Repository ist öffentlich. Sonniss-Sounds dürfen laut Lizenz nicht als eigenständige Soundeffekte/Soundbibliothek weitergegeben werden. Deshalb werden hier ausschließlich Metadaten veröffentlicht; Audio-Binaries dürfen erst in einem rechtlich geeigneten privaten Review-/Build-Kontext verarbeitet werden. Keine Runtime-Promotion und keine Hörfreigabe durch den automatischen Kataloglauf. W3.3 bleibt `IN_ARBEIT`.


### AUDIO – finale Sonniss-Quellenindexierung (18.12.2026)

- Der automatische Sonniss-GDC-2026-Indexlauf ist erfolgreich. 347 Tracklist-Einträge gelesen; fünf ZIP-Central-Directories ausschließlich per HTTP Range indexiert. Es wurden null Audio-Bytes und null vollständige ZIP-Archive heruntergeladen.
- Ergebnis nach verschärfter Filterung: 14 Treffer, 11 Metadaten-Kandidaten. Abdeckung: Stoff/Klett 4, Controller/Schalter 4, Wasser 2, Schere 1. Unabgedeckt bleiben Zipper, echte Lüftergeräusche und Dünger-Dosierung.
- Ergebnisdatei: docs/assets/sonniss_gdc_catalog.json. Der Katalog enthält nur Metadaten; das öffentliche Repository enthält keine Sonniss-Audio-Binaries oder öffentlichen Hörproben-Artefakte.
- Lizenz v2.0 erlaubt kommerzielle Nutzung in fertigen Spielen ohne Attribution, verbietet aber eigenständige Weitergabe als SFX/Soundbibliothek sowie KI-/ML-Training. Private Verarbeitung der Audiodateien ist daher erforderlich.
- 2023-Archiv wurde geprüft, aber Range-Zugriff war nicht nutzbar (Primärserver ignoriert Range, Mirror lief in Timeout). Kein Full-Download-Fallback.
- OpenMOSS MOSS-SoundEffect v2.0 (Apache-2.0) ist ein geeigneter offener Text-to-SFX-Kandidat, benötigt aber CUDA; Standard-GitHub-Runner haben keine GPU. Keine kostenlose, verlässliche Standard-Action-Generierung.
- W3.3 bleibt IN_ARBEIT. Keine Runtime-Promotion, keine _OK-Markierung und keine automatische Hörfreigabe. Die Nutzerstichprobe dient nur zur Bestätigung der Klangrichtung; die nicht abgedeckten Cue-Familien bleiben offen.


### S08 – Importer wertet JSON und gepaarte Markdown-Frame-Tabelle gemeinsam aus (18.12.2026)

- Ursache des Importfehlers: Die bisherige Layout-Inferenz lief vor dem Einlesen des Summary-Markdowns und berücksichtigte daher ausschließlich JSON-Felder. Bei S08 stehen die entscheidenden Sequenzangaben in der Markdown-Tabelle „Raster / Frames“.
- Importer angepasst: Nach dem Einlesen des gepaarten Guides werden Layouts weiterhin zuerst aus expliziten JSON-Strukturen ermittelt. Falls dort kein Layout vorliegt, wird die Tabellenzeile anhand des exakten Zieldateinamens zugeordnet und die dokumentierte Frame-Notation ausgewertet. Nicht eindeutige oder nicht passende Angaben werden nicht geraten.
- S08-Zuordnung aus dem vorhandenen Summary: 17/17 Loops erkannt. 4x2 (2×4f) wird als row_groups, 3x2 (6f) als single_sequence interpretiert. Die ermittelten Werte werden in das importierte Manifest geschrieben; Quelldateien bleiben unverändert.
- Regressionstest ergänzt: Import eines JSON-/Markdown-Paars mit beiden Notationen und Prüfung der resultierenden Layouts.
- Commits: Test 5b36b001; Importer 5f83bb23; Regex-Korrektur abeae536 / 9ca73305; Test-Fixture-Korrektur 9b754d4e.
- Asset-Tool-Regression: Workflow #341 / Run 50244413325 auf Commit 9b754d4ef76a329ea1121c6e72bf5bf4d629bc46 erfolgreich. Alle 261 Asset-Tool-Unit-Tests bestanden; Python-Compileall erfolgreich. Der neue Markdown-Regressionstest und die bisherigen JSON-Inferenztests sind enthalten.
- Die S08-Layouts sind aus dem Summary vollständig 17/17 zugeordnet. Ein separater vollständiger S08-Asset-Importlauf wurde in diesem Schritt noch nicht gestartet; die Workflow-Dispatch-Aktion ist über die verfügbaren GitHub-Aktionen nicht verfügbar. Keine Runtime-Promotion oder Asset-Freigabe erfolgt.


### AUDIO – Beschaffungsweg konsolidiert (18.12.2026)

- Die separate Sonniss-Index-Action wurde verworfen und aus dem aktiven Repository entfernt; sie lieferte nur Metadaten und keine ausreichende P0-Abdeckung.
- Zentrale Beschaffung/Erzeugung ist `.github/workflows/audio-build-original-mvp-sfx.yml` („AUDIO · Build Original MVP SFX Candidates“). Sie erzeugt projekt-eigene Sounds, führt Audio-QA aus und dokumentiert die Provenienz/Lizenz.
- Keine zusätzlichen Audio-Actions oder parallelen Beschaffungskataloge. Die vorhandenen 38 Kandidaten werden nicht pauschal übernommen; der Generator wird auf die tatsächlichen Gameplay-Cues zugeschnitten und QA bleibt von Nutzerfreigabe getrennt.
- W3.3 bleibt IN_ARBEIT; keine Runtime-Promotion und keine `_OK`-Markierungen ohne Freigabekriterien.


### W3.3 – MVP-Audio bereinigt und auf tatsächliche Code-Cues reduziert (18.12.2026)

- Code-Abgleich: Im MVP werden nur Holz-/Beton-Footsteps (Tap-to-Walk), Zelt-Reißverschluss auf/zu, UI-Bestätigung, UI-Fehler, Level-up, Saat pflanzen, Wasser-Splash und Lüfter-Schalter tatsächlich ausgelöst.
- Alle Audio-Dateien ohne eindeutige individuelle Lizenz-/Quellenbelege und alle nicht vom MVP-Code benötigten Audio-Kandidaten werden entfernt. Musik, Samples und generische Altbestände bleiben nicht im MVP-Audio-Bestand.
- Kenney Impact Sounds 1.0: nur je zwei Holz- und Beton-Footstep-Takes (006/007) bleiben erhalten. CC0-1.0 ist mit der mitgelieferten Lizenzdatei, Quellenmanifest und SHA-256 belegt.
- Zentrale Action AUDIO · Build Original MVP SFX Candidates wird auf zehn projekt-eigene SFX reduziert: vier Zipper-Varianten, UI-Bestätigung, UI-Fehler, Level-up, Saat pflanzen, Wasser-Splash und Lüfter-Schalter. Keine weiteren Audio-Actions.
- Die Action erstellt eine einzige zusammengefasste Hörprobe mit acht Stichproben (zwei Footsteps, vier Zipper, sechs UI-/Growroom-Cues) und veröffentlicht sie ausschließlich als Workflow-Artefakt außerhalb von game_assets.
- AudioService wird auf zehn tatsächlich verwendete Cue-Familien reduziert. Vier unabhängige SFX-Player und Round-Robin bleiben unverändert.
- Alle Dateien bleiben QA-only; kein Runtime-Sync, keine OK-Freigabe und keine Hörfreigabe durch Automation. W3.3 bleibt IN_ARBEIT, bis der Nutzer die Hörprobe freigegeben hat.


### CHARACTER ANIMATION – ANIM-C01-RIG Fortschritt (2026-12-18)

- **Umsetzung:** Commit `5a3ba31` stellt die zuvor vorhandene modulare C01-Montage in `lib/game/c01_character_sprite.dart` wieder her und führt Idle- sowie Walk-Bewegung auf derselben Komponenteninstanz aus. Commit `239d718` entfernt den nicht mehr verwendeten Full-Body-Framepfad; Commit `1771e41` verdrahtet den Walker direkt mit der modularen Rig-Phase.
- **Montierte Runtime-Teile:** Torso `body_01`, Hose/Becken `body_02`, Oberarm `body_04`, Unterarm `body_05`, Unterschenkel `body_07`, Schuhe `body_08`, Kopf `head_hands_01`, Augen `face_parts_3q_01`, Mund `face_parts_3q_09`, Hände `head_hands_05`. Links/rechts werden als getrennte Layer geführt; der Gegenseiten-Look verwendet derzeit horizontale Spiegelung der generischen Gliedmaßen-Sprites.
- **Animation:** Arme und Unterarme schwingen gegenläufig zu den Beinen; die Idle-Vorschau nutzt dieselbe Layer-Montage mit reduzierter Bewegung. Reduced-Motion deaktiviert die Animation. Die bestehende Tap-to-Walk-Bewegungssteuerung liefert weiterhin die Phase.
- **Regressionstests:** `test/game/walker_and_world_stage_test.dart` prüft alle 15 montierten Layer sowie die gemeinsame Rig-Nutzung in Idle und Walk. `test/ui/onboarding/character_selection_screen_test.dart` prüft, dass die Charakterauswahl die modulare Montage zeigt.
- **Bewusste QA-Grenze:** Der Rig-Blueprint bleibt `renderReady=false`; Gelenkkoordinaten sind provisorisch, per-Asset-Anker nicht anatomisch kalibriert. Die derzeitige Montage ist daher ein wiederhergestellter, animierter Integrationsstand – noch keine finale anatomische Gelenk-Rig-Freigabe. Smartphone-Sichtprüfung, Anschluss-/Fußanker-Kalibrierung, Spiegelungsprüfung und CI-Nachweis stehen aus.
- **Offen:** Gelenkrotationen um echte Schulter-/Ellbogen-/Hüft-/Knie-Pivots statt der aktuellen oberen Sprite-Anker; Bein-/Schuhanschlüsse prüfen; visuelle Tests und Flutter-Quality-CI erfolgreich abschließen.


### S08 – Drive-Quellenpfad korrigiert (18.12.2026)

- Fehleranalyse von One-Scene-Lauf #102 / Run `50245972974`: JSON-/Markdown-Import erfolgreich (28 Manifest-Einträge; alle 17 Loop-Layouts erkannt). Der Resolver scheiterte danach, weil nur 18 Bilddateien synchronisiert waren; 10 deklarierte Manifest-Quellen fehlten im lokalen Szenenverzeichnis. `scene_sync_report.json` bestätigte 18 Transfers, 0 nicht zugeordnete Downloads und 0 Transferfehler.
- Root Cause in der Workflow-Konfiguration: Der One-Scene-Workflow verwendete für S08 weiterhin die globale Drive-Root-ID `1LCEfE12TT5wLepw6aqlqmcrJuBkD3yPb`, obwohl der bereitgestellte S08-Link direkt auf den Szenenordner `1vov9oKKXZAclQNyD7powsxxQa86aBTQY` zeigt.
- Korrektur: S08 verwendet jetzt die direkte Ordner-ID mit `--folder-is-scene`; andere Szenen behalten den bisherigen globalen Root-Pfad. `sync_drive_transfer.py` unterstützt direkte Szenenordner für Drive API, gdown und rclone. Kanonische `scenes--S08_stadtpark--...`-Dateinamen werden deterministisch auf die Manifest-Zielpfade abgebildet; unbekannte Quellen bleiben fail-closed.
- Regressionstest ergänzt: direkter Szenenordner wird ohne Root-Ordner-Suche geladen. Asset-Tool-CI erfolgreich: Run `50246894505`, Commit `2b53d0dd3eabcc437255cb98e29fca194bf53a35`; 262 Tests bestanden, Compileall erfolgreich.
- Ein neuer vollständiger S08-Importlauf mit der korrigierten Ordner-ID steht noch aus. Der One-Scene-Workflow ist manuell startbar: `.github/workflows/assets-process-one-scene.yml`, Szene `S08_stadtpark`. Bis zum erfolgreichen Lauf keine Runtime-Promotion oder Asset-Freigabe.


### S08 – erneuter Importlauf #103: Drive-Inventar bleibt unvollständig (18.12.2026)

- One-Scene-Lauf #103 / Run `50247652853` verwendete nachweislich den direkten S08-Ordner. Download und Dokumentenimport waren erfolgreich; der Fehler trat erneut erst bei der Manifest-Quellenprüfung auf.
- Das Drive-Transfer-Log weist genau 20 Einträge aus: 18 Bilder sowie `S08_stadtpark_manifest.json` und `S08_stadtpark_summary.md`. `scene_sync_report.json`: 18 Transfers, 0 nicht zugeordnete Quellen, 0 Transferfehler. Damit ist die frühere Vermutung, allein die falsche Root-Ordner-ID sei Ursache, durch Lauf #103 nicht bestätigt.
- Das Manifest enthält 28 Assets. Es fehlen im heruntergeladenen Ordner diese zehn Quellen: `patrol_officer_inspect`, `park_evening_mist`, `buddy_alex_walk`, `buddy_sam_sit_walk`, `buddy_marco_sit_run`, `patrol_officer_night_walk`, `witness_dogwalker_park`, `park_animals_squirrel_bird`, `park_ambient_leaves_moths`, `hangout_prop_loops`.
- Die 17 Loop-Layouts werden weiterhin korrekt aus JSON + Summary erkannt. Der Importer darf die zehn fehlenden Assets nicht durch Duplikate oder angenommene Dateizuordnungen ersetzen. Nächster technischer Schritt ist die Prüfung der tatsächlichen Drive-Ordnerstruktur/Dateifreigaben und ein vollständiger Sync aller 28 Quellen.
- Keine Bildverarbeitung, QA-Freigabe, Veröffentlichung oder Runtime-Promotion erfolgt. S08 bleibt offen.

### MAP-01 – Stadtkarte als eigener Navigationsscreen integriert (18.12.2026)

- Neue `CityMapScreen`-Vorschau mit dem vorhandenen Master-Artwork unter `game_assets/scenes/city_map/l1_base/city_master.webp`; fünf aktuell implementierte MVP-Ziele: Wohnung, Growshop, Seedshop, Warenlager und Entsorgung.
- Der Karten-HUD-Shortcut öffnet jetzt eine eigene Route statt des bisherigen Bottom-Sheets. Growshop/Seedshop verwenden die vorhandenen Shop-Routen; die übrigen Ziele wechseln zur aktiven World-Szene. Die Karte verändert keine Save-Daten.
- Artwork wird als Import-/Review-Vorschau gebündelt, nicht als runtime-approved Asset. Hotspot-Positionen sind vorläufig und müssen anhand der tatsächlichen Mastergrafik visuell kalibriert werden. S05–S08 sind noch keine aktiven `SceneId`-Ziele; S04 bleibt ein Innenraumzugang über die Wohnung.
- Widget-Tests für Kartenziele und Zurück-Aktion ergänzt. Vollständiges Flutter-Quality-Gate und Geräte-Sichtprüfung stehen noch aus; keine Runtime-Freigabe erteilt.


### AUDIO – Footstep-Oberflächen präzisiert (18.12.2026)

- Holz-Footsteps sind ausschließlich für die Treppe im Growshop hinunter zum Seedshop vorgesehen; sie sind kein allgemeiner Indoor-/World-Footstep.
- Beton-Footsteps decken Stadtwege und harte Außenflächen ab.
- Laminat-Footsteps werden für Innenräume benötigt; Kies-Footsteps für die Wege im Stadtpark (S08).
- Der vorhandene Kenney-Import enthält nur Holz und Beton. Laminat und Kies sind daher noch offene Beschaffungs-/QA-Cues; keine Holz-Substitution und keine Runtime-Promotion.
- Die bestehende AudioService-/Round-Robin-Architektur bleibt unverändert. Die Oberflächen-Zuordnung wird erst mit den tatsächlich vorhandenen und freigegebenen Takes erweitert.


### AUDIO – Inventur und Synthese-Qualität präzisiert (18.12.2026)

- Footsteps sind materialgebunden: Holz ausschließlich auf der Treppe Growshop → Seedshop, Beton auf Stadtwegen, Laminat in Innenräumen und Kies im Stadtpark (S08). Für Laminat und Kies fehlen noch zwei QA-Takes je Oberfläche; keine Materialsubstitution.
- Aktueller Audio-QA-Bestand bleibt 14 Dateien (10 eigene SFX + 4 Kenney-CC0-Footsteps). Der erweiterte Oberflächenbedarf ergibt nach Beschaffung/Generierung 18 Footstep-Datensätze insgesamt.
- Die Original-Synthese wurde auf mehrschichtiges Foley umgestellt: Boden-/Materialbett, kurze Transienten, gedämpfte Resonanzen und deterministische Mikrovariation. Saat pflanzen, Wasser-Splash und Lüfter-Schalter erhalten jeweils eigene physikalisch plausiblere Klangmodelle; Level-up erhält eine weichere, abklingende Chime-Struktur.
- Generatorversion 2.3.0; Regressionstests decken deterministische Ausgabe, Nicht-Stille, Signalgrenzen und Cue-Unterscheidung ab.
- Offizielle technische Grundlage: SciPy SOS-Filter für numerisch robuste Filterung und FFmpeg Loudness-/True-Peak-Werkzeuge nur passend zum jeweiligen Material; kurze Foley-One-Shots werden nicht pauschal auf Musik-LUFS normalisiert.
- Hörfreigabe bleibt beim Nutzer. Alle Ausgaben bleiben QA-only; kein _OK und keine Runtime-Promotion.


### S08 – Root Cause aus One-Scene-Lauf #105 (18.12.2026)

- Aktueller Lauf: [#105](https://github.com/MrLongNight/GrowCrafter_Academy/actions/runs/50254188685), Artifact `scene-S08_stadtpark-qa-105`.
- Korrigierte Diagnose anhand des echten Drive-Logs und visueller Prüfung des QA-Snapshots: gdown lädt 27 Bilder + Manifest + Summary (29 Dateien). 18 Bilder tragen bereits die erwarteten Namen. Neun weitere Bilder sind in Drive vorhanden, heißen aber nur numerisch (`179756…jpg`) und wurden mangels expliziter Zuordnung nicht importiert.
- Die neun numerischen Dateien wurden anhand ihres Bildinhalts und der Manifest-/Summary-Beschreibungen eindeutig den Asset-Positionen 20–28 zugeordnet. Die neun Zuordnungen sind in `game_assets/transfer_mapping.json` hinterlegt und durch einen Regressionstest abgesichert.
- Nach diesen Zuordnungen bleibt in der 28er-Liste genau eine nicht im Snapshot vorhandene Quelle: `patrol_officer_inspect__loop4x2__l_NEW.png` (Manifest-Position 10). Diese Datei darf nicht durch `patrol_officer_walk` dupliziert oder aus einem anderen Asset synthetisiert werden.
- Ein push-basierter S08-Verifikationslauf wurde eingerichtet, damit Mapping-Änderungen den One-Scene-Workflow automatisch starten. Lauf #106 prüft die korrigierten Zuordnungen. Ergebnis und nächster Blocker werden nach Abschluss dokumentiert.
- Bis 28/28 Quellen vorhanden, Verarbeitung und QA bestanden sind, bleibt S08 nicht veröffentlicht und nicht runtime-freigegeben.


### S08 – Verifikation nach expliziter Zuordnung der neun Drive-Dateien (18.12.2026)

- Automatischer Lauf [#106](https://github.com/MrLongNight/GrowCrafter_Academy/actions/runs/50254860843) bestätigt: alle neun numerisch benannten Dateien werden jetzt korrekt importiert. Transfer: 29/29 Dateien, 29 zugeordnet, 0 nicht zugeordnet, 0 Transferfehler.
- Der Importer kompiliert Manifest + Summary erfolgreich. Die Prüfung findet jetzt genau eine fehlende Quelle statt: `scenes/S08_stadtpark/l2_dynamic/patrol_officer_inspect__loop4x2__l_NEW.png`.
- Damit ist der bisherige Mapping-Fehler behoben; S08 ist weiterhin nicht importiert/veröffentlicht, weil die Quelle für Manifest-Asset 10 im aktuellen Drive-Download nicht enthalten ist. Keine Duplikation oder Ersetzung mit `patrol_officer_walk`.
- Der Workflow-Fallback für push-basierte S08-Verifikation setzt nun auch bei nicht vorhandenen manuellen Inputs `SCENE_ID=S08_stadtpark` und `KEYING_PIPELINE=two-pass`.
- Nächster Schritt: genau die originale Datei `patrol_officer_inspect__loop4x2__l_NEW.png` im verknüpften S08-Drive-Ordner bereitstellen und One-Scene erneut starten. Danach müssen 28/28 Quellen, Verarbeitung, QA und Veröffentlichung separat erfolgreich sein.


---

## 8. Zentrale Koordinationsprüfung & Strategie-Update (2026-12-18, 11:08 CET)

**Geprüfter Code-Stand vor diesem Plan-Commit:** `ceb2bab8dae0b9d76ce5eb8ca01d371d27787186`. Dieser Audit wurde anschließend als reiner Dokumentations-Commit `f00fb63475e264ac0b989457b9ee73cd312a70e8` auf `main` gesichert; dieser ist der aktuelle HEAD. Die letzten Code-Änderungen vor dem Audit betreffen vor allem S08-Transfer-/Importer-Korrekturen und die TTS-/SFX-Workflows. Der Plan ist die verbindliche Statusquelle; ältere Einträge darunter sind Verlauf und werden durch diesen aktuellen Audit überschrieben, nicht rückwirkend gelöscht.

### 8.1 Aktueller belastbarer Stand

| Workstream | Status | Nachweis / Blocker | Nächster konkreter Schritt |
|---|---|---|---|
| **1 Character Animation** | `IN_ARBEIT` | C01-Idle-/Reduced-Motion-Basis vorhanden; echter alternierender Walkcycle bleibt Abnahmekriterium. Vorhandene Konzepte/Fremdexports sind nicht automatisch Runtime-Frames. | Nur die sechs benötigten Walk-Frames aus der freigegebenen Referenz fertigstellen; Canvas, Fußanker, Loop, Links/Rechts und Reduced Motion prüfen; dann gezielter CI-Lauf. Rig-Teile nicht neu montieren. |
| **2 Audio Assets / SFX** | `IN_ARBEIT` | SFX-Import-Run `50266935583` scheiterte beim Download: erwartetes ZIP war tatsächlich eine 28.783-Byte-HTML-Seite. Das ist kein erfolgreicher Asset-Import; das Pack wird nicht als Quelle vorausgesetzt. Runtime-Freigabe/Hörfreigabe bleibt aus. | Den fehlerhaften Download-Endpunkt nicht weiter blind wiederholen. Erst einen tatsächlich erreichbaren, lizenzrechtlich belastbaren Direktdownload verifizieren; danach Archivtyp, Größe, Lizenzdatei und Hash prüfen, erst dann Import. Parallel vorhandene geeignete CC0-Quellen weiter nutzen. |
| **3 World & Scenes** | `IN_ARBEIT` | S08-Korrekturcommits sind auf `main`; Lauf `50272291458` auf HEAD `ceb2bab` erreichte Download, Dokumentimport, Manifestauflösung und Verarbeitungsplan, scheiterte aber in `PROCESS_IMAGES`; QA/Veröffentlichung wurden übersprungen. Der zugehörige Asset-Tool-Testlauf `50272291623` ist grün. Damit ist S08 noch nicht importiert/veröffentlicht. | Den konkreten Fehler aus `build/process_images.log` bzw. den QA-Artefakten auslesen und genau diesen Verarbeitungsschritt korrigieren. Keine weitere Transfer-Änderung, solange der Fehler nach dem Transfer liegt. Danach einen einzelnen gezielten S08-Lauf mit expliziter Szenenauswahl; Erfolg erst bei QA + Veröffentlichung melden. |
| **4 Gameplay & Integration** | `IN_ARBEIT` | WorldStage-/HUD-/Smart-Monitor-/S10-Verdrahtung ist implementiert dokumentiert. Quality-Run `50272209709` ist grün auf `e4a905d`, aber nicht auf dem aktuellen HEAD `ceb2bab`; kein passender APK-Nachweis auf exakt demselben SHA. | Zuerst Character-/S08-/Audio-Änderungen integrieren und einfrieren; dann vollständigen Quality-Lauf und APK-Build auf demselben SHA. Erst danach die offenen Save-/S03-S04-Integrationstests und Smartphone-QA. |
| **5 TTS / Voice Pipeline** | `IN_ARBEIT`, Modellzugang blockiert | Smoke-Test `50265093871` lief erfolgreich, belegt aber nur Workflow-Scheduling. Die eigentliche Hörprobengenerierung `50265203687` scheiterte mit Hugging Face `403 GatedRepoError`: `SebastianBodza/Kartoffelbox-v0.1` ist für den verwendeten Token nicht freigeschaltet. Es wurden keine Hörproben erzeugt. | Keine weiteren identischen Retries. Zuerst Modellzugang/Tokenberechtigung und Lizenzbedingungen klären. Nur wenn rechtlich und technisch verifiziert, gezielter erneuter Einzeltest. Alternativen erst nach vollständiger Prüfung von Modell, Lizenz, Gewichtszugriff, Runtime, Hardwarebedarf und reproduzierbarem Output vorschlagen. |
 
### 8.2 CI-/Release-Gate

- Der geprüfte Code-HEAD ist `ceb2bab8dae0b9d76ce5eb8ca01d371d27787186`; aktueller `main`-HEAD nach dem Plan-Update ist `f00fb63475e264ac0b989457b9ee73cd312a70e8` (nur Dokumentation).
- `DEV · Asset Tool Tests` `50272291623` ist auf diesem HEAD erfolgreich.
- `DEV · Quality Checks` `50272209709` ist erfolgreich, aber auf dem Vorgänger `e4a905d43c5d8457cb1eebabe2c092b4506410e2`; nicht als Nachweis für den aktuellen HEAD werten.
- `ASSETS · Process One Scene` `50272291458` ist auf aktuellem HEAD fehlgeschlagen.
- Der TTS-Smoke-Test ist kein Nachweis für generierte Audioausgabe; die echte Generierung ist wegen 403 fehlgeschlagen.
- **Kein Smartphone-Test und keine Release-Freigabe**, bis Quality und APK auf exakt demselben aktuellen integrierten SHA erfolgreich sind und die jeweiligen Nutzer-Sicht-/Hörfreigaben vorliegen.

### 8.3 Überarbeitete Arbeitsstrategie

1. **Fünf Fach-Chats, ein Koordinations-Chat.** Jeder Fach-Chat besitzt nur seine klar abgegrenzten Dateien/Assets und liefert Status, Commit-SHA, Test-/Workflow-Run-IDs, konkrete Blocker und nächsten Schritt. Dieser Chat konsolidiert den Master-Plan und löst Scope-Konflikte.
2. **Keine konkurrierenden Änderungen an gemeinsamen Dateien.** `docs/implementation/MVP-Implementierungsplan.md` wird zentral koordiniert. Fach-Chats melden Statusänderungen als Update-Block; parallele Plan-Edits nur nach vorheriger Abstimmung.
3. **Fehlerursache vor erneutem Lauf.** Fehlgeschlagene Pipeline nicht mit identischen Parametern wiederholen. Zuerst den fehlgeschlagenen Job, Step, Log und das konkrete Artefakt auswerten. Danach genau eine gezielte Korrektur und ein isolierter Test.
4. **Technische Gates getrennt halten:** Quelle/Lizenz → Download/Integrität → Import/Verarbeitung → technische QA → Runtime-Integration → Nutzer-Sicht-/Hörfreigabe. Ein früheres Gate ersetzt kein späteres.
5. **CI sparsam und aussagekräftig:** Kleine, abgeschlossene Änderungspakete; lokale Formatter-/Unit-Checks vor Push; keine Push-Schleifen, die Quality-Läufe gegenseitig abbrechen. Quality und APK am Ende auf demselben SHA ausführen.
6. **TTS parallel, aber isoliert.** Hörproben und Emotionstags sind ein eigenständiges Entwicklungsziel. Keine Abhängigkeit für SFX- oder Gameplay-Fortschritt; keine Integration ins Spiel vor erfolgreicher Zugangs-, Lizenz-, Qualitäts- und Nutzerprüfung.
7. **MVP zuerst, Dekoration später.** Priorität bleibt: Gameplay-Kern und Stabilität → C01-Walkcycle → S08-/MVP-Szenen-Import → P0-SFX → TTS-Freigabe/Integration → E2E/Performance → Store/Beta. MAP-01 und dekorative Ambience dürfen den Kernloop nicht blockieren, sofern sie nicht als MVP-Abnahmekriterium festgelegt sind.

### 8.4 Zentrale Koordinationsentscheidung

Die bisherigen fünf ChatGPT-Pakete der Welle G sind Implementierungspakete und nicht mit den fünf laufenden Fach-Workstreams gleichzusetzen. Die Workstream-Aufteilung lautet verbindlich: **Character Animation / Audio Assets / World & Scenes / Gameplay & Integration / TTS**. Der aktuelle TTS-Chat wird als fünfter Workstream geführt. W3.3 bleibt der zentrale SFX-Task; TTS erhält `TTS-01` als Arbeitskennung, ohne neue Verwaltungsdatei oder separate Statusverwaltung.
