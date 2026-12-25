# Visual Verification Plan (Stage A + Stage B)

Stand: 2026-12-25 · Siehe auch `docs/architecture/DECISIONS.md` (`D-071`).

## Übersicht

| Stufe | Technik | Realitätsnähe (Android) | Laufzeit | Kosten | Haupteinsatz |
|---|---|---|---|---|---|
| **Stufe A (aktiv)** | Headless Flutter Widget-Test-Screenshots (`test_screenshots/`) | Sehr hoch für Asset-Positionen, Größen, Layer, HUD & Overlaps (echte `AssetRegistry`, Roboto/MaterialIcons, Handy-Viewports + `SafeArea`) | ca. 1–2 Min. (parallel im Build-Run) | **0 €** | Vorab-Check im Build-Artifact, KI-Selbstkontrolle beim Asset-Einbau, spätere Golden-Diff-Tests |
| **Stufe B1 (empfohlen)** | Echte APK im GitHub-Actions-Android-Emulator (`workflow_dispatch`) | **~100 %** (echtes Android-OS, echtes APK, echte Navigation) | ca. 6–12 Min. (nur bei Bedarf) | **0 €** (Public Repo / GH Free Minutes, keine Google-Cloud-APIs) | Endkontrolle auf echtem Android-Stack vor Handy-Installation |
| **Stufe B2 (nur Übergang bis 09/2027)** | Firebase Test Lab (Spark Free) | **100 %** inkl. echter physischer Geräte | ca. 5–10 Min. (nur bei Bedarf) | **0 €** im Spark-Plan (harte Tageslimits) | Kurzfristiger Real-Device-Check – **Achtung: Shutdown am 30.09.2027!** |

---

## Stufe A – Implementiert & Golden-Diff-vorbereitet

### Komponenten
- Harness: `test_screenshots/screenshot_harness.dart`
- Suite: `test_screenshots/capture_screens_test.dart`
- Workflow: `.github/workflows/dev-capture-screenshots.yml` (sowohl manuell via `workflow_dispatch` als auch automatisch parallel in `.github/workflows/dev-build-pipeline.yml`)
- Output-Artifact: `growcrafter-academy-screenshots` (`build/screenshots/<viewport>/<screen>.png` + `manifest.json`)

### Lokale Nutzung (auch für KI-Agents beim Asset-Einbau)
```bash
# Alle Screens im 16:9-Referenz-Canvas (1920x1080, D-023):
flutter test --no-pub test_screenshots/capture_screens_test.dart

# Nur bestimmte Screens (schnell für gezielte Asset-Checks):
flutter test --no-pub test_screenshots/capture_screens_test.dart \
  --dart-define=SCREENS=s01_growshop,s02_seedshop

# Im modernen 20:9-Android-Handy-Profil inkl. Cutout-/Gesture-SafeArea:
flutter test --no-pub test_screenshots/capture_screens_test.dart \
  --dart-define=VIEWPORT=phone_20_9

# Beide Viewports gleichzeitig:
flutter test --no-pub test_screenshots/capture_screens_test.dart \
  --dart-define=VIEWPORT=all
```

### Vorbereitung für spätere Golden-Diff-Tests (CI-Gate)
Die Suite unterstützt bereits drei Modi via `--dart-define=SCREENSHOT_MODE=...`:
1. **`capture` (aktueller Standard):** Schreibt PNGs nach `build/screenshots/` und lädt sie als Artifact hoch. Schlägt nicht bei visuellen Änderungen fehl.
2. **`golden_update`:** Erzeugt Referenzbilder auf dem Linux-CI-Runner unter `test_screenshots/goldens/<viewport>/<screen>.png` und lädt sie als Artifact `growcrafter-academy-goldens` hoch (wichtig: Referenzbilder immer auf Linux-CI erzeugen, damit Anti-Aliasing identisch ist).
3. **`golden_verify`:** Vergleicht gerenderte PNGs über `TolerantGoldenFileComparator` (Default `GOLDEN_TOLERANCE=0.005` = 0,5 %) gegen `test_screenshots/goldens/`.

**Aktivierungspfad für später (ohne Umbau der Tests):**
1. Workflow `DEV · Stage A Screen Captures` einmal manuell mit `mode=golden_update` starten.
2. Das Artifact `growcrafter-academy-goldens` herunterladen und nach `test_screenshots/goldens/` committen.
3. In `.github/workflows/dev-build-pipeline.yml` den `screenshots`-Job auf `mode: golden_verify` umstellen (optional zuerst `continue-on-error: true` als Warnung, danach als hartes Gate).

---

## Stufe B – Planung (Echte APK auf echtem Android, garantiert 0 €)

### Option B1 (Empfohlen): Manueller GitHub-Actions-Android-Emulator (`workflow_dispatch`)

**Warum B1 die beste 0-€-Lösung ist:**
- Nutzt **keine** Google-Cloud-APIs, kein Firebase-Projekt und kein Billing-Konto → **0 € Kostenrisiko**.
- Bewährtes Muster im Repo: `.github/workflows/dev-test-android-backup-restore.yml` nutzt bereits erfolgreich `reactivecircus/android-emulator-runner` auf `ubuntu-latest` mit KVM.
- Dauerhaft nutzbar (unabhängig vom Firebase-Test-Lab-Shutdown 2027).

**Geplante Umsetzung:**
1. `integration_test` als Dev-Dependency (aus dem Flutter-SDK, keine externe Drittanbieter-Dependency; Eintrag in `DECISIONS.md`).
2. `integration_test/capture_android_screenshots_test.dart`:
   - Startet die echte App (`MyApp`) auf dem Emulator.
   - Navigiert deterministisch durch die gewünschten Screens (filterbar via `--dart-define=SCREENS=...`).
   - Nutzt `IntegrationTestWidgetsFlutterBinding.takeScreenshot('<screen_id>')` + Driver-Callback (`test_driver/integration_test.dart`), um echte Android-Framebuffers als PNG zu speichern.
3. Neuer Workflow `.github/workflows/dev-capture-android-screenshots.yml`:
   - **Nur `workflow_dispatch`** (läuft nie automatisch bei jedem Push, um CI-Laufzeit gering zu halten).
   - Inputs: `screens` (Default `all`), `api_level` (Default `35`, optional `30` / `36`), `profile` (z. B. `pixel_7`).
   - Läuft auf `ubuntu-latest` mit `reactivecircus/android-emulator-runner@v2`, `-gpu swiftshader_indirect` (oder `auto`), Landscape-Orientierung.
   - Lädt echte Android-Screenshots als Artifact `growcrafter-academy-android-screenshots` (30 Tage) hoch.

---

### Option B2: Firebase Test Lab (Spark Free) – Kostenanalyse & 2027-Warnung

> **Wichtige Einschränkung (Stand Dezember 2026):**
> Google hat **Firebase Test Lab abgekündigt**; der Dienst (Konsole & API) wird am **30. September 2027** abgeschaltet.
> Der Nachfolger **Google Cloud Developer Device Platform (DDP)** verlangt zwingend ein verknüpftes Billing-Konto und bietet **keinen kostenlosen Spark-Tarif** mehr.
> **Empfehlung:** Keine dauerhafte CI-Strategie auf Firebase Test Lab aufbauen; langfristig auf **Option B1** setzen.

**Falls Firebase Test Lab bis 09/2027 als manueller Real-Device-Check genutzt werden soll (garantiert 0 €):**
- **Spark-Free-Kontingent (harte Tageslimits, keine Überziehungsgebühren):**
  - Maximal **10 virtuelle** + **5 physische** Testläufe pro Tag (gesamt 15/Tag).
  - Nach Erreichen des Tageslimits lehnt die API weitere Läufe einfach ab (kein automatisches Upgrade, keine Kosten).
- **Zwingende 0-€-Leitplanken:**
  1. **Kein Billing-Konto verknüpfen** (Projekt bleibt strikt im Spark-Plan).
  2. **Keinen eigenen Cloud-Storage-Bucket (`--results-bucket`) angeben:** Eigene GCS-Buckets können Speicher-/Egress-Kosten auslösen; der Standard-Test-Lab-Bucket im Spark-Plan bleibt kostenlos.
  3. **Kein automatischer Push-Trigger:** Ausschließlich `workflow_dispatch` mit maximal 1 Gerät pro Lauf und `--timeout 5m`.
  4. **APK + Instrumentation-APK:** `flutter build apk --debug` + `./gradlew app:assembleAndroidTest` → `gcloud firebase test android run --type instrumentation ...` (Authentifizierung über Workload Identity Federation oder Service-Account-Secret im GitHub-Repo).
- **Kostenlose Alternative für manuelle Einzelprüfungen auf echten Geräten:**
  - **Android Device Streaming (Firebase / Android Studio)** ist *nicht* abgekündigt und bietet im Spark-Plan **30 kostenlose Minuten pro Monat** direkt in Android Studio auf echten Google-Pixel-/Samsung-Geräten.
