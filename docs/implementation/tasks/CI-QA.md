# CI-QA · Überwachung `main`

**Empfänger offener Befunde:** Operations Manager Antigravity / Vertreter Freebuff QM · CI-Fix

## Offene Befunde

- **CI-QA-01 · `latest-dev-apk` passt nicht zum aktuellen `main`:** Release zeigt `880f97da` (Run `53029447665`, #627, 20:07 UTC); `main` steht auf `577d97b6`. Schicht 3 · Build Android APK wurde im neuesten grünen Lauf `53046711986` (#642, `a9f815b2`) übersprungen.
- **CI-QA-02 · `GAME-03B` READY_FOR_QM ohne APK im zitierten Lauf:** Run `53046711986` (#642, `a9f815b2`) ist grün, aber Schicht 3 · Build Android APK ist übersprungen. Der Task umfasst `lib/ui/events/game_event_mapper.dart` (UI); der APK-Lauf #627 enthält die `lib`-Änderung, aber nicht den zitierten Code-SHA `a9f815b2`.

## Erledigte Prüfungen

| Zeit (UTC) | main | Neuester DEV · Build Pipeline-Lauf | Schichten | APK | READY_FOR_QM-Nachweise | Befund |
| --- | --- | --- | --- | --- | --- | --- |
| 2027-01-01 01:00 | `577d97b6` | [`53046711986`](https://github.com/MrLongNight/GrowCrafter_Academy/actions/runs/53046711986) #642 @ `a9f815b2` — SUCCESS | S0 + S1 QA grün; S2/S3 übersprungen | S3 übersprungen; `latest-dev-apk` = `880f97da` (#627) | 15/15 Code-SHA + grüner Lauf belegt; WORLD-04 (#613) und GAME-04 (#627) mit APK; GAME-03B (#642) ohne APK | 2 offene Befunde |
