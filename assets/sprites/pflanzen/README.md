# Pflanzen-Sprites

Pflanzenkörper, Topf und Medium sind getrennte Layer. Keine Pflanze wird mit Topf, Medium, Boden oder Kontaktschatten generiert.

- Pflanzenkörper liegen unter `assets/sprites/pflanzen/pflanze_*`.
- Topf-Layer: `pflanze_topf_kunststoff_klein/gross` und `pflanze_topf_stoff_klein/gross`.
- Medium-Layer: `pflanze_medium_erde`, `pflanze_medium_kokos`, `pflanze_medium_tonkugeln`, `pflanze_medium_perlit_erde`.
- Die Medium-Sprites sind flache, top-down Oberflächen. Im Spiel werden sie nicht als Behälter dargestellt, sondern auf die innere Öffnung des Topfs skaliert und dort ausgerichtet/geclippt.
- Render-Reihenfolge: Topf-Körper → Medium-Oberfläche → Pflanzenkörper.
- Vier vegetative Stufen zeigen dieselbe Pflanzenidentität in vier Größen mit gemeinsamem Basispunkt.
- Blüte-Sprites zeigen zentralen Hauptstamm, getrennte Seitentriebe und einzelne Bud-/Cola-Strukturen.
- Mangel-/Krankheitsbilder werden durch Bearbeitung der gesunden Referenz erstellt; Pflanzenpose und Außenkontur bleiben stabil.
- Laufzeit-PNGs: 512×512 RGBA. Freistellung wird in GitHub Actions anhand der tatsächlich gerenderten Hintergrundfarben geprüft.
