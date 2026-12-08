# Audio assets

## Imported CC0 sound-effect candidates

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
| `water-pouring.ogg` | Watering / pouring water | 12.492 s | OGG Vorbis, mono, 44.1 kHz |
| `water-splash.ogg` | Water splash accent | 4.813 s | OGG Vorbis, mono, 44.1 kHz |

These are imported candidates, not yet final mix-approved. Before wiring them into gameplay, audition on phone speakers and headphones, check perceived loudness against one another, trim only if needed, and confirm the sound character fits the game. Do not play both `click` and `menu-open` for the same UI event. The watering/pouring and splash candidates are now included. Grow-room fan ambience remains optional and not yet included; background music is tracked separately in `assets/audio/music/`.

## Source and verification

- Downloaded through GitHub Actions on 2026-12-08 (run 47957372778).
- Audio metadata checked locally with ffprobe after extracting the archive.
- No paid subscription, one-time purchase, royalty or attribution requirement.
- License record: `docs/licenses.md`.
