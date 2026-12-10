# Schlafzimmer – Scene Asset Layout

Diese Szene wird einzeln fertiggestellt. Keine zweite Szene starten, bevor Hintergrund, Layer-Entscheidung, benötigte Sequenzen, Import und QA abgeschlossen sind.

## Ordner
- `background/`: freigegebene Basisgrafik und ggf. ausgeschnittene Hintergrundbereiche
- `background/candidates/`: noch nicht freigegebene Hintergrundkandidaten
- `behind/`: Animationen, die hinter der Basisgrafik liegen (z. B. Himmel hinter ausgeschnittenen Fenstern)
- `overlays/ambient/`: dezente, unabhängig schaltbare Ambient-Sequenzen
- `overlays/triggered/`: vom Spiel gezielt ausgelöste Sequenzen
- `source/`: unveränderte Originaldateien
- `qa/`: Kontaktbögen, technische Prüfberichte und Freigaben

## Schlafzimmer – Anforderungen
- Die bisher importierten drei Schlafzimmer-Hintergründe sind wegen unzureichender Growzelt-Stellfläche nicht freigegeben.
- Der neue Kandidat `bedroom_base_candidate_01` reserviert das rechte Drittel als freie Stellfläche. Er bleibt Kandidat, bis Bilddatei, Seitenverhältnis, Vollflächigkeit und nutzbare Stellfläche geprüft wurden.
- Keine Growzelt-Grafik in den Hintergrund integrieren.
- Keine zusätzlichen Personen, Tiere oder Dekorationsobjekte generieren.
- Hintergrundstrategie bleibt offen: statische Basis mit ausgeschnittenen Bereichen oder sehr dezente, nahtlose Hintergrundanimation. Entscheidung erst nach QA.
- Erst nach Freigabe des Hintergrunds werden nur die für das Schlafzimmer tatsächlich benötigten Sequenzen definiert und als konsistente Sprite-Sheets erstellt.
