# Pflanzen-Master

Hier liegen nur die unveränderten Originale der neu generierten, topf- und mediumfreien Pflanzen-Master.

- Ein Master pro zusammenhängender Pflanzenfamilie.
- Pflanzenkörper immer ohne Topf, Medium, Boden und Kontaktschatten.
- Die Quell-PNGs bleiben unverändert, damit Rastergrenzen und Laufzeit-Sprites reproduzierbar neu ausgeschnitten werden können.
- Die CI-Pipeline muss zuerst den tatsächlich gerenderten Hintergrund prüfen. Ein im Prompt gewünschter RGB-Wert ist kein Nachweis der realen Bildfarbe.
- Freistellung mit mehreren Farbschlüsseln nur nach gemessener Farbprobe und bestandenem Alpha-/Kantentest.
- Freigegebene Laufzeit-Sprites liegen in `assets/sprites/pflanzen/`; Quell-Master bleiben hier.
