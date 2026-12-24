#!/usr/bin/env python3
"""JSONL adapter for the native gabriele-mastrapasqua/qwen3-tts CLI."""
from __future__ import annotations

import json
import os
import shutil
import subprocess
import sys
import time
import wave
from pathlib import Path

UPSTREAM_REVISION = "ef339be58a778b062e1c14382347964552eae007"
MODEL_ID = "Qwen/Qwen3-TTS-12Hz-1.7B-CustomVoice"
ENGINE_NAME = "gabriele-mastrapasqua/qwen3-tts"
SUPPORTED_VOICES = {"ryan", "vivian", "serena", "aiden", "eric", "dylan", "uncle_fu", "ono_anna", "sohee"}
EMOTION_ALIASES = {"sadness": "sad"}
SUPPORTED_EMOTIONS = {"joy", "sad", "anger", "fear", "disgust", "surprise"}


def extract_inline_tags(text: str) -> list[str]:
    tags = []
    cursor = 0
    while True:
        start = text.find("[", cursor)
        if start < 0:
            return tags
        end = text.find("]", start + 1)
        if end < 0:
            return tags
        tag = text[start:end + 1]
        body = tag[1:-1]
        if body.isalpha() or body.lower().startswith(("pause:", "break:")):
            tags.append(tag)
        cursor = end + 1


def _number(job: dict, key: str, default: float, minimum: float, maximum: float) -> float:
    value = float(job.get(key, default))
    if not minimum <= value <= maximum:
        raise ValueError(f"{key} muss zwischen {minimum} und {maximum} liegen")
    return value


def build_command(job: dict, output_path: str | Path | None = None) -> list[str]:
    text = job.get("text")
    if not isinstance(text, str) or not text.strip():
        raise ValueError("text fehlt oder ist leer")
    if job.get("language", "German") != "German":
        raise ValueError("Dieser Benchmark ist auf Deutsch festgelegt")
    voice = job.get("voiceId")
    if voice not in SUPPORTED_VOICES:
        raise ValueError(f"Ungültige native CustomVoice-Stimme: {voice!r}")
    emotion = job.get("emotion", "neutral")
    if not isinstance(emotion, str):
        raise ValueError("emotion muss eine Zeichenkette sein")
    emotion = EMOTION_ALIASES.get(emotion, emotion)
    if emotion != "neutral" and emotion not in SUPPORTED_EMOTIONS:
        raise ValueError(f"Nicht unterstützte native Emotion: {emotion!r}")

    quantization = job.get("quantization", os.environ.get("QWEN_TTS_QUANTIZATION", "INT8"))
    quant_flags = {"INT8": "--int8", "INT4": "--int4", "BF16": None}
    if quantization not in quant_flags:
        raise ValueError(f"Nicht unterstützte native Quantisierung: {quantization!r}")

    model_dir = os.environ.get("QWEN_TTS_MODEL_DIR", "qwen3-tts-1.7b")
    binary = os.environ.get("QWEN_TTS_BIN", "qwen_tts")
    target = str(output_path or job.get("output_path") or "")
    if not target:
        raise ValueError("output_path fehlt")

    command = [
        binary, "--model-dir", model_dir, "--speaker", voice, "--language", "German",
        "--text", text, "--temperature", str(_number(job, "temperature", 0.9, 0.0, 2.0)),
        "--top-k", str(int(job.get("top_k", 50))),
        "--rep-penalty", str(_number(job, "repetition_penalty", 1.05, 0.5, 2.0)),
        "--seed", str(int(job.get("seed", 42))),
        "--threads", str(max(1, int(os.environ.get("QWEN_TTS_THREADS", "4")))),
        "--silent", "--output", target,
    ]
    if emotion != "neutral":
        command.extend(["--emotion", emotion])
    if "steer_weight" in job:
        command.extend(["--steer-weight", str(_number(job, "steer_weight", 1.0, 0.000001, 20.0))])
    if "rate" in job:
        command.extend(["--rate", str(_number(job, "rate", 1.0, 0.25, 4.0))])
    if "volume" in job:
        command.extend(["--volume", str(_number(job, "volume", 1.0, 0.0, 2.0))])
    instruct = job.get("instruct_override")
    if instruct:
        if not isinstance(instruct, str) or not instruct.strip():
            raise ValueError("instruct_override muss eine nicht-leere Zeichenkette sein")
        command.extend(["--instruct", instruct.strip()])
    if quant_flags[quantization]:
        command.append(quant_flags[quantization])
    return command


def wav_duration_seconds(path: str | Path) -> tuple[float, int]:
    try:
        with wave.open(str(path), "rb") as audio:
            if audio.getnchannels() != 1 or audio.getsampwidth() != 2 or audio.getnframes() <= 0:
                raise ValueError("Qwen lieferte kein gültiges Mono-PCM16-WAV")
            duration = audio.getnframes() / audio.getframerate()
            rate = audio.getframerate()
    except (wave.Error, EOFError) as exc:
        raise ValueError(f"Ungültige WAV-Datei: {exc}") from exc
    if rate != 24000 or duration < 0.25:
        raise ValueError(f"Unerwartetes WAV-Format oder zu kurze Ausgabe: {rate} Hz, {duration:.3f} s")
    return duration, rate


def generate(job: dict) -> dict:
    output = Path(job["output_path"])
    output.parent.mkdir(parents=True, exist_ok=True)
    output_format = job.get("output_format", "wav")
    native_wav = output if output_format == "wav" else output.with_name(output.stem + ".native.wav")
    command = build_command(job, native_wav)
    started = time.perf_counter()
    completed = subprocess.run(
        command, capture_output=True, text=True, check=False,
        timeout=int(os.environ.get("QWEN_TTS_JOB_TIMEOUT", "3600")),
    )
    if completed.returncode != 0:
        detail = (completed.stderr or completed.stdout or "keine Engine-Ausgabe").strip()
        raise RuntimeError(f"Native Qwen3-TTS CLI exit={completed.returncode}: {detail[-3000:]}")
    if not native_wav.is_file():
        raise RuntimeError(f"Native Engine erzeugte keine WAV-Datei: {native_wav}")
    duration, sample_rate = wav_duration_seconds(native_wav)
    if output_format != "wav":
        codecs = {"mp3": ["-codec:a", "libmp3lame"], "ogg": ["-codec:a", "libvorbis"], "flac": ["-codec:a", "flac"]}
        if output_format not in codecs or not shutil.which("ffmpeg"):
            raise RuntimeError(f"Kein nativer Container-Export und ffmpeg-Konverter fehlt für {output_format}")
        subprocess.run(
            ["ffmpeg", "-y", "-hide_banner", "-loglevel", "error", "-i", str(native_wav),
             *codecs[output_format], "-map_metadata", "-1", str(output)],
            check=True, capture_output=True, text=True,
        )
        native_wav.unlink(missing_ok=True)
    elapsed = time.perf_counter() - started
    tags = extract_inline_tags(job["text"])
    return {
        "ok": True, "duration_seconds": round(duration, 4),
        "generation_seconds": round(elapsed, 4), "wall_clock_seconds": round(elapsed, 4),
        "real_time_factor": round(elapsed / duration, 5), "sample_rate_hz": sample_rate,
        "text_characters": len(job["text"]), "used_inline_tags": tags,
        "inline_tag_handling": "native_inline_markup_parser" if tags else "none",
        "parser_support": "native",
        "sampling": {"temperature": float(job.get("temperature", 0.9)),
            "top_k": int(job.get("top_k", 50)),
            "repetition_penalty": float(job.get("repetition_penalty", 1.05)),
            "seed": int(job.get("seed", 42))},
        "emotion": job.get("emotion", "neutral"), "emotion_control": "native_emotion_steer",
        "voice_id": job.get("voiceId"),
        "quantization": job.get("quantization", os.environ.get("QWEN_TTS_QUANTIZATION", "INT8")),
        "rate": float(job.get("rate", 1.0)), "volume": float(job.get("volume", 1.0)),
        "steer_weight": job.get("steer_weight"),
        "native_parameters": {"emotion": EMOTION_ALIASES.get(job.get("emotion", "neutral"), job.get("emotion", "neutral")),
            "steer_weight": job.get("steer_weight"), "rate": job.get("rate", 1.0),
            "volume": job.get("volume", 1.0), "inline_tags": tags},
        "model": MODEL_ID, "engine": ENGINE_NAME, "engine_revision": UPSTREAM_REVISION, "device": "CPU",
    }


def main() -> int:
    for line in sys.stdin:
        if not line.strip():
            continue
        try:
            result = generate(json.loads(line))
        except Exception as exc:
            result = {"ok": False, "error": f"{type(exc).__name__}: {exc}"}
        print(json.dumps(result, ensure_ascii=False), flush=True)
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
