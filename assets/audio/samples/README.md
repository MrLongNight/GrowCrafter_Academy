# Audio sample library

These files are comparison samples only; they are not runtime assets and must not be wired into gameplay before audition and approval.

## UI — Kenney (CC0 1.0)
Source: https://kenney.nl/assets/interface-sounds
- sample_ui_click_001.ogg — 0.10 s
- sample_ui_confirmation_001.ogg — 0.29 s
- sample_ui_error_001.ogg — 0.16 s
- sample_ui_open_001.ogg — 0.15 s
- sample_ui_switch_001.ogg — 0.62 s
License: `ui/kenney/LICENSE.txt`.

## Progression — Kenney (CC0 1.0)
Source: https://kenney.nl/assets/music-jingles
- sample_progression_8bit_001.ogg — 0.44 s
- sample_progression_pizzicato_001.ogg — 0.49 s
- sample_progression_steel_001.ogg — 0.93 s
License: `progression/kenney/LICENSE.txt`. These are short game cues, not soundtrack tracks.

## Water ambience and effects — OpenGameArt (CC0)
Source: https://opengameart.org/content/40-cc0-water-splash-slime-sfx
Author: rubberduck.
- sample_water_bubble_001.ogg — 0.70 s
- sample_water_splash_001.ogg — 1.38 s
- sample_water_splash_002.ogg — 0.72 s
- sample_water_loop_001.ogg — 3.38 s

All samples require listening and mix review. The water loop is a candidate for scene ambience; verify seamless looping before use.

## Progression — OpenGameArt (CC0 1.0)
Source: https://opengameart.org/content/level-up-power-up-coin-get-13-sounds
Author: wobbleboxx. AIFF masters converted to OGG Vorbis at 44.1 kHz.
- sample_progression_coin_001.ogg
- sample_progression_rise_001.ogg
- sample_progression_rise_002.ogg
- sample_progression_rise_003.ogg

## Voice comparison — Kitten TTS 2 Mini (generated)

- 42 generated OGG comparison clips: 7 voice profiles × 2 languages × 3 delivery variants.
- Location: `voices/kitten_tts_2_mini/`.
- Naming: `sample_voice_<language>_<voice_id>_<delivery>.ogg`.
- Format: OGG Vorbis, mono, 44.1 kHz.
- Source WAVs and the full comparison manifest/report are retained in the GitHub Actions artifact.

These are generated voice auditions, not approved dialogue assets. The calm/upbeat variants only change speech speed; Mini does not expose documented true emotion conditioning. The model's separate demo emotion controls must not be assumed to exist in this Mini pipeline.

All samples require listening and mix review before runtime promotion.
