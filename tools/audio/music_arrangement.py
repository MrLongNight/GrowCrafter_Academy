"""Arrangement map for the original GrowCrafter playtest music."""
BPM = 100.0
BAR_COUNT = 120
BAR_SECONDS = 60.0 / BPM * 4
DURATION_SECONDS = BAR_COUNT * BAR_SECONDS

# (first bar, exclusive end, name)
SECTIONS = (
    (0, 16, "intro"),
    (16, 48, "groove_a"),
    (48, 64, "breakdown"),
    (64, 88, "groove_b"),
    (88, 104, "bridge"),
    (104, 120, "outro"),
)


def section_at(bar):
    """Return section name and layer levels for a zero-based bar."""
    if not 0 <= bar < BAR_COUNT:
        raise ValueError(f"bar outside arrangement: {bar}")
    for start, end, name in SECTIONS:
        if start <= bar < end:
            offset = bar - start
            if name == "intro":
                pad = 0.34 + 0.28 * min(1.0, offset / 15)
                if offset < 8:
                    return name, 0.0, 0.0, 0.0, pad, 0.0
                ramp = (offset - 7) / 8
                return name, 0.28 * ramp, 0.45 * ramp, 0.22 * ramp, pad, 0.35 * ramp
            if name == "groove_a":
                return name, 1.0, 1.0, 0.9, 0.72, 0.9
            if name == "breakdown":
                build = min(1.0, max(0.0, (offset - 7) / 8))
                return name, 0.22 * build, 0.55, 0.28 * build, 0.95, 0.65
            if name == "groove_b":
                return name, 1.0, 1.0, 1.0, 0.68, 1.0
            if name == "bridge":
                return name, 0.58, 0.72, 0.48, 0.86, 0.78
            if offset < 8:
                fade = 1.0 - offset / 16
                return name, 0.72 * fade, 0.78 * fade, 0.42 * fade, 0.82 * fade, 0.62 * fade
            pad_fade = max(0.0, 1.0 - (offset - 8) / 8)
            return "outro_pad", 0.0, 0.0, 0.0, 0.62 * pad_fade, 0.0
    raise AssertionError("unreachable arrangement section")
