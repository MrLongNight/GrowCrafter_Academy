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

## Produktionsbrief – MVP-Walkcycle als Full-Body-Frames (2026-12-18)

**Produktionsentscheidung:** Für den MVP werden sechs vollständige Frontansichten produziert. Die modulare Ergänzung des bestehenden 81er-Bestands ist dafür nicht erforderlich und wird nicht als Voraussetzung behandelt. Diese Entscheidung folgt der bevorzugten Produktionsvariante oben und vermeidet eine Animation auf Basis ungeklärter anatomischer Anschlüsse.

### Verbindliche Frame-Lieferung

| Datei-ID (QA-Kandidat) | Pose und sichtbare Aktion |
|---|---|
| `c01_walk_f01_front` | Linker Fuß klar vorne im Bodenkontakt, rechter Fuß hinten; rechter Arm vorne. |
| `c01_walk_f02_front` | Gewicht auf links, linkes Bein trägt; leichte natürliche Kompression, Arme passieren neutral. |
| `c01_walk_f03_front` | Rechtes Bein passiert das linke Standbein; linke Armbewegung schwingt nach vorne. |
| `c01_walk_f04_front` | Rechter Fuß klar vorne im Bodenkontakt, linker Fuß hinten; linker Arm vorne. |
| `c01_walk_f05_front` | Gewicht auf rechts, rechtes Bein trägt; leichte natürliche Kompression, Arme passieren neutral. |
| `c01_walk_f06_front` | Linkes Bein passiert das rechte Standbein; rechte Armbewegung schwingt nach vorne. |

### Konsistenz- und Exportvorgaben

- Jeder Frame zeigt dieselbe vollständige Figur in unveränderter Frontkamera, Kleidung, Frisur, Gesichtsidentität, Proportion und Zeichenstil der freigegebenen Referenz `character_c01_full_front_reference`.
- Pro Frame genau eine Pose; keine Kontaktbögen, Montage, Beschriftungen, Schatteneffekte oder Szenenhintergründe.
- Einheitliche logische Canvas 1000×1000 px, transparentes RGBA/Alpha, Figur proportional und vollständig innerhalb der Fläche. Identische Skalierung und horizontale Zentrierung.
- Die Fußkontaktlinie muss zwischen den Frames stabil bleiben. In F01/F04 ist der jeweils vordere Fuß klar belastet; in F02/F05 bleibt der Standfuß optisch verankert.
- Arme und Beine müssen anatomisch eindeutig alternieren. Keine zusätzliche Gliedmaßen, keine verschmolzenen Hände/Füße, keine wechselnden Kleidungsdetails, keine Spiegelung einzelner Körperteile.
- Kleine natürliche Schwerpunktbewegung ist zulässig; Kopfgröße, Rumpfbreite und Silhouette dürfen nicht driften.
- Bevorzugte Lieferung: verlustfreie PNG-Quellen mit Alpha und – falls verfügbar – editierbare Quelldatei. WebP wird erst im reproduzierbaren Export erzeugt.
- Vorläufige Ablage ausschließlich als QA-Material unter `game_assets/sprites/characters/C01_character-male/walkcycle_candidates/`; Dateinamen mit Frame-ID und Suffix `_QA`. Keine Runtime-Kopie und keine Änderung bestehender `*_OK`-Assets oder des Runtime-Manifests.

### Abnahmefolge

1. Alle sechs Kandidaten gegen die Full-Body-Referenz auf Identität, Maßstab, Canvas, Alpha und Bodenanker prüfen.
2. F01–F06 als Sequenz bei 8 FPS abspielen; besonders Kontaktwechsel F01→F04 und Loop F06→F01 prüfen.
3. Checkerboard- und tatsächliche WorldStage-Größenprüfung durchführen; Fußschlupf, Silhouettensprünge und Gliedmaßenfehler dokumentieren.
4. Erst nach menschlicher Sichtfreigabe Runtime-WebPs exportieren, Manifest-Metadaten ergänzen und Renderer-Integration beginnen.
5. Quality-CI und Android-Build müssen auf demselben Integrationsstand erfolgreich sein, bevor ein In-Game-Test angefragt wird.

**Abgrenzung:** Die sechs Full-Body-Frames sind der MVP-Pfad. Separate linke/rechte modulare Arme, Beine, ein Front-Schuhpaar und ein neutraler modularer Torso bleiben ein optionaler späterer Rig-Ausbau. Sie sind weder jetzt zu erzeugen noch aus vorhandenen generischen Teilen zu spiegeln. `rig_blueprint.json` bleibt bis zu einer eigenständigen, belegten Kalibrierung `renderReady=false`.
