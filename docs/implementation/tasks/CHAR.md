# Lane `CHAR` — 3D-Charakter-Pipeline (Kaggle + TRELLIS.2 + Blender)

> **Scope:** `tools/character_factory/**`, `.github/workflows/char-kaggle.yml`, `game_assets/source/characters/**`, `game_assets/runtime/characters/**`, `docs/implementation/char/**`, `lib/game/character/**`.
> **Ersetzt:** `CHAR-08`, `CHAR-09`, `CHAR-12`, `CHAR-13`, `CHAR-14` (kein altes Asset löschen ohne Nutzer-`JA`).

## Verbindliche Regeln
1. **Strikte Reihenfolge:** Immer nur den nächsten Schritt beginnen, wenn der vorige nachweislich **grün** ist.
2. **Nur kostenlose Dienste** (aktuell Kaggle Free Tier `GPU T4 x2` — P100 wurde am 15.09.2026 abgeschaltet; `nvidia-smi` liefert 2× 16 GB VRAM getrennt).
3. **Secrets** (`KAGGLE_API_TOKEN`, ggf. `HF_TOKEN`) **nie loggen oder committen**.
4. **APIs & Kernel-Einstellungen** vor Implementierung gegen die aktuelle Kaggle-Doku prüfen (`machine_shape: "NvidiaTeslaT4"`, `enable_internet: true`, `kaggle` CLI `2.2.x` mit `KAGGLE_API_TOKEN`).
5. `pre-commit.ci - push` ignorieren; maßgeblich sind die zugehörigen GitHub-Actions-Läufe.

## `CHAR-15A` · `P0` · `BLOCKED` — Bestand und Lizenzen (noch kein Code)
1. Vorhandene Pipeline dokumentieren: Workflows, Skripte, Vorlagen, erwartetes Eingabeformat der Rig-Stufe (Format, Pose, Polygonzahl, Skalierung, Achsen).
2. Alle Abhängigkeiten und Modellgewichte von `TRELLIS.2` auflisten: Lizenz, kommerziell nutzbar, Zugang gesperrt (Hugging Face *gated*). Besonders `DINOv3`, Freisteller (`RMBG-2.0` vs. `BiRefNet`), `nvdiffrast`/`nvdiffrec`.
- **Abnahme:** [`docs/implementation/char/CHAR-15-bestand.md`](../char/CHAR-15-bestand.md) liegt mit Tabelle und Primärquellen vor.
- **BLOCKED (Lizenz-Entscheidungen Nutzer nötig):** (1) `nvdiffrast`/`nvdiffrec` sind non-commercial (*research/evaluation only*) → kommerziell saubere PyTorch/SciPy-Alternative (native ComfyUI-Nodes / eigener UV-Bake) freigeben; (2) `briaai/RMBG-2.0` (`CC BY-NC 4.0`, gated) durch `ZhengPeng7/BiRefNet` (`MIT`) ersetzen; (3) Meta-`DINOv3`-Lizenz (`gated`, manuelle Freigabe + zweites Secret `HF_TOKEN`) bestätigen; (4) Referenzbild aus den 10 hochgeladenen Bögen für `game_assets/source/characters/test/apose.png` benennen.

## `CHAR-15B` · `P0` · `OPEN` *(wartet auf grünes `CHAR-15A`)* — Kaggle-Verbindung testen
1. Workflow `.github/workflows/char-kaggle.yml`, nur manuell (`workflow_dispatch`), Secret `KAGGLE_API_TOKEN`.
2. Privates Test-Notebook mit GPU (`machine_shape: "NvidiaTeslaT4"`) und Internet (`enable_internet: true`) starten, `nvidia-smi` ausführen, Status abfragen (mit Timeout), Ergebnisdatei als Artifact zurückholen.
- **Abnahme:** grüner Lauf, Artifact zeigt GPU-Namen und VRAM. Fehlt ein Kaggle-Benutzername oder eine Berechtigung, exakt Name, Ort und Zweck nennen.

## `CHAR-15C` · `P0` · `OPEN` *(wartet auf grünes `CHAR-15B`)* — Ein Bild zu einem 3D-Modell
1. Eingabe: `game_assets/source/characters/test/apose.png`
2. `TRELLIS.2` speichersparend (T4 `16 GB`, `fp16` — kein natives `bf16`!) mit festen Versionen und Seed.
3. Passt es nicht in den Speicher: Log sichern, dann das erste `TRELLIS` (`microsoft/TRELLIS-image-large`, Lizenzprüfung in `CHAR-15-bestand.md` beachten!) testen.
- **Abnahme:** texturiertes GLB als Artifact, dazu Laufzeit, Spitzen-VRAM, Polygonzahl, Dateigröße.

## `CHAR-15D` · `P0` · `OPEN` *(wartet auf grünes `CHAR-15C`)* — Bereinigen und prüfen
1. Blender-Skript: lose Teile entfernen, Polygone auf das Budget aus `CHAR-15A` reduzieren (`14.000–16.000` Tris), Höhe (`1,90 m`), Ausrichtung (Front `-Y` in Blender / glTF `Y-up`) und Fußpunkt (`Z = 0`) normieren, Textur erhalten.
2. Vergleichsblatt rendern: Referenz, vorn, Seite, hinten, Nahaufnahmen von Gesicht und Händen.
- **Abnahme:** GLB plus Vergleichsblatt. Nutzer sagt Ja oder Nein.

## `CHAR-15E` · `P1` · `BLOCKED` *(bis zum Nutzer-Ja aus `CHAR-15D`)* — Rig und Animation
1. An die vorhandene Rig-Stufe (`tools/character_factory/rig_image_to_3d_glb.py`) übergeben, `idle` und `walk` (inkl. JPEG-`baseColorTexture`- & Clip-Name-Anbindung in `lib/game/character/glb_character_model.dart` / Renderer).
2. Toon-Shader mit Outline, Lauf-GIF und Bild in `S01`.
- **Abnahme:** keine verzerrten Gelenke, keine rutschenden Füße; Nutzer nimmt Optik und finalen Pipeline-Workflow ab.
