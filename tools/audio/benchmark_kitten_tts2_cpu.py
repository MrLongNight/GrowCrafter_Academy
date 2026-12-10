#!/usr/bin/env python3
"""Generate German Kitten TTS 2 samples across supported Python decoders and presets."""
import json
import os
import platform
import sys
import time
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parents[2]))
import soundfile as sf
import torch
from kittenml import KittenTTS
from tools.audio.kitten_tts2_config import benchmark_settings

MODEL = "KittenML/kitten-tts-2"
VOICE, THREADS = benchmark_settings(os.environ)
DECODERS = ("default", "student_w4")
PRESETS = ("stable", "expressive")
OUT = Path("artifacts/kitten-tts2-german-comparison")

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


def write_audio_variants(audio, stem, sample_rate):
    """Write float WAV plus 24-bit and 16-bit lossless FLAC encodings."""
    wav_path = stem.with_suffix(".wav")
    flac24_path = stem.with_name(stem.name + "_24bit.flac")
    flac16_path = stem.with_name(stem.name + "_16bit.flac")
    sf.write(str(wav_path), audio, sample_rate, format="WAV", subtype="FLOAT")
    sf.write(str(flac24_path), audio, sample_rate, format="FLAC", subtype="PCM_24")
    sf.write(str(flac16_path), audio, sample_rate, format="FLAC", subtype="PCM_16")
    return {
        "wav_float32_bytes": wav_path.stat().st_size,
        "flac_24bit_bytes": flac24_path.stat().st_size,
        "flac_16bit_bytes": flac16_path.stat().st_size,
        "wav": wav_path.as_posix(),
        "flac_24bit": flac24_path.as_posix(),
        "flac_16bit": flac16_path.as_posix(),
    }


def main():
    torch.set_num_threads(THREADS)
    OUT.mkdir(parents=True, exist_ok=True)
    print(
        f"MODEL={MODEL} VOICE={VOICE} DEVICE=cpu WEIGHTS=packed(lossless) "
        f"DECODERS={','.join(DECODERS)} PRESETS={','.join(PRESETS)} THREADS={THREADS}",
        flush=True,
    )
    print(f"RUNNER={platform.platform()} CPU={platform.processor()} LOGICAL_CPUS={os.cpu_count()}", flush=True)

    reports = []
    for decoder in DECODERS:
        print(f"INITIALIZING_DECODER={decoder}", flush=True)
        started = time.perf_counter()
        model = KittenTTS(MODEL, device="cpu", decoder=decoder, weights="packed")
        load_seconds = time.perf_counter() - started
        available = list(model.available_voices)
        if VOICE not in available:
            raise RuntimeError(f"German voice {VOICE!r} is not available; available voice count={len(available)}")
        print(f"MODEL_INIT_SECONDS={load_seconds:.3f}; DECODER={decoder}; VOICE_OK={VOICE}", flush=True)

        for preset in PRESETS:
            variant_dir = OUT / f"{decoder}_{preset}"
            variant_dir.mkdir(parents=True, exist_ok=True)
            rows = []
            for index, (label, text) in enumerate(SAMPLES, 1):
                started = time.perf_counter()
                audio = model.generate(text, voice=VOICE, preset=preset, normalize=False)
                elapsed = time.perf_counter() - started
                audio_info = write_audio_variants(audio, variant_dir / f"{index:02d}_{VOICE.lower()}_{label}", model.sample_rate)
                audio_seconds = len(audio) / model.sample_rate
                row = {
                    "index": index,
                    "voice": VOICE,
                    "language": "de",
                    "sample": label,
                    "preset": preset,
                    "decoder": decoder,
                    "generation_seconds": round(elapsed, 3),
                    "audio_seconds": round(audio_seconds, 3),
                    "sample_rate": model.sample_rate,
                    "channels": 1 if getattr(audio, "ndim", 1) == 1 else int(audio.shape[0]),
                    "source_dtype": str(audio.dtype),
                    **audio_info,
                    "text": text,
                }
                rows.append(row)
                print(
                    f"[{decoder}/{preset} {index}/10] {label}: {elapsed:.3f}s; "
                    f"audio={audio_seconds:.3f}s; WAV={audio_info['wav_float32_bytes']}B",
                    flush=True,
                )

            report = {
                "model": MODEL,
                "runtime": "kittenml PyTorch CPU",
                "voice": VOICE,
                "language": "de",
                "weights": "packed (lossless ternary body; BF16 embedding)",
                "decoder": decoder,
                "preset": preset,
                "device": "cpu",
                "threads": THREADS,
                "model_init_seconds": round(load_seconds, 3),
                "generation_total_seconds": round(sum(row["generation_seconds"] for row in rows), 3),
                "audio_total_seconds": round(sum(row["audio_seconds"] for row in rows), 3),
                "samples": rows,
            }
            report_path = variant_dir / "report.json"
            report_path.write_text(json.dumps(report, indent=2, ensure_ascii=False) + "\n", encoding="utf-8")
            reports.append(report)
            print(
                f"VARIANT_TOTAL decoder={decoder} preset={preset} "
                f"generation={report['generation_total_seconds']:.3f}s "
                f"audio={report['audio_total_seconds']:.3f}s",
                flush=True,
            )
        del model

    summary = {
        "model": MODEL,
        "voice": VOICE,
        "language": "de",
        "device": "cpu",
        "weights": "packed",
        "variants": [
            {
                "decoder": item["decoder"],
                "preset": item["preset"],
                "model_init_seconds": item["model_init_seconds"],
                "generation_total_seconds": item["generation_total_seconds"],
                "audio_total_seconds": item["audio_total_seconds"],
                "samples": len(item["samples"]),
            }
            for item in reports
        ],
    }
    (OUT / "summary.json").write_text(json.dumps(summary, indent=2, ensure_ascii=False) + "\n", encoding="utf-8")
    print("GERMAN_BENCHMARK_COMPLETE", flush=True)


if __name__ == "__main__":
    main()
