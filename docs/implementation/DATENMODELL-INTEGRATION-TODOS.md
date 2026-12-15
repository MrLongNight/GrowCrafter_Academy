# Datenmodell-Integration – To-dos

**Quelle:** Datenpaket vom 15.12.2026, ursprünglich entpackt unter `docs/growcrafter_academy_data_and_docs/`.
**Status:** Dateien strukturell übernommen; Runtime-Migration noch offen.

## Erledigt

- [x] JSON-Datenmodelle nach `assets/data/` verschoben: Skill Tree, Growshop-Katalog und Seedshop-Katalog.
- [x] Drei fachliche Markdown-Referenzen nach `docs/product/` verschoben.
- [x] JSON-Syntax geprüft; Produkt-IDs sind innerhalb beider Kataloge eindeutig.
- [x] Alle 301 Produkt-Unlock-Referenzen zeigen auf vorhandene Kurs-/Seminar-IDs.
- [x] Skill-Tree-Szenenreferenz an das verbindliche 11er-Szenenregister angepasst.
- [x] Katalogpfade in `skill_tree.json` auf die Repository-Pfade aktualisiert.

## Offene Implementierungs-To-dos

### DMI-01 – Datenmodell-Abgleich und Adapter
- [x] Ist-Zustand und Ziel-Mapping dokumentiert: [Datenmodell-Mapping](DATENMODELL-MAPPING.md).
- [ ] Architekturentscheidungen DMI-ADR-01 bis DMI-ADR-06 klären, bevor Unlock-/Save-/Kaufverhalten verändert wird.
- [x] Bestehende Laufzeitmodelle, Parser, Loader, Unlock- und Testpfade inventarisiert; siehe `DATENMODELL-MAPPING.md`.
- [ ] Read-only Parser/Adapter für `schema_version`, `brands`, `products`, `breeders`, `tracks`, `stages`, `units` und `special_seminars` implementieren.
- [x] Schema-Mapping dokumentiert; unbekannte Produkt- und Root-Felder bleiben im vollständigen JSON-Round-trip erhalten.
- [ ] Bestehendes MVP-Schema `assets/data/catalog.json` und `course_unlock_map.json` nicht überschreiben. Migration erst nach vollständiger Abdeckungs- und Rückwärtskompatibilitätsprüfung.

### DMI-02 – Kurs-/Seminarstruktur
- [ ] Die 9 Tracks, 27 Stufen und 157 Einheiten in die vorhandene Kursnavigation abbilden.
- [ ] Die 8 Spezial-Seminare mit jeweils 3 Einheiten ergänzen; derzeit enthält das Quellmodell je Seminar `units_count`, aber keine einzelnen Unit-Datensätze.
- [ ] Quiz-Pools, Prüfungsregeln, XP und Level 1–30 gegen vorhandene Kurs-/Progressionslogik abgleichen.
- [ ] Prüfen, ob MVP-Kern (T1, T8, T9) von späteren Kursinhalten getrennt geladen werden muss.

### DMI-03 – Growshop-Katalog
- [ ] 148 Produkte und 28 Marken gegen bestehende Shop-UI, Kategorien, Tier-Freischaltungen und Inventar-IDs mappen.
- [ ] Abweichende Kategorienamen und Unlock-Felder (`category`, `unlock_any_of`, `tier_slot`) in die vorhandene Shop-Domäne überführen.
- [ ] Preise, Verbrauchbarkeit, Haltbarkeit, `sim_stats` und Trade-offs fachlich gegen Economy-/Simulation-Modelle validieren.

### DMI-04 – Seedshop-Katalog
- [ ] 34 Angebote, 6 Breeder-/In-House-Einträge und `unit_type` (seeds/clone) abgleichen.
- [ ] Saatgut- und Stecklingslogik nicht vorziehen: Stecklinge/Mutterpflanzen sind laut Feature-Roadmap nachgelagert (F1).
- [ ] KCanG-Pflanzenzählung und Rechtsverweise vor Implementierung fachlich/rechtlich prüfen; dokumentierter Datenstand ist kein Rechtsgutachten.

### DMI-05 – Qualitätssicherung
- [ ] JSON-Schema-Validierung und Referenzintegritäts-Tests als CI-Schritt ergänzen.
- [ ] Tests für doppelte IDs, unbekannte Unlock-IDs, ungültige Kategorien/Tiers, fehlende Pflichtfelder und nicht unterstützte Schema-Versionen ergänzen.
- [ ] Datenumfang und Abdeckung automatisiert gegen README-Angaben prüfen.
- [ ] Erst nach erfolgreichem Mapping die Runtime-Lader umstellen und die alten MVP-Daten in einem separaten, getesteten Schritt ablösen.

## Festgestellte Grenzen / Risiken

- Die neuen Kataloge verwenden ein anderes Datenmodell als das vorhandene MVP-Shopmodell (`id/category/name/price_eur/...` statt `id/categoryId/nameKey/basePrice/...`). Ein direktes Ersetzen würde die bestehende Laufzeit beschädigen.
- Das Skillsystem enthält 8 Seminar-Metadatensätze mit je 3 Einheiten, jedoch keine 24 ausformulierten Seminar-Unit-Objekte.
- Die `skill_tree.json`-Szenenliste aus dem Paket wich vom kanonischen Register ab; sie wurde beim Verschieben auf die 11 gültigen IDs normalisiert.
- Rechts-/Compliance-Angaben in den Katalogdaten benötigen vor Veröffentlichung einen aktuellen fachlichen Review.

## Nächster sinnvoller Implementierungsschritt

**DMI-01:** Zunächst die vorhandenen Kurs- und Shop-Modelle samt Parsern und Tests vollständig inventarisieren; anschließend ein verlustfreies Mapping entwerfen. Noch keine bestehende Runtime-Datei ersetzen.
