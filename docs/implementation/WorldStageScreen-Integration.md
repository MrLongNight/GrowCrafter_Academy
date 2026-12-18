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
- S05 (Wohnstraße), S06 (Einkaufsstraße) und S08 (Stadtpark) sind mit 311 freigegebenen Runtime-WebPs synchronisiert: 76 / 72 / 163. `WorldSceneStages` setzt für diese Szenen Sky-Layer hinter die Cleanplates und wählt zeitabhängige Licht-FX mit Screen-Blend. S08 verwendet die kanonischen Sky-Assets aus `S06_stadtstrasse_02`.
- **Noch offen:** L2-Dynamik (NPCs/Fahrzeuge/Props), L3-Occlusion und szenenspezifische Hotspots sind noch nicht in die Laufzeitkomposition eingebunden. Die statischen Hintergründe sind damit nicht mit einer vollständigen Szenenintegration gleichzusetzen. Lizenzprüfung der importierten Szenenassets bleibt separat offen.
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

- Der zuletzt vollständig erfolgreiche Quality-Run bleibt **DEV · Quality Checks #820** auf Commit `564c253852e8164aeaf29f9cbfda64534c3a5523`.
- **DEV · Quality Checks #835** (Run `50233743991`) auf Commit `8ac62aae7fdb0545b4c8bdb07b3760b2211090be` ist fehlgeschlagen. Der Fehler trat in Schritt `Verify Dart formatting` auf: `test/game/walker_and_world_stage_test.dart` ist laut Formatter-Diff noch nicht vollständig formatiert. Analyze, Unit-/Widget-Tests, Coverage, Asset-Tests und Guardrails wurden danach übersprungen. Der betroffene Test gehört zum C01-/Character-Workstream und wird hier nicht eigenmächtig geändert.
- Aktueller Main-HEAD bei dieser Prüfung: `0c7aafa04aaa2dfb1fcf0f1132844060a8fac582` (S08-Stadtpark-Quellzuordnung). Für diesen HEAD wurde kein eigener Quality-Run gefunden. Ein APK-Build auf diesem aktuellen integrierten Stand ist ebenfalls nicht nachgewiesen.
- Zwischen dem grünen #820-Commit und dem aktuellen HEAD wurden 48 Dateien geändert. Unter den Dart-Dateien betreffen die Änderungen `lib/game/c01_character_sprite.dart`, `lib/game/walker_character.dart` und `test/game/walker_and_world_stage_test.dart`; die WorldStage-/S10-Runtime-Dateien wurden in diesem Vergleich nicht verändert. Neue C01-Renderer-Änderungen sind daher noch nicht durch ein vollständiges grünes Quality-Gate bestätigt.
- **Accessibility-Lücke bleibt offen:** `test/ui/a11y_audit_test.dart` prüft kompakte Ansichten und 1,3× Textskalierung, enthält aber `WorldStageScreen` nicht. Die 52×52-dp-HUD-Buttons sind im Code definiert; explizite Größen- und Semantics-Assertions für Map, Backpack, GrowLink und Settings fehlen. Folgeauftrag: WorldStageScreen isoliert bei 640×360/1,3× prüfen, Trefferflächen >=48×48 dp und zugängliche Labels verifizieren.
- Der Map-Shortcut öffnet weiterhin ein Bottom-Sheet. Die Ablösung durch den separaten Stadt-Navigationsscreen ist MAP-01 und bleibt beim zuständigen Workstream.
- Kein Smartphone-/visueller Geräte-Test wird angefordert, bevor Quality Checks und APK auf demselben geeigneten integrierten Commit nachgewiesen sind. TalkBack-/Geräteprüfung und reale Sichtprüfung von S03/S04 bleiben offen.

## Outdoor-Background-Integration S05/S06/S08 (18.12.2026)

- Runtime-Promotion erfolgt über `.github/workflows/assets-sync-approved-runtime.yml`; nur die drei explizit ausgewählten Szenen werden synchronisiert. Nicht ausgewählte Runtime-Bestände bleiben erhalten.
- Regressionstests für S05-Tageshimmel/Morgen-FX und S08-Wiederverwendung des S06-Abendhimmels liegen isoliert in `test/game/city_scene_backgrounds_test.dart`, damit der Renderer unabhängig vom C01-Charakter-Compiler getestet werden kann.
- Der vollständige Quality-Run `50370313827` kam bis Analyze und wurde dort durch den unabhängigen Fehler `lib/game/c01_rig_geometry.dart:82:61` (nullable `bone.parentId`) gestoppt. Das ist kein WORLD-03-Fehler; die nachfolgenden Test-/Coverage-Schritte wurden übersprungen.
- Der isolierte WORLD-03-Testlauf `50371875105` ist **grün**: Formatprüfung und beide City-Background-Widgettests (S05 sowie S08 mit wiederverwendetem S06-Himmel) bestanden. Der vollständige Quality-Gate-Lauf und ein APK-Build auf demselben aktuellen integrierten HEAD bleiben separate Nachweise.

## Präzisierung der S10-Integrationsabdeckung (18.12.2026)

- `test/core/legal/possession_policy_test.dart` prüft die reine Gewichtsaggregation, aktive Batch-Ausschlüsse, den Legacy-Fallback und die Entsorgungsregeln isoliert.
- `test/game/world_scene_stages_test.dart` prüft den S10-Hotspot über das injizierte Flag `canDisposeSurplus`; es prüft nicht, wie echte Save-Erntedaten dieses Flag erzeugen.
- `lib/app/my_app.dart` verbindet die Save-Daten korrekt über `storedDryWeightFromSaveRecords(game?.harvests ?? const []) > maximumResidencePossessionGrams` mit dem WorldStage-Hotspot. Die Aktion navigiert zum vorhandenen Harvest-Screen.
- **Bereits vorhandene UI-Abdeckung:** `test/ui/harvest/harvest_screen_test.dart` startet eine 55-g-Ernte, öffnet den Überschussdialog, bestätigt die Auswahl, prüft den aktualisierten GameState mit 50 g und schließt anschließend die Ernte erfolgreich ab. Diese Entsorgungs-/Save-State-Abdeckung muss nicht dupliziert werden.
- `test/app/my_app_navigation_test.dart` deckt derzeit weder die S10-Save-zu-Hotspot-Verknüpfung noch die Navigation vom S10-Hotspot zum HarvestScreen ab.
- **Konkrete fehlende Regression:** App-/WorldStage-Integrationstest mit echten Harvest-Records: genau 50 g (Hotspot nicht verfügbar), mehr als 50 g (Hotspot verfügbar), aktive Drying-/Curing-Batches allein (Hotspot bleibt gesperrt). Danach den S10-Hotspot auslösen und die Navigation zum bestehenden HarvestScreen nachweisen. Die bereits getestete Entsorgung im HarvestScreen wird dabei nicht erneut vollständig getestet.
- Die Implementierung der S10-Logik wird durch diesen Befund nicht als fehlerhaft eingestuft. Es handelt sich um fehlende End-to-End-Abdeckung der Save-zu-WorldStage-Verknüpfung. Änderungen an `lib/app/my_app.dart` bleiben AGY-G6 vorbehalten; ein Integrationstest soll möglichst über vorhandene öffentliche App-/State-Schnittstellen ergänzt werden.
