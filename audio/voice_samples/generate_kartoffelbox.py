import hashlib
import json
import os
import re
import subprocess
import time
from datetime import datetime, timezone
from pathlib import Path

import soundfile as sf
import torch
from huggingface_hub import hf_hub_download

MODEL_VARIANT = os.environ.get("MODEL_VARIANT", "standard").strip().lower()
DEFAULT_EXAGGERATION = float(os.environ.get("EXAGGERATION", "0.5"))
DEFAULT_CFG_WEIGHT = float(os.environ.get("CFG_WEIGHT", "0.5"))
DEFAULT_TEMPERATURE = float(os.environ.get("TEMPERATURE", "0.8"))
BASE_SEED = int(float(os.environ.get("SEED", "42")))

if MODEL_VARIANT not in {"standard", "turbo"}:
    raise SystemExit(f"Unbekannte Modellvariante: {MODEL_VARIANT}")
if not 0.0 <= DEFAULT_EXAGGERATION <= 2.0:
    raise SystemExit("exaggeration muss zwischen 0.0 und 2.0 liegen.")
if not 0.0 <= DEFAULT_CFG_WEIGHT <= 1.0:
    raise SystemExit("cfg_weight muss zwischen 0.0 und 1.0 liegen.")
if not 0.05 <= DEFAULT_TEMPERATURE <= 5.0:
    raise SystemExit("temperature muss zwischen 0.05 und 5.0 liegen.")
if MODEL_VARIANT == "turbo" and DEFAULT_TEMPERATURE != 0.8:
    raise SystemExit("Turbo unterstützt in dieser Pipeline keine konfigurierbare temperature; bitte 0.8 verwenden.")

device = "cpu"
torch.set_num_threads(max(1, min(4, os.cpu_count() or 1)))
print(f"Loading Kartoffelbox ({MODEL_VARIANT}) on {device}...")
model_load_started = time.perf_counter()

if MODEL_VARIANT == "standard":
    from chatterbox.tts import ChatterboxTTS
    from safetensors.torch import load_file

    model = ChatterboxTTS.from_pretrained(device=device)
    checkpoint = hf_hub_download(
        repo_id="SebastianBodza/Kartoffelbox-v0.1",
        filename="t3_cfg.safetensors",
        token=os.environ.get("HF_TOKEN") or None,
    )
    t3_state = load_file(checkpoint, device="cpu")
    model.t3.load_state_dict(t3_state)
    model.t3.eval()
    print("Kartoffelbox-v0.1 weights applied to model.t3.")
else:
    from chatterbox.tts_turbo import ChatterboxTurboTTS

    model = ChatterboxTurboTTS.from_pretrained(device)
    checkpoint = hf_hub_download(
        repo_id="SebastianBodza/Kartoffelbox_Turbo",
        filename="model.pt",
        token=os.environ.get("HF_TOKEN") or None,
    )
    checkpoint_state = torch.load(
        checkpoint, map_location=device, weights_only=True
    )
    cleaned_state_dict = {
        key.replace("_orig_mod.", ""): value
        for key, value in checkpoint_state.items()
    }
    model.t3.load_state_dict(cleaned_state_dict)
    model.t3.eval()
    print("Kartoffelbox Turbo weights applied to model.t3.")
    if DEFAULT_EXAGGERATION != 0.5 or DEFAULT_CFG_WEIGHT != 0.5:
        raise SystemExit(
            "Kartoffelbox Turbo unterstützt laut veröffentlichter API "
            "keine Parameter exaggeration/cfg_weight. Für Emotionsregler "
            "bitte model=standard wählen."
        )

model_load_seconds = time.perf_counter() - model_load_started
print(f"METRIC model_load_seconds={model_load_seconds:.2f}")

def parse_block(block):
    lines = [
        line for line in block.strip().splitlines()
        if not line.lstrip().startswith("#")
    ]
    settings = {
        "name": None,
        "exaggeration": DEFAULT_EXAGGERATION,
        "cfg_weight": DEFAULT_CFG_WEIGHT,
        "temperature": DEFAULT_TEMPERATURE,
    }
    if lines and lines[0].strip().startswith("[[") and lines[0].strip().endswith("]]"):
        directive = lines.pop(0).strip()[2:-2]
        for item in directive.split(";"):
            if "=" not in item:
                raise ValueError(f"Ungültige Absatz-Direktive: {item}")
            key, value = item.split("=", 1)
            key, value = key.strip().lower(), value.strip()
            if key == "name":
                settings["name"] = value
            elif key in {"exaggeration", "cfg_weight", "temperature"}:
                settings[key] = float(value)
            else:
                raise ValueError(f"Unbekannter Direktiven-Parameter: {key}")
    text = re.sub(r"\s+", " ", " ".join(lines)).strip()
    if not text:
        raise ValueError("Ein Absatz enthält nach der Direktive keinen Sprachtext.")
    if len(text) > 3000:
        raise ValueError("Einzelne Sprachclips dürfen maximal 3.000 Zeichen enthalten.")
    if not 0.0 <= settings["exaggeration"] <= 2.0:
        raise ValueError("exaggeration muss zwischen 0.0 und 2.0 liegen.")
    if not 0.0 <= settings["cfg_weight"] <= 1.0:
        raise ValueError("cfg_weight muss zwischen 0.0 und 1.0 liegen.")
    if not 0.05 <= settings["temperature"] <= 5.0:
        raise ValueError("temperature muss zwischen 0.05 und 5.0 liegen.")
    if MODEL_VARIANT == "turbo" and (
        settings["exaggeration"] != 0.5
        or settings["cfg_weight"] != 0.5
        or settings["temperature"] != 0.8
    ):
        raise ValueError("Turbo unterstützt keine absatzweisen Emotions-/Sampling-Regler.")
    return text, settings

raw_text = Path("input.txt").read_text(encoding="utf-8-sig")
blocks = [
    part for part in re.split(r"\n\s*\n", raw_text)
    if any(
        line.strip() and not line.lstrip().startswith("#")
        for line in part.splitlines()
    )
]
if not blocks:
    raise SystemExit("input.txt enthält keinen verwendbaren Text.")
if len(blocks) > 40:
    raise SystemExit("Maximal 40 Sprachclips pro Workflow-Run.")

manifest = {
    "created_at": datetime.now(timezone.utc).isoformat(),
    "model_variant": MODEL_VARIANT,
    "device": device,
    "sample_rate_hz": int(model.sr),
    "base_seed": BASE_SEED,
    "clips": [],
}

for index, block in enumerate(blocks, start=1):
    text, settings = parse_block(block)
    label = settings["name"] or f"clip_{index:03d}"
    safe_label = re.sub(r"[^a-zA-Z0-9_-]+", "-", label).strip("-_")[:40] or f"clip_{index:03d}"
    stem = f"speech_{index:03d}_{safe_label}"
    wav_path = Path("output") / f"{stem}.wav"
    mp3_path = Path("output") / f"{stem}.mp3"

    seed = BASE_SEED + index - 1 if BASE_SEED else int.from_bytes(os.urandom(4), "big")
    torch.manual_seed(seed)
    if torch.cuda.is_available():
        torch.cuda.manual_seed_all(seed)

    print(
        f"Generating {stem}: chars={len(text)} "
        f"exaggeration={settings['exaggeration']} "
        f"cfg_weight={settings['cfg_weight']} "
        f"temperature={settings['temperature']} seed={seed}"
    )
    generation_started = time.perf_counter()
    with torch.inference_mode():
        if MODEL_VARIANT == "standard":
            wav = model.generate(
                text,
                exaggeration=settings["exaggeration"],
                cfg_weight=settings["cfg_weight"],
                temperature=settings["temperature"],
            )
        else:
            wav = model.generate(text)

    generation_seconds = time.perf_counter() - generation_started
    audio = wav.squeeze().detach().cpu().numpy()
    if audio.ndim != 1 or len(audio) == 0:
        raise RuntimeError(f"{stem}: ungültiger Audio-Output.")
    if not bool(torch.isfinite(torch.as_tensor(audio)).all()):
        raise RuntimeError(f"{stem}: Audio enthält NaN/Inf.")
    audio_duration_seconds = len(audio) / model.sr
    if audio_duration_seconds < 0.25:
        raise RuntimeError(f"{stem}: Audio ist unerwartet kurz.")
    realtime_factor = generation_seconds / max(audio_duration_seconds, 0.001)

    sf.write(str(wav_path), audio, model.sr, subtype="PCM_16")
    subprocess.run(
        [
            "ffmpeg", "-y", "-hide_banner", "-loglevel", "error",
            "-i", str(wav_path), "-codec:a", "libmp3lame",
            "-b:a", "192k", "-map_metadata", "-1", str(mp3_path),
        ],
        check=True,
    )
    wav_path.unlink(missing_ok=True)

    digest = hashlib.sha256(mp3_path.read_bytes()).hexdigest()
    clip = {
        "file": mp3_path.name,
        "label": label,
        "text": text,
        "characters": len(text),
        "duration_seconds": round(audio_duration_seconds, 3),
        "sample_rate_hz": int(model.sr),
        "settings": settings,
        "seed": seed,
        "generation_seconds": round(generation_seconds, 3),
        "realtime_factor": round(realtime_factor, 3),
        "sha256": digest,
    }
    manifest["clips"].append(clip)
    print(
        f"METRIC {stem} generation_seconds={generation_seconds:.2f} "
        f"audio_seconds={audio_duration_seconds:.2f} "
        f"realtime_factor={realtime_factor:.2f}"
    )
    print(f"Saved {mp3_path}")

Path("output/manifest.json").write_text(
    json.dumps(manifest, ensure_ascii=False, indent=2) + "\n",
    encoding="utf-8",
)
print(f"Done: {len(manifest['clips'])} MP3 file(s) in output/")
