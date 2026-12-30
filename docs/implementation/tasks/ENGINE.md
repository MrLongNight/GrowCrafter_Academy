# Lane `ENGINE` — CI, `flutter_scene`, Simulation & Release

> Vereint `DEV` + `GAME`. **Scope:** `.github/workflows/**`, `tool/ci/**`, `android/**`, `pubspec.yaml`, `lib/core/**`, `test/**`. **Lese-Quelle:** `docs/architecture/SIM_PARAMS_REFERENCE.md`, `docs/architecture/PLANT_3D_TIMELAPSE_SPEC.md` (explizit freigegeben).
> **Hinweis:** `pre-commit.ci - push: error during ci config` ignorieren (keine `.pre-commit-config.yaml` im Repo) — maßgeblich ist nur `DEV · Build Pipeline`. **Mehrere aufeinanderfolgende Einzeldatei-Commits sind ausdrücklich erlaubt** (kein atomarer Multi-File-Commit nötig).
> **Batch- & Entblockungs-Regel:** Alle in dieser Lane referenzierten Docs/Specs unter `docs/` sind ausdrücklich zum **Lesen** freigegeben. Pro Stundenlauf **möglichst mehrere unabhängige `OPEN`-Tasks** abarbeiten — ist ein Task blockiert, Blocker in 1 Bullet dokumentieren und **sofort mit dem nächsten unblockierten `OPEN`-Task fortfahren** (nie den Lauf still beenden).

## `GAME-11` · `P0` · `OPEN` — Simulation gegen `SIM_PARAMS_REFERENCE.md` abgleichen
BLOCKED: Die Implementierung benötigt vor einem sicheren Multi-File-Commit noch die vollständige Prüfung aller aktuellen Konstruktor-, Copy-/JSON- und AdvanceMinute-Aufrufstellen von PlantState und TentClimate sowie der zugehörigen Simulationstests; die bisherige Dateiprüfung deckt diese Integrationsstellen nicht vollständig ab.
- **Lesefreigabe (QM):** `docs/architecture/SIM_PARAMS_REFERENCE.md` ist für `GAME-11` ausdrücklich zum Lesen freigegeben. Umsetzung gemäß Datenvertrag unten + `SIM_PARAMS_REFERENCE.md`.
- **Datenvertrag (verbindlich, rückwärtskompatibel):**
  - `PlantState`: optionales Feld `growingMedium` (`soil` | `soilless` | `hydro`, Default `soil` für Legacy-Saves). pH-Schwellen: `soil` `6.0–7.0`, `soilless`/`hydro` `5.5–6.2`.
  - `TentClimate`: optionale nullable Felder `dayTempCelsius` / `nightTempCelsius` (letzter gemessener Wert je `lampOn`-Phase, wird bei jedem `lampOn`-Tick aktualisiert; Legacy-Fallback `null`, `temperatureCelsius` bleibt erhalten). `difCelsius` = `dayTempCelsius - nightTempCelsius`, falls beide gesetzt, sonst `null`.
- **Bereits umgesetzt:** `climate_physics.dart` + `smart_monitor_evaluator.dart` (`58dfc359`), `15 °C`, `35 % rH` und blütephasige `75 % rH`-Grenze.
- **Umsetzen:** Beide optionalen Felder inkl. Save-Fallback + Unit-Tests in `test/core/sim/` ergänzen.

## `GAME-03` · `P1` · `OPEN` — Guided First Grow (automatische Checkliste)
- BLOCKED: Die vier Aktionen liegen in getrennten UI-/Service-Flows (Academy-Abschluss, Growshop-Kauf, Seedshop-Saat und Grow-Room-Pflege); ihre bestätigten Erfolgs-/Persistenzpunkte sind in den geprüften Screens allein noch nicht durchgängig bis zur zentralen Session-Event-Pipeline nachgewiesen, daher wäre eine Emission an UI-Tap-Callbacks nicht zuverlässig.
- Fehlende 4 `GameEvent`-Typen (`Kurs-Abschluss`, `Equipment-Kauf`, `Samen-Saat`, `Pflegeaktion`) in `lib/core/events/game_event.dart` ergänzen, an den echten Auslösepunkten emittieren und mit den 5 Schritten in `lib/app/my_app.dart` + Unit-Test verbinden (`[ci:screenshots=city_map,s04_grow_room]`).

## `GAME-04` · `P1` · `OPEN` — Smart-Grow-Alarme
BLOCKED: Die Codepfade für Remote-Telemetrie, Alarm-Auswertung und GrowLink-Anzeige sind vorhanden; die geforderte Prüfung des Zeitschaltuhr-Feedbacks und des vollständigen Feeds im echten Spiel benötigt eine laufende Geräte-/Emulator-Session, die in diesem Lauf nicht verfügbar ist. Ohne diese Runtime-Prüfung wäre eine weitere UI- oder Alarmänderung nicht belastbar.
- Remote-Alarme aus `remoteTelemetry`; Zeitschaltuhr-Feedback & `GrowLink`-Feed im echten Spiel prüfen (`[ci:screenshots=s04_grow_room]`). *(Nie auf fehlende CI-Runs bei `.md`-Commits warten.)*

## `DEV-05` · `P0` · `OPEN` — `flutter_scene`-Android-GPU-Abnahme
BLOCKED: Die verbleibende Abnahme ist ausdrücklich eine visuelle Prüfung der 3D-Pflanze auf echtem Android-Gerät oder GPU-Emulator; in diesem Lauf steht keine solche Runtime-Session bzw. kein verifizierbares Gerätebild/Video zur Verfügung. CI-Builds allein ersetzen diese Sichtprüfung nicht.
- `EnableFlutterGPU=true`, `flutter_scene: 0.25.1`, `hero_cannabis_v1.glb` (`ASSETS-05`), `PlantVisualParams` (`GAME-12`) und `Plant3DTentOverlay` (`WORLD-06`) sind drin.
- **Bereits grün:** `Special · Android UI-Interaction E2E (05_s04_grow_room)` in Lauf `52599987400` sowie vollständige `DEV · Build Pipeline` inkl. Release-APK (`growcrafter-academy-android-apk`) in Lauf `52771808261`. Ausstehend: visuelle Sichtprüfung der 3D-Pflanze auf echtem Android-Gerät / GPU-Emulator.

## `GAME-09` · `P1` · `OPEN` — Vertical-Slice-Journey
BLOCKED: Die vorhandenen gezielten Tests decken nur die isolierte Harvest-Überschussentsorgung und Navigation ab; ein durchgängiger deterministischer T1→Kauf→Aufbau→Saat→Ernte→Trocknung→Curing→Entsorgung-Test benötigt zunächst belegte stabile Test-Einstiegspunkte und Persistenz-Assertions über die getrennten Shop-, Grow-Room- und Harvest-Flows. Diese Einstiegspunkte sind in den für GAME-09 geprüften Dateien noch nicht vollständig nachgewiesen; eine ad-hoc-UI-Klicksequenz wäre keine belastbare Save/Load-Regression.
- Automatischer Test T1 → Kauf → Aufbau → Saat → Ernte → Trocknung → Curing → Entsorgung inkl. Save/Load. (Hinweis: `lib/ui/harvest/harvest_screen.dart` liest noch altes `strains.json` — Alt-Kataloge erst nach Nutzer-`JA` löschen.)

## `GAME-02` · `P1` · `OPEN` — Economy-Balance
BLOCKED: Der Starterkatalog ist bereits auf 457 Coins bei 500 Startcoins getestet (43 Coins Rest); für die geforderte Erreichbarkeit eines zweiten Grows fehlen im Task jedoch ein konkretes Ziel-Setup bzw. ein definierter Verkaufserlös-/Jobzeitraum als Abnahmekriterium. Ohne diese Referenz wäre jede Preisänderung spekulativ und könnte den bestehenden Starterbudget-Test brechen.
- Startset + erste Samen mit 500 Coins, zweiter Grow über Ernte/Jobs erreichbar (`lib/core/config/`).

## `GAME-08` · `P1` · `OPEN` — Feature-Flag `kEnableCosmeticIap`
BLOCKED: Im aktuellen Anwendungscode ist weder ein Cosmetic-IAP-Feature-Entry-Point noch ein entsprechendes UI-Widget vorhanden (Suche nach `kEnableCosmeticIap`/`cosmetic` ohne Treffer; `SettingsScreen` enthält keine Kosmetik-/IAP-Sektion); der Task fordert aber Widget-Tests für `false` und `true`, ohne den Zielscreen bzw. das zu steuernde bestehende Widget zu benennen. Ohne festgelegten UI-Einstieg wäre eine neue Shop-/Kosmetikoberfläche eine nicht spezifizierte Funktionserweiterung.
- Default `false` (im Release 1.0 unsichtbar, Code bleibt erhalten); Widget-Test für `false`/`true`.

## `DEV-09` · `P1` · `OPEN` — Release-Signing & `.aab`-Workflow
BLOCKED: `android/app/build.gradle.kts` signiert `release` weiterhin mit der Debug-Signatur; bevor der Release-Workflow sicher auf CI-Upload-Signing umgestellt werden kann, fehlen bestätigte Secret-Namen und die Bereitstellung des Upload-Keystores samt Alias/Passwort als GitHub-Actions-Secrets. Diese Secret-Metadaten/-Werte sind aus Sicherheitsgründen nicht lesbar und wurden in den freigegebenen Code-Dateien nicht dokumentiert; ohne verbindlichen Secret-Vertrag darf kein Release-Signing mit geratenen Variablennamen konfiguriert werden.
- `android/app/build.gradle.kts` + Release-Workflow (Upload-Key aus CI-Secrets, R8, `versionCode`, 16-KB-Page-Size).

## `DEV-04` · `P2` · `OPEN` — E2E-Report-Helfer
BLOCKED: Der Report-Helper und seine drei Unit-Tests sind vorhanden; der geforderte grüne Lauf von `dev-e2e-android.yml` konnte in den verfügbaren Actions-Ergebnissen nicht als eigenständiger erfolgreicher Lauf verifiziert werden. Der Workflow ist als `workflow_call`/`workflow_dispatch` definiert, und die jüngsten gelisteten Push-Runs weisen keinen eigenständigen Lauf dieser Workflow-Datei aus; ohne verifizierbaren erfolgreichen Lauf darf DEV-04 nicht als abgeschlossen gelten.
- Code und Unit-Tests vorhanden; grünen Lauf von `dev-e2e-android.yml` prüfen.

## `GAME-10` · `P2` · `OPEN` — Save-Robustheit
BLOCKED: Implementierung und vorhandene Tests decken Migration v1→v10, Backup-Wiederherstellung bei beschädigtem/fehlendem Primärsave sowie Export/Import einschließlich ungültiger Imports ab; der vorgeschriebene DEV · Build Pipeline-Lauf für den aktuellen Main-Commit ist in diesem Lauf jedoch nicht vollständig grün verifizierbar, daher keine QM-Freigabe.
- Migrationskette v1→aktuell, `.bak` bei korrupter Datei, Export/Import-Tests.
