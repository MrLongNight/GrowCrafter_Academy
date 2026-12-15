# DMI-04 – Seedshop-Katalog und Pflanzen-/Clone-Vertrag

**Stand:** 15.12.2026  
**Quelle:** `assets/data/seedshop_catalog.json` (Schema `1.1.0`)  
**Status:** Struktur- und Referenzabgleich abgeschlossen. Laufzeitintegration, Kaufverhalten und rechtliche Pflanzenzählung bleiben gesperrt.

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
| Packgrößen 1 / 3 / 5 | 15 / 17 / 2 |

Die IDs der 34 Produkte sind eindeutig. Alle 34 `breeder_id`-Referenzen zeigen auf einen vorhandenen Eintrag. Der Katalog führt Coins und EUR-Werte getrennt als `price_coins` und `price_eur`; die Laufzeit darf daraus ohne freigegebene Economy-Entscheidung keine Umrechnung ableiten.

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

## 4. Pflanzenzählung und Rechts-Gate

Der Katalog enthält `kcang_rules` sowie pro Produkt `kcang_counts_as_plant_on_purchase`. Diese Angaben sind Datenbehauptungen mit einem eingetragenen Rechtsstand, keine verbindliche Rechtsprüfung.

**Daher ausdrücklich nicht implementieren, bevor eine aktuelle fachlich/rechtliche Freigabe vorliegt:**
- Kaufblockaden anhand einer vermeintlich verbindlichen Pflanzenobergrenze;
- automatische Erhöhung oder Reduktion eines rechtlichen Pflanzenzählers;
- Ableitung der Zahl rechtlich relevanter Pflanzen aus `pack_size`;
- Behandlung von Samen, gekeimten Samen, bewurzelten Stecklingen und Pflanzen im Besitz als identische Zustände.

Für die technische Domäne sind mindestens getrennte Ereignisse/Zustände nötig: Angebot gekauft, Saatgutbestand erhalten, Clone-Bestand erhalten, Pflanze tatsächlich instanziiert und Pflanze entfernt. Welche davon rechtlich gezählt werden, ist ausschließlich nach dokumentierter Legal-Freigabe festzulegen. Bis dahin bleibt die bestehende MVP-Rechtslogik unverändert.

## 5. Phasenabgrenzung

Die Feature-Roadmap verschiebt Stecklinge und Mutterpflanzen in eine spätere Feature-Phase. DMI-04 integriert deshalb jetzt ausschließlich das versionierte Quellmodell und dessen Validierung. Keine Clone-Kaufaktion, Mutterpflanzenraum-Funktion, Pflanzeninstanziierung oder neue Pflanzenlimit-Logik wird vorgezogen.

## 6. Abnahmekriterien für spätere Runtime-Integration

- 6 Breeder-Einträge und 34 Produkte werden vollständig und verlustfrei geladen.
- 19 Samen- und 15 Clone-Angebote bleiben typisiert unterscheidbar.
- Produkt- und Breeder-IDs sind eindeutig bzw. auflösbar.
- Packgröße, Preisfelder, Genetik, Agronomie und unbekannte Felder bleiben erhalten.
- Unlock-Listen folgen getesteter OR-Semantik.
- Kauf, Bestand und Pflanzeninstanziierung sind getrennte Vorgänge.
- Keine rechtliche Zählung oder Kaufblockade ohne dokumentierte Legal-Freigabe.
- Bestehende MVP-Shop-, Savegame- und Rechtsregressionen bleiben unverändert grün.

## 7. Nächste Schritte

1. DMI-ADR-01/02/03/04/05/06 als explizite Produkt-/Architekturentscheidungen behandeln; offene Rechtsfragen nicht durch technische Defaults ersetzen.
2. Seedshop-spezifische Parser- und Regressionstests für die obigen Abnahmekriterien ergänzen, soweit nicht bereits durch generische Katalogtests abgedeckt.
3. Erst nach Feature-Freigabe und Legal Review einen separaten Seedshop-Bestand-/Kaufadapter implementieren.
