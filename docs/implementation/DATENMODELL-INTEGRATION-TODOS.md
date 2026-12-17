# Datenmodell-Integration – To-dos

**Quelle:** Datenpaket vom 15.12.2026, ursprünglich entpackt unter `docs/growcrafter_academy_data_and_docs/`.
**Status:** Read-only Parser/Adapter implementiert und durch den Quality-Check validiert; Runtime-Migration und fachliche Architekturentscheidungen bleiben offen.

## Erledigt

- [x] JSON-Datenmodelle nach `game_assets/runtime/data/` verschoben: Skill Tree, Growshop-Katalog und Seedshop-Katalog.
- [x] Drei fachliche Markdown-Referenzen nach `docs/product/` verschoben.
- [x] JSON-Syntax geprüft; Produkt-IDs sind innerhalb beider Kataloge eindeutig.
- [x] Alle 301 Produkt-Unlock-Referenzen zeigen auf vorhandene Academy-Unlock-IDs (157 Unit-IDs plus 8 Seminar-IDs).
- [x] Skill-Tree-Szenenreferenz an das verbindliche 11er-Szenenregister angepasst.
- [x] Katalogpfade in `skill_tree.json` auf die Repository-Pfade aktualisiert.

## Offene Implementierungs-To-dos

### DMI-01 – Datenmodell-Abgleich und Adapter
- [x] Ist-Zustand und Ziel-Mapping dokumentiert: [Datenmodell-Mapping](DATENMODELL-MAPPING.md).
- [ ] Architekturentscheidungen DMI-ADR-01 bis DMI-ADR-06 fachlich freigeben oder anpassen; unverbindliche Vorschläge siehe [Datenmodell-ADR-Vorschläge](DATENMODELL-ADR-VORSCHLAEGE.md). Vor der Freigabe keine Unlock-/Save-/Kaufverhalten verändern.
- [x] Bestehende Laufzeitmodelle, Parser, Loader, Unlock- und Testpfade inventarisiert; siehe `DATENMODELL-MAPPING.md`.
- [x] Read-only Parser/Adapter für `schema_version`, `brands`, `products`, `breeders`, `tracks`, `stages`, `units` und `special_seminars` implementiert; Unknown-Field-Round-trip und Referenzvalidierung getestet.
- [x] Schema-Mapping dokumentiert; unbekannte Produkt- und Root-Felder bleiben im vollständigen JSON-Round-trip erhalten.
- [ ] Bestehendes MVP-Schema `game_assets/runtime/data/catalog.json` und `course_unlock_map.json` nicht überschreiben. Migration erst nach vollständiger Abdeckungs- und Rückwärtskompatibilitätsprüfung.

### DMI-02 – Kurs-/Seminarstruktur
- [x] Strukturabgleich und eigenständiges Ziel-Mapping für 9 Tracks, 27 Stages und 157 Units erstellt; siehe [DMI-02-Kursstruktur-Mapping](DMI-02-KURSSTRUKTUR-MAPPING.md).
- [x] MVP-Kern anhand `is_mvp_core` verifiziert: T1, T8 und T9; T2–T7 sind nicht als MVP-Kern markiert.
- [x] Seminar-Lücke quantifiziert: 8 Metadatensätze mit je 3 angekündigten, aber nicht vorhandenen Units (24 Content-Units fehlen).
- [x] Quiz-/Stage-Exam-Regeln von den vorhandenen MVP-Exam-Modellen abgegrenzt; echte Fragenpools und Content-Referenzen fehlen.
- [ ] Eigenständige Academy-Navigation, Progress-Service und Quiz-Laufzeit implementieren – erst nach Freigabe von DMI-ADR-01/02 und Bereitstellung geprüfter Inhalte/Fragen.

### DMI-03 – Growshop-Katalog
- [x] Struktur- und Kompatibilitätsabgleich der 148 Produkte/28 Marken mit Shop-UI, 13 Quellkategorien, Inventar-IDs und Equipment-Slots dokumentiert; siehe [DMI-03-Growshop-Mapping](DMI-03-GROWSHOP-MAPPING.md).
- [x] Unterschied zwischen Produktkategorie, Academy-Unlock-Kategorie und `unlock_any_of` dokumentiert; keine unsichere 1:1-Konvertierung vorgenommen.
- [x] Preise, Starter-Setup, 35 Verbrauchsprodukte, Haltbarkeit, `sim_stats`, Bundles und fehlende Equipment-Slot-Zuordnung abgegrenzt.
- [ ] Fachliche Freigabe DMI-ADR-01/03/04/06 sowie typisierte Economy-/Simulations-/Placement-Verträge und Runtime-Adaptertests erstellen.

### DMI-04 – Seedshop-Katalog
- [x] 34 Angebote/6 Breeder verifiziert: 19 Saatgut, 15 In-House-Stecklinge; Tier-Verteilung 9/13/12, 34 eindeutige IDs und alle Breeder-Referenzen gültig.
- [x] Alle 65 `unlock_any_of`-Referenzen gegen Skill-Tree-Units geprüft; keine unbekannten Referenzen. `unit_type` und `kcang_counts_as_plant_on_purchase` sind bei allen 34 Produkten konsistent.
- [x] Saatgut-Packbestand, Einzelsamenverbrauch, `StrainDef`-Brücke und vorhandene Pflanzenlimit-Prüfung gegen `PlantActions.plantSeed` abgeglichen; fehlender Clone-Kauf-/Pflanzenpfad dokumentiert.
- [x] F1-Sperre für alle 15 Clone-Angebote und Legal-Review-Gate dokumentiert; siehe [DMI-04-Seedshop-Mapping](DMI-04-SEEDSHOP-MAPPING.md).
- [ ] Seedshop-spezifische Regressionen für Packgrößen, 19/15-Typtrennung, Unlock-Referenzen und Clone-Deaktivierung ergänzen.
- [ ] Aktuelle rechtliche Prüfung der KCanG-Zählannahmen vor jeder Seedshop-/Clone-Runtime-Freigabe dokumentieren.

### DMI-05 – Qualitätssicherung
- [x] Parserbasierte Schema-Validierung und Referenzintegritäts-Tests laufen als Quality-CI-Schritt; unterstützte Katalogversionen `1.0.0`/`1.1.0` werden explizit geprüft.
- [x] Parser-Tests für reale Katalogdaten, verlustfreien Round-trip, doppelte Track-/Stage-/Unit-/Produkt-IDs, fehlende Unit-/Produkt-IDs, leere Unlock-Listen, ungültige Entity-Arrays, doppelte Marken/Seminare, fehlende Marken/Breeder, unbekannte Marken/Breeder/Unlock-Referenzen, ungültige Seminar-Metadaten, `unlock_any_of`-OR-Semantik und nicht unterstützte Katalogversionen vorhanden; Flutter-Test- und Coverage-Gates erfolgreich.
- [x] Umfang von Tracks, Stufen, Units, Seminaren, Marken, Growshop-Produkten, Breeder-Einträgen und Seedshop-Angeboten automatisiert gegen die maschinenlesbare README-Inventarliste prüfen.
- [ ] Erst nach erfolgreichem Mapping die Runtime-Lader umstellen und die alten MVP-Daten in einem separaten, getesteten Schritt ablösen.

## Festgestellte Grenzen / Risiken

- Die neuen Kataloge verwenden ein anderes Datenmodell als das vorhandene MVP-Shopmodell (`id/category/name/price_eur/...` statt `id/categoryId/nameKey/basePrice/...`). Ein direktes Ersetzen würde die bestehende Laufzeit beschädigen.
- Das Skillsystem enthält 8 Seminar-Metadatensätze mit je 3 Einheiten, jedoch keine 24 ausformulierten Seminar-Unit-Objekte.
- Die `skill_tree.json`-Szenenliste aus dem Paket wich vom kanonischen Register ab; sie wurde beim Verschieben auf die 11 gültigen IDs normalisiert.
- Rechts-/Compliance-Angaben in den Katalogdaten benötigen vor Veröffentlichung einen aktuellen fachlichen Review.

## Nächster sinnvoller Implementierungsschritt

**Nächster Schritt:** DMI-04 Seedshop-Strukturmapping ist dokumentiert. Als Nächstes DMI-05 gezielte Seedshop-Regressionen und CI-Nachweis ergänzen. Die Seedshop-/Growshop-Runtime bleibt bis zur fachlichen Freigabe der relevanten DMI-ADRs gesperrt; Rechts- und Pflanzenzählungslogik zusätzlich bis zum Legal Review.
