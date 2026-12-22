# GrowCrafter Academy

GrowCrafter Academy ist ein mobiles Lernspiel und eine realistische Anbausimulation im Comic-Stil.
Das Projekt richtet sich an Erwachsene ab 18 Jahren und verwendet zuerst Deutsch und Englisch,
ohne Server, Account oder Tracking im MVP.

## Dokumente

- [Arbeitsanweisungen](agents.md)
- [Anforderungen](docs/product/ANFORDERUNGEN.md)
- [Compliance](docs/legal/COMPLIANCE.md)
- [Asset-Vorgaben](docs/assets/ASSETS.md)
- [MVP-Plan](docs/implementation/MVP-Implementierungsplan.md)
- [Feature-Roadmap](docs/implementation/Features-Implementierungsplan.md)
- [Entscheidungen](docs/architecture/DECISIONS.md)

## Datenbestand der Academy

Die folgenden Sollwerte werden im Flutter-Quality-Check gegen die tatsächlichen JSON-Assets geprüft. Änderungen an den Katalogdaten müssen deshalb die dokumentierten Zahlen und den Regressionstest gemeinsam aktualisieren.

| Datenbereich | Dokumentierter Umfang |
|---|---:|
| Skill-Tree-Tracks | 9 |
| Skill-Tree-Stufen | 27 |
| Skill-Tree-Units | 157 |
| Spezial-Seminare (Metadatensätze) | 8 |
| Growshop-Marken | 28 |
| Growshop-Produkte | 148 |
| Seedshop-Breeder | 6 |
| Seedshop-Angebote | 34 |

<!-- data-inventory: tracks=9 stages=27 units=157 seminars=8 growshop_brands=28 growshop_products=148 seedshop_breeders=6 seedshop_products=34 -->

## Entwicklungsworkflow

- Ausschließlich direkt auf `main` arbeiten und committen.
- Keine Feature-Branches und keine Pull Requests erstellen oder verwenden.
- Nach jedem Task die GitHub Actions auf `main` als verbindliche Qualitätsprüfung kontrollieren. Eine lokale Flutter-/Dart-Toolchain ist nicht erforderlich.
- Details und verbindliche Regeln stehen in [agents.md](agents.md).

## Qualitätsprüfung

GitHub Actions führen nach jedem Push auf `main` automatisch die verbindlichen Prüfungen aus: Abhängigkeiten installieren, Lokalisierungen generieren, Dart-Formatierung, strenge Flutter-Analyse, Unit-/Widget-Tests mit Coverage, Core-Coverage-Gate, Projekt-Guardrails und Android-APK-Build. Maßgeblich ist ein vollständig grüner Run. Eine lokale Flutter-/Dart-/Android-SDK-Installation wird nicht vorausgesetzt oder angefordert; manuelle Spieltests verwenden das von GitHub Actions erzeugte APK-Artefakt.
