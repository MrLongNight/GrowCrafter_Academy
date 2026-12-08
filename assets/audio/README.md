# Audio assets

## PixelArtVFX game SFX candidates

Source: PixelArtVFX, https://pixelartvfx.com/free-assets/sounds/  
Archive: https://pixelartvfx.com/sfx-library/packs/all-sfx.zip  
License: CC0 1.0 Universal. The full license and source README are retained in this folder.

| File | Intended MVP use | Duration | Format |
|---|---|---:|---|
| `click.ogg` | Generic UI click | 0.074 s | OGG Vorbis, mono, 44.1 kHz |
| `confirm.ogg` | Confirm / successful interaction | 0.196 s | OGG Vorbis, mono, 44.1 kHz |
| `cancel.ogg` | Cancel / close action | 0.176 s | OGG Vorbis, mono, 44.1 kHz |
| `error.ogg` | Invalid action / error feedback | 0.240 s | OGG Vorbis, mono, 44.1 kHz |
| `popup.ogg` | Open a small dialog / notification | 0.227 s | OGG Vorbis, mono, 44.1 kHz |
| `level-up.ogg` | Course completion / level-up cue | 0.920 s | OGG Vorbis, mono, 44.1 kHz |
| `menu-open.ogg` | Open a menu | 0.320 s | OGG Vorbis, mono, 44.1 kHz |
| `lever-pull.ogg` | Mechanical switch / device interaction | 0.490 s | OGG Vorbis, mono, 44.1 kHz |

## Uncommon Ear / Freesound water SFX candidates

Both recordings are marked CC0 1.0 on Uncommon Ear; no attribution is required. The source recordings are converted to OGG for runtime use.

| File | Intended MVP use | Source duration | Format |
|---|---|---:|---|
| `water-pouring.ogg` | Watering / pouring water | 12.492 s | OGG Vorbis, mono, 44.1 kHz |
| `water-splash.ogg` | Water splash accent | 4.813 s | OGG Vorbis, mono, 44.1 kHz |

Sources: [Water pouring by lolamadeus](https://uncommonear.com/creators/lolamadeus) (track `fd-c7ba268e0d`; creator catalog lists all 21 tracks as CC0) and [Water splash by blukotek](https://uncommonear.com/t/fd-728880493e/water-splash-by-blukotek) (CC0 1.0; Freesound source ID 269271).

The water-pouring recording is 12.5 seconds and should be auditioned and trimmed to the actual watering action; do not automatically play the full recording as a short one-shot. Uncommon Ear rates the water-splash recording as fair quality, so it remains a replaceable candidate.

## Additional source candidates

A small shortlist from Kenney and OpenGameArt is stored under [assets/audio/candidates](candidates/README.md). These files are deliberately separate from runtime SFX; they are not yet auditioned or approved. See the candidate README for file roles, durations and individual source pages.

## Review status

All imported cues are candidates, not yet final mix-approved. Before wiring them into gameplay, audition on phone speakers and headphones, check perceived loudness against one another, trim only if needed, and confirm the sound character fits the game. Do not play both `click` and `menu-open` for the same UI event. Grow-room fan ambience is deliberately omitted from the MVP; background music is tracked separately in `assets/audio/music/`.

## Source and verification

- PixelArtVFX source archive downloaded/imported through GitHub Actions on 2026-12-08 (run 47957372778).
- Uncommon Ear water recordings fetched and converted through GitHub Actions run 47958503698 on 2026-12-08; output validated as OGG Vorbis, 44.1 kHz mono.
- Audio metadata checked with ffprobe.
- No paid subscription, one-time purchase or royalty requirement; CC0 cues do not require attribution.
- License records: `docs/licenses.md`.
