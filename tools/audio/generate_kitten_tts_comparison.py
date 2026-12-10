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
import sys
import time
import wave
from pathlib import Path

MODEL_ID = "KittenML/kitten-tts-2-mini"
SAMPLE_RATE = 24_000
OUT = Path("artifacts/kitten-tts-2-mini")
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
# Same speaker identity is retained across languages wherever Mini documents it.
# Max has no listed German voice pack; Jonas is used as the German male alternative.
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
                print(f"Generating {filename}", flush=True)
                try:
                    audio = model.generate(
                        text,
                        voice=voice_name,
                        language=language,
                        speed=delivery["speed"],
                    )
                    duration = write_wav(path, audio)
                    digest = hashlib.sha256(path.read_bytes()).hexdigest()
                    rows.append({
                        "file": filename,
                        "language": language,
                        "voice_id": voice["id"],
                        "voice_name": voice_name,
                        "gender": voice["gender"],
                        "role": voice["role"],
                        "delivery": delivery["id"],
                        "delivery_label": delivery["label"],
                        "speed": delivery["speed"],
                        "duration_seconds": round(duration, 3),
                        "sha256": digest,
                    })
                except Exception as exc:  # retain other voices if one profile fails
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
        f"- Modell: `{MODEL_ID}`",
        "- Backend: ONNX int8 auf `ubuntu-latest` CPU",
        f"- Erzeugte WAV-Dateien: {len(rows)} / 42",
        f"- Laufzeit: {time.monotonic() - started:.1f} Sekunden",
        "- Audioformat: WAV PCM 16-bit, mono, 24 kHz",
        "",
        "## Wichtiger Hinweis zu Mood-Varianten",
        "",
        "Kitten TTS 2 Mini dokumentiert für `generate()` Voice- und Speed-Steuerung, "
        "aber keine dedizierte Emotion-/Mood-Conditioning-API. Daher sind "
        "`calm_pacing` und `upbeat_pacing` nur Tempo-Proxys. Sie belegen nicht, "
        "dass das Modell Emotionen gezielt darstellen kann. Für echte Mood-Steuerung "
        "müsste ein Modell/API mit expliziter Emotionskontrolle separat getestet werden.",
        "",
        "## Ergebnisse",
        "",
        "| Sprache | Stimme | Variante | Dauer | Datei |",
        "|---|---|---|---:|---|",
    ]
    for row in rows:
        report.append(
            f"| {row['language']} | {row['voice_name']} ({row['role']}) | "
            f"{row['delivery_label']} | {row['duration_seconds']:.2f} s | "
            f"`{row['file']}` |"
        )
    if failures:
        report += ["", "## Fehler", ""] + [f"- {item}" for item in failures]
    (OUT / "REPORT.md").write_text("\n".join(report) + "\n", encoding="utf-8")
    print(f"Created {len(rows)} clips; {len(failures)} failures.", flush=True)
    if failures or len(rows) != len(VOICES) * 2 * len(DELIVERIES):
        return 1
    return 0

if __name__ == "__main__":
    sys.exit(main())
