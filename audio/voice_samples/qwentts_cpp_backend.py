#!/usr/bin/env python3
"""Persistent JSONL adapter for qwentts.cpp CPU-only HTTP inference."""
from __future__ import annotations
import io, json, os, subprocess, sys, time, urllib.error, urllib.request, wave
from pathlib import Path
sys.path.insert(0, str(Path(__file__).resolve().parent))
from qwen3_tts_backend import build_instruction

SERVER_URL=os.environ.get("QWEN_TTS_SERVER_URL","http://127.0.0.1:8080").rstrip("/")
MODEL_ALIAS="growcrafter-qwen3-tts-1.7b-voicedesign-q4"

def build_request_payload(job):
    text=job.get("text")
    if not isinstance(text,str) or not text.strip(): raise ValueError("text fehlt oder ist leer")
    if job.get("language","German")!="German": raise ValueError("Dieser Benchmark ist auf Deutsch festgelegt")
    payload={"model":MODEL_ALIAS,"input":text,"language":"German","instructions":build_instruction(job),
             "response_format":"wav","seed":int(job.get("seed",42))}
    if "max_new_tokens" in job: payload["max_new_tokens"]=int(job["max_new_tokens"])
    return payload

def wav_duration_seconds(data):
    try:
        with wave.open(io.BytesIO(data),"rb") as wav:
            if wav.getnchannels()!=1 or wav.getframerate()<=0 or wav.getnframes()<=0:
                raise ValueError("Qwen lieferte kein gültiges Mono-WAV")
            duration=wav.getnframes()/wav.getframerate()
            rate=wav.getframerate()
    except (wave.Error,EOFError) as exc: raise ValueError(f"Ungültige WAV-Antwort: {exc}") from exc
    if duration<0.25: raise ValueError("Audioausgabe ist unerwartet kurz")
    return duration,rate

def request_audio(payload):
    req=urllib.request.Request(f"{SERVER_URL}/v1/audio/speech",
        data=json.dumps(payload,ensure_ascii=False).encode("utf-8"),
        headers={"Content-Type":"application/json"},method="POST")
    try:
        with urllib.request.urlopen(req,timeout=3600) as response: data=response.read()
    except urllib.error.HTTPError as exc:
        detail=exc.read().decode("utf-8",errors="replace")
        raise RuntimeError(f"qwentts.cpp HTTP {exc.code}: {detail[:2000]}") from exc
    if not data.startswith(b"RIFF") or data[8:12]!=b"WAVE":
        raise RuntimeError(f"qwentts.cpp lieferte keine WAV-Datei: {data[:300]!r}")
    return data

def generate(job):
    target=Path(job["output_path"]); target.parent.mkdir(parents=True,exist_ok=True)
    started=time.perf_counter()
    audio=request_audio(build_request_payload(job))
    duration,rate=wav_duration_seconds(audio)
    elapsed=time.perf_counter()-started
    if job["output_format"]=="wav": target.write_bytes(audio)
    else:
        codec={"mp3":"libmp3lame","ogg":"libvorbis","flac":"flac"}.get(job["output_format"])
        if not codec: raise ValueError(f"Nicht unterstütztes Ausgabeformat: {job['output_format']}")
        temp=target.with_suffix(".backend.wav"); temp.write_bytes(audio)
        try:
            subprocess.run(["ffmpeg","-y","-hide_banner","-loglevel","error","-i",str(temp),
                "-codec:a",codec,"-map_metadata","-1",str(target)],check=True,capture_output=True,text=True)
        finally: temp.unlink(missing_ok=True)
    if not target.is_file() or target.stat().st_size<16: raise RuntimeError("Keine gültige Audiodatei geschrieben")
    return {"ok":True,"duration_seconds":round(duration,3),"generation_seconds":round(elapsed,3),
        "real_time_factor":round(elapsed/duration,3),"sample_rate_hz":rate,
        "voice_id":job.get("voiceId"),"emotion":job.get("emotion"),
        "model":"Qwen/Qwen3-TTS-12Hz-1.7B-VoiceDesign","engine":"qwentts.cpp/GGML",
        "quantization":"Q4_K_M","device":"CPU"}

def main():
    for line in sys.stdin:
        if not line.strip(): continue
        try: result=generate(json.loads(line))
        except Exception as exc: result={"ok":False,"error":f"{type(exc).__name__}: {exc}"}
        print(json.dumps(result,ensure_ascii=False),flush=True)
    return 0

if __name__=="__main__": raise SystemExit(main())
