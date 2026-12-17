# GrowCrafter Academy – Datenmodell & Dokumentationspaket

**Stand:** 15.12.2026 · **KCanG-Datenbasis im Paket:** 09.12.2026

## Laufzeit-Datenassets

- `game_assets/runtime/data/skill_tree.json` (Schema 1.1.0): 9 Haupt-Tracks, 27 Stufen und 157 Kurseinheiten; 8 Spezial-Seminare mit je 3 Einheiten; Prüfungsregeln, XP-/Rang-System (Level 1–30) sowie die 11 kanonischen Szenen.
- `game_assets/runtime/data/growshop_catalog.json` (Schema 1.0.0): 28 fiktive Hersteller und 148 Produkte für `S01_growshop`.
- `game_assets/runtime/data/seedshop_catalog.json` (Schema 1.1.0): 5 externe Seed-Breeder plus In-House-Zucht, insgesamt 34 Angebote (19 Saatgut-Sorten und 15 Stecklinge) für `S02_seedshop`.

Die Dateien sind als Flutter-Assets registriert. Sie ersetzen **nicht** die bestehenden MVP-Dateien `game_assets/runtime/data/catalog.json`, `game_assets/runtime/data/course_unlock_map.json` oder die vorhandenen Dart-Modelle. Die Integration in die Laufzeit erfolgt erst nach Adapter-, Mapping- und Migrationsprüfungen (siehe `docs/implementation/DATENMODELL-INTEGRATION-TODOS.md`).

## Fachliche Dokumentation

- [Kurs- und Skillsystem](KURS_UND_SKILLSYSTEM.md)
- [Growshop-Produkte](GROWSHOP_PRODUKTE.md)
- [Seedshop-Produkte](SEEDSHOP_PRODUKTE.md)

## Wichtige Integrationshinweise

- `skill_tree.json` referenziert die Kataloge über ihre Repository-Pfade unter `game_assets/runtime/data/`.
- Szenen-IDs und Bezeichnungen entsprechen dem kanonischen Register in `docs/assets/SCENE_REGISTRY.md`.
- Die KCanG-Angaben sind ein dokumentierter Datenstand und müssen vor einer produktiven Veröffentlichung rechtlich erneut geprüft werden.
