# CI-QA · Überwachung `main`

**Empfänger offener Befunde:** Operations Manager Antigravity / Vertreter Freebuff QM · CI-Fix

## Offene Befunde

- **CI-QA-01 · `latest-dev-apk` passt nicht zum aktuellen `main`:** Release zeigt `880f97da` (Run `53029447665`, #627, 20:07 UTC); `main` steht auf `1c3f1d99`. Schicht 3 · Build Android APK wurde im neuesten Lauf `53068114883` (#650) nicht gebaut (S1 QA rot, S2/S3 übersprungen).
- **CI-QA-02 · `GAME-03B` READY_FOR_QM ohne APK im zitierten Lauf:** Run `53046711986` (#642, `a9f815b2`) ist grün, aber Schicht 3 · Build Android APK ist übersprungen. Der Task umfasst `lib/ui/events/game_event_mapper.dart` (UI); der APK-Lauf #627 enthält die `lib`-Änderung, aber nicht den zitierten Code-SHA `a9f815b2`.
- **CI-QA-03 · DEV · Build Pipeline #650 rot:** Run [`53068114883`](https://github.com/MrLongNight/GrowCrafter_Academy/actions/runs/53068114883) (#650, `22138c45`, `[WORLD-06B] Fix shader parameter usage validation`) ist FAILURE. Schicht 0, S1 Asset Tooling und S1 App-Journey sind grün; S1 QA scheitert im Schritt „Run project guardrails“ (`dart run tool/check.dart`, Exit 1). Ursache laut Guardrail-Code: das neue Root-Verzeichnis `assets/` (`assets/shaders/plant_comic.fmat`) verletzt die Regel „Repository must keep all asset content under game_assets/ only“. S1 World Scenes, Specials, S2 und S3 sind übersprungen. Betrifft WORLD-06B (REWORK), keinen READY_FOR_QM-Task; Fix liegt bei der WORLD-Lane bzw. QM · CI-Fix. WORLD-06B hat den Blocker in `WORLD.md` dokumentiert (`54af2047`).

## Erledigte Prüfungen

| Zeit (UTC) | main | Neuester DEV · Build Pipeline-Lauf | Schichten | APK | READY_FOR_QM-Nachweise | Befund |
| --- | --- | --- | --- | --- | --- | --- |
| 2027-01-01 01:00 | `577d97b6` | [`53046711986`](https://github.com/MrLongNight/GrowCrafter_Academy/actions/runs/53046711986) #642 @ `a9f815b2` — SUCCESS | S0 + S1 QA grün; S2/S3 übersprungen | S3 übersprungen; `latest-dev-apk` = `880f97da` (#627) | 15/15 Code-SHA + grüner Lauf belegt; WORLD-04 (#613) und GAME-04 (#627) mit APK; GAME-03B (#642) ohne APK | 2 offene Befunde |
| 2027-01-01 01:30 | `1c3f1d99` | [`53068114883`](https://github.com/MrLongNight/GrowCrafter_Academy/actions/runs/53068114883) #650 @ `22138c45` — FAILURE | S0 + S1 Asset Tooling + S1 App-Journey grün; S1 QA rot (Guardrails); S2/S3 übersprungen | S3 übersprungen; `latest-dev-apk` = `880f97da` (#627) | 16/16 Code-SHA + grüner Lauf belegt (neu: CONTENT-23 an #642); WORLD-04 (#613) und GAME-04 (#627) mit APK; GAME-03B (#642) ohne APK | 3 offene Befunde |
| 2027-01-01 01:40 | `54af2047` | [`53068114883`](https://github.com/MrLongNight/GrowCrafter_Academy/actions/runs/53068114883) #650 @ `22138c45` — FAILURE | unverändert: S0 + S1 Asset Tooling + S1 App-Journey grün; S1 QA rot (Guardrails); S2/S3 übersprungen | S3 übersprungen; `latest-dev-apk` = `880f97da` (#627) | 16/16 Code-SHA + grüner Lauf belegt; WORLD-04 (#613) und GAME-04 (#627) mit APK; GAME-03B (#642) ohne APK | 3 offene Befunde |
| 2027-01-01 01:50 | `fb846abb` | [`53068114883`](https://github.com/MrLongNight/GrowCrafter_Academy/actions/runs/53068114883) #650 @ `22138c45` — FAILURE | unverändert; keine neuen Commits oder Läufe | S3 übersprungen; `latest-dev-apk` = `880f97da` (#627) | 16/16 Code-SHA + grüner Lauf belegt; WORLD-04 (#613) und GAME-04 (#627) mit APK; GAME-03B (#642) ohne APK | 3 offene Befunde |
