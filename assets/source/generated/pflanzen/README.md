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

## Pflanzenzyklus v2 – im Aufbau (09.12.2026)

Vier neue Einzelbild-Master für die aufeinanderfolgenden Stadien frühe Vegetation, mittlere Vegetation, späte Vegetation/Vorblüte und frühe Blüte liegen in diesem Ordner als separate Quellen. Sie werden in `assets/sprites/pflanzen/v2/` freigestellt und normiert. Diese v2-Ausgaben bleiben zunächst isolierte Prüfassets; die alten Spielpfade werden erst umgestellt, wenn die komplette Samen-/Keimlings-/Sämlings-, Vegetations-, Blüte- und Stecklingsreihe samt Ernte-Props konsistent vorliegt und die CI-QA bestanden ist.

Die neue Bildreihe nutzt einen einheitlichen, randlosen blauen Key-Hintergrund (RGB 64,139,184). Die CI muss Rest-Key-Pixel und beschädigte grüne Konturen weiterhin strikt zurückweisen.
