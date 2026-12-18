# WorldStageScreen – Hauptscreen-Integration

**Task:** AGY-G6 (Teile 2–4)  
**Stand:** 18.12.2026  
**Status:** Implementierung vorhanden; Gesamt-CI/APK für den aktuellen HEAD noch nicht nachgewiesen

## Ziel

Die `WorldStageScreen` ist die Dashboard-Hauptansicht nach Menü/Onboarding. Die begehbare Welt bleibt im 16:9-Querformat; die schriftliche eBook-POV-Ausnahme wird weiterhin über den bestehenden Orientation-Controller behandelt.

## Hauptscreen und Szenen

- `MyApp` baut die Dashboard-Route als `WorldStageScreen`.
- `AssetRegistry.loadFromBundle()` lädt das freigegebene Runtime-Manifest; der vorhandene leere Registry-Fallback verhindert einen Absturz bei fehlenden Runtime-Artworks.
- Der Startzustand ist `S03_wohnzimmer`; die Bedroom-/Grow-Zelt-Tür führt in den vorhandenen interaktiven Grow-Room für S04.
- S01 und S02 verwenden die bestehenden Shop-Routen. S09 und S10 werden als WorldStage-Szenen geführt.
- S03/S04 sind im Runtime-Manifest mit 294 bzw. 89 freigegebenen Einträgen enthalten. Die 383 Manifest-Pfade wurden zuvor gegen den Git-Tree geprüft; `pubspec.yaml` bindet `game_assets/runtime/scenes/` rekursiv ein. Das ist ein Runtime-Pfadnachweis, keine Geräte-Sichtprüfung.
- Der HUD zeigt Ort, Coins, Simulationszeit/Speed sowie Karten-, Backpack-, GrowLink- und Settings-Shortcuts; Live-Pflanzenwerte werden nicht ohne unterstützte Hardware angezeigt.
- Tap-to-Walk-Hotspots rufen ihre Aktion nach Ankunft auf. Die Walker-Engine begrenzt Laufziele auf die begehbare Bodenfläche.

## GrowLink und Smart Monitor

- Der HUD-Shortcut öffnet die bestehende Grow-Room-Route und öffnet dort einmalig das vorhandene `GrowLinkPhoneSheet`.
- Fähigkeiten werden aus `smart_monitor_capabilities.json` und der installierten Ausrüstung abgeleitet. Remote-Messwerte werden nur für unterstützte Kanäle angezeigt.
- Alarmkonfigurationen werden im bestehenden `GameState.smartMonitor` gespeichert. Smart-Alerts bleiben bis zum expliziten Opt-in deaktiviert.
- Manuelle Zeltkontroll-Erinnerungen verwenden eine eigene Notification-ID; gespeicherte Einstellungen werden beim Laden/Import wiederhergestellt.

## Backpack und Inventar

- Der HUD-Shortcut öffnet direkt den Inventar-Tab des bestehenden `DmiGrowshopScreen`.
- Es wird das große Growshop-Datenmodell samt Equipment-Mapping wiederverwendet; Seed-Namen werden zusätzlich über den bestehenden Seedshop-Katalog aufgelöst.
- Kauf, Ausrüstung und Mengen bleiben an das vorhandene Inventar und den bestehenden Save gebunden. Es wurde kein zweites Inventar und kein Save-Schema ergänzt.
- Direkter Drag-and-drop-Transfer vom Backpack in Zelt-Slots ist weiterhin nicht implementiert; vorhandene Installations-/Pflanzabläufe bleiben nutzbar.

## S10-Entsorgungslogik

- `storedDryWeightFromSaveRecords` summiert nur Harvest-Einträge mit Status `stored` oder `completed`; `storedWeightGrams` wird bevorzugt, `dryWeightGrams` bleibt Legacy-Fallback.
- Laufende Trocknungs- und Curing-Batches werden ausgeschlossen.
- Der S10-Hotspot wird nur aktiviert, wenn die gespeicherte Gesamtmenge **größer als 50 g** ist. Genau 50 g lösen den Hotspot nicht aus.
- Die Aktion führt in den vorhandenen `HarvestScreen`-Entsorgungsdialog. Die zentrale Besitz-/Entsorgungslogik wird wiederverwendet; keine Save-Schema-Änderung.

## Vorhandene Regressionstests

- `test/app/orientation_controller_test.dart`: Landscape-/Fullscreen-Lock sowie eBook-Portrait-Ausnahme und Rückkehr.
- `test/game/walker_and_world_stage_test.dart`: Tap-to-Walk, verzögerte Hotspot-Aktion, Schritte und Reduced Motion.
- `test/game/world_scene_stages_test.dart`: WorldStage-HUD, fehlende Live-Werte, S10-Hotspot und Artwork-Fallback.
- `test/core/legal/possession_policy_test.dart`: 50-g-Grenze, aktive Batch-Ausschlüsse, Legacy-Fallback und Entsorgungsregeln.
- `test/app/my_app_navigation_test.dart`: Backpack- und GrowLink-Direktnavigation.
- `test/ui/game/grow_room_screen_test.dart`: Pflanzen-/Geräteinteraktionen und Grow-Room-UI.
- `test/ui/a11y_audit_test.dart`: kompakte 640×360-Ansichten, 1,3× Textskalierung, Kontrast- und Trefferflächen-Audit.

## Aktueller Validierungsstand

- Die genannten Regressionstests sind im Repository vorhanden. Der frühere Quality-Run #816 schlug beim AUDIO-Test `emits tentZip, waterSplash and fanSwitch audio cues` fehl; Commit `564c253` korrigierte die Testsequenz, indem das Zelt vor der Lampenzonen-Auswahl erneut geöffnet wird.
- [DEV · Quality Checks #820](https://github.com/MrLongNight/GrowCrafter_Academy/actions/runs/50208958824) auf Commit `564c253852e8164aeaf29f9cbfda64534c3a5523` ist vollständig erfolgreich: Formatierung, Analyse, Unit-/Widget-Tests, Core-Coverage, Asset-Tool-Tests und Guardrails bestanden.
- Der aktuell geprüfte Main-HEAD ist `728bf35e8902f84dff0104aa126181d802d2c65e`. Die drei Commits nach #820 ändern nur Audio-Import-Workflow und Dokumentation, keine Dart-Produktions- oder Testdateien. Ein Quality-Run exakt auf diesem HEAD ist daher nicht vorhanden; ein APK-Nachweis auf diesem HEAD bleibt ebenfalls offen.
- **Zusätzliche Accessibility-Lücke:** `test/ui/a11y_audit_test.dart` prüft kompakte Ansichten und 1,3× Textskalierung, enthält aber `WorldStageScreen` nicht. Die 52×52-dp-HUD-Buttons sind im Code definiert; explizite Größen- und Semantics-Assertions für Map, Backpack, GrowLink und Settings fehlen. Folgeauftrag: WorldStageScreen isoliert bei 640×360/1,3× prüfen, Trefferflächen >=48×48 dp und zugängliche Labels verifizieren.
- Der Map-Shortcut öffnet weiterhin ein Bottom-Sheet. Die Ablösung durch den separaten Stadt-Navigationsscreen ist MAP-01 und bleibt beim zuständigen Workstream.
- Kein Smartphone-/visueller Geräte-Test wird angefordert, bevor Quality Checks und APK auf demselben geeigneten integrierten Commit nachgewiesen sind. TalkBack-/Geräteprüfung und reale Sichtprüfung von S03/S04 bleiben offen.
