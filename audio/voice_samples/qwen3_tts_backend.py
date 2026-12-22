#!/usr/bin/env python3
"""Persistent Qwen3-TTS German voice-design backend for the resumable JSONL runner."""
from __future__ import annotations

import json
import os
import subprocess
import sys
import time
from pathlib import Path


MODEL_ID = "Qwen/Qwen3-TTS-12Hz-1.7B-VoiceDesign"
VOICE_DESCRIPTIONS = {
    "de_voice_a": "Männliche deutsche Stimme, mittlere bis tiefe Tonlage, warm, ruhig, erwachsen, sonor und mit klarer hochdeutscher Aussprache.",
    "de_voice_b": "Weibliche deutsche Stimme, mittlere Tonlage, hell, freundlich, lebendig, natürlich und mit klarer hochdeutscher Aussprache.",
    "de_voice_c": "Männliche deutsche Stimme, höhere Tenorlage, markant, leicht rau, präsent und mit klarer hochdeutscher Aussprache.",
}
EMOTION_INSTRUCTIONS = {
    "neutral": "Sprich neutral, ruhig und sachlich, ohne zusätzliche emotionale Färbung.",
    "friendly_encouraging": "Sprich mit einem hörbaren, warmen Lächeln. Hebe die Schlüsselwörter freundlich und leicht an, nutze eine lebendige, melodische Intonation und ein mittleres bis leicht erhöhtes Tempo. Lass die Stimme offen, zugewandt und ermutigend klingen; vermeide monotones Vorlesen.",
    "curious_surprised": "Reagiere spontan und deutlich überrascht. Beginne aufmerksam, hebe bei der überraschenden Information die Tonhöhe klar an, setze eine kurze echte Reaktionspause und betone das entscheidende Wort mit hörbarem Staunen. Sprich lebendig und variabel, nicht monoton.",
    "concerned_serious": "Klinge ernsthaft besorgt und angespannt. Verwende eine etwas tiefere, festere Stimme, verlangsame das Tempo, setze vor der wichtigen Warnung eine kurze Pause und betone die Gefahr deutlich. Die Sorge soll hörbar sein, ohne zu schreien oder künstlich theatralisch zu wirken.",
    "firm_angry": "Sprich deutlich verärgert und durchsetzungsstark. Erhöhe die stimmliche Intensität, artikuliere härter und präziser, setze klare Akzente auf die entscheidenden Wörter und halte das Tempo bestimmt. Die Verärgerung muss hörbar sein; nicht schreien und nicht lachen.",
}


def build_instruction(job: dict) -> str:
    voice_id = job.get("voiceId")
    if voice_id not in VOICE_DESCRIPTIONS:
        raise ValueError(f"Unbekannte voiceId: {voice_id!r}")
    emotion = job.get("emotion")
    if emotion not in EMOTION_INSTRUCTIONS:
        raise ValueError(f"Nicht unterstütztes Emotionsprofil: {emotion!r}")
    voice = job.get("voiceDescription") or VOICE_DESCRIPTIONS[voice_id]
    expression = job.get("emotionInstruction") or EMOTION_INSTRUCTIONS[emotion]
    if not isinstance(voice, str) or not voice.strip():
        raise ValueError("voiceDescription darf nicht leer sein")
    if not isinstance(expression, str) or not expression.strip():
        raise ValueError("emotionInstruction darf nicht leer sein")
    return f"{voice.strip()} {expression.strip()}"


def load_model():
    import torch
    from qwen_tts import Qwen3TTSModel

    torch.set_num_threads(max(1, min(4, os.cpu_count() or 1)))
    device = "cuda:0" if torch.cuda.is_available() else "cpu"
    return Qwen3TTSModel.from_pretrained(
        MODEL_ID,
        device_map=device,
        dtype=torch.bfloat16,
    )


def generate(model, job: dict) -> dict:
    import numpy as np
    import soundfile as sf
    import torch

    text = job.get("text")
    if not isinstance(text, str) or not text.strip():
        raise ValueError("text fehlt oder ist leer")
    if job.get("language", "German") != "German":
        raise ValueError("Dieser Benchmark ist auf Deutsch festgelegt")
    instruction = build_instruction(job)
    torch.manual_seed(int(job.get("seed", 42)))
    if torch.cuda.is_available():
        torch.cuda.manual_seed_all(int(job.get("seed", 42)))
    target = Path(job["output_path"])
    target.parent.mkdir(parents=True, exist_ok=True)
    started = time.perf_counter()
    with torch.inference_mode():
        wavs, sample_rate = model.generate_voice_design(
            text=text,
            language="German",
            instruct=instruction,
        )
    samples = wavs[0]
    if isinstance(samples, torch.Tensor):
        samples = samples.detach().float().cpu().numpy()
    samples = np.asarray(samples).squeeze()
    if samples.ndim != 1 or samples.size == 0:
        raise RuntimeError("Qwen3-TTS lieferte kein gültiges Mono-Audiosignal")
    if not np.isfinite(samples).all():
        raise RuntimeError("Audio enthält NaN/Inf")
    duration = samples.size / int(sample_rate)
    if duration < 0.25:
        raise RuntimeError("Audioausgabe ist unerwartet kurz")
    wav_path = target if job["output_format"] == "wav" else target.with_suffix(".backend.wav")
    sf.write(str(wav_path), samples, int(sample_rate), subtype="PCM_16")
    if job["output_format"] != "wav":
        codecs = {"mp3": "libmp3lame", "ogg": "libvorbis", "flac": "flac"}
        subprocess.run(
            ["ffmpeg", "-y", "-hide_banner", "-loglevel", "error", "-i", str(wav_path),
             "-codec:a", codecs[job["output_format"]], "-map_metadata", "-1", str(target)],
            check=True,
        )
        wav_path.unlink(missing_ok=True)
    return {
        "ok": True,
        "duration_seconds": round(duration, 3),
        "generation_seconds": round(time.perf_counter() - started, 3),
        "sample_rate_hz": int(sample_rate),
        "voice_id": job.get("voiceId"),
        "emotion": job.get("emotion"),
        "model": MODEL_ID,
    }


def main() -> int:
    try:
        model = load_model()
    except Exception as exc:
        print(json.dumps({"ok": False, "error": f"Qwen3-TTS-Start fehlgeschlagen: {exc}"}), flush=True)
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
