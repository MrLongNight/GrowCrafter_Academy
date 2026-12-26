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

## `CHAR-06` · `P2` · `OPEN` — CC0-3D-Cannabis-Pflanze (`hemp_bs.blend`) per Blender-Action auswerten
- **Scope:** `.github/workflows/**`, `tools/plant_factory/**` (neu, ohne Roh-`.blend` ins Git zu committen!).
- **Quelle (Google Drive, NICHT ins Repo legen):** `https://drive.google.com/drive/folders/1oMDRlh3lT0jID0uW-rYg5fuGXAXGVZG_`
  - `Hemp Weed Cannabis Sativa.zip` (16,4 MB, File-ID `1kvoVZsbrScWqA7Tl3ecvf2hOjRSf89xw`) → enthält `hemp_bs.blend` (21,5 MB) + `84220 - LICENSE.html` (**CC0 1.0** bestätigt).
  - Optional zum Vergleich: `sativa_plant_mods.blend` (33,1 MB, ID `1Rxvz6Gyy0cv1sQPjFz8S2qp1XZX_I0DT`), `sativa_plant_fixed.blend` (65,9 MB, ID `1k-Q57k2zoNv4yE7zh9dvvJgf8PThefYI`).
- **Aufgabe:** Eine schlanke `workflow_dispatch`-Blender-Action + Inspect-Skript anlegen, das `hemp_bs.blend` (per Drive-Download oder Artifact-Input) **faktenbasiert analysiert** — ohne die laufende App umzubauen:
  1. Alle Objekte, Meshes, Vertex-/Dreieckszahlen pro Objekt & gesamt.
  2. Materialien, Shader-Nodes, eingebettete/externe Texturen & Auflösungen.
  3. Vorhandenes Armature/Rig, Shape-Keys, Modifier und eingebettete Animationen (z. B. Windbewegung).
  4. Test-Export als vereinfachtes GLB (mit Decimate / Textur-Resize) → reale Dateigröße vs. Zielkorridor **150–600 KB pro GLB** für Android.
  5. Bericht als Markdown/JSON-Artifact hochladen (kurze Zusammenfassung hier nachtragen).
- **Wichtig:** Keine 16–66 MB `.blend`-Dateien ins Git-Repo committen! Kein Umbau an `lib/` oder `android/`.

