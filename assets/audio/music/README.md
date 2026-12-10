# Original GrowCrafter music

The five original instrumental tracks are procedural compositions generated specifically for this project. Every note, drum transient, pad, bass part and dub echo is synthesized by the repository's Python generators; no third-party samples, loops, soundfonts or external recordings are used.

- Style target: chilled deep house / dub techno / slow house
- Tempo: 100 BPM, 4/4
- Runtime format: OGG Vorbis, 44.1 kHz, stereo; target loudness -18 LUFS / -1.5 dBTP
- Sound palette: restrained kick and percussion, warm sub-bass, analogue-style pads, dub chord stabs and soft delay
- No vocals and no hard drops
- All five tracks have their own section sequence, energy curve, chord path, dub-stab placement and melodic development
- Track lengths intentionally vary from 6:24 to 11:12; they are not copies with a shared fixed arrangement
- Every track opens and closes with a pad-only, beatless transition section for DJ-style crossfades. The lengths of these windows differ by track.
- The build workflow validates each exact duration against its arrangement profile, Vorbis codec, 44.1 kHz stereo and file size under 20 MB. It encodes runtime OGGs from temporary WAV masters.

## Tracks and arrangements

| Runtime file | Duration | Distinct arrangement / character |
|---|---:|---|
| `growcrafter_deep_dub_loop.ogg` | 6:24 | D-minor dub palette; intro, long first groove, breakdown, extended second groove, bridge, third groove and outro |
| `variants/growcrafter_night_shift.ogg` | 7:02 | Late-night E-minor palette; longer pad intro, early bridge, breakdown, second groove, interlude and short third groove |
| `variants/growcrafter_glass_garden.ogg` | 8:00 | Brighter major-seventh harmony; texture prelude, groove, breakdown, second groove, bridge, reprise and long beatless outro |
| `variants/growcrafter_soft_circuit.ogg` | 8:58 | Deeper minor harmony; long groove, short breakdown, second groove, interlude, third groove and extended transition outro |
| `variants/growcrafter_blue_hour.ogg` | 11:12 | Spacious suspended harmony; long intro, multiple groove arcs, two contrasting breakdowns, bridge, reprise and final transition |

The four variants are for playtest variety alongside the original reference track. The arrangements and durations are intentionally different so repeated testing does not play the same structure every time.

Technical validation does not replace human listening approval. Before release, audition each track on phone speakers and headphones, check perceived loudness against SFX, and review the DJ transition windows and final fade.


## Third-party music candidates (not runtime-approved)

The following two Kevin MacLeod / Incompetech MP3s are retained only for comparison and audition. They are deliberately separated from the five original project-generated OGG tracks and are not included in the Flutter runtime asset list:

| Candidate | Duration / profile | License | Status |
|---|---|---|---|
| `candidates/incompetech/Limit-70.mp3` | 5:02, 102.65 BPM, calm/grooving | CC BY 4.0 | Candidate only; attribution required |
| `candidates/incompetech/Secrets-of-the-Schoolyard.mp3` | 2:58, 100 BPM, dark/mysterious | CC BY 4.0 | Candidate only; attribution required |

Required credit strings are preserved in `candidates/incompetech/ATTRIBUTION.txt`. Source pages and commercial-use/attribution notes are in `docs/legal/licenses.md` and `assets/audio-downloads.json`. These tracks must not be copied into runtime or redistributed without the required attribution and an explicit music-selection decision.
