#!/usr/bin/env python3
"""Split quantization batches, merge manifests, and create the fixed-order composite."""
from __future__ import annotations
import argparse, json, wave
from pathlib import Path

COMPOSITE_IDS = [
    "a3_neutral", "a3_joy", "a3_anger", "a3_fear", "a3_sadness", "a3_surprise",
    "a4_anger_strong", "a4_anger_very_strong", "a4_anger_multidimensional",
    "a8b_hmm", "a8c_pause", "a8d_sigh", "a8e_huff", "a8f_ae_hm",
]

def definitions_job_is_bf16(jobs, job_id):
    return any(job["id"] == job_id and job.get("quantization") == "BF16" for job in jobs)

def read_json(path):
    return json.loads(Path(path).read_text(encoding="utf-8"))

def split_manifest(source, quantization, destination, include_reference=False):
    data = read_json(source)
    if quantization == "BF16" and not include_reference:
        raise ValueError("BF16 ist die native, optionale Referenz ohne Quantisierungsflag und nur mit include_reference=True erlaubt")
    jobs = [job for job in data["jobs"] if job["quantization"] == quantization]
    if not jobs:
        raise ValueError(f"Keine Jobs für Quantisierung {quantization}")
    Path(destination).write_text(json.dumps({"schema_version": 1, "jobs": jobs},
        ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
    return len(jobs)

def _read_wav(path):
    with wave.open(str(path), "rb") as wav:
        if wav.getcomptype() != "NONE" or wav.getsampwidth() != 2:
            raise ValueError(f"{path}: erwartet PCM-16 WAV")
        return wav.getparams(), wav.readframes(wav.getnframes())

def build_composite(results, output_dir):
    by_id = {item["id"]: item for item in results}
    missing = [key for key in COMPOSITE_IDS if key not in by_id]
    if missing:
        raise ValueError("Composite-Quellen fehlen: " + ", ".join(missing))
    output_dir = Path(output_dir)
    output_dir.mkdir(parents=True, exist_ok=True)
    loaded, signature = [], None
    for key in COMPOSITE_IDS:
        item = by_id[key]
        if item.get("status") not in {"generated", "cached"}:
            raise ValueError(f"{key}: nicht erfolgreich")
        path = Path(item["output"])
        params, frames = _read_wav(path)
        current = (params.nchannels, params.sampwidth, params.framerate)
        if signature is None:
            signature = current
        elif signature != current:
            raise ValueError(f"{key}: WAV-Format inkompatibel")
        loaded.append((key, path, params, frames))
    channels, width, rate = signature
    pause_frames = round(0.3 * rate)
    silence = b"\0" * pause_frames * channels * width
    manifest = {"schema_version": 1, "voice": "vivian", "pause_seconds": 0.3,
                "sample_rate_hz": rate, "channels": channels,
                "file": "vivian_all_variants.wav", "composite_order": [],
                "silence_intervals": []}
    target = output_dir / manifest["file"]
    cursor = 0
    with wave.open(str(target), "wb") as mixed:
        mixed.setnchannels(channels)
        mixed.setsampwidth(width)
        mixed.setframerate(rate)
        for index, (key, path, params, frames) in enumerate(loaded):
            duration = params.nframes / rate
            mixed.writeframesraw(frames)
            manifest["composite_order"].append({
                "position": index + 1, "clip_id": key, "source": str(path),
                "start_seconds": round(cursor / rate, 4), "duration_seconds": round(duration, 4),
                "parameters": by_id[key].get("parameters", {}),
            })
            cursor += params.nframes
            if index < len(loaded) - 1:
                silence_start = cursor / rate
                mixed.writeframesraw(silence)
                manifest["silence_intervals"].append({
                    "after_clip_id": key, "start_seconds": round(silence_start, 4),
                    "duration_seconds": 0.3,
                })
                cursor += pause_frames
    manifest["total_duration_seconds"] = round(cursor / rate, 4)
    (output_dir / "manifest_composite.json").write_text(
        json.dumps(manifest, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
    return manifest

def finalize(manifest_path, run_dirs, output_dir, include_reference=False, inline_tag_probe_path=None):
    source = read_json(manifest_path)
    merged = []
    for directory in run_dirs:
        merged.extend(read_json(Path(directory) / "run_manifest.json").get("jobs", []))
    expected = [job for job in source["jobs"]
                if job["quantization"] != "BF16" or include_reference]
    unexpected_reference = [item["id"] for item in merged
                            if definitions_job_is_bf16(source["jobs"], item["id"])
                            and not include_reference]
    if unexpected_reference:
        raise ValueError("BF16-Ergebnisse vorhanden, obwohl include_reference=False: "
                         + ", ".join(unexpected_reference))
    ids = {item["id"] for item in merged}
    if len(ids) != len(merged):
        raise ValueError("Doppelte Job-IDs in den Run-Manifests")
    missing = [job["id"] for job in expected if job["id"] not in ids]
    if missing:
        raise ValueError("Benchmark unvollständig; fehlende Jobs: " + ", ".join(missing))
    failed = [item for item in merged if item.get("status") == "failed"]
    if failed:
        raise ValueError(f"{len(failed)} Jobs fehlgeschlagen; kein Composite erzeugt")
    definitions = {job["id"]: job for job in source["jobs"]}
    for item in merged:
        job = definitions[item["id"]]
        item["runner_wall_seconds"] = item.get("wall_seconds")
        item["wall_clock_seconds"] = item.get("backend_metrics", {}).get(
            "wall_clock_seconds", item.get("wall_seconds"))
        item["parameters"] = {key: job[key] for key in (
            "axis", "voiceId", "emotion", "temperature", "top_k", "repetition_penalty",
            "seed", "rate", "volume", "steer_weight", "instruct_override", "inline_tags",
            "quantization") if key in job}
        item["text_characters"] = len(job["text"])
        item["used_inline_tags"] = job.get("inline_tags", [])
        item["production_estimates_minutes"] = {
            str(n): round(item.get("real_time_factor", 0) * item.get("duration_seconds", 0) * n / 60, 2)
            for n in (50, 100, 250, 500)}
    merged.sort(key=lambda item: next(i for i, job in enumerate(source["jobs"]) if job["id"] == item["id"]))
    total_audio = sum(item.get("duration_seconds", 0) for item in merged)
    total_generation = sum(item.get("generation_seconds", 0) for item in merged)
    weighted_rtf = total_generation / total_audio if total_audio else None
    average_duration = total_audio / len(merged) if merged else 0
    summary = {
        "schema_version": 1, "model": source["model"], "language": "German",
        "total_jobs": len(expected), "completed_jobs": len(merged), "failed_jobs": 0,
        "total_audio_seconds": round(total_audio, 3),
        "total_generation_wall_seconds": round(total_generation, 3),
        "weighted_rtf": round(weighted_rtf, 5) if weighted_rtf is not None else None,
        "production_estimate_formula": "production_seconds ~= weighted_RTF * average_audio_duration_seconds * N_clips",
        "production_estimates_minutes": {
            str(n): round((weighted_rtf or 0) * average_duration * n / 60, 2)
            for n in (50, 100, 250, 500)},
        "inline_tag_probe": {
            "specification": source["inline_tag_probe"],
            "actual_probe": read_json(inline_tag_probe_path) if inline_tag_probe_path else None,
        },
        "emotion_control_note": source["emotion_control_note"], "jobs": merged}
    output_dir = Path(output_dir)
    output_dir.mkdir(parents=True, exist_ok=True)
    (output_dir / "manifest.json").write_text(json.dumps(summary, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
    composite = build_composite(merged, output_dir / "composite")
    (output_dir / "manifest_composite.json").write_text(
        json.dumps(composite, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
    rows = ["| Achse | Variante | Stimme | Quantisierung | RTF | Audio (s) | Wall-Clock (s) | Talker-ms/Frame | Zeichen | Temp. | top_k | Rep.-Penalty | Seed | Inline-Tags |",
            "|---|---|---|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---|"]
    for item in merged:
        job = definitions[item["id"]]
        ms = item.get("talker_ms_per_frame")
        sampling = item.get("sampling", {})
        rows.append(f"| {job['axis']} | {job['id']} | {job.get('voiceId', '—')} | "
                    f"{job.get('quantization', '—')} | {item.get('real_time_factor', '—')} | "
                    f"{item.get('duration_seconds', '—')} | {item.get('wall_clock_seconds', '—')} | "
                    f"{ms if ms is not None else '—'} | {item.get('text_characters', '—')} | "
                    f"{sampling.get('temperature', job.get('temperature', '—'))} | "
                    f"{sampling.get('top_k', job.get('top_k', '—'))} | "
                    f"{sampling.get('repetition_penalty', job.get('repetition_penalty', '—'))} | "
                    f"{sampling.get('seed', job.get('seed', '—'))} | "
                    f"{', '.join(item.get('used_inline_tags', [])) or '—'} |")
    estimate_rows = ["| N Clips | Geschätzte Produktionszeit (Min.) |", "|---:|---:|"]
    for count, minutes in summary["production_estimates_minutes"].items():
        estimate_rows.append(f"| {count} | {minutes} |")
    probe = summary["inline_tag_probe"]["actual_probe"]
    probe_note = ("Noch kein echter Inline-Tag-Probe-Lauf ausgeführt." if probe is None else
                  f"Probe: {probe.get('status', 'unknown')}; Audiodauer: "
                  f"{probe.get('duration_seconds', '—')} s; Parser: "
                  f"{probe.get('parser_support', 'unknown')}. Hördatei: "
                  f"{probe.get('audio_file', '—')}.")
    (output_dir / "README.md").write_text(
        "# Qwen3-TTS CustomVoice Benchmark Results\n\n" +
        f"Weighted RTF: {summary['weighted_rtf']}; clips: {len(merged)}; audio: {total_audio:.3f}s.\n\n" +
        "## Einzelclip-Ergebnisse\n\n" + "\n".join(rows) + "\n\n" +
        "## Produktions-Hochrechnung\n\n" +
        "Formel: weighted_RTF × durchschnittliche Audiodauer × N Clips.\n\n" +
        "\n".join(estimate_rows) + "\n\n" +
        "## Inline-Tag-Probe\n\n" + probe_note + "\n", encoding="utf-8")
    return summary

def main():
    parser = argparse.ArgumentParser(description=__doc__)
    sub = parser.add_subparsers(dest="command", required=True)
    split = sub.add_parser("split")
    split.add_argument("--source", required=True)
    split.add_argument("--quantization", required=True)
    split.add_argument("--destination", required=True)
    split.add_argument("--include-reference", action="store_true")
    finish = sub.add_parser("finalize")
    finish.add_argument("--manifest", required=True)
    finish.add_argument("--run-dir", action="append", required=True)
    finish.add_argument("--output-dir", required=True)
    finish.add_argument("--include-reference", action="store_true")
    finish.add_argument("--inline-tag-probe", help="JSON-Ergebnis des echten [hmm]-Probe-Laufs")
    args = parser.parse_args()
    if args.command == "split":
        print(f"Prepared {split_manifest(args.source, args.quantization, args.destination, args.include_reference)} jobs")
    else:
        result = finalize(args.manifest, args.run_dir, args.output_dir, args.include_reference,
                          args.inline_tag_probe)
        print(f"Finalized {result['completed_jobs']} jobs; weighted RTF={result['weighted_rtf']}")
    return 0

if __name__ == "__main__":
    raise SystemExit(main())
