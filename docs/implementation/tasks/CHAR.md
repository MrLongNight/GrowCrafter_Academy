# Lane `CHAR` — 3D-Charakter & Steuerung

> **Chat-Ausgabe:** Im Chat nur kurz (Task-ID, Commit-Hash, 1–2 Zeilen Ergebnis). Alle Details/Probleme hier in die Datei schreiben.

## `CHAR-04` · `P1` · `READY_FOR_QM` — 3D-Comic-Stil (`3c47bf2f`) visuell gegen Goldens prüfen
- **Scope:** `lib/game/character/modular_3d_character_sprite.dart`, `tools/character_factory/build_modular_glb.py`, `test/game/**`.
- **Ergebnis:** Stage-A-Growshop-Golden geprüft. Außenkonturen sind bei kleinen Rendergrößen kräftiger; der Bodenschatten skaliert mit der projizierten Figurbreite und bleibt am festen Bodenanker. Regressionstests decken Konturgrenzen, Schattenbreite und Bodenanker ab.
- **CI-Prüfung (Commit-Tag):** Bei Nacharbeit Commit-Message um `[ci:screenshots=character_designer,s01_growshop]` und/oder `[ci:android=02_s01_growshop]` ergänzen; Ergebnis-Artifact vor Abschluss prüfen.

## `CHAR-05` · `P2` · `READY_FOR_QM` — Emote-/Idle-Varianz in Szenen einbinden
- **Scope:** `lib/game/walker_character.dart`, `lib/game/character/**`, `test/game/**`.
- **Ergebnis:** Normale Floor-Tap-Ankünfte spielen einmalig `idle_talking`.
- Danach kehrt die Figur automatisch zu `idle` zurück.
- Interaktionsanimationen behalten Vorrang und werden zurückgesetzt.
- Regressionstest prüft Start und Rückkehr der Ankunftsgeste.
- **CI-Prüfung (Commit-Tag):** Commit-Message um `[ci:screenshots=s01_growshop,s08_stadtpark]` und/oder `[ci:android=02_s01_growshop]` ergänzen; Ergebnis-Artifact vor Abschluss prüfen.

## `CHAR-06` · `P2` · `IN_PROGRESS` — CC0-3D-Cannabis-Pflanze (`hemp_bs.blend`) per Blender-Action auswerten
- **Scope:** `.github/workflows/char-06-inspect-hemp-plant.yml`, `tools/plant_factory/inspect_plant_blend.py` (ohne Roh-`.blend` ins Git zu committen!).
- **Quelle (Google Drive, NICHT ins Repo legen):** `https://drive.google.com/drive/folders/1oMDRlh3lT0jID0uW-rYg5fuGXAXGVZG_`
  - `Hemp Weed Cannabis Sativa.zip` (16,4 MB, File-ID `1kvoVZsbrScWqA7Tl3ecvf2hOjRSf89xw`) → enthält `hemp_bs.blend` (21,5 MB) + `84220 - LICENSE.html` (**CC0 1.0** bestätigt).
- **Ergebnis erster Run (`52008407158`, grün):**
  - 57.962 Dreiecke gesamt — davon sind **51.842 (89 %) nur das unnötige `Terrain`-Mesh**.
  - Einzelpflanzen sind sehr leicht: `HempBush1` / `HempBush2` / `tree` je **996 Dreiecke** (600 Vertices), `HempBush3` / `HempBush3.002` je **990 Dreiecke**, Blatt-Vorlagen **381–386 Dreiecke**.
  - Armature `HempAnimated` (83 Deform-Bones), Action `windAction` (166 F-Curves, aber `frame_start=0.0, frame_end=0.0` gemeldet).
  - 3 gepackte Blatt-Texturen (je **2000×2164 px**), 0 fehlende Dateien.
  - `plant_probe.glb` (noch *mit* `Terrain`): **813,8 KB**.
- **Nächster Schritt (bitte umsetzen):**
  1. `Terrain`, `Material_Preview_Dummy`, `Camera` und `Sun` beim Test-Export ausschließen.
  2. Nur **`HempBush1`** (inkl. `HempAnimated` + gepackte Texturen auf max. 512 px skaliert) als sauberes Test-GLB exportieren und reale Dateigröße gegen den Zielkorridor **150–600 KB** prüfen.
  3. Kurz prüfen, warum `windAction` `frame_start=0.0, frame_end=0.0` liefert (NLA-Strip / Driver / Keyframe-Modifier?), und das Ergebnis im Markdown-Bericht festhalten.
- **Wichtig:** Keine 16–66 MB `.blend`-Dateien ins Git-Repo committen! Kein Umbau an `lib/` oder `android/`.


