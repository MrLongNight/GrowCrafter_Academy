# Scene audio / ambience — planned runtime directory

<badge>Empty by design — no approved audio files yet</badge>

This directory is reserved for continuous environmental beds and seamless device-state loops. It is intentionally separate from one-shot gameplay SFX (`../sfx/`), audition-only samples (`../samples/`) and background music (`../music/`). At the current repository audit there are **zero** OGG/WAV files here. The README is a specification, not an audio asset.

## Planned ambience beds

| Planned file | Intended role | Current status |
|---|---|---|
| `beds/amb_growroom_fan_loop.ogg` | Very quiet, steady ventilation/fan room tone | Missing; source and loop not approved |
| `beds/amb_growroom_roomtone_loop.ogg` | Subtle indoor room tone, distant electrical/air movement | Missing; source and loop not approved |
| `beds/amb_water_drips_loop.ogg` | Optional sparse water drips for suitable growroom scenes | Missing; optional |

## Separate one-shot events

Traffic pass-bys, horns, birds, footsteps, dogs, shop bells and comedic NPC events are **not** stored as continuous scene beds. They belong in individually addressable event/SFX pools and fire only under defined scene/gameplay triggers. Sirens, horns and braking are contextual/scripted, never generic random ambience. Speech is TTS-only and is not sourced here.

## HookSounds research candidates — preview only

- Fan/ventilation: SFX 1635498, 1:07.
- Quiet room tone: SFX 1605131, 2:30.
- Water drops: SFX 1804431, 0:04.

These catalog candidates have not been downloaded, license-cleared, loop-edited or approved. A preview description does not prove a seamless loop or commercial game license. Do not treat them as present assets.

## Promotion gate

A file may be added here only after its individual source/license is documented, the clip is downloaded and technically inspected, loop seams are auditioned, loudness is matched at very low gameplay level, and the final filename is recorded in `../README.md` and `../AUDIO-ASSET-MATRIX.md`. Until then this folder remains intentionally empty.
