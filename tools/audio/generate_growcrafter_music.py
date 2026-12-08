#!/usr/bin/env python3
"""Generate the primary original GrowCrafter soundtrack as a complete song."""
from generate_growcrafter_music_variants import render

# Original D-minor / Bb-major / F-major / C progression, arranged with the
# shared 120-bar intro, breakdown, bridge and outro structure.
render(
    "deep_dub_loop",
    20261208,
    [
        [38, 50, 57, 60, 64, 69],  # Dm9
        [34, 46, 53, 57, 60, 64],  # Bbmaj7
        [41, 53, 60, 64, 67, 72],  # Fmaj9
        [36, 48, 55, 62, 64, 67],  # Cadd9
    ],
    [1.5, 3.5],
    .24,
    .055,
    [69, 72, 74, 77, 76, 74, 72, 69],
    0,
)
