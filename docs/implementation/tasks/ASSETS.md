# Lane `ASSETS` — Asset-Pipeline & Keying

> **Chat-Ausgabe:** Im Chat nur kurz (Task-ID, Commit-Hash, 1–2 Zeilen Ergebnis). Alle Details/Probleme hier in die Datei schreiben.

## `ASSETS-04` · `P0` · `IN_PROGRESS` — Visuelle Szenenprüfung und Placement-Korrektur S01/S02
- **Auslöser:** Nutzer-Screenshots vom 26.12.2026 zeigen in S01 und S02 deutlich fehlerhafte Größen-/Positionsverhältnisse; Nutzer fordert die tatsächliche CI-Screenshot-Funktion und Korrekturen anhand der Renderings.
- **Scope:** `lib/game/**`, `game_assets/scenes/S01_growshop/**`, `game_assets/scenes/S02_seedshop/**`, `test_screenshots/**` (nur soweit für gezielte visuelle Verifikation erforderlich).
- **Pflichtablauf:** Gezielte Stage-A-Screenshots für `s01_growshop,s02_seedshop` per Commit-Tag `[ci:screenshots=s01_growshop,s02_seedshop]` erstellen, Artifact herunterladen und visuell prüfen; nicht nur Widgettests oder Manifestwerte als Sichtprüfung ausgeben. Placement-/Scale-Fehler anhand der gerenderten Screenshots und Asset-Alpha-Bounds korrigieren; danach erneut Screenshots erstellen und Vorher/Nachher vergleichen.

- **Erste Codeprüfung (26.12.2026):** S02-Importmetadaten für die beiden vollflächigen L0-Layer und die L1-Cleanplate enthalten jeweils `anchor_source: top_left`, aber `anchor_applied: center` und einen expliziten `anchor_warning`. Das ist ein belastbarer Import-/Metadaten-Widerspruch, aber noch nicht als alleinige Ursache der sichtbaren Fehlplatzierung bestätigt. Das Layout verwendet ein 1920×1080-Canvas mit zahlreichen festen Slot-Koordinaten und Skalierungen; diese müssen am echten Rendering validiert werden.
- **Screenshot-Ausführung:** Der Commit `fdc9f76` enthielt bereits den dokumentierten Trigger `[ci:screenshots=s01_growshop,s02_seedshop]` und `[ci:viewport=reference_16_9]`. Für genau diesen Commit liefert GitHub Actions jedoch weder über die Commit-Run-Abfrage noch über die nach `head_sha` gefilterte Run-Liste einen Workflow-Run. Damit liegt noch kein neues Screenshot-Artefakt vor. Der Screenshot-Workflow unterstützt laut `docs/testing/VISUAL_VERIFICATION_PLAN.md` den Commit-Tag; ein Workflow-Dispatch-Tool steht in der verfügbaren GitHub-Verbindung nicht bereit.
- **Weiterarbeit:** Task bleibt `IN_PROGRESS`. Keine willkürliche Änderung an Slot-Koordinaten oder Skalierungen, solange die tatsächlichen CI-Renderings nicht vorliegen. Nächster notwendiger Schritt ist, den Screenshot-Tag über einen Actions-auslösenden Push auszuführen und das Artefakt zu prüfen; anschließend S01/S02 iterativ korrigieren und erneut capturen.
- **Abnahmekriterium:** Reale Render-Screenshots beider Szenen geprüft; sichtbare Assets stehen an ihren vorgesehenen räumlichen Positionen und in plausibler Größe; Regressionstests grün. Keine Statusfreigabe ohne erneute Sichtkontrolle.
- **Nutzerreferenzen:** Growshop und Seedshop Screenshots vom 26.12.2026 (Chat-Uploads); dienen als Ist-Zustand, nicht als Golden-Referenz.

## `ASSETS-05` · `P1` · `OPEN` — Cannabis-GLB-Kandidaten für den In-Game-Vergleich assetseitig vorbereiten
- **Abhängigkeit:** Arbeitet parallel zu `DEV-05` und liefert die Asset-Grundlage für `WORLD-06`; keine Engine-Freigabe voraussetzen.
- **Scope:** `game_assets/**`, `tools/plant_factory/**`, Asset-Manifeste/Import-Gates und zugehörige Tests.
- **Aufgabe:** Die drei vorhandenen Kandidaten `hemp_bs`, `sativa_plant_mods` und `sativa_plant_fixed` als getrennte, eindeutig benannte Test-Assets bereitstellen. Originalquellen unverändert archivieren; abgeleitete GLBs, Texturen, Lizenznachweise und Exportparameter sauber zuordnen.
- **Prüfen:** GLB-Validität, Mesh-/Materialzuordnung, Texturpfade, Alpha-Modus der Blätter, Normals, Skalierung/Einheiten, Pivot/Bodenanker, Achsenorientierung, Rig/Animation, Instancing-Kompatibilität und Dateigröße. Keine Kandidaten allein aufgrund technischer Kennzahlen aussortieren.
- **Lizenz/Provenienz:** CC0-Belege und Quellenmetadaten pro Kandidat mitführen; keine externen Studio-Light-/Preview-Abhängigkeiten in Runtime-Assets.
- **Wichtig:** Keine finale visuelle Optimierung oder Modellauswahl vor der In-Game-Sichtprüfung. Varianten für notwendige Korrekturen getrennt halten, damit der Nutzer Original und Anpassung vergleichen kann.
- **Abnahme:** Alle drei Kandidaten lassen sich reproduzierbar importieren und im Asset-Manifest auflösen; Import-/Validierungsbericht liegt vor. Tatsächliche Darstellung und Freigabe erfolgen in `WORLD-06`.
