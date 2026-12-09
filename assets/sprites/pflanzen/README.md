# Pflanzen-Sprites

Pflanzenkörper und Pflanzgefäße bleiben getrennte Gameplay-Assets. Der Pflanzenkörper wird ohne Topf, Medium, Boden und Kontaktschatten erzeugt.

- Pflanzenkörper liegen unter `assets/sprites/pflanzen/pflanze_*`.
- Vier leere Gefäße: Kunststoff/Stoff, jeweils klein/groß.
- Zusätzlich 16 fertige Gefäß-mit-Medium-Sprites: jeder der vier Gefäßtypen mit Erde, Kokos, Tonkugeln und Perlit-Erde.
- Namensmuster für gefüllte Gefäße: `pflanze_topf_<kunststoff_klein|kunststoff_gross|stoff_klein|stoff_gross>_<erde|kokos|tonkugeln|perlit_erde>.png`.
- Einzelne Medium-Texturen sind verworfen und werden nicht mehr als Laufzeit-Assets geführt.
- Im Spiel wird genau ein leeres oder gefülltes Gefäß-Sprite ausgewählt; darauf wird der unabhängige Pflanzenkörper gesetzt. Kein Medium-Clipping oder separates Oberflächen-Layer.
- Vier vegetative Stufen zeigen dieselbe Pflanzenidentität in vier Größen mit gemeinsamem Basispunkt.
- Blüte-Sprites zeigen zentralen Hauptstamm, getrennte Seitentriebe und einzelne Bud-/Cola-Strukturen.
- Mangel-/Krankheitsbilder werden durch Bearbeitung der gesunden Referenz erstellt; Pflanzenpose und Außenkontur bleiben stabil.
- Laufzeit-PNGs: 512×512 RGBA. Freistellung wird in GitHub Actions anhand der tatsächlich gerenderten Hintergrundfarben geprüft.
