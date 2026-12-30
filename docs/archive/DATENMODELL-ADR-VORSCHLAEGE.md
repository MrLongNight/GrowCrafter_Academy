# Datenmodell-Integration – ADR-Vorschläge

**Stand:** 15.12.2026  
**Status:** Vorschläge zur fachlichen Freigabe; keine dieser Entscheidungen ist bereits als verbindlicher Produktbeschluss zu verstehen.

Diese Vorschläge ermöglichen eine risikoarme Runtime-Migration, ohne bestehende MVP-Verträge stillschweigend zu verändern.

## DMI-ADR-01 – Produkt-Unlocks

**Vorschlag:** Ein Produkt wird verfügbar, sobald mindestens eine ID aus `unlock_any_of` als abgeschlossen persistiert ist (OR-Semantik). Ein Unit-Abschluss genügt; eine Tier-Prüfung wird nur dann zusätzliche Voraussetzung, wenn das Datenmodell dafür eine explizite Referenz definiert.

**Begründung:** Die Produktdaten referenzieren Units/Seminare, nicht konkrete Prüfungsversuche. Eine implizite Prüfungsabhängigkeit wäre aus den vorhandenen Produktdaten nicht zuverlässig ableitbar.

**Folgen:** Unlock-Service muss Unit-/Seminar-Abschlüsse getrennt vom bisherigen `CourseUnlockMap` auswerten. Bestehende MVP-Freischaltungen bleiben unverändert.

## DMI-ADR-02 – Progression und Save-Kompatibilität

**Vorschlag:** Neue Track-/Stage-/Unit-Progression zunächst in einem separaten, versionierten Save-Namespace persistieren. Bestehende `completedPartKeys` und vorhandene Save-Felder werden weder umgedeutet noch gelöscht.

**Begründung:** Das neue Modell hat andere Identitäten und Hierarchien als `Course → CoursePart → Section`. Eine direkte Umdeutung erzeugt nicht reversible Migrationen.

**Folgen:** Neue IDs werden stabil als String gespeichert. Eine spätere Zusammenführung ist nur über eine explizite Migration mit Backup-/Rollback-Strategie zulässig.

## DMI-ADR-03 – Preisquelle

**Vorschlag:** `price_coins` ist der alleinige operative Kaufpreis der In-Game-Economy. `price_eur` bleibt ein redaktioneller Referenzwert und darf weder Wallet-Abbuchungen noch Wechselkurse steuern.

**Begründung:** Die Laufzeit verwendet eine interne Coin-Währung. Ein Euro-Wert im Katalog ist ohne definierte Echtgeld-Zahlungsstrecke keine sichere Preisquelle.

**Folgen:** Parser und UI müssen beide Felder getrennt halten. Kauftransaktionen verwenden ausschließlich validierte Coin-Ganzzahlen.

## DMI-ADR-04 – Starter-Setup

**Vorschlag:** Das bestehende MVP-Starter-Setup bleibt bis zu einer separat gepflegten, expliziten Starter-Definition unverändert. Neue Katalogprodukte sind standardmäßig keine Starter-Geschenke.

**Begründung:** Das neue Datenpaket enthält kein äquivalentes `starterSetup`-Feld. Eine automatische Ableitung aus Tier oder Kategorie wäre spekulativ.

**Folgen:** Keine automatische Erstinventar-Befüllung aus dem neuen Katalog. Starter-IDs werden später in einer eigenen, testbaren Konfiguration festgelegt.

## DMI-ADR-05 – Seedshop-Klone

**Vorschlag:** Angebote mit `unit_type: "clone"` bleiben im UI und in Kauftransaktionen deaktiviert, bis die nachgelagerte Clone-/Mutterpflanzen-Phase (F1) implementiert und rechtlich/fachlich geprüft ist. Saatgut-Angebote können unabhängig davon behandelt werden.

**Begründung:** Klone verändern Pflanzenbestand und -zählung unmittelbar und benötigen eigene Mutterpflanzen-, Inventar-, Platz- und Compliance-Regeln.

**Folgen:** Clone-Angebote müssen klar als noch nicht verfügbar gekennzeichnet werden. Keine Clone-Bestandsbuchung und keine Pflanzenzählung beim Kauf vor F1.

## DMI-ADR-06 – Equipment-Klassifizierung

**Vorschlag:** Ein Produkt wird nur dann als platzierbares/installierbares Equipment behandelt, wenn eine explizite Zuordnung zu einem unterstützten Equipment-Slot und ein gültiger Platzierungsvertrag vorliegen. Alle übrigen Produkte bleiben normale Shop-/Inventarartikel oder Verbrauchsgüter.

**Begründung:** `tier` und `tier_slot` beschreiben Sortiments-/Freischaltungslogik und sind keine Equipment-Slots.

**Folgen:** Einführung einer separaten, versionierten Equipment-Zuordnung. Keine automatische Ableitung aus Produktkategorie, Namen oder `tier_slot`.

## Freigabe- und Implementierungsreihenfolge

1. Fachliche Freigabe oder Änderung der sechs Vorschläge.
2. Tests für Unlock-OR-Semantik, Save-Isolation, Coin-Preisquelle, Starter-Regression, Clone-Sperre und Equipment-Zuordnung.
3. Erst danach Runtime-Brücken und UI-Anbindung schrittweise implementieren.
4. Bestehende MVP-Daten und Save-Verträge bis zum Abschluss der Regressionstests unangetastet lassen.
