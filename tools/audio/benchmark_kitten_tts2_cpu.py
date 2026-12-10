#!/usr/bin/env python3
"""Ten-sample, one-voice Kitten TTS 2 native CPU benchmark."""
import json, os, platform, sys, time
from pathlib import Path

# Direct script execution sets sys.path to tools/audio, not the repository root.
sys.path.insert(0, str(Path(__file__).resolve().parents[2]))
from kitten_tts_cpp import KittenTTS
from tools.audio.kitten_tts2_config import benchmark_settings

MODEL = "KittenML/kitten-tts-2"
VOICE, THREADS = benchmark_settings(os.environ)
DECODER = "student_w4"
PRESET = "stable"
OUT = Path("artifacts/kitten-tts2-cpu-benchmark")
SAMPLES = [
("01_neutral", "The greenhouse is ready. Let us check the plants and review today's progress."),
("02_joyful", "[joyful] We did it! The first seedlings are finally showing their leaves."),
("03_excited", "[excited] Look at that growth! This is an excellent result."),
("04_sad", "[sad] Unfortunately, the young plant did not survive the cold night."),
("05_angry", "[angry] Stop watering it so much. The roots need air, not another flood."),
("06_contemplative", "[contemplative] Perhaps we should adjust the light schedule before changing the nutrients."),
("07_tender", "[tender] Take your time. Healthy growth is built one careful step at a time."),
("08_nervous", "[nervous] I am not sure this temperature is safe for the seedlings."),
("09_stern", "[stern] Keep the equipment clean and record every change in the grow log."),
("10_surprised", "[surprised] Wait, that new leaf appeared overnight!"),
]
def main():
    OUT.mkdir(parents=True, exist_ok=True)
    print(f"MODEL={MODEL} VOICE={VOICE} WEIGHTS=GGUF TQ2_1 lossless DECODER={DECODER} PRESET={PRESET} THREADS={THREADS}", flush=True)
    print(f"RUNNER={platform.platform()} CPU={platform.processor()} LOGICAL_CPUS={os.cpu_count()}", flush=True)
    t0=time.perf_counter()
    model=KittenTTS(MODEL, decoder=DECODER, threads=THREADS, hf_token=os.environ.get("HF_TOKEN") or None)
    load=time.perf_counter()-t0
    print(f"MODEL_LOAD_SECONDS={load:.3f}", flush=True)
    rows=[]
    for i,(label,text) in enumerate(SAMPLES,1):
        path=OUT / f"{i:02d}_{VOICE.lower()}_{label}.wav"
        t=time.perf_counter()
        model.generate_to_file(text,str(path),voice=VOICE,preset=PRESET)
        elapsed=time.perf_counter()-t
        if not path.is_file() or path.stat().st_size==0: raise RuntimeError(f"Missing/empty output: {path}")
        row={"index":i,"voice":VOICE,"sample":label,"preset":PRESET,"decoder":DECODER,"threads":THREADS,"generation_seconds":round(elapsed,3),"file":path.as_posix(),"bytes":path.stat().st_size,"text":text}
        rows.append(row)
        print(f"[{i}/10] {label}: {elapsed:.3f}s -> {path}",flush=True)
        if getattr(model,"last_report",None): print(f"ENGINE_REPORT={model.last_report}",flush=True)
    report={"model":MODEL,"runtime":"kitten_tts_cpp native CPU / GGML","weights":"TQ2_1 GGUF lossless ternary packing","decoder":DECODER,"voice":VOICE,"preset":PRESET,"threads":THREADS,"runner":{"platform":platform.platform(),"processor":platform.processor(),"logical_cpus":os.cpu_count()},"model_load_seconds":round(load,3),"generation_total_seconds":round(sum(x["generation_seconds"] for x in rows),3),"samples":rows}
    (OUT/"report.json").write_text(json.dumps(report,indent=2)+"\n",encoding="utf-8")
    print(f"TOTAL_GENERATION_SECONDS={report['generation_total_seconds']:.3f}; SAMPLES=10",flush=True)
if __name__=="__main__": main()
