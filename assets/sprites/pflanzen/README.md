# Pflanzen-Sprites

Verbindliche Namens- und Ordnerkonvention: docs/ASSET_NAMING.md.

Aktive Pflanzen-Assets liegen nach Funktion getrennt:
- assets/sprites/pflanzen/gefaesse/: 20 einzeln freigestellte Töpfe (leer oder mit Medium).
- assets/sprites/pflanzen/ernte/: vier einzelne Nachernte-Props (hängende Trocknung, Trockennetz-Rahmen, leeres und volles Glas).

Der bisherige Pflanzenzyklus wurde vollständig aus dem aktiven Sprite-Ordner entfernt. Die 23 alten Pflanzenkörper-/Zustands-Sprites liegen unter assets/draft/pflanzen/altbestand/sprites/ und dürfen nicht als Laufzeit- oder Größenreferenz verwendet werden.

Neue Pflanzenkörper werden ausschließlich als logisch zusammenhängende Einzelbilder mit stabiler Kamera, gleichem Basispunkt und kontinuierlich wachsender Wuchshöhe, Nodien, Stammstärke und Seitentrieben aufgebaut. Jedes freigestellte Laufzeit-Asset endet auf _final.png; echte Alpha-Transparenz, keine Checkerboard-Fläche und kein äußerer Schlagschatten sind Pflicht. Bis zur visuellen Freigabe bleibt der Manifest-Status draft.
