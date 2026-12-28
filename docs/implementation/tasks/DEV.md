# Lane `DEV` — CI, Build & Release

> Im Chat nur kurz; Details hier.

## `DEV-07` · `P0` · `OPEN` — Commit-Tags aller Commits eines Push auswerten
- **Scope:** `.github/workflows/dev-build-pipeline.yml`, `tool/ci/parse_scope.py` + Tests, D-Eintrag.
- **Aufgabe:** Messages aus `BASE_SHA..HEAD` sammeln statt `git log -1`; gleiche Tag-Keys vereinigen statt überschreiben. Unbekannte IDs nur warnen, nicht die ganze Pipeline abbrechen. `s10_entsorgung` in Capture-Test und `KNOWN_SCREENS` ergänzen.
- **Abnahme:** Unit-Test mit 3 Commits; ein realer Multi-Commit-Push erzeugt das Artifact.

## `DEV-08` · `P0` · `OPEN` — Doku-Widersprüche auflösen
- **Scope:** `agents.md`, `docs/architecture/DECISIONS.md`, `docs/product/ANFORDERUNGEN.md`, `docs/legal/COMPLIANCE.md` (nur Abgleich).
- **Aufgabe:** P-1 bis P-8 aus dem Plan als D-Einträge; D-009/D-068 als ersetzt markieren; `agents.md` §2 (Task-Quelle = Lane-Datei), §3, §4, §9 und G7 angleichen. Widersprüche mit COMPLIANCE dem Nutzer im Chat melden.

## `DEV-10` · `P0` · `OPEN` — `flutter_scene` aus v1.0 entfernen (ersetzt `DEV-05/06`)
- **Scope:** `pubspec.yaml`, `pubspec.lock`, `AndroidManifest.xml` (`EnableFlutterGPU`), Pilot-Code falls vorhanden.
- **Abnahme:** QA und APK-Build grün; APK-Größe vorher/nachher notiert.

## `DEV-03` · `P1` · `IN_PROGRESS` — Screenshot `s04_grow_room_open`
- Umgesetzt (`03c99bcc`): Capture öffnet über `tent-open`, Starter-Equipment mit kanonischen Produkt-IDs.
- **Offen:** Lauf mit `[ci:screenshots=s04_grow_room_open]` prüfen, dann `READY_FOR_QM`.

## `DEV-04` · `P2` · `IN_PROGRESS` — E2E-Report-Helfer
- Code und Unit-Tests vorhanden. **Offen:** grüner Lauf von `dev-e2e-android.yml`.

## `DEV-09` · `P1` · `OPEN` — Release-Signing und `.aab`
- **Scope:** `android/app/build.gradle.kts`, neuer Release-Workflow.
- **Aufgabe:** Upload-Key aus CI-Secrets (nie ins Repo), kein Debug-Signing im Release, R8, `versionCode` automatisch, 16-KB-Page-Size prüfen.
- **Abnahme:** signiertes `.aab` als Artifact, im internen Test-Track installierbar.

## `DEV-11` · `P1` · `OPEN` — App-Größe, Performance, Stabilität
- Größenreport je Asset-Ordner; nur freigegebene Runtime-Assets bündeln (z. B. `S10`-Quellen, C01-Importpaket prüfen). Play Asset Delivery nur, wenn das Limit es verlangt. Test auf schwachem Gerät: Start, Speicher, Pause/Resume, 30 Tage Offline-Catch-up.

## `DEV-12` · `P1` · `OPEN` — Store- und Rechtspaket
- **Scope:** `docs/release/**`.
- IARC-Fragebogen-Entwurf, Data-Safety (ohne Ads/IAP/SDKs), Datenschutzerklärung, Impressum-Vorlage, Store-Texte DE/EN, Grafikliste. Aktuelle Play-Richtlinien zu Cannabis/Drogen mit Quelle und Datum prüfen.

## `DEV-13` · `P2` · `OPEN` — Golden-Diff als Blocker
- Nach `DEV-07` und abgenommenen Baselines `fail_on_diff: true`.

## `DEV-14` · `P2` · `OPEN` — Workflow-Hygiene
- `temp-sync-scene-docs.yml`, `*.trigger` und überholte Import-/CHAR-/TTS-Workflows prüfen und entfernen; `SEC-06` (`Pillow` > 13.0.0, Verfügbarkeit prüfen).
