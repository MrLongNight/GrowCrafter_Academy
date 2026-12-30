# DMI-01 – Bestandsaufnahme und Datenmodell-Mapping

**Stand:** 15.12.2026  
**Branch:** `main`  
**Status:** Bestandsaufnahme und Read-only Adapter abgeschlossen; Parser-/Round-trip-/Referenztests einschließlich Fehlerfällen sind durch Flutter-Test- und Core-Coverage-Gates validiert. Unterstützt werden die Katalogversionen `1.0.0` und `1.1.0`; unbekannte Versionen werden abgelehnt. Runtime-Migration bleibt bis zu den Architekturentscheidungen gesperrt.

## 1. Bestand der bestehenden Laufzeit

### Growshop / Economy

| Bestandteil | Datei | Aktueller Vertrag / Verwendung |
|---|---|---|
| Katalogmodell | `lib/core/economy/shop_catalog.dart` | `ShopCatalog.fromJson` erwartet `schemaVersion: 1` und `items[]`. |
| Artikelmodell | `lib/core/economy/shop_catalog.dart` | Pflichtfelder: `id`, `categoryId`, `nameKey`, positive ganzzahlige `basePrice`, `starterSetup`, `specs`. Unbekannte Felder bleiben in `additionalFields` erhalten. |
| Kauf-/Inventarlogik | `lib/core/economy/shop_service.dart` | Kauf prüft genau eine `categoryId` gegen `CourseUnlockState.unlockedCategoryIds`; Inventar und Equipment referenzieren stabile Artikel-IDs. |
| UI / Laden | `lib/ui/shop/shop_screen.dart` | Lädt ausschließlich `game_assets/runtime/data/catalog.json` und `game_assets/runtime/data/course_unlock_map.json`; die zwei Tabs sind Katalog und Inventar. |
| Unlock-Mapping | `lib/core/courses/course_unlock_models.dart` | `CourseUnlockMap` ordnet jeden bestehenden Kursteil genau einer Shop-Kategorie zu. |
| Aktuelle Daten | `game_assets/runtime/data/catalog.json`, `game_assets/runtime/data/course_unlock_map.json` | 23 MVP-Artikel und sieben Kursabschnitte/Kategorien. |

**Kompatibilitätsgrenze:** `ShopCatalog` kann die neuen Growshop-Produkte nicht direkt lesen. Die neue Datei hat ein anderes Root-Schema und keine MVP-Felder wie `categoryId`, `nameKey`, `basePrice` oder `starterSetup`. `ShopService` benötigt außerdem eine einzelne Kategorie pro kaufbarem Artikel und die vorhandene Inventory-/Equipment-Identität.

### Academy / Kurssystem

| Bestandteil | Datei | Aktueller Vertrag / Verwendung |
|---|---|---|
| Kursdomäne | `lib/core/courses/course_models.dart` | `Course → CoursePart → Section`; Typen: basic/advanced/expert/seminar und fünf vordefinierte Tracks. |
| Fortschritt | `lib/core/courses/course_progress.dart` | Fortschritt bezieht sich auf `courseId` und `partId`, nicht auf Skill-Tree-Unit-IDs. |
| Unlocks | `lib/core/courses/course_unlock_models.dart` | Persistiert abgeschlossene Kurs-/Teil-IDs, freigeschaltete Kurs-IDs und Shop-Kategorien. |
| Unlock-Regeln | `lib/core/courses/course_unlock_service.dart` | Schaltet beim Abschluss eines Kursteils genau die in `CourseUnlockMap` hinterlegte Kategorie frei. |
| Content-Lader | `lib/data/content/course_content_loader.dart` | Lädt Markdown je Sprache/Kurs/Teil und validiert Front Matter, Quellen und Review-Status. |
| Prüfungen | `lib/core/courses/exam_question.dart`, `exam_attempt.dart`, `exam_engine.dart` | Bestehende Pools enthalten Multiple-Choice-Fragen mit `partId`, `sectionRef`, vier Antworten, Quellen und Review-Status; Engine erwartet feste Mindestgrößen/Prüfungsparameter. |
| Tatsächliche Content-Dateien | `game_assets/runtime/content/de/indoor_basics/seeds_genetics.md` | Aktuell nur ein einzelner Markdown-Content-Einstieg; keine importierte Skill-Tree-Lektions- oder Quiz-Pool-Sammlung. |

**Kompatibilitätsgrenze:** Das vorhandene Kursmodell ist ein redaktionelles Content-/Progressionsmodell. Es bildet weder die neuen Track-/Stage-/Unit-Hierarchien noch Quiz-Regeln pro Tier, XP-Quellen, Spieler-Ränge und Seminar-Metadaten vollständig ab. Die neuen Einheiten besitzen derzeit nur ID, Titel und Kategorie-Unlocks; sie enthalten keine Markdown-Content-Referenz und keine ausformulierten Quizfragen.

## 2. Struktur des neuen Pakets

| Datenquelle | Struktur | Umfang / Besonderheiten |
|---|---|---|
| `game_assets/runtime/data/skill_tree.json` | `tracks → stages → units`, `special_seminars`, Quiz-Regeln, XP-Quellen, Ränge, Szenenreferenz | 9 Tracks, 27 Stufen, 157 Units, 8 Seminar-Metadatensätze; 11 kanonische Szenen-IDs. |
| `game_assets/runtime/data/growshop_catalog.json` | `brands[]`, `products[]` | 28 Marken, 148 Produkte, 13 Produktkategorien; `schema_version: "1.0.0"`. |
| `game_assets/runtime/data/seedshop_catalog.json` | `breeders[]`, `products[]`, `kcang_rules` | 6 Breeder-/In-House-Einträge, 34 Produkte (Saatgut und Klone); `schema_version: "1.1.0"`. |

### Schlüsselbeziehungen

- Skill-Tree-Units vergeben `unlocks_categories[]`.
- Katalogprodukte referenzieren mit `unlock_any_of[]` eine oder mehrere Unit-IDs.
- Alle 301 Unlock-Referenzen der beiden Produktkataloge zeigen auf gültige Academy-Unlock-IDs: 157 Unit-IDs plus 8 Seminar-IDs (`SEM_01` bis `SEM_08`). Die Seminar-IDs sind Metadaten-Unlocks; sie sind keine ausformulierten Seminar-Units.
- Growshop-Produkte referenzieren eine existierende `brand_id`; Seedshop-Produkte referenzieren einen existierenden `breeder_id`.
- Growshop und Seedshop sind zwei eigenständige Shops (`S01_growshop`, `S02_seedshop`), keine zwei Kategorien desselben MVP-Katalogs.

## 3. Empfohlenes Ziel-Mapping

### 3.1 Eigenständige, versionierte Datenadapter

Nicht die vorhandenen MVP-Parser erweitern, bis deren Vertrag unklar wird. Stattdessen neue Parser/Modelle unter klar getrennten Namen einführen:

- `AcademySkillTree`: Tracks, Stages, Units, Seminar-Metadaten, Quiz-Regeln, XP-Quellen, Ränge und Szenenreferenzen.
- `ExternalShopCatalog` (oder getrennte Growshop-/Seedshop-Modelle): Shop-Metadaten, Marken/Breeder und Produkte. Produktspezifische Daten wie `sim_stats`, `genetics` und `agronomic_specs` müssen verlustfrei erhalten bleiben.
- Schema-Versionen als Strings lesen und explizit unterstützen (`1.0.0`, `1.1.0`); unbekannte Hauptversionen ablehnen. Unbekannte optionale Felder nicht verwerfen. Der Parser bewahrt das vollständige Quelldokument im Round-trip.

### 3.2 Unlock-Brücke

Die neue Unlock-Beziehung ist andersherum und granularer als das MVP-Mapping:

1. Ein Produkt ist verfügbar, wenn mindestens eine ID aus `unlock_any_of` als abgeschlossen gilt (OR-Semantik).
2. Eine abgeschlossene Unit kann mehrere Shop-Kategorien über `unlocks_categories[]` freischalten.
3. Der bestehende MVP-Service kennt nur Kursabschnitt → eine Kategorie. Diese Logik darf nicht stillschweigend für den neuen Skill Tree wiederverwendet werden.
4. Vor Implementierung muss fachlich festgelegt werden, ob Unit-Abschluss allein genügt oder ob die zugehörige Tier-Prüfung bestanden sein muss. Die JSON-Datei enthält Prüfungsregeln pro Unit-Tier und Stufe, aber keine explizite Verknüpfung eines einzelnen Produkts mit einer bestandenen Prüfung.
5. Die vorhandenen `completedPartKeys` bleiben rückwärtskompatibel; neue Unit-Abschlüsse brauchen eigene persistierte IDs bzw. einen versionierten Save-Migrationsschritt.

### 3.3 Produkt- und Economy-Brücke

- `price_coins` ist der naheliegende Economy-Wert; `price_eur` bleibt Referenz-/Anzeigedatum. Vor der Migration Währungs-/Rundungsregeln bestätigen.
- `category` ist keine sichere Entsprechung zu einer bestehenden `categoryId`; die Kategorie-IDs und Unlock-Zuordnung müssen aus dem Skill Tree abgeleitet und validiert werden.
- `tier` und `tier_slot` bilden Varianten-/Sortimentslogik ab, nicht Equipment-Slots.
- `consumable`, `durability_grows` und `sim_stats` müssen in die Inventar-, Verschleiß- und Simulationsdomäne gemappt werden. Bis dahin dürfen sie nicht in `ShopItem.specs` mit impliziten Annahmen umgewandelt werden.
- `starterSetup` existiert im neuen Datenmodell nicht. Die MVP-Startausstattung muss separat und explizit definiert werden.
- Seedshop-Produkte benötigen eine eigene Kauf-/Bestandslogik. Insbesondere `unit_type: seeds|clone` und `kcang_counts_as_plant_on_purchase` sind keine generischen Shop-Specs.

### 3.4 Kurs- und Prüfungsbrücke

- Track/Stage/Unit-IDs nicht künstlich in `CoursePart`/ `Section` pressen. Die Hierarchie muss als eigene Academy-Domäne abgebildet werden.
- Die bestehenden Markdown-Content-Dokumente können als Content-Backend wiederverwendet werden, sobald jede Unit eine explizite Content-Referenz und geprüfte Quellen besitzt.
- Die neuen `exam`-/Quiz-Parameter lassen sich nicht 1:1 in die bestehende `ExamEngine` übernehmen, solange Pool-ID, Fragenabdeckung und Poolgrößen fehlen.
- Die acht Seminare enthalten aktuell nur `units_count: 3`, nicht drei konkrete Unit-Datensätze pro Seminar. Das sind 24 noch zu erstellende Einheiten, keine bereits importierbaren Inhalte.
- Spieler-Ränge und XP-Quellen benötigen eine getrennte Progressionsdomäne; nicht in `CourseProgress` hineinmischen.

## 4. Offene Architekturentscheidungen vor der Runtime-Implementierung

| ID | Entscheidung | Warum vor Code klären? |
|---|---|---|
| DMI-ADR-01 | Unit-Abschluss oder bestandene Tier-Prüfung als Produkt-Unlock? | Verändert Kaufberechtigung und Progressionslogik. |
| DMI-ADR-02 | Neue Unit-/Stage-Progression separat persistieren oder Save-Schema erweitern? | Save-Kompatibilität und Migration. |
| DMI-ADR-03 | Coins als alleiniger Kaufpreis oder `price_eur` nur redaktioneller Vergleichswert? | Economy-Balance und Anzeige. |
| DMI-ADR-04 | Starter-Setup für das neue Sortiment? | Neues Datenpaket enthält kein `starterSetup`. |
| DMI-ADR-05 | Seedshop-Stecklinge in welcher Feature-Phase aktivieren? | Clone-Kauf verändert sofortige Pflanzenzählung und benötigt eigene Regeln. |
| DMI-ADR-06 | Welche neuen Produkte sind tatsächlich installierbares Equipment? | Nur ein Teil der 148 Produkte passt auf bestehende Equipment-Slots. |

## 5. Validierungsbefund

- Beide Kataloge und der Skill Tree sind syntaktisch valides JSON.
- Produkt-IDs sind innerhalb der beiden Kataloge eindeutig.
- Alle Produkt-Brand-/Breeder-Referenzen sind auflösbar.
- Alle Produkt-Unlock-Referenzen zeigen auf existierende Academy-Unlock-IDs (Units und Spezial-Seminare).
- Die bestehenden MVP-Assets und Parser sind weiterhin eigenständig vorhanden.
- Der neue Datenbestand ist als Flutter-Asset registriert, aber noch nicht von der Laufzeit geladen.

## 6. Implementierungsstand und nächster Schritt

**DMI-01B – Read-only Adapter: implementiert.** `AcademySkillTree` und `ProductCatalog` lesen die drei versionierten Datenassets, stellen die benötigten IDs und Hierarchien bereit, bewahren unbekannte Quelldaten und validieren die Produkt-Unlock-Referenzen. Der Quality-Check auf `main` hat Dart-Analyse, Unit-/Widget-Tests und Core-Coverage erfolgreich durchlaufen; der separate Asset-Testschritt scheiterte unabhängig davon an drei Fehlern in `test_sync_scene_direct.py`.

**Nächster Schritt: DMI-ADR-01 bis DMI-ADR-06.** Vor jeder Runtime-Integration müssen die fachlichen Entscheidungen zu Unlock-Voraussetzungen, Progressions-Persistenz, Preisquelle, Starter-Setup, Clone-Aktivierung und Equipment-Klassifizierung dokumentiert werden. Bis dahin bleiben bestehende Kauf-, Unlock-, Save- und UI-Verträge unverändert.

## 7. DMI-02 – Kursnavigation

Der detaillierte Abgleich der neuen Track-/Stage-/Unit-Hierarchie, der MVP-Kerntracks T1/T8/T9, der Prüfungsgrenzen und der 24 fehlenden Seminar-Units ist in [DMI-02-Kursstruktur-Mapping](DMI-02-KURSSTRUKTUR-MAPPING.md) dokumentiert. Die bestehende `Course → CoursePart → Section`-Domäne bleibt davon getrennt.

## 8. DMI-03 – Growshop

Der detaillierte Abgleich von 148 Produkten/28 Marken, 13 Quellkategorien, Unlock-Beziehungen, Preisen, Verbrauch/Haltbarkeit, `sim_stats`, Inventar-IDs und Equipment-Slots ist in [DMI-03-Growshop-Mapping](DMI-03-GROWSHOP-MAPPING.md) dokumentiert. Es wurden keine bestehenden MVP-Shop-, Kauf-, Inventar- oder Equipment-Verträge geändert.


## 9. DMI-04 – Seedshop und Pflanzen-/Clone-Vertrag

Der detaillierte Abgleich von 34 Seedshop-Angeboten/6 Breeder, 19 Saatgut- und 15 Clone-Angeboten, 65 gültigen Unlock-Referenzen, Pack-/Einzelsamenbestand sowie den Grenzen von `PlantActions.plantSeed`, Pflanzenlimit und F1-Clone-Sperre ist in [DMI-04-Seedshop-Mapping](DMI-04-SEEDSHOP-MAPPING.md) dokumentiert. Der bestehende Simulations-Pflanzencheck greift beim Einpflanzen; er implementiert keinen Clone-Kauf, der eine Pflanze bereits beim Kauf zählt. Rechtsannahmen bleiben bis zum aktuellen Legal Review unverändert und nicht als Rechtsberatung zu verstehen.
