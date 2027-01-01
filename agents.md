# agents.md – Arbeitsanweisungen für KI-Coding-Agents

Version 2.4 · Stand 31.12.2026 · App-Name: „GrowCrafter Academy“

## 1. Projekt in Kürze

Flutter + Flame Mobile Game, Android zuerst (iOS später), 2D Comic-Stil.
Realistischer Cannabis-Grow-Simulator als **Lernspiel**: Wer im Spiel gut ernten will, lernt automatisch echtes Grow-Wissen.
Zielgruppe 18+. Der Spieler lebt virtuell in Deutschland, es gilt das KCanG („CanG“) unabhängig vom echten Standort.
Sprachen: DE + EN. Offline-fähig, lokale Speicherung, kein Server, kein Account im MVP.

## 2. Pflichtlektüre vor jedem Task

**Für die 3 Spezialisten-Lanes (`ENGINE`, `WORLD`, `CONTENT`, D-075/D-076) gilt die Kurzregel:** Lies nur `docs/implementation/TASKS.md`, deine Lane-Datei und die im gewählten Task genannten Dateien/Referenzen. `agents.md`, `ANFORDERUNGEN.md`, `COMPLIANCE.md`, `DECISIONS.md` und `Features-Implementierungsplan.md` nur bei übergreifenden, rechtlichen, Architektur- oder Feature-Fragen lesen; keine Volltexte pro 10-Minuten-Lauf.

**Außerhalb der Lanes (klassische Phasen M0–M11/F1–F16):**
1. `agents.md` (diese Datei)
2. `docs/product/ANFORDERUNGEN.md`
3. `docs/legal/COMPLIANCE.md`
4. `docs/architecture/DECISIONS.md`
5. Task-Prompt aus `docs/implementation/MVP-Implementierungsplan.md` oder `docs/implementation/Features-Implementierungsplan.md`
6. Bei Asset-Themen: `docs/assets/ASSETS.md`

**Vorrang bei Widerspruch:** docs/legal/COMPLIANCE.md > agents.md > docs/product/ANFORDERUNGEN.md > Task-Prompt.
Bei Widerspruch zwischen Task und diesen Dokumenten: **STOPP und konkrete Frage stellen**, nicht raten.

## 2.1 Verbindlicher Git-Workflow

- `main` ist der **einzige** Arbeits- und Integrationsbranch. Jeder Task wird direkt auf `main` umgesetzt.
- Keine Task-, Feature- oder Release-Branches anlegen. Keine Pull Requests erstellen oder verwenden.
- Änderungen in kleinen, nachvollziehbaren Commits direkt auf `main` speichern und pushen. Commit-Message in den Lanes: `[<TASK-ID>] <kurz was>` (z. B. `[DEV-19] l10n Getter erkennen`); klassische Phasen: `[<Phase>] <TaskID>: <kurz was>`.
- Vor Änderungen den aktuellen `main`-Stand synchronisieren und den Arbeitsbaum prüfen. Keine fremden oder nicht zugehörigen Änderungen überschreiben.
- **Lokale VM vs. GitHub-Connector (ChatGPT-Lanes):** Agenten **mit** lokaler VM führen vor dem Push eine Vorabprüfung aus (`dart format`, `flutter analyze --fatal-infos`, `flutter test`, `tool/check_coverage.py`, `tool/check.dart`). Spezialisten-Lanes über den **GitHub-Connector ohne lokale Shell/Flutter** committen Code und Tests **direkt per GitHub-API auf `main`** (kein lokales `git pull --rebase` und keine lokale Flutter-Ausführung erforderlich). Verbindlicher End-Nachweis und offizielles Build-Gate bleiben ausschließlich die **GitHub Actions (`DEV · Build Pipeline`)** auf `main`; ein Android-SDK wird lokal nicht vorausgesetzt.
- Nach jedem Task direkt auf `main` committen und pushen (bei Batch-Läufen mehrere unabhängige Tasks hintereinander); anschließend GitHub Actions kontrollieren bzw. von QM/Manager prüfen lassen. Bei Fehlern Ursache in den Run-Logs ermitteln und direkt auf `main` korrigieren.
- Niemals `main` per Force-Push überschreiben oder Commit-Historie umschreiben. Bei Konflikten oder unklaren Änderungen stoppen und Rückfrage stellen.

## 3. Begriffe (in den Plänen verwendet)

- **Phase / Task-ID:** `M0`–`M11` = MVP-Phasen, `F1`–`F16` = Feature-Phasen. Task-ID z. B. `M3.2`.
- **TBD-Wert:** Balancing-Wert ohne Vorgabe. Sinnvollen Default setzen, in `docs/architecture/DECISIONS.md` als „TBD nach Playtest“ eintragen, nicht blockieren.
- **SimClock / RealClock:** siehe §6.
- **Coins:** die einzige Ingame-Währung (verdient durch Jobs, Rewarded Ads, gekauft per IAP).
- **`calculateHarvest`:** Kernfunktion für Ertrag/Qualität, definiert in Task M4.1.

## 4. Tech-Stack (festgelegt; Änderung nur per Eintrag in docs/architecture/DECISIONS.md)

| Bereich | Entscheidung |
|---|---|
| Framework | Flutter (stable), Dart 3 (sealed classes, records, exhaustive switch) |
| Spielszenen | Flame (nur in `lib/game/`) |
| App-State / DI | Riverpod (nur in `lib/app/` und `lib/ui/`) |
| Core | reines Dart, nur `meta` und `collection` erlaubt |
| Speicherstand | eine JSON-Datei, `schemaVersion`, Migrationen, atomares Schreiben, `.bak` |
| i18n | `flutter_localizations` + `gen_l10n` mit ARB-Dateien (ARB ist JSON mit ICU-Plural-Support) |
| Lerninhalte | eigene Content-Dateien in `game_assets/runtime/content/<lang>/…` (NICHT in ARB) |
| Logging | `logging`-Paket hinter eigenem `AppLogger`-Interface |
| Ads / IAP | `google_mobile_ads` + UMP, `in_app_purchase`, jeweils hinter Interface in `core/services/` (Phase F2) |
| Benachrichtigungen | `flutter_local_notifications` (nur vom Spieler konfigurierte Erinnerungen) |
| Markdown-Rendering | maintained Paket auf pub.dev prüfen (Wartungsstatus!), Begründung in DECISIONS |
| Analytics / Crash-SDKs | **keine** (Datenschutz, siehe docs/legal/COMPLIANCE.md §3) |

## 5. Goldene Regeln (nicht verhandelbar)

1. **G1 Core ist reines Dart.** `lib/core/` importiert weder `flutter`, `flame`, `dart:ui` noch `dart:io`.
2. **G2 UI ist nur Darstellung.** `lib/ui/` und `lib/game/` enthalten keine Spielregeln.
3. **G3 Tests:** Jedes öffentliche Verhalten in `lib/core/` hat Unit-Tests in `test/core/` (gespiegelte Ordnerstruktur).
4. **G4 CI-Qualität:** Agenten mit lokaler VM führen Vorabprüfungen aus (`dart format`, `flutter analyze --fatal-infos`, `flutter test`, `dart run tool/check.dart`); GitHub-Connector-Spezialisten ohne lokale Shell committen direkt auf `main`. Verbindliches finales Qualitäts-Gate sind ausschließlich die GitHub Actions auf `main`.
5. **G5 Dependencies:** Keine neue ohne Begründung in `docs/architecture/DECISIONS.md` (Zweck, Lizenz, Wartung, Größe, Datenschutz). Versionen pinnen.
6. **G6 Wortwahl:** Keine Bezeichner (Klassen, Funktionen, Variablen, Dateien, Asset-IDs, Package-Name) mit Verkaufs-/Dealer-Vokabular, siehe docs/legal/COMPLIANCE.md §5. Es gibt nur `disposeSurplus()` (legal) und, hinter Feature-Flag, `giveAwaySurplus()`.
7. **G7 Coins:** ausschließlich für Shop-Käufe (Equipment, Verbrauchsmaterial, Samen, Stecklinge) und gesetzliche Abzüge (Bußgeld, Anwaltskosten). Nie für Zeit-Boosts, XP, Kurs-Freischaltungen oder Prüfungen.
8. **G8 Boosts wirken NUR auf Zeit.** Nie auf Ertrag, Qualität, Skill-Freischaltung oder Prüfungen.
9. **G9 Kein Pay-to-Win.** Kurs-Freischaltungen sind nie kaufbar. Alle Inhalte sind ohne Echtgeld erreichbar.
10. **G10 Illegaler Pfad** nur abstrakt (Risiko-Balken, keine Preise, kein Markt, kein Warenkorb, keine Mengenangaben zum Handel) und nur hinter dem Compile-Time-Flag `kEnableIllegalPath` (Default `false`). Nie Minderjährige als Beteiligte.
11. **G11 Keine Push-Nachrichten** vom Typ „jetzt gießen“. Erinnerungen nur, wenn der Spieler sie selbst konfiguriert (Intervall) oder ein gekauftes Controller-Item sie bereitstellt.
12. **G12 Keine hartkodierten Strings** in UI oder Core. Core liefert Message-Keys, Enums und Parameter; die UI übersetzt.
13. **G13 Determinismus:** Gleicher Startzustand + gleicher Seed + gleiche Eingaben = gleiches Ergebnis (siehe §6).
14. **G14 Marken & Realnamen:** Keine echten Marken (Samenbanken, Hersteller, Plattformen) außer zentral in `game_assets/runtime/data/brand_registry.json` mit Review-Status. Echte Sortennamen nur mit `status: approved` in `game_assets/runtime/data/strains.json`.
15. **G15 Lerninhalte:** Jede fachliche Aussage hat eine Quelle und einen `reviewStatus` (`draft` / `needsReview` / `approved`). Nur `approved` darf in ein Release.
16. **G16 Datensparsamkeit:** Keine Konten, kein Standort, keine Analytics, kein Tracking außer Werbe-SDK mit Consent.
17. **G17 Keine Selbstständigkeit bei Rechtsfragen:** Im Zweifel stoppen und fragen (siehe §10).

## 6. Architektur

```
lib/
  core/        # reines Dart: Regeln, Simulation, Wirtschaft, Kurse, Recht (CanG), Risiko
    time/  sim/  economy/  courses/  legal/  risk/  services/ (nur Interfaces)
  data/        # Persistenz, Serialisierung, Content-Loader, Backup/Export (darf dart:io)
  game/        # Flame: Szenen, Komponenten, Sprites
  ui/          # Flutter-Screens, Widgets, Theme
  app/         # Bootstrap, Riverpod-Provider, Routing, Lifecycle
  l10n/        # app_de.arb, app_en.arb
game_assets/runtime/ (images/, content/<lang>/, data/, audio/)   test/ (spiegelt lib/)   tool/ (check.dart, Asset-Skripte)
docs/ (content_review/, legal_status.md, strain_catalog_review.md)
```

Abhängigkeitsrichtung: `ui/game/app → data → core`. Nie umgekehrt.

### Zeit und Simulation (verbindlich)

- **Zwei Uhren:**
  - `RealClock` = lokale Gerätezeit (Zeitzone des Geräts; intern UTC speichern). Gilt für: Jobschichten, Wochentage, Shop-Rotation/Rabatte, Tag/Nacht in der Wohnungsszene, Tageslimit für Rewarded Ads, Boost-Laufzeit.
  - `SimClock` = beschleunigte Simulationszeit. Gilt für: Pflanze, Substrat, Klima, Lampen-Timer, Trocknung, Curing, Outdoor-Saison.
- **Einzige Zeitquelle der Simulation:** `advance(Duration simElapsed)` mit **festem internen Schritt** `kSimStep = 1 Minute`. Reste werden akkumuliert. Test-Pflicht: `advance(1h)` ≙ 60 × `advance(1min)` (identischer Zustand).
- **Beschleunigung** (`x1, x2, x3, x4, x6, x10`) ändert **nur**, wie viel `simElapsed` aus realer Zeit entsteht. Die Tick-Logik bleibt identisch.
- **Offline-Nachholen:** `lastSeenUtc` speichern; beim Start Zeitraum in Segmente an Boost-Grenzen teilen; je Segment `simElapsed = realDelta × Faktor`; dann `advance`. Boosts laufen offline weiter. Gedeckelt durch `maxCatchUp` (Default 60 Tage, TBD). Geht die Gerätezeit rückwärts: Delta = 0, Warnung loggen. Danach Zusammenfassung anzeigen.
- **Zufall:** nur über `SeededRng` (eigener PRNG, Zustand im Spielstand). Kein `Random()` im Core.
- **Ereignisse:** Core gibt `List<GameEvent>` (sealed class, Message-Key + Parameter) zurück, keine Texte.

### Daten

- Spielstand: immutable Modelle mit handgeschriebenem `toJson/fromJson` im Core (kein Codegen im Core). `schemaVersion` + Migrationsfunktionen mit Tests für jede Version.
- Schreiben: Temp-Datei → flush → umbenennen; vorherigen Stand als `.bak` behalten; beim Laden bei Korruption `.bak` versuchen und dem Spieler melden.
- Speichern bei: App-Pause, wichtigen Ereignissen, alle 60 s im Vordergrund (debounced).
- Android Auto Backup: Spielstand und Logs einschließen, Cache ausschließen und temporäre Dateien gezielt ausnehmen; `dataExtractionRules` + `fullBackupContent` setzen (Details Task M1.5). Zusätzlich manueller Export/Import (JSON-Datei). Nach Restore: Zeitstempel-Plausibilitätsprüfung.

## 7. Best Practices (Pflicht, von Anfang an)

**Code-Qualität**
- `very_good_analysis` oder `flutter_lints` + strenge Zusatzregeln; kein `dynamic`, kein `print`, kein `!` ohne Begründung.
- Immutable Zustände, `const`, `final`, `sealed` + exhaustive `switch`. Dateien < 400 Zeilen, Funktionen < 60 Zeilen als Richtwert.
- Doc-Kommentare für jede öffentliche Core-API. Namen englisch im Code, Texte deutsch/englisch über l10n.
- Magic Numbers als benannte Konstanten in `lib/core/config/` (Balancing-Werte an EINER Stelle).

**Tests**
- Pyramide: viele Unit-Tests (Core), einige Widget-Tests (Schlüsselscreens), wenige Integrationstests.
- Core-Abdeckung ≥ 90 % (CI-Gate). Pflichttests: Determinismus, Chunking-Gleichheit, Wertebereiche (Invarianten: alle Werte bleiben in Grenzen), Serialisierungs-Roundtrip, Migrationen.
- Balancing-Harness (CLI, M3.7) simuliert komplette Grows mit Strategien („perfekt“, „nachlässig“, „zu viel Wasser“ …).

**Fehlerbehandlung & Logging**
- Domänenfehler als `Result`/sealed Typen, keine stillen `catch`. Globale Handler (`FlutterError.onError`, `PlatformDispatcher.onError`) loggen und zeigen eine freundliche Fehlerseite.
- Logging-Levels `debug/info/warning/error`; Release-Default `info`. Ringpuffer + Dateirotation (z. B. 3 × 1 MB). Keine personenbezogenen Daten. Export nur auf Aktion des Spielers (Share-Sheet).

**Performance & Stabilität**
- Ziel 60 fps auf Mittelklasse-Android. Sprites in Atlanten, Bilder einmal laden, nichts im `build()` allozieren.
- Offline-Nachholen von 30 Tagen < 1 s auf Mittelklasse-Gerät (sonst Isolate/Chunking).
- Lifecycle sauber behandeln (Pause/Resume/Kill), Wakelocks vermeiden, kein Dauer-Polling.

**UX & Barrierefreiheit**
- Touch-Ziele ≥ 48 dp, Kontrast WCAG AA, Textskalierung bis 1,3 getestet, Zustände nie nur über Farbe (Icon + Text), Semantics-Labels für Hauptaktionen.
- Jede Strafe/Fehlschlag zeigt Lernfeedback (was lief schief + passender Lerninhalt).

**Sicherheit & Datenschutz**
- Keine Secrets im Repo. AdMob-Test-IDs in Debug, echte IDs per `--dart-define`/Build-Flavor. Keystore nie committen.
- Minimale Berechtigungen (INTERNET für Ads, POST_NOTIFICATIONS auf Abfrage). Kein Klartext-Traffic (`network_security_config`). R8/Minify im Release.
- Altersabfrage: nur Bestätigung „18+“, kein Geburtsdatum speichern.

**Git & Prozess (verbindlich: ausschließlich `main`)**
- `main` ist der einzige Branch für sämtliche Entwicklungsarbeiten. Direkt auf `main` committen und pushen.
- Keine Feature-/Task-Branches, keine Pull Requests und keine PR-basierten Reviews.
- Kleine, logisch abgeschlossene Commits mit Message `[<Phase>] <TaskID>: <kurz was>` (z. B. `[M3] M3.2: Klimamodell Zelt`).
- Nach jedem Task CI auf `main` prüfen; bei Fehlern direkt auf `main` beheben und erneut verifizieren.
- Keine Force-Pushes und kein Umschreiben der `main`-Historie.
- CI (GitHub Actions): format, analyze, test + Coverage-Gate, `tool/check.dart`.
- `CHANGELOG.md` pflegen, SemVer, Build-Nummer automatisch.

**Dokumentation**
- `docs/architecture/DECISIONS.md`: ID, Datum, Frage, Entscheidung, Konsequenz, Status. Pflicht bei jeder nicht-trivialen Entscheidung und jedem TBD-Wert.
- `docs/legal/legal_status.md`: Stand der Rechtslage (Datum) und Änderungsprotokoll.

## 8. Recht & Wortwahl (Kurzfassung, Details in docs/legal/COMPLIANCE.md)

- Das Spiel ist **Lernspiel und Anbausimulation**, keine Konsum- oder Handelssimulation. Kein Konsum-Gameplay, keine Konsum-Verherrlichung, keine Werbung für reale Produkte oder Shops, keine echten Bezugsquellen-Links.
- Der Ingame-Shop verkauft virtuelle Güter für Coins. Es gibt keinen Weg, echte Cannabis-Produkte zu bestellen.
- Echte Marken (Samenbanken, Hardware-Hersteller, Plattformen) nicht verwenden. Easter-Egg-Namen (Parodien) nur als Bildinhalt/Dialog, zentral in `brand_registry.json`, jederzeit austauschbar.
- KCanG-Regeln liegen zentral in `lib/core/legal/cang_rules.dart` (Konstanten + Datum „Stand“). Nie Rechtswerte im Code verstreuen.
- Store-Texte, App-Name, Package-Name folgen docs/legal/COMPLIANCE.md §6.

## 9. Workflow pro Task

1. Pflichtlektüre (§2) und Task-Prompt lesen; Abhängigkeiten und die verbindliche Reihenfolge in den Projektplänen prüfen. Keine späteren Tasks ohne Freigabe vorziehen.
2. Aktuellen Stand von `main` prüfen und vorhandene Änderungen erhalten. Ausschließlich direkt auf `main` arbeiten; keine Branches und keine Pull Requests.
3. Bei Unklarheit **eine** konkrete Frage stellen (mit Vorschlag), sonst weiter.
4. Test zuerst oder parallel schreiben, dann implementieren.
5. Fehlende Assets: Platzhalter-PNG nach Namensschema verwenden und im Commit vermerken (siehe docs/assets/ASSETS.md §8).
6. Agenten mit lokaler VM führen vor dem Push Vorabprüfungen aus (`dart format`, `flutter analyze --fatal-infos`, `flutter test`, `dart run tool/check.dart`); GitHub-Connector-Spezialisten ohne lokale Shell committen direkt per GitHub-API auf `main` (auch mehrere Einzeldatei-Commits nacheinander). Jede Commit-Message folgt `[<TASK-ID>] <kurze Beschreibung>` bzw. `[<Phase>] <TaskID>: …`. Das verbindliche finale Qualitäts-Gate bleiben die GitHub Actions (`DEV · Build Pipeline`) auf `main`.
7. GitHub Actions auf `main` nach jedem Task prüfen (bzw. durch stündliches `/gca_manager` prüfen lassen). Workflows niemals temporär verändern oder zur Umgehung von Fehlern deaktivieren; Änderungen an Workflows sind ein eigener Task mit Begründung in `docs/architecture/DECISIONS.md`.
8. Bei CI-Fehlern Ursache ermitteln, im zuständigen Task korrigieren und erneut verifizieren. Keine fehlerhaften Ergebnisse als fertig melden.
9. Definition of Done prüfen und den verifizierten Commit dokumentieren.

**Definition of Done**
- [ ] Bei lokaler VM: Vorabprüfung vor Push durchgeführt (`dart format`, `flutter analyze --fatal-infos`, `flutter test`, `dart run tool/check.dart`); bei GitHub-Connector: direkter sauberer Commit auf `main`
- [ ] GitHub Actions auf `main` (verbindliches finales Gate): Dart-Formatierung, `flutter analyze --fatal-infos`, `flutter test --coverage`, Core-Coverage-Gate und `dart run tool/check.dart` grün
- [ ] Bei Android-Änderungen: Android-APK-Build in GitHub Actions grün
- [ ] Neue Core-Logik getestet, Coverage-Gate eingehalten
- [ ] Keine Verletzung von docs/product/ANFORDERUNGEN.md / docs/legal/COMPLIANCE.md / Goldenen Regeln
- [ ] Alle neuen Texte in ARB (DE + EN) oder Content-Dateien
- [ ] docs/architecture/DECISIONS.md aktualisiert (Entscheidungen, TBD-Werte, neue Dependencies)
- [ ] Commit-Message nach Schema

### 9.1 CI-Special-Schiene per Commit-Tags (auch ohne manuelles Workflow-Triggering)

Normale Commits auf `main` führen nur die betroffenen Default-Schichten aus (0 Min. für Special-Jobs). Für gezieltes Agent-Feedback können optionale Tags direkt in die Commit-Message gesetzt werden (Details: `docs/testing/VISUAL_VERIFICATION_PLAN.md`):

- `[ci:screenshots=<ids>]` (optional `[ci:viewport=reference_16_9|phone_20_9|all]`) → gezielte Stage-A-Screenshots als Artifact `growcrafter-academy-screenshots`
- `[ci:goldens=<ids>]` → neue Linux-Referenzbilder (`growcrafter-academy-goldens`) nach gewollter Optik-Änderung
- `[ci:android=<ids>]` (optional `[ci:backend=auto|gh_emulator|ftl_virtual|ftl_physical]`) → echter Android-UI-Interaction-Test + echte Android-Screenshots als Artifact `agent-verify-feedback` (`report.json` + PNGs + Fehlerlog)

## 10. Wann du STOPPST und fragst

- Rechtlich unklare Inhalte (CanG-Details, Store-Regeln, Marken, Sortennamen)
- Alles, was Handel, Preise oder Bezug von Cannabis konkreter machen würde
- Änderungen am Speicherstand-Schema ohne Migration
- Neue Dependency mit Netzwerkzugriff oder Tracking
- Widerspruch zwischen Task und Anforderungen

## 11. TBD-Werte (Defaults setzen, in docs/architecture/DECISIONS.md markieren)

| Wert | Default |
|---|---|
| `startingMoney` | 500 Coins |
| Verbrauchsraten Wasser/Nährstoffe | aus Referenzwerten in docs/product/ANFORDERUNGEN.md §5 ableiten |
| Koeffizienten `calculateHarvest`, Ertrag/Qualität pro Tier | so, dass Basis-Setup ca. 20–45 g, mittleres Setup ca. 50–90 g trocken liefert |
| Prüfungen | Bestehen ab 70 %, Kursteil 3 Min./3–5 Fragen aus Pool ≥ 15, Abschluss 5 Min./8 Fragen |
| `maxCatchUp` | 60 Tage |
| Jobwechsel während Schicht | 50 % Lohn, 48 h Sperre für den vorherigen Job |
| Rewarded Ads | 10 Coins/Video, max. 5 Videos/Tag (gemeinsames Limit inkl. Boost-Videos) |
