# Pflanzen-Quellen

Verbindliche Zielstruktur und Namenskonvention: docs/ASSET_NAMING.md.

Aktive Pflanzenquellen liegen getrennt nach Funktion:
- assets/source/generated/pflanzen/gefaesse/: unveränderte Gefäß-Master und Einzelquellen.
- assets/source/generated/pflanzen/ernte/: transparente Alpha-Quellkopien für die vier erhaltenen Nachernte-Props.

Die bisherigen drei Pflanzenzyklus-Master und 13 Zustands-/Ernte-Quellen wurden wegen inkonsistenter Pflanzenformen in assets/draft/pflanzen/altbestand/quellen/ archiviert. Sie werden nicht erneut verarbeitet.

Neue Wachstumsphasen werden einzeln und in derselben Pflanzenidentität generiert. Kein Kontaktbogen mit vielen unterschiedlich großen Motiven als Ersatz für Einzelbilder. Wenn ausnahmsweise ein Sheet nötig ist, müssen Zellen gleich groß, klar getrennt und auf eine gemeinsame Skalierung ausgelegt sein. Große Pflanzen, Blüten und komplexe Props werden als einzelne hochauflösende Bilder erzeugt.

Freistellung, Zuschnitt, Normalisierung und Alpha-QA erfolgen ausschließlich über GitHub Actions. Ein Laufzeit-Einzelbild erhält erst nach technischer Freistellung den Dateisuffix _final.png; ungeprüfte oder verworfene Quellen bleiben _draft.png im Draft-Archiv.
