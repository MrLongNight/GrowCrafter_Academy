# COORDINATION — Steuerungs- & QM-Gedächtnis (max. 40 Zeilen)

PIPELINE_STATE: ACTIVE
# Werte: ACTIVE | PAUSED | PAUSED:<LANE1>,<LANE2>  (Not-Aus/Pause durch Nutzer)

LAST_CHECKED_COMMIT: 162fda38
# Doku-Stand vor diesem Update: 8232091c

ACTIVE_CHECK: none
# Format: <actor> | <UTC-ISO> | lock_until=<UTC-ISO> (Sperre 30 Min., nicht doppelt prüfen)

CI_STATUS_MAIN: RED
# Run 52439106565 (162fda38): alle Flutter-Tests grün; einziger Fehler:
# tool/assets/test_s01_growshop_scene_manifest.py:65 nach 79c431fb -> ASSETS-08.

ACTIVE_GATES:
- Bis DEV-07 erledigt: CI-Tags nur im letzten Commit eines Pushs wirksam -> einzeln pushen.
- Datei-Sperre lib/game/growshop_scene_stage.dart & seedshop_scene_stage.dart:
  erst ASSETS-08 (Padding-Tabellen raus + S01-Gate), danach WORLD-01/05.
- Hauptspiel bleibt ohne flutter_scene (DEV-10) bis LAB-01 abgenommen ist.

WAITING_ON_USER (nicht in jedem Lauf wiederholen):
- CHAR-12: Zustimmung (JA/NEIN) + Quellpfad für 2D-Figuren aus NPC-Bogen (ohne Nike-Logo).
- OPTIK-GATES: S01 nach ASSETS-08 sowie LAB-01 (flutter_scene + 3D-Pflanzen) nimmt nur der Nutzer ab.
