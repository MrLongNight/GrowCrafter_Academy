# Lane `CHAR` — 3D-Charakter & Steuerung

## `CHAR-02` · `P1` · `READY_FOR_QM` — 30 neue Quaternius-UAL-Animationen an Spielaktionen anbinden
- **Commits:** `2ee0ffc5`, `2fffc989`, `da870da0` *(CI `51881751650` läuft noch)*
- **Scope:** `lib/game/character/**`, `lib/game/walker_character.dart`, `test/game/modular_3d_character_phase_a_test.dart`.

## `CHAR-03` · `P1` · `READY_FOR_QM` — Kleiderschrank- & Touch-Steuerungs-Feinschliff
- **Commits:** Wird mit der Implementierung ergänzt.
- **Scope:** `lib/ui/character/character_designer_screen.dart`, `lib/game/walker_character.dart`, `test/game/**`, `test/ui/character_designer_screen_test.dart`.
- **Ergebnis:** Kategorien bleiben vollständig lesbar; Zielindikator erscheint nur bei Tap-/Hotspot-Wegpunkten und ist besser erkennbar. Alle drei Steuerungsmodi sind durch Widget-Tests abgedeckt.
