# GrowCrafter Academy

GrowCrafter Academy ist ein mobiles Lernspiel und eine realistische Anbausimulation im Comic-Stil.
Das Projekt richtet sich an Erwachsene ab 18 Jahren und verwendet zuerst Deutsch und Englisch,
ohne Server, Account oder Tracking im MVP.

## Dokumente

- [Arbeitsanweisungen](agents.md)
- [Anforderungen](docs/ANFORDERUNGEN.md)
- [Compliance](docs/COMPLIANCE.md)
- [Asset-Vorgaben](docs/ASSETS.md)
- [MVP-Plan](docs/MVP-Implementierungsplan.md)
- [Feature-Roadmap](docs/Features-Implementierungsplan.md)
- [Entscheidungen](docs/DECISIONS.md)

## Entwicklungsworkflow

- Ausschließlich direkt auf `main` arbeiten und committen.
- Keine Feature-Branches und keine Pull Requests erstellen oder verwenden.
- Nach jedem Task die lokalen Qualitätsprüfungen und GitHub Actions auf `main` kontrollieren.
- Details und verbindliche Regeln stehen in [agents.md](agents.md).

## Entwicklung

```bash
flutter pub get
flutter gen-l10n
dart format --set-exit-if-changed .
flutter analyze --fatal-infos
flutter test
dart run tool/check.dart
```
