# GrowCrafter – Audio Asset Matrix

Stand: 10.12.2026. Scope: individual SFX, device sounds, scene ambience and audition samples. Background music is explicitly out of scope.

## Design principle

The game uses dynamically selected image sequences and player-controlled equipment states. Audio must therefore be event-driven and modular; there are no required video clips and no single baked scene soundtrack.

Four playback classes:
1. **Quiet ambience beds**: optional, extremely restrained low-level room/outdoor tone. These establish space only; they must never sound like a busy city recording or dominate the mix. Prefer a few subtle layers (air, distant soft traffic, wind/leaves) over a dense recording.
2. **Ambient event one-shots**: short, independent sounds (single car pass-by, distant voices, bird call, bicycle bell, dog bark, etc.) selected from scene/time/weather-aware pools. Each sound remains a separate asset and is scheduled with generous randomized spacing and cooldowns.
3. **Contextual/gameplay one-shots**: sounds triggered only by explicit game conditions or player actions (e.g. a horn only when a vehicle/NPC situation calls for it, door chime on shop entry, a special Easter-egg cue after its condition is met).
4. **Stateful device beds**: a matching loop/sample for the actual device model and state (fan off/low/medium/high); switched or crossfaded when the player changes state.

**Mix principle:** The default scene should feel almost quiet. No continuously layered traffic chaos, constant horns, dense crowds or generic city-wall recordings. Randomness adds occasional life, not permanent activity. Important scripted events always take precedence over ambient randomness.

## Import backlog and comedy events

The sourcing list and low-animation comedy/Easter-egg event shortlist are maintained in [AUDIO-IMPORT-BACKLOG.md](AUDIO-IMPORT-BACKLOG.md). The first 30 CC0 candidates are now imported at their canonical paths; listening/mix approval and final manifest checks remain open. No voice recordings are to be sourced; all spoken content is reserved for the project's own TTS pipeline.

## Current repository inventory

- 10 pre-existing SFX: 6 UI, 1 progression, 1 lever, 2 water (not yet final mix-approved).
- 30 newly imported CC0 SFX candidates: 15 footsteps, 8 glass impacts, 4 door closes, 3 soft-fall accents (listening/mix approval pending).
- 58 comparison samples: 16 existing CC0 samples plus 42 generated Kitten TTS OGG voice auditions (7 profiles × 2 languages × 3 delivery variants; not runtime-approved).
- 0 approved runtime scene-ambience files.
- 0 dedicated tent zipper, fan model/speed, grow controller, footsteps, door/transition or location ambience files.
- HookSounds search results listed below are **preview candidates only**. They have not been downloaded, imported, auditioned in-game or cleared as runtime assets.

## Missing asset matrix

Priority: P0 = core scene/player interaction; P1 = important atmosphere/feedback; P2 = optional polish.

### Grow tent and apartment

| Priority | Asset group | Required individual files / variations | Trigger |
|---|---|---|---|
| P0 | Tent zipper | open short/long, close short/long; 2–3 takes each | Open/close tent image sequence |
| P0 | Tent fabric | fabric flap/rustle, fabric tension, velcro/fastener peel and attach | Opening, closing, moving tent flap |
| P0 | Apartment footsteps | several left/right step takes on wood/laminate and tile; start/stop/turn if needed | Character walk cycle, surface and animation speed |
| P1 | Apartment doors | handle, latch, door open, door close; apartment entrance and room door | Scene transitions |
| P1 | Apartment room tone | quiet interior air/room tone, distant outside traffic; optional refrigerator/clock as separate events | Home scene, time-of-day profile |
| P1 | Small interactions | chair/furniture creak, drawer/cupboard, placing an object, phone/tablet pickup | Character interaction animations |

### Grow equipment and controller

| Priority | Asset group | Required individual files / variations | Trigger |
|---|---|---|---|
| P0 | Clip/circulation fan | distinct motor/airflow character; off→start, low, medium, high, stop; optional bearing/rattle variant | Fan type, on/off and player-set speed |
| P0 | Inline extractor | distinct deeper motor/airflow; start, low, medium, high, stop; filter/duct resonance as separate layer | Extractor type, state and speed |
| P0 | Fan speed changes | short motor pitch-up/down transition samples for each fan family, not a generic UI beep | Speed control changed |
| P0 | Grow controller | physical button click, rotary encoder detents, confirmation beep, warning beep, relay switch, power-on/off | Controller interaction and alerts |
| P1 | Timer / power | mechanical timer dial, relay click, mains switch on/off | Schedule or manual power change |
| P1 | Carbon filter / duct | airflow through filter, duct resonance, flexible duct movement | Equipment state; subtle under fan bed |
| P1 | LED | power relay, faint electronic power-on/off accent; no artificial buzzing unless visually/technically justified | Lamp on/off |
| P1 | Climate measurement | probe/button press, short measurement confirm, optional warning alert | Thermo-/hygrometer UI interaction |

**Important:** The clip fan, inline extractor and any later fan type must not all reuse one generic fan recording. Each fan family needs its own timbre. Speed states should be separate source recordings where possible; avoid merely changing playback rate of one sample as this also changes pitch unnaturally. The existing rotor animation speed and audio state must stay synchronized.

### Gardening / handling interactions

| Priority | Asset group | Required individual files / variations | Trigger |
|---|---|---|---|
| P0 | Watering | short pour start, sustained pour segments, pour stop, water into soil, runoff/drips; multiple takes | Watering action and duration |
| P1 | Spray / mist | spray trigger, fine mist burst, bottle handling | Plant care |
| P1 | Soil / pots | soil pour, soil scoop, pot set down, pot scrape | Repotting / planting |
| P1 | Nutrients | bottle cap open/close, liquid drops/pour, measuring scoop | Fertilizer action |
| P1 | Pruning / harvest | scissors snips (several variants), stem cut, leaf handling, branch movement | Pruning and harvest animation |
| P1 | Drying / storage | drying net rustle, jar open/close, lid twist, container set down | Post-harvest handling |

### Character movement and travel locations

| Priority | Asset group | Required individual files / variations | Trigger |
|---|---|---|---|
| P0 | Indoor walking | 6–10 short step takes on apartment floor; footsteps must be individual or short non-repeating clusters | Character walk cycle |
| P0 | City pavement | 6–10 step takes on pavement/concrete; distinct from indoor floor | Walk to shop/work/park |
| P1 | Gravel / park path | several gravel and grass step takes | Park/path scenes |
| P1 | Doors / entry | apartment door, shop door, workplace entrance; handle/latch/open/close | Enter/leave location |
| P1 | Clothing / movement | subtle clothing rustle, keys, bag handling | Start/end travel or interaction |

### Scene ambience: independent randomizable samples

Each scene uses a pool of **individual event samples**, not one long fixed loop. Keep optional low-level room tone separate. Each pool should contain multiple distinct takes and should not repeat the same clip back-to-back.

| Scene | Day pool | Night pool | Additional event pool |
|---|---|---|---|
| Apartment | quiet room tone, distant city, occasional building sounds | quieter room tone, distant traffic, rare building/neighbor events | furniture creak, clock, refrigerator/appliance events, window/rain if weather exists |
| Growroom | fan/device state beds, soft room tone, rare water drops | same device-state beds with quieter exterior bleed | fan startup/shutdown/speed change, controller beeps, water drops, tent fabric |
| City street | **Very quiet bed:** soft distant urban air, optionally barely audible far-off traffic. | Near-silent night bed, very distant occasional traffic. | Separate one-shots: one vehicle passing at a time, rare bicycle/bus, distant conversation fragment, crosswalk signal only near crossing. Horns, braking and sirens are **context-triggered**, never routine random filler. |
| City park | **Very quiet bed:** gentle wind/leaves; birds are separate sparse events, not a dense continuous chorus. | Soft night air, light insects/crickets where appropriate. | Separate one-shots: individual bird calls, wing flaps, distant people/children, rare dog bark, bicycle roll-by or ball/playground event. Night pool excludes daytime bird calls unless species/time makes sense. |
| Growshop | room tone/HVAC, door chime, low indistinct customer/staff murmur, footsteps | if open at night: indoor bed only; otherwise exterior transition/closed-door ambience | door open/close, counter/register, product/bag/bottle handling, shelves, paper/plastic rustle |
| Workplace | **TBD once the actual MVP job location is defined**; do not assume warehouse/factory | depends on shift/location | discrete task sounds only after job role and animation are specified |

For city and park, use only a very quiet base layer plus sparse randomized short event pools. Do not use dense 1–5 minute city/park recordings as the default background. Long recordings may be mined for clean individual events only if the license permits editing and the exported segments are independently documented. Every event (car pass, horn, bird, voice, dog, etc.) must be an independently addressable asset with its own metadata and trigger policy.

## Contextual event and NPC interaction system

- Separate `ambient` events (low-priority background life) from `scripted` and `gameplay` events (explicit conditions/actions). They must use separate queues/priorities so random ambience cannot suppress or overwrite authored moments.
- Event definitions should support `eventId`, asset variants, scene/location tags, time/weather conditions, probability or weighted selection, cooldown, once-per-save/once-per-day flags, NPC/vehicle actor requirements, distance/pan, gain range and concurrency group.
- Example: a car horn is eligible only when a vehicle passes close to an NPC/traffic conflict or a defined traffic beat occurs; never spawn it as an arbitrary city ambience sound.
- NPC-to-NPC interactions are authored as small event chains: proximity/visibility + NPC roles/states + cooldown → animation/gesture → optional voice/babble one-shot → reaction. Keep dialogue/babble clips separate from ambience beds and support silent variants.
- Easter eggs are deterministic condition checks (location + time + player action/progress/rare seed) that enqueue a named scripted event. Support one-time playback, save persistence and test overrides; do not make Easter eggs depend on an untestable random chance alone.
- Event chains need cancellation when actors leave, scene changes or the player interrupts; scripted cues may duck ambient one-shots but should not unnecessarily mute device beds.

## Ambient randomizer requirements

- Scene profile key: `sceneId + timeOfDay + optional weather/intensity + equipmentState`.
- Each pool entry has: asset ID, weight, min/max delay, gain range, optional pitch range, concurrency group, cooldown and tags.
- Enforce no immediate same-clip repeat; per-clip cooldown and pool-level spacing.
- Avoid masking speech/important SFX; cap concurrent ambience events and duck them under interaction sounds. Ambient events have lower priority than gameplay, NPC and scripted/Easter-egg events.
- Use small, subtle gain/pitch variation only where it does not distort a recognizable source. Prefer several genuinely different recordings.
- Crossfade only continuous state beds. One-shots remain discrete and are triggered by events.
- On scene change, fade old profile out and new profile in; stop scene-specific events.
- On fan speed change, crossfade/transition to the correct fan-family speed bed; on OFF, play stop-down accent then stop the bed.
- Random selection must be seeded/testable in unit tests; allow deterministic test profiles.
- Audio settings must separately control SFX, device beds and ambience.

## Naming and folder convention

- Interaction one-shots: `assets/audio/sfx/<category>/sfx_<object>_<action>_<nnn>.ogg`
- Stateful equipment beds: `assets/audio/scene-audio/equipment/<device>/<device>_<state>_loop_<nnn>.ogg`
- Continuous scene beds: `assets/audio/scene-audio/beds/amb_<scene>_<source>_loop_<nnn>.ogg`
- Random environmental events: `assets/audio/scene-audio/events/<scene>/amb_<scene>_<event>_<nnn>.ogg`
- Unapproved audition files: `assets/audio/samples/<category>/<source>/sample_<category>_<event>_<nnn>.ogg`
- Lowercase ASCII snake_case, stable three-digit variant index, OGG Vorbis for runtime. Preserve original source file and license evidence outside runtime folders.

## HookSounds preview candidates found (not imported)

| Need | ID | Candidate | Notes |
|---|---:|---|---|
| Tent zipper | 1806799 | Zipper opening and closing 01 | 5 s; inspect whether open and close are separable |
| Tent zipper alt | 1740116 | Quick zipper pull on fabric | 1 s; useful for short take |
| Fan bed A | 1635498 | Electric fan running hum | 1:07; general fan timbre |
| Fan bed B | 1635502 | Steady hum of electric fan | 1:01; possible distinct variant |
| Extractor-like fan | 1683158 | Kitchen extractor fan running | 0:51; only a reference candidate, audition for suitable timbre |
| Controller beep | 1604170 | Short electronic button beep 01 | very short; compare with physical button click |
| Apartment footsteps | 1578909 | Three footsteps on wood | 2 s; short cluster |
| Outdoor footsteps | 1822587 | Walking on loose gravel | 0:37; extract individual steps if allowed |
| City day / general | 1605556 | Busy city street ambience 01 | 1:02; mine event layers if possible |
| City traffic alt | 1605558 | City street traffic ambience 02 | 2:02; night suitability needs audition |
| Park | 1605592 | Busy public park ambience | 1:07; daytime candidate |
| Park night | 1604872 | Nighttime crickets ambience | 2:02; night bed/event candidate |
| Room tone | 1605131 | Quiet indoor room tone | 2:30; general indoor reference |
| Birds / city edge | 1604503 | Birds chirping with distant city hum | 5:09; park/day candidate |
| Growshop retail | 1605576 | Supermarket checkout ambience | 1:01; generic retail reference, not shop-specific |
| Workplace | 1605121 | Quiet office ambience with chatter | 1:50; only if workplace is office-like |

HookSounds entries are catalogue search candidates, not license approvals. No download is made without a selected asset. Verify the signed-in plan's commercial game-use rights and attribution requirements before importing.

## Acceptance checklist

- [ ] Every listed interaction has an explicit game event / animation trigger.
- [ ] Distinct fan families and speed states have distinct audio assets.
- [ ] Footsteps match surface and character animation timing.
- [ ] Day/night scene profiles have separate quiet beds and sparse, independently addressable event pools.
- [ ] Horns, sirens, braking and other attention-grabbing sounds are contextual/scripted, not generic random ambience.
- [ ] NPC-to-NPC event chains and Easter-egg triggers are separate from ambience and are deterministic-testable.
- [ ] Randomizer has cooldown, no-repeat, concurrency and deterministic tests.
- [ ] Every imported file has source, creator, license, download date and edit history.
- [ ] OGG metadata, clipping, loudness, loop seams and mobile playback are checked.
- [ ] Runtime files are auditioned in the actual game mix before status becomes approved.
