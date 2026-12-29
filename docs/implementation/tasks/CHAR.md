# Lane `CHAR` — 3D-Charakter-Pipeline (Kaggle + TRELLIS.2 + Blender)

> **Scope:** `tools/character_factory/**`, `.github/workflows/char-kaggle.yml`, `game_assets/source/characters/**`, `game_assets/runtime/characters/**`, `docs/implementation/char/**`, `lib/game/character/**`.
> **Ersetzt:** `CHAR-08`, `CHAR-09`, `CHAR-12`, `CHAR-13`, `CHAR-14` (kein altes Asset löschen ohne Nutzer-`JA`).

## Verbindliche Regeln
1. **Strikte Reihenfolge:** Immer nur den nächsten Schritt beginnen, wenn der vorige nachweislich **grün** ist.
2. **Nur kostenlose Dienste** (aktuell Kaggle Free Tier `GPU T4 x2` — P100 wurde am 15.09.2026 abgeschaltet; `nvidia-smi` liefert 2× 16 GB VRAM getrennt).
3. **Secrets** (`KAGGLE_API_TOKEN`, ggf. `HF_TOKEN`) **nie loggen oder committen**.
4. **APIs & Kernel-Einstellungen** vor Implementierung gegen die aktuelle Kaggle-Doku prüfen (`machine_shape: "NvidiaTeslaT4"`, `enable_internet: true`, `kaggle` CLI `2.2.x` mit `KAGGLE_API_TOKEN`).
5. `pre-commit.ci - push` ignorieren; maßgeblich sind die zugehörigen GitHub-Actions-Läufe.

## `CHAR-15A` · `P0` · `DONE` — Bestand und Lizenzen (noch kein Code)
- **Abnahme erfüllt:** [`docs/implementation/char/CHAR-15-bestand.md`](../char/CHAR-15-bestand.md) liegt mit vollständigem Bestand, Rig-Eingabevertrag, Kaggle-Doku-Abgleich und Lizenz-Tabelle vor.
- **Best-Practice-Entscheidung (29.12.2026, im Auftrag des Nutzers):** (1) **`nvdiffrast`/`nvdiffrec`-freier PyTorch/SciPy-Pfad** (keine NVIDIA-NC-Lizenz, schnellerer Cold-Start auf Kaggle); (2) **`ZhengPeng7/BiRefNet` (`MIT`)** statt `RMBG-2.0` (`CC BY-NC 4.0`); (3) **Meta `DINOv3`** (`gated`, keine NC-Klausel; `HF_TOKEN` ist in GitHub Secrets bereits vorhanden); (4) Testbild `game_assets/source/characters/test/apose.png` aus dem Spieler-Bogen (`1798561438182.jpg`, 1500×2000) erzeugt.

## `CHAR-15B` · `P0` · `BLOCKED` — Kaggle-Verbindung testen
1. Workflow `.github/workflows/char-kaggle.yml` + `tools/character_factory/kaggle/gpu_check.py`, nur manuell (`workflow_dispatch`), Secret `KAGGLE_API_TOKEN` (vorhanden, Benutzer `vinylkulturtv` automatisch erkannt, Quote **`0.00h / 30.00h`**).
2. **CPU-Regel:** Alle CPU-Aufgaben (Freistellen/Crop, Blender-Cleanup, Decimation, Vergleichsblatt, Rigging) laufen auf dem **GitHub Runner**; Kaggle-GPU läuft ausschließlich für die 3D-Inferenz.
3. **Verifizierter Befund (29.12.2026):** API-Push, Auth, Quota & `machine_shape: "NvidiaTeslaT4"` (`GPU T4 x2`) funktionieren (`52595231051`), **aber** Version 1 von `vinylkulturtv/gca-char-15b-gpu-check` stand auch im `collect_only`-Lauf (`52597292531`, `1203s`) insgesamt > 32 Min. auf **`KernelWorkerStatus.QUEUED`** (`0.00h` GPU verbraucht; vgl. Kaggle-Thread `#762561`).
- **Nächster Check (Nutzer):** Im Kaggle-UI prüfen, ob Version 1 weiterhin `Queued...` steht (ggf. *Cancel*), Telefonverifizierung unter Account-Settings prüfen, und 1× `!nvidia-smi` im Web-UI (`notebook_kaggle_gpu`, `GPU T4 x2`) testen — sonst kostenloser **Google Colab T4**-Fallback für `CHAR-15C`. Springt Version 1 später auf `Complete`, genügt `mode=collect_only`.
- **Abnahme:** grüner Lauf, Artifact `char-15b-kaggle-gpu-check` zeigt GPU-Namen und VRAM.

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
