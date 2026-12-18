# WorldStageScreen – Hauptscreen-Integration

**Task:** AGY-G6 (Teile 2–4)  
**Stand:** 18.12.2026  
**Status:** Szenen-Layer und City-Map-Bundle-Zuordnung korrigiert; CI/APK-Nachweis für den aktuellen Fix ausstehend

## Ziel

Die `WorldStageScreen` ist die Dashboard-Hauptansicht nach Menü/Onboarding. Die begehbare Welt bleibt im 16:9-Querformat; die schriftliche eBook-POV-Ausnahme wird weiterhin über den bestehenden Orientation-Controller behandelt.

## Hauptscreen und Szenen

- `MyApp` baut die Dashboard-Route als `WorldStageScreen`.
- `AssetRegistry.loadFromBundle()` lädt das freigegebene Runtime-Manifest; der vorhandene leere Registry-Fallback verhindert einen Absturz bei fehlenden Runtime-Artworks.
- Der Startzustand ist `S03_wohnzimmer`; die Bedroom-/Grow-Zelt-Tür führt in den vorhandenen interaktiven Grow-Room für S04.
- S01 und S02 verwenden die bestehenden Shop-Routen. S09 und S10 werden als WorldStage-Szenen geführt, bleiben auf der City Map bis zum Runtime-Art-Import gesperrt.
- S05 (Wohnstraße), S06 (Einkaufsstraße) und S08 (Stadtpark) sind mit freigegebenen Runtime-WebPs synchronisiert: 76 / 72 / 163. `WorldSceneStages` setzt für diese Szenen Sky-Layer hinter die Cleanplates und wählt zeitabhängige Licht-FX mit Screen-Blend. S08 verwendet die kanonischen Sky-Assets aus `S06_stadtstrasse_02`.
- **Rolle von S05/S06:** Die vorhandenen Wohnstraßen-/Einkaufsstraßen-Artworks sind keine eigenständigen Spielorte. Sie sind ausschließlich für kurze Ortswechsel-Übergänge vorgesehen: Der Charakter läuft einmal kurz durch das Bild, anschließend wird der angeforderte Zielort geladen. Die Übergangssteuerung (Zielort übergeben, kurze Sequenz abspielen, Zielszene laden) ist noch nicht als vollständiger Runtime-Flow nachgewiesen und bleibt ein eigener Implementierungsschritt. Es gibt keine freie Erkundung, Hotspots oder City-Map-Auswahl für S05/S06.
- **L2/L3 teilweise integriert:** S05 zeigt ein geparktes Fahrzeug, Jogger, Kinderwagen-Passant, zwei Tauben-Gruppen und den Comedy-Bin-Dog-Loop sowie einen fahrenden Kombi und eine fahrende Radfahrerin; S06 Café-Mobiliar, Shopper- und Business-Passant-Loops, einen fahrenden Stadtbus und einen fahrenden Fahrradkurier; S08 Treffpunkt-Mobiliar sowie Patrol-Officer-, Alex-Idle-, Dogwalker- und Birdwatcher-Loops sowie vier dezente Park-Ambient-Loops für Blätter/Motten und weitere Parkbewegung. Die L2-Loops verwenden sortierte Runtime-Frames und die FPS-Angabe aus dem Manifest. Die vier Fahrzeug-Loops durchqueren S05/S06 in getrennten, kontinuierlich wiederholten X-Pfaden; Fußgänger- und Park-Loops bleiben bis zur Pfad-/Gameplay-Kopplung ortsfest. Pro Szene werden die drei freigegebenen L3-Vordergrundobjekte mit ihren Center-Ankern über dem Spieler gerendert. Für S05/S06 ist nun ein expliziter Regenzustand verfügbar: passende Regen-Skyplates plus szenenspezifische L4-Regenoverlays, die nach Spieler und L3-Vordergrund liegen; S08 bleibt mangels freigegebener Regen-FX unverändert. Weitere Props, Wetterzustände wie Schnee, szenenspezifische Interaktions-Hotspots und Gameplay-Kopplung bleiben offen. Lizenzprüfung der importierten Szenenassets bleibt separat offen.
- S03/S04 sind im Runtime-Manifest mit 294 bzw. 89 freigegebenen Einträgen enthalten. Die 383 Manifest-Pfade wurden zuvor gegen den Git-Tree geprüft; `pubspec.yaml` listet alle vorhandenen Szenen-Layer-Verzeichnisse explizit; ein Regressionstest vergleicht die freigegebenen Manifest-Pfade mit dem Flutter-Asset-Bundle. Das ist ein Runtime-Pfadnachweis, keine Geräte-Sichtprüfung.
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
- `test/game/city_scene_backgrounds_test.dart`: S05-/S08-Sky-Komposition und zeitabhängige Licht-FX.
- `test/game/world_scene_layer_composition_test.dart`: L2-Props/Animations-Loops für S05/S06/S08 einschließlich zusätzlicher Passanten-/Tier-/Ambient-Loops (S05 inklusive zweiter Taubengruppe und Comedy-Bin-Dog; S08 inklusive vier Park-Ambient-Loops), vier Fahrzeugpfade mit Bewegungsassertion, L3-Vordergrundobjekte und Z-Order über dem Walker.
- `test/core/legal/possession_policy_test.dart`: 50-g-Grenze, aktive Batch-Ausschlüsse, Legacy-Fallback und Entsorgungsregeln.
- `test/app/my_app_navigation_test.dart`: Backpack- und GrowLink-Direktnavigation.
- `test/ui/game/grow_room_screen_test.dart`: Pflanzen-/Geräteinteraktionen und Grow-Room-UI.
- `test/ui/a11y_audit_test.dart`: kompakte 640×360-Ansichten, 1,3× Textskalierung, Kontrast- und Trefferflächen-Audit.

## Aktueller Validierungsstand

- Main-HEAD bei der Aktualisierung: `9a3700a914e15547c044765cb8a3a7a6df593cf6`.
- WORLD-03 fokussierte Tests liefen auf Commit `6538bc5a5c60601feeb1c057c89ccf754ec4ffee` in Run `50376178603` **grün** (Formatprüfung und L2/L3-Widgettests). Commit `4e3356268b718da9f2500d104997dc8152601087` enthält danach nur noch eine Analyzer-Korrektur in der Dateinamensinterpolation; der erneute fokussierte Lauf `50376391834` ist angestoßen.
- **DEV · Quality Checks** Run `50375564089` bestand Formatierung, scheiterte aber in Analyze: 642 Info-Diagnosen und eine vorhandene Warnung, keine Analyzer-Errors. Unit-/Widget-Tests, Coverage, Asset-Tests und Guardrails wurden dadurch übersprungen. Die WorldScene-eigenen Hinweise wurden bereinigt; der aktuelle Quality-Lauf `50376391869` ist noch in Arbeit. Der repo-weite Analyzer-Bestand bleibt ein separates Integrationshindernis.
- **APK:** Ein vorheriger Buildversuch wurde durch HTTP 429 von Maven Central beim Laden der Kotlin-Gradle-Artefakte blockiert und durch neuere Commits abgebrochen. Ein neuer APK-Lauf für den aktuellen HEAD ist unter `50376391804` angestoßen; ein erfolgreicher APK-Nachweis liegt noch nicht vor.
- **Accessibility-Lücke bleibt offen:** `test/ui/a11y_audit_test.dart` prüft kompakte Ansichten und 1,3× Textskalierung, enthält aber `WorldStageScreen` nicht. Explizite Größen- und Semantics-Assertions für Map, Backpack, GrowLink und Settings fehlen. Folgeauftrag: WorldStageScreen isoliert bei 640×360/1,3× prüfen, Trefferflächen >=48×48 dp und zugängliche Labels verifizieren.
- Der Map-Shortcut öffnet weiterhin ein Bottom-Sheet. Die Ablösung durch den separaten Stadt-Navigationsscreen ist MAP-01 und bleibt beim zuständigen Workstream.
- Die `CityMapScreen` ist die primäre Startseite und der zentrale Navigations-Hub; der City-Map-Shortcut im World-HUD öffnet sie zusätzlich als Rücksprungziel. S05 (Wohnstraße) und S06 (Einkaufsstraße) sind ausschließlich kurze Übergangssequenzen beim Ortswechsel, keine auswählbaren Orte. S08 ist ein eigener Spielort; S07/S09/S10 bleiben bis zur passenden Freigabe gesperrt.
- Kein Smartphone-/visueller Geräte-Test wird angefordert, bevor Quality Checks und APK auf demselben geeigneten integrierten Commit nachgewiesen sind. TalkBack-/Geräteprüfung und reale Sichtprüfung von S03/S04 bleiben offen.

## Outdoor-Background- und L2/L3-Integration S05/S06/S08 (18.12.2026)

- Runtime-Promotion erfolgt über `.github/workflows/assets-sync-approved-runtime.yml`; nur die drei explizit ausgewählten Szenen werden synchronisiert. Nicht ausgewählte Runtime-Bestände bleiben erhalten. Im Runtime-Manifest liegen 311 freigegebene Dateien: 279 L2, 9 L3 sowie Sky-/Base-/FX-Dateien.
- `WorldSceneStages` komponiert Sky hinter Cleanplate, danach ausgewählte L2-Props und framebasierte Loops, anschließend die zeitabhängigen L4-Licht-FX mit Screen-Blend.
- `WorldSceneForeground` rendert die drei freigegebenen L3-Objekte je Outdoor-Szene anhand der Center-Anker aus den Asset-Metadaten. `WorldStageScreen` übergibt die Ebene an `WalkerCharacter`; sie wird nach dem Spieler gezeichnet und bleibt durch `IgnorePointer` für Tap-Hotspots durchlässig. Das Regenoverlay liegt als letzter Foreground-Layer über L3 und Spieler, damit Regen nicht hinter der Spielfigur verschwindet.
- Die Animations-Loops nutzen die sortierten Frame-Dateien und FPS-Werte aus dem Runtime-Manifest. Sie wechseln derzeit nur die Frames und bewegen sich noch nicht entlang von Lauf-/Fahrpfaden.
- Isolierte Tests in `test/game/city_scene_backgrounds_test.dart` und `test/game/world_scene_layer_composition_test.dart` decken die Sky-/FX-Komposition, ausgewählte L2-Sprites/Loops, L3-Objekte und die Vordergrund-Z-Order ab.

## Präzisierung der S10-Integrationsabdeckung (18.12.2026)

- `test/core/legal/possession_policy_test.dart` prüft die reine Gewichtsaggregation, aktive Batch-Ausschlüsse, den Legacy-Fallback und die Entsorgungsregeln isoliert.
- `test/game/world_scene_stages_test.dart` prüft den S10-Hotspot über das injizierte Flag `canDisposeSurplus`; es prüft nicht, wie echte Save-Erntedaten dieses Flag erzeugen.
- `lib/app/my_app.dart` verbindet die Save-Daten korrekt über `storedDryWeightFromSaveRecords(game?.harvests ?? const []) > maximumResidencePossessionGrams` mit dem WorldStage-Hotspot. Die Aktion navigiert zum vorhandenen Harvest-Screen.
- **Bereits vorhandene UI-Abdeckung:** `test/ui/harvest/harvest_screen_test.dart` startet eine 55-g-Ernte, öffnet den Überschussdialog, bestätigt die Auswahl, prüft den aktualisierten GameState mit 50 g und schließt anschließend die Ernte erfolgreich ab. Diese Entsorgungs-/Save-State-Abdeckung muss nicht dupliziert werden.
- `test/app/my_app_navigation_test.dart` deckt derzeit weder die S10-Save-zu-Hotspot-Verknüpfung noch die Navigation vom S10-Hotspot zum HarvestScreen ab.
- **Konkrete fehlende Regression:** App-/WorldStage-Integrationstest mit echten Harvest-Records: genau 50 g (Hotspot nicht verfügbar), mehr als 50 g (Hotspot verfügbar), aktive Drying-/Curing-Batches allein (Hotspot bleibt gesperrt). Danach den S10-Hotspot auslösen und die Navigation zum bestehenden HarvestScreen nachweisen. Die bereits getestete Entsorgung im HarvestScreen wird dabei nicht erneut vollständig getestet.
- Die Implementierung der S10-Logik wird durch diesen Befund nicht als fehlerhaft eingestuft. Es handelt sich um fehlende End-to-End-Abdeckung der Save-zu-WorldStage-Verknüpfung. Änderungen an `lib/app/my_app.dart` bleiben AGY-G6 vorbehalten; ein Integrationstest soll möglichst über vorhandene öffentliche App-/State-Schnittstellen ergänzt werden.


## Fahrzeugbewegungen S05/S06 (18.12.2026)

- S05 bindet die vier freigegebenen Frames von `vehicle_kombi_blue` und `vehicle_bike_commuter` ein.
- S06 bindet die vier freigegebenen Frames von `vehicle_citybus` und `vehicle_bikecourier` ein.
- Frame-Animation und X-Bewegung verwenden getrennte Controller: Die Frame-Rate folgt dem Runtime-Manifest (Fallback 7–8 FPS), die Fahrtdauer ist pro Fahrzeug konfiguriert. Fahrzeuge starten außerhalb der linken Stage-Kante und verlassen sie rechts; der Scene-Clip blendet Ein-/Ausfahrt sauber ab.
- Die Assets sind im Runtime-Manifest mit Status `approved`, `bottom_center`-Anker und den erwarteten vier Frames vorhanden. Für S06 ist im Manifest keine FPS hinterlegt; dort greift der explizite 8-FPS-Fallback.
- Der Regressionstest prüft die Präsenz aller vier Fahrzeuge und dass der X-Offset eines Fahrzeugs nach verstrichener Simulationszeit zunimmt. Die Pfade sind vorerst kontinuierliche Ambient-Fahrten, noch nicht an Straßenverkehrsregeln, Walker-Kollisionen oder Audio gekoppelt.
