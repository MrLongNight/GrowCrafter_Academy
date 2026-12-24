# GrowCrafter Academy — Master-Roadmap v7 (bis Google Play Store Release 1.0)

**Stand:** 23.12.2026 · **Planung:** diese Datei · **Aktive Einzelaufgaben:** [`TASKS.md`](TASKS.md)

> **Produktziel:** Ein liebevolles, spielbares **2D-Adult-Comic-Lernspiel** im 16:9-Querformat, das Spielspaß (echtes Life-Sim-Gefühl statt trockener App), fundiertes Grow-Wissen (DE/EN) und **faire, rein kosmetische In-App-Käufe (0 % Pay-to-Win)** verbindet — sauber vorbereitet bis zur Veröffentlichung im Google Play Store.
>
> **Arbeitsprinzip (Solo-Projekt, iterativ):** Details zu Steuerung, Sound-Design, Dialogen, Humor, Balance und Monetarisierung werden nicht starr am Reißbrett eingefroren, sondern über echte Spieltests auf dem Handy und späteres Beta-Feedback Schritt für Schritt verfeinert. Diese Roadmap bildet das **vollständige Gesamtbild** ab, damit kein wichtiges Thema (weder im Spiel noch für den Play Store) übersehen wird.

---

## 1. Verbindliche Leitplanken (Architektur & Stil)

- **Datenmodell:** Ausschließlich das große Datenmodell (`skill_tree.json`, `growshop_catalog.json`, `seedshop_catalog.json`, `growshop_equipment_mapping.json`). MVP-Kerntracks: **T1** (Erde & Indoor), **T8** (Genetik/Samen, ohne Klone), **T9** (Ernte/Trocknung/Curing).
- **Game-First & 16:9-Querformat:** Primärer Einstieg über die Spielwelt (`CityMapScreen` / begehbare Szenen). Querformat durchgehend; Hochformat nur im schriftlichen eBook-Lesemodus (`AcademyScreen`).
- **Einheitlicher 2D-Adult-Comic-Stil:** `lib/ui/comic/` + `ASSET_SPEC.md` (`#3B2A20` Outlines, Cel-Shading, warmes Papier-Beige, WCAG AA). Alle neuen Bild-Assets & Kursinhalte liefert der Nutzer via Gemini.
- **3D-Toon-Charakter (Standard):** `Modular3DCharacterSprite` (reiner Dart-GLB-Renderer via `CustomPainter`/`Canvas.drawVertices`, keine PlatformView, Impeller-/Test-sicher) löst das alte 2D-C01-Rig vollständig ab.
- **Realismus-Regel:** Pflanzenstatus nur sichtbar im geöffneten Zelt — Fernwerte & Warn-Benachrichtigungen nur bei passendem Smart-Grow-Controller im Inventar (`GrowLink`).
- **Workflow & Delegation:** Direkt auf `main` (keine PRs), Spezialisten-Tasks laufen schlank über [`TASKS.md`](TASKS.md) (1 Commit pro Task). Alles sinnvoll Delegierbare (inkl. Blender-Skripte via GitHub-Workflow `ASSETS · Build 3D Characters` sowie größere Datei-Analysen) geht an die Spezialisten; Antigravity übernimmt Operations, QM, kleine Schnell-Fixes ohne Overhead und lokales Blender nur als Fallback.
- **S01-Referenz-Gate (Szenen-Pipeline):** Erst wird ausschließlich `S01_growshop` zu 100 % perfektioniert (Platzierungen, Proportionen, Animationen, Automatisierungen, Aktionen). Erst danach werden die Ursachen in `summary.md`/`manifest.json` und der Import-Pipeline behoben — keine manuelle Nacharbeit an S02–S10 davor.

---

## 2. Die 9 kompletten Säulen bis Play-Store-Release 1.0

| # | Säule | Stand | Schon da | Was noch offen ist / im Verlauf definiert wird |
| --- | --- | --- | --- | --- |
| **1** | **Core Gameplay, Simulation, Automatisierung & Click-2-Action** | ~75 % | Simulation, DMI-Shops, `InteractionController`, Smart-Monitor/GrowLink, 3-Modi-Steuerung | **Simulations-Balance** (aktuell 71 % Todesrate bei `perfect` → spielbar machen!), **Economy-Balance** (Coins, Preise, Job-Verdienst, Spieltempo), **Click-2-Action & Automatisierungs-Game-Feel** (Zeitschaltuhren, Controller-Alarme, Offline-Fortschritt, klare Rückmeldungen), **Onboarding / First-5-Minutes-Tutorial**. |
| **2** | **Welt, Szenen & lebendige Szenen-Animationen** | ~60 % | 7/10 Szenen in Runtime (1.116 Assets: S01–S06, S08), City-Map, S01-Layout-System | **1. S01 auf 100 %** (Platzierungen, Proportionen, Animationen, Aktionen, L3-Differenz), **2. Pipeline-Fix** (`summary.md`/`manifest.json` & Import-Prozess aus S01-Befunden reparieren), **3. Erst danach** S02–S08 sauber importieren/beleben & fehlende MVP-Grafiken (Pflanzenwachstum `0`, Equipment-Sheets `0/64`, `S09_job_lager`, `S10_entsorgung`) im korrigierten Format erzeugen. |
| **3** | **Charakter, Steuerung & Kleiderschrank** | ~85 % | 3D-Toon-Renderer (Phase A/C/B1), GLB-Cache, Normalen-Cel-Shading, `CharacterDesignerScreen` (36 Items, 5 Kurs-Badges, 2 IAP-Packs), 3-Modi-Steuerung + 3D-Yaw | **Renderer-Fix** (`_boundaryEdges` verschweißen, Füße auf Schattenlinie) + **Blender-Upgrade (`CHAR-BLENDER` primär über GitHub-Workflow)**, **Steuerungs-Feinschliff am Smartphone** (Laufgeschwindigkeit, Touch-Zonen, Ziel-Indikator, Walkable-Polygone & Z-Occlusion hinter Theken/Möbeln), 2D-C01-Altlasten entfernen (82 Sprites, 4 `c01_*`-Dateien, 3 Workflows). Später (v1.1+): weitere Charaktere. |
| **4** | **Sound Design, SFX, Ambience & Musik** | ~30 % | 14 Basis-QA-SFX + 180 ungeprüfte CC0-WAV-Rohkandidaten + `AUDIO_NEEDS_MATRIX.md` | **Hörfreigabe & Runtime-Promotion** (aktuell `0` SFX in Runtime!). **Fehlende spielwichtige Sounds** (die alte Matrix war zu eng!): Shop/Kasse/Münzen, Pflanzenpflege-Foley (Düngen, Ernteschere, Curing-Glas, Lichtschalter), Schritte für Innenräume (`laminate`) & Park (`gravel`), Türen/Ladenglocke/Handy-Ping/Warn-Alarm, **Dauer-Ambiences & Geräte-Loops** (Lüfter, DWC, Raum/Park) sowie **Musik/Radio-Entscheidung** + Stilfrage (natürlich vs. Comic). Technik-Fixes: `process_audio.py`-RMS-Reihenfolge, Harvest-Cues, S03/S04-Footstep-Fallback. |
| **5** | **NPC-Dialoge & TTS-Voices** | ~25 % *(Technik 75 %, Konzept 10 %)* | Qwen3-TTS 1.7B CustomVoice CPU-Benchmark `#180` (37/37 Clips, Artifact `17700904376` bereit) | **Hörprüfung `#180`** (Stimmen, Emotionen, `[hmm]`-Probe). Danach **echtes Voice-Konzept** festlegen: Wer spricht überhaupt (Shop-NPCs, Tutorial, Warnungen, Podcasts)? DE/EN-Umfang, Sprechblasen/Untertitel-Sync, Audio-Kompression (Opus/OGG) & Auslieferung (App-Größe vs. On-Demand-Download). *(Optional für v1.0, darf Launch nicht blockieren.)* |
| **6** | **Lerninhalte, Akademie & Prüfungen (T1, T8, T9)** | ~15 % *(Code 95 %, Inhalte ~5 %)* | `AcademyScreen`, `CourseContentLoader`, `ExamEngine`, `skill_tree.json` | **Größter MVP-Inhalts-Blocker:** DE/EN-Kurstexte (aktuell erst 1 DE-Markdown, 0 EN), Prüfungs-Fragenpools (`0` in Runtime), Einbindung geplanter eBooks/Podcasts/WeedTube-Medien, Faktencheck, klare Belohnungsverknüpfung (Coins, Shop-Unlocks, Kurs-Shirts & Badges). |
| **7** | **Spielspaß, UX-Polish & faire Monetarisierung (IAP)** | ~25 % | 2 kosmetische `iapPack`-Vorschauen + `wardrobeEntitlementProvider` (Dev-Toggle) | **Guided First Grow / Tutorial** (damit Fremdspieler sofort Spaß haben), **Motivation & Humor** (NPC-Persönlichkeit, Ziele/Meilensteine, kleine Überraschungen), **Monetarisierungs-Feinkonzept** (attraktive, 100 % faire Cosmetic-/Supporter-Packs & Preispunkte), **Google Play Billing** (echte Käufe, Wiederherstellung, Lizenzprüfung, Testkäufe). |
| **8** | **Technik, App-Größe, Stabilität & Playtesting** | ~65 % | 621+ Tests, 93,7 % Core-Coverage, `tool/check.dart`, CI-APK-Build | **App-Größe & Play Asset Delivery** (Budget prüfen bei 1.116+ Szenen-Assets + Audio + Medien!), **Crash-Reporting** (z. B. Firebase Crashlytics, DSGVO-konform), **Savegame-Migration & Android Backup/Restore-CI**, Performance-Test auf günstigen Android-Geräten, **echte Playtests mit Außenstehenden**, Legacy-Screens (`home_screen`/`shop_screen`) aufräumen, CI `cancel-in-progress: true`, `SEC-06` (`Pillow > 13.0.0` beobachten, nicht downgraden). |
| **9** | **Google Play Store Release, Policy & Rechtliches** | ~15 % | Age-Gate, Legal-Notice, KCanG-Basisregeln, WCAG-AA-Tests | **Google Play Policy (Cannabis/Controlled Substances):** strikt edukativ/Simulation, kein Verkauf/Bezug, **IARC / USK 18+**, Länderfreigaben (Start z. B. DE/AT/CH/EU). **Closed-Testing-Pflicht** (privates Entwicklerkonto: **mind. 12 Opt-in-Tester × 14 Tage durchgehend**!). **Release-Build:** finale `applicationId`, Upload-Keystore + Play App Signing, **`.aab`** statt nur `.apk`, R8/ProGuard. **DSGVO/Recht:** öffentlich gehostete Datenschutzerklärung, Play Data-Safety-Formular, Impressum/Support-Mail; vor IAP-Einnahmen: Google-Payments-Händlerprofil + steuerliche/gewerbliche Klärung in DE. **Store-Auftritt:** Icon, Feature-Grafik, 16:9-Screenshots (DE/EN), Store-Texte, kurzer Gameplay-Trailer. |

---

## 3. Grobe Roadmap in 5 Phasen (bis Veröffentlichung)

### Phase 1 — Spielbarer Kern-Loop auf dem eigenen Handy *(Fokus: sofort anspielbar & spaßig)*
- **P0 Code:** Simulations-Balance-Pass (Todesrate 71 % → ≤ 10 %), Audio-Technik-Fixes (`process_audio.py`, Harvest-Cues, Footstep-Fallback).
- **P0 Content/Assets (Nutzer/Gemini):** Erste spielbare Ladung Pflanzenwachstums-Sprites + Track-T1-Kursinhalte & Fragen + Hörfreigabe der 14 Basis-SFX.
- **P0 Playtest (Nutzer):** Erstes echtes Anspielen am Smartphone → danach konkretes Nachschärfen von **Steuerung (Click-2-Action / Hybrid / Joystick)**, Laufgefühl, Lesbarkeit und Spieltempo.

### Phase 2 — Kompletter MVP-Inhalt, lebendige Welt & Atmosphäre
- **Szenen & Leben:** Fehlende MVP-Szenen (`S10_entsorgung`, `S09_job_lager`), Top-Equipment-Sheets im Growzelt, **systematische Szenen-Animationen** (S01–S08 lebendig machen).
- **Sound Design (Ausbau):** Fehlende Spiel-SFX (Shop/Kasse, Düngen/Ernte/Curing, Laminat/Kies-Schritte, Türen/Alarme), Geräte-/Raum-Ambiences & Musik/Radio-Entscheidung.
- **Inhalte:** Restliche Kerntracks **T8 & T9** (DE/EN) + Fragenpools + geplante Lernmedien.
- **Charakter & Onboarding:** **Blender-3D-Upgrade (`CHAR-BLENDER`)** + C01-Altlasten entfernen + **First-5-Minutes-Tutorial** & Economy-Feinabgleich.
- **TTS-Entscheidung:** Auf Basis der Hörprüfung `#180` festlegen, ob und in welchem Umfang Voices in v1.0 oder v1.1 kommen.

### Phase 3 — Monetarisierung, Stabilität & Store-Vorbereitung
- **Faire IAPs:** Cosmetic-/Supporter-Packs festlegen + **Google Play Billing** (Kauf, Restore, Testkonten) integrieren.
- **Technik & Größe:** `.aab`-Release-Build + Upload-Keystore/Play App Signing, App-Größen-Check (ggf. Play Asset Delivery), **Crash-Reporting**, Savegame-Backup/Restore-Test, Geräte-Performance-Check.
- **Recht & Store-Listing:** Datenschutzerklärung (URL), Impressum, Play Data-Safety, IARC/USK 18+, Cannabis-Policy-Prüfung, Store-Grafiken & Texte (DE/EN); bei IAP-Einnahmen Händlerprofil & DE-Gewerbe/Steuer klären.

### Phase 4 — Google Play Closed Testing *(Pflicht-Gate)*
- **Mind. 12 Tester über 14 Tage durchgehend** im Google Play Closed Track.
- Echtes Feedback von Außenstehenden sammeln (Wo hängen neue Spieler? Macht der Loop Spaß? Welche Outfits/Features begeistern? Abstürze/Performance?) und gezielt nachpolieren.

### Phase 5 — Google Play Release 1.0 & Post-Launch (v1.1+)
- Produktions-Rollout (gestaffelt, z. B. DE/AT/CH zuerst), Crash- & Bewertungs-Monitoring.
- **Post-Launch (v1.1+):** `S07_balkon`, Tracks T2–T7 & Seminare, wählbare Charaktere & neue Cosmetic-Packs, ggf. vollständige TTS-Vertonung & erweiterte Szenen-Events.

---

## 4. Aktiver Arbeitsmodus (Spezialisten + Antigravity)

- **Planung (diese Datei):** Grobe Roadmap, Entscheidungen, Prioritäten.
- **Umsetzung ([`TASKS.md`](TASKS.md)):** Ausschließlich die aktuell offenen, kleinen Arbeitspakete für die Spezialisten-Chats (`CHAR`, `GAME`, `WORLD`, `AUDIO`, `TTS` — jeweils 1 gesammelter Commit direkt auf `main`, keine PRs).
- **Antigravity (Operations & QM):** Schneidet Aufgaben ohne Ballast, delegiert alles sinnvoll Delegierbare (inkl. Blender-Skripte via GitHub-Workflow und größere Analysen), prüft Commits im QM-Gate (`dart format`, `flutter analyze`, `tool/check.dart`, Tests, Coverage), übernimmt kleine Schnell-Fixes/CI/Release-Technik direkt und nutzt lokales Blender nur als Fallback.

---

## 5. Kurzjournal — belegte Meilensteine

| Datum | Bereich | Meilenstein | Nachweis |
| --- | --- | --- | --- |
| 21.12.2026 | WORLD / S01 | Datengetriebenes S01-Growshop-Layout & erste grüne Android-APK | `636e94d`, Run `50850381066` |
| 23.12.2026 | QA / CI / Hygiene | 51 Flutter-Tests + S01-Timeout + 85 Guardrail-Verstöße behoben; `DEV · Build Pipeline #117` grün; `old_assets` (260 MB) & Altlasten bereinigt; Blender 4.2.21 lokal eingerichtet | `205e4e9`, `79127ac`, `1f7fd88`, Run `51264636047` |
| 23.12.2026 | Runde 1 (alle 5 Spezialisten) | `CHAR` (3D-Cache, Normalen-Cel-Shading, C01-Hack raus), `GAME` (`InteractionController` 3D, Slot-Regeln), `WORLD` (S08 spielbar, Comic-UI), `AUDIO` (`AUDIO_NEEDS_MATRIX.md`), `TTS` (30/30 Tests, CPU-Benchmark `#180` 37/37 Clips erfolgreich) + QM-Wrap-up | `95e6bab`, `4b2ece5`, `cdfb003`, `5642cff`, `778e852`, `9b8b0fb`, Run `51421048855` |
| 23.12.2026 | Roadmap v7 | Plan komplett entschlackt und zur ganzheitlichen 9-Säulen- & 5-Phasen-Roadmap bis Google Play Store Release 1.0 (inkl. Game-Feel, Szenen-Animationen, vollem Sound-Design, TTS-Konzept, fairem IAP, Play-Store-Policy & Closed Testing) erweitert | siehe Commit |
