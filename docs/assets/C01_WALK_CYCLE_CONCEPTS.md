# C01 Walkcycle – Konzeptbilder F01–F06

**Stand:** 17.12.2026  
**Status:** Konzeptserie erzeugt; nicht freigegeben und nicht in Runtime integriert  
**Referenzfigur:** `game_assets/runtime/sprites/characters/C01_character-male/c01_character-male_full_front.webp`  
**Produktionsvorgabe:** [C01 Walk-Cycle-Spezifikation](C01_WALK_CYCLE_SPEC.md)

## Generierte Konzeptbilder

Die sechs Konzepte wurden in zwei zusammengehörigen Generierungsläufen aus derselben C01-Frontreferenz erzeugt. Die Bilder dienen ausschließlich als Pose-/Bewegungsreferenz. Die Generatorausgabe ist nicht als engine-fertige Sprite-Animation zu behandeln.

| Frame | Pose | Konzeptbild |
|---|---|---|
| F01 | Linker Fuß vorne, rechter Arm vorne | [Konzept F01](https://nebulacafe.studio/api/image/cmxs484qv000xl208gga5p41i) |
| F02 | Linke Stütz-/Down-Pose | [Konzept F02](https://nebulacafe.studio/api/image/cmxs48bp0000zl208ysdnjej0) |
| F03 | Passing, rechtes Bein passiert | [Konzept F03](https://nebulacafe.studio/api/image/cmxs48ilx0011l2089p3w93vn) |
| F04 | Rechter Fuß vorne, linker Arm vorne | [Konzept F04](https://nebulacafe.studio/api/image/cmxs48pf20013l208aterhld9) |
| F05 | Rechte Stütz-/Down-Pose | [Konzept F05](https://nebulacafe.studio/api/image/cmxs49b4c0001l50892i1eqkg) |
| F06 | Passing, linkes Bein passiert | [Konzept F06](https://nebulacafe.studio/api/image/cmxs49idb0003l508722q1b2v) |

## Prüfstatus

Noch nicht nachgewiesen:

- einheitliche Pixelmaße und identischer Maßstab aller sechs Bilder;
- echte Transparenz ohne Hintergrund-/Halo-Artefakte;
- pixelstabile Boden- und Fußanker;
- identische C01-Identität, Kleidung, Silhouette und Linienführung über alle Frames;
- anatomisch plausibler Wechsel der Gliedmaßen und saubere Loop-Naht F06 → F01;
- Lesbarkeit in der tatsächlichen WorldStage-Skalierung.

## Nächster Produktionsschritt

1. Konzepte visuell gegeneinander prüfen und unpassende Posen verwerfen.
2. Freigegebene Posen als einheitliche 1000×1000-PNGs mit Alpha exportieren bzw. neu erzeugen.
3. Quellmaterial nach `game_assets/sprites/characters/C01_character-male/` übernehmen.
4. Transparenz, Bounds, Fußanker und Loop-Naht automatisiert prüfen und visuell abnehmen.
5. Erst nach QA Runtime-Kopien und Manifest-Einträge anlegen.

**Wichtig:** Es wurden bewusst keine Generator-URLs in das Runtime-Manifest eingetragen. Die sechs extern gespeicherten Konzeptbilder sind weder versionierte Projektdateien noch freigegebene Spiel-Assets.


## Rechte- und Quellenstatus (Audit 2026-12-18)

- Die oben verlinkten sechs Konzepte liegen ausschließlich unter externen NebulaCafe-URLs; sie sind nicht als versionierte Projektdateien vorhanden. Für die einzelnen Bilder ist in der Projekt-Lizenzdokumentation kein eigenständiger Rechte-/Lizenznachweis hinterlegt.
- Diese Konzeptserie ist daher **historisches Pose-Referenzmaterial בלבד**: nicht als Produktionsquelle, nicht als Pixel-/Bildvorlage für neue Frames und nicht für Runtime-Import verwenden.
- Die aktuelle MVP-Quellenrichtlinie verlangt Gemini für neue Bild-Assets und führt NebulaCafe / Game Asset Studio als abgekündigt. Die sechs Walkcycle-Frames müssen aus einer versionierten, rechtegeklärten C01-Referenz über den freigegebenen Projektweg neu erstellt werden.
- Der Full-Body-Referenzsprite ist im Runtime-Manifest als `user_supplied_reference` dokumentiert, aber `licenseVerified=false`. Vor einer kommerziellen Veröffentlichung der abgeleiteten Walkcycle-Frames ist die ausdrückliche Rechtebestätigung des Projektinhabers weiterhin erforderlich.
