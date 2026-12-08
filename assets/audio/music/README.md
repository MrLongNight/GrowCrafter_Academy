# Original GrowCrafter music

`growcrafter_deep_dub_loop.ogg` is an original procedural instrumental composition generated specifically for this project.

- Style target: chilled deep house / dub techno / slow house
- Tempo: 100 BPM, 4/4
- Duration: 4:48.0 (120 bars)
- Runtime format: OGG Vorbis, 44.1 kHz, stereo; target loudness -18 LUFS / -1.5 dBTP
- Key centre / progression: D minor, Dm9 – Bbmaj7 – Fmaj9 – Cadd9
- Sound palette: soft four-on-the-floor kick, muted clap and hats, warm sub-bass, analogue-style pad, dub chord stabs and ping-pong delay
- No vocals, no third-party samples, no external soundfont and no paid music service
- Generated reproducibly by `tools/audio/generate_growcrafter_music.py`; the music workflow validates 288.0 s duration, Vorbis codec, 44.1 kHz stereo and file size under 8 MB. It encodes the runtime OGG from a temporary WAV master

The piece is a first production candidate. It still requires listening on headphones and phone speakers, musical-fit review, loudness comparison with SFX and final loop-seam QA before it is treated as approved for release.

## Additional original playtest soundtrack

Four distinct instrumental variants are generated specifically for GrowCrafter playtesting by `tools/audio/generate_growcrafter_music_variants.py`. They are not third-party downloads: every note, drum transient, pad, bass and dub echo is synthesized in the project generator; no samples, loops, soundfonts or recordings are used.

All tracks share the M8.12 brief: 100 BPM, deep house / dub techno / slow house, restrained four-on-the-floor kick and percussion, warm sub-bass, dub chord stabs with ping-pong delay, analogue-style pads, no vocals and no hard drops. Each is 4:48.0 (120 bars) and is encoded as OGG Vorbis, 44.1 kHz stereo. Every arrangement begins with 8 bars (19.2 seconds) of atmospheric pad only, with no beat, bass or dub stabs; the rhythm then fades in. The final 8 bars (19.2 seconds) return to pad only, with the pad fading away at the end. This leaves clean, beatless transition windows for DJ-style crossfades between tracks. Between these windows are two developed groove sections, a breakdown and a bridge. Chord paths, dub-stab placement and a quiet melodic motif distinguish the four tracks; none is made by repeating one short section.

| Runtime file | Character |
|---|---|
| `variants/growcrafter_night_shift.ogg` | D-minor dub palette, restrained late-night groove |
| `variants/growcrafter_glass_garden.ogg` | Brighter major-seventh harmony, soft floating pads |
| `variants/growcrafter_soft_circuit.ogg` | Deeper minor harmony, sparse syncopated dub stabs |
| `variants/growcrafter_blue_hour.ogg` | Warm suspended harmony, spacious echo phrasing |

The original `growcrafter_deep_dub_loop.ogg` uses the same full-song arrangement structure and remains the fifth, original reference track. All five are original project-generated compositions. The four variants are for playtest variety and still require human listening approval on phone speakers and headphones plus loop-seam and mix QA before release. The build workflow validates duration, codec, sample rate, channels and file size; technical validation is not a substitute for listening approval.
