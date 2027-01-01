# Meilensteine — GrowCrafter Academy (`M1–M4`)

Verbindliche, visuell überprüfbare Meilensteine. Jeder Meilenstein gilt erst als **erreicht**, wenn **Code-CI grün**, **Screenshot-Nachweis (`[ci:screenshots=...]`)** geprüft und die **Dev-APK** vom Nutzer abgenommen wurde.

## `M1` — Spielbarer & testbarer Kern (**P0 · IN_PROGRESS**)
- **Ziel:** Keine peinlichen Platzhalter, kein Scrollen im Onboarding, echte 3D-Modelle sichtbar, Szenen-Editor nutzbar, sichtbare Türen.
- **Umfang:**
  - Onboarding Screen 2 (`LegalNoticeScreen`) im 2-Spalten-Landscape ohne Scrollen.
  - Onboarding Screen 3 (`CharacterSelectionScreen`): echter `c01_trellis2_v1.glb`-Charakter ohne alten Platzhalter-Flash, `WEITER`-Button ohne Scrollen sichtbar.
  - `S03_wohnzimmer`: `opposite_view_full.webp` mit echter Schlafzimmertür, möbliert (Sofa, Pflanze, Poster), Boden-Kollision, `FirstGrowChecklist` einklappbar, Grow-Tagebuch-Links entfernt.
  - `S04_schlafzimmer_growzelt`: Bett + Zelt-Außenansicht, 3D-Charakter statt `Icons.person`, Demo-3D-Pflanze (`hero_cannabis_v1.glb`) bei `0/3`, schlanke Rand-Buttons im offenen Zelt.
  - `SceneInspectorDrawer`: `editorModeActive` in `WalkerCharacter`, Direkt-Tap & 2-Finger-Pinch, 196-px-Panel links/rechts dockbar, Pixel-Größen-Buttons (`-5/-1/+1/+5 px`), vollständiger Roundtrip-JSON-Export (`Alle JSON`).
  - `S05`/`S06`: schwebende Fahrzeuge & Zaun auf Boden verankert, `SceneTransitionScreen` geclippt.
- **Pflicht-Gate:** `[ci:screenshots=s03_wohnzimmer,s04_grow_room,s01_growshop,s02_seedshop]` + grüne Dev-APK + Nutzer-Abnahme.

## `M2` — Vollständige Stadtkarte & datengetriebene Szenen (`P1 · OPEN`)
- **Ziel:** Alle MVP-Szenen sauber in der Stadtkarte sichtbar, `S03`/`S04` vollständig über `layout.json` gesteuert.
- **Umfang:** `S03_wohnzimmer_layout.json` & `S04_schlafzimmer_layout.json`, `S09`/`S10`/`S07` City-Map-Statusmarker & fehlende Runtime-Assets, `S05`/`S06`/`S08` Feinschliff.
- **Pflicht-Gate:** Screenshot-Nachweis City-Map + betroffene Szenen + grüne Dev-APK.

## `M3` — 3D-Charakter-Pipeline (`P1 · OPEN`)
- **Ziel:** Saubere, EU-lizenzsichere 3D-Charaktere mit gutem Gesicht und funktionierenden Animationen im Spiel.
- **Umfang:** `CHAR-15F` (Frontalprojektion Gesicht), `CHAR-15I` (weitere Charaktere aus Kaggle-Pipeline), Kleiderschrank/Animationen ohne Platzhalter.
- **Pflicht-Gate:** 360°-Vergleichsbild + In-App-Screenshot + Nutzer-JA.

## `M4` — Voller First-Grow-Loop, Kurse & Audio-Abnahme (`P2 · OPEN`)
- **Ziel:** Komplett spielbarer MVP-Loop von Growshop → Seedshop → Zelt → Pflege → Ernte → Entsorgung inkl. Kurse & Audio.
- **Umfang:** `CONTENT` Kurseinheiten (`T1/T8/T9`), `AUDIO-05B` Hörfreigabe & Integration, E2E-Smoke-Test.
- **Pflicht-Gate:** Grüne E2E-CI + Audio-Hörfreigabe + finale APK-Abnahme.
