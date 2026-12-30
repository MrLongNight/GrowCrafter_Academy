# DMI-04 – Seedshop-Katalog und Pflanzen-/Clone-Vertrag

**Stand:** 15.12.2026  
**Quelle:** `game_assets/runtime/data/seedshop_catalog.json` (Schema `1.1.0`)  
**Status:** Struktur-, Referenz- und Runtime-Kompatibilitätsabgleich abgeschlossen; keine Seedshop-Kauf- oder Clone-Runtime freigegeben.

## 1. Verifizierter Datenbestand

| Merkmal | Befund |
|---|---:|
| Shop-ID | `S02_seedshop` |
| Breeder-/In-House-Einträge | 6 |
| reguläre Breeder | 5 |
| In-House-Clone-Nursery | 1 |
| Angebote gesamt | 34 |
| `unit_type: seeds` | 19 |
| `unit_type: clone` | 15 |
| Tier 1 / 2 / 3 | 9 / 13 / 12 |
| Unlock-Referenzen gesamt | 65, alle gültig |
| Packgrößen 1 / 3 / 5 | 15 / 17 / 2 |

Die IDs der 34 Produkte sind eindeutig. Alle sechs Breeder werden verwendet; die fünf externen Breeder referenzieren nur Saatgut, `inhouse_seedshop` alle 15 Stecklinge. Alle 65 `unlock_any_of`-Referenzen zeigen auf vorhandene Academy-Units. `kcang_counts_as_plant_on_purchase` stimmt für alle 34 Produkte mit `unit_type` überein. `price_coins` und `price_eur` sind in allen Datensätzen numerisch identisch; dies ist keine Freigabe einer Runtime-Preisregel.

## 2. Zielmodell und Trennung der Einheiten

| Quellfeld | Zielvertrag | Sicherheits-/Kompatibilitätsregel |
|---|---|---|
| `id` | stabile Seedshop-Produkt-ID | Nicht aus Namen ableiten; Save-/Inventarreferenzen müssen stabil bleiben. |
| `breeder_id` | Referenz auf `SeedshopBreeder` | Fremdschlüssel muss beim Laden validiert werden. |
| `unit_type` | Enum `seeds` / `clone` | Typ entscheidet über die Art des Angebots, nicht über eine ungeprüfte Pflanzenzählung. |
| `pack_size` | Pack-/Einheitenmenge | Bei Samen beschreibt es die Packgröße; nicht als Zahl lebender Pflanzen interpretieren. |
| `price_coins`, `price_eur` | getrennte Quellwerte | Kaufpreisquelle und Rundung erst nach Economy-Freigabe festlegen. |
| `unlock_any_of` | Academy-Unit-/Seminar-Referenzen | OR-Semantik: mindestens eine freigegebene Referenz muss erfüllt sein. |
| `genetics` | unveränderter Genetik-Datensatz | Unbekannte Felder und Werte im Round-trip erhalten. |
| `agronomic_specs` | unveränderter Agronomie-Datensatz | Keine automatische Überführung in Pflanzen-Simulationsparameter ohne separates Mapping. |
| `kcang_counts_as_plant_on_purchase` | reine Quellmetadaten bis Legal Review | Nicht direkt als Rechtsregel oder Kauf-Side-Effect verwenden. |

Die 19 Samenangebote und 15 Clone-Angebote sind fachlich unterschiedliche Produktarten. Ein gemeinsames Produkt-Basismodell ist möglich, aber Bestandsführung und spätere Pflanzeninstanziierung müssen die Typdifferenz explizit erhalten.

## 3. Unlock- und Breeder-Integrität

- Die 34 Produkt-IDs sind innerhalb des Seedshop-Katalogs eindeutig.
- Sämtliche Breeder-Referenzen sind auflösbar; der In-House-Eintrag ist als `inhouse_clone_nursery` gekennzeichnet.
- `unlock_any_of` bleibt eine Liste stabiler Academy-IDs mit ODER-Verknüpfung. Sie darf nicht in eine einzelne Kategorie-ID oder die alte `CourseUnlockMap` konvertiert werden.
- Die Quell-IDs müssen gegen den Skill Tree validiert werden. Die globale Paketprüfung deckt die Produkt-Unlock-Referenzen bereits ab; Seedshop-spezifische Regressionen müssen zusätzlich die vollständigen 34 Produkte abdecken.

## 4. Abgleich mit der bestehenden Runtime

- `ProductCatalog` liest den Katalog read-only, erhält Rohdaten und stellt `unitType` sowie OR-Unlock-Prüfung bereit. Ein Seedshop-Kaufadapter existiert nicht.
- Der bestehende Shop lädt weiterhin `catalog.json` und `course_unlock_map.json`; `ShopService` erwartet MVP-`ShopItem`-/Kategorie-Verträge. Der Seedshop darf diesen Katalog nicht ersetzen.
- `PlantActions.plantSeed` erwartet eine vorhandene Inventar-ID und eine separate freigegebene `StrainDef`. Beim Einpflanzen wird genau ein Inventarstück verbraucht. Produkt-`genetics`/`agronomic_specs` werden nicht automatisch in `StrainDef` überführt.
- Die aktuelle Pflanzaktion zählt lebende Pflanzen (`health > 0` und `rootHealth > 0`) und prüft `maximumLivingPlants`; Raumslots sind auf höchstens drei begrenzt. Das geschieht beim Einpflanzen, nicht beim Saatgutkauf.
- Die aktuelle `plantSeed`-Aktion lehnt `StrainType.regular` ab. Reguläre Samen aus dem Seedshop sind damit nicht allein durch einen Katalogadapter pflanzbar.
- Es gibt keinen Clone-Kaufpfad, keine Clone-Transaktion und keine sofortige Pflanzeninstanziierung beim Kauf. Clone-Käufe benötigen später atomare Wallet-, Pflanzen-/Slot- und Journal-Änderungen.

### Saatgut-Bestandsvertrag

Ein Kauf muss einen Packbestand anlegen, nicht unmittelbar eine Pflanze. `pack_size` (3 oder 5) beschreibt Samen pro Pack und ist weder Packanzahl noch `remainingUnits`. Packkäufe, enthaltene Samen und verbleibende Einzelsamen müssen getrennt modelliert werden. Vor dem Einpflanzen ist eine explizite Produkt-zu-`StrainDef`-Zuordnung nötig; ein einzelner Samenverbrauch darf nur einmal erfolgen.

### Clone-Vertrag (F1 gesperrt)

Alle 15 Clone-Angebote sind Einzelstücke (`pack_size: 1`) von `inhouse_seedshop`. Sie bleiben bis F1 im UI und in Kauftransaktionen deaktiviert. Vor einer späteren Freigabe müssen Kapazität, Pflanzen-/Slotanlage, Wallet-Abbuchung, Save und idempotentes Journal atomar abgesichert sein. Ein Clone darf weder als Saatgut-Inventar noch über `plantSeed` gebucht werden.

## 5. Pflanzenzählung und Rechts-Gate

Der Katalog enthält `kcang_rules` sowie pro Produkt `kcang_counts_as_plant_on_purchase`. Diese Angaben sind Datenbehauptungen mit einem eingetragenen Rechtsstand, keine verbindliche Rechtsprüfung.

**Daher ausdrücklich nicht implementieren, bevor eine aktuelle fachlich/rechtliche Freigabe vorliegt:**
- Kaufblockaden anhand einer vermeintlich verbindlichen Pflanzenobergrenze;
- automatische Erhöhung oder Reduktion eines rechtlichen Pflanzenzählers;
- Ableitung der Zahl rechtlich relevanter Pflanzen aus `pack_size`;
- Behandlung von Samen, gekeimten Samen, bewurzelten Stecklingen und Pflanzen im Besitz als identische Zustände.

Für die technische Domäne sind mindestens getrennte Ereignisse/Zustände nötig: Angebot gekauft, Saatgutbestand erhalten, Clone-Bestand erhalten, Pflanze tatsächlich instanziiert und Pflanze entfernt. Welche davon rechtlich gezählt werden, ist ausschließlich nach dokumentierter Legal-Freigabe festzulegen. Bis dahin bleibt die bestehende MVP-Rechtslogik unverändert.

## 6. Phasenabgrenzung

Die Feature-Roadmap/ADR-05 verschiebt Stecklinge und Mutterpflanzen in F1. DMI-04 integriert deshalb ausschließlich das versionierte Quellmodell und dessen Validierung. Keine Clone-Kaufaktion, Mutterpflanzenraum-Funktion, Pflanzeninstanziierung oder neue Pflanzenlimit-Logik wird vorgezogen.

## 7. Abnahmekriterien für spätere Runtime-Integration

- 6 Breeder-Einträge und 34 Produkte werden vollständig und verlustfrei geladen.
- 19 Samen- und 15 Clone-Angebote bleiben typisiert unterscheidbar.
- Produkt- und Breeder-IDs sind eindeutig bzw. auflösbar.
- Packgröße, Preisfelder, Genetik, Agronomie und unbekannte Felder bleiben erhalten.
- Unlock-Listen folgen getesteter OR-Semantik.
- Kauf, Bestand und Pflanzeninstanziierung sind getrennte Vorgänge.
- Keine rechtliche Zählung oder Kaufblockade ohne dokumentierte Legal-Freigabe.
- Bestehende MVP-Shop-, Savegame- und Rechtsregressionen bleiben unverändert grün.

## 8. Nächste Schritte

1. DMI-ADR-01/02/03/04/05/06 als explizite Produkt-/Architekturentscheidungen behandeln; offene Rechtsfragen nicht durch technische Defaults ersetzen.
2. Seedshop-spezifische Parser- und Regressionstests für die obigen Abnahmekriterien ergänzen, soweit nicht bereits durch generische Katalogtests abgedeckt.
3. Erst nach Feature-Freigabe und Legal Review einen separaten Seedshop-Bestand-/Kaufadapter implementieren.
