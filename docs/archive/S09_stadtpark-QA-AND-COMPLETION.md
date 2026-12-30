> ARCHIVIERT – abgelöst durch docs/assets/ASSET_SPEC.md und game_assets/README.md

# Stadtpark – Szenenabschluss / QA-Arbeitsblatt

Stand: 12.12.2026  
Status: **NICHT ABGENOMMEN – Szene bleibt in Bearbeitung.**  
Arbeitsregel: Erst Stadtpark vollständig abschließen, danach eine andere Szene beginnen. In diesem Arbeitsschritt werden **keine Personen, Charaktere oder Gegenstände** generiert.

## Tatsächlicher Bestand in main

### Basis-Hintergründe
Pfad: `game_assets/runtime/backgrounds/scenes/S09_stadtpark/`
- `park_bg_01.png`
- `park_bg_02.png`
- `park_bg_03.png`

Die drei Dateien sind vorhanden. Drei Varianten sind jedoch nicht automatisch drei aufeinander abgestimmte Animationsframes. Vor einer Verwendung als Loop müssen unveränderte Bildbereiche, Kamerastandpunkt, Perspektive, Horizont, Baum-/Wegkanten und Lichtführung verglichen werden. Bis dahin als alternative Hintergrund-Kandidaten behandeln, nicht als nahtlose Animation.

### Vorhandene szenenbezogene Overlays
Pfad: `game_assets/runtime/animations/scenes/S09_stadtpark/`
- Vogel: `bird_flight_01.png` bis `bird_flight_04.png`
- Schmetterling: `butterfly_wing_01.png` bis `butterfly_wing_04.png`
- `cloud_ambient_overlay.png`
- `leaves_ambient_overlay.png`
- `windblown_leaves_overlay.png`

Diese 11 Overlay-Dateien sind im Repository vorhanden. Die Importdokumentation beschreibt randverbundenes Magenta-Keying; tatsächliche Kanten-/Haloprüfung und visuelle Freigabe sind damit nicht automatisch erledigt. Keine der Dateien darf ohne Prüfung als final/approved gelten.

## Noch offene Arbeit – ausschließlich Stadtpark

1. **Quellen und Referenzen sichten:** Die vorhandenen Referenzbilder sowie die 3 Park-Hintergründe nebeneinander prüfen. Stil, Liniengewicht, Farbpalette, Kamerahöhe, Blickrichtung und Maßstab dokumentieren. Keine neuen Assets erzeugen, bevor diese Sichtung abgeschlossen ist.
2. **Basisbild auswählen:** Einen Haupt-Hintergrund bestimmen. Falls alle drei Kandidaten unpassend oder inkonsistent sind, nur den Stadtpark-Hintergrund neu erstellen – ohne Personen oder Gegenstände.
3. **Basis-Loop festlegen:** Prüfen, ob ein kurzer Loop wirklich nötig ist. Bevorzugt: statischer Haupt-Hintergrund plus wenige separat bewegte Umgebungsbereiche. Falls eine Loop-Sequenz erforderlich ist, nur die tatsächlich bewegten Bildbereiche variieren; unbewegte Geometrie muss pixelstabil bleiben.
4. **Overlay-Frames prüfen:** Vogel- und Schmetterlingsframes auf identische Canvas-Größe, stabile Silhouette/Ankerposition, korrekte Frame-Reihenfolge, Magenta-Reste, Alpha-Halos und saubere Transparenz untersuchen.
5. **Ambient-Effekte prüfen:** Wolken, Blätter und Windblätter darauf prüfen, ob sie als Overlay sinnvoll isoliert sind oder ob Hintergrund-/Szenereste enthalten sind. Nicht passende Dateien verwerfen statt Fehler mit aggressiverem Keying zu kaschieren.
6. **Fehlende reine Umgebungsbewegung bestimmen:** Nur wenn die Prüfung eine echte Lücke belegt, zusätzliche Hintergrundbewegung/Partikeleffekte für den Stadtpark planen. Keine Figuren und keine Gegenstände.
7. **Technische QA:** PNG-Decodierung, Pixelmaße, Dateigröße, Alpha-Kanal, Transparenzanteil, SHA-256 und Kontaktbogen dokumentieren. Hintergrundbilder bleiben opak.
8. **Abnahme:** Stadtpark erst dann als abgeschlossen markieren, wenn Haupt-Hintergrund, alle tatsächlich benötigten Sequenzen und Overlays geprüft sind und der Manifeststatus bewusst gesetzt wurde.

## Wichtige Korrektur zum Importstatus

Der zentrale Asset-Audit dokumentiert 23 Hintergründe und 15 Overlays als importiert. Das aktuelle `game_assets/runtime/scene-import-report.json` enthält dagegen nur einen einzelnen Eintrag (`bedroom_base_candidate_02`) aus einem anderen Szenenpfad. Dieser Bericht ist daher **kein vollständiger Nachweis** für den 38-Dateien-Import und muss bei der nächsten QA-Runde aus dem tatsächlichen Git-Tree/Manifest neu aufgebaut werden. Nicht behaupten, der aktuelle Report belege alle 38 Assets.

## Abnahmekriterien

- [ ] Haupt-Hintergrund ausgewählt und mit Referenzstil abgeglichen
- [ ] Drei Hintergrundkandidaten bewertet; nicht verwendete Kandidaten als draft/archiviert gekennzeichnet
- [ ] Loop-Kontinuität belegt oder bewusst auf statischen Hintergrund verzichtet
- [ ] Vogel-Frames visuell geprüft und Alpha-Kanten sauber
- [ ] Schmetterlings-Frames visuell geprüft und Alpha-Kanten sauber
- [ ] Wolken-/Blätter-Overlays geprüft
- [ ] Fehlende Umgebungsanimationen identifiziert oder begründet nicht erforderlich
- [ ] Kontaktbogen und technischer QA-Bericht erstellt
- [ ] Manifeststatus und Dateipfade konsistent
- [ ] Szene ausdrücklich abgenommen

**Bis alle Kriterien erfüllt sind, bleibt die Stadtpark-Szene draft und die Arbeit wechselt nicht zur nächsten Szene.**


## Produktionsumfang – verbindliche Stadtpark-Arbeitsliste (Repository-Abgleich 12.12.2026)

### Verifizierter Bestand (Git-Tree + Manifest)

| Gruppe | IDs / Dateien | Status |
|---|---|---|
| Hintergrundkandidaten | `park_bg_01.png`, `park_bg_02.png`, `park_bg_03.png` | 3 Dateien im Git-Tree, Manifest `draft`; jeweils 1344×768 laut Manifestnotiz |
| Vogel-Frames | `bird_flight_01.png` bis `bird_flight_04.png` | 4 Dateien im Git-Tree, Manifest `draft` |
| Schmetterlings-Frames | `butterfly_wing_01.png` bis `butterfly_wing_04.png` | 4 Dateien im Git-Tree, Manifest `draft` |
| Wolken-Ambience | `cloud_ambient_overlay.png` | 1 Datei im Git-Tree, Manifest `draft` |
| Blätter-Ambience | `leaves_ambient_overlay.png` | 1 Datei im Git-Tree, Manifest `draft` |
| Windbewegte Blätter | `windblown_leaves_overlay.png` | 1 Datei im Git-Tree, Manifest `draft` |

Für alle 14 Einträge existieren laut Git-Tree sowohl Quelldatei unter `game_assets/runtime/source/scenes/` als auch verarbeitete Ausgabe unter den jeweiligen Stadtpark-Pfaden. Die Manifestfelder lauten `transferStatus: in_repo`, `status: draft` und `licenseVerified: false`. Das belegt das Vorhandensein, nicht die visuelle Qualität oder Abnahme.

### Technische Vorgaben aus der Asset-Bibel

- Referenz-Canvas für Szenenhintergründe: **1920×1080, 16:9**.
- Die drei vorhandenen Parkhintergründe sind laut Manifestnotiz **1344×768 (7:4)**. Sie erfüllen damit das dokumentierte Ziel-Seitenverhältnis nicht exakt; keine Verzerrung beim Anpassen. Bildinhalt und sichere Beschnittzonen müssen geprüft werden.
- Stil: 2D-Comic/Cartoon, saubere dunkelbraune Konturen mittlerer Stärke, flächige Cel-Shading-Farben mit einer weichen Schattenstufe, Licht von links oben, leicht entsättigte Grüntöne, keine Fotorealistik, keine Schrift/Logos/Wasserzeichen.
- Hintergründe bleiben opak. Overlays benötigen sauberes Alpha ohne Magenta-Ränder oder eingebrannte Key-Farbe.
- Technische Verarbeitung und visuelle Freigabe sind getrennte Schritte. `_final` oder erfolgreiche PNG-Decodierung sind keine Freigabe.

### Reihenfolge der vollständigen Fertigstellung

1. **Alle drei Hintergrundkandidaten visuell vergleichen:** Motiv, Parklesbarkeit, Blickführung, Perspektive/Kamerahöhe, Horizont, Weg-/Rasen-/Baumkanten, Licht, Liniengewicht, Farbpalette und freie Spielfläche. Kontaktbogen mit identischer Skalierung erstellen.
2. **Haupt-Hintergrund festlegen:** genau einen Kandidaten auswählen oder dokumentiert verwerfen. Falls keiner passt, nur den Stadtpark-Hintergrund neu erstellen; keine Personen, Charaktere oder Gegenstände ergänzen. Ausgabe auf 1920×1080 bzw. sauberem 16:9-Layout, ohne perspektivische Verzerrung.
3. **Hintergrundbewegung festlegen:** die unbewegte Geometrie muss stabil bleiben. Eine Animation darf nur tatsächlich bewegte Umgebungsbereiche verändern. Drei unabhängig generierte Ansichten nicht als Loop deklarieren. Wenn keine saubere Bildsequenz möglich ist, statischen Hintergrund verwenden und Bewegung als getrennte, kontrollierbare Ambient-Layer führen.
4. **Vogel-Set prüfen:** vier Frames auf identische Canvas-Größe, konsistente Silhouette/Größe, Flugrichtung, nachvollziehbare Reihenfolge, gleichmäßige Bewegung, transparente Außenbereiche und saubere Kanten prüfen. Nur als zusammenhängenden Loop verwenden, wenn die Übergänge funktionieren.
5. **Schmetterlings-Set prüfen:** vier Frames auf identische Canvas-Größe, stabilen Körper-/Flügelanker, korrekte Flügelbewegung, konsistente Silhouette und Loop-Übergang prüfen. Ein Flügelschlag-Loop ist keine Flugbahn; Bewegung über die Szene muss separat gesteuert werden.
6. **Wolken-Layer prüfen:** Alpha, saubere Isolation und Bildränder kontrollieren. Langsame horizontale Bewegung nur dann einsetzen, wenn das Motiv dafür geeignet ist; keine sichtbare harte Kante am Loop-Ende.
7. **Blätter-Layer prüfen:** Inhalt und Alpha kontrollieren. Falls es ein statischer Blatt-/Laub-Layer ist, nur mit dezenter Positions-/Parallaxbewegung nutzen, sofern dadurch keine ausgeschnittenen Ränder sichtbar werden.
8. **Windblätter-Layer prüfen:** prüfen, ob er tatsächlich freigestellte, bewegte Blätter enthält oder noch Hintergrund-/Key-Reste. Nicht durch aggressivere Key-Schwellen retten, wenn Konturen beschädigt werden.
9. **Fehlende Umgebungsanimationen nur nach Befund ergänzen:** zuerst vorhandene Assets ausschöpfen. Neue Arbeiten bleiben ausschließlich Stadtpark-Hintergrund und natürliche Umgebungsbewegung; keine Personen, Charaktere oder Gegenstände.
10. **Technische QA je Asset:** Maße, Modus, Alpha-Kanal, Transparenzanteil, Dateigröße, SHA-256, Kantenprüfung und Kontaktbogen dokumentieren. Hintergrund opak, Overlay mit echtem transparentem Außenbereich.
11. **Manifest und Build:** Status erst nach visueller und rechtlicher Prüfung bewusst ändern. Vorher nicht in Runtime/Build aufnehmen. Quelle, Laufzeitdatei und Verarbeitungsweg müssen eindeutig zusammenpassen.
12. **Abnahme:** Stadtpark bleibt offen, bis alle tatsächlich benötigten Hintergründe, Loops und Ambient-Layer geprüft, dokumentiert und im Manifest konsistent sind.

### Abgrenzung

- Ausschließlich Szene **`S09_stadtpark` – Stadtpark**.
- Keine Personen, Spielfiguren, NPCs, Charaktere oder Gegenstände generieren.
- Keine Arbeiten an `S07_stadtstrasse_02`, `S06_stadtstrasse_01`, `S04_schlafzimmer`, `S08_balkon`, `S01_growshop` oder anderen Szenen.
- Die drei Park-Hintergründe und elf vorhandenen Overlays sind Kandidaten zur Prüfung, nicht automatisch ein vollständiger oder freigegebener Szenenumfang.
