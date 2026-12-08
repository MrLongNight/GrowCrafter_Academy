"""Per-track arrangement maps for original GrowCrafter soundtrack."""
BPM = 100.0
BAR_SECONDS = 60.0 / BPM * 4

# Every track has its own duration, section order and beatless transition windows.
# (first bar, exclusive end, section name)
PROFILES = {
    "deep_dub_loop": {
        "bars": 160, "beatless_intro": 8, "beatless_outro": 8,
        "sections": (
            (0, 16, "intro"), (16, 48, "groove_a"), (48, 64, "breakdown"),
            (64, 104, "groove_b"), (104, 120, "bridge"),
            (120, 144, "groove_c"), (144, 160, "outro"),
        ),
    },
    "night_shift": {
        "bars": 176, "beatless_intro": 12, "beatless_outro": 8,
        "sections": (
            (0, 24, "intro"), (24, 56, "groove_a"), (56, 72, "bridge"),
            (72, 96, "breakdown"), (96, 128, "groove_b"),
            (128, 152, "interlude"), (152, 160, "groove_c"), (160, 176, "outro"),
        ),
    },
    "glass_garden": {
        "bars": 200, "beatless_intro": 8, "beatless_outro": 16,
        "sections": (
            (0, 16, "intro"), (16, 40, "texture"), (40, 72, "groove_a"),
            (72, 96, "breakdown"), (96, 136, "groove_b"),
            (136, 160, "bridge"), (160, 176, "reprise"), (176, 200, "outro"),
        ),
    },
    "soft_circuit": {
        "bars": 224, "beatless_intro": 12, "beatless_outro": 16,
        "sections": (
            (0, 24, "intro"), (24, 64, "groove_a"), (64, 80, "breakdown"),
            (80, 112, "groove_b"), (112, 136, "interlude"),
            (136, 176, "groove_c"), (176, 200, "bridge"), (200, 224, "outro"),
        ),
    },
    "blue_hour": {
        "bars": 280, "beatless_intro": 16, "beatless_outro": 8,
        "sections": (
            (0, 32, "intro"), (32, 72, "groove_a"), (72, 96, "breakdown"),
            (96, 136, "groove_b"), (136, 168, "bridge"),
            (168, 208, "groove_c"), (208, 232, "breakdown_b"),
            (232, 264, "reprise"), (264, 280, "outro"),
        ),
    },
}


def profile_duration(profile):
    return PROFILES[profile]["bars"] * BAR_SECONDS


def section_at(bar, profile="deep_dub_loop"):
    """Return section name and layer levels for a zero-based bar."""
    config = PROFILES[profile]
    bars = config["bars"]
    if not 0 <= bar < bars:
        raise ValueError(f"bar outside {profile} arrangement: {bar}")

    for start, end, name in config["sections"]:
        if start <= bar < end:
            offset = bar - start
            length = end - start
            if name == "intro":
                pad = 0.38 + 0.22 * min(1.0, offset / max(1, length - 1))
                if offset < config["beatless_intro"]:
                    return name, 0.0, 0.0, 0.0, pad, 0.0
                ramp = min(1.0, (offset - config["beatless_intro"] + 1) /
                           max(1, length - config["beatless_intro"]))
                return name, 0.34 * ramp, 0.48 * ramp, 0.25 * ramp, pad, 0.30 * ramp

            if name == "outro":
                remaining = end - bar
                if remaining <= config["beatless_outro"]:
                    pad_fade = max(0.0, remaining / config["beatless_outro"])
                    return "outro_pad", 0.0, 0.0, 0.0, 0.64 * pad_fade, 0.0
                fade_span = max(1, length - config["beatless_outro"])
                fade = (remaining - config["beatless_outro"]) / fade_span
                return name, 0.72 * fade, 0.78 * fade, 0.46 * fade, 0.82 * fade, 0.58 * fade

            if name in ("groove_a", "groove_b", "groove_c", "reprise"):
                # Different energy signatures prevent all groove phases feeling identical.
                levels = {
                    "groove_a": (1.0, 0.94, 0.82, 0.70, 0.82),
                    "groove_b": (0.92, 1.0, 1.0, 0.66, 1.0),
                    "groove_c": (0.82, 0.88, 0.72, 0.78, 0.72),
                    "reprise": (0.74, 0.80, 0.62, 0.90, 0.60),
                }
                kick, bass, drums, pad, stabs = levels[name]
                pulse = 0.90 + 0.10 * ((bar // 4) % 2)
                return name, kick * pulse, bass, drums, pad, stabs

            if name in ("breakdown", "breakdown_b"):
                phase = offset / max(1, length - 1)
                # A soft lift at the tail makes the next section feel earned.
                lift = max(0.0, (phase - 0.68) / 0.32)
                if name == "breakdown_b":
                    return name, 0.10 + 0.28 * lift, 0.30 + 0.38 * lift, 0.12 + 0.32 * lift, 0.96, 0.25 + 0.35 * lift
                return name, 0.12 + 0.24 * lift, 0.38 + 0.30 * lift, 0.14 + 0.28 * lift, 0.96, 0.24 + 0.32 * lift

            if name in ("bridge", "interlude", "texture"):
                if name == "bridge":
                    return name, 0.48, 0.68, 0.38, 0.90, 0.62
                if name == "interlude":
                    return name, 0.18, 0.42, 0.16, 1.0, 0.32
                return name, 0.32, 0.54, 0.24, 1.0, 0.44

    raise AssertionError("unreachable arrangement section")
