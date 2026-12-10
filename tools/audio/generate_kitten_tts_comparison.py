#!/usr/bin/env python3
"""Generate a reproducible Kitten TTS 2 Mini voice-comparison pack.

The Mini model exposes voice and speed controls, but no documented per-utterance
emotion conditioning. Mood-labelled samples below are therefore pacing proxies,
not claims of true emotional control.
"""
from __future__ import annotations

import csv
import hashlib
import json
import re
import shutil
import subprocess
import sys
import time
from pathlib import Path

MODEL_ID = "KittenML/kitten-tts-2-mini"
SAMPLE_RATE = 24_000
OGG_SAMPLE_RATE = 44_100
OUT = Path("artifacts/kitten-tts-2-mini")
OGG_ASSET_DIR = Path("assets/audio/samples/voices/kitten_tts_2_mini")
TEXTS = {
    "en": (
        "Welcome to GrowCrafter. Today we are checking the plants and the room together. "
        "The leaves look healthy, the soil is slightly moist, and the small fan keeps the air moving. "
        "Take your time, look closely, and choose the next step carefully. Every little decision "
        "changes how the garden develops, so let us see what happens next."
    ),
    "de": (
        "Willkommen bei GrowCrafter. Heute prüfen wir gemeinsam die Pflanzen und den Raum. "
        "Die Blätter sehen gesund aus, die Erde ist leicht feucht und der kleine Ventilator "
        "hält die Luft in Bewegung. Lass dir Zeit, schau genau hin und wähle den nächsten Schritt "
        "mit Bedacht. Jede kleine Entscheidung beeinflusst, wie sich dein Garten entwickelt."
    ),
}
VOICES = [
    {"id": "female_01_eleanor", "gender": "female", "role": "character", "en": "Eleanor", "de": "Eleanor"},
    {"id": "female_02_serena", "gender": "female", "role": "character", "en": "Serena", "de": "Serena"},
    {"id": "female_03_diana", "gender": "female", "role": "character", "en": "Diana", "de": "Diana"},
    {"id": "male_01_otis", "gender": "male", "role": "character", "en": "Otis", "de": "Otis"},
    {"id": "male_02_vincent", "gender": "male", "role": "character", "en": "Vincent", "de": "Vincent"},
    {"id": "male_03_max_jonas", "gender": "male", "role": "character", "en": "Max", "de": "Jonas"},
    {"id": "narrator_martha", "gender": "female", "role": "narrator", "en": "Martha", "de": "Martha"},
]
DELIVERIES = [
    {"id": "neutral", "label": "Neutral", "speed": 1.0},
    {"id": "calm_pacing", "label": "Calm pacing proxy", "speed": 0.90},
    {"id": "upbeat_pacing", "label": "Upbeat pacing proxy", "speed": 1.12},
]


def safe_name(value: str) -> str:
    return re.sub(r"[^a-z0-9_-]+", "_", value.lower()).strip("_")


def ogg_filename(language: str, voice_id: str, delivery_id: str) -> str:
    """Return the canonical repository filename for a generated voice sample."""
    return f"sample_voice_{safe_name(language)}_{safe_name(voice_id)}_{safe_name(delivery_id)}.ogg"


def build_ffmpeg_command(wav_path: Path, ogg_path: Path) -> list[str]:
    """Build the repository-standard mono OGG Vorbis conversion command."""
    return [
        "ffmpeg", "-hide_banner", "-loglevel", "error", "-y",
        "-i", str(wav_path), "-map_metadata", "-1", "-vn",
        "-ac", "1", "-ar", str(OGG_SAMPLE_RATE),
        "-c:a", "libvorbis", "-q:a", "5", str(ogg_path),
    ]


def convert_to_ogg(wav_path: Path, ogg_path: Path) -> None:
    """Convert a generated WAV to a non-empty OGG Vorbis file."""
    if shutil.which("ffmpeg") is None:
        raise RuntimeError("ffmpeg is required; install it before generating OGG assets")
    ogg_path.parent.mkdir(parents=True, exist_ok=True)
    subprocess.run(build_ffmpeg_command(wav_path, ogg_path), check=True)
    if not ogg_path.is_file() or ogg_path.stat().st_size == 0:
        raise RuntimeError(f"ffmpeg did not create a valid OGG file: {ogg_path}")


def write_wav(path: Path, audio) -> float:
    import numpy as np
    import soundfile as sf

    samples = np.asarray(audio, dtype=np.float32).squeeze()
    if samples.ndim != 1 or samples.size == 0:
        raise ValueError(f"Model returned empty or non-mono audio for {path}")
    if not np.isfinite(samples).all():
        raise ValueError(f"Model returned non-finite samples for {path}")
    peak = float(np.max(np.abs(samples)))
    if peak > 1.0:
        samples = samples / peak * 0.98
    sf.write(str(path), samples, SAMPLE_RATE, subtype="PCM_16")
    return samples.size / SAMPLE_RATE


def main() -> int:
    try:
        from kittenml import KittenTTS
    except ImportError as exc:
        raise SystemExit("Install dependencies first: pip install kittenml soundfile numpy") from exc

    OUT.mkdir(parents=True, exist_ok=True)
    OGG_ASSET_DIR.mkdir(parents=True, exist_ok=True)
    started = time.monotonic()
    print(f"Loading {MODEL_ID} (ONNX int8, CPU)...", flush=True)
    model = KittenTTS(MODEL_ID)
    available = model.available_voices
    rows = []
    failures = []
    for voice in VOICES:
        for language in ("en", "de"):
            voice_name = voice[language]
            available_names = {str(v).lower() for v in available.get(language, [])}
            if voice_name.lower() not in available_names:
                failures.append(f"Voice {voice_name!r} is not listed for {language}")
                continue
            text = TEXTS[language]
            for delivery in DELIVERIES:
                filename = f"{language}_{voice['id']}_{delivery['id']}.wav"
                path = OUT / filename
                ogg_name = ogg_filename(language, voice["id"], delivery["id"])
                ogg_path = OUT / ogg_name
                asset_path = OGG_ASSET_DIR / ogg_name
                print(f"Generating {filename} and converting to {ogg_name}", flush=True)
                try:
                    audio = model.generate(
                        text,
                        voice=voice_name,
                        language=language,
                        speed=delivery["speed"],
                    )
                    duration = write_wav(path, audio)
                    convert_to_ogg(path, ogg_path)
                    shutil.copy2(ogg_path, asset_path)
                    digest = hashlib.sha256(ogg_path.read_bytes()).hexdigest()
                    rows.append({
                        "file": filename,
                        "wav_file": filename,
                        "ogg_file": ogg_name,
                        "asset_path": asset_path.as_posix(),
                        "language": language,
                        "voice_id": voice["id"],
                        "voice_name": voice_name,
                        "gender": voice["gender"],
                        "role": voice["role"],
                        "delivery": delivery["id"],
                        "delivery_label": delivery["label"],
                        "speed": delivery["speed"],
                        "duration_seconds": round(duration, 3),
                        "ogg_sha256": digest,
                    })
                except Exception as exc:
                    failures.append(f"{filename}: {type(exc).__name__}: {exc}")
    with (OUT / "manifest.csv").open("w", newline="", encoding="utf-8") as handle:
        writer = csv.DictWriter(handle, fieldnames=list(rows[0]) if rows else ["file"])
        writer.writeheader()
        writer.writerows(rows)
    (OUT / "texts.json").write_text(
        json.dumps(TEXTS, ensure_ascii=False, indent=2) + "\n", encoding="utf-8"
    )
    report = [
        "# Kitten TTS 2 Mini – Hörvergleich",
        "",
        f"- Modell: {MODEL_ID}",
        "- Backend: ONNX int8 auf ubuntu-latest CPU",
        f"- Erzeugte WAV/OGG-Paare: {len(rows)} / 42",
        f"- Laufzeit: {time.monotonic() - started:.1f} Sekunden",
        "- WAV-Vergleichsformat: PCM 16-bit, mono, 24 kHz",
        "- Repository-Format: OGG Vorbis, mono, 44.1 kHz, quality 5",
        f"- Dauerhafte Hörproben: {OGG_ASSET_DIR.as_posix()}/",
        "",
        "## Wichtiger Hinweis zu Mood-Varianten",
        "",
        "Kitten TTS 2 Mini dokumentiert für generate() Voice- und Speed-Steuerung, "
        "aber keine dedizierte Emotion-/Mood-Conditioning-API. Daher sind "
        "calm_pacing und upbeat_pacing nur Tempo-Proxys. Sie belegen nicht, "
        "dass das Modell Emotionen gezielt darstellen kann. Für echte Mood-Steuerung "
        "müsste ein Modell/API mit expliziter Emotionskontrolle separat getestet werden.",
        "",
        "## Ergebnisse",
        "",
        "| Sprache | Stimme | Variante | Dauer | WAV | OGG-Asset |",
        "|---|---|---|---:|---|---|",
    ]
    for row in rows:
        report.append(
            f"| {row['language']} | {row['voice_name']} ({row['role']}) | "
            f"{row['delivery_label']} | {row['duration_seconds']:.2f} s | "
            f"{row['wav_file']} | {row['asset_path']} |"
        )
    if failures:
        report += ["", "## Fehler", ""] + [f"- {item}" for item in failures]
    (OUT / "REPORT.md").write_text("\n".join(report) + "\n", encoding="utf-8")
    print(f"Created {len(rows)} WAV/OGG pairs; {len(failures)} failures.", flush=True)
    if failures or len(rows) != len(VOICES) * 2 * len(DELIVERIES):
        return 1
    return 0


if __name__ == "__main__":
    sys.exit(main())
