# Lane `DEV` — CI, Visual-QA & Repo-Hygiene

## `DEV-01` · `P0` · `READY_FOR_QM` — Screenshot-Harness härten & S02-Ladebug fixen
- **Commits:** `0b40f0b8`, `4f7a8b61`, `d05b8faa`, `30846a9e`, `47f7e4c2` *(CI `51882614708` läuft noch)*
- **Scope:** `lib/ui/shop/seedshop_screen.dart`, `test_screenshots/capture_screens_test.dart`, `test_screenshots/screenshot_harness.dart`.

## `DEV-02` · `P1` · `OPEN` — C01-2D-Altlasten & alte Workflows aufräumen
- **Scope:** Alte 2D-C01-Sprites, `c01_*.dart`, `.github/workflows/assets-approve-character.yml`, `assets-c01-two-pass-candidates.yml`, `assets-normalize-c01-masters-webp.yml`, ungenutzte Legacy-Screens (`home_screen`/`shop_screen`).
- **Aufgabe:** Alles noch Referenzierte behalten; vollständig ungenutzte C01-2D-Dateien/Workflows entfernen. Keine `.trigger`-Dateien anfassen. *(Hinweis: `dev-build-pipeline.yml` wurde in `dc9ae4dd` bereits auf Schicht 0–3 umgebaut.)*

## `DEV-03` · `P1` · `OPEN` — Stage-A Screenshot für geöffnetes Zelt (`s04_grow_room_open`)
- **Scope:** `test_screenshots/capture_screens_test.dart`, `test_screenshots/screenshot_harness.dart`.
- **Aufgabe:** Zusätzlichen Screen `s04_grow_room_open` (Zelt per Tap auf `tent-open` geöffnet, mit Starter-Equipment) ergänzen, damit die Equipment-Frames im Zelt visuell prüfbar sind.
