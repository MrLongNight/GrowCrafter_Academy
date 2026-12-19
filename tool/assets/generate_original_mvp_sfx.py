#!/usr/bin/env python3
"""Build only original SFX cues currently triggered by the MVP game."""
from __future__ import annotations

import argparse
import hashlib
import json
from pathlib import Path
import wave

import numpy as np
from scipy.signal import butter, sosfilt

RATE = 44100
CREATOR = "GrowCrafter Academy audio pipeline"
LICENSE = "Project-owned original procedural synthesis; no third-party samples"
APPROVAL = "QA_ONLY_WAITING_FOR_USER_LISTENING_APPROVAL"
SOURCE_URL = "https://github.com/MrLongNight/GrowCrafter_Academy/blob/main/tool/assets/generate_original_mvp_sfx.py"
LICENSE_URL = "https://github.com/MrLongNight/GrowCrafter_Academy/blob/main/game_assets/audio/sfx/ORIGINAL-MVP-SFX-LICENSE.txt"


def _env(n: int, attack: float, release: float) -> np.ndarray:
    t = np.arange(n) / RATE
    duration = n / RATE
    return np.clip(
        np.minimum(1.0, t / max(attack, 1 / RATE))
        * np.minimum(1.0, (duration - t) / max(release, 1 / RATE)),
        0.0, 1.0,
    )


def _filtered_noise(n: int, seed: int, low: float, high: float) -> np.ndarray:
    noise = np.random.default_rng(seed).standard_normal(n)
    sos = butter(3, [low, high], btype="bandpass", fs=RATE, output="sos")
    return sosfilt(sos, noise)


def _tone_sweep(duration: float, start: float, end: float) -> np.ndarray:
    n = int(RATE * duration)
    freq = np.linspace(start, end, n)
    phase = 2 * np.pi * np.cumsum(freq) / RATE
    return np.sin(phase) * _env(n, 0.008, duration * 0.35)


def _zipper(duration: float, seed: int, reverse: bool = False) -> np.ndarray:
    """Procedural zipper foley: slider clacks, dense tooth chatter and fabric drag."""
    n = int(RATE * duration)
    rng = np.random.default_rng(seed)
    t = np.arange(n) / RATE
    progress = t / max(duration, 1e-6)

    # Cloth/fabric drag underneath the teeth: irregular, close-miked friction.
    cloth = _filtered_noise(n, seed + 11, 420, 7200)
    roughness = (
        0.62
        + 0.20 * np.sin(2 * np.pi * 13.0 * t + 0.4)
        + 0.12 * np.sin(2 * np.pi * 29.0 * t + 1.1)
    )
    cloth_gain = (0.055 + 0.035 * progress) if not reverse else (0.09 - 0.035 * progress)
    audio = cloth * roughness * cloth_gain * _env(n, 0.018, 0.045)

    # Individual interlocking teeth produce a fast, uneven metallic/plastic chatter.
    count = max(24, int(duration * 104))
    nominal = n / count
    cursor = int(0.018 * RATE)
    for i in range(count):
        jitter = rng.uniform(-0.19, 0.19) * nominal
        cursor += max(1, int(nominal + jitter))
        if cursor >= n - int(0.035 * RATE):
            break
        tooth_len = int(rng.uniform(0.0022, 0.0048) * RATE)
        end = min(n, cursor + tooth_len)
        length = end - cursor
        x = np.arange(length) / RATE
        decay = np.exp(-x * rng.uniform(850, 1450))
        noise = rng.standard_normal(length) * 0.10
        brightness = 1.0 - progress[min(cursor, n - 1)] if reverse else progress[min(cursor, n - 1)]
        resonant_freq = 2450 + 1050 * brightness + rng.uniform(-220, 220)
        tooth = (
            noise
            + 0.48 * np.sin(2 * np.pi * resonant_freq * x)
            + 0.16 * np.sin(2 * np.pi * (resonant_freq * 1.71) * x)
        ) * decay
        amplitude = rng.uniform(0.24, 0.43)
        audio[cursor:end] += tooth * amplitude

    # The pull tab catches/releases with a short, heavier mechanical clack.
    def slider_clack(position: int, strength: float) -> None:
        length = min(int(0.032 * RATE), n - position)
        if length <= 0:
            return
        x = np.arange(length) / RATE
        transient = rng.standard_normal(length) * np.exp(-x * 210)
        transient += 0.42 * np.sin(2 * np.pi * 930 * x) * np.exp(-x * 115)
        audio[position:position + length] += transient * strength

    slider_clack(int(0.006 * RATE), 0.42)
    slider_clack(n - int(0.038 * RATE), 0.34)
    return audio


def _beep(duration: float, frequency: float, seed: int) -> np.ndarray:
    n = int(RATE * duration)
    t = np.arange(n) / RATE
    tone = np.sin(2 * np.pi * frequency * t) + 0.08 * np.sin(4 * np.pi * frequency * t)
    return tone * _env(n, 0.008, 0.035)


def _plant_seed(seed: int) -> np.ndarray:
    """Soft soil displacement: low body, granular scrape and a few loose grains."""
    duration = 0.42
    n = int(RATE * duration)
    rng = np.random.default_rng(seed)
    t = np.arange(n) / RATE

    # A muted hand/tool contact followed by a short, irregular soil crumble.
    body = _filtered_noise(n, seed + 1, 75, 520) * np.exp(-t * 13.0) * 0.22
    scrape = _filtered_noise(n, seed + 2, 260, 3600)
    movement = np.zeros(n)
    movement_start = int(0.045 * RATE)
    movement_end = int(0.34 * RATE)
    movement[movement_start:movement_end] = (
        scrape[movement_start:movement_end]
        * (0.18 + 0.12 * np.sin(np.linspace(0, np.pi, movement_end - movement_start)))
    )
    for _ in range(13):
        pos = int(rng.uniform(0.055, 0.33) * RATE)
        length = int(rng.uniform(0.004, 0.016) * RATE)
        end = min(n, pos + length)
        x = np.arange(end - pos) / RATE
        grain = _filtered_noise(end - pos, seed + 100 + _, 900, 6500)
        movement[pos:end] += grain * np.exp(-x * rng.uniform(90, 210)) * rng.uniform(0.025, 0.075)

    contact = np.zeros(n)
    click_len = int(0.018 * RATE)
    click = _filtered_noise(click_len, seed + 3, 500, 4200)
    contact[:click_len] = click * np.exp(-np.arange(click_len) / RATE * 240) * 0.28
    return body + movement + contact


def _water_splash(seed: int) -> np.ndarray:
    """Compact pour impact with a liquid body, splash noise and separate droplets."""
    duration = 0.62
    n = int(RATE * duration)
    rng = np.random.default_rng(seed)
    t = np.arange(n) / RATE

    # Main splash: fast broadband onset, then a softer, darker liquid tail.
    onset = _filtered_noise(n, seed + 1, 180, 9800)
    body = _filtered_noise(n, seed + 2, 90, 1450)
    signal = onset * np.exp(-t * 17.0) * 0.24
    signal += body * np.exp(-t * 8.5) * 0.18

    # Droplets are short filtered-noise resonances, not synthetic pitched sweeps.
    for index in range(11):
        pos = int(rng.uniform(0.035, 0.43) * RATE)
        length = int(rng.uniform(0.008, 0.035) * RATE)
        end = min(n, pos + length)
        x = np.arange(end - pos) / RATE
        center = rng.uniform(1100, 5200)
        bandwidth = rng.uniform(500, 1800)
        droplet = _filtered_noise(end - pos, seed + 20 + index,
                                  max(120, center - bandwidth), min(10000, center + bandwidth))
        signal[pos:end] += droplet * np.exp(-x * rng.uniform(65, 150)) * rng.uniform(0.035, 0.085)
    return signal * _env(n, 0.002, 0.12)


def _fan_switch(seed: int) -> np.ndarray:
    """Physical toggle: dry plastic snap followed by a quieter relay contact."""
    duration = 0.16
    n = int(RATE * duration)
    rng = np.random.default_rng(seed)
    signal = np.zeros(n)

    def click(position: int, length_s: float, low: float, high: float, gain: float) -> None:
        length = min(int(length_s * RATE), n - position)
        if length <= 0:
            return
        noise = _filtered_noise(length, int(rng.integers(0, 2**31 - 1)), low, high)
        x = np.arange(length) / RATE
        signal[position:position + length] += noise * np.exp(-x * rng.uniform(170, 330)) * gain

    click(int(0.003 * RATE), 0.026, 350, 7200, 0.46)
    click(int(0.031 * RATE), 0.018, 700, 9800, 0.20)
    # Tiny low mechanical body gives the switch weight without a tonal chirp.
    body = _filtered_noise(n, seed + 7, 95, 430)
    signal += body * np.exp(-np.arange(n) / RATE * 34) * 0.055
    return signal * _env(n, 0.001, 0.055)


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



def _phone_ping(seed: int) -> np.ndarray:
    """Two-part smartphone notification with a soft glassy attack."""
    rng = np.random.default_rng(seed)
    parts = []
    for frequency, duration in ((1180.0, 0.105), (1560.0, 0.145)):
        n = int(RATE * duration)
        t = np.arange(n) / RATE
        partial = np.sin(2 * np.pi * frequency * t) + 0.19 * np.sin(2 * np.pi * frequency * 2.73 * t + 0.2)
        transient = _filtered_noise(n, int(rng.integers(0, 2**31 - 1)), 2400, 9000)
        parts.append((partial * np.exp(-t * 18.0) + transient * np.exp(-t * 65.0) * 0.035) * _env(n, 0.002, 0.045))
    return np.concatenate([parts[0], np.zeros(int(RATE * 0.035)), parts[1]])


def _flashlight_click(seed: int) -> np.ndarray:
    """Close mechanical flashlight switch: firm plastic snap and short body resonance."""
    n = int(RATE * 0.19)
    t = np.arange(n) / RATE
    click = _filtered_noise(n, seed + 1, 650, 8200) * np.exp(-t * 145.0) * 0.42
    body = _filtered_noise(n, seed + 2, 100, 900) * np.exp(-t * 38.0) * 0.11
    pos, length = int(0.026 * RATE), int(0.012 * RATE)
    x = np.arange(length) / RATE
    click[pos:pos + length] += _filtered_noise(length, seed + 3, 1100, 6800) * np.exp(-x * 210) * 0.16
    return (click + body) * _env(n, 0.0008, 0.075)


def _paper_bag_rustle(seed: int) -> np.ndarray:
    """Crumpled paper bag: irregular broad-band folds and dry crackling creases."""
    duration = 0.82
    n = int(RATE * duration)
    rng = np.random.default_rng(seed)
    signal = np.zeros(n)
    bed = _filtered_noise(n, seed + 1, 700, 10500)
    t = np.arange(n) / RATE
    signal += bed * (0.025 + 0.018 * np.sin(2 * np.pi * 3.2 * t) ** 2)
    for index in range(34):
        pos = int(rng.uniform(0.015, duration - 0.035) * RATE)
        length = int(rng.uniform(0.004, 0.026) * RATE)
        end = min(n, pos + length)
        x = np.arange(end - pos) / RATE
        crackle = _filtered_noise(end - pos, seed + 10 + index, 1100, 11500)
        signal[pos:end] += crackle * np.exp(-x * rng.uniform(65, 180)) * rng.uniform(0.035, 0.11)
    return signal * _env(n, 0.006, 0.11)


def _coin_clink(seed: int) -> np.ndarray:
    """Small metal coin drop with a bright strike and inharmonic ringing decay."""
    n = int(RATE * 0.58)
    rng = np.random.default_rng(seed)
    t = np.arange(n) / RATE
    ring = np.zeros(n)
    for frequency, amplitude, decay in ((2480, 0.18, 8.5), (3910, 0.12, 11.0), (5570, 0.075, 14.0), (7130, 0.035, 17.0)):
        phase = rng.uniform(0, 2 * np.pi)
        ring += amplitude * np.sin(2 * np.pi * frequency * t + phase) * np.exp(-t * decay)
    impact = _filtered_noise(n, seed + 1, 900, 11000) * np.exp(-t * 95.0) * 0.24
    secondary = np.zeros(n)
    pos, length = int(0.115 * RATE), int(0.035 * RATE)
    x = np.arange(length) / RATE
    secondary[pos:pos + length] = _filtered_noise(length, seed + 2, 1500, 10500) * np.exp(-x * 95) * 0.10
    return (ring + impact + secondary) * _env(n, 0.0005, 0.18)


def build_candidates(output_dir: Path) -> dict:
    """Generate the existing MVP cues plus four scene-audit S08 interaction cues."""
    specs: list[tuple[str, np.ndarray]] = []
    for direction, reverse in (("open", False), ("close", True)):
        for length, duration in (("short", 0.48), ("long", 1.05)):
            specs.append((
                f"tent_zipper_{direction}_{length}",
                _zipper(duration, 100 + len(specs), reverse),
            ))
    confirm = np.concatenate([
        _beep(0.075, 980, 501),
        np.zeros(int(RATE * 0.045)),
        _beep(0.11, 1320, 502),
    ])
    error = _tone_sweep(0.24, 720, 390)
    def _level_chime(frequency: float, duration: float, seed: int) -> np.ndarray:
        n = int(RATE * duration)
        t = np.arange(n) / RATE
        # Inharmonic upper partials and a natural exponential decay soften the game tone.
        phase = 2 * np.pi * frequency * t
        tone = (
            np.sin(phase)
            + 0.24 * np.sin(phase * 2.01 + 0.2)
            + 0.09 * np.sin(phase * 3.97 + 0.6)
        )
        shimmer = _filtered_noise(n, seed, 3600, 9000) * np.exp(-t * 19.0) * 0.012
        return (tone * np.exp(-t * 5.2) + shimmer) * _env(n, 0.004, 0.035)

    level_up = np.concatenate([
        _level_chime(660, 0.17, 601), np.zeros(int(RATE * 0.028)),
        _level_chime(880, 0.18, 602), np.zeros(int(RATE * 0.028)),
        _level_chime(1320, 0.26, 603),
    ])
    specs.extend([
        ("ui_confirm", confirm), ("ui_error", error), ("level_up", level_up),
        ("plant_seed", _plant_seed(701)),
        ("water_splash", _water_splash(702)),
        ("fan_switch", _fan_switch(703)),
        ("phone_ping", _phone_ping(704)),
        ("flashlight_click", _flashlight_click(705)),
        ("paper_bag_rustle", _paper_bag_rustle(706)),
        ("coin_clink", _coin_clink(707)),
    ])

    assets = []
    for name, audio in specs:
        source = output_dir / f"{name}__oneshot_NEW.wav"
        digest = _write_wav(source, audio)
        assets.append({
            "name": name, "kind": "oneshot", "folder": "sfx",
            "file": source.name, "sha256": digest,
        })

    manifest = {
        "generator": "tool/assets/generate_original_mvp_sfx.py",
        "generator_version": "2.3.0",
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
    manifest_path.write_text(
        json.dumps(manifest, indent=2, ensure_ascii=False) + "\n",
        encoding="utf-8",
    )
    return manifest


def attach_provenance(output_dir: Path) -> int:
    manifest = json.loads(
        (output_dir / "original_mvp_sfx_sources.json").read_text(encoding="utf-8")
    )
    metadata_path = output_dir / "assets_meta.json"
    metadata = json.loads(metadata_path.read_text(encoding="utf-8"))
    records = {
        item.get("file"): item
        for item in metadata.get("audio", [])
        if isinstance(item, dict)
    }
    attached = 0
    for asset in manifest["assets"]:
        qa_file = f"{asset['name']}_oneshot_QA.ogg"
        record = records.get(qa_file)
        if record is None or record.get("status") != "QA":
            raise ValueError(f"Missing QA metadata for {qa_file}")
        if not record.get("sha256"):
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
                f"NEW source SHA-256 {asset['sha256']}; "
                f"QA output SHA-256 {record['sha256']}; "
                f"manifest {manifest['manifest_sha256']}. "
                "Project-owned synthesis; QA only, listening approval pending."
            ),
        }
        attached += 1
    metadata_path.write_text(
        json.dumps(metadata, indent=2, ensure_ascii=False) + "\n",
        encoding="utf-8",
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
