"""CHAR-15B smoke-test kernel executed privately on Kaggle GPU T4 x2.

Checks GPU model/VRAM (nvidia-smi), PyTorch CUDA capability, RAM, free disk,
and outbound internet connectivity (no secrets, no model downloads).
"""
from __future__ import annotations

import json
import os
import platform
import shutil
import subprocess
import sys
import urllib.request
from datetime import datetime, timezone
from pathlib import Path

WORK_DIR = Path("/kaggle/working")
if not WORK_DIR.is_dir():
    WORK_DIR = Path.cwd()


def run_cmd(cmd: list[str]) -> tuple[int, str]:
    try:
        proc = subprocess.run(
            cmd,
            capture_output=True,
            text=True,
            timeout=60,
            check=False,
        )
        return proc.returncode, (proc.stdout + proc.stderr).strip()
    except Exception as exc:
        return -1, f"{type(exc).__name__}: {exc}"


def read_mem_gb() -> dict[str, float]:
    info: dict[str, float] = {}
    meminfo = Path("/proc/meminfo")
    if meminfo.is_file():
        for line in meminfo.read_text(encoding="utf-8").splitlines():
            parts = line.split()
            if len(parts) >= 2 and parts[0] in ("MemTotal:", "MemAvailable:"):
                info[parts[0].rstrip(":")] = round(int(parts[1]) / (1024 * 1024), 2)
    return info


def check_internet(url: str = "https://huggingface.co") -> dict[str, object]:
    req = urllib.request.Request(url, method="HEAD")
    try:
        with urllib.request.urlopen(req, timeout=15) as resp:
            return {"ok": True, "url": url, "status": resp.status}
    except Exception as exc:
        return {"ok": False, "url": url, "error": f"{type(exc).__name__}: {exc}"}


def main() -> int:
    rc_smi, smi_full = run_cmd(["nvidia-smi"])
    rc_csv, smi_csv = run_cmd(
        [
            "nvidia-smi",
            "--query-gpu=index,name,memory.total,driver_version",
            "--format=csv,noheader,nounits",
        ]
    )

    gpus: list[dict[str, object]] = []
    if rc_csv == 0 and smi_csv:
        for line in smi_csv.splitlines():
            cols = [c.strip() for c in line.split(",")]
            if len(cols) >= 4:
                gpus.append(
                    {
                        "index": int(cols[0]),
                        "name": cols[1],
                        "vram_mib": int(cols[2]),
                        "driver_version": cols[3],
                    }
                )

    cuda_info: dict[str, object] = {"torch_available": False}
    try:
        import torch  # type: ignore[import-not-found]

        cuda_info = {
            "torch_available": True,
            "torch_version": torch.__version__,
            "cuda_version": torch.version.cuda,
            "cuda_is_available": bool(torch.cuda.is_available()),
            "device_count": int(torch.cuda.device_count()),
            "devices": [
                {
                    "index": i,
                    "name": torch.cuda.get_device_name(i),
                    "capability": list(torch.cuda.get_device_capability(i)),
                    "total_memory_mib": round(
                        torch.cuda.get_device_properties(i).total_memory / (1024 * 1024)
                    ),
                }
                for i in range(torch.cuda.device_count())
            ],
        }
    except Exception as exc:
        cuda_info["error"] = f"{type(exc).__name__}: {exc}"

    disk = shutil.disk_usage(WORK_DIR)
    internet = check_internet()
    report = {
        "task": "CHAR-15B",
        "timestamp_utc": datetime.now(timezone.utc).isoformat(),
        "python": sys.version,
        "platform": platform.platform(),
        "nvidia_smi_exit_code": rc_smi,
        "gpus": gpus,
        "torch": cuda_info,
        "memory_gb": read_mem_gb(),
        "disk_working_gb": {
            "total": round(disk.total / (1024**3), 2),
            "used": round(disk.used / (1024**3), 2),
            "free": round(disk.free / (1024**3), 2),
        },
        "internet": internet,
        "env_flags": {
            "has_hf_token": bool(os.environ.get("HF_TOKEN")),
            "has_kaggle_token": bool(os.environ.get("KAGGLE_API_TOKEN")),
        },
    }

    (WORK_DIR / "nvidia_smi.txt").write_text(smi_full + "\n", encoding="utf-8")
    (WORK_DIR / "gpu_check_report.json").write_text(
        json.dumps(report, indent=2) + "\n",
        encoding="utf-8",
    )

    print("=== CHAR-15B GPU Check ===")
    print(f"GPUs detected: {len(gpus)}")
    for g in gpus:
        print(f"  [{g['index']}] {g['name']} — {g['vram_mib']} MiB (driver {g['driver_version']})")
    print(f"Internet OK: {internet.get('ok')} ({internet.get('status', internet.get('error'))})")
    print(f"Disk free (/kaggle/working): {report['disk_working_gb']['free']} GB")
    print(f"RAM available: {report['memory_gb'].get('MemAvailable')} GB")

    if rc_smi != 0 or not gpus:
        print("ERROR: No NVIDIA GPU detected.", file=sys.stderr)
        return 1
    if not internet.get("ok"):
        print("ERROR: Outbound internet check failed.", file=sys.stderr)
        return 2
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
