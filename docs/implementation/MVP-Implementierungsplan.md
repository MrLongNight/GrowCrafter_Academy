# MVP-Implementierungsplan (v2 – Großes Datenmodell & Multi-AI-Workflow)

**Stand:** 16.12.2026 · **Status:** Verbindlicher MVP-Arbeitsplan (ersetzt den bisherigen Wasserfall-Plan M0–M11)  
**MVP-Ziel (Release 1.0):** MVP-Kerntracks (`T1`, `T8`, `T9` aus `skill_tree.json`) abschließbar, ein vollständiger Indoor-Grow (Keimung bis Curing) inkl. `S01_growshop` und `S02_seedshop` (Saatgut) durchspielbar, Überschuss nach KCanG legal entsorgbar, Speichern/Laden/Offline funktioniert.

---

## 1. Verbindliche Architektur- & Prozessentscheidungen (Stand 15.12.2026)

| Thema | Verbindliche Festlegung |
|---|---|
| **Datenmodell (exklusiv)** | Es wird **ausschließlich das große Datenmodell** genutzt: `assets/data/skill_tree.json` (`1.1.0`), `assets/data/growshop_catalog.json` (`1.0.0`, `S01_growshop`) und `assets/data/seedshop_catalog.json` (`1.1.0`, `S02_seedshop`). Die alten MVP-Altdateien (`catalog.json`, `course_unlock_map.json`, altes `strains.json`) werden nach Migration der Runtime-Adapter vollständig abgelöst. |
| **MVP-Zuschnitt (v1.0)** | Aktiv im MVP sind die als `is_mvp_core: true` markierten Kerntracks **T1** (Erde & Indoor), **T8** (Genetik, Samen & Stecklinge) und **T9** (Ernte, Trocknung & Curing) – beginnend mit Tier 1 (`T1_S1` 6 Units, `T8_S1` 4 Units, `T9_S1` 5 Units = 15 Basis-Units; Tier 2/3 sukzessive nach Gemini-Content-Freigabe) – sowie **`S01_growshop`** und **`S02_seedshop` (nur Saatgut; die 15 Klone bleiben gemäß `DMI-ADR-05` bis F1 + Legal-Review deaktiviert)**. Tracks `T2–T7` und die 8 Seminare (`SEM_01–SEM_08`) bleiben im Schema vorbereitet für v1.1+. |
| **Visual- & Audio-MVP** | **5 Kern-Szenen:** `S01_growshop`, `S02_seedshop`, `S03_wohnzimmer`, `S05_schlafzimmer_growzelt`, `S11_entsorgung` + Pflanzenkörper-Sprites + Basis-Charakter + P0-Interaktions-SFX. Übrige 6 Szenen (`S04`, `S06`, `S07`, `S08`, `S09`, `S10`) und Ambience-Randomizer folgen in v1.1. |
| **Content- & Bild-Quelle** | **Gemini** liefert sämtliche Kursinhalte, Fragenpools sowie sämtliche neuen Bild-Assets (Import via GitHub Action `ASSETS · Process One Scene`). **Game Asset Studio / NebulaCafe ist abgekündigt**; keine NebulaCafe-Lizenzfreigabe (`D-042`) mehr erforderlich, Altbestände unter `old_assets/` bleiben ungenutzt. |
| **Lokale Vorab-Checks** | **Antigravity** führt `dart format`, `flutter analyze --fatal-infos`, `flutter test`, `tool/check_coverage.py`, `tool/check.dart` und Python-Tests **lokal in der VM vor jedem Push** aus (`D-014`-Update). GitHub Actions auf `main` bleibt verbindlicher End-Nachweis. |
| **Git-Workflow** | Weiterhin direkt auf `main`, kleine logische Commits nach Schema `[<Welle/Akteur>] <TaskID>: <kurz was>` (z. B. `[W0] W0.2: CI requirements fixen`, `[GPT] GPT-01: Growshop Equipment-Mapping`). |

---

## 2. Status Quo & Kritische Altlasten (Audit-Stand Commit `33bf610`)

**Bereits stabil vorhanden:** Core-Fundament (`lib/core/`, 73 Dateien, ≥ 90 % Coverage), `SimClock`/`SeededRng`, atomares `SaveRepository` (Schema v8), Offline-Catch-up im Isolate, Klimamodell, Pflanzenphysiologie, Diagnose, Ernte/Trocknung/Curing, CanG-Besitzlogik, Wallet/Ledger, Read-Only-Parser (`AcademySkillTree`, `ProductCatalog`), Onboarding (Alter/Recht/Charakter), HUD, Shop-/Grow-Room-/Harvest-Basis-UI.

**Kritische Defekte (müssen in Welle W0/W1 behoben werden):**
- **B1 Category-ID-Mismatch:** `EquipmentActions.setFan` (`'climate'`) & `PlantActions.harvest` (`'harvest'`) passen nicht zu den Unlock-IDs → dauerhafte Sperre. Wird direkt bei Umstellung auf `skill_tree.json`-Unlocks behoben.
- **B2 Equipment-Type-Mismatch:** `SimulationEngine._equipmentFor` sucht camelCase (`ledLamp`, `exhaustFan`, `circulationFan`), Shop speichert snake_case → UI-Steuerung ohne Wirkung; ohne Zelt läuft fälschlich ein 100W-Default-Setup.
- **B3 Kern-Loop unvollständig:** Keine UI für `plantSeed` und `removeDeadPlant`; `ShopScreen` blockiert 2./3. Topf (`!installed`); Lernen & Tagebuch in `AcademyShellScreen` deaktiviert.
- **B4 Job-System nicht verdrahtet:** `MyApp` injiziert weder `JobDef` noch UTC-Offset an `ForegroundTicker`, `AppLifecycleService` und `GrowRoomScreen` → kein Schichtlohn (D-059), fail-safe Aktionssperre bei gesetztem Job.
- **B5 Non-recursive Assets in `pubspec.yaml`:** `- assets/content/` und `- assets/audio/` bündeln keine Unterordner in der APK.
- **B6 CI dauerhaft rot & Guardrails übersprungen:** `dev-quality-checks.yml` installiert nicht `tool/assets/requirements.txt` (`requests` fehlt) + 3 Fehler in `test_sync_scene_direct.py` → bricht vor `dart run tool/check.dart` ab; außerdem `--no-fatal-infos` und fehlender Trigger `assets/data/**`.
- **B7 Sprachwahl nicht persistiert:** `my_app.dart` ändert nur `_selectedLocale.value`, nicht `GameState.settings.language`.
- **B8 FlameGame im `build()`:** `GrowRoomScreen` instanziiert `GrowRoomGame` bei jedem 1s-Rebuild neu.
- **B9 l10n-Bypass & Monolith-UI:** 208× `_t(context, de, en)` + hartkodiertes Deutsch in `HomeScreen`; UI-Screens teils > 1.000 LOC.
- **B10 KCanG-Stecklings-Widerspruch:** `seedshop_catalog.json` hat `kcang_counts_as_plant_on_purchase: true`, `COMPLIANCE.md §1` sagt Zählung ab Einpflanzen → Klone bleiben strikt gesperrt bis F1 + Legal-Review.

---

## 3. Rollenabgrenzung & Token-effiziente Orchestrierung

| Akteur | Exklusive Verantwortung | Tabu / Out-of-Scope |
|---|---|---|
| **Antigravity (Orchestrator + Subagenten)** | Gesamter Dart/Flutter/Flame-Code, Core-Simulation, DMI-Runtime-Adapter, Save-Migrationen, UI/l10n-Verdrahtung, CI/Tooling, Tests, A11y-Audit, lokale Vorab-Checks & Pushes. | Keine eigenen erfundenen Lerninhalte, keine Bildgenerierung. |
| **Gemini (Extern)** | Alle fachlichen Kursinhalte (DE), alle Fragenpools (DE), sämtliche neuen 2D-Bild-Assets (Import via `ASSETS · Process One Scene`). | Kein Dart-Code, keine CI-Änderungen. |
| **ChatGPT (Extern, Aufgaben `GPT-01`–`GPT-06`)** | Strukturierte Daten-Mappings für das große Datenmodell, `brand_registry.json`, DE→EN-Übersetzungen (ARB & fertige Gemini-Kurse), Dokumentations-Sync, Store-/Datenschutz-/Beta-Texte, Post-MVP Seminar-Metadaten + **Status-Updates in dieser Datei**. | **Kein** Dart-/Flutter-Code, **keine** Kursinhalte/Fragenpools DE (Gemini), **keine** Bild-Assets (Gemini), keine `approved`-Freigaben ohne Nutzer. |
| **Projektverantwortlicher (Nutzer)** | Freigabe von `DMI-ADR-01..06`, Fakten-Review (`approved`), Sichtprüfung der Gemini-Assets (`*_OK`), finale Impressum-/Datenschutz-Daten & Beta-Steuerung. | – |

### Antigravity Subagenten- & Token-Spar-Strategie
1. **Tiering nach Aufgabenkomplexität (spart Tokens & Laufzeit):**
   - **`flash_lite` / `flash`-Subagenten:** Read-only Codebase-Lookups, Dokumentations-Checks, mechanische Refaktorierungen (z. B. `_t()` → ARB-Keys extrahieren), Boilerplate-Test-Scaffolding, Fixture-Updates.
   - **Standard-/Orchestrator-Modell (`inherit`):** Komplexe Core-Architektur (`SimulationEngine`, DMI-Runtime-Adapter, Save-Migrationen), Multi-File-Integration und Endabnahme.
   - **Spezialist `flutter_a11y_agent`:** Gezieltes WCAG-/Semantics-/Skalierungs-Audit in Welle W4.
2. **Parallele Wellen mit disjunkter File-Ownership:** Subagenten bearbeiten pro Welle streng getrennte Pfade (`lib/core/**` vs. `lib/ui/**` vs. `.github/**`+`tool/**` vs. `lib/game/**`). Der Orchestrator führt am Ende der Welle einmalig den Gesamt-Check aus (`format`, `analyze`, `test`, `coverage`, `check.dart`) und pusht **einen** sauberen Commit.

---

## 4. Arbeitsplan nach Wellen (W0–W5)

### Master-Status-Übersicht (von Antigravity & ChatGPT aktuell zu halten)

| Task-ID | Welle | Akteur | Thema | Status | Zuletzt aktualisiert |
|---|---|---|---|---|---|
| `W0.1` | W0 | Nutzer + AGY | `DMI-ADR-01..06` in `DECISIONS.md` festschreiben + `D-014` (lokale Checks) & `D-042` (Gemini-only Assets) aktualisieren | `ABGENOMMEN` | 2026-12-15 |
| `W0.2` | W0 | AGY (`flash`) | CI reparieren (`requirements.txt`, `test_sync_scene_direct.py`, `assets/data/**`-Trigger) + VM-SDK auf 3.50.3 aktualisiert (`--fatal-infos` nach `W2.2`) | `ABGENOMMEN` | 2026-12-15 |
| `W0.3` | W0 | AGY (Core) | Core-Bugs B2 (Equipment-Alias) + B4 (`JobDef`/Offset-Wiring in `MyApp`) + B5 (`pubspec.yaml`) + B7 (Locale-Save) + B8 (`GrowRoomGame` nicht in `build()`) fixen | `ABGENOMMEN` | 2026-12-15 |
| `W0.4` | W0 | AGY (`flash`) | Manuelle QA-Workflows ausführen: 200-Seed-Balancing (`dev-qa-simulation-balance.yml` → `docs/balance_report.md` ✅) & API-30/35-Backup-Restore (API-30-Emulator-Boot-Race in CI offen) | `IN_ARBEIT` | 2026-12-16 |
| `GPT-01` | W0/W1 | **ChatGPT** | `growshop_equipment_mapping.json` (148 Produkte → Slots/Verbrauch) + `starter_setup.json` (`DMI-ADR-04/06`) | `ABGENOMMEN` | 2026-12-16 |
| `GPT-02` | W0/W1 | **ChatGPT** | `seedshop_strain_mapping.json` (34 Angebote → `StrainDef`, 15 Klone + 2 reguläre Samen gesperrt) + `brand_registry.json` (`COMPLIANCE §4`) | `ABGENOMMEN` | 2026-12-16 |
| `W1.1` | W1 | AGY (Core) | **DMI-Runtime-Kern:** Neuer `AcademyProgressService` + `UnlockService` (`unlock_any_of` OR-Semantik, Save-Schema v9) + `GrowshopService` & `SeedshopService` (Seed-Packs vs. Einzelsamen, Klone gesperrt, `price_coins`) + B1-Fix; Alt-Kataloge abgelöst | `ABGENOMMEN` | 2026-12-16 |
| `W1.2` | W1 | AGY (UI) | **Shop- & Grow-Room-Loop (B3):** `S01_growshop`- (`DmiGrowshopScreen`) & `S02_seedshop`-Screens (`SeedshopScreen`) auf neuem Datenmodell, Multi-Pot-Equip (3 Töpfe), `plantSeed`- & `removeDeadPlant`-UI, `JournalScreen` aktiviert | `ABGENOMMEN` | 2026-12-16 |
| `W1.3` | W1 | AGY (UI) | **Academy-Navigation, eBook-Reader (M8.4) & Prüfungs-UI (M8.5):** Track (`T1/T8/T9`) → Stage → Unit Navigation, eBook-Reader & `ExamEngine`-Prüfungs-UI gegen `skill_tree.json` (mit „Inhalt in Vorbereitung“-State für fehlende Gemini-Units) | `ABGENOMMEN` | 2026-12-16 |
| `W1.4` | W1 | AGY (`flash`) | **M8.10 Restpunkte, M10.2 Debug-Menü & M10.3 Backup-UI:** Save Export/Import, Log-Export, App-Version, Debug-Menü (`isDebugBuild`) | `ABGENOMMEN` | 2026-12-16 |
| `W2.1` | W2 | Gemini + Nutzer + AGY | **Gemini-Content-Import (DE):** Kurse inhaltlich fertig; aktuell Erstellung von eBook-PDFs, Podcast-Audio & WeedTube-Videos, anschließend Einbindung in die App + Fakten-Freigabe (`approved`) | `IN_ARBEIT` | 2026-12-16 |
| `W2.2` | W2 | AGY (`flash`) | **l10n-Bereinigung (B9):** Alle 314 `_t()`-Aufrufe in `lib/ui/` mit 100 % DE/EN-Parität nach `app_de.arb`/`app_en.arb` migriert & `tool/check.dart` gegen `_t()` geschärft | `ABGENOMMEN` | 2026-12-16 |
| `GPT-03` | W2 | **ChatGPT** | **DE→EN-Übersetzung:** EN-Übersetzung der freigegebenen Gemini-Kursteile & Fragenpools (ARB-Parität bereits 100 % grün nach `W2.2`) | `OFFEN` | 2026-12-16 |
| `GPT-04` | W2 | **ChatGPT** | **Dokumentations-Sync:** Rechtsstand 2026-12-10 vereinheitlicht, aktiver Gemini-MVP-Asset-Tracker, Save-Schema v9 und Balance-Report-Verweise synchronisiert | `ABGENOMMEN` | 2026-12-16 |
| `BRAND-01` | W0 | **ChatGPT** | Original-SVGs integrieren: Android Launcher-App-Icon als VectorDrawable, offizielles Academy-Logo in Intro und Hauptmenü, Asset-Registrierung und Widget-Tests (`pubspec.lock` nachgezogen) | `ABGENOMMEN` | 2026-12-16 |
| `W3.1` | W3 | Gemini + Nutzer | **Gemini-Asset-Import (5 MVP-Szenen):** `S01_growshop` ✅ (298 `*_OK.webp`) & `S02_seedshop` ✅ (124 `*_OK.webp`) in `assets/scenes/` & `assets/manifest.json` (422 gesamt) synchronisiert; `S03_wohnzimmer`, `S05_schlafzimmer_growzelt`, `S11_entsorgung`, Pflanzenkörper & Charakter offen | `IN_ARBEIT` | 2026-12-16 |
| `W3.2` | W3 | AGY (Flame) | **M9.1–M9.6 (5-Szenen-MVP):** `AssetRegistry` (`manifest.json`), `SceneManager` (`1920×1080` Viewport), `GrowshopSceneStage` (`S01_growshop`) & `SeedshopSceneStage` (`S02_seedshop` inkl. Reinraum/Tresen-Toggle) live ✅; übrige 3 Szenen nach Asset-Import | `IN_ARBEIT` | 2026-12-16 |
| `W3.3` | W3 | AGY (`flash`) | **Audio-MVP (P0-SFX + Musik):** Zelt-Reißverschluss, Gießen, Lüfterstufen, UI-Feedback + bestehende Musik; getrennte Lautstärkeregler; CC0-SHA256-Check | `OFFEN` | 2026-12-15 |
| `W4.1` | W4 | AGY (`flash`) | **M10.1 Erinnerungen:** `flutter_local_notifications` (Default AUS, neutraler Text, `POST_NOTIFICATIONS` auf Aktion, Boot-Restore) | `OFFEN` | 2026-12-15 |
| `W4.2` | W4 | AGY (`flutter_a11y_agent`) | **M8.11 Barrierefreiheit:** Voll-Audit (1,3× Textskalierung, WCAG AA, Farbenblindheit, ≥ 48 dp, Semantics), `docs/a11y.md` abhaken | `OFFEN` | 2026-12-15 |
| `W4.3` | W4 | AGY (QA) | **M11.1 E2E-Tests & M11.2 Performance:** 2 Android-Emulator-Integrationstests (Erfolg + Tod), 30-Tage-Catch-up & Frame-Timing in `docs/quality/perf.md` | `OFFEN` | 2026-12-15 |
| `GPT-05` | W4/W5 | **ChatGPT** | **Store-Listing, Compliance-Texte & Beta-Plan (`M11.3`/`M11.4`):** `docs/beta_plan.md`, Store-Texte DE/EN, Data-Safety-/IARC-Entwurf, Impressum-/Datenschutz-Rohfassung | `OFFEN` | 2026-12-15 |
| `W5.1` | W5 | Nutzer + AGY | **M11.4 Compliance & Release-Signing:** Finale Rechts-URLs einbinden, Release-Keystore in CI, `docs/compliance_report.md`, `kEnableIllegalPath = false`, Play Closed Beta (20 Tester) | `OFFEN` | 2026-12-15 |
| `GPT-06` | Post-MVP | **ChatGPT** | **Vorbereitung v1.1:** Struktur-Entwurf der 24 fehlenden Seminar-Units (`SEM_01–SEM_08`) + CC0-Audio-Lizenz-Tabelle in `docs/legal/licenses.md` | `OFFEN` | 2026-12-15 |

### Kompakter Detail-Überblick je Welle
- **Welle W0 (Stabilisierung & ADRs):** Schließt alle CI-Blocker (`W0.2`), behebt die kritischen Runtime-Defekte B2/B4/B5/B7/B8 (`W0.3`), liefert 200-Seed- & Backup-Restore-Nachweise (`W0.4`) und fixiert `DMI-ADR-01..06` in `DECISIONS.md` (Standard-Annahme: OR-Unlock auf Unit-Abschluss, eigener Save-Namespace v9, `price_coins` alleinig, explizites `starter_setup.json`, Klone gesperrt bis F1 + Legal-Review, explizite Placement-Matrix). Parallel starten `GPT-01` und `GPT-02`.
- **Welle W1 (Großes Datenmodell live & Spielbarer Vertical Slice):** Ablösung der Alt-Kataloge durch `AcademySkillTree` + `Growshop`/`Seedshop`-Runtime-Services (`W1.1`), verdrahtet in `ShopScreen` (`S01`), `SeedshopScreen` (`S02`), `GrowRoomScreen` (inkl. `plantSeed`/`removeDeadPlant`/Multi-Pot) und `AcademyScreen` (`T1/T8/T9` Reader + Quiz/Exam-UI, `W1.2`–`W1.3`), plus Backup-/Log-Export und Debug-Menü (`W1.4`).
- **Welle W2 (Gemini-Content, l10n & Refactoring):** Import & Validierung der Gemini-Kurse/Fragenpools (`W2.1`), Abbau der 208 `_t()`-Aufrufe und Aufspaltung der > 1.000-LOC-Screens (`W2.2`), gefolgt von ChatGPT-EN-Übersetzung (`GPT-03`) und Doku-Sync (`GPT-04`).
- **Welle W3 (5 Gemini-Szenen + P0-Audio):** Import der Gemini-Assets über `ASSETS · Process One Scene` (`W3.1`), `SceneManager` & Integration von `S01`, `S02`, `S03`, `S05`, `S11` + Pflanzenkörper (`W3.2`), P0-SFX (`W3.3`).
- **Welle W4–W5 (Qualität, Compliance & Closed Beta):** Erinnerungen (`W4.1`), A11y-Audit (`W4.2`), Emulator-E2E & Performance (`W4.3`), Store-/Beta-Unterlagen (`GPT-05`), Release-Signing & 20-Tester-Beta (`W5.1`).

---

## 5. Verbindliches Arbeits- & Status-Update-Protokoll für ChatGPT

> [!IMPORTANT]
> **Gilt für jede ChatGPT-Aufgabe (`GPT-01` bis `GPT-06`):**
> 1. **Kein Dart-/Flutter-Code** schreiben oder ändern (`lib/**`, `test/**`, `.github/**` sind ausschließlich Antigravity-Hoheit).
> 2. **Keine deutschen Kurstexte, keine deutschen Prüfungsfragen und keine Bild-Assets** erstellen (diese liefert Gemini).
> 3. **Pflicht-Leitplanken:** Vor jeder Aufgabe `docs/legal/COMPLIANCE.md` und `tool/forbidden_words.txt` prüfen. Keine echten Marken (außer explizit fiktive aus `growshop_catalog.json`/`seedshop_catalog.json`), keine Konsum-/Handelsbegriffe, keine unbestätigten Rechtsbehauptungen.
> 4. **Pflicht-Status-Update im Plan nach jeder Erledigung:**
>    - In **Abschnitt 4 (Master-Status-Übersicht)** die Zeile der eigenen `GPT-0x`-Aufgabe aktualisieren:
>      - Erlaubte Statuswerte: `OFFEN` → `IN_ARBEIT` → `GELIEFERT_REVIEW_OFFEN` (ChatGPT darf **niemals** selbst `ABGENOMMEN` setzen; das macht nur Nutzer/Antigravity nach Schema- & CI-Prüfung).
>      - Spalte `Zuletzt aktualisiert` auf `YYYY-MM-DD` setzen.
>    - In **Abschnitt 7 (ChatGPT-Status- & Übergabeprotokoll)** unten eine neue Zeile mit Datum, `Task-ID`, erzeugten/geänderten Dateien, Prüfergebnis (JSON-Validität / Wortlisten-Check) und offenen Fragen an Nutzer/Antigravity anhängen.
>    - Wenn ChatGPT direkten Repo-Zugriff hat: direkt auf `main` mit Commit-Message `[GPT] GPT-0x: <kurze Beschreibung>` committen; ohne Repo-Zugriff den fertigen Datei-Inhalt **plus** den exakten Markdown-Zeilen-Patch für Abschnitt 4 & 7 ausgeben.

---

## 6. Detail-Aufgaben & Optimale Copy-Paste-Prompts für ChatGPT

### `GPT-01` – Growshop Equipment-Placement-Matrix & Starter-Setup-Konfiguration

- **Welle / Abhängigkeit:** Startet sofort in **W0** (Voraussetzung für `W1.1` Growshop-Runtime).
- **In-Scope:** Erstellt `assets/data/growshop_equipment_mapping.json` (Zuordnung aller 148 Produkte aus `assets/data/growshop_catalog.json`) und `assets/data/starter_setup.json` (MVP-Starter-Ausstattung für 500 Startcoins).
- **Out-of-Scope:** Keine Änderung an `growshop_catalog.json` selbst, kein Dart-Code.
- **Ziel-Schema (`growshop_equipment_mapping.json`):**
  ```json
  {
    "schema_version": "1.0.0",
    "source_catalog": "assets/data/growshop_catalog.json",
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
> Lies zuerst `assets/data/growshop_catalog.json`, `docs/implementation/DMI-03-GROWSHOP-MAPPING.md`, `docs/implementation/DATENMODELL-ADR-VORSCHLAEGE.md` (DMI-ADR-04 & DMI-ADR-06) sowie `tool/forbidden_words.txt`.
>
> **Aufgabe:**
> 1. Erstelle `assets/data/growshop_equipment_mapping.json` im exakt definierten Ziel-Schema aus `MVP-Implementierungsplan.md` §6 (`GPT-01`). **Alle 148 Produkte** aus `growshop_catalog.json` müssen exakt einmal vorkommen (keine fehlenden IDs, keine Duplikate, keine erfundenen IDs).
> 2. Klassifiziere jedes Produkt fachlich sauber:
>    - Unterstützte Slots: `tent`, `lamp`, `exhaust`, `carbon_filter`, `circulation`, `measurement`, `timer`, `security`, `pot`, `utility`.
>    - Töpfe erhalten `max_installed: 3`. Kombi-Bundles (z. B. Lüftungsset mit AKF) erhalten `placement_kind: "multi_slot_bundle"` mit allen betroffenen Slots.
>    - Die 35 Produkte mit `consumable: true` erhalten plausible `consumable_unit_type` + `consumable_units_per_pack` (ohne Heuristik-Raten bei Unklarheit → in `notes` markieren).
>    - Produkte aus Nicht-MVP-Tracks (`T2–T7`, Seminare `SEM_01–SEM_08`) erhalten `mvp_active: false`, alle Tier-1/MVP-Kern-Produkte (`T1`, `T9`) `mvp_active: true`.
> 3. Erstelle `assets/data/starter_setup.json` (`schema_version: "1.0.0"`) mit einem **vollständigen Tier-1-MVP-Starter-Setup** aus ausschließlich existierenden `growshop_catalog.json`-IDs (Zelt, Lampe, Abluft/AKF, Umluft, Thermo/Hygro, Zeitschaltuhr, Schloss, Töpfe, Erde, Dünger, Ernte-Basis), dessen `price_coins`-Summe ≤ 480 Coins beträgt (passend zu 500 Startcoins inkl. Reserve für erste Samen im Seedshop). Falls eine Gießkanne im Katalog fehlt, explizit unter `missing_catalog_items` vermerken, statt eine ID zu erfinden.
>
> **Regeln:** Kein Dart-Code, keine Änderung an `growshop_catalog.json`, keine Wörter aus `tool/forbidden_words.txt`. Prüfe die JSON-Syntax vollständig.
> **Pflicht-Abschluss:** Aktualisiere nach Fertigstellung in `docs/implementation/MVP-Implementierungsplan.md` den Status von `GPT-01` auf `GELIEFERT_REVIEW_OFFEN` (Abschnitt 4) und trage Ergebnis, Dateipfade und offene Fragen in Abschnitt 7 ein.

---

### `GPT-02` – Seedshop-zu-Strain-Mapping & Zentrale `brand_registry.json`

- **Welle / Abhängigkeit:** Startet sofort in **W0** (Voraussetzung für `W1.1` Seedshop-Runtime & `COMPLIANCE.md §4`).
- **In-Scope:** Erstellt `assets/data/seedshop_strain_mapping.json` (Brücke für alle 34 Angebote aus `seedshop_catalog.json`) und `assets/data/brand_registry.json` (alle 28 Growshop-Marken, 6 Breeder & Easter-Eggs `GrowTube`/`Weedify`).
- **Out-of-Scope:** Keine Änderung an `seedshop_catalog.json`, keine Aktivierung von Klonen, keine Rechtsberatung.

**Optimaler Prompt für ChatGPT (`GPT-02`):**
> Du bearbeitest Task **`GPT-02`** für **GrowCrafter Academy** gemäß `docs/implementation/MVP-Implementierungsplan.md`.
> Lies zuerst `assets/data/seedshop_catalog.json`, `assets/data/growshop_catalog.json`, `assets/data/strains.json` (als Referenz für bestehende Simulations-Bandbreiten), `docs/implementation/DMI-04-SEEDSHOP-MAPPING.md`, `docs/legal/COMPLIANCE.md` (§1, §4, §5) und `tool/forbidden_words.txt`.
>
> **Aufgabe:**
> 1. Erstelle `assets/data/seedshop_strain_mapping.json` (`schema_version: "1.0.0"`) mit einem Eintrag für **alle 34 Produkte** aus `seedshop_catalog.json`:
>    - Pflichtfelder je Eintrag: `product_id`, `unit_type` (`seeds` | `clone`), `mvp_playable` (`true` nur für `seeds` mit Typ `feminized`/`auto`; `false` für alle 15 `clone` und ggf. `regular`-Samen mit Begründung `locked_reason`), `strain_type` (`feminized` | `auto` | `regular`), `flowering_days`, `veg_recommended_days`, `yield_factor`, `potency_factor`, `height_factor`, `stress_tolerance`, `mold_susceptibility`, `germination_rate_min`, `germination_rate_max`, `review_status` (`needsReview`), `review_note`.
>    - Werte aus `genetics` & `agronomic_specs` des Katalogs ableiten und in den plausiblen Wertebereichen von `assets/data/strains.json` halten.
>    - **Wichtig (KCanG-Widerspruch):** Für alle 15 Klone `mvp_playable: false` und `locked_reason: "f1_and_legal_review_pending"` setzen; keine Pflanzenzählung beim Kauf annehmen.
> 2. Erstelle `assets/data/brand_registry.json` (`schema_version: "1.0.0"`) gemäß `COMPLIANCE.md §4`:
>    - Alle 28 Marken aus `growshop_catalog.json`, alle 6 Breeder aus `seedshop_catalog.json` sowie die Parodie-Plattformen (`video_platform` → `GrowTube`, `podcast_player` → `Weedify`).
>    - Je Eintrag: `id`, `kind` (`hardware_brand` | `breeder` | `inhouse_nursery` | `media_easter_egg`), `display_name`, `is_fictional`, `review_status` (`needsReview`), `trademark_risk_note`, `replaceable_at_runtime: true`.
>    - Markiere jeden Namen kritisch, der echten Marken/Sorten gefährlich nahekommt!
>
> **Regeln:** Kein Dart-Code, keine Wörter aus `tool/forbidden_words.txt`, valides JSON.
> **Pflicht-Abschluss:** Aktualisiere in `docs/implementation/MVP-Implementierungsplan.md` den Status von `GPT-02` auf `GELIEFERT_REVIEW_OFFEN` (Abschnitt 4) und trage Ergebnis + Risiken in Abschnitt 7 ein.

---

### `GPT-03` – Zentrale DE → EN Übersetzung (UI-ARB-Batch + Gemini-Kurse & Fragenpools)

- **Welle / Abhängigkeit:** Startet nach `W2.1` (freigegebene Gemini-DE-Kurse) und `W2.2` (bereinigte `app_de.arb`).
- **In-Scope:** Ergänzt `lib/l10n/app_en.arb` auf 100 % Key-Parität zu `app_de.arb` und übersetzt alle freigegebenen DE-Dateien unter `assets/content/de/` nach `assets/content/en/` (inkl. Fragenpools).
- **Out-of-Scope:** Keine neuen Keys erfinden, keine Änderung an DE-Dateien, kein Dart-Code.

**Optimaler Prompt für ChatGPT (`GPT-03`):**
> Du bearbeitest Task **`GPT-03`** für **GrowCrafter Academy** gemäß `docs/implementation/MVP-Implementierungsplan.md`.
> Lies `lib/l10n/app_de.arb`, `lib/l10n/app_en.arb`, alle als `approved` markierten Dateien unter `assets/content/de/`, `docs/legal/COMPLIANCE.md` (§5) und `tool/forbidden_words.txt`.
>
> **Aufgabe:**
> 1. Gleiche `lib/l10n/app_en.arb` vollständig an `lib/l10n/app_de.arb` an:
>    - Jeder Key aus `app_de.arb` muss exakt gleich benannt in `app_en.arb` existieren.
>    - Alle ICU-Platzhalter (`{count}`, `{grams}`, `{percent}`, Plural-Syntax) müssen unverändert erhalten bleiben.
>    - Ton: klar, fachlich korrekt, locker-humorvoll passend zu einem 2D-Comic-Lernspiel für Erwachsene (18+), ohne Slang aus `tool/forbidden_words.txt`.
> 2. Übersetze alle freigegebenen DE-Lerneinheiten und Fragenpools nach `assets/content/en/` unter **exakt identischer Ordnerstruktur, Dateinamen, Frontmatter-IDs, `sectionRef`-IDs und `correctIndex`-Werten**.
>    - Setze im EN-Frontmatter `reviewStatus: needsReview` (Freigabe erfolgt durch den Nutzer).
>    - Behalte alle KCanG-Bezüge als „German law (KCanG)“ bei (kein Rechtsvergleich mit US/UK!).
>
> **Regeln:** Keine Wörter aus `tool/forbidden_words.txt`, keine Änderung an DE-Dateien oder Dart-Code.
> **Pflicht-Abschluss:** Aktualisiere in `docs/implementation/MVP-Implementierungsplan.md` den Status von `GPT-03` auf `GELIEFERT_REVIEW_OFFEN` (Abschnitt 4) und dokumentiere Anzahl übersetzter Keys/Dateien in Abschnitt 7.

---

### `GPT-04` – Dokumentations-Sync & Bereinigung (`docs/`)

- **Welle / Abhängigkeit:** Kann parallel ab **W2** laufen (sobald `W0.1`, `W0.4` und `W1.1` abgeschlossen sind).
- **In-Scope:** Bereinigt dokumentierte Inkonsistenzen in `docs/` (ohne Code oder `DECISIONS.md`-Inhalte eigenmächtig umzudeuten).
- **Out-of-Scope:** Kein Dart-Code, keine Änderung an `assets/data/*.json` oder `.github/workflows/`.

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
- **Out-of-Scope:** Keine Änderung an `assets/data/skill_tree.json`, keine Audio-Dateien freigeben (`*_OK`).

**Optimaler Prompt für ChatGPT (`GPT-06`):**
> Du bearbeitest Task **`GPT-06`** für **GrowCrafter Academy** gemäß `docs/implementation/MVP-Implementierungsplan.md`.
> Lies `assets/data/skill_tree.json` (`special_seminars`), `docs/implementation/DMI-02-KURSSTRUKTUR-MAPPING.md` (§4), `docs/legal/licenses.md` und die Audio-Inventare unter `assets/audio/` bzw. `game_assets/audio/`.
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

## 7. ChatGPT-Status- & Übergabeprotokoll

*(ChatGPT hängt hier nach jeder erledigten oder aktualisierten Aufgabe genau eine Zeile an. Antigravity & Nutzer ergänzen die Abnahme.)*

| Datum | Task-ID | Neuer Status | Erzeugte / geänderte Dateien | Selbst-Check (JSON / Wortliste / Schema) | Offene Fragen / Hinweise an Nutzer & Antigravity |
|---|---|---|---|---|---|
| 2026-12-15 | `INIT` | `ABGENOMMEN` | `docs/implementation/MVP-Implementierungsplan.md` | Plan v2 angelegt | Startbereit für Welle W0 (`W0.1–W0.4`, `GPT-01`, `GPT-02`). |
| 2026-12-16 | `GPT-01` | `ABGENOMMEN` | `assets/data/growshop_equipment_mapping.json`; `assets/data/starter_setup.json`; `docs/implementation/MVP-Implementierungsplan.md` | JSON-Syntax geprüft; 148/148 eindeutige Produkt-IDs; 35/35 Verbrauchsprodukte typisiert; 64 MVP-aktive Produkte nach T1/T9-Unlock-Referenzen; keine Treffer in `tool/forbidden_words.txt`; Starter-IDs kataloggültig, `price_coins`-Summe 317 (≤ 480), 183 Coins Reserve | Vom Nutzer und Antigravity abgenommen und in `W1.1`/`W1.2` (`GrowshopService`, `DmiGrowshopScreen`) produktiv eingebunden. `Gießkanne` als fehlender Katalogeintrag dokumentiert. |
| 2026-12-16 | `GPT-02` | `ABGENOMMEN` | `assets/data/seedshop_strain_mapping.json`; `assets/data/brand_registry.json`; `docs/implementation/MVP-Implementierungsplan.md` | JSON-Syntax geprüft; 34/34 eindeutige Produkt-IDs (19 Samen, 15 Klone); 17 spielbare feminisierte/Auto-Samen; 2 reguläre Samen gesperrt; 15 Klone mit `f1_and_legal_review_pending`; alle Simulationswerte in den Wertebereichen der vorhandenen `StrainDef`-Referenzen; 36 Registry-Einträge; keine Treffer in `tool/forbidden_words.txt` | Vom Nutzer und Antigravity abgenommen und in `W1.1`/`W1.2` (`SeedshopService`, `SeedshopScreen`, `MyApp`) produktiv eingebunden. Marken-/Legal-Review vor Release bleibt für `W5.1` vorgemerkt. |
| 2026-12-16 | `W1.1–W1.4` | `ABGENOMMEN` | `lib/core/academy/*`; `lib/core/economy/*`; `lib/core/state/save_migrator.dart` (v9); `lib/ui/shop/dmi_growshop_screen.dart`; `lib/ui/shop/seedshop_screen.dart`; `lib/ui/academy/academy_screen.dart`; `lib/ui/journal/journal_screen.dart`; `lib/ui/settings/backup_dialog.dart`; `lib/ui/debug/debug_menu_screen.dart`; `lib/app/my_app.dart`; `docs/balance_report.md` | Lokale CI-Checks (Format, Analyze, Unit-/Widget-Tests, Core-Coverage ≥ 90 %, `tool/check.dart`, 250 Python-Asset-Tests) bestanden | Welle W1 vollständig auf dem großen Datenmodell umgesetzt; `W0.4` 200-Seed-Report in `docs/balance_report.md` dokumentiert (Balance-Pass nötig: `perfect`/`solid` ~71 % Todesrate); API-30-Emulator-Boot-Race im Backup-Restore-Workflow offen. |
| 2026-12-16 | `GPT-04` | `GELIEFERT_REVIEW_OFFEN` | `docs/legal/legal_status.md`; `docs/legal/COMPLIANCE.md`; `docs/M3-simulation-status.md`; `docs/balance_report.md`; `docs/assets/ASSET_STATUS.md`; `docs/architecture/save_schema.md`; `docs/implementation/to-do-rework.md`; `docs/assets/ASSETS.md`; `docs/implementation/Nacharbeiten&Korrekturen.md`; `docs/implementation/MVP-Implementierungsplan.md` | Datumsabgleich gegen `legalStatusDate` 2026-12-10; Save-Schema v9 gegen `SaveMigrator.currentVersion` und `AcademyProgressState` geprüft; Balance-Report-Run/Workflow verlinkt; Asset-Tracker auf Gemini-MVP-Scope umgestellt; Markdown-Verweise korrigiert. Kein Code, keine JSON-Dateien, keine Workflows geändert. | Balance-Werte bleiben vorläufig (71,0 % / 70,5 % Todesrate bei `perfect`/`solid`); API-30/35-Backup-Restore weiterhin ohne erfolgreichen Nachweis; Gemini-Assets noch nicht als generiert/importiert/freigegeben behauptet. Nutzer-/Antigravity-Review erforderlich. |
