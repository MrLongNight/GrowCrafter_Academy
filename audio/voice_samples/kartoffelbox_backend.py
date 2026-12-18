#!/usr/bin/env python3
"""Persistent Kartoffelbox-v0.1 backend for tts_action_runner (JSONL protocol)."""
from __future__ import annotations

import json
import os
import subprocess
import sys
import time
from pathlib import Path

import soundfile as sf
import torch
from huggingface_hub import hf_hub_download
from safetensors.torch import load_file
from chatterbox.tts import ChatterboxTTS


def load_model():
    torch.set_num_threads(max(1, min(4, os.cpu_count() or 1)))
    model = ChatterboxTTS.from_pretrained(device="cpu")
    checkpoint = hf_hub_download(
        repo_id="SebastianBodza/Kartoffelbox-v0.1",
        filename="t3_cfg.safetensors",
        token=os.environ.get("HF_TOKEN") or None,
    )
    model.t3.load_state_dict(load_file(checkpoint, device="cpu"))
    model.t3.eval()
    return model


def generate(model, job):
    text = job.get("text")
    reference = Path(str(job.get("voiceReference", ""))).expanduser()
    if not isinstance(text, str) or not text.strip():
        raise ValueError("text fehlt oder ist leer")
    if not reference.is_file():
        raise ValueError(f"voiceReference nicht gefunden: {reference}")
    profile = job.get("emotionProfile") or {}
    exaggeration = float(profile.get("exaggeration", 0.5))
    cfg_weight = float(profile.get("cfg_weight", 0.5))
    temperature = float(profile.get("temperature", 0.8))
    if not 0.0 <= exaggeration <= 2.0:
        raise ValueError("exaggeration außerhalb 0..2")
    if not 0.0 <= cfg_weight <= 1.0:
        raise ValueError("cfg_weight außerhalb 0..1")
    if not 0.05 <= temperature <= 5.0:
        raise ValueError("temperature außerhalb 0.05..5")
    seed = int(job.get("seed", 42))
    torch.manual_seed(seed)
    if torch.cuda.is_available():
        torch.cuda.manual_seed_all(seed)
    target = Path(job["output_path"])
    target.parent.mkdir(parents=True, exist_ok=True)
    started = time.perf_counter()
    with torch.inference_mode():
        audio = model.generate(
            text,
            audio_prompt_path=str(reference),
            exaggeration=exaggeration,
            cfg_weight=cfg_weight,
            temperature=temperature,
        )
    samples = audio.squeeze().detach().cpu().numpy()
    if samples.ndim != 1 or len(samples) == 0:
        raise RuntimeError("Modell lieferte kein mono-Audiosignal")
    if not bool(torch.isfinite(torch.as_tensor(samples)).all()):
        raise RuntimeError("Audio enthält NaN/Inf")
    duration = len(samples) / model.sr
    if duration < 0.25:
        raise RuntimeError("Audioausgabe ist unerwartet kurz")
    wav_path = target if job["output_format"] == "wav" else target.with_suffix(".backend.wav")
    sf.write(str(wav_path), samples, model.sr, subtype="PCM_16")
    if job["output_format"] != "wav":
        codecs = {"mp3": "libmp3lame", "ogg": "libvorbis", "flac": "flac"}
        codec = codecs[job["output_format"]]
        subprocess.run(
            ["ffmpeg", "-y", "-hide_banner", "-loglevel", "error", "-i", str(wav_path),
             "-codec:a", codec, "-map_metadata", "-1", str(target)],
            check=True,
        )
        wav_path.unlink(missing_ok=True)
    return {
        "ok": True,
        "duration_seconds": round(duration, 3),
        "generation_seconds": round(time.perf_counter() - started, 3),
        "sample_rate_hz": int(model.sr),
        "voice_id": job.get("voiceId"),
        "emotion": job.get("emotion"),
    }


def main():
    try:
        model = load_model()
    except Exception as exc:
        print(json.dumps({"ok": False, "error": f"Modellstart fehlgeschlagen: {exc}"}), flush=True)
        return 2
    for line in sys.stdin:
        if not line.strip():
            continue
        try:
            response = generate(model, json.loads(line))
        except Exception as exc:
            response = {"ok": False, "error": f"{type(exc).__name__}: {exc}"}
        print(json.dumps(response, ensure_ascii=False), flush=True)
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
