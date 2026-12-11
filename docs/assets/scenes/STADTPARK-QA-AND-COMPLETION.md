# Stadtpark – Szenenabschluss / QA-Arbeitsblatt

Stand: 12.12.2026  
Status: **NICHT ABGENOMMEN – Szene bleibt in Bearbeitung.**  
Arbeitsregel: Erst Stadtpark vollständig abschließen, danach eine andere Szene beginnen. In diesem Arbeitsschritt werden **keine Personen, Charaktere oder Gegenstände** generiert.

## Tatsächlicher Bestand in main

### Basis-Hintergründe
Pfad: `assets/backgrounds/scenes/stadtpark/`
- `park_bg_01.png`
- `park_bg_02.png`
- `park_bg_03.png`

Die drei Dateien sind vorhanden. Drei Varianten sind jedoch nicht automatisch drei aufeinander abgestimmte Animationsframes. Vor einer Verwendung als Loop müssen unveränderte Bildbereiche, Kamerastandpunkt, Perspektive, Horizont, Baum-/Wegkanten und Lichtführung verglichen werden. Bis dahin als alternative Hintergrund-Kandidaten behandeln, nicht als nahtlose Animation.

### Vorhandene szenenbezogene Overlays
Pfad: `assets/animations/scenes/stadtpark/`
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

Der zentrale Asset-Audit dokumentiert 23 Hintergründe und 15 Overlays als importiert. Das aktuelle `assets/scene-import-report.json` enthält dagegen nur einen einzelnen Eintrag (`bedroom_base_candidate_02`) aus einem anderen Szenenpfad. Dieser Bericht ist daher **kein vollständiger Nachweis** für den 38-Dateien-Import und muss bei der nächsten QA-Runde aus dem tatsächlichen Git-Tree/Manifest neu aufgebaut werden. Nicht behaupten, der aktuelle Report belege alle 38 Assets.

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
