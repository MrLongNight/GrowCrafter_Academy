#!/usr/bin/env python3
"""Build original, deterministic MVP SFX candidates; outputs remain NEW/QA only."""
from __future__ import annotations

import argparse
import hashlib
import json
import math
from pathlib import Path
import random
import struct
import wave

import numpy as np
from scipy.signal import butter, sosfilt

RATE = 44100
CREATOR = "GrowCrafter Academy audio pipeline"
LICENSE = "Project-owned original procedural synthesis; no third-party samples"
APPROVAL = "QA_ONLY_WAITING_FOR_USER_LISTENING_APPROVAL"
SOURCE_URL = "https://github.com/MrLongNight/GrowCrafter_Academy/blob/main/tool/assets/generate_original_mvp_sfx.py"
LICENSE_URL = "https://github.com/MrLongNight/GrowCrafter_Academy/blob/main/game_assets/audio/sfx/ORIGINAL-MVP-SFX-LICENSE.txt"


def _env(n: int, attack: float = 0.02, release: float = 0.2) -> np.ndarray:
    t = np.arange(n) / RATE
    duration = n / RATE
    a = np.minimum(1.0, t / max(attack, 1 / RATE))
    r = np.minimum(1.0, (duration - t) / max(release, 1 / RATE))
    return np.clip(a * r, 0.0, 1.0)


def _noise(n: int, seed: int) -> np.ndarray:
    return np.random.default_rng(seed).standard_normal(n)


def _filtered_noise(n: int, seed: int, low: float, high: float | None = None) -> np.ndarray:
    data = _noise(n, seed)
    if high is None:
        sos = butter(3, low, btype="lowpass", fs=RATE, output="sos")
    else:
        sos = butter(3, [low, high], btype="bandpass", fs=RATE, output="sos")
    return sosfilt(sos, data)


def _tone_sweep(duration: float, start: float, end: float, harmonics: int = 1) -> np.ndarray:
    n = int(RATE * duration)
    t = np.arange(n) / RATE
    freq = np.linspace(start, end, n)
    phase = 2 * np.pi * np.cumsum(freq) / RATE
    signal = np.zeros(n)
    for h in range(1, harmonics + 1):
        signal += np.sin(phase * h) / h
    return signal * _env(n, 0.01, min(0.18, duration * 0.35))


def _zipper(duration: float, seed: int, reverse: bool = False) -> np.ndarray:
    n = int(RATE * duration)
    t = np.arange(n) / RATE
    scrape = _filtered_noise(n, seed, 1100, 8500) * _env(n, 0.015, 0.08)
    count = max(8, int(duration * 34))
    clicks = np.zeros(n)
    for i in range(count):
        pos = int((i + 0.5) * n / count)
        width = min(90, n - pos)
        if width > 0:
            clicks[pos:pos + width] += np.exp(-np.arange(width) / 13) * (0.25 + 0.2 * (i % 3))
    if reverse:
        clicks = clicks[::-1]
        scrape = scrape[::-1]
    return scrape * 0.45 + clicks * 0.45 + _tone_sweep(duration, 210, 120, 1) * 0.025


def _rustle(duration: float, seed: int, velcro: bool = False) -> np.ndarray:
    n = int(RATE * duration)
    noise = _filtered_noise(n, seed, 500 if velcro else 180, 9500 if velcro else 5200)
    if velcro:
        modulation = np.clip(np.sin(np.linspace(0, math.pi * 8, n)) * 0.35 + 0.65, 0, 1)
        return noise * modulation * _env(n, 0.01, 0.1)
    modulation = 0.25 + 0.75 * np.maximum(0, np.sin(np.linspace(0, math.pi * 7, n)))
    return noise * modulation * _env(n, 0.08, 0.18)


def _fan_loop(duration: float, base: float, seed: int, airy: bool) -> np.ndarray:
    n = int(RATE * duration)
    t = np.arange(n) / RATE
    signal = np.zeros(n)
    for harmonic in range(1, 7):
        signal += np.sin(2 * np.pi * base * harmonic * t + harmonic * 0.17) / (harmonic ** (1.25 if airy else 0.85))
    # A periodic noise bed with a short zero-crossing fade makes a safe loop seam.
    noise = _filtered_noise(n, seed, 450 if airy else 90, 7200 if airy else 2800)
    fade = min(int(RATE * 0.025), n // 8)
    noise[:fade] *= np.linspace(0, 1, fade)
    noise[-fade:] *= np.linspace(1, 0, fade)
    return signal * (0.24 if airy else 0.34) + noise * (0.045 if airy else 0.075)


def _fan_transition(duration: float, start: float, end: float, seed: int) -> np.ndarray:
    n = int(RATE * duration)
    t = np.arange(n) / RATE
    freq = np.linspace(start, end, n)
    phase = 2 * np.pi * np.cumsum(freq) / RATE
    hum = np.sin(phase) + 0.32 * np.sin(2 * phase)
    air = _filtered_noise(n, seed, 500, 6000)
    return (hum * 0.28 + air * 0.06) * _env(n, 0.12, 0.25)


def _water(duration: float, seed: int, drops: bool = False, soil: bool = False) -> np.ndarray:
    n = int(RATE * duration)
    noise = _filtered_noise(n, seed, 350, 9000 if not soil else 5200)
    signal = noise * _env(n, 0.025, 0.12) * (0.22 if soil else 0.15)
    rng = random.Random(seed)
    count = max(3, int(duration * (13 if drops else 8)))
    for i in range(count):
        pos = rng.randrange(max(1, n - 800))
        length = rng.randrange(180, 650) if drops else rng.randrange(300, 1200)
        end = min(n, pos + length)
        x = np.arange(end - pos)
        freq = rng.uniform(900, 2600)
        signal[pos:end] += np.sin(2 * np.pi * freq * x / RATE) * np.exp(-x / (length / 4)) * (0.18 if drops else 0.07)
    return signal


def _click(duration: float, seed: int, metallic: bool = False) -> np.ndarray:
    n = int(RATE * duration)
    noise = _filtered_noise(n, seed, 800, 10000 if metallic else 6500)
    t = np.arange(n) / RATE
    ring = np.sin(2 * np.pi * (1800 if metallic else 900) * t) * np.exp(-t * (18 if metallic else 34))
    return (noise * 0.28 + ring * 0.35) * _env(n, 0.001, min(0.09, duration * 0.7))


def _beep(duration: float, frequency: float, seed: int) -> np.ndarray:
    n = int(RATE * duration)
    t = np.arange(n) / RATE
    tone = np.sin(2 * np.pi * frequency * t) + 0.08 * np.sin(4 * np.pi * frequency * t)
    return tone * _env(n, 0.008, 0.035)


def _scissor(duration: float, seed: int, variant: int) -> np.ndarray:
    n = int(RATE * duration)
    t = np.arange(n) / RATE
    metallic = np.sin(2 * np.pi * (2400 + 300 * variant) * t) * np.exp(-t * 42)
    snip = _filtered_noise(n, seed, 1800, 11000) * np.exp(-t * 38)
    return (metallic * 0.35 + snip * 0.32) * _env(n, 0.001, 0.07)


def _write_wav(path: Path, data: np.ndarray) -> str:
    peak = float(np.max(np.abs(data))) if data.size else 0.0
    if peak <= 1e-8:
        raise ValueError(f"Silent generated sound: {path.name}")
    normalized = np.clip(data / max(1.0, peak), -0.98, 0.98)
    pcm = (normalized * 32767).astype("<i2").tobytes()
    path.parent.mkdir(parents=True, exist_ok=True)
    with wave.open(str(path), "wb") as out:
        out.setnchannels(1)
        out.setsampwidth(2)
        out.setframerate(RATE)
        out.writeframes(pcm)
    return hashlib.sha256(path.read_bytes()).hexdigest()


def build_candidates(output_dir: Path) -> dict:
    specs: list[tuple[str, str, object]] = []
    def add(name: str, kind: str, data: np.ndarray) -> None:
        specs.append((name, kind, data))

    for direction, reverse in (("open", False), ("close", True)):
        for length, duration in (("short", 0.48), ("long", 1.25)):
            add(f"tent_zipper_{direction}_{length}", "oneshot", _zipper(duration, 100 + len(specs), reverse))
    add("tent_fabric_rustle", "oneshot", _rustle(1.1, 201))
    add("tent_velcro_detach", "oneshot", _rustle(0.52, 202, True))
    add("tent_velcro_attach", "oneshot", _rustle(0.32, 203, True) * 0.7)

    for label, base, airy in (("clip", 46.0, True), ("exhaust", 27.0, False)):
        for level, multiplier in (("low", 0.78), ("mid", 1.0), ("high", 1.28)):
            add(f"{label}_fan_{level}", "loop", _fan_loop(2.4, base * multiplier, 300 + len(specs), airy))
        add(f"{label}_fan_start", "oneshot", _fan_transition(0.9, 8, base * 1.15, 400 + len(specs)))
        add(f"{label}_fan_stop", "oneshot", _fan_transition(0.75, base * 1.15, 5, 500 + len(specs)))
        add(f"{label}_fan_transition_up", "oneshot", _fan_transition(0.65, base * 0.78, base * 1.28, 600 + len(specs)))
        add(f"{label}_fan_transition_down", "oneshot", _fan_transition(0.65, base * 1.28, base * 0.78, 700 + len(specs)))

    add("water_start", "oneshot", _water(0.28, 801))
    for i, duration in enumerate((0.55, 0.7, 0.62), start=1):
        add(f"water_pour_segment_0{i}", "oneshot", _water(duration, 810 + i))
    add("water_stop", "oneshot", _click(0.16, 820))
    add("water_on_soil", "oneshot", _water(0.72, 821, soil=True))
    add("water_drop_01", "oneshot", _water(0.42, 822, drops=True))
    add("water_drop_02", "oneshot", _water(0.5, 823, drops=True))

    add("controller_button", "oneshot", _click(0.12, 901))
    add("controller_rotary_detent", "oneshot", _click(0.1, 902, metallic=True))
    add("controller_confirm_beep", "oneshot", _beep(0.19, 1320, 903))
    add("controller_warning_beep", "oneshot", _beep(0.34, 610, 904))
    relay_duration = int(RATE * 0.22)
    relay = np.zeros(relay_duration)
    relay_primary = _click(0.22, 905, metallic=True)
    relay_secondary = _click(0.13, 906)
    relay[:len(relay_primary)] += relay_primary
    relay[int(RATE * 0.035):int(RATE * 0.035) + len(relay_secondary)] += relay_secondary
    add("controller_relay", "oneshot", relay)

    for variant, duration in enumerate((0.14, 0.17, 0.2), start=1):
        add(f"pruning_shear_snip_0{variant}", "oneshot", _scissor(duration, 1000 + variant, variant))
    fertilizer_duration = int(RATE * 0.58)
    fertilizer = _rustle(0.58, 1101) * 0.5
    fertilizer_water = _water(0.42, 1102, soil=True) * 0.25
    fertilizer[:len(fertilizer_water)] += fertilizer_water
    add("fertilizer_dose", "oneshot", fertilizer)

    assets = []
    for name, kind, data in specs:
        folder = "equipment" if kind == "loop" else "sfx"
        asset_dir = output_dir if folder == "sfx" else output_dir.parent / folder
        source = asset_dir / f"{name}__{kind}_NEW.wav"
        digest = _write_wav(source, data)
        assets.append({"name": name, "kind": kind, "folder": folder, "file": source.name, "sha256": digest})
    manifest = {
        "generator": "tool/assets/generate_original_mvp_sfx.py",
        "generator_version": "1.0.0",
        "creator": CREATOR,
        "license": LICENSE,
        "license_url": LICENSE_URL,
        "source_url": SOURCE_URL,
        "approval": APPROVAL,
        "sample_rate": RATE,
        "channels": 1,
        "assets": assets,
    }
    manifest_path = output_dir / "original_mvp_sfx_sources.json"
    canonical = json.dumps(manifest, indent=2, ensure_ascii=False) + "\n"
    manifest["manifest_sha256"] = hashlib.sha256(canonical.encode("utf-8")).hexdigest()
    manifest_path.write_text(json.dumps(manifest, indent=2, ensure_ascii=False) + "\n", encoding="utf-8")
    return manifest


def attach_provenance(output_dir: Path) -> int:
    manifest = json.loads((output_dir / "original_mvp_sfx_sources.json").read_text(encoding="utf-8"))
    metadata_by_folder = {}
    paths_by_folder = {}
    attached = 0
    for asset in manifest["assets"]:
        folder = asset.get("folder", "sfx")
        asset_dir = output_dir if folder == "sfx" else output_dir.parent / folder
        metadata_path = asset_dir / "assets_meta.json"
        if folder not in metadata_by_folder:
            metadata_by_folder[folder] = json.loads(metadata_path.read_text(encoding="utf-8"))
            paths_by_folder[folder] = metadata_path
        metadata = metadata_by_folder[folder]
        records = {item.get("file"): item for item in metadata.get("audio", []) if isinstance(item, dict)}
        qa_file = f"{asset['name']}_{asset['kind']}_QA.ogg"
        record = records.get(qa_file)
        if record is None or record.get("status") != "QA":
            raise ValueError(f"Missing QA metadata for {qa_file} in {folder}")
        if record.get("sha256") is None:
            raise ValueError(f"Missing processed hash for {qa_file}")
        record["provenance"] = {
            "status": "verified",
            "source": "Original deterministic procedural synthesis",
            "source_url": manifest["source_url"],
            "creator": manifest["creator"],
            "license": manifest["license"],
            "license_url": manifest["license_url"],
            "attribution_required": False,
            "evidence": (
                f"Generator {manifest['generator']} v{manifest['generator_version']}; "
                f"NEW source SHA-256 {asset['sha256']}; output QA SHA-256 "
                f"{record['sha256']}; manifest {manifest['manifest_sha256']}. "
                "Original project-owned synthesis; QA only, listening approval pending."
            ),
        }
        attached += 1
    for folder, metadata in metadata_by_folder.items():
        paths_by_folder[folder].write_text(
            json.dumps(metadata, indent=2, ensure_ascii=False) + "\n", encoding="utf-8"
        )
    return attached


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--output-dir", type=Path, default=Path("game_assets/audio/sfx"))
    parser.add_argument("--attach-provenance", action="store_true")
    args = parser.parse_args()
    if args.attach_provenance:
        print(f"Attached original-synthesis provenance to {attach_provenance(args.output_dir)} QA records.")
    else:
        manifest = build_candidates(args.output_dir)
        print(f"Generated {len(manifest['assets'])} original MVP SFX candidates (NEW; not approved).")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
