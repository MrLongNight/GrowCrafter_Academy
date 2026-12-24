#!/usr/bin/env python3
"""Convert *_NEW audio sources to QA OGG Vorbis files using ffmpeg/ffprobe."""
from __future__ import annotations
import argparse, datetime as dt, hashlib, json, re, struct, subprocess
from pathlib import Path

EXTS={".wav",".mp3",".ogg",".m4a",".flac"}
PATTERN=re.compile(r"^(?P<name>[a-z0-9][a-z0-9_]*)__"
    r"(?P<kind>loop|oneshot|track)_NEW\.(?P<ext>wav|mp3|ogg|m4a|flac)$",re.I)

def parse_audio_source_name(path):
    m=PATTERN.fullmatch(Path(path).name)
    if not m: raise ValueError(f"Invalid audio source name: {Path(path).name}")
    return {"name":m.group("name").lower(),"kind":m.group("kind").lower(),"ext":m.group("ext").lower()}

def _run(args,check=True):
    return subprocess.run(args,check=check,capture_output=True,text=True)

def _probe(path):
    result=_run(["ffprobe","-v","error","-show_entries","stream=codec_type,sample_rate,channels:format=duration","-of","json",str(path)])
    data=json.loads(result.stdout); streams=[s for s in data.get("streams",[]) if s.get("codec_type")=="audio"]
    if not streams: raise ValueError("kein decodierbarer Audio-Stream")
    duration=float(data.get("format",{}).get("duration") or 0)
    if duration<=0: raise ValueError("Audio-Stream hat keine gültige Dauer")
    return streams[0],duration

def _volume_stats(path):
    result=_run(["ffmpeg","-hide_banner","-nostdin","-i",str(path),"-af","volumedetect","-f","null","-"],check=False)
    text=result.stderr; mx=re.search(r"max_volume:\s*(-?inf|-?\d+(?:\.\d+)?)\s*dB",text)
    mean=re.search(r"mean_volume:\s*(-?inf|-?\d+(?:\.\d+)?)\s*dB",text)
    if result.returncode!=0 and not mx: raise ValueError("ffmpeg konnte Audio nicht dekodieren")
    maximum=float(mx.group(1)) if mx and mx.group(1)!="-inf" else float("-inf")
    average=float(mean.group(1)) if mean and mean.group(1)!="-inf" else float("-inf")
    return maximum,average,text

def _loudnorm_measure(source,target):
    result=_run(["ffmpeg","-hide_banner","-nostdin","-i",str(source),"-af",
                 f"loudnorm=I={target}:LRA=7:TP=-1:print_format=json","-f","null","-"],check=False)
    if result.returncode!=0: raise ValueError("Loudness-Messung fehlgeschlagen")
    matches=re.findall(r"\{\s*\"input_i\".*?\}",result.stderr,re.S)
    if not matches: raise ValueError("Loudness-Messwerte fehlen")
    values=json.loads(matches[-1])
    required=("input_i","input_tp","input_lra","input_thresh","target_offset")
    if any(values.get(k) in (None,"-inf") for k in required): raise ValueError("Audio ist still oder Loudness-Daten sind ungültig")
    return values

def _channels_for(path):
    return 2 if "music" in {p.lower() for p in path.parts} else 1

def _oneshot_gain_db(peak_dbfs, mean_dbfs, target_rms_dbfs=-22.0,
                    peak_ceiling_dbfs=-3.0, max_gain_db=18.0):
    """Balance one-shot body level while preserving transient headroom."""
    if peak_dbfs == float("-inf") or mean_dbfs == float("-inf"):
        raise ValueError("komplette Stille")
    return min(
        max_gain_db,
        target_rms_dbfs - mean_dbfs,
        peak_ceiling_dbfs - peak_dbfs,
    )


def _run_ffmpeg(source,out,kind,channels,target=None):
    if kind=="oneshot":
        trimmed = out.with_name(f".{out.stem}_trimmed.wav")
        trim_filter = (
            "silenceremove=start_periods=1:start_threshold=-55dB:"
            "start_silence=0.02:stop_periods=1:stop_threshold=-55dB:"
            "stop_silence=0.05"
        )
        try:
            # Measure the actual body that survives trimming, not leading/trailing
            # silence that would otherwise depress the RMS and over-amplify it.
            _run([
                "ffmpeg", "-hide_banner", "-nostdin", "-y", "-i", str(source),
                "-map", "0:a:0", "-vn", "-af", trim_filter,
                "-ar", "44100", "-ac", str(channels), "-c:a", "pcm_s16le",
                str(trimmed),
            ])
            maximum, average, _ = _volume_stats(trimmed)
            gain = _oneshot_gain_db(maximum, average)
            print(
                f"[audio-qa] {source.name}: trimmed_peak={maximum:.2f} dBFS, "
                f"trimmed_rms={average:.2f} dBFS, gain={gain:.2f} dB "
                "(target_rms=-22.0 dBFS, peak_ceiling=-3.0 dBFS)"
            )
            _run([
                "ffmpeg", "-hide_banner", "-nostdin", "-y", "-i", str(trimmed),
                "-map", "0:a:0", "-vn", "-af", f"volume={gain:.2f}dB",
                "-ar", "44100", "-ac", str(channels), "-c:a", "libvorbis",
                "-q:a", "5", str(out),
            ])
        finally:
            trimmed.unlink(missing_ok=True)
        return

    values=_loudnorm_measure(source,target)
    filters=(f"loudnorm=I={target}:LRA=7:TP=-1:measured_I={values['input_i']}:"
             f"measured_TP={values['input_tp']}:measured_LRA={values['input_lra']}:"
             f"measured_thresh={values['input_thresh']}:offset={values['target_offset']}:"
             "linear=true:print_format=summary")
    _run(["ffmpeg","-hide_banner","-nostdin","-y","-i",str(source),"-map","0:a:0","-vn","-af",filters,
          "-ar","44100","-ac",str(channels),"-c:a","libvorbis","-q:a","5",str(out)])

def _peak_correction_db(current_peak,target_dbfs=-3.0,safety_db=0.3):
    """Return a non-positive correction with margin for Vorbis transient overshoot."""
    if current_peak==float("-inf"): raise ValueError("komplette Stille")
    return min(0.0,target_dbfs-current_peak-safety_db)

def _apply_peak_headroom(path,channels,target_dbfs=-3.0):
    """Re-encode only when decoded OGG peak exceeds the -1 dBFS ceiling."""
    peak,mean,_=_volume_stats(path)
    correction=0.0
    if peak>-1.0:
        correction=_peak_correction_db(peak,target_dbfs=target_dbfs)
        fixed=path.with_name(path.stem+"_peakfix.ogg")
        _run(["ffmpeg","-hide_banner","-nostdin","-y","-i",str(path),"-map","0:a:0","-vn",
              "-af",f"volume={correction:.2f}dB","-ar","44100","-ac",str(channels),
              "-c:a","libvorbis","-q:a","5",str(fixed)])
        fixed.replace(path)
        peak,mean,_=_volume_stats(path)
    print(f"[audio-qa] {path.name}: corrected_peak={peak:.2f} dBFS, applied={correction:.2f} dB")
    return peak,mean,correction

def _loop_boundary_check(path):
    """Measure discontinuity between final and initial samples without decoding as text."""
    stream,_=_probe(path); channels=int(stream.get("channels",1))
    def samples(args):
        result=subprocess.run(args,capture_output=True,check=True)
        if len(result.stdout)<channels*4: return ()
        count=len(result.stdout)//4
        return struct.unpack("<"+"f"*count,result.stdout[:count*4])
    base=["ffmpeg","-v","error"]
    first=samples(base+["-i",str(path),"-t","0.02","-f","f32le","-acodec","pcm_f32le","-ac",str(channels),"-ar","44100","pipe:1"])
    last=samples(base+["-sseof","-0.02","-i",str(path),"-t","0.02","-f","f32le","-acodec","pcm_f32le","-ac",str(channels),"-ar","44100","pipe:1"])
    if not first or not last: return False
    return max(abs(first[c]-last[-channels+c]) for c in range(channels)) <= 0.65

def _has_processed(folder,name,kind):
    matches=[
        p for p in folder.iterdir()
        if p.is_file() and p.name.startswith(f"{name}_{kind}_")
        and p.name.endswith(("_QA.ogg","_OK.ogg","_FAIL.ogg"))
    ]
    if any(p.name.endswith("_FAIL.ogg") for p in matches):
        return False
    return any(p.name.endswith(("_QA.ogg","_OK.ogg")) for p in matches)

def process_file(source):
    info=parse_audio_source_name(source)
    channels=_channels_for(source)
    target=(-16 if "music" in {p.lower() for p in source.parts} else -24) if info["kind"] in {"loop", "track"} else None
    output=source.with_name(f"{info['name']}_{info['kind']}_QA.ogg")
    duration=None
    try:
        # Probe inside the QA boundary so corrupt/unsupported streams become *_FAIL.ogg.
        _,duration=_probe(source)
        _run_ffmpeg(source,output,info["kind"],channels,target)
        _,out_duration=_probe(output)
        peak_target=-3.0 if info["kind"]=="oneshot" else -1.3
        peak,mean,correction=_apply_peak_headroom(
            output,channels,target_dbfs=peak_target
        )
        if out_duration<0.05: raise ValueError("nach Stille-Trim bleibt weniger als 50 ms Audio")
        if peak==float("-inf") or mean==float("-inf"): raise ValueError("komplette Stille nach Verarbeitung")
        if peak>-1.0: raise ValueError(f"Peak liegt über der zulässigen -1 dBFS-Grenze ({peak:.2f} dBFS)")
        boundary_ok=_loop_boundary_check(output) if info["kind"]=="loop" else None
        if boundary_ok is False: raise ValueError("Loop-Grenzen weisen einen starken Sample-Sprung auf")
        record={"file":output.name,"duration":round(out_duration,4),"sample_rate":44100,"channels":channels,
                "codec":"vorbis","target_lufs":target,"peak_dbfs":round(peak,3),"mean_dbfs":round(mean,3),
                "loop_boundary_checked":boundary_ok,"peak_headroom_correction_db":round(correction,2),
                "sha256":hashlib.sha256(output.read_bytes()).hexdigest(),"status":"QA"}
        return output,record,None
    except Exception as exc:
        failed=source.with_name(f"{info['name']}_{info['kind']}_FAIL.ogg")
        if output.exists(): output.replace(failed)
        elif not failed.exists(): failed.write_bytes(b"")
        record={"file":failed.name,"duration":duration,"sample_rate":44100,"channels":channels,
                "codec":"vorbis","target_lufs":target,"sha256":hashlib.sha256(failed.read_bytes()).hexdigest(),
                "status":"FAIL","reason":str(exc)}
        return failed,record,str(exc)

AUDIO_PROCESSOR_VERSION = "1.3.0"


def _audio_params_hash(info, source):
    channels = _channels_for(Path(source))
    target = (-16 if "music" in {p.lower() for p in Path(source).parts} else -24) if info["kind"] in {"loop", "track"} else None
    peak_target = -3.0 if info["kind"] == "oneshot" else -1.3
    payload = {
        "kind": info["kind"],
        "channels": channels,
        "target_lufs": target,
        "peak_target_dbfs": peak_target,
        "sample_rate": 44100,
        "codec": "vorbis",
        "processor_version": AUDIO_PROCESSOR_VERSION,
    }
    return hashlib.sha256(
        json.dumps(payload, sort_keys=True, separators=(",", ":")).encode("utf-8")
    ).hexdigest()


def _seed_legacy_audio_ledger_entry(source, root, info, meta, ledger):
    """Bootstrap a hash baseline only when a legacy QA/OK output matches its metadata hash."""
    relative = source.relative_to(root).as_posix()
    if relative in ledger.get("sources", {}):
        return None
    for status in ("QA", "OK"):
        outputs = (
            source.with_name(f"{info['name']}_{info['kind']}_{status}.ogg"),
            source.with_name(f"{info['name']}__{info['kind']}_{status}.ogg"),
        )
        output = next((candidate for candidate in outputs if candidate.is_file()), None)
        if output is None:
            continue
        record = next(
            (
                item for item in meta.get("audio", [])
                if isinstance(item, dict)
                and item.get("file") == output.name
                and str(item.get("status", "")).upper() == status
            ),
            None,
        )
        if not isinstance(record, dict):
            continue
        output_digest = hashlib.sha256(output.read_bytes()).hexdigest()
        if record.get("sha256") != output_digest:
            continue
        ledger.setdefault("sources", {})[relative] = {
            "sha256": hashlib.sha256(source.read_bytes()).hexdigest(),
            "processor_version": f"audio-{AUDIO_PROCESSOR_VERSION}",
            "params_hash": _audio_params_hash(info, source),
            "outputs": [output.relative_to(root).as_posix()],
            "output_sha256": output_digest,
            "processed_at": dt.datetime.now(dt.timezone.utc).isoformat(),
            "status": status,
            "legacy_baseline": True,
        }
        return (
            f"Legacy {status} output {output.name} matched assets_meta.json; "
            "current source hash was adopted as the initial baseline, but historical source provenance is unverified."
        )
    return None


def _audio_needs_processing(source, root, info, ledger, force=False):
    source = Path(source)
    root = Path(root)
    if force:
        return True
    qa = source.with_name(f"{info['name']}_{info['kind']}_QA.ogg")
    ok = source.with_name(f"{info['name']}_{info['kind']}_OK.ogg")
    failed_outputs = (
        source.with_name(f"{info['name']}_{info['kind']}_FAIL.ogg"),
        source.with_name(f"{info['name']}__{info['kind']}_FAIL.ogg"),
    )
    if any(path.is_file() for path in failed_outputs):
        return True
    relative = source.relative_to(root).as_posix()
    entry = ledger.get("sources", {}).get(relative) if isinstance(ledger, dict) else None
    if not isinstance(entry, dict):
        return True
    digest = hashlib.sha256(source.read_bytes()).hexdigest()
    if entry.get("sha256") != digest:
        return True
    if entry.get("processor_version") != f"audio-{AUDIO_PROCESSOR_VERSION}":
        return True
    if str(entry.get("status", "")).upper() == "FAIL":
        return True
    if entry.get("params_hash") != _audio_params_hash(info, source):
        return True
    recorded_outputs = entry.get("outputs", [])
    candidates = [
        root / str(output)
        for output in recorded_outputs if isinstance(output, str)
    ] + [
        qa, ok,
        source.with_name(f"{info['name']}__{info['kind']}_QA.ogg"),
        source.with_name(f"{info['name']}__{info['kind']}_OK.ogg"),
    ]
    existing_outputs = [path for path in candidates if path.is_file()]
    if not existing_outputs:
        return True
    expected_output_hash = entry.get("output_sha256")
    if expected_output_hash and not any(
        hashlib.sha256(path.read_bytes()).hexdigest() == expected_output_hash
        for path in existing_outputs
    ):
        return True
    return False


def _select_audio_sources(root, sources, selectors):
    if not selectors:
        return sorted(sources)
    selected = []
    for selector in selectors:
        token = str(selector).replace("\\", "/").strip("/").casefold()
        token = token.removeprefix("game_assets/")
        matches = []
        for source in sources:
            relative = source.relative_to(root).as_posix()
            try:
                info = parse_audio_source_name(source)
            except ValueError:
                info = {"name": source.stem}
            parts = relative.casefold().split("/")
            scene_asset = (
                len(parts) >= 4 and parts[0] == "scenes"
                and token == f"{parts[1]}/{info['name']}"
            )
            if token in {
                relative.casefold(),
                source.name.casefold(),
                source.stem.casefold(),
                info["name"].casefold(),
            } or scene_asset:
                matches.append(source)
        scenes = {
            source.relative_to(root).parts[1].casefold()
            for source in matches
            if len(source.relative_to(root).parts) >= 4
            and source.relative_to(root).parts[0] == "scenes"
        }
        if "/" not in token and len(scenes) > 1:
            raise ValueError(
                f"Audio selector {selector!r} is ambiguous across scenes "
                f"({', '.join(sorted(scenes))}); use scene/asset."
            )
        if not matches:
            raise ValueError(f"Audio selector did not match a *_NEW source: {selector}")
        for source in matches:
            if source not in selected:
                selected.append(source)
    return sorted(selected)


def _load_audio_ledger(root):
    from plan_game_assets import _load_ledger
    return _load_ledger(Path(root))


def _write_audio_ledger(root, ledger):
    path = Path(root) / "_state" / "processed_sources.json"
    path.parent.mkdir(parents=True, exist_ok=True)
    temporary = path.with_suffix(path.suffix + ".tmp")
    temporary.write_text(
        json.dumps(ledger, indent=2, ensure_ascii=False) + "\n",
        encoding="utf-8",
    )
    temporary.replace(path)


def process_root(root="game_assets", force=False, only=None, result_file=None):
    root = Path(root).resolve()
    if not root.is_dir():
        raise FileNotFoundError(f"Audio root not found: {root}")
    if force and not only:
        raise ValueError("Forced audio processing requires an explicit audio selector.")
    ledger = _load_audio_ledger(root)
    processed = 0
    ledger_changed = False
    skipped = 0
    failed_sources = []
    warnings = []
    all_sources = sorted(
        p for p in root.rglob("*")
        if p.is_file() and p.suffix.lower() in EXTS and p.stem.endswith("_NEW")
    )
    selected_sources = _select_audio_sources(root, all_sources, only)
    sources_by_folder = {}
    for source in selected_sources:
        sources_by_folder.setdefault(source.parent, []).append(source)
    for folder, sources in sorted(sources_by_folder.items(), key=lambda item: item[0].as_posix().casefold()):
        meta_path = folder / "assets_meta.json"
        if meta_path.exists():
            try:
                meta = json.loads(meta_path.read_text(encoding="utf-8"))
            except (OSError, UnicodeError, json.JSONDecodeError) as exc:
                raise ValueError(f"Cannot read audio metadata {meta_path}: {exc}") from exc
        else:
            meta = {"audio": []}
        if not isinstance(meta, dict):
            raise ValueError(f"Invalid audio metadata root: {meta_path}")
        meta.setdefault("audio", [])
        if not isinstance(meta["audio"], list):
            raise ValueError(f"Invalid audio metadata array: {meta_path}")
        report = ["# Audio QA Report", "", ""]
        metadata_changed = False
        for source in sources:
            try:
                info = parse_audio_source_name(source)
            except ValueError as exc:
                failed_sources.append({"source": source.relative_to(root).as_posix(), "error": str(exc)})
                report.append(f"- FAIL {source.name}: {exc}")
                continue
            if not force:
                seed_warning = _seed_legacy_audio_ledger_entry(source, root, info, meta, ledger)
                if seed_warning:
                    warnings.append(seed_warning)
                    ledger_changed = True
                    skipped += 1
                    report.append(f"- SKIP {source.name}: legacy QA/OK output seeded into the source-hash ledger")
                    continue
            if not _audio_needs_processing(source, root, info, ledger, force=force):
                skipped += 1
                report.append(f"- SKIP {source.name}: source hash, processor and output are unchanged")
                continue

            qa_path = source.with_name(f"{info['name']}_{info['kind']}_QA.ogg")
            ok_path = source.with_name(f"{info['name']}_{info['kind']}_OK.ogg")
            old_ok_exists = ok_path.is_file()
            if old_ok_exists:
                for old_record in meta["audio"]:
                    if isinstance(old_record, dict) and old_record.get("file") == ok_path.name:
                        old_record["approval"] = "stale"
                        old_record["superseded_by"] = qa_path.name
                        metadata_changed = True

            failed_path = source.with_name(f"{info['name']}_{info['kind']}_FAIL.ogg")
            if failed_path.exists():
                failed_path.unlink()
            output, record, error = process_file(source)
            if old_ok_exists:
                record["approval"] = "pending"
                record["supersedes_ok"] = True
            stem = f"{info['name']}_{info['kind']}_"
            meta["audio"] = [
                entry for entry in meta["audio"]
                if not (
                    isinstance(entry, dict)
                    and entry.get("status") in ("QA", "FAIL")
                    and Path(str(entry.get("file", ""))).name.startswith(stem)
                )
            ]
            meta["audio"].append(record)
            metadata_changed = True
            processed += 1
            if error:
                failed_sources.append({
                    "source": source.relative_to(root).as_posix(),
                    "output": output.relative_to(root).as_posix(),
                    "error": str(error),
                })
            report.append(f"- {'FAIL' if error else 'QA'} {source.name}: {error or record['file']}")

            relative_source = source.relative_to(root).as_posix()
            relative_output = output.relative_to(root).as_posix()
            ledger.setdefault("sources", {})[relative_source] = {
                "sha256": hashlib.sha256(source.read_bytes()).hexdigest(),
                "processor_version": f"audio-{AUDIO_PROCESSOR_VERSION}",
                "params_hash": _audio_params_hash(info, source),
                "outputs": [relative_output],
                "output_sha256": hashlib.sha256(output.read_bytes()).hexdigest() if output.is_file() else record.get("sha256"),
                "processed_at": dt.datetime.now(dt.timezone.utc).isoformat(),
                "status": record.get("status", "FAIL"),
            }
            ledger_changed = True

        if metadata_changed:
            meta["audio"] = sorted(
                meta["audio"], key=lambda entry: str(entry.get("file", "")).casefold()
                if isinstance(entry, dict) else ""
            )
            meta_path.write_text(
                json.dumps(meta, indent=2, ensure_ascii=False) + "\n",
                encoding="utf-8",
            )
        (folder / "QA_REPORT.md").write_text("\n".join(report) + "\n", encoding="utf-8")
    if ledger_changed:
        _write_audio_ledger(root, ledger)
    if result_file:
        result_path = Path(result_file)
        result_path.parent.mkdir(parents=True, exist_ok=True)
        result_path.write_text(
            json.dumps({
                "processed": processed,
                "skipped": skipped,
                "failed_sources": failed_sources,
                "warnings": warnings,
            }, indent=2, ensure_ascii=False) + "\n",
            encoding="utf-8",
        )
    return processed


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--root", default="game_assets")
    parser.add_argument("--force", action="store_true")
    parser.add_argument("--only", action="append", default=[])
    parser.add_argument("--result-file", default="build/asset-qa/audio_process_result.json")
    args = parser.parse_args()
    process_root(args.root, args.force, args.only or None, args.result_file)
    result = json.loads(Path(args.result_file).read_text(encoding="utf-8"))
    failures = result.get("failed_sources", [])
    for failure in failures:
        print(f"Audio QA FAIL {failure.get('source', '?')}: {failure.get('error', 'unknown error')}")
    return 1 if failures else 0


if __name__=="__main__":
    raise SystemExit(main())
