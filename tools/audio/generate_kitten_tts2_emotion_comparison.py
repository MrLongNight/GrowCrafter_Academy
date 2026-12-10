#!/usr/bin/env python3
"""Generate English Kitten TTS 2 emotion audition samples at default speed."""
from __future__ import annotations

import csv
import hashlib
import json
import shutil
import subprocess
import sys
import time
from pathlib import Path

MODEL_ID = "KittenML/kitten-tts-2"
MODEL_WEIGHTS = "emb4"
MODEL_DECODER = "default"
PRESET = "expressive"
# Bella/Bruno are legacy baseline voices; Maeve/Marcus are exclusive Kitten TTS 2 voices.
VOICES = ("Bella", "Bruno", "Maeve", "Marcus")
VOICE_LABELS = {
    "Bella": "legacy female baseline",
    "Bruno": "legacy male baseline",
    "Maeve": "additional female cozy storyteller",
    "Marcus": "additional male smooth radio-DJ voice",
}
OUT = Path("artifacts/kitten-tts-2-emotion-comparison")
ASSET_DIR = Path("assets/audio/samples/voices/kitten_tts_2_emotion_comparison")

BASE_TEXT = (
    "I was not expecting this today. The garden looks completely different, "
    "and I think we have discovered something important. Let me show you "
    "what happened, and then we can decide what to do next."
)

EMOTIONS = (
    ("mundane", "[mundane]"),
    ("joyful", "[joyful]"),
    ("excited", "[excited]"),
    ("sad", "[sad]"),
    ("angry", "[angry]"),
    ("contemplative", "[contemplative]"),
    ("tender", "[tender]"),
    ("nervous", "[nervous]"),
    ("stern", "[stern]"),
    ("surprised", "[surprised]"),
)

EMPHASIS = ("I told you (((never))) to open that door.",)

VOCAL_EVENTS = (
    ("joyful_laugh", "[joyful] I cannot believe it <laugh> this is fantastic!"),
    ("surprised_gasp", "[surprised] Wait, what is that over there? <gasp>"),
    ("tender_sigh", "[tender] It has been a long day. <sigh> We can rest now."),
    ("stern_scoff", "[stern] You really thought that would work? <scoff>"),
)


def filename(voice: str, variant: str) -> str:
    return f"sample_voice_en_{voice.lower()}_{variant}.ogg"


def ffmpeg_command(wav_path: Path, ogg_path: Path) -> list[str]:
    return [
        "ffmpeg", "-hide_banner", "-loglevel", "error", "-y",
        "-i", str(wav_path), "-map_metadata", "-1", "-vn",
        "-ac", "1", "-ar", "44100", "-c:a", "libvorbis", "-q:a", "5",
        str(ogg_path),
    ]


def convert_to_ogg(wav_path: Path, ogg_path: Path) -> None:
    if shutil.which("ffmpeg") is None:
        raise RuntimeError("ffmpeg is required to create repository OGG audition files")
    ogg_path.parent.mkdir(parents=True, exist_ok=True)
    subprocess.run(ffmpeg_command(wav_path, ogg_path), check=True)
    if not ogg_path.is_file() or ogg_path.stat().st_size == 0:
        raise RuntimeError(f"Missing or empty OGG output: {ogg_path}")


def main() -> int:
    try:
        import numpy as np
        import soundfile as sf
        from kittenml import KittenTTS
    except ImportError as exc:
        raise SystemExit("Install dependencies: pip install kittenml soundfile numpy") from exc

    OUT.mkdir(parents=True, exist_ok=True)
    ASSET_DIR.mkdir(parents=True, exist_ok=True)
    started = time.monotonic()
    print(
        f"Loading {MODEL_ID} weights={MODEL_WEIGHTS} decoder={MODEL_DECODER}; "
        f"preset={PRESET}; default speed",
        flush=True,
    )
    model = KittenTTS(MODEL_ID, weights=MODEL_WEIGHTS, decoder=MODEL_DECODER)
    sample_rate = int(model.sample_rate)
    jobs = [
        (voice, variant, f"{emotion_tag} {BASE_TEXT}")
        for voice in VOICES
        for variant, emotion_tag in EMOTIONS
    ]
    jobs.extend(
        (voice, variant, text)
        for voice in VOICES
        for variant, text in VOCAL_EVENTS
    )
    jobs.extend(
        (voice, "emphasis", text)
        for voice in VOICES
        for text in EMPHASIS
    )

    rows = []
    failures = []
    for index, (voice, variant, text) in enumerate(jobs, start=1):
        name = filename(voice, variant)
        wav_path = OUT / name.replace(".ogg", ".wav")
        ogg_path = OUT / name
        asset_path = ASSET_DIR / name
        print(f"[{index}/{len(jobs)}] {voice}: {variant}", flush=True)
        try:
            # No speed argument is passed: model default/standard speaking speed.
            audio = model.generate(text, voice=voice, preset=PRESET)
            samples = np.asarray(audio, dtype=np.float32).squeeze()
            if samples.ndim != 1 or samples.size == 0:
                raise ValueError("Model returned empty or non-mono audio")
            if not np.isfinite(samples).all():
                raise ValueError("Model returned non-finite audio samples")
            peak = float(np.max(np.abs(samples)))
            if peak > 1.0:
                samples = samples / peak * 0.98
            sf.write(str(wav_path), samples, sample_rate, subtype="PCM_16")
            convert_to_ogg(wav_path, ogg_path)
            shutil.copy2(ogg_path, asset_path)
            rows.append({
                "voice": voice,
                "variant": variant,
                "model": MODEL_ID,
                "weights": MODEL_WEIGHTS,
                "decoder": MODEL_DECODER,
                "preset": PRESET,
                "speed": "default (not overridden)",
                "duration_seconds": round(samples.size / sample_rate, 3),
                "wav_file": wav_path.name,
                "ogg_file": name,
                "asset_path": asset_path.as_posix(),
                "ogg_sha256": hashlib.sha256(ogg_path.read_bytes()).hexdigest(),
                "text_with_controls": text,
            })
        except Exception as exc:
            failures.append(f"{name}: {type(exc).__name__}: {exc}")

    manifest_path = OUT / "manifest.csv"
    fields = list(rows[0]) if rows else ["voice", "variant"]
    with manifest_path.open("w", newline="", encoding="utf-8") as handle:
        writer = csv.DictWriter(handle, fieldnames=fields)
        writer.writeheader()
        writer.writerows(rows)

    report = [
        "# Kitten TTS 2 – English emotion audition",
        "",
        f"- Model: {MODEL_ID} (1.7B parameters)",
        f"- Weights: {MODEL_WEIGHTS} (469 MB language-model weights)",
        f"- Decoder: {MODEL_DECODER} (quality decoder)",
        f"- Expression preset: {PRESET}",
        "- Speed: model default / standard; no speed override or speed variants",
        "- Voices: Bella (legacy female baseline), Bruno (legacy male baseline), "
        "Maeve (additional female cozy storyteller), Marcus (additional male smooth radio-DJ voice)",
        f"- Generated: {len(rows)} / {len(jobs)} samples",
        f"- Runtime: {time.monotonic() - started:.1f} seconds",
        f"- Audio: mono, {sample_rate} Hz WAV; OGG Vorbis mono, 44.1 kHz, q5",
        f"- Temporary repository auditions: {ASSET_DIR.as_posix()}/",
        "",
        "## Emotion controls",
        "",
        "Each voice uses the same English sentence with one leading emotion tag: "
        + ", ".join(f"`[{name}]`" for name, _ in EMOTIONS) + ".",
        "The `mundane` tag is the neutral-style reference. Other tags: joyful, excited, "
        "sad, angry, contemplative, tender, nervous, stern and surprised.",
        "",
        "## Vocal events",
        "",
        "Each voice also has laugh, gasp, sigh and scoff examples using documented inline event tags.",
        "",
        "## Emphasis",
        "",
        "Each voice has one emphasis sample using the documented triple-parenthesis markup.",
        "",
        "## Important",
        "",
        "Emotion steering is beta: tags guide delivery but do not guarantee a fixed "
        "performance. Effects vary by voice and sentence. Samples are for audition only "
        "and must not be added to runtime assets without approval. The OGG repository "
        "copies are temporary and should be removed after the listening comparison.",
        "",
        "## Results",
        "",
        "| Voice | Profile | Variant | Duration | OGG asset |",
        "|---|---|---|---:|---|",
    ]
    for row in rows:
        report.append(
            f"| {row['voice']} | {VOICE_LABELS[row['voice']]} | {row['variant']} | "
            f"{row['duration_seconds']:.2f} s | {row['asset_path']} |"
        )
    if failures:
        report.extend(["", "## Failures", ""] + [f"- {failure}" for failure in failures])
    (OUT / "REPORT.md").write_text("\n".join(report) + "\n", encoding="utf-8")
    (OUT / "texts.json").write_text(
        json.dumps(
            {"base_text": BASE_TEXT, "emotions": dict(EMOTIONS),
             "vocal_events": dict(VOCAL_EVENTS), "emphasis": list(EMPHASIS)},
            indent=2,
        ) + "\n",
        encoding="utf-8",
    )
    print(f"Generated {len(rows)}/{len(jobs)} samples; {len(failures)} failures.", flush=True)
    return 0 if not failures and len(rows) == len(jobs) else 1


if __name__ == "__main__":
    sys.exit(main())
