#!/usr/bin/env python3
"""Convert *_NEW audio sources to QA OGG Vorbis files using ffmpeg/ffprobe."""
from __future__ import annotations
import argparse, hashlib, json, re, struct, subprocess
from pathlib import Path

EXTS={".wav",".mp3",".ogg",".m4a",".flac"}
PATTERN=re.compile(r"^(?P<name>[a-z0-9][a-z0-9_]*)__"
    r"(?P<kind>loop|oneshot)_NEW\.(?P<ext>wav|mp3|ogg|m4a|flac)$",re.I)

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

def _run_ffmpeg(source,out,kind,channels,target=None):
    if kind=="oneshot":
        maximum,_,_=_volume_stats(source)
        if maximum==float("-inf"): raise ValueError("komplette Stille")
        gain=max(-24.0,min(24.0,-2.0-maximum))
        print(f"[audio-qa] {source.name}: source_peak={maximum:.2f} dBFS, gain={gain:.2f} dB")
        filters=f"silenceremove=start_periods=1:start_threshold=-55dB:start_silence=0.02:stop_periods=1:stop_threshold=-55dB:stop_silence=0.05,volume={gain:.2f}dB"
    else:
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
    target=(-16 if "music" in {p.lower() for p in source.parts} else -24) if info["kind"]=="loop" else None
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

def process_root(root="game_assets",force=False):
    root=Path(root).resolve()
    if not root.is_dir(): raise FileNotFoundError(f"Audio root not found: {root}")
    processed=0
    for folder in sorted({p.parent for p in root.rglob("*") if p.is_file()}):
        sources=sorted(p for p in folder.iterdir() if p.is_file() and p.suffix.lower() in EXTS and p.stem.endswith("_NEW"))
        if not sources: continue
        meta_path=folder/"assets_meta.json"
        try: meta=json.loads(meta_path.read_text(encoding="utf-8")) if meta_path.exists() else {"audio":[]}
        except (OSError,json.JSONDecodeError): meta={"audio":[]}
        meta.setdefault("audio",[]); report=["# Audio QA Report","",""]
        for source in sources:
            try: info=parse_audio_source_name(source)
            except ValueError as exc: report.append(f"- FAIL {source.name}: {exc}"); continue
            if not force and _has_processed(folder,info["name"],info["kind"]):
                report.append(f"- SKIP {source.name}: processed sibling already exists"); continue
            previous_fail=source.with_name(f"{info['name']}_{info['kind']}_FAIL.ogg")
            if previous_fail.exists():
                previous_fail.unlink()
            path,record,error=process_file(source)
            stem=f"{info['name']}_{info['kind']}_"
            meta["audio"]=[entry for entry in meta["audio"]
                           if not (entry.get("status") in ("QA","FAIL")
                                   and Path(str(entry.get("file",""))).name.startswith(stem))]
            meta["audio"].append(record); processed+=1
            report.append(f"- {'FAIL' if error else 'QA'} {source.name}: {error or record['file']}")
        meta_path.write_text(json.dumps(meta,indent=2,ensure_ascii=False)+"\n",encoding="utf-8")
        (folder/"QA_REPORT.md").write_text("\n".join(report)+"\n",encoding="utf-8")
    return processed

def main():
    parser=argparse.ArgumentParser(description=__doc__);parser.add_argument("--root",default="game_assets");parser.add_argument("--force",action="store_true")
    args=parser.parse_args();process_root(args.root,args.force)
if __name__=="__main__":main()
