# WorldStageScreen – Hauptscreen-Integration

**Task:** AGY-G6 (Teil 2)  
**Stand:** 17.12.2026  
**Status:** Implementiert auf `main`, technische Validierung ausstehend

## Ziel

Die in GPT-G3 vorbereitete `WorldStageScreen` ist nicht länger nur ein isolierter Screen. Sie ist jetzt das eigentliche Ziel der Dashboard-Route und damit der primäre Spiel-Hub nach Menü/Onboarding.

## Verdrahtung

- `MyApp` baut die Dashboard-Route als `WorldStageScreen` statt als `AcademyShellScreen`.
- `AssetRegistry.loadFromBundle()` lädt das freigegebene `game_assets/runtime/manifest.json`; bei fehlendem Manifest greift der vorhandene leere Registry-Fallback.
- Der Startzustand der Welt ist `S03_wohnzimmer`.
- Der HUD-Zustand liest Coins, Simulationszeit und permanenten Zeitfaktor aus `gameSessionProvider`.
- Szenenlabels und HUD-Texte kommen aus `AppLocalizations`.
- Die Szene S01 öffnet den bestehenden Growshop, S02 den bestehenden Seedshop. S03, S04, S09 und S10 werden als WorldStage-Szenenwechsel im Hauptscreen geführt.
- Tablet, Tagebuch und Einstellungen öffnen ihre vorhandenen App-Routen. Schlafzimmer-/Schichtaktionen öffnen den bestehenden Grow-Room. Die Entsorgungsaktion führt zum vorhandenen Harvest-Flow.
- `AppOrientationController.lockLandscapeFullscreen()` wird beim Start von `MyApp` aufgerufen. Die bestehende eBook-POV-Ausnahme bleibt über den Orientation-Controller erhalten.

## Bewusste Übergangsgrenzen

- Die Backpack- und GrowLink-HUD-Shortcuts öffnen derzeit den vorhandenen Grow-Room-Flow, da diese Funktionen dort bereits implementiert sind und noch keine eigenständigen WorldStage-Sheets als öffentliche App-API existieren.
- `canDisposeSurplus` bleibt deaktiviert. Die WorldStage darf die Entsorgungsinteraktion erst freigeben, wenn die rechtliche Überschussgrenze zuverlässig aus dem aktuellen Savezustand berechnet und getestet wird.
- S01/S02 bleiben bestehende Shop-Routen und werden nicht als neue Welt-Renderer dupliziert.
- Der Registry-Fallback verhindert einen Absturz bei fehlenden Runtime-Artworks; er ist kein Nachweis, dass S03/S04 bereits nach `game_assets/runtime/` synchronisiert wurden.

## Navigation und Tests

Der App-Navigationstest wurde auf den WorldStage-Hauptscreen umgestellt. Er prüft den WorldStage-Einstieg nach „Neues Spiel“, den Settings-Shortcut und die Rückkehr zum Menü über die Navigator-Pop-Navigation.

## Noch auszuführende Validierung

1. `dart format lib/app/my_app.dart test/app/my_app_navigation_test.dart`
2. `flutter analyze --no-fatal-infos`
3. `flutter test` (vollständige Suite)
4. Android-Debug-/Release-Build und Sichtprüfung im Querformat
5. Prüfung der Szenen-Sichtbarkeit mit vorhandenem Runtime-Manifest und den tatsächlich synchronisierten S03/S04-Dateien

**Wichtig:** Die Änderungen wurden direkt auf `main` committed. Da in dieser GitHub-Plugin-Umgebung keine Flutter-VM ausgeführt wird, werden Format, Analyze, Tests und APK-Build ausdrücklich nicht als bestanden ausgegeben.