#!/usr/bin/env python3
"""CHAR-15C Kaggle GPU script: single A-pose image -> textured GLB via native ComfyUI TRELLIS.2.

Design goals:
- Runs exclusively GPU-bound 3D inference on Kaggle T4 x2 (sm_75, 15 GiB usable VRAM/card).
- Zero nvdiffrast / nvdiffrec / CUDA extension compilation (native ComfyUI v0.50.0 PyTorch/SciPy nodes).
- Pinned versions & seed for full reproducibility.
- Automatic memory-saving fallback: tries 1024^3 first (--lowvram --force-fp16 --fp16-vae),
  and falls back to 512^3 inside the same kernel run if CUDA OOM occurs.
- Keeps /kaggle/working clean (downloads weights into /tmp) so Kaggle only exports the GLB + reports.
- Never prints or logs secrets.
"""

from __future__ import annotations

import csv
import hashlib
import json
import os
import shutil
import struct
import subprocess
import sys
import threading
import time
import urllib.error
import urllib.request
from datetime import datetime, timezone
from pathlib import Path
from typing import Any

sys.path.insert(0, str(Path(__file__).resolve().parent))
from trellis2_params import OVERRIDE_KEYS, profile_summary, resolve_params  # noqa: E402

OUT_DIR = Path("/kaggle/working")
COMFYUI_REPO = "https://github.com/Comfy-Org/ComfyUI.git"
COMFYUI_TAG = "v0.50.0"

HF_REPO = "Comfy-Org/TRELLIS.2"
HF_REVISION = "430a9d09b2416687018c8fe8edced2ad4858a439"
MODEL_FILES = [
    ("diffusion_models/trellis_2_int8_convrot.safetensors", "models/diffusion_models/trellis_2_int8_convrot.safetensors"),
    ("vae/trellis_2_shape_vae_bf16.safetensors", "models/vae/trellis_2_shape_vae_bf16.safetensors"),
    ("vae/trellis_2_texture_vae_bf16.safetensors", "models/vae/trellis_2_texture_vae_bf16.safetensors"),
    ("clip_vision/dino_v3_vit_l.safetensors", "models/clip_vision/dino_v3_vit_l.safetensors"),
]

BASE_SEED = int(os.environ.get("GCA_SEED", "42"))
# Provenance placeholders: the workflow injects the dataset image SHA-256 and the
# dispatch request_id before pushing this kernel (CHARACTER_PIPELINE_REVIEW F3).
EXPECTED_INPUT_SHA = "__EXPECTED_SHA__"
REQUEST_ID = "__REQUEST_ID__"
COMFY_PORT = 8188
COMFY_BASE_URL = f"http://127.0.0.1:{COMFY_PORT}"


def log(msg: str) -> None:
    ts = datetime.now(timezone.utc).strftime("%H:%M:%S")
    print(f"[{ts}] {msg}", flush=True)


def run_cmd(cmd: list[str], cwd: Path | None = None, check: bool = True) -> subprocess.CompletedProcess[str]:
    log("$ " + " ".join(cmd))
    return subprocess.run(cmd, cwd=str(cwd) if cwd else None, text=True, check=check)


class VramMonitor:
    """Samples nvidia-smi every second to capture exact peak VRAM per GPU."""

    def __init__(self, trace_path: Path) -> None:
        self.trace_path = trace_path
        self._stop = threading.Event()
        self._thread = threading.Thread(target=self._run, daemon=True)
        self.peak_mib: dict[int, int] = {}
        self.total_mib: dict[int, int] = {}
        self.gpu_names: dict[int, str] = {}
        self.samples = 0

    def start(self) -> None:
        self._thread.start()

    def stop(self) -> None:
        self._stop.set()
        self._thread.join(timeout=5)

    def _run(self) -> None:
        t0 = time.monotonic()
        with self.trace_path.open("w", newline="", encoding="utf-8") as f:
            writer = csv.writer(f)
            writer.writerow(["elapsed_s", "gpu_index", "name", "mem_used_mib", "mem_total_mib", "util_gpu_pct"])
            while not self._stop.is_set():
                try:
                    res = subprocess.run(
                        [
                            "nvidia-smi",
                            "--query-gpu=index,name,memory.used,memory.total,utilization.gpu",
                            "--format=csv,noheader,nounits",
                        ],
                        capture_output=True,
                        text=True,
                        timeout=5,
                        check=False,
                    )
                    if res.returncode == 0:
                        elapsed = round(time.monotonic() - t0, 1)
                        for line in res.stdout.strip().splitlines():
                            parts = [p.strip() for p in line.split(",")]
                            if len(parts) < 5:
                                continue
                            idx = int(parts[0])
                            name = parts[1]
                            used = int(float(parts[2]))
                            total = int(float(parts[3]))
                            util = int(float(parts[4]))
                            self.gpu_names[idx] = name
                            self.total_mib[idx] = total
                            self.peak_mib[idx] = max(self.peak_mib.get(idx, 0), used)
                            writer.writerow([elapsed, idx, name, used, total, util])
                        f.flush()
                        self.samples += 1
                except Exception:
                    pass
                self._stop.wait(1.0)


def find_input_image() -> Path:
    """Find the staged preprocessed image. Never falls back to any other PNG."""
    root = Path("/kaggle/input")
    if root.exists():
        matches = sorted(root.rglob("apose_trellis2_1024.png"))
        if matches:
            return matches[0]
    raise FileNotFoundError("Could not find apose_trellis2_1024.png under /kaggle/input")


def sha256_file(path: Path) -> str:
    digest = hashlib.sha256()
    with path.open("rb") as handle:
        for chunk in iter(lambda: handle.read(1 << 20), b""):
            digest.update(chunk)
    return digest.hexdigest()


def verify_provenance(input_img: Path) -> str:
    """Abort when the kernel was not injected or the input image changed."""
    if len(EXPECTED_INPUT_SHA) != 64 or any(c not in "0123456789abcdef" for c in EXPECTED_INPUT_SHA):
        raise RuntimeError("Kernel provenance missing: expected input SHA-256 was not injected. Aborting.")
    if not REQUEST_ID or REQUEST_ID.startswith("__"):
        raise RuntimeError("Kernel provenance missing: request_id was not injected. Aborting.")
    actual_sha = sha256_file(input_img)
    if actual_sha != EXPECTED_INPUT_SHA:
        raise RuntimeError(
            "Input image SHA-256 mismatch: expected "
            f"{EXPECTED_INPUT_SHA}, got {actual_sha}. Old dataset version or wrong image; aborting."
        )
    return actual_sha


def pick_scratch_dir() -> tuple[Path, bool]:
    """Use /tmp for ComfyUI + 8.5 GB weights so /kaggle/working stays small for Kaggle output upload."""
    tmp_free_gb = shutil.disk_usage("/tmp").free / (1024**3)
    work_free_gb = shutil.disk_usage(OUT_DIR).free / (1024**3)
    log(f"Disk free: /tmp={tmp_free_gb:.2f} GB, /kaggle/working={work_free_gb:.2f} GB")
    if tmp_free_gb >= 12.0:
        scratch = Path("/tmp/gca_comfy_work")
        scratch.mkdir(parents=True, exist_ok=True)
        return scratch, False
    scratch = OUT_DIR / "_tmp_comfy_scratch"
    scratch.mkdir(parents=True, exist_ok=True)
    return scratch, True


def install_comfyui(scratch: Path) -> Path:
    comfy_dir = scratch / "ComfyUI"
    if not comfy_dir.exists():
        run_cmd(["git", "clone", "--branch", COMFYUI_TAG, "--depth", "1", COMFYUI_REPO, str(comfy_dir)])

    # Filter requirements.txt so Kaggle's preinstalled PyTorch 2.11+cu130 is NEVER overwritten.
    skip_prefixes = (
        "torch",
        "torchvision",
        "torchaudio",
        "comfyui-workflow-templates",
        "comfyui-embedded-docs",
        "pyopengl",
        "comfy-angle",
    )
    raw_reqs = (comfy_dir / "requirements.txt").read_text(encoding="utf-8").splitlines()
    filtered: list[str] = []
    for line in raw_reqs:
        s = line.strip()
        if not s or s.startswith("#"):
            continue
        low = s.lower()
        # Keep torchsde, skip torch/torchvision/torchaudio.
        if low.startswith("torchsde"):
            filtered.append(s)
            continue
        if any(low == p or low.startswith(p + "=") or low.startswith(p + ">") or low.startswith(p + "<") or low.startswith(p + "~") for p in skip_prefixes):
            continue
        filtered.append(s)
    filtered.append("huggingface_hub>=0.25.0")

    req_file = scratch / "filtered_requirements.txt"
    req_file.write_text("\n".join(filtered) + "\n", encoding="utf-8")
    run_cmd([sys.executable, "-m", "pip", "install", "-q", "--disable-pip-version-check", "--no-cache-dir", "-r", str(req_file)])

    # Workaround for PyTorch 2.11+cu130 on Tesla T4 (sm_75): cuSOLVER lacks sm_75 kernel image
    # for batched torch.linalg.solve in UnwrapMesh (LSCM charts). Solving the small dense chart
    # systems on CPU takes <1s and avoids cudaErrorNoKernelImageForDevice.
    param_py = comfy_dir / "comfy_extras" / "mesh3d" / "uv_unwrap" / "parameterize.py"
    if param_py.is_file():
        src = param_py.read_text(encoding="utf-8")
        old = "x = torch.linalg.solve(AtA, Atb).cpu().numpy()"
        new = "x = torch.linalg.solve(AtA.cpu(), Atb.cpu()).numpy()"
        if old in src:
            param_py.write_text(src.replace(old, new, 1), encoding="utf-8")
            log("Patched parameterize.py: LSCM torch.linalg.solve routed to CPU for sm_75 compatibility.")
        else:
            log("WARNING: Expected torch.linalg.solve pattern not found in parameterize.py")
    return comfy_dir


def download_models(comfy_dir: Path) -> dict[str, int]:
    from huggingface_hub import hf_hub_download

    sizes: dict[str, int] = {}
    for hf_path, rel_dest in MODEL_FILES:
        dest = comfy_dir / rel_dest
        dest.parent.mkdir(parents=True, exist_ok=True)
        if not dest.is_file():
            log(f"Downloading {HF_REPO}@{HF_REVISION[:8]}:{hf_path} ...")
            downloaded = hf_hub_download(
                repo_id=HF_REPO,
                filename=hf_path,
                revision=HF_REVISION,
                local_dir=str(comfy_dir / "_hf_cache"),
            )
            shutil.move(downloaded, str(dest))
        sizes[hf_path] = dest.stat().st_size
        log(f"  ready: {rel_dest} ({sizes[hf_path] / 1e9:.2f} GB)")
    shutil.rmtree(comfy_dir / "_hf_cache", ignore_errors=True)
    return sizes


def http_json(method: str, path: str, payload: dict[str, Any] | None = None, timeout: int = 30) -> dict[str, Any]:
    url = COMFY_BASE_URL + path
    data = json.dumps(payload).encode("utf-8") if payload is not None else None
    headers = {"Content-Type": "application/json"} if data is not None else {}
    req = urllib.request.Request(url, data=data, headers=headers, method=method)
    try:
        with urllib.request.urlopen(req, timeout=timeout) as resp:
            body = resp.read().decode("utf-8")
            return json.loads(body) if body.strip() else {}
    except urllib.error.HTTPError as exc:
        err_body = exc.read().decode("utf-8", errors="replace")
        raise RuntimeError(f"HTTP {exc.code} on {method} {path}: {err_body[:1500]}") from exc


def wait_for_server(proc: subprocess.Popen[str], timeout_s: int = 180) -> dict[str, Any]:
    t0 = time.monotonic()
    while time.monotonic() - t0 < timeout_s:
        if proc.poll() is not None:
            raise RuntimeError(f"ComfyUI exited prematurely with code {proc.returncode}")
        try:
            return http_json("GET", "/system_stats", timeout=5)
        except Exception:
            time.sleep(2.0)
    raise TimeoutError(f"ComfyUI did not become ready within {timeout_s}s")


def build_trellis2_prompt(
    image_filename: str,
    seed: int,
    use_upsample: bool,
    upsample_resolution: int,
    remesh_resolution: int,
    decimate_faces: int,
    texture_size: int,
    filename_prefix: str,
    params: dict[str, Any] | None = None,
) -> dict[str, Any]:
    p = resolve_params("current")[1]
    if params:
        p.update({k: v for k, v in params.items() if k in p})
    prompt: dict[str, Any] = {
        "1": {
            "class_type": "LoadImage",
            "inputs": {"image": image_filename},
        },
        "2": {
            "class_type": "CLIPVisionLoader",
            "inputs": {"clip_name": "dino_v3_vit_l.safetensors"},
        },
        "3": {
            "class_type": "UNETLoader",
            "inputs": {
                "unet_name": "trellis_2_int8_convrot.safetensors",
                "weight_dtype": "default",
            },
        },
        "4": {
            "class_type": "VAELoader",
            "inputs": {"vae_name": "trellis_2_shape_vae_bf16.safetensors"},
        },
        "5": {
            "class_type": "VAELoader",
            "inputs": {"vae_name": "trellis_2_texture_vae_bf16.safetensors"},
        },
        "6": {
            "class_type": "Trellis2Conditioning",
            "inputs": {
                "clip_vision_model": ["2", 0],
                "image": ["1", 0],
            },
        },
        "7": {
            "class_type": "EmptyTrellis2LatentStructure",
            "inputs": {"batch_size": 1},
        },
        # Structure stage model patching (official ComfyUI TRELLIS.2 defaults)
        "8": {
            "class_type": "CFGOverride",
            "inputs": {
                "model": ["3", 0],
                "cfg": 1.0,
                "start_percent": p["structure_guidance_end"],
                "end_percent": 1.0,
            },
        },
        "9": {
            "class_type": "RescaleCFG",
            "inputs": {
                "model": ["8", 0],
                "multiplier": 0.7,
            },
        },
        "10": {
            "class_type": "ModelSamplingSD3",
            "inputs": {
                "model": ["9", 0],
                "shift": p["structure_shift"],
            },
        },
        "11": {
            "class_type": "KSampler",
            "inputs": {
                "model": ["10", 0],
                "positive": ["6", 0],
                "negative": ["6", 1],
                "latent_image": ["7", 0],
                "seed": seed + 14,
                "steps": p["structure_steps"],
                "cfg": p["structure_cfg"],
                "sampler_name": "euler",
                "scheduler": "normal",
                "denoise": 1.0,
            },
        },
        "12": {
            "class_type": "VaeDecodeStructureTrellis2",
            "inputs": {
                "samples": ["11", 0],
                "vae": ["4", 0],
                "resolution": "32",
            },
        },
        # Shape stage model patching
        "13": {
            "class_type": "CFGOverride",
            "inputs": {
                "model": ["3", 0],
                "cfg": 1.0,
                "start_percent": p["shape_guidance_end"],
                "end_percent": 1.0,
            },
        },
        "14": {
            "class_type": "RescaleCFG",
            "inputs": {
                "model": ["13", 0],
                "multiplier": 0.5,
            },
        },
        "15": {
            "class_type": "Trellis2ShapeStage",
            "inputs": {
                "positive": ["6", 0],
                "negative": ["6", 1],
                "voxel": ["12", 0],
            },
        },
        "16": {
            "class_type": "KSampler",
            "inputs": {
                "model": ["14", 0],
                "positive": ["15", 0],
                "negative": ["15", 1],
                "latent_image": ["15", 2],
                "seed": seed,
                "steps": p["shape_steps"],
                "cfg": p["shape_cfg"],
                "sampler_name": "euler",
                "scheduler": "normal",
                "denoise": 1.0,
            },
        },
    }

    shape_model_ref: list[Any] = ["14", 0]
    if p.get("shape_shift") is not None:
        prompt["31"] = {
            "class_type": "ModelSamplingSD3",
            "inputs": {"model": ["14", 0], "shift": p["shape_shift"]},
        }
        shape_model_ref = ["31", 0]
        prompt["16"]["inputs"]["model"] = shape_model_ref

    if use_upsample:
        prompt["17"] = {
            "class_type": "Trellis2UpsampleStage",
            "inputs": {
                "positive": ["15", 0],
                "negative": ["15", 1],
                "shape_latent": ["16", 0],
                "vae": ["4", 0],
                "target_resolution": upsample_resolution,
            },
        }
        prompt["18"] = {
            "class_type": "KSampler",
            "inputs": {
                "model": shape_model_ref,
                "positive": ["17", 0],
                "negative": ["17", 1],
                "latent_image": ["17", 2],
                "seed": seed,
                "steps": p["upsample_steps"],
                "cfg": p["shape_cfg"],
                "sampler_name": "euler",
                "scheduler": "simple",
                "denoise": 1.0,
            },
        }
        shape_latent_ref = ["18", 0]
        tex_pos_ref = ["17", 0]
        tex_neg_ref = ["17", 1]
    else:
        shape_latent_ref = ["16", 0]
        tex_pos_ref = ["15", 0]
        tex_neg_ref = ["15", 1]

    texture_model_ref: list[Any] = ["3", 0]
    if p.get("texture_shift") is not None:
        prompt["32"] = {
            "class_type": "ModelSamplingSD3",
            "inputs": {"model": ["3", 0], "shift": p["texture_shift"]},
        }
        texture_model_ref = ["32", 0]

    prompt.update(
        {
            "19": {
                "class_type": "VaeDecodeShapeTrellis",
                "inputs": {
                    "samples": shape_latent_ref,
                    "vae": ["4", 0],
                },
            },
            "20": {
                "class_type": "Trellis2TextureStage",
                "inputs": {
                    "positive": tex_pos_ref,
                    "negative": tex_neg_ref,
                    "shape_latent": shape_latent_ref,
                },
            },
            "21": {
                "class_type": "KSampler",
                "inputs": {
                    "model": texture_model_ref,
                    "positive": ["20", 0],
                    "negative": ["20", 1],
                    "latent_image": ["20", 2],
                    "seed": seed + 1,
                    "steps": p["texture_steps"],
                    "cfg": p["texture_cfg"],
                    "sampler_name": "euler",
                    "scheduler": "normal",
                    "denoise": 1.0,
                },
            },
            "22": {
                "class_type": "VaeDecodeTextureTrellis",
                "inputs": {
                    "samples": ["21", 0],
                    "vae": ["5", 0],
                    "shape_subdivides": ["19", 1],
                },
            },
            "23": {
                "class_type": "RemeshMesh",
                "inputs": {
                    "mesh": ["19", 0],
                    "resolution": remesh_resolution,
                    "sign_mode": "solid",
                    "sign_mode.fill": 20.0,
                    "sign_mode.qef": False,
                    "band": 1.0,
                    "project_back": 0.0,
                    "fix_poles": False,
                    "smooth_iters": 0,
                    "drop_small_components": 0.01,
                    "precluster_max_verts": 20000000,
                },
            },
            "24": {
                "class_type": "DecimateMesh",
                "inputs": {
                    "mesh": ["23", 0],
                    "target_face_count": decimate_faces,
                    "placement_mode": "midpoint",
                },
            },
            "25": {
                "class_type": "MeshSmoothNormals",
                "inputs": {
                    "mesh": ["24", 0],
                    "crease_angle": p["crease_angle"],
                },
            },
            "26": {
                "class_type": "UnwrapMesh",
                "inputs": {
                    "mesh": ["25", 0],
                    "segmenter": "pec",
                    "resolution": texture_size,
                    "padding": p["uv_padding"],
                    "weld_distance": 0.0002,
                },
            },
            "27": {
                "class_type": "BakeTextureFromVoxel",
                "inputs": {
                    "mesh": ["26", 0],
                    "voxel_colors": ["22", 0],
                    "texture_size": texture_size,
                    "reference_mesh": ["19", 0],
                },
            },
            "28": {
                "class_type": "ApplyTextureToMesh",
                "inputs": {
                    "mesh": ["26", 0],
                    "base_color": ["27", 0],
                    "metallic": ["27", 1],
                    "roughness": ["27", 2],
                },
            },
            "29": {
                "class_type": "MeshSmoothNormals",
                "inputs": {
                    "mesh": ["28", 0],
                    "crease_angle": p["crease_angle"],
                },
            },
            "30": {
                "class_type": "SaveGLB",
                "inputs": {
                    "mesh": ["29", 0],
                    "filename_prefix": filename_prefix,
                },
            },
        }
    )
    return prompt


def run_prompt(prompt: dict[str, Any], timeout_s: int = 1800) -> dict[str, Any]:
    resp = http_json("POST", "/prompt", {"prompt": prompt, "client_id": "char15c"}, timeout=60)
    prompt_id = resp.get("prompt_id")
    if not prompt_id:
        raise RuntimeError(f"ComfyUI rejected prompt: {resp}")
    log(f"Queued prompt_id={prompt_id}")

    t0 = time.monotonic()
    last_log = 0.0
    while time.monotonic() - t0 < timeout_s:
        hist = http_json("GET", f"/history/{prompt_id}", timeout=30)
        if prompt_id in hist:
            entry = hist[prompt_id]
            status = entry.get("status", {})
            status_str = status.get("status_str", "")
            if status_str == "error":
                msgs = status.get("messages", [])
                raise RuntimeError(f"ComfyUI execution error: {json.dumps(msgs)[:2500]}")
            if status.get("completed") or status_str == "success":
                return entry
        elapsed = time.monotonic() - t0
        if elapsed - last_log >= 30.0:
            log(f"  still running ({elapsed:.0f}s elapsed)...")
            last_log = elapsed
        time.sleep(3.0)
    raise TimeoutError(f"Prompt {prompt_id} did not finish within {timeout_s}s")


def inspect_glb(glb_path: Path) -> dict[str, Any]:
    data = glb_path.read_bytes()
    if len(data) < 20 or data[:4] != b"glTF":
        raise ValueError(f"Invalid GLB header in {glb_path}")
    version, total_len = struct.unpack_from("<II", data, 4)
    chunk_len, chunk_type = struct.unpack_from("<II", data, 12)
    if chunk_type != 0x4E4F534A:  # JSON
        raise ValueError("Missing JSON chunk in GLB")
    gltf = json.loads(data[20 : 20 + chunk_len].decode("utf-8"))

    accessors = gltf.get("accessors", [])
    total_verts = 0
    total_tris = 0
    for mesh in gltf.get("meshes", []):
        for prim in mesh.get("primitives", []):
            pos_idx = prim.get("attributes", {}).get("POSITION")
            if pos_idx is not None and pos_idx < len(accessors):
                total_verts += int(accessors[pos_idx].get("count", 0))
            idx_acc = prim.get("indices")
            if idx_acc is not None and idx_acc < len(accessors):
                total_tris += int(accessors[idx_acc].get("count", 0)) // 3
            elif pos_idx is not None and pos_idx < len(accessors):
                total_tris += int(accessors[pos_idx].get("count", 0)) // 3

    return {
        "glb_version": version,
        "file_bytes": len(data),
        "file_mb": round(len(data) / (1024 * 1024), 2),
        "meshes": len(gltf.get("meshes", [])),
        "materials": len(gltf.get("materials", [])),
        "textures": len(gltf.get("textures", [])),
        "images": len(gltf.get("images", [])),
        "vertices": total_verts,
        "triangles": total_tris,
    }


def parse_cli_params(argv: list[str] | None = None) -> tuple[str, dict[str, Any]]:
    import argparse

    ap = argparse.ArgumentParser(description="TRELLIS.2 parameter profile (D3D-PARAM-01).")
    ap.add_argument("--param-profile", default=os.environ.get("GCA_TRELLIS2_PROFILE", "current"))
    for key in OVERRIDE_KEYS:
        ap.add_argument(
            f"--{key.replace('_', '-')}",
            default=os.environ.get(f"GCA_TRELLIS2_{key.upper()}", None),
        )
    ns = ap.parse_args(argv)
    overrides = {k: getattr(ns, k) for k in OVERRIDE_KEYS if getattr(ns, k) is not None}
    return resolve_params(ns.param_profile, overrides)


def main() -> int:
    t_total_start = time.monotonic()
    try:
        profile_name, params = parse_cli_params()
    except ValueError as exc:
        log(f"Invalid TRELLIS.2 parameters: {exc}")
        return 2
    log(f"TRELLIS.2 params: profile={profile_name} {profile_summary(params)}")
    OUT_DIR.mkdir(parents=True, exist_ok=True)
    vram_mon = VramMonitor(OUT_DIR / "vram_trace.csv")
    vram_mon.start()

    scratch, scratch_in_working = pick_scratch_dir()
    comfy_log_path = OUT_DIR / "comfyui.log"
    comfy_proc: subprocess.Popen[str] | None = None

    report: dict[str, Any] = {
        "task": "CHAR-15C",
        "request_id": REQUEST_ID,
        "timestamp_utc": datetime.now(timezone.utc).isoformat(),
        "status": "failed",
        "pinned": {
            "comfyui_repo": COMFYUI_REPO,
            "comfyui_tag": COMFYUI_TAG,
            "hf_repo": HF_REPO,
            "hf_revision": HF_REVISION,
            "base_seed": BASE_SEED,
        },
        "params": {"profile": profile_name, "resolved": profile_summary(params)},
        "attempts": [],
    }

    try:
        input_img = find_input_image()
        log(f"Found preprocessed input image: {input_img} ({input_img.stat().st_size} bytes)")
        report["input_image"] = str(input_img)
        report["expected_input_sha256"] = EXPECTED_INPUT_SHA
        report["input_sha256"] = verify_provenance(input_img)
        log(f"Provenance OK: request_id={REQUEST_ID} input_sha256={report['input_sha256']}")

        t_setup0 = time.monotonic()
        comfy_dir = install_comfyui(scratch)
        model_sizes = download_models(comfy_dir)
        report["model_sizes_bytes"] = model_sizes
        report["setup_seconds"] = round(time.monotonic() - t_setup0, 2)

        in_dir = scratch / "comfy_in"
        out_dir = scratch / "comfy_out"
        in_dir.mkdir(parents=True, exist_ok=True)
        out_dir.mkdir(parents=True, exist_ok=True)
        staged_name = "apose_trellis2_1024.png"
        shutil.copy2(input_img, in_dir / staged_name)

        cmd = [
            sys.executable,
            str(comfy_dir / "main.py"),
            "--listen",
            "127.0.0.1",
            "--port",
            str(COMFY_PORT),
            "--lowvram",
            "--force-fp16",
            "--fp16-vae",
            "--disable-auto-launch",
            "--disable-all-custom-nodes",
            "--input-directory",
            str(in_dir),
            "--output-directory",
            str(out_dir),
        ]
        log("Starting ComfyUI headless server: " + " ".join(cmd))
        with comfy_log_path.open("w", encoding="utf-8") as log_f:
            comfy_proc = subprocess.Popen(
                cmd,
                cwd=str(comfy_dir),
                stdout=log_f,
                stderr=subprocess.STDOUT,
                text=True,
            )
            stats = wait_for_server(comfy_proc, timeout_s=180)
            report["comfy_system_stats"] = stats
            log("ComfyUI server ready.")

            # Verify core TRELLIS.2 nodes are registered before running inference.
            required_nodes = [
                "Trellis2Conditioning",
                "EmptyTrellis2LatentStructure",
                "VaeDecodeStructureTrellis2",
                "Trellis2ShapeStage",
                "Trellis2UpsampleStage",
                "VaeDecodeShapeTrellis",
                "Trellis2TextureStage",
                "VaeDecodeTextureTrellis",
                "RemeshMesh",
                "DecimateMesh",
                "UnwrapMesh",
                "BakeTextureFromVoxel",
                "ApplyTextureToMesh",
                "MeshSmoothNormals",
                "SaveGLB",
                "CFGOverride",
            ]
            obj_info = http_json("GET", "/object_info", timeout=30)
            missing = [n for n in required_nodes if n not in obj_info]
            if missing:
                raise RuntimeError(f"Missing ComfyUI core nodes in {COMFYUI_TAG}: {missing}")
            log(f"Verified all {len(required_nodes)} required ComfyUI nodes are loaded.")

            tiers = [
                {
                    "name": "trellis2_1024",
                    "use_upsample": True,
                    "upsample_resolution": 1024,
                    "remesh_resolution": 768,
                    "decimate_faces": 150000,
                    "texture_size": 2048,
                },
                {
                    "name": "trellis2_512_fallback",
                    "use_upsample": False,
                    "upsample_resolution": 512,
                    "remesh_resolution": 512,
                    "decimate_faces": 120000,
                    "texture_size": 1024,
                },
            ]

            produced_glb: Path | None = None
            for tier in tiers:
                t_inf0 = time.monotonic()
                log(f"=== Running tier: {tier['name']} ===")
                prompt = build_trellis2_prompt(
                    image_filename=staged_name,
                    seed=BASE_SEED,
                    use_upsample=tier["use_upsample"],
                    upsample_resolution=tier["upsample_resolution"],
                    remesh_resolution=tier["remesh_resolution"],
                    decimate_faces=tier["decimate_faces"],
                    texture_size=tier["texture_size"],
                    filename_prefix=f"char15c_{tier['name']}",
                    params=params,
                )
                try:
                    run_prompt(prompt, timeout_s=1800)
                    glbs = sorted(out_dir.rglob(f"char15c_{tier['name']}*.glb"), key=lambda p: p.stat().st_mtime)
                    if not glbs:
                        glbs = sorted(out_dir.rglob("*.glb"), key=lambda p: p.stat().st_mtime)
                    if not glbs:
                        raise RuntimeError("ComfyUI finished cleanly but no .glb file was written.")
                    produced_glb = glbs[-1]
                    inf_sec = round(time.monotonic() - t_inf0, 2)
                    report["attempts"].append(
                        {
                            "tier": tier["name"],
                            "config": tier,
                            "status": "success",
                            "inference_seconds": inf_sec,
                            "output_file": produced_glb.name,
                        }
                    )
                    report["selected_tier"] = tier["name"]
                    report["inference_seconds"] = inf_sec
                    log(f"Tier {tier['name']} succeeded in {inf_sec}s -> {produced_glb.name}")
                    break
                except Exception as exc:
                    inf_sec = round(time.monotonic() - t_inf0, 2)
                    err_text = str(exc)
                    log(f"Tier {tier['name']} failed after {inf_sec}s: {err_text[:600]}")
                    report["attempts"].append(
                        {
                            "tier": tier["name"],
                            "config": tier,
                            "status": "failed",
                            "inference_seconds": inf_sec,
                            "error": err_text[:2000],
                        }
                    )
                    try:
                        http_json("POST", "/free", {"unload_models": True, "free_memory": True}, timeout=15)
                    except Exception:
                        pass
                    if not any(tok in err_text.lower() for tok in ("out of memory", "outofmemory", "oom")):
                        log("Non-OOM failure detected; skipping lower-resolution fallback to save GPU quota.")
                        break

            if produced_glb is None:
                raise RuntimeError("All TRELLIS.2 tiers failed. Inspect comfyui.log and infer_report.json.")

            final_glb = OUT_DIR / "char15c_apose_raw.glb"
            shutil.copy2(produced_glb, final_glb)
            glb_metrics = inspect_glb(final_glb)
            report["glb_metrics"] = glb_metrics
            report["output_glb"] = final_glb.name
            report["status"] = "success"
            log(f"Final GLB ready: {final_glb.name} | {glb_metrics}")

    except Exception as exc:
        report["error"] = str(exc)[:3000]
        log(f"FATAL: {exc}")
    finally:
        if comfy_proc is not None and comfy_proc.poll() is None:
            comfy_proc.terminate()
            try:
                comfy_proc.wait(timeout=15)
            except subprocess.TimeoutExpired:
                comfy_proc.kill()
        vram_mon.stop()
        if scratch_in_working:
            shutil.rmtree(scratch, ignore_errors=True)

        report["total_runtime_seconds"] = round(time.monotonic() - t_total_start, 2)
        report["peak_vram_mib"] = {
            str(idx): {
                "name": vram_mon.gpu_names.get(idx, "unknown"),
                "peak_used_mib": vram_mon.peak_mib.get(idx, 0),
                "total_mib": vram_mon.total_mib.get(idx, 0),
            }
            for idx in sorted(vram_mon.peak_mib)
        }
        report["max_peak_vram_mib"] = max(vram_mon.peak_mib.values(), default=0)
        report_path = OUT_DIR / "infer_report.json"
        report_path.write_text(json.dumps(report, indent=2) + "\n", encoding="utf-8")
        log("=== CHAR-15C Summary ===")
        log(json.dumps(report, indent=2))

    return 0 if report.get("status") == "success" else 1


if __name__ == "__main__":
    sys.exit(main())
