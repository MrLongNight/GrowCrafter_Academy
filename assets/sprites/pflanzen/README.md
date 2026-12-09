# Pflanzen-Sprites

Verbindliche Namens- und Ordnerkonvention: [docs/ASSET_NAMING.md](../../../docs/ASSET_NAMING.md).

Der bisherige flache Ordner ist Altbestand. Neue finale Laufzeit-Sprites werden ausschließlich in diesen Kategorien abgelegt:

- `wachstum/`: Samen bis Erntereife, in stabiler nummerierter Phasenfolge.
- `stecklinge/`: drei zusätzliche Startstufen; danach Übergang in denselben Wachstumszyklus.
- `zustaende/vegetativ/` und `zustaende/bluete/`: Symptomvarianten der jeweiligen gesunden Referenzstufe.
- `gefaesse/`: leere und fertig gefüllte Töpfe als separate Layer.
- `ernte/`: hängende Trocknung, Trockennetz und leeres/volles Vorratsglas.

Alle finalen Laufzeitdateien sind 512×512 RGBA. Keine Außenhintergründe, Bodenkontaktflächen oder Schatten. Der Pflanzenkörper bleibt frei von Topf und Medium. Import und Transparenz-QA laufen ausschließlich über GitHub Actions.

Die alten Dateien bleiben bis zur vollständigen atomaren Migration unter ihren bisherigen Pfaden, werden aber nicht als neue Generierungsreferenz oder visuell freigegebener Pflanzenzyklus behandelt.
