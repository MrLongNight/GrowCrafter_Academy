#!/usr/bin/env python3
"""German Kitten TTS 2 native CPU decoder/emotion comparison."""
import json
import os
import platform
import sys
import time
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parents[2]))
import soundfile as sf
from kitten_tts_cpp import KittenTTS
from tools.audio.kitten_tts2_config import benchmark_settings

MODEL = "KittenML/kitten-tts-2"
VOICE, THREADS, DECODER, PRESET = benchmark_settings(os.environ)
VARIANT = f"{DECODER}_{PRESET}"
OUT = Path("artifacts/kitten-tts2-german-comparison") / VARIANT

# Same text set for every decoder/preset combination; deliberately distinct
# speech acts make emotional differences easier to hear and compare.
SAMPLES = [
    ("01_neutral", "Willkommen zurück. Die Anlage ist bereit. Ich zeige dir jetzt die wichtigsten Funktionen."),
    ("02_joyful", "[joyful] Das hat tatsächlich geklappt! Alles funktioniert, und wir können endlich loslegen! <laugh>"),
    ("03_excited", "[excited] Unglaublich! Schau dir dieses Ergebnis an! Genau darauf haben wir gewartet!"),
    ("04_sad", "[sad] Das ist wirklich schade. Trotz aller Mühe haben wir dieses Mal unser Ziel nicht erreicht. <sigh>"),
    ("05_angry", "[angry] Jetzt reicht es! Hör endlich auf, alle Warnungen zu ignorieren!"),
    ("06_contemplative", "[contemplative] Vielleicht sollten wir erst die Ursache verstehen, bevor wir etwas verändern."),
    ("07_tender", "[tender] Keine Sorge. Wir nehmen uns Zeit und gehen alles Schritt für Schritt gemeinsam durch."),
    ("08_nervous", "[nervous] Ähm ... bist du sicher, dass wir das wirklich schon starten sollten?"),
    ("09_stern", "[stern] Stopp. Bevor du weitermachst, prüfe alle Einstellungen und bestätige jeden einzelnen Schritt."),
    ("10_surprised", "[surprised] Was? Das ist ja völlig unerwartet! Damit hätte ich wirklich nicht gerechnet! <gasp>"),
]


def main():
    OUT.mkdir(parents=True, exist_ok=True)
    print(
        f"MODEL={MODEL} VOICE={VOICE} DECODER={DECODER} PRESET={PRESET} "
        f"THREADS={THREADS} CACHE_HIT={os.environ.get('KITTEN_CACHE_HIT', 'unknown')}",
        flush=True,
    )
    print(f"RUNNER={platform.platform()} CPU={platform.processor()} LOGICAL_CPUS={os.cpu_count()}", flush=True)

    started = time.perf_counter()
    model = KittenTTS(
        MODEL,
        decoder=DECODER,
        threads=THREADS,
        hf_token=os.environ.get("HF_TOKEN") or None,
    )
    model_load_seconds = time.perf_counter() - started
    print(f"MODEL_INIT_SECONDS={model_load_seconds:.3f}", flush=True)

    rows = []
    for index, (label, text) in enumerate(SAMPLES, 1):
        path = OUT / f"{index:02d}_{VOICE.lower()}_{label}.wav"
        sample_started = time.perf_counter()
        model.generate_to_file(text, str(path), voice=VOICE, preset=PRESET)
        elapsed = time.perf_counter() - sample_started
        if not path.is_file() or path.stat().st_size == 0:
            raise RuntimeError(f"Missing/empty output: {path}")

        info = sf.info(str(path))
        row = {
            "index": index,
            "voice": VOICE,
            "sample": label,
            "preset": PRESET,
            "decoder": DECODER,
            "threads": THREADS,
            "generation_seconds": round(elapsed, 3),
            "audio_seconds": round(info.duration, 3),
            "sample_rate": info.samplerate,
            "channels": info.channels,
            "subtype": info.subtype,
            "bytes": path.stat().st_size,
            "file": path.as_posix(),
            "text": text,
            "engine_report": getattr(model, "last_report", None),
        }
        rows.append(row)
        print(
            f"[{index}/10] {label}: {elapsed:.3f}s; audio={info.duration:.3f}s; "
            f"{info.subtype}/{info.samplerate}Hz -> {path}",
            flush=True,
        )
        if row["engine_report"]:
            print(f"ENGINE_REPORT={row['engine_report']}", flush=True)

    report = {
        "model": MODEL,
        "runtime": "kitten_tts_cpp native CPU / GGML",
        "voice": VOICE,
        "language": "de",
        "decoder": DECODER,
        "preset": PRESET,
        "threads": THREADS,
        "cache_hit": os.environ.get("KITTEN_CACHE_HIT", "unknown"),
        "runner": {
            "platform": platform.platform(),
            "processor": platform.processor(),
            "logical_cpus": os.cpu_count(),
        },
        "model_init_seconds": round(model_load_seconds, 3),
        "model_init_includes_download_if_cache_miss": True,
        "generation_total_seconds": round(sum(row["generation_seconds"] for row in rows), 3),
        "audio_total_seconds": round(sum(row["audio_seconds"] for row in rows), 3),
        "total_bytes": sum(row["bytes"] for row in rows),
        "samples": rows,
    }
    (OUT / "report.json").write_text(json.dumps(report, indent=2, ensure_ascii=False) + "\n", encoding="utf-8")
    print(
        f"TOTAL_GENERATION_SECONDS={report['generation_total_seconds']:.3f}; "
        f"AUDIO_SECONDS={report['audio_total_seconds']:.3f}; SAMPLES={len(rows)}",
        flush=True,
    )


if __name__ == "__main__":
    main()
