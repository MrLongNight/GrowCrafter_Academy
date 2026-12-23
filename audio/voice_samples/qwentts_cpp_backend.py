#!/usr/bin/env python3
"""Persistent JSONL adapter for qwentts.cpp Qwen3-TTS CustomVoice CPU inference."""
from __future__ import annotations
import io, json, os, re, subprocess, sys, time, urllib.error, urllib.request, wave
from pathlib import Path

SERVER_URL = os.environ.get("QWEN_TTS_SERVER_URL", "http://127.0.0.1:8080").rstrip("/")
MODEL_ALIAS = os.environ.get("QWEN_TTS_MODEL_ALIAS", "qwen3-customvoice-Q8_0")
EMOTION_RECIPES = {
    "neutral": "",
    "joy": "bright, radiant joy, light and warm, smiling through every word",
    "anger": "furious, seething, enraged tone, voice sharp and hard, barely holding back the rage",
    "fear": "frightened, trembling, anxious tone, voice shaky and breathless with dread",
    "sadness": "sad, sorrowful, gloomy and downcast tone, voice low and heavy, on the verge of tears",
    "surprise": "sudden astonishment and surprise, gasping and caught off guard",
}
INLINE_TAGS = re.compile(r"\[(?:hmm|pause:\d+ms|sigh|huff)\]", re.IGNORECASE)

def build_instruction(job):
    emotion = job.get("emotion", "neutral")
    if emotion not in EMOTION_RECIPES:
        raise ValueError(f"Unbekannte Emotion: {emotion}")
    recipe = job.get("emotion_instruction", EMOTION_RECIPES[emotion])
    parts = [recipe] if recipe else []
    override = job.get("instruct_override", "").strip()
    if override:
        parts.append(override)
    weight = job.get("steer_weight")
    if weight is not None:
        if float(weight) <= 0:
            raise ValueError("steer_weight muss positiv sein")
        parts.append(f"Use an especially strong emotional delivery intensity, level {float(weight):g}.")
    return ". ".join(p.strip().rstrip(".") for p in parts if p.strip()) + ("." if parts else "")

def build_request_payload(job):
    text = job.get("text")
    if not isinstance(text, str) or not text.strip():
        raise ValueError("text fehlt oder ist leer")
    if job.get("language", "German") != "German":
        raise ValueError("Dieser Benchmark ist auf Deutsch festgelegt")
    voice = job.get("voiceId")
    if voice not in {"vivian", "ryan", "aiden", "dylan"}:
        raise ValueError(f"Ungültige CustomVoice-Stimme: {voice!r}")
    return {
        "model": MODEL_ALIAS, "input": text, "voice": voice, "language": "German",
        "instructions": build_instruction(job), "response_format": "wav",
        "seed": int(job.get("seed", 42)), "temperature": float(job.get("temperature", 0.9)),
        "top_k": int(job.get("top_k", 50)),
        "repetition_penalty": float(job.get("repetition_penalty", 1.05)),
    }

def wav_duration_seconds(data):
    try:
        with wave.open(io.BytesIO(data), "rb") as wav:
            if wav.getnchannels() != 1 or wav.getframerate() <= 0 or wav.getnframes() <= 0:
                raise ValueError("Qwen lieferte kein gültiges Mono-WAV")
            duration, rate = wav.getnframes() / wav.getframerate(), wav.getframerate()
    except (wave.Error, EOFError) as exc:
        raise ValueError(f"Ungültige WAV-Antwort: {exc}") from exc
    if duration < 0.25:
        raise ValueError("Audioausgabe ist unerwartet kurz")
    return duration, rate

def request_audio(payload):
    req = urllib.request.Request(f"{SERVER_URL}/v1/audio/speech",
        data=json.dumps(payload, ensure_ascii=False).encode("utf-8"),
        headers={"Content-Type": "application/json"}, method="POST")
    try:
        with urllib.request.urlopen(req, timeout=3600) as response:
            data = response.read()
    except urllib.error.HTTPError as exc:
        detail = exc.read().decode("utf-8", errors="replace")
        raise RuntimeError(f"qwentts.cpp HTTP {exc.code}: {detail[:2000]}") from exc
    if not data.startswith(b"RIFF") or data[8:12] != b"WAVE":
        raise RuntimeError(f"qwentts.cpp lieferte keine WAV-Datei: {data[:300]!r}")
    return data

def apply_post_processing(source, target, job):
    rate, volume = float(job.get("rate", 1.0)), float(job.get("volume", 1.0))
    if not 0.5 <= rate <= 2.0:
        raise ValueError("rate muss zwischen 0.5 und 2.0 liegen")
    if not 0.0 < volume <= 2.0:
        raise ValueError("volume muss zwischen 0 und 2 liegen")
    filters = ([f"atempo={rate:g}"] if rate != 1.0 else []) + ([f"volume={volume:g}"] if volume != 1.0 else [])
    if filters:
        subprocess.run(["ffmpeg", "-y", "-hide_banner", "-loglevel", "error", "-i", str(source),
            "-af", ",".join(filters), "-c:a", "pcm_s16le", str(target)],
            check=True, capture_output=True, text=True)
    else:
        target.write_bytes(source.read_bytes())

def read_server_perf(path, offset):
    if not path:
        return {}
    log = Path(path)
    if not log.is_file():
        return {}
    try:
        with log.open("r", encoding="utf-8", errors="replace") as stream:
            stream.seek(offset)
            appended = stream.read()
    except OSError:
        return {}
    matches = re.findall(r"\[Perf\] TalkerDecode ([0-9.]+) ms \(([0-9]+) frames, ([0-9.]+) ms/frame\)", appended)
    if not matches:
        return {}
    total_ms, frames, per_frame = matches[-1]
    return {"talker_ms_total": float(total_ms), "talker_frames": int(frames),
            "talker_ms_per_frame": float(per_frame)}

def generate(job):
    target = Path(job["output_path"])
    target.parent.mkdir(parents=True, exist_ok=True)
    started = time.perf_counter()
    server_log = os.environ.get("QWEN_TTS_SERVER_LOG")
    log_path = Path(server_log) if server_log else None
    log_offset = log_path.stat().st_size if log_path and log_path.is_file() else 0
    audio = request_audio(build_request_payload(job))
    perf = read_server_perf(server_log, log_offset)
    raw = target.with_suffix(".raw.wav")
    raw.write_bytes(audio)
    source_duration, sample_rate = wav_duration_seconds(audio)
    apply_post_processing(raw, target, job)
    raw.unlink(missing_ok=True)
    duration, _ = wav_duration_seconds(target.read_bytes())
    elapsed = time.perf_counter() - started
    frames = max(1, round(source_duration * 12.5))
    tags = INLINE_TAGS.findall(job.get("text", ""))
    return {
        "ok": True, "duration_seconds": round(duration, 4),
        "generation_seconds": round(elapsed, 4), "wall_clock_seconds": round(elapsed, 4),
        "real_time_factor": round(elapsed / duration, 5), "sample_rate_hz": sample_rate,
        "audio_frames_12hz": perf.get("talker_frames", frames),
        "server_ms_per_frame_estimate": round(elapsed * 1000 / frames, 3),
        "talker_ms_per_frame": perf.get("talker_ms_per_frame"),
        "talker_ms_total": perf.get("talker_ms_total"),
        "talker_ms_per_frame_note": None if perf else "Keine [Perf] TalkerDecode-Zeile im Server-Log gefunden.",
        "text_characters": len(job["text"]), "used_inline_tags": tags,
        "inline_tag_handling": "literal_text_passthrough_no_upstream_parser" if tags else "none",
        "sampling": {"temperature": float(job.get("temperature", 0.9)),
            "top_k": int(job.get("top_k", 50)),
            "repetition_penalty": float(job.get("repetition_penalty", 1.05)),
            "seed": int(job.get("seed", 42))},
        "emotion": job.get("emotion", "neutral"),
        "emotion_control": "english_customvoice_instruction_recipe_fallback",
        "voice_id": job.get("voiceId"), "quantization": job.get("quantization", "Q8_0"),
        "rate": float(job.get("rate", 1.0)), "volume": float(job.get("volume", 1.0)),
        "steer_weight": job.get("steer_weight"),
        "model": "Qwen/Qwen3-TTS-12Hz-1.7B-CustomVoice",
        "engine": "Serveurperso/qwentts.cpp/GGML", "device": "CPU",
    }

def main():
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
