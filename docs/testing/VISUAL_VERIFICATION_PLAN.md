# Mehrschicht-CI & Visual Verification Guide

Stand: 2026-12-26 · Entscheidungen: `docs/architecture/DECISIONS.md` (`D-071`, `D-072`).

## 1. Aufbau des Mehrschicht-Systems (`.github/workflows/dev-build-pipeline.yml`)

| Schicht | Job / Workflow | Wann läuft es? | Zweck |
|---|---|---|---|
| **Schicht 0** | `scope` (`tool/ci/parse_scope.py`) | Immer (~5 s) | Prüft geänderte Dateien + Commit-Message-Tags (`[ci:...]`) + manuelle Inputs |
| **Schicht 1** | `qa` (`dev-quality-checks.yml`) | Immer bei Code-Push | Format, Analyze, alle Unit-/Widget-Tests, Core-Coverage, Guardrails |
| **Schicht 1** | `asset-tests` (`dev-test-asset-tools.yml`) | Nur bei `tool/assets/**` / `game_assets/**` | Python-Asset-Tools & Alpha-Prüfungen |
| **Schicht 1** | `world-scene-tests` (`dev-test-world-scenes.yml`) | Nur bei `lib/game/**`, `lib/ui/game/**`, Szenen | Szenen-Layer & Stage-Tests |
| **Schicht 1** | `app-journeys` (`dev-test-app-journeys.yml`) | Nur bei UI-/App-/Data-Änderungen | Schnelle headless UI-Flow-Checks (~30 s, ohne Emulator) |
| **Schicht 2** | `golden-diff` (`dev-capture-screenshots.yml`) | Nach Schicht 1, nur bei UI-/Asset-Änderung | Automatischer Pixel-Vergleich gegen `test_screenshots/goldens/` (Start: Warnung → später Blocker) |
| **Schicht 3** | `android-build` (`dev-build-android-apk.yml`) | Erst nach Schicht 1 + 2 | Release-APK bauen & hochladen |
| **Special** | `special-screenshots` | **Nur** bei Commit-Tag oder manuellem Klick (sonst 0 Min.) | Gezielte Screenshots oder Golden-Update |
| **Special** | `special-android-e2e` (`dev-e2e-android.yml`) | **Nur** bei Commit-Tag, manuellem Klick oder 1× nachts bei neuen Commits (sonst 0 Min.) | Echte Android-UI-Tests + echte Android-Screenshots (`agent-verify-feedback`) |

---

## 2. Steuerung per Commit-Message-Tag (funktioniert für alle Coding-Agents, auch ChatGPT!)

Bei normalen Commits ohne Tag bleiben alle Special-Jobs inaktiv (**0 Runner-Minuten**).
Wenn ein Agent eine optische oder funktionale Rückmeldung braucht, hängt er einfach das passende Tag in die Commit-Message (Betreff oder Body):

| Tag | Wirkung | Beispiel |
|---|---|---|
| `[ci:screenshots=<ids>]` | Erstellt gezielte Stage-A-Screenshots (Artifact `growcrafter-academy-screenshots`) | `[ci:screenshots=s02_seedshop,s01_growshop]` |
| `[ci:viewport=<profil>]` | Optionaler Viewport für Screenshots: `reference_16_9` (Default), `phone_20_9`, `all` | `[ci:viewport=phone_20_9]` |
| `[ci:goldens=<ids>]` | Erzeugt neue Linux-Referenzbilder (Artifact `growcrafter-academy-goldens`) nach gewollter Optik-Änderung | `[ci:goldens=s02_seedshop]` |
| `[ci:android=<ids>]` | Startet gezielten echten Android-UI-Test + echte Android-Screenshots (Artifact `agent-verify-feedback`) | `[ci:android=03_s02_seedshop]` |
| `[ci:backend=<ziel>]` | Optionales Android-Backend: `auto` (Default), `gh_emulator`, `ftl_virtual`, `ftl_physical` | `[ci:backend=ftl_virtual]` |

### Gültige IDs
- **Screens (`[ci:screenshots=...]` / `[ci:goldens=...]`):**
  `all`, `city_map`, `s01_growshop`, `s02_seedshop`, `s03_wohnzimmer`, `s04_grow_room`, `s05_stadtstrasse_01`, `s06_stadtstrasse_02`, `s08_stadtpark`, `academy`, `character_designer`, `settings`
- **Android-Szenarien (`[ci:android=...]`):**
  `default_smoke` (`01_city_map`–`04_s03_wohnzimmer`), `all`, `01_city_map`, `02_s01_growshop`, `03_s02_seedshop`, `04_s03_wohnzimmer`, `05_s04_grow_room`, `06_academy`

---

## 3. Golden-Diff: Von Warnung auf Blocker umschalten

Im Initialbetrieb läuft `golden-diff` in `.github/workflows/dev-build-pipeline.yml` mit `fail_on_diff: false` (Warnung + Upload von `growcrafter-academy-golden-diffs` bei Abweichung).
Sobald die ersten Läufe stabil geprüft sind, reicht eine einzige Änderung in `.github/workflows/dev-build-pipeline.yml`:

```yaml
# Unter jobs.golden-diff.with:
fail_on_diff: true
```

---

## 4. Firebase Test Lab (Spark Free, 0 €) anbinden

Das Workflow-Backend in `.github/workflows/dev-e2e-android.yml` ist bereits komplett vorbereitet und fällt automatisch auf den kostenlosen GitHub-Emulator zurück, solange keine Secrets hinterlegt sind (oder wenn das Spark-Tageslimit voll ist).

### Einrichtung in 3 Schritten
1. In der Firebase Console ein neues **Spark-Projekt** anlegen (Google Analytics aus, **kein Billing-Konto** verknüpfen).
2. Unter **Projekteinstellungen → Dienstkonten → „Neuen privaten Schlüssel generieren“** die JSON-Datei herunterladen.
3. In GitHub unter **Settings → Secrets and variables → Actions** zwei Repository-Secrets anlegen:
   - `FIREBASE_PROJECT_ID` = deine Firebase-Projekt-ID
   - `FIREBASE_TEST_LAB_SA_JSON` = vollständiger Inhalt der heruntergeladenen JSON-Datei

### Eingebaute 0-€-Leitplanken
- Kein `--results-bucket` Flag (nutzt den kostenlosen Spark-Standard-Bucket).
- Hartes `--timeout 5m`, immer maximal **1 Gerät** pro Lauf.
- Spark-Limits (10 virtuelle + 5 physische Läufe/Tag) blockieren bei Überschreitung automatisch; der Workflow schaltet dann nahtlos auf `gh_emulator` um.
- **Hinweis zur Abkündigung (30.09.2027):** Beide Backends führen exakt dieselbe `integration_test/`-Suite aus; nach dem FTL-Shutdown laufen alle Tests ohne Code-Änderung auf `gh_emulator` weiter.
