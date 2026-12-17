# C01 – Walk-Cycle-Spezifikation (MVP A0)

**Stand:** 17.12.2026  
**Status:** Spezifikation freigegeben, Frame-Produktion und visuelle QA offen  
**Charakter:** `C01_character-male` / Save-ID `mvp_grower`  
**Referenz:** `game_assets/runtime/sprites/characters/C01_character-male/c01_character-male_full_front.webp`

**Konzeptserie:** [F01–F06 – generierte Walkcycle-Konzepte](C01_WALK_CYCLE_CONCEPTS.md). Die Bilder sind externe Konzeptreferenzen und nicht runtime-freigegeben.

## Ziel

Beim Tap-to-Walk muss C01 als tatsächlich gehende Figur erkennbar sein. Eine reine Positionsinterpolation oder Ganzkörperbewegung mit Bobbing/Neigung genügt nicht. Der MVP benötigt einen geschlossenen, alternierenden Arm-/Beinzyklus.

## Produktionsentscheidung

- **Bevorzugt:** 6 vollständige Frontansichten als zusammenhängender Walkcycle aus derselben C01-Referenz.
- **Zulässige Untergrenze:** 4 Frames, sofern Kontakt-, Passier- und Gegenkontaktpose klar lesbar und die Loop-Naht sauber sind.
- **Nicht verwenden:** freie Montage der 81 modularen Rig-Assets. Der Blueprint unter `game_assets/runtime/characters/C01_character-male/rig_blueprint.json` hat `renderReady=false`; Gelenke sind Schätzwerte und sämtliche per-Asset-Anker warten auf Alpha-Bounds-/Anatomie-Kalibrierung.
- Die vorhandene codebasierte Ganzkörper-Gehbewegung bleibt bis zur Frame-Freigabe als Fallback erhalten und darf nicht als vollständiger Walkcycle bezeichnet werden.

## Frame- und Bewegungsdefinition

| Frame | Pose | Beinaktion | Armaktion |
|---|---|---|---|
| F01 | Linker Kontakt | Linker Fuß vorne am Boden, rechter Fuß hinten | Rechter Arm vorne |
| F02 | Linke Stütz-/Down-Pose | Gewicht übernimmt links, Körper leicht komprimiert | Arme schwingen durch |
| F03 | Passing | Rechtes Bein passiert das linke Standbein | Linker Arm schwingt nach vorne |
| F04 | Rechter Kontakt | Rechter Fuß vorne am Boden, linker Fuß hinten | Linker Arm vorne |
| F05 | Rechte Stütz-/Down-Pose | Gewicht übernimmt rechts, Körper leicht komprimiert | Arme schwingen durch |
| F06 | Passing | Linkes Bein passiert das rechte Standbein | Rechter Arm schwingt nach vorne |

**Timing:** Zielwert 8 FPS, Loop über F01–F06. Die Sequenz muss mit der tatsächlichen Walker-Bewegung synchronisiert werden; beim Stillstand wird sofort auf den statischen/Idle-Sprite gewechselt.

## Bild- und Pivot-Vorgaben

- Alle Frames verwenden exakt dieselbe Canvas-Größe und denselben Maßstab wie die Referenz; bevorzugt 1000 × 1000 px.
- Transparenter Hintergrund, kein zusätzlicher Szenenhintergrund, keine Beschriftung, keine eingeblendeten Effekte.
- Kopf, Rumpf, Kleidung, Proportionen, Konturen und Farbgebung müssen der freigegebenen C01-Referenz entsprechen.
- Bodenlinie und Fußkontakt bleiben pixelstabil; der Fuß darf in Kontaktframes nicht sichtbar rutschen oder schweben.
- Der Charakter bleibt vollständig innerhalb der Canvas; keine abgeschnittenen Hände, Schuhe oder Haare.
- Gleiche Kameraposition und Frontperspektive in allen Frames. Keine Perspektivwechsel zwischen Frames.
- Arme und Beine müssen sichtbar alternieren. Ein bloßes Verschieben, Drehen oder Skalieren des gesamten Sprites ist keine gültige Frame-Pose.
- Links-/Rechts-Spiegelung darf nur für die Laufrichtung des vollständigen, symmetrisch geprüften Front-Sprites eingesetzt werden. Keine Einzelteile spiegeln, solange deren Symmetrie nicht bestätigt ist.

## Visuelle QA – harte Freigabekriterien

1. Kontaktframes F01/F04 zeigen klar entgegengesetzte vordere Beine und korrespondierende Armschwünge.
2. Passing-Frames F03/F06 zeigen einen plausiblen Beinwechsel ohne Durchdringen oder Beinvertauschung.
3. Der Kopf bleibt ruhig; der Schwerpunkt bewegt sich nur subtil. Keine sichtbare Größen-, Breiten- oder Silhouettendrift.
4. Die Bodenlinie bleibt stabil; keine Fußschlupfbewegung in Kontaktphasen.
5. Die Naht F06 → F01 ist ohne Sprung oder abrupten Positionswechsel geschlossen.
6. Bei der tatsächlichen WorldStage-Größe (ca. 44 % der Bühnenhöhe vor Tiefenskalierung) bleiben Beine und Armschwung eindeutig lesbar.
7. Reduced Motion und App-/Screen-Lifecycle müssen die Animation pausieren bzw. auf einen statischen Frame zurückfallen.
8. Der Walker-Test weist Start, Bewegung, Ende, Rückkehr zum Standbild und unveränderte Hotspot-Auslösung erst nach Ankunft nach.

## Integrations-Gate

1. Frame-Quellen in `game_assets/sprites/characters/C01_character-male/` ablegen und als QA-Material kennzeichnen.
2. Alle Frames auf Canvas, Alpha, Bodenanker, Frame-Reihenfolge und Loop-Naht prüfen.
3. Visuelle Freigabe erteilen; erst danach freigegebene Runtime-Kopien nach `game_assets/runtime/sprites/characters/C01_character-male/` übernehmen.
4. Runtime-Manifest um eindeutige Frame-IDs, Sequenzreihenfolge und Loop-Metadaten ergänzen. Status und Approval erst nach QA auf `approved` setzen.
5. Flutter-Renderer auf die freigegebene Sequenz umstellen; Fallback bis zur Abnahme erhalten.
6. Quality-CI und Android-APK-Build müssen grün sein. Abschließend Sichtprüfung auf einem realen Android-Gerät im Landscape.

**Nicht Teil dieses MVP-Schritts:** 3/4-, Seiten- oder Rückansicht, Charaktereditor, Outfit-Varianten und vollständiges universelles Skelett-Rig.
