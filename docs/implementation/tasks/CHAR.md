# Lane `CHAR` — 3D-Charakter-Pipeline (Kaggle + TRELLIS.2 + Blender)

> **Scope:** `tools/character_factory/**`, `.github/workflows/char-kaggle.yml`, `game_assets/source/characters/**`, `game_assets/runtime/characters/**`, `docs/implementation/char/**`, `lib/game/character/**`.
> **Ersetzt:** `CHAR-08`, `CHAR-09`, `CHAR-12`, `CHAR-13`, `CHAR-14` (kein altes Asset löschen ohne Nutzer-`JA`).
> **Batch- & Entblockungs-Regel:** Alle in dieser Lane referenzierten Docs/Specs unter `docs/` sind ausdrücklich zum **Lesen** freigegeben. Pro Stundenlauf **möglichst mehrere unabhängige `OPEN`-Tasks** abarbeiten (z. B. `CHAR-15F` auf CPU parallel zu `CHAR-15I`-Vorbereitung) — ist ein Task blockiert, Blocker in 1 Bullet dokumentieren und **sofort mit dem nächsten unblockierten `OPEN`-Task fortfahren**. **GitHub-Connector:** Kein lokales Git/Flutter/Rebase nötig — direkt per GitHub-Connector auf `main` committen (CI prüft automatisch nach Code-Push; nie wegen fehlender CI-Läufe auf Docs/`[skip ci]`-Commits blocken).

## Verbindliche Regeln
1. **Strikte Reihenfolge:** Immer nur den nächsten Schritt beginnen, wenn der vorige nachweislich **grün** ist.
2. **Nur kostenlose Dienste** (aktuell Kaggle Free Tier `GPU T4 x2` — P100 wurde am 15.09.2026 abgeschaltet; `nvidia-smi` liefert 2× 16 GB VRAM getrennt).
3. **Secrets** (`KAGGLE_API_TOKEN`, ggf. `HF_TOKEN`) **nie loggen oder committen**.
4. **APIs & Kernel-Einstellungen** vor Implementierung gegen die aktuelle Kaggle-Doku prüfen (`machine_shape: "NvidiaTeslaT4"`, `enable_internet: true`, `kaggle` CLI `2.2.x` mit `KAGGLE_API_TOKEN`).
5. `pre-commit.ci - push` ignorieren; maßgeblich sind die zugehörigen GitHub-Actions-Läufe.

## `CHAR-15A` · `P0` · `DONE` — Bestand und Lizenzen (noch kein Code)
- **Abnahme erfüllt:** [`docs/implementation/char/CHAR-15-bestand.md`](../char/CHAR-15-bestand.md) liegt mit vollständigem Bestand, Rig-Eingabevertrag, Kaggle-Doku-Abgleich und Lizenz-Tabelle vor.
- **Best-Practice-Entscheidung (29.12.2026, im Auftrag des Nutzers):** (1) **`nvdiffrast`/`nvdiffrec`-freier PyTorch/SciPy-Pfad** (keine NVIDIA-NC-Lizenz, schnellerer Cold-Start auf Kaggle); (2) **`ZhengPeng7/BiRefNet` (`MIT`)** statt `RMBG-2.0` (`CC BY-NC 4.0`); (3) **Meta `DINOv3`** (`gated`, keine NC-Klausel; `HF_TOKEN` ist in GitHub Secrets bereits vorhanden); (4) Testbild `game_assets/source/characters/test/apose.png` aus dem Spieler-Bogen (`1798561438182.jpg`, 1500×2000) erzeugt.

## `CHAR-15B` · `P0` · `DONE` — Kaggle-Verbindung testen
- **Abnahme erfüllt (`52771416347`, `collect_only` grün in `27 s`):** Privater Kernel `vinylkulturtv/gca-char-15b-gpu-check` (Version 1, `KernelWorkerStatus.COMPLETE`, `2026-12-29T20:11:12Z`) mit Artifact `char-15b-kaggle-gpu-check` (`gpu_check_report.json`, `nvidia_smi.txt`, `quota.txt`).
- **Verifizierte Hardware & Umgebung:**
  - **GPUs:** 2× `Tesla T4` (`15.360 MiB` / `14.912 MiB` nutzbar je Karte, Driver `580.178.04`, **`sm_75` — kein natives `bf16`**, `fp16` nötig!)
  - **Stack:** Python `3.13.16`, PyTorch `2.11.0+cu130`, CUDA `13.0`
  - **RAM / Disk / Netz:** `29,94 GB` RAM frei (`31,35 GB` gesamt), `19,50 GB` frei unter `/kaggle/working`, Internet OK (`huggingface.co` HTTP `200`)
  - **Quota:** `0,77 h` genutzt / **`29,23 h` frei** von `30,00 h` (Reset `2027-01-02T00:00Z`)
- **Wichtige Erkenntnisse für `CHAR-15C`:** `Warteschlange` kann abends ~50 Min. dauern (erst nach Abschluss abholen, **nie** doppelt pushen!). Außerdem ist `HF_TOKEN` im Kaggle-Kernel **nicht** automatisch gesetzt (`has_hf_token: false`) — für gegatetes `DINOv3` entweder als Kaggle User Secret oder über ein privates Kaggle-Dataset bereitstellen.
- **CPU-Regel:** Alle CPU-Aufgaben (Freistellen/Crop, Blender-Cleanup, Decimation, Vergleichsblatt, Rigging) laufen auf dem **GitHub Runner**; Kaggle-GPU läuft ausschließlich für die 3D-Inferenz.

## `CHAR-15C` · `P0` · `DONE` — Ein Bild zu einem 3D-Modell
- **Abnahme erfüllt (`52777251618` CPU-Freistellung + `52791613073` Kaggle-GPU `trellis2_collect` grün):**
  - **CPU-Freistellung (GitHub Runner, 0 s GPU):** `tools/character_factory/preprocess_apose.py` (`ZhengPeng7/BiRefNet`, MIT) auf `game_assets/source/characters/test/apose.png` → `apose_trellis2_1024.png` (`1024×1024`, gestaged in privatem Kaggle-Dataset `vinylkulturtv/gca-char-15c-input`).
  - **GPU-Inferenz (Kaggle `T4 x2`, Kernel `vinylkulturtv/gca-char-15c-trellis2` v2):** Native ComfyUI `v0.50.0` Core-Nodes (ohne `nvdiffrast`/`nvdiffrec`), `Comfy-Org/TRELLIS.2@430a9d09b241` (`trellis_2_int8_convrot.safetensors`), Seed `42`, Tier `trellis2_1024` (`1024³`, `2048×2048`-Textur), `--lowvram --force-fp16 --fp16-vae` + `sm_75`-CPU-Solve-Patch in `parameterize.py`.
  - **Artifact:** `char-15c-trellis2-output` (`char15c_apose_raw.glb`, `infer_report.json`, `comfyui.log`, `vram_trace.csv`).
  - **Messwerte:** Laufzeit **`322,26 s`** (`54,31 s` Setup + `231,34 s` Inferenz/Export), Spitzen-VRAM **`10.057 MiB`** (`9,82 GiB` / `15,00 GiB` T4, kein OOM), **`149.978` Tris** (`95.755` Verts, `1` Mesh, `2` Bilder), Dateigröße **`7,14 MB`** (`7.489.852` B).

## `CHAR-15D` · `P0` · `REVIEW` *(wartet auf Nutzer-Ja oder -Nein)* — Bereinigen und prüfen
- **Skript:** `tools/character_factory/cleanup_and_compare.py` (100 % CPU, Blender `4.0.2`, **0 s Kaggle-GPU**, Laufzeit `20,58 s`):
  - Schweißt gesplittete UV-Nahtkanten (`20.810` Verts), prüft auf lose Teile (`1` wasserdichtes Teil, `0` gelöscht), dezimiert auf **`14.999` Tris** (`7.465` Verts), normiert Höhe (`1,90 m`), Ausrichtung (`-Y` vorn / glTF `Y-up`), Fußpunkt (`Z = 0,0000 m`), und backt eine nahtfreie `1024×1024` `BaseColor`-Textur (Cycles `EMIT`, `16 px` Margin).
  - **Dateigröße:** `7,14 MB` → **`1,29 MB`** (`1.354.908` Bytes, −82 %).
- **Abnahme:** Bereinigtes GLB (`char15d_apose_clean.glb`) und 6-Panel-Vergleichsblatt (`char15d_comparison_sheet.png`: Referenz, vorn, Seite, hinten, Nahaufnahme Gesicht & Hand) liegen vor.
  - **Hinweis zur Gesicht-Nahaufnahme:** Mesh, Hände, Körper, Kleidung, Rückansicht und UVs sind rissfrei; `TRELLIS.2` hat aus der Einzelansicht aber eine durchgehende dunkle Brauenlinie sowie dunkle, leicht vertiefte Augenhöhlen erzeugt. **Wartet auf Nutzer-Ja/Nein.**

## `CHAR-15E` · `P1` · `BLOCKED` *(bis zum Nutzer-Ja aus `CHAR-15D`)* — Rig und Animation
1. An die vorhandene Rig-Stufe (`tools/character_factory/rig_image_to_3d_glb.py`) übergeben, `idle` und `walk` (inkl. JPEG-`baseColorTexture`- & Clip-Name-Anbindung in `lib/game/character/glb_character_model.dart` / Renderer).
2. Toon-Shader mit Outline, Lauf-GIF und Bild in `S01`.
- **Abnahme:** keine verzerrten Gelenke, keine rutschenden Füße; Nutzer nimmt Optik und finalen Pipeline-Workflow ab.

## `CHAR-15F` · `P0` · `OPEN` — GitHub-Blender-Action: Cleanup + Gesichts-Frontalprojektion (0 s GPU)
- `cleanup_and_compare.py` + neuen Gesichtsschritt als CPU-Mode `cleanup_and_face` in `.github/workflows/char-kaggle.yml` integrieren (Input via `source_run_id` aus bestehendem `char-15c-trellis2-output`-Artifact oder direkt nach `trellis2_collect`, 0 s Kaggle-GPU).
- Direkt am bestehenden Test-Modell (`char15c_apose_raw.glb` aus Run `52791613073` + `game_assets/source/characters/test/apose.png`) ausführen: Kopf-/Gesichtsregion isolieren, leichtes Laplace-Glätten, Gesichtstextur per Frontal-Projektion aus dem hochauflösenden Originalbild (`1500×2000`) neu aufbaken, UV-Texeldichte am Kopf erhöhen (`tex_size=2048` / Kopf-Priorität) und Vorher/Nachher-Vergleichsblatt (Default + Gesichts-Nahaufnahme) als Artifact hochladen.

## `CHAR-15G` · `P1` · `OPEN` — Gesichts-Rig: Visemes/Ausdrücke als Blendshapes
- Im Blender-Runner Shape Keys (Viseme A/E/I/O/U/M, Blinzeln, Lächeln, Brauen) auf dem bereinigten Kopf erzeugen und als GLB-Morph-Targets exportieren; Test: GLB lädt in `flutter_scene`, Morph-Targets vorhanden. Bildet Grundlage für Sprechanimation.

## `CHAR-15H` · `P1` · `OPEN` — Pipeline-Skalierung: `character_id`, Hash-Cache & Batch/Dual-T4
- Feste Dateinamen (`char15c_apose_raw.glb` / `apose_trellis2_1024.png`) auf `character_id` umstellen + Input-Hash-Cache (Kaggle läuft nur bei neuem Bild oder Parameteränderung; Cleanup/Gesicht/Rig laufen rein auf GitHub-CPU).
- `trellis2_infer.py` für Multi-Charakter-Batches vorbereiten (1× Setup/Queue für mehrere Bilder, optional 2 parallele ComfyUI-Worker auf `CUDA_VISIBLE_DEVICES=0` und `1`).

## `CHAR-15I` · `P0` · `OPEN` — TRELLIS.2-Parameter optimieren & 2. Testlauf mit nächstem Charakterbild
- In `tools/character_factory/kaggle/trellis2_infer.py` konkrete Qualitäts-Hebel umsetzen (Peak-VRAM war nur `10,06 / 14,91 GiB`, also ~5 GiB Luft): `remesh_resolution` `512` → `768` (mit OOM-Fallback `512`), `KSampler` Steps `12` → `16–20`, `Trellis2TextureStage` CFG-Tuning (`>1.0` mit `RescaleCFG` prüfen) sowie optionalen Test von nicht-quantisierten Gewichten falls innerhalb T4-VRAM machbar.
- **2. Pipeline-Testlauf (unblockiert):** Als nächstes Charakterbild **`game_assets/source/characters/c07_frau_dutt_bomberjacke/apose.jpg`** (1500×2000, spielbare A-Pose ohne Brille/Werkzeug) nutzen (`preprocess_and_stage` → `trellis2_infer` → `CHAR-15D`/`CHAR-15F`). Weitere spielbare Vorlagen (`c02`–`c05`, `c08`, `c09`) liegen unter `game_assets/source/characters/` bereit (`c06_frau_weste_gartenschere` vorerst nur NPC/wird ersetzt; `c10_katze_orange` Vierbeiner/separates Rig).

## `CHAR-15J` · `P1` · `OPEN` — Optionale A-Pose-Vorlagen-Generierung via Gemini Nano Banana 3
- Optionalen CPU-Schritt (`generate_reference`) in `.github/workflows/char-kaggle.yml` + Skript `tools/character_factory/generate_reference_apose.py` ergänzen: nutzt GitHub Secret **`GITHUB2GEMINI_API_KEY`** (niemals loggen; zwingend per `x-goog-api-key`-Header senden, **nie** als `?key=`-Query-Param wegen neuem `AQ.`-Key-Format!) mit `models/gemini-nano-banana-3` über `generativelanguage.googleapis.com` und einer bestehenden A-Pose-Vorlage (z. B. `c07_frau_dutt_bomberjacke/apose.jpg`) als Stil-Referenz für konsistente, symmetrische Comic-A-Pose-Charakterbilder (3:4, optional native Alpha-Transparenz).
- Ergebnis als Artifact + optional direkt nach `game_assets/source/characters/<character_id>/apose.png` ausgeben; bei ungültigem Key oder fehlenden Billing-Credits (`HTTP 429 limit: 0`) klar und ohne Secret-Leak abbrechen.
