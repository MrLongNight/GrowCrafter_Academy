#!/usr/bin/env python3
"""Generate four arranged, original GrowCrafter dub-house instrumentals.

100 BPM, individually arranged 6:24–11:12 tracks with distinct section maps. All sounds are synthesized; no third-party
samples, loops, soundfonts or external recordings are used.
"""
from pathlib import Path
import math
import wave
import numpy as np
from music_arrangement import BAR_SECONDS, PROFILES, section_at

SR = 44100
BPM = 100.0
BEAT = 60.0 / BPM
BAR = BAR_SECONDS
OUT = Path("game_assets/runtime/audio/music/variants")
OUT.mkdir(parents=True, exist_ok=True)

# The chord paths, dub rhythms and melodic motifs intentionally differ.
TRACKS = [
    ("night_shift", 20261209,
     [[40,52,59,62,64,69], [36,48,55,59,64,67], [43,55,62,66,69,74], [38,50,57,62,64,69]],
     [1.5,3.5], .24, .055, [74,72,69,67,69,72,76,74], 0),
    ("glass_garden", 20261210,
     [[45,57,60,64,67,71], [40,52,59,62,64,69], [43,55,59,62,66,69], [38,50,57,62,64,69]],
     [1.0,2.75], .21, .048, [76,79,78,74,71,74,78,81], 1),
    ("soft_circuit", 20261211,
     [[36,48,55,59,62,65], [41,53,57,60,64,69], [34,46,53,58,60,65], [39,51,58,62,65,69]],
     [1.75,3.0], .22, .052, [72,74,77,76,72,69,71,74], 2),
    ("blue_hour", 20261212,
     [[40,52,55,59,62,66], [35,47,54,57,61,64], [37,49,56,59,64,68], [42,54,57,61,64,69]],
     [1.25,3.25], .20, .050, [78,76,73,71,73,76,80,78], 3),
]


def hz(midi):
    return 440.0 * 2.0 ** ((midi - 69) / 12.0)


def pan(signal, position=0.0):
    angle = (position + 1.0) * math.pi / 4.0
    return np.stack((signal * math.cos(angle), signal * math.sin(angle)), axis=1)


def add(destination, start, signal, gain=1.0, position=0.0):
    if start >= len(destination) or gain == 0:
        return
    if signal.ndim == 1:
        signal = pan(signal, position)
    end = min(len(destination), start + len(signal))
    if end > start:
        destination[start:end] += signal[:end - start] * gain


def chord_for(bar, chords, rotation):
    phrase = bar // 32
    return chords[((bar // 8) + phrase * rotation) % len(chords)]


def render(name, seed, chords, stab_beats, kick_gain, hat_gain, motif, rotation):
    bars = PROFILES[name]["bars"]
    n = int(round(BAR * bars * SR))
    rng = np.random.default_rng(seed)
    mix = np.zeros((n, 2), dtype=np.float64)

    # Soft kick: the arrangement map controls when it enters and leaves.
    length = int(.34 * SR)
    t = np.arange(length) / SR
    kick = np.sin(2 * np.pi * (47 * t + 34 * .055 * (1 - np.exp(-t / .055)))) * np.exp(-t / .112)
    kick += .075 * np.sin(2 * np.pi * 165 * t) * np.exp(-t / .010)
    for bar in range(bars):
        _, kick_level, _, _, _, _ = section_at(bar, name)
        for beat in range(4):
            if bar in (31, 47, 63, 87, 103) and beat == 3:
                continue
            add(mix, int((bar * 4 + beat) * BEAT * SR), kick,
                kick_gain * kick_level * (1.0 if beat else .96))

    # Muted clap: sparse in the intro/breakdown and gradually removed at the end.
    for bar in range(bars):
        _, _, _, drum_level, _, _ = section_at(bar, name)
        for beat in (1, 3):
            if drum_level <= 0 or (bar % 8 == 7 and beat == 3):
                continue
            length = int(.19 * SR)
            t = np.arange(length) / SR
            noise = rng.normal(0, 1, length)
            low = np.zeros(length)
            for i in range(1, length):
                low[i] = low[i - 1] + .20 * (noise[i] - low[i - 1])
            clap = low * np.exp(-t / .055) * .42 + np.sin(2 * np.pi * 178 * t) * np.exp(-t / .03) * .08
            add(mix, int((bar * 4 + beat) * BEAT * SR), clap, .12 * drum_level)

    # Dark offbeat hats, with small phrase-end omissions.
    length = int(.065 * SR)
    t = np.arange(length) / SR
    for eighth in range(bars * 8):
        bar = eighth // 8
        _, _, _, drum_level, _, _ = section_at(bar, name)
        if eighth % 2 == 0 or drum_level == 0 or (bar % 8 == 7 and eighth % 8 == 7):
            continue
        noise = rng.normal(0, 1, length)
        high = np.concatenate(([0.0], np.diff(noise)))
        add(mix, int(eighth * (BEAT / 2) * SR), high * np.exp(-t / .015),
            hat_gain * drum_level, position=(-.18 if eighth % 4 else .18))

    # Warm bass with phrase-end pickups and section-aware dynamics.
    for bar in range(8, bars):
        _, _, bass_level, _, _, _ = section_at(bar, name)
        root = chord_for(bar, chords, rotation)[0]
        events = [(0.0, root, .82, .19), (2.5, root + 7, .34, .085)]
        if bar % 8 in (3, 7) and bass_level > .4:
            events.append((3.5, root + (2 if bar % 8 == 7 else 5), .20, .045))
        for beat, note, duration, gain in events:
            length = int(duration * BAR * SR)
            t = np.arange(length) / SR
            frequency = hz(note)
            envelope = (1 - np.exp(-t / .02)) * np.exp(-t / (duration * BAR * .72))
            bass = (.38 * np.sin(2 * np.pi * (frequency / 2) * t)
                    + .72 * np.sin(2 * np.pi * frequency * t)
                    + .12 * np.sin(4 * np.pi * frequency * t + .2)) * envelope
            add(mix, int((bar + beat / 4) * BAR * SR), bass, gain * bass_level)

    # Slow analogue pad, with a different voicing on each phrase.
    for start_bar in range(0, bars, 8):
        notes = chord_for(start_bar, chords, rotation)
        _, _, _, _, pad_level, _ = section_at(start_bar + 4, name)
        length = 8 * int(BAR * SR)
        t = np.arange(length) / SR
        envelope = np.minimum(1, t / 3.2) * np.minimum(1, (length / SR - t) / 2.4)
        lfo = .86 + .14 * np.sin(2 * np.pi * .047 * t + start_bar * .2)
        pad = np.zeros(length)
        for j, note in enumerate(notes[1:]):
            frequency = hz(note) * (1 + (j - 2) * .0015)
            pad += (.62 * np.sin(2 * np.pi * frequency * t)
                    + .14 * np.sin(4 * np.pi * frequency * t + .3)) / (1 + j * .28)
        pad = pad / 5 * envelope * lfo
        stereo = np.stack((pad * .82, np.roll(pad, int(.014 * SR)) * .82), axis=1)
        add(mix, start_bar * int(BAR * SR), stereo, .105 * pad_level)

    # Dub stabs change placement by section; ping-pong repeats are kept soft.
    stabs = np.zeros((n, 2), dtype=np.float64)
    for bar in range(bars):
        section, _, _, _, _, stab_level = section_at(bar, name)
        chord = chord_for(bar, chords, rotation)
        if section == "intro":
            beats = [3.5] if bar >= PROFILES[name]["beatless_intro"] and bar % 2 == 1 else []
        elif section == "outro_pad":
            beats = []
        elif section in ("breakdown", "breakdown_b"):
            beats = [2.75] if bar % 2 == 1 else []
        elif section == "outro":
            beats = [1.5] if bar % 2 == 0 else []
        elif section in ("bridge", "interlude", "texture"):
            beats = ([1.0, 3.25] if bar % 2 == 0 else [2.5]) if section == "bridge" else ([2.75] if bar % 2 else [])
        else:
            beats = stab_beats if bar % 4 != 3 else [stab_beats[0]]
        for beat in beats:
            start = int((bar + beat / 4) * BAR * SR)
            length = int(.78 * SR)
            t = np.arange(length) / SR
            envelope = (1 - np.exp(-t / .012)) * np.exp(-t / .27)
            tone = np.zeros(length)
            for j, note in enumerate(chord[1:]):
                frequency = hz(note)
                tone += (np.sin(2 * np.pi * frequency * t + j * .13)
                         + .16 * np.sin(4 * np.pi * frequency * t)) / (1 + j * .38)
            add(stabs, start, tone / 4.8 * envelope, .22 * stab_level,
                position=(-.13 if beat < 2 else .13))
    for delay, feedback, swap in [(.48, .38, True), (.96, .22, False), (1.44, .12, True)]:
        offset = int(delay * SR)
        echo = np.zeros_like(stabs)
        echo[offset:] = stabs[:-offset]
        if swap:
            echo = echo[:, ::-1]
        stabs += echo * feedback
    mix += stabs * .72

    # A quiet, track-specific melodic motif appears in later sections,
    # adding identity without turning the music into a lead-heavy dance track.
    for bar in range(0, bars, 4):
        section, _, _, _, _, _ = section_at(bar, name)
        if section not in ("groove_b", "bridge", "groove_c", "reprise", "texture", "interlude"):
            continue
        for step, note in enumerate(motif):
            if step in (2, 6) and bar % 8:
                continue
            beat = step * .5
            start = int((bar * BAR + beat * BEAT) * SR)
            length = int(.42 * SR)
            t = np.arange(length) / SR
            frequency = hz(note)
            env = (1 - np.exp(-t / .018)) * np.exp(-t / .19)
            pluck = (np.sin(2 * np.pi * frequency * t)
                     + .22 * np.sin(2 * np.pi * frequency * 2.01 * t)) * env
            add(mix, start, pluck, .026, position=(-.25 if step % 2 else .25))

    # Gentle saturation, 2-second fade-in/out and safe headroom.
    mix = np.tanh(mix * 1.25) / 1.25
    peak = np.max(np.abs(mix))
    if peak > 0:
        mix *= min(.86 / peak, 1.0)
    fade_n = int(2.0 * SR)
    fade_in = np.linspace(0, 1, fade_n)
    fade_out = np.linspace(1, 0, fade_n)
    mix[:fade_n] *= fade_in[:, None]
    mix[-fade_n:] *= fade_out[:, None]
    mix = np.clip(mix, -.999, .999)

    path = Path(f"growcrafter_{name}.wav")
    with wave.open(str(path), "wb") as output:
        output.setnchannels(2)
        output.setsampwidth(2)
        output.setframerate(SR)
        output.writeframes((mix * 32767).astype("<i2").tobytes())
    print(f"{path}: {len(mix) / SR:.3f}s, {SR}Hz stereo, arranged {bars} bars")


if __name__ == "__main__":
    for track in TRACKS:
        render(*track)
