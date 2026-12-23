#!/usr/bin/env python3
"""Resumable TTS batch runner with one-shot and lazy persistent JSONL backends."""
from __future__ import annotations
import argparse, hashlib, json, os, re, shutil, subprocess, sys, time, select, wave
from pathlib import Path
from typing import Any

SCHEMA_VERSION = 1
FORMATS = {"wav", "mp3", "ogg", "flac"}
REQUIRED = {"id", "voiceId", "text", "emotion", "output_format"}

def canonical_json(value: Any) -> str:
    return json.dumps(value, ensure_ascii=False, sort_keys=True, separators=(",", ":"))

def job_key(job: dict[str, Any]) -> str:
    stable = {key: value for key, value in job.items() if key not in {"id", "output_path"}}
    reference = job.get("voiceReference")
    if isinstance(reference, str) and Path(reference).is_file():
        stable["voiceReference_sha256"] = sha256_file(Path(reference))
    stable["schema_version"] = SCHEMA_VERSION
    return hashlib.sha256(canonical_json(stable).encode("utf-8")).hexdigest()

def sha256_file(path: Path) -> str:
    digest = hashlib.sha256()
    with path.open("rb") as stream:
        for chunk in iter(lambda: stream.read(1024 * 1024), b""):
            digest.update(chunk)
    return digest.hexdigest()

def validate_audio(path: Path, output_format: str) -> None:
    """Reject truncated, mislabeled, or obviously corrupt cached/generated audio."""
    if not path.is_file() or path.stat().st_size < 16:
        raise ValueError("Audiodatei fehlt oder ist zu klein")
    with path.open("rb") as stream:
        header = stream.read(12)
    if output_format == "wav":
        try:
            with wave.open(str(path), "rb") as audio:
                if audio.getnchannels() < 1 or audio.getframerate() < 1 or audio.getnframes() < 1:
                    raise ValueError("WAV enthält keine gültigen Audiodaten")
                channels, sample_width, frames = audio.getnchannels(), audio.getsampwidth(), audio.getnframes()
                expected_bytes = channels * sample_width * frames
                actual_bytes = 0
                while actual_bytes < expected_bytes:
                    chunk = audio.readframes(min(frames, 65536))
                    if not chunk:
                        break
                    actual_bytes += len(chunk)
                if actual_bytes != expected_bytes:
                    raise ValueError(f"WAV ist abgeschnitten: {actual_bytes}/{expected_bytes} Audiodaten-Bytes")
        except (wave.Error, EOFError) as exc:
            raise ValueError(f"Ungültige WAV-Datei: {exc}") from exc
    elif output_format == "flac" and not header.startswith(b"fLaC"):
        raise ValueError("Ungültiger FLAC-Dateikopf")
    elif output_format == "ogg" and not header.startswith(b"OggS"):
        raise ValueError("Ungültiger OGG-Dateikopf")
    elif output_format == "mp3" and not (header.startswith(b"ID3") or
            (len(header) >= 2 and header[0] == 0xFF and header[1] & 0xE0 == 0xE0)):
        raise ValueError("Ungültiger MP3-Dateikopf")


def safe_id(value: str) -> str:
    if not re.fullmatch(r"[A-Za-z0-9][A-Za-z0-9_.-]{0,79}", value):
        raise ValueError(f"Ungültige Job-ID: {value!r}")
    return value

def load_jobs(path: Path) -> list[dict[str, Any]]:
    payload = json.loads(path.read_text(encoding="utf-8"))
    if payload.get("schema_version") != SCHEMA_VERSION:
        raise ValueError(f"manifest schema_version muss {SCHEMA_VERSION} sein")
    jobs = payload.get("jobs")
    if not isinstance(jobs, list) or not jobs:
        raise ValueError("manifest.jobs muss eine nicht-leere Liste sein")
    seen: set[str] = set()
    for job in jobs:
        if not isinstance(job, dict):
            raise ValueError("Jeder Job muss ein JSON-Objekt sein")
        missing = REQUIRED - job.keys()
        if missing:
            raise ValueError(f"Job fehlt Pflichtfelder: {', '.join(sorted(missing))}")
        job["id"] = safe_id(str(job["id"]))
        if job["id"] in seen:
            raise ValueError(f"Doppelte Job-ID: {job['id']}")
        seen.add(job["id"])
        if not isinstance(job["text"], str) or not job["text"].strip():
            raise ValueError(f"{job['id']}: text darf nicht leer sein")
        if job["output_format"] not in FORMATS:
            raise ValueError(f"{job['id']}: nicht unterstütztes output_format")
        if not isinstance(job["voiceId"], str) or not job["voiceId"].strip():
            raise ValueError(f"{job['id']}: voiceId darf nicht leer sein")
        if not isinstance(job["emotion"], str) or not job["emotion"].strip():
            raise ValueError(f"{job['id']}: emotion darf nicht leer sein")
    return jobs

def write_json_atomic(path: Path, payload: Any) -> None:
    temp = path.with_suffix(path.suffix + ".tmp")
    temp.write_text(json.dumps(payload, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
    temp.replace(path)

def run(args: argparse.Namespace) -> int:
    jobs = load_jobs(Path(args.manifest).resolve())
    if not args.backend:
        raise ValueError("Backend fehlt. Übergib es mit --backend <programm> [argumente ...].")
    output_dir, cache_dir, logs_dir = (Path(p).resolve() for p in (args.output_dir, args.cache_dir, args.logs_dir))
    for directory in (output_dir, cache_dir, logs_dir):
        directory.mkdir(parents=True, exist_ok=True)
    results, failures = [], 0
    persistent = None
    for index, original in enumerate(jobs, start=1):
        job = dict(original)
        key, extension = job_key(job), job["output_format"]
        if args.structured_output:
            target = output_dir / job.get("quantization", "unknown") / job["voiceId"] / job.get("axis", "misc") / f"{job['id']}.{extension}"
        else:
            target = output_dir / f"{job['id']}.{extension}"
        cached = cache_dir / f"{key}.{extension}"
        target.parent.mkdir(parents=True, exist_ok=True)
        cached_metrics = cache_dir / f"{key}.json"
        log_path = logs_dir / f"{job['id']}.log"
        started = time.perf_counter()
        result = {"id": job["id"], "cache_key": key, "status": "failed"}
        if args.dry_run:
            result.update(status="planned", output=str(target))
            result["wall_seconds"] = round(time.perf_counter() - started, 3)
            print(f"[{index}/{len(jobs)}] PLAN {job['id']} voice={job['voiceId']} emotion={job['emotion']}")
            results.append(result)
            write_json_atomic(output_dir / "run_manifest.json", {"schema_version": SCHEMA_VERSION,
                "completed_jobs": len(results), "total_jobs": len(jobs), "failed_jobs": failures, "jobs": results})
            continue
        try:
            cache_valid = False
            if args.resume and cached.is_file():
                try:
                    validate_audio(cached, extension)
                    cache_valid = True
                except ValueError:
                    cached.unlink(missing_ok=True)
            if cache_valid:
                shutil.copy2(cached, target)
                result.update(status="cached", output=str(target), sha256=sha256_file(target))
                if cached_metrics.is_file():
                    result.update(json.loads(cached_metrics.read_text(encoding="utf-8")))
                print(f"[{index}/{len(jobs)}] CACHE {job['id']}")
            else:
                pending = target.parent / f".{job['id']}.pending.{extension}"
                pending.unlink(missing_ok=True)
                job["output_path"] = str(pending)
                if args.backend_persistent:
                    if persistent is None:
                        persistent = subprocess.Popen(args.backend, stdin=subprocess.PIPE, stdout=subprocess.PIPE,
                            stderr=subprocess.DEVNULL, text=True, bufsize=1, env=os.environ.copy())
                    if persistent.poll() is not None:
                        raise RuntimeError(f"Persistentes Backend wurde mit Exit-Code {persistent.returncode} beendet")
                    persistent.stdin.write(canonical_json(job) + "\n")
                    persistent.stdin.flush()
                    ready, _, _ = select.select([persistent.stdout], [], [], args.timeout)
                    if not ready:
                        persistent.kill()
                        raise TimeoutError(f"Backend-Timeout nach {args.timeout}s")
                    response_line = persistent.stdout.readline()
                    if not response_line:
                        raise RuntimeError("Persistentes Backend lieferte keine Antwort")
                    response = json.loads(response_line)
                    log_path.write_text(canonical_json(response) + "\n", encoding="utf-8")
                    if not response.get("ok"):
                        raise RuntimeError(f"Backend-Fehler: {response.get('error', 'unbekannt')}; siehe {log_path}")
                    result.update({k: response[k] for k in ("duration_seconds", "generation_seconds", "sample_rate_hz", "real_time_factor", "talker_ms_per_frame", "talker_ms_total", "talker_ms_per_frame_note", "server_ms_per_frame_estimate", "text_characters", "used_inline_tags", "inline_tag_handling", "emotion_control", "sampling") if k in response})
                    result["backend_metrics"] = {k: v for k, v in response.items() if k not in {"ok", "error"}}
                    if response.get("duration_seconds") and response.get("generation_seconds"):
                        result["real_time_factor"] = round(response["generation_seconds"] / response["duration_seconds"], 5)
                else:
                    completed = subprocess.run(args.backend, input=canonical_json(job), text=True,
                        capture_output=True, check=False, timeout=args.timeout, env=os.environ.copy())
                    log_path.write_text(f"exit_code={completed.returncode}\n--- stdout ---\n{completed.stdout}\n--- stderr ---\n{completed.stderr}", encoding="utf-8")
                    if completed.returncode != 0:
                        raise RuntimeError(f"Backend exit={completed.returncode}; siehe {log_path}")
                try:
                    validate_audio(pending, extension)
                except ValueError as exc:
                    raise RuntimeError(f"Backend erzeugte keine gültige {extension.upper()}-Audiodatei: {exc}") from exc
                digest = sha256_file(pending)
                cache_pending = cache_dir / f".{key}.{extension}.pending"
                shutil.copy2(pending, cache_pending)
                cache_pending.replace(cached)
                if "backend_metrics" in result:
                    write_json_atomic(cached_metrics, {k: v for k, v in result.items() if k not in {"id", "cache_key", "status", "output", "sha256", "log", "wall_seconds"}})
                pending.replace(target)
                result.update(status="generated", output=str(target), sha256=digest, log=str(log_path))
                print(f"[{index}/{len(jobs)}] OK {job['id']}")
        except Exception as exc:
            failures += 1
            for stale in target.parent.glob(f".{job['id']}.pending.*"):
                stale.unlink(missing_ok=True)
            result.update(status="failed", error=str(exc), log=str(log_path))
            print(f"[{index}/{len(jobs)}] FAIL {job['id']}: {exc}", file=sys.stderr)
        result["wall_seconds"] = round(time.perf_counter() - started, 3)
        results.append(result)
        write_json_atomic(output_dir / "run_manifest.json", {"schema_version": SCHEMA_VERSION,
            "completed_jobs": len(results), "total_jobs": len(jobs), "failed_jobs": failures, "jobs": results})
    if persistent is not None:
        try:
            persistent.stdin.close()
            persistent.wait(timeout=10)
        except Exception:
            persistent.kill()
    summary = {"schema_version": SCHEMA_VERSION, "completed_jobs": len(results),
        "total_jobs": len(jobs), "failed_jobs": failures, "jobs": results}
    write_json_atomic(output_dir / "run_manifest.json", summary)
    print(f"Summary: {len(results) - failures}/{len(jobs)} successful; {failures} failed")
    return 1 if failures else 0

def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--manifest", required=True, help="JSON job matrix")
    parser.add_argument("--backend", nargs="+", help="Backend command; receives one job JSON on stdin")
    parser.add_argument("--output-dir", default="tts-output")
    parser.add_argument("--cache-dir", default=".tts-cache")
    parser.add_argument("--logs-dir", default="tts-logs")
    parser.add_argument("--timeout", type=int, default=900)
    parser.add_argument("--dry-run", action="store_true", help="Validate and print the plan; do not generate audio")
    parser.add_argument("--structured-output", action="store_true", help="Store clips under quantization/voice/axis/job-id")
    parser.add_argument("--backend-persistent", action="store_true",
        help="Keep one backend process alive; protocol is one JSON request and response per line")
    parser.add_argument("--no-resume", dest="resume", action="store_false", help="Ignore cached audio")
    args = parser.parse_args()
    try:
        return run(args)
    except (OSError, ValueError, json.JSONDecodeError) as exc:
        print(f"ERROR: {exc}", file=sys.stderr)
        return 2

if __name__ == "__main__":
    raise SystemExit(main())
