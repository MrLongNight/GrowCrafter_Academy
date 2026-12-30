# DMI-03 – Growshop-Katalog-Mapping

**Stand:** 15.12.2026  
**Status:** Struktur- und Kompatibilitätsabgleich abgeschlossen; keine Runtime-Migration oder Änderung am MVP-Shop freigegeben.

## 1. Verifizierter Quellumfang

Quelle: `game_assets/runtime/data/growshop_catalog.json`, Schema `1.0.0`, Shop-ID `S01_growshop`.

- 28 Marken; alle 28 werden von mindestens einem Produkt referenziert.
- 148 Produkte in 13 Quellkategorien.
- Tier-Verteilung: 48 × Tier 1, 55 × Tier 2, 45 × Tier 3.
- 113 Produkte mit `consumable: false`, 35 mit `consumable: true`.
- Jedes Produkt hat `price_eur`, `price_coins`, `durability_grows`, `sim_stats`, `tradeoff_summary` und mindestens eine `unlock_any_of`-Referenz.
- Alle Produkt-Brand-Referenzen sind gültig. `price_coins` und `price_eur` stimmen im aktuellen Datenstand bei allen 148 Produkten numerisch überein. Das bestätigt noch keine freigegebene Runtime-Preisregel.

| Quellkategorie | Produkte | Grobe MVP-Nähe |
|---|---:|---|
| `security_kcang` | 6 | `climate_tent` (Schloss) |
| `tents_structures` | 14 | `climate_tent` |
| `lighting` | 11 | `lighting` |
| `ventilation_akf` | 12 | `climate_tent` |
| `containers_substrates_soil` | 11 | `substrate_pots`, teilweise `watering` |
| `living_soil_organics` | 12 | `substrate_pots`, `nutrients` |
| `soilless_media` | 8 | `substrate_pots`, `nutrients` |
| `hydro_recirc_systems` | 9 | keine direkte MVP-Kategorie |
| `hydro_aero_systems` | 8 | keine direkte MVP-Kategorie |
| `nutrients_biology` | 16 | `nutrients` |
| `meters_diagnostics` | 11 | `climate_tent`, teilweise `watering`/`nutrients` |
| `post_harvest` | 9 | `harvest_post_harvest` |
| `special_seminars` | 21 | keine direkte MVP-Kategorie |

Die Tabelle zeigt nur fachliche Nähe, keine freigegebene technische Kategorie-Konvertierung. Insbesondere sind Quellkategorie und Academy-Unlock-Kategorie unterschiedliche Dimensionen.

## 2. Kategorie- und Unlock-Vertrag

Das MVP-Modell kennt sieben `categoryId`-Werte. Der neue Katalog hat 13 Produktkategorien. Die Skill-Tree-Units vergeben daneben zahlreiche granularere `unlocks_categories[]`-Werte (z. B. `lighting_t1`, `lighting_t2`, `post_harvest_basic_t1`). Produkte referenzieren mit `unlock_any_of[]` Unit- oder Seminar-IDs, nicht unmittelbar eine MVP-`categoryId`.

Daraus folgen drei getrennte Ebenen:

1. `product.category`: Sortiment-/Filtergruppe im neuen Shop.
2. `product.unlock_any_of`: OR-Liste der Academy-Abschlüsse, die das Produkt freischalten können.
3. `unit.unlocks_categories[]`: Academy-Kategorien, die eine Unit freischaltet.

Diese Felder dürfen nicht ineinander umbenannt oder über String-Namensähnlichkeit zusammengeführt werden. Die vorhandene MVP-Prüfung `ShopCatalog.validateAgainstUnlockMap` erwartet eine exakte Abdeckung von sieben MVP-Kategorien und ist nicht für das neue 13-Kategorien-Sortiment geeignet.

**Abhängigkeit:** DMI-ADR-01 muss vor der Laufzeitfreigabe bestätigen, dass `unlock_any_of` OR-Semantik hat und ob Unit-Abschluss allein genügt oder eine Tier-Prüfung zusätzlich erforderlich ist. Der Read-only-Parser validiert Referenzintegrität; er schaltet keine Produkte frei.

## 3. Preise und Starter-Setup

- Alle 148 Produkte besitzen positive Coin- und Euro-Werte; beide Felder sind im aktuellen Datenbestand identisch.
- Der Datenbestand summiert sich auf 24.574 Coins über alle Produkte. Das ist nur eine Bestandskennzahl, kein Shop-Budget.
- Das bisherige MVP-Starter-Setup kostet weiterhin 457 Coins bei 500 Startcoins.
- Die Produktreferenz nennt ein Tier-1-Spar-Setup für 317 Coins und ein Komfort-Setup für 594 Coins. Das sind redaktionelle Paketkalkulationen, keine maschinenlesbare Starter-Definition im Katalog.
- Im neuen Katalog gibt es kein `starterSetup`-Feld. Kein Produkt darf daher automatisch als Starter-Geschenk markiert werden.

**Abhängigkeit:** DMI-ADR-03 (operative Preisquelle) und DMI-ADR-04 (Starter-Setup) bleiben fachlich freizugeben. Bis dahin weder Preise in `ShopItem.basePrice` kopieren noch das bestehende Startinventar verändern.

## 4. Inventar-, Verbrauchs- und Haltbarkeitsvertrag

Die bestehende `InventoryEntry` speichert `itemId`, `quantity` und optional `remainingUnits`. Der bestehende Shop leitet `remainingUnits` heuristisch aus `volumeLiters` oder `packCount` ab. Der neue Katalog liefert dagegen `consumable` und `durability_grows`; beides ist semantisch nicht gleichbedeutend mit Volumen, Packungszahl oder verbleibenden Materialeinheiten.

Mapping-Regeln für eine spätere Brücke:

- `consumable: true` muss einen Verbrauchsvertrag definieren; nicht automatisch als ein Inventar-Paket pro Grow behandeln.
- `consumable: false` bedeutet nicht automatisch unbegrenzte Haltbarkeit. `durability_grows` ist für die Verschleiß-/Lebenszyklusdomäne zu berücksichtigen.
- `sim_stats` muss typisiert und je Simulationseffekt fachlich zugeordnet werden. Es darf nicht unvalidiert als bestehende `ShopItem.specs`-Semantik interpretiert werden.
- `tradeoff_summary` ist redaktioneller Text, kein Simulationsparameter.
- Produkt-Bundles können mehrere Geräte, Verbrauchsgüter oder Komponenten enthalten. Ein Kauf erzeugt deshalb nicht zwingend genau ein installierbares Equipment-Objekt.

## 5. Equipment- und Platzierungsgrenze

Der MVP-Shop installiert nur eine fest codierte Whitelist von 16 bestehenden Artikel-IDs über `ShopService._slot`. Die vorhandenen Slots sind Tent, Lamp, Exhaust, Carbon Filter, Circulation, Measurement, Timer, Security, Pot und Utility.

Die 148 neuen Produkt-IDs sind eigenständige IDs; keine davon ist in dieser MVP-Whitelist enthalten. Das neue Produktmodell enthält außerdem kein explizites `equipment_slot`-/Placement-Feld. `tier` und `tier_slot` sind Qualitäts-/Sortimentsstufen und dürfen nicht als Raum-Slot interpretiert werden.

Folgen:

- Ein Produktkauf über den bestehenden `ShopService` ist nicht möglich, solange es nicht in einem `ShopCatalog` liegt.
- Selbst bei einem Adapter würde `equipItem` alle neuen IDs als `notEquipment` zurückweisen.
- Produktnamen, Kategorie oder `sim_stats` reichen nicht als sichere Grundlage für automatische Slot-Zuordnung.
- Bundles und Systeme benötigen gegebenenfalls mehrere Platzierungen oder einen eigenen Installationsvertrag.

**Abhängigkeit:** DMI-ADR-06 muss eine explizite, versionierte Equipment-/Placement-Zuordnung freigeben. Bis dahin bleiben alle neuen Produkte normale Katalog-/Inventardaten ohne Installationswirkung.

## 6. Vorläufige Zuordnung zum bisherigen MVP-Sortiment

| Bestehende MVP-IDs | Nahe neue Produktbereiche | Entscheidung |
|---|---|---|
| `grow_tent` | `tents_structures` | Keine ID-Ersetzung; Produktwahl/Upgrade-Pfad separat definieren. |
| `led_lamp`, `timer` | `lighting` | Getrennte Produkt-IDs; Timer ist teils Bundle-Komponente. |
| `exhaust_fan`, `carbon_filter`, `circulation_fan` | `ventilation_akf` | Neue Produkte enthalten teils kombinierte Lüftungssets und Filter-Verbrauchsgüter. |
| `thermo_hygrometer` | `meters_diagnostics` | Nur fachlich ähnlich; Sensorik-/Messwerte separat mappen. |
| `tent_lock` | `security_kcang` | Schloss-/Sicherheitsfunktion, aber teilweise kombinierte Sets. |
| `fabric_pot`, `substrate_mix` | `containers_substrates_soil`, `living_soil_organics`, `soilless_media` | Neue Bundles kombinieren Töpfe und Medien; keine 1:1-IDs. |
| `nutrient_set` | `nutrients_biology` | Verbrauchs- und Nährstoffeffekte benötigen eigene Typisierung. |
| `pruning_scissors`, `drying_net`, `storage_jars`, `precision_scale`, `lockable_box` | `post_harvest`, teilweise `security_kcang` | Mehrere Funktionen können in einem Paket gebündelt sein. |
| `watering_can` | kein eindeutiges Äquivalent | Eigene Zuordnung/Produktdefinition erforderlich. |
| `*_seed_pack` | ausgeschlossen | Saatgut gehört in den separaten Seedshop `S02_seedshop`. |

Keine bestehende Artikel-ID darf durch eine neue ID ersetzt oder aus Saves entfernt werden. Die Inventar- und Raumzustände referenzieren bisherige IDs dauerhaft.

## 7. Noch offene Implementierungs- und Review-Arbeit

1. DMI-ADR-01, 03, 04 und 06 fachlich freigeben oder korrigieren.
2. Produkt-/Kategorie-Filter und Academy-Unlock-Brücke als getrennte Verträge spezifizieren.
3. Typisierte Zuordnung von `sim_stats` zu Simulationseffekten erstellen; unbekannte Werte müssen erhalten bleiben.
4. Verbrauchs- und Verschleißmodell für die 35 Verbrauchsprodukte und 113 nicht als Verbrauchsgut markierten Produkte definieren.
5. Versionierte Produkt-zu-Equipment-Slot-/Placement-Matrix erstellen; Bundles separat behandeln.
6. Adaptertests für 148 stabile Produkt-IDs, 28 Marken, alle 13 Kategorien, Preisfelder, Unlock-OR, Verbrauch und Equipment-Zuordnung ergänzen.
7. Erst nach fachlicher Freigabe Shop-UI, Kauftransaktionen, Inventar und Equipment in einer rückwärtskompatiblen Migration anbinden.

## 8. Abnahmekriterien für DMI-03 Runtime

- 148 Produkte und 28 Marken werden vollständig und verlustfrei geladen.
- Alle Produkt-IDs und Brand-Referenzen sind eindeutig und gültig.
- Alle 13 Sortimentkategorien bleiben von Academy-Unlock-Kategorien getrennt.
- Produktverfügbarkeit folgt nur der freigegebenen Unlock-Regel; OR-Referenzen sind getestet.
- Kaufpreise verwenden ausschließlich die freigegebene Coin-Preisquelle.
- Das bisherige 457-Coin-MVP-Starter-Setup und die 23 MVP-Artikel bleiben bis zu einer expliziten Migration unverändert.
- Verbrauch, Haltbarkeit, `sim_stats` und Bundles werden nicht durch heuristische Annahmen abgebildet.
- Kein neues Produkt wird ohne explizite Placement-Zuordnung installierbar.
- Bestehende Shop-, Inventar-, Equipment- und Save-Regressionstests bleiben grün.
