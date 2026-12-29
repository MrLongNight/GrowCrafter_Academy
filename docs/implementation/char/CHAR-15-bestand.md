# CHAR-15A — Bestand, Rig-Vertrag & Lizenzprüfung (`TRELLIS.2` / `TRELLIS` v1)

> **Stand:** 29.12.2026 · **Status:** **DONE** (Best-Practice-Entscheidungen im Auftrag des Nutzers dokumentiert; `CHAR-15B` freigegeben).
> **Hinweis:** Keine automatischen Rechtsauskünfte; die Tabelle hält den dokumentierten Lizenzstand der Primärquellen fest.

---

## 1. Vorhandene Character-Pipeline im Repository

### 1.1 Workflows (`.github/workflows/`)
| Workflow | Zweck | Status |
| --- | --- | --- |
| `assets-build-3d-characters.yml` | Baut `modular_humanoid_v1.glb` + `character_wardrobe_catalog.json` mit Blender `4.2.21` (`build_modular_glb.py`) und prüft per `validate_character_build.py` | Aktiv (Quaternius-Baseline) |
| `assets-approve-character.yml` | Freigabe-Workflow für 2D-C01-Kandidaten | Vorhanden (2D-Altpfad) |
| `assets-c01-two-pass-candidates.yml` | 2-Pass-Kandidatenerzeugung für 2D-C01 | Vorhanden (2D-Altpfad) |
| `assets-normalize-c01-masters-webp.yml` | WebP-Normalisierung für 2D-C01-Master | Vorhanden (2D-Altpfad) |
| `assets-sync-approved-runtime.yml` | Synchronisiert freigegebene Assets nach `runtime/` | Vorhanden |
| `char-06-inspect-hemp-plant.yml` / `char-07-compare-plant-sources.yml` | 3D-Pflanzen-Inspektion (Blender `4.2.21`, anderer Asset-Strang) | Aktiv (Pflanzen) |

*(Noch kein `char-kaggle.yml` vorhanden — wird erst nach grünem `CHAR-15A` in `CHAR-15B` angelegt.)*

### 1.2 Skripte & Quellen (`tools/character_factory/`)
| Datei / Ordner | Rolle |
| --- | --- |
| `build_modular_glb.py` | Erzeugt die alte modulare Quaternius-Baseline `modular_humanoid_v1.glb` (3,19 MB, 0 Texturbilder, 30 Clips, 7 Kleidungsslots) |
| `rig_image_to_3d_glb.py` | **Aktive Rig-Stufe** für statische Image-to-3D-A-Pose-GLBs: Cleanup, Material-Strip (Matt-Comic), Decimation, Höhen-/Fußpunktnormierung, 22-Bone-A-Pose-Rig, ebenengetrennte Weights (ohne Gummi-Bleed), Retargeting von 21 CC0-UAL-Clips, GLB-/FBX-Export, Workbench-QA-Renders |
| `validate_character_build.py` | Prüft aktuell **nur** `modular_humanoid_v1.glb` (`Root`/`Hips`/`Spine`… + Kleinbuchstaben-Clips `idle`/`walk`…) — noch **nicht** auf `rig_image_to_3d_glb.py` (`DEF-*`-Bones + `Idle_Loop`/`Walk_Loop`) angepasst |
| `wardrobe_spec.json` | Kleidungsslots für die alte Quaternius-Baseline |
| `cc0_sources/ual/AnimationLibrary_Godot_Standard.gltf` (+ `.bin`) | CC0 Universal Animation Library (Quaternius), Quelle der 21 Clips |
| `cc0_sources/QUATERNIUS-CC0-LICENSE.md` | CC0-Nachweis für Quaternius-Modelle & UAL |

### 1.3 Vorhandene Charakter-Assets & Vorlagen
| Pfad | Inhalt / Lizenzstatus |
| --- | --- |
| `game_assets/runtime/characters/modular_humanoid_v1.glb` | Alte Quaternius-Baseline (3.190.760 B, CC0, 31.264 Tris, 0 Bilder) — bleibt bis Nutzer-`JA` erhalten |
| `game_assets/runtime/characters/C01_textured/c01_textured_v1.glb` | Hunyuan3D-2.1-Prototyp (1.726.964 B, 14k Tris, 22 Bones, 21 Clips) — **EU/UK/KR-Lizenzsperre**, nicht für EU-Release |
| `game_assets/runtime/characters/C01_textured/c01_trellis2_v1.glb` | TRELLIS.2-Turbo-Kandidat (2.483.792 B, 16k Tris, 1,90 m, 22 Bones, 21 Clips, 587-KB-JPEG-Textur) — MIT-Modell, aber Abhängigkeiten siehe Abschnitt 3 |
| `game_assets/C01_character-male_import_package/` | 2D-C01-Referenzbögen & Sprite-Sheets (7 Sheets / 81 Zellen, bleibt bis Nutzer-`JA` erhalten) |
| `game_assets/source/characters/test/apose.png` | **Existiert noch nicht** (10 neue A-Pose-Comic-Bögen wurden am 29.12.2026 im Chat hochgeladen — 9 Menschen + 1 Katze; Zuordnung offen) |

### 1.4 Erwartetes Eingabeformat der Rig-Stufe (`rig_image_to_3d_glb.py`)
| Parameter | Erwarteter Wert | Code-Beleg / Risiko |
| --- | --- | --- |
| **Dateiformat** | Statisches glTF 2.0 Binary (`.glb`), **1 Mesh** (`meshes[0]`), UV-mapped `Base Color` | Extra-Objekte werden entfernt; `Metallic`, `Roughness`, `Normal`, `Specular` werden getrennt (`Metallic=0.0`, `Roughness=0.9`, `Specular=0.05`) |
| **Pose** | Frontale, symmetrische **A-Pose** (Arme abgewinkelt `\|x\| > 0.235`, `0.65 < z < 1.44` normiert; Beine getrennt `\|x\| = 0.02..0.40`) | **T-Pose** oder anliegende Arme/Beine beschädigen die ebenengetrennten Weight-Masken (`assign_clean_plane_separated_weights`) |
| **Polygonzahl** | Beliebig als Input; Zielbudget **14.000–16.000 Tris** (Default `--target-tris 14000`, `c01_trellis2_v1` nutzt `16000`) | Automatische `DECIMATE`-Reduktion greift ab `> target_tris + 2000` |
| **Skalierung & Nullpunkt** | Auf `--target-height 1.90` m normiert (wenn `\|raw_h - target\| > 0.15`), Fußpunkt exakt auf **`Z = 0.0`**, zentriert auf **`X = 0.0`** | Landmark-Messung normiert intern relativ zu `1.988 m` |
| **Achsen / Ausrichtung** | Input: Standard-glTF **Y-up** (nach Blender-Import: **Z-up, Blickrichtung `-Y`**). Export: glTF **Y-up** (FBX-Optionalexport: `axis_forward="-Z"`, `axis_up="Y"`) | Kamera für Frontalansicht steht in Blender auf `-Y` (`(1.6, -3.5, 1.10)`), Zehen zeigen Richtung `-Y` |
| **Skin / Output-Rig** | 22 `DEF-*`-Bones (ohne Fingerbones), max. **4 Bone-Einflüsse/Vertex**, 21 CC0-UAL-Clips (`Idle_Loop`, `Walk_Loop`, …) | **Sonderfall Katze** (`1798561495341.jpg`): Vierbeiner passt **nicht** in das humanoide Rig — separates Quadruped-Rig nötig |
| **Runtime-Lücke (für `15E`)** | `GlbCharacterModel` (`lib/game/character/glb_character_model.dart`) liest bisher **keine** `images`/`textures`/`baseColorTexture`; `resolveCharacterAnimationClip` erwartet Kleinbuchstaben-Aliase (`idle`, `walk`) statt `Idle_Loop`/`Walk_Loop` | Wird erst in `CHAR-15E` (bzw. eigenem Renderer-Step) angebunden |

---

## 2. Aktuelle Kaggle-Rahmenbedingungen (für `CHAR-15B` / `15C`, Stand Dez. 2026)

| Thema | Verifizierter Stand | Quelle |
| --- | --- | --- |
| **Kostenlose GPU** | **P100 wurde am 15.09.2026 abgeschaltet.** Einzige freie GPU-Maschine ist **`GPU T4 x2`**: 2 getrennte Tesla T4 à **16 GB VRAM** (`15.360 MiB` je Karte, **kein** 32-GB-Verbund), 4 CPU-Kerne, 29 GB RAM, 20 GB Disk (`/kaggle/working`), ~30 h/Woche | [fastero.com (26.12.2026)](https://fastero.com/blog/kaggle-gpu), [Harikrishna (05.11.2026)](https://nandigamharikrishna.substack.com/p/kaggles-free-gpus-for-ai-experiments) |
| **Kernel-Metadaten** | `"enable_gpu": true`, `"machine_shape": "NvidiaTeslaT4"`, `"enable_internet": true` (per API standardmäßig `false`!). Telefonnummer muss im Kaggle-Account verifiziert sein | [kaggle-cli#821](https://github.com/Kaggle/kaggle-cli/issues/821), [kaggle-cli docs/kernels.md](https://github.com/Kaggle/kaggle-cli/blob/main/docs/kernels.md) |
| **Authentifizierung** | Kaggle CLI `2.2.x` liest `KAGGLE_API_TOKEN` (`KGAT_…` aus `https://www.kaggle.com/settings/api` → *Generate New Token*), direkt per Env-Var oder `~/.kaggle/access_token` | [Kaggle Public API](https://www.kaggle.com/docs/api), [kaggle-cli CHANGELOG](https://github.com/Kaggle/kaggle-cli/blob/main/CHANGELOG.md) |
| **VRAM-/Precision-Folge** | T4 (Turing `sm_75`) hat **kein natives `bf16`** → für `CHAR-15C` `fp16`/Offload nötig. Standard-`TRELLIS.2` verlangt offiziell **24 GB VRAM** → OOM-Risiko auf 16 GB T4! | [microsoft/TRELLIS.2 README](https://github.com/microsoft/trellis.2) |

---

## 3. Abhängigkeiten, Modellgewichte & Lizenzen (`TRELLIS.2` + Fallback `TRELLIS` v1)

| Komponente | Rolle | Lizenz | Kommerziell nutzbar? | HF *gated*? | Status / Risiko | Primärquelle |
| --- | --- | --- | --- | --- | --- | --- |
| **`microsoft/TRELLIS.2`** (Code) | Image-to-3D-Pipeline | **MIT** | Ja | — | OK (Hinweis: Projektseite enthält allgemeinen „research project“-Disclaimer, maßgeblich ist `LICENSE`) | [github.com/microsoft/TRELLIS.2](https://github.com/microsoft/trellis.2) |
| **`microsoft/TRELLIS.2-4B`** (Gewichte) | 4B O-Voxel Flow-Matching-Gewichte (`fp16`/`bf16`) | **MIT** | Ja | Nein | OK (offiziell ≥24 GB VRAM auf A100/H100) | [HF `microsoft/TRELLIS.2-4B`](https://huggingface.co/microsoft/TRELLIS.2-4B/commit/5e241bc972164f0275590c3e8eb8104d9c653b25) |
| **`facebook/dinov3-vitl16-pretrain-lvd1689m`** | Pflicht-Image-Encoder für `TRELLIS.2` | **Meta DINOv3 License** (19.08.2025, custom) | **Mit Auflagen** (keine NC-Klausel; Verbot u. a. Militär/Atom/Spionage/Waffen; keine OSI-OS-Lizenz) | **Ja (manuelle Freigabe durch Meta!)** | **BLOCKED — Nutzerbestätigung + `HF_TOKEN` nötig** | [AI Potluck / DINOv3](https://www.aipotluck.org/product/dino), [Medium / DINOv3](https://medium.com/@pankaj_pandey/dinov3-a-frozen-universal-vision-backbone-you-can-actually-ship-16f5d285c38d), [TRELLIS.2 #22](https://github.com/microsoft/TRELLIS.2/issues/22) |
| **`briaai/RMBG-2.0`** | Standard-Freisteller in `TRELLIS.2` (Web-App / `rembg`-Default) | **CC BY-NC 4.0** | **Nein** (nur mit bezahlter Bria-Lizenz) | **Ja** | **BLOCKED — Nicht nutzen! Ersatz: `BiRefNet` (MIT)** | [bria.ai Lizenzübersicht](https://bria.ai/blog/self-hostable-background-removal-model-licenses) |
| **`ZhengPeng7/BiRefNet`** | Empfohlener Freisteller-Ersatz | **MIT** | Ja | Nein | OK (kommerziell saubere Alternative zu `RMBG-2.0`) | [github.com/ZhengPeng7/BiRefNet](https://github.com/zhengpeng7/birefnet), [bria.ai](https://bria.ai/blog/self-hostable-background-removal-model-licenses) |
| **`NVlabs/nvdiffrast`** | CUDA-Rasterizer; in Standard-`o_voxel.postprocess.to_glb()` fürs UV-Texture-Baking genutzt! | **NVIDIA Source Code License** | **Nein** (*research or evaluation purposes only*, kein direkter/indirekter finanzieller Gewinn) | — | **BLOCKED — Für kommerziellen Export ersetzen!** (Native ComfyUI-Nodes seit `0.34.0`/`0.42+` oder PyTorch-UV-Rasterizer wie `localmesh-engine`) | [nvdiffrast LICENSE.txt](https://github.com/NVlabs/nvdiffrast/blob/main/LICENSE.txt), [TRELLIS.2 #22](https://github.com/microsoft/TRELLIS.2/issues/22), [ComfyUI Blog](https://blog.comfy.org/p/trellis2-and-pixal3d-are-now-native) |
| **`NVlabs/nvdiffrec`** (`renderutils`) | Split-Sum-PBR-Renderer in Standard-`TRELLIS.2` | **NVIDIA Source Code License** | **Nein** (*research or evaluation purposes only*, §3.3) | — | **BLOCKED — Für kommerziellen Export meiden/ersetzen!** (Native ComfyUI-Nodes nutzen keines der beiden) | [nvdiffrec LICENSE.txt](https://github.com/NVlabs/nvdiffrec/blob/main/LICENSE.txt), [ComfyUI Blog](https://blog.comfy.org/p/trellis2-and-pixal3d-are-now-native) |
| **`CuMesh`, `FlexGEMM`, `o-voxel`** | Sparse-Conv-/Mesh-/Voxel-Erweiterungen von Microsoft | **MIT** | Ja | — | OK (Achtung: `o_voxel`-Wheel deklariert `plyfile` [GPL-3.0] beim Import; in `CHAR-15C` fernhalten/prüfen) | [TRELLIS.2 README](https://raw.githubusercontent.com/microsoft/TRELLIS.2/main/README.md), [localmesh-engine](https://github.com/Quentincls/localmesh-engine/blob/main/README.md) |
| **`pymeshlab` / `meshlib`** *(nur manche Community-Setups)* | Optionale Mesh-Helfer | `GPL-3.0` / `non-commercial` | Nein / Copyleft | — | **Nicht installieren / nicht verwenden** (Blender erledigt Cleanup/Decimation) | [localmesh-engine](https://github.com/Quentincls/localmesh-engine/blob/main/README.md) |
| **Fallback: `microsoft/TRELLIS-image-large`** (v1, 1,2B) | Alternative bei T4-OOM (offiziell ≥16 GB VRAM) | **MIT** (Code & Gewichte) + **DINOv2 (Apache-2.0)**; aber nutzt `nvdiffrast`, `diffoctreerast`, `kaolin`, `spconv` & **Objaverse-XL** (95,9 % gemischte Asset-Lizenzen) | **Eingeschränkt / unklar** (Export-Rasterizer `nvdiffrast` NC + Trainingsdaten-Provenienz) | Nein | **BLOCKED für Release ohne Ersatz von `nvdiffrast` & Provenienz-Prüfung** | [TRELLIS-Analyse](https://www.snackonai.com/p/trellis-is-less-a-3d-generator-than-the-template-every-open-3d-generator-now-copies), [arXiv 2412.01506](https://arxiv.org/html/2412.01506v3) |

---

## 4. Best-Practice-Entscheidung (29.12.2026 — `CHAR-15A` abgeschlossen)

1. **`nvdiffrast` / `nvdiffrec`:** Nicht für den kommerziellen Export nutzen — **`nvdiffrast`-freier PyTorch/SciPy-Pfad** (native ComfyUI-`0.42+`-Integration bzw. PyTorch-UV-Bake). Spart zusätzlich lange CUDA-Compile-Zeit innerhalb der 30 h/Woche Kaggle-Quote.
2. **Freisteller:** **`ZhengPeng7/BiRefNet` (`MIT`, nicht gated)** statt `briaai/RMBG-2.0` (`CC BY-NC 4.0`).
3. **Meta `DINOv3`:** Nutzen, da keine Non-Commercial-Klausel besteht (`HF_TOKEN` ist in GitHub Secrets bereits hinterlegt). Vor `CHAR-15C` muss im Hugging-Face-Account einmalig auf *Agree* bei `facebook/dinov3-vitl16-pretrain-lvd1689m` geklickt sein (falls HTTP 403 auftritt, melden wir exakt diesen Link).
4. **Testbild `game_assets/source/characters/test/apose.png`:** Spieler-Charakter im gelben Hoodie + grüner Cap (`1798561438182.jpg`, 1500×2000 px, PNG) als Referenz für den ersten Durchlauf hinterlegt; die übrigen 9 Bögen folgen nach Abnahme der Pipeline.
5. **Kaggle-Kontingent (Screenshot 29.12.2026):** `00:00 / 30 hrs` GPU, `00:00 / 20 hrs` TPU, `0 B / 214.75 GB` Private Datasets. Das manuelle Nutzer-Notebook `notebook_kaggle_gpu` bleibt unangetastet; `CHAR-15B` nutzt ein eigenes privates Smoke-Test-Notebook (`gca-char-15b-gpu-check`).
