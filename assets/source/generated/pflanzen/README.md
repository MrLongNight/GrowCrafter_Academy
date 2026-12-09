# Pflanzen-Master

Verbindliche Zielstruktur und Namenskonvention: [docs/ASSET_NAMING.md](../../../../docs/ASSET_NAMING.md).

Dieser Quellordner enthält ausschließlich unveränderte Generierungs-Master und Referenzbilder. Neue Quellen werden nach Themen getrennt abgelegt:

- `wachstum/`: zusammenhängende Pflanzen-Lebenszyklus-Master.
- `stecklinge/`: nur die drei zusätzlichen Stecklings-Startstufen.
- `zustaende/vegetativ/` und `zustaende/bluete/`: Referenzen für Symptomvarianten.
- `gefaesse/`: leere und vollständig gefüllte Gefäße.
- `ernte/`: hängende Trocknung, Trockennetz, Vorratsgläser.

Quellen bleiben unverändert. Freistellung, Zuschnitt, 512×512-Normalisierung und Alpha-QA erfolgen ausschließlich über die GitHub-Actions-Pipeline. Ein Key-Farbwert wird aus dem tatsächlich gerenderten Bild abgeleitet bzw. im CI geprüft; der Promptwert allein genügt nicht.

Die bisher flach abgelegten Masterdateien sind Altbestand und werden zusammen mit den Laufzeit-Sprites migriert, sobald der vollständige neue Bildsatz erstellt und visuell geprüft wurde. Verworfene Generierungsversuche kommen nicht in Downloadliste, Verarbeitungsregeln oder Manifest.
