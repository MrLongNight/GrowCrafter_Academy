# GrowCrafter Academy — MVP-Plan bis Play Store 1.0

**Stand:** 29.12.2026 · **Tasks:** [`TASKS.md`](TASKS.md) → je Lane eine Datei unter [`tasks/`](tasks/)

> **Ziel:** Spielbares 2D-Adult-Comic-Lernspiel (16:9, DE/EN, Life-Sim-Gefühl, 0 % Pay-to-Win) im Play Store.

## 1. Leitplanken
- **Daten:** `skill_tree.json`, `growshop_catalog.json`, `seedshop_catalog.json`, `growshop_equipment_mapping.json`. Kerntracks **T1, T8 (ohne Klone), T9**.
- **Stil:** 2D-Comic (`#3B2A20`-Outlines, Cel-Shading), 16:9 (Hochformat nur eBook-Modus). Bestehende 2D-Szenen und Assets bleiben.
- **Realismus:** Pflanzenstatus nur im geöffneten Zelt; Fernwerte/Alarme nur mit `GrowLink`.
- **Workflow:** direkt auf `main`, keine PRs, 1 Commit pro Task mit `[<TASK-ID>]`.

## 2. Entscheidungen (28.12.2026, vom Nutzer widerrufbar)
| ID | Bisher | Neu | Grund |
| --- | --- | --- | --- |
| P-1 | `flutter_scene`-Pilot im `main`, Flutter-GPU-Flag im Release-Manifest | **Raus aus v1.0**, Neubewertung in v1.1 | Paket und Flutter GPU sind Preview; unnötiges Risiko für den Release |
| P-2 | 3D-Pflanzen zur Laufzeit | **Vorgerenderte 2D-Wachstumssprites** aus CC0-Modellen (Blender in CI) | Stiltreu, läuft auf jedem Gerät, liefert zugleich die fehlenden Phasen-Grafiken |
| P-3 | Charaktermodell-Tausch vor 1.0 | **v1.1**; aktuelle Figur bleibt | Kein Release-Blocker |
| P-4 | IAP/Coin-Kauf/Rewarded Ads (`agents.md`, D-009) vs. „nur kosmetisch“ | **1.0 ohne IAP und ohne Werbung**; Kosmetik-IAP in 1.1 | Kein Billing, kein Ads-SDK/Consent, weniger Store- und Steueraufwand |
| P-5 | „Crash-Reporting“ im Plan vs. SDK-Verbot (`agents.md`) | **Android Vitals** + vorhandener Log-Export | Kein SDK, kein Datenschutzkonflikt |
| P-6 | TTS offen | **v1.1** | Text-Dialoge reichen für 1.0 |
| P-7 | Kursinhalte als „Nutzer/Gemini“-Zulieferung ohne Lane | **Eigene Lane `CONTENT`** | Kritischer Pfad braucht Verantwortung und Gate |
| P-8 | Szenenliste in D-068 veraltet | 1.0: `city_map`, `S01`, `S02`, `S03`, `S04` (Zelt), `S10` (Entsorgung). `S05/S06/S08` bleiben, ohne weiteren Feinschliff. Rest v1.1 | Fokus auf den Kern-Loop |

## 3. Gefundene Grundsatzprobleme
1. **CI ignoriert Commit-Tags:** `dev-build-pipeline.yml` liest nur die Message des letzten Commits eines Push (`git log -1`). Tags früherer Commits gehen verloren. Sehr wahrscheinliche Ursache für die fehlenden Screenshot-Läufe (`ASSETS-04`, `WORLD-05`). → `DEV-07`
2. **Release wird mit Debug-Key signiert** (`android/app/build.gradle.kts`). → `DEV-09`
3. **Widersprüche** zwischen Plan, `agents.md` und `DECISIONS.md` (Monetarisierung, Task-IDs, Szenen). Agents sollen dann stoppen. → `DEV-08`
4. **Zwei Kurs-/Datenwelten** parallel (`course_unlock_map.json`/`catalog.json` und `skill_tree.json`, D-062). → `GAME-07`
5. **Neue Kursordner werden nicht gebündelt:** `pubspec.yaml` nennt nur `content/de/indoor_basics/` und `content/en/`. → `CONTENT-01`
6. **Zu viele offene Baustellen:** viele `IN_PROGRESS`-Tasks warten auf CI. Ab jetzt max. 2 pro Lane.

## 4. Stand (gemessen am 29.12.2026)
- **Lerninhalte (kritischster Pfad):** 1 DE-Kursdatei (`seeds_genetics.md`, `needsReview`), 0 EN-Dateien; alle `CONTENT-01..05` noch `OPEN`.
- **Fundament (M-A):** `DEV-07`, `DEV-08`, `DEV-10` noch `OPEN` (müssen vor neuen Nebenbaustellen durch).
- **Simulation:** `GAME-01`-Todesraten erreicht (`perfect` 9,5 %, `solid` 11,5 %, `neglect` 100 %); `GAME-05`-Fix (`preflower` 12/12, `9f67c537`) im Code, bestätigender 200-Seed-Run offen.
- **Szenen & Assets:** 120 px/m Global-Scale + Anchor-Fix (`ASSETS-08`, Processor 2.12.0) umgesetzt, S02-Visual-Review-Artifact (`52427139410`, 12,4 MB) bereit; **0 Wachstumssprites im Zelt** (`ASSETS-07` → `WORLD-09` offen).
- **Audio:** 130 Dateien (~13 MB), 25 CC0-Imports verarbeitet (`52182589257`), P0-Kürzung (`AUDIO-04`) noch `OPEN`.
- **App-Größe:** Roh-Asset-Ordner aktuell ~86 MB (`runtime` 42 MB, `equipment/frames` 20 MB, `S10` 11 MB, `audio` 13 MB) → `DEV-10` + `CHAR-11`/`DEV-11` halten `.aab` ohne Play Asset Delivery schlank.

## 5. Meilensteine (Reihenfolge verbindlich, keine Termine)
| MS | Ziel | Fertig, wenn |
| --- | --- | --- |
| **M-A Fundament** | CI verlässlich, Doku widerspruchsfrei, 3D-Pilot entfernt | `DEV-07/08/10` abgenommen |
| **M-B Vertical Slice** | Ein kompletter Durchlauf am Handy: T1 → Kauf → Grow → Ernte → Curing → Entsorgung | `GAME-09` grün, APK vom Nutzer gespielt |
| **M-C Content Complete** | T1/T8/T9 DE+EN `approved`, Pflichtgrafiken, P0-Audio | `CONTENT-05` grün |
| **M-D Store Ready** | signiertes `.aab`, Recht, Listing | `DEV-09/11/12` abgenommen |
| **M-E Test & Release** | Closed Test, Fixes, Rollout DE/AT/CH | Produktionszugang erteilt |

Persönliche Play-Konten ab 13.11.2023 brauchen vor Produktion **12 Tester, 14 Tage durchgehend**; Organisationskonten nicht. Tester früh sammeln und den Closed Test mit freigegebenem T1-Stand starten, sobald M-B und `DEV-09` stehen.

## 6. Nutzer-Aktionen
- Play-Konto-Typ klären, 15–20 Tester gewinnen.
- Fachliche und rechtliche Freigabe der Kurse (nur `approved` darf ins Release).
- Upload-Keystore erzeugen und als CI-Secret hinterlegen.
- Impressum/Datenschutz-Angaben liefern.
- Grafiken nach `ASSETS-06`-Liste erzeugen; gebündelte Hörproben sind kein Blocker.

## 7. v1.1+
Kosmetik-IAP, TTS, Charaktertausch, 3D-Neubewertung, `S07/S09`, T2–T7, Seminare, Klone (nach Legal-Review).
