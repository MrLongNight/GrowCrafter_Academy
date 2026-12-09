# Pflanzen-Master

Hier liegen unveränderte PNG-Originale der generierten Pflanzen- und Gefäß-Master.

- Pflanzenkörper-Master bleiben ohne Topf, Medium, Boden und Kontaktschatten.
- Gefäß-Master zeigen dagegen fertige Gefäße mit bereits eingefülltem Medium: Kunststoff/Stoff, klein/groß, jeweils Erde, Kokos, Tonkugeln und Perlit-Erde.
- Für jeden Gefäßtyp bleiben zusätzlich die vier separat verfügbaren leeren Gefäße erhalten.
- Einzelne Medium-Swatches werden nicht mehr erzeugt oder importiert.
- Die Quell-PNGs bleiben unverändert, damit Rastergrenzen und Laufzeit-Sprites reproduzierbar neu ausgeschnitten werden können.
- Die CI-Pipeline muss zuerst den tatsächlich gerenderten Hintergrund prüfen. Ein im Prompt gewünschter RGB-Wert ist kein Nachweis der realen Bildfarbe.
- Freistellung und Kantentest müssen in GitHub Actions erfolgreich sein.
- Freigegebene Laufzeit-Sprites liegen in `assets/sprites/pflanzen/`; Quell-Master bleiben hier.
