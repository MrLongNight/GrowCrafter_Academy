# S01 Growshop – datengetriebenes Szenenlayout

## Zweck und Quelle

`game_assets/scenes/S01_growshop/S01_growshop_layout.json` ist die
autoritative Positions- und Variationsbeschreibung der Growshop-Szene.
Die Layoutdatei ist JSON und beschreibt eine Referenzfläche von
1920 × 1080 Pixeln, Slot-Pools, Animationsclips, Bewegungsbahnen und
Licht-/Wetter-Presets.

Der Loader `SceneLayoutConfig.loadFromBundle(path)` parst diese Daten
null-sicher. Fehlt die Bundle-Datei oder kann sie nicht geladen werden,
liefert der Loader `SceneLayoutConfig.fallback`. Ein Layout-Fallback
ohne Slots aktiviert den bisherigen deterministischen Szenenaufbau.

## Auflösung der Asset-Referenzen

- `cell:<atlas>:r<row>_c<column>`: Die 1-basierte Frame-Nummer ist
  `row * columns + column + 1`. Die Atlas-Spalten stehen unter
  `atlas_columns` im Layout. Der resultierende Dateiname wird über
  `AssetRegistry.findSceneFile('S01_growshop', filename)` aufgelöst.
- `clip:<id>`: Clipdefinitionen liefern Atlas-ID, Zeile, Startspalte,
  Frame-Anzahl, FPS und Loop-Modus. Die Frames werden über
  `AssetRegistry.findAnimationFrames` geladen und auf den definierten
  Clipbereich begrenzt.
- Full-Layer- und FX-Dateien werden ebenfalls ausschließlich über die
  `AssetRegistry` aufgelöst. FX-Presets verwenden die definierte
  Ebene `l4_fx_light`, den Blend-Modus `screen` und ihre konfigurierte
  Deckkraft.

Die Runtime-Abstimmung wurde gegen den aktuellen freigegebenen
S01-Bestand geprüft: 300 Runtime-Einträge, davon L0 44, L1 1,
L2 225, L3 16 und L4 14. Die 298 Basis-Frames werden um die zwei
freigegebenen Terminal-Overlays `display_bezel` und `wall_terminal`
ergänzt. Alle Layout-Pool-Referenzen und Clipbereiche müssen in der
Runtime-Registry auflösbar bleiben. `door_states_bell` ist weiterhin
vom Runtime-Layout ausgeschlossen.

## Besuchsvariation und Platzierung

`DmiGrowshopScreen` lädt Layout und AssetRegistry und erzeugt bei
jedem neuen Szenenbesuch einen eigenen `variationSeed`. Derselbe Seed
wird an Stage und Foreground übergeben, damit die Auswahl innerhalb
eines Besuchs konsistent bleibt. Bei `variationSeed == null` oder
einem leeren Layout bleiben die bisherigen Default-Kompositionen und
Widget-Keys aktiv.

Die Slot-Auswahl respektiert `spawn_chance` und `pick_mode`.
Kunden-Slots dürfen nicht dieselbe Quelldatei gleichzeitig verwenden.
Die Platzierung übersetzt die 1920 × 1080-Koordinaten und den
`bottom_center`-Anker in die aktuelle 16:9-Viewportfläche.
Fahrzeug- und Passantenbahnen verwenden die gespeicherten
Start-/Endkoordinaten, Geschwindigkeit, Skalierung und
Spawn-Intervalle.

Das Demo-Zelt steuert den DWC-Bucket: Bei geschlossenem Zustand
(`tentDemoVariant == 1`) wird der DWC-Bucket aus dem Pool entfernt.
Der Foreground unterdrückt zugleich das Tent-L4-Licht. Im offenen
Zustand (`tentDemoVariant == 2`) kann der Bucket gemäß Slot-Chance
erscheinen und das passende Tent-Licht wird aktiviert.

## Vordergrund und Occlusion

`GrowshopSceneStage` rendert die Layer hinter und vor der Theke.
Die Cleanplate-Counter-Occlusion verdeckt weiterhin den Shopkeeper
hinter der Theke. `GrowshopSceneForeground` bleibt über dem
Walker-Charakter angeordnet und rendert Tür-/Sicherheitselemente sowie
L4-Licht-/Wettereffekte. Ein optionaler normierter `playerY`-Wert
aktiviert zusätzlich die Counter-Occlusion über dem Spieler, wenn
dessen Fußpunkt oberhalb der Theken-Fußlinie (`y < 0.925`) liegt.
Der Aufrufer muss diesen Wert bereitstellen; ohne Wert bleibt diese
zusätzliche Spieler-Occlusion deaktiviert.

Die Tür-, Terminal- und Seedshop-Hotspots sowie die
Terminal-Kaufansicht bleiben unverändert.

## Tests und Qualitätsnachweis

`test/game/growshop_scene_stage_test.dart` prüft den Runtime-Bestand
(300 Einträge / L3 16), die zwei Terminal-Overlays, Layout-Ladefallback,
Atlas-/Clip-/FX-Auflösung, Bewegungsbahnen, reproduzierbare und
seedabhängig unterschiedliche Raumvarianten, duplikatfreie Kunden
sowie das geschlossene Demo-Zelt ohne DWC-Bucket und Tent-Licht.

Der verbindliche Qualitätsnachweis besteht aus
`.github/workflows/dev-quality-checks.yml` und
`.github/workflows/dev-build-android-apk.yml` auf demselben Commit-SHA.
Workflow-Status und zugehörige Commit-SHAs werden nach Abschluss hier
und im zentralen MVP-Implementierungsplan dokumentiert.

## CI-Nachweis (21.12.2026)

Der aktuelle `main`-Stand ist `636e94d7f3b4eac20139860ce8796c1f7bec18e6`. Der GitHub-Quality-Workflow `50850522634` hat Dependency-Lockfile-Prüfung, Localization-Generierung, Dart-Formatierung und `flutter analyze --no-fatal-infos` erfolgreich abgeschlossen. Der Schritt `flutter test --coverage --reporter expanded` läuft zum Zeitpunkt dieses Dokumentations-Commits noch; ein vollständiger grüner Quality-Status ist deshalb noch nicht bestätigt.

Der Android-Release-Build `50850381066` wurde für Commit `fb80cf82e023c3eaff9a85f05c87c665523df6f9` erfolgreich abgeschlossen, einschließlich APK-Artefakt-Upload. Der App-Code dieses Commits entspricht dem aktuellen `main`; der nachfolgende Commit `636e94d` bereinigt nur einen versehentlich im Testfile verbliebenen Formatter-Log-Text. Visuelle Abnahme der Szene im laufenden Spiel bleibt separat erforderlich.
