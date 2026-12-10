# GrowCrafter – Audio Import Backlog

Stand: 10.12.2026. This is the sourcing/import manifest for the first CC0 SFX batch. No voices or dialogue recordings are included; all character speech is reserved for the project's own TTS pipeline.

## Import source and license

- Search index: https://github.com/Mcamento8/open-game-sfx-index
- Source index: https://github.com/Mcamento8/open-game-sfx-index/blob/main/index.json
- Source/license register: https://github.com/Mcamento8/open-game-sfx-index/blob/main/SOURCES.md
- License declaration: CC0-1.0 for indexed audio. Preserve the individual Kenney source pack URL and SHA-256 from the index in the import record.
- Main sound-effect pack used below: https://kenney.nl/assets/impact-sounds
- Important: the index is a third-party aggregation. The imported source file sizes were checked against the index and the repository blob IDs were checked after commit. The upstream SHA-256 values are retained in the source index; a separate local SHA-256 recomputation and listening review are still outstanding. Do not copy any voiceover packs.

## CC0 candidates mapped to canonical runtime paths

All 30 entries below are now imported as OGG files from the CC0-indexed Kenney Impact Sounds and RPG Audio packs. The 26 Impact Sounds files and 4 RPG Audio door-close files are stored at the canonical paths shown.

| Canonical path | Upstream file | Duration | Intended use |
|---|---|---:|---|
| assets/audio/sfx/movement/sfx_footstep_concrete_001.ogg | footstep_concrete_000.ogg | 0.106 s | Pavement step variant 1 |
| assets/audio/sfx/movement/sfx_footstep_concrete_002.ogg | footstep_concrete_001.ogg | 0.108 s | Pavement step variant 2 |
| assets/audio/sfx/movement/sfx_footstep_concrete_003.ogg | footstep_concrete_002.ogg | 0.113 s | Pavement step variant 3 |
| assets/audio/sfx/movement/sfx_footstep_concrete_004.ogg | footstep_concrete_003.ogg | 0.110 s | Pavement step variant 4 |
| assets/audio/sfx/movement/sfx_footstep_concrete_005.ogg | footstep_concrete_004.ogg | 0.114 s | Pavement step variant 5 |
| assets/audio/sfx/movement/sfx_footstep_wood_001.ogg | footstep_wood_000.ogg | 0.250 s | Apartment wood step 1 |
| assets/audio/sfx/movement/sfx_footstep_wood_002.ogg | footstep_wood_001.ogg | 0.252 s | Apartment wood step 2 |
| assets/audio/sfx/movement/sfx_footstep_wood_003.ogg | footstep_wood_002.ogg | 0.251 s | Apartment wood step 3 |
| assets/audio/sfx/movement/sfx_footstep_wood_004.ogg | footstep_wood_003.ogg | 0.252 s | Apartment wood step 4 |
| assets/audio/sfx/movement/sfx_footstep_wood_005.ogg | footstep_wood_004.ogg | 0.248 s | Apartment wood step 5 |
| assets/audio/sfx/movement/sfx_footstep_grass_001.ogg | footstep_grass_000.ogg | 0.778 s | Park grass step 1 |
| assets/audio/sfx/movement/sfx_footstep_grass_002.ogg | footstep_grass_001.ogg | 0.674 s | Park grass step 2 |
| assets/audio/sfx/movement/sfx_footstep_grass_003.ogg | footstep_grass_002.ogg | 0.692 s | Park grass step 3 |
| assets/audio/sfx/movement/sfx_footstep_grass_004.ogg | footstep_grass_003.ogg | 0.669 s | Park grass step 4 |
| assets/audio/sfx/movement/sfx_footstep_grass_005.ogg | footstep_grass_004.ogg | 0.590 s | Park grass step 5 |
| assets/audio/sfx/comedy/sfx_window_glass_impact_light_001.ogg | impactGlass_light_000.ogg | 0.210 s | Glass hit / first crack accent |
| assets/audio/sfx/comedy/sfx_window_glass_impact_light_002.ogg | impactGlass_light_001.ogg | 0.210 s | Glass hit variant |
| assets/audio/sfx/comedy/sfx_window_glass_impact_light_003.ogg | impactGlass_light_002.ogg | 0.210 s | Glass hit variant |
| assets/audio/sfx/comedy/sfx_window_glass_impact_light_004.ogg | impactGlass_light_003.ogg | 0.210 s | Glass hit variant |
| assets/audio/sfx/comedy/sfx_window_glass_impact_light_005.ogg | impactGlass_light_004.ogg | 0.210 s | Glass hit variant |
| assets/audio/sfx/comedy/sfx_window_glass_impact_heavy_001.ogg | impactGlass_heavy_000.ogg | 0.241 s | Glass break / heavier impact layer |
| assets/audio/sfx/comedy/sfx_window_glass_impact_heavy_002.ogg | impactGlass_heavy_001.ogg | 0.429 s | Glass break / heavier impact layer |
| assets/audio/sfx/comedy/sfx_window_glass_impact_heavy_003.ogg | impactGlass_heavy_002.ogg | 0.247 s | Glass break / heavier impact layer |
| assets/audio/sfx/doors/sfx_door_close_001.ogg | doorClose_1.ogg | 0.675 s | Door close variant 1 |
| assets/audio/sfx/doors/sfx_door_close_002.ogg | doorClose_2.ogg | 0.612 s | Door close variant 2 |
| assets/audio/sfx/doors/sfx_door_close_003.ogg | doorClose_3.ogg | 0.714 s | Door close variant 3 |
| assets/audio/sfx/doors/sfx_door_close_004.ogg | doorClose_4.ogg | 0.603 s | Door close variant 4 |
| assets/audio/sfx/comedy/sfx_soft_fall_001.ogg | impactSoft_medium_000.ogg | 0.118 s | Soft comic stumble/fall accent |
| assets/audio/sfx/comedy/sfx_soft_fall_002.ogg | impactSoft_medium_001.ogg | 0.183 s | Soft comic stumble/fall accent |
| assets/audio/sfx/comedy/sfx_soft_fall_003.ogg | impactSoft_medium_002.ogg | 0.135 s | Soft comic stumble/fall accent |

Upstream directory for these files: https://raw.githubusercontent.com/Mcamento8/open-game-sfx-index/main/audio/<pack>/<filename>. The original index records per-file SHA-256 values; copy those into the final asset manifest when importing.

## Import status – 10.12.2026

- <badge>Imported</badge> 30/30 OGG files committed to `main` in commit `2ccfe1af991de9fcfb43fe6827aa14eeffba832e`.
- Runtime candidates now present: 5 concrete footsteps, 5 wood footsteps, 5 grass footsteps, 5 light glass impacts, 3 heavy glass impacts, 4 door-close variants and 3 soft-fall accents.
- Source licence declaration: CC0-1.0; source pack URLs and published SHA-256 values are recorded in the upstream index. Downloaded byte sizes matched the index, and three representative repository blobs were fetched back and matched their created Git blob IDs.
- Still pending before runtime promotion: recompute SHA-256 locally, listen to every clip, normalize/trim where appropriate, and update the final asset manifest with approval status. Import does not mean the clips are already wired into gameplay.
- HookSounds candidates remain preview-only and are not downloaded; a specific user selection is required before requesting a commercial-library download.

## Comedy / Easter-egg event shortlist

These are sound needs and event designs, not claims that a matching file is already available.

| Event ID | Low-animation implementation | Required audio layers | TTS pairing / condition |
|---|---|---|---|
| COMEDY_DOG_POO_STEP | Character foot stops; tiny shoe-lift / disgust pose | wet squelch + sticky shoe peel; optional flies buzz | TTS reaction only after foot-contact trigger |
| COMEDY_BALL_WINDOW | Reuse ball sprite + one window crack/broken overlay | kick thump + glass hit/shatter + ball bounce | NPC reaction line via TTS; only if ball trajectory intersects window |
| COMEDY_BIRD_FLYBY | One small bird PNG sequence crossing foreground | wing flutter + 1–2 chirps | No voice needed; random park/street flyby |
| COMEDY_PIGEON_SCATTER | Reuse 2–3 bird sprites, quick takeoff frames | collective wing flutter + feet flutter | Trigger when player/NPC approaches flock |
| COMEDY_SWING_SQUEAK | One swing image with 2–3 position frames | short chain/seat creak | Park idle event; sparse and distance attenuated |
| COMEDY_SKATEBOARD_PASS | Small skateboard sprite crosses foreground | wheels roll + one pavement clack | Rare park/street event |
| COMEDY_TRASH_BIN_CLANG | Lid rotates once; no character animation required | hollow metal lid clang + short rattle | Trigger when NPC bumps bin / wind gust event |
| COMEDY_BAG_SPILL | Reuse bag sprite; 2–3 tiny item sprites scatter | bag rustle + several object clatters | NPC bump / stumble chain |
| COMEDY_SLIP_RECOVER | 2-frame foot skid + one recovery pose | shoe skid + soft body thud + cloth rustle | NPC pathing stumble, never frequent |
| COMEDY_DOG_BARK_STARTLE | Reuse dog idle sprite + 2-frame jump | single bark + collar jingle + paws | Dog notices bicycle/player or sudden noise |
| COMEDY_SHOP_DOOR_BELL | Existing door animation | door movement + bell chime | Shop entry only |
| COMEDY_CASH_REGISTER | Existing counter interaction | drawer clack + register ding | Purchase / checkout only |

### Design constraints

- Keep all effects short, individually addressable and separate from any TTS line.
- No voice clips, dialogue samples, crowd chatter or spoken ambience are to be imported.
- Use one or two simple PNG overlays/short sequences per gag; prioritize reusing existing character, ball, dog, bird, bin and shop assets.
- Each gag must have a clear trigger, cooldown, concurrency group and optional once-per-save/once-per-day flag.
- Avoid real-world injury or destruction consequences: e.g. a broken window is a harmless cartoon gag with a repair/cleanup beat.
- Keep rare events genuinely rare; the joke should not become repetitive background noise.

## HookSounds preview candidates (not downloaded)

The following are search results only. The signed-in account must explicitly choose the individual sound/version before a HookSounds download link is requested.

| Need | HookSounds ID | Catalogue title |
|---|---:|---|
| Single quiet car pass-by | 1821827 | Car passing by on quiet road 02 |
| Distant single horn | 1820986 | Distant car horn honk |
| Single dog bark | 1620631 | Single dog bark indoors |
| Soft fall on leaves | 1745233 | Body fall on dry leaves 01 |
| Muffled fall impact | 1745215 | Muffled body fall impact |
| Playground swing creak | 1803928 | Repetitive swinging creak |
| Shop/register bell | 1801516 | Single cash register bell chime |
| Indoor footsteps | 1578909 | Three footsteps on wood |
| Quiet park/city birds bed | 1604503 | Birds chirping with distant city hum |
| Quiet morning city birds bed | 1605540 | Morning birds in quiet city |

No HookSounds file is approved for import yet. Preview candidates must be auditioned and the signed-in plan's commercial game-use rights and attribution terms verified before import.
