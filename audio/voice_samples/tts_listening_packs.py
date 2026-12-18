#!/usr/bin/env python3
"""Build compact, ordered listening mixes from a completed TTS benchmark."""
from __future__ import annotations

import argparse
import json
import wave
from pathlib import Path
from typing import Any

VOICE_ORDER = ("de_voice_a", "de_voice_b", "de_voice_c")
TEXT_ORDER = ("welcome", "numbers", "warning")
TEXT_LABELS = {
    "welcome": "Alltag / Begrüßung",
    "numbers": "Zahlen / Aussprache",
    "warning": "Warnung / klare Ansage",
}
EMOTION_ORDER = (
    "warning_neutral",
    "warning_friendly_encouraging",
    "warning_curious_surprised",
    "warning_concerned_serious",
    "warning_firm_angry",
    "tag_haha",
    "tag_chuckle",
    "tag_wow",
    "tag_hmm_neugierig",
    "tag_hmph",
    "tag_huh",
    "tag_ohhh",
)


def _read_pcm(path: Path) -> tuple[wave._wave_params, bytes]:
    with wave.open(str(path), "rb") as source:
        params = source.getparams()
        if params.comptype != "NONE" or params.sampwidth != 2:
            raise ValueError(f"{path}: erwartet unkomprimiertes PCM-16-WAV")
        return params, source.readframes(params.nframes)


def _write_mix(entries: list[tuple[str, Path]], destination: Path, pause_seconds: float) -> list[dict[str, Any]]:
    if not entries:
        raise ValueError(f"Keine Clips für {destination.name}")
    loaded = []
    reference_params = None
    for label, path in entries:
        params, frames = _read_pcm(path)
        signature = (params.nchannels, params.sampwidth, params.framerate, params.comptype)
        if reference_params is None:
            reference_params = signature
        elif signature != reference_params:
            raise ValueError(f"Inkompatibles WAV-Format in {path}; alle Clips müssen dieselben Kanäle und Sample-Rate haben")
        loaded.append((label, path, params, frames))
    assert reference_params is not None
    channels, sample_width, sample_rate, _ = reference_params
    pause_frames = round(pause_seconds * sample_rate)
    silence = b"\x00" * pause_frames * channels * sample_width
    index = []
    cursor = 0
    destination.parent.mkdir(parents=True, exist_ok=True)
    with wave.open(str(destination), "wb") as target:
        target.setnchannels(channels)
        target.setsampwidth(sample_width)
        target.setframerate(sample_rate)
        for position, (label, path, params, frames) in enumerate(loaded):
            target.writeframesraw(frames)
            duration = params.nframes / sample_rate
            index.append({
                "position": position + 1,
                "label": label,
                "source": path.name,
                "start_seconds": round(cursor / sample_rate, 3),
                "duration_seconds": round(duration, 3),
                "end_seconds": round((cursor / sample_rate) + duration, 3),
            })
            cursor += params.nframes
            if position < len(loaded) - 1:
                target.writeframesraw(silence)
                cursor += pause_frames
    return index


def build_packs(run_manifest: Path, jobs_manifest: Path, output_dir: Path, pause_seconds: float = 1.2) -> dict[str, Any]:
    if not 0 <= pause_seconds <= 10:
        raise ValueError("pause_seconds muss zwischen 0 und 10 liegen")
    run_data = json.loads(run_manifest.read_text(encoding="utf-8"))
    job_data = json.loads(jobs_manifest.read_text(encoding="utf-8"))
    results = {item["id"]: item for item in run_data.get("jobs", [])}
    jobs = {item["id"]: item for item in job_data.get("jobs", [])}
    if run_data.get("failed_jobs", 0):
        raise ValueError("Hörpakete werden nur bei vollständig fehlerfreiem Benchmark erstellt")
    if set(results) != set(jobs):
        raise ValueError("Run-Manifest und Job-Matrix enthalten unterschiedliche Job-IDs")
    paths: dict[str, Path] = {}
    for job_id, result in results.items():
        if result.get("status") not in {"generated", "cached"}:
            raise ValueError(f"{job_id}: kein fertiger Audio-Clip (Status: {result.get('status')})")
        path = Path(result.get("output", ""))
        if not path.is_file() or path.stat().st_size == 0:
            raise ValueError(f"{job_id}: Audiodatei fehlt oder ist leer: {path}")
        paths[job_id] = path

    voice_entries = []
    for text_key in TEXT_ORDER:
        for voice in VOICE_ORDER:
            job_id = f"{voice}_{text_key}_neutral"
            voice_entries.append((f"{TEXT_LABELS[text_key]} – {voice.replace('_', ' ').upper()}", paths[job_id]))

    expression_entries = []
    for suffix in EMOTION_ORDER:
        job_id = f"de_voice_a_{suffix}"
        label = "Neutraler Vergleich" if suffix == "warning_neutral" else suffix.replace("_", " ")
        expression_entries.append((label, paths[job_id]))

    output_dir.mkdir(parents=True, exist_ok=True)
    packs = [
        {
            "id": "voice_comparison",
            "title": "Stimmenvergleich – 3 Stimmen, 3 identische Texte",
            "file": "01_stimmenvergleich.wav",
            "clips": _write_mix(voice_entries, output_dir / "01_stimmenvergleich.wav", pause_seconds),
        },
        {
            "id": "expressions",
            "title": "Emotionen & Vokaltags – eine Stimme, gleicher Warnkontext",
            "file": "02_emotionen_und_vokaltags.wav",
            "clips": _write_mix(expression_entries, output_dir / "02_emotionen_und_vokaltags.wav", pause_seconds),
        },
    ]
    index = {
        "schema_version": 1,
        "pause_seconds": pause_seconds,
        "source_clip_count": len(paths),
        "listening_file_count": len(packs),
        "packs": packs,
    }
    (output_dir / "listening_packs.json").write_text(
        json.dumps(index, ensure_ascii=False, indent=2) + "\n", encoding="utf-8"
    )
    return index


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--run-manifest", required=True)
    parser.add_argument("--jobs-manifest", required=True)
    parser.add_argument("--output-dir", default="tts-output/listening-packs")
    parser.add_argument("--pause-seconds", type=float, default=1.2)
    args = parser.parse_args()
    index = build_packs(Path(args.run_manifest), Path(args.jobs_manifest), Path(args.output_dir), args.pause_seconds)
    print(f"Erstellt: {index['listening_file_count']} Hördateien aus {index['source_clip_count']} Einzelclips.")
    for pack in index["packs"]:
        print(f"- {pack['file']}: {len(pack['clips'])} Abschnitte")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
