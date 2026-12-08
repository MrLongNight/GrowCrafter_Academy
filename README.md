# Grow Academy

Grow Academy ist ein mobiles Lernspiel und eine realistische Anbausimulation im Comic-Stil.
Das Projekt richtet sich an Erwachsene ab 18 Jahren und verwendet zuerst Deutsch und Englisch,
ohne Server, Account oder Tracking im MVP.

## Dokumente

- [Arbeitsanweisungen](agents.md)
- [Anforderungen](ANFORDERUNGEN.md)
- [Compliance](COMPLIANCE.md)
- [Asset-Vorgaben](ASSETS.md)
- [MVP-Plan](MVP-Implementierungsplan.md)
- [Feature-Roadmap](Features-Implementierungsplan.md)
- [Entscheidungen](DECISIONS.md)

## Entwicklung

```bash
flutter pub get
dart format --set-exit-if-changed .
flutter analyze
flutter test
dart run tool/check.dart
```
