# Audio assets: SFX, scene audio and samples

This inventory intentionally excludes background music. Music lives separately in `assets/audio/music/`.

## Existing SFX files (40 candidates; not final mix-approved)

| Path | Role | Duration |
|---|---|---:|
| `sfx/ui/ui_click.ogg` | UI click | 0.074 s |
| `sfx/ui/ui_confirm.ogg` | Confirmation | 0.196 s |
| `sfx/ui/ui_cancel.ogg` | Cancel / close | 0.176 s |
| `sfx/ui/ui_error.ogg` | Invalid action | 0.240 s |
| `sfx/ui/ui_popup.ogg` | Dialog / notification | 0.227 s |
| `sfx/ui/ui_menu_open.ogg` | Menu open | 0.320 s |
| `sfx/progression/sfx_level_up.ogg` | Course completion | 0.920 s |
| `sfx/gameplay/sfx_lever_pull.ogg` | Mechanical interaction | 0.490 s |
| `sfx/water/sfx_water_pour.ogg` | Watering / pouring | 12.492 s |
| `sfx/water/sfx_water_splash.ogg` | Splash accent | 4.813 s |

All ten files are CC0-derived candidates, not yet final mix-approved. OGG Vorbis, mono, 44.1 kHz. The water pour is a long recording; trim/use a suitable segment for the interaction rather than firing the full recording as a short one-shot.

## Imported CC0 candidate batch (not yet mix-approved)

The first modular SFX batch is now present in the repository:
- 5 concrete, 5 wood and 5 grass footsteps under `sfx/movement/`.
- 5 light and 3 heavy glass impacts plus 3 soft-fall accents under `sfx/comedy/`.
- 4 door-close variants under `sfx/doors/`.

All 30 files are OGG candidates from the CC0-1.0 indexed Kenney Impact Sounds and RPG Audio packs. The import manifest records upstream filenames, duration and published source hashes: [AUDIO-IMPORT-BACKLOG.md](AUDIO-IMPORT-BACKLOG.md). Byte sizes were checked against the source index and representative Git blobs were read back. Local SHA-256 recomputation, listening review, trimming/normalization and final runtime approval remain open. These files are imported source candidates, not yet wired into gameplay.

## Scene audio / background ambience

`scene-audio/` currently contains only its planning README and zero audio files. This is intentional scaffolding, not a missing or hidden import. The three planned beds, exact gaps, and promotion gate are documented in [scene-audio/README.md](scene-audio/README.md). No runtime scene ambience is currently approved. Audio must be modular for dynamically changing image sequences: device-state beds, optional subtle room-tone beds, and many independent randomized environmental one-shots. Do not build scenes around a single long ambience loop. See [AUDIO-ASSET-MATRIX.md](AUDIO-ASSET-MATRIX.md) for the complete gap matrix, scene pools, naming and randomizer requirements. The [AUDIO-IMPORT-BACKLOG.md](AUDIO-IMPORT-BACKLOG.md) tracks CC0 import candidates and low-animation comedy/Easter-egg event ideas; spoken content is TTS-only. The `scene-audio/` directory plan is not a set of generated audio files.

## Music separation

Background music is maintained independently in `music/`. Five original procedural OGG tracks are in the music root/`variants/`; the two third-party Incompetech MP3s are audition-only candidates in `music/candidates/incompetech/` and require CC BY 4.0 attribution. They are not SFX, not scene ambience, and not runtime-approved. See [music/README.md](music/README.md).

## Samples (not runtime-approved)

- `samples/ui/kenney/`: 5 UI alternatives.
- `samples/progression/kenney/`: 3 short progression/jingle alternatives.
- `samples/progression/opengameart/`: 4 coin/rise progression alternatives.
- `samples/ambience/water/`: 4 water, bubble, splash and loop samples.
- `samples/voices/kitten_tts_2_mini/`: 42 generated bilingual Kitten TTS comparison clips (not runtime-approved).

Samples remain audition-only. Generated TTS auditions are also not runtime-approved. Promote a sample to `sfx/` or `scene-audio/` only after license verification, listening, loudness matching and integration review. See [samples/README.md](samples/README.md) for the Kitten TTS voice comparison naming and format.

## Naming convention

- Lowercase ASCII, snake_case, descriptive role prefix.
- Interaction one-shots: `sfx_<object>_<action>_<nnn>.ogg`.
- Samples: `sample_<category>_<action>_<nnn>.ogg`.
- Stateful equipment beds: `<device>_<state>_loop_<nnn>.ogg` under `scene-audio/equipment/`.
- Continuous scene beds: `amb_<scene>_<source>_loop_<nnn>.ogg` under `scene-audio/beds/`.
- Random environmental events: `amb_<scene>_<event>_<nnn>.ogg` under `scene-audio/events/<scene>/`.
- Use `.ogg` (Vorbis) for runtime unless a documented technical exception exists.
- Keep source/license files beside their sample family. Never mix unreviewed samples into runtime folders.

## Source and QA

The broader source comparison and acquisition notes are maintained in [SOURCE-RESEARCH.md](SOURCE-RESEARCH.md); it is documentation only, not a folder of imported audio.

PixelArtVFX and Uncommon Ear/Freesound runtime candidates are CC0 1.0; source evidence and original license files are retained. Kenney and OpenGameArt samples are CC0 as documented by their source pages and preserved license files. Technical metadata has previously been checked with ffprobe; listening/mix approval is still outstanding.

## HookSounds research candidates (not imported)
Catalog matches for future audition; these are preview metadata only, not downloaded project files and not license-cleared:
- Growroom fan bed: SFX 1635498, "Electric fan running hum" (1:07).
- Indoor room tone: SFX 1605131, "Quiet indoor room tone" (2:30).
- Watering: SFX 1804100, "Pouring water into container" (0:25).
- Water drops: SFX 1804431, "Multiple water droplets splashing" (0:04).
- UI click: SFX 1604201, "Short electronic button click".
- Reward chime: SFX 1797589, "Magical twinkling chime" (0:09).
- Coin/reward accent: SFX 1605470, "Coin drop clink" (0:01).
Before import: audition, obtain an account-authorized download, verify license/plan coverage for the intended commercial game distribution, convert to OGG Vorbis if needed, normalize and run in-game QA. Catalog metadata alone is not proof of license coverage or audio suitability.
