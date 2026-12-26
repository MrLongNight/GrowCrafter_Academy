# Dependency and Asset Licenses

Maintain this file before adding dependencies or third-party assets.

| Item | License | Commercial use | Attribution/notes |
|---|---|---|---|
## Direct dependencies (locked versions)

Versions are read from `pubspec.lock`. This table covers the direct main and development dependencies; it is not yet a complete inventory of every transitive package bundled by Flutter.

| Package | Locked version | Scope | License |
|---|---:|---|---|
| `audioplayers` | 6.8.1 | Runtime | MIT |
| `collection` | 1.19.1 | Runtime | BSD-3-Clause |
| `flame` | 1.38.2 | Runtime | MIT |
| Flutter SDK | SDK | Runtime | BSD-3-Clause (Flutter framework notices) |
| `flutter_local_notifications` | 23.2.0 | Runtime | BSD-3-Clause |
| `flutter_riverpod` | 3.5.0 | Runtime | MIT |
| `intl` | 0.20.3 | Runtime | BSD-3-Clause |
| `logging` | 1.3.0 | Runtime | BSD-3-Clause |
| `material_ui` | 1.12.0 | Runtime | BSD-3-Clause |
| `meta` | 1.19.0 | Runtime | BSD-3-Clause |
| `path_provider` | 2.1.6 | Runtime | BSD-3-Clause |
| `fake_async` | 1.3.3 | Development | Apache-2.0 |
| Flutter Test SDK | SDK | Development | BSD-3-Clause (Flutter SDK notices) |
| `very_good_analysis` | 11.1.0 | Development | MIT |

Package license pages: [audioplayers](https://pub.dev/packages/audioplayers/license), [collection](https://pub.dev/packages/collection/license), [flame](https://pub.dev/packages/flame/license), [flutter_local_notifications](https://pub.dev/packages/flutter_local_notifications/license), [flutter_riverpod](https://pub.dev/packages/flutter_riverpod/license), [intl](https://pub.dev/packages/intl/license), [logging](https://pub.dev/packages/logging/license), [material_ui](https://pub.dev/packages/material_ui/versions/1.12.0/license), [meta](https://pub.dev/packages/meta/license), [path_provider](https://pub.dev/packages/path_provider/license), [fake_async](https://pub.dev/packages/fake_async/license), [very_good_analysis](https://pub.dev/packages/very_good_analysis/license).

**Still open:** Audit all transitive locked packages against their package metadata and ensure their notices are included in the eventual Android distribution. The table above deliberately does not pretend to be that full transitive audit.

| Incompetech / Kevin MacLeod music review candidates (Limit 70 and Secrets of the Schoolyard MP3s under `game_assets/archive/old_assets/audio/music/candidates/incompetech/`) | CC BY 4.0 | Yes, commercial use with attribution | Official track pages: https://incompetech.com/music/royalty-free/index.html?Search=Search&isrc=USUAN1900042 and https://incompetech.com/music/royalty-free/index.html?Search=Search&isrc=USUAN1500013 . Required credit strings retained in `game_assets/archive/old_assets/audio/music/candidates/incompetech/ATTRIBUTION.txt`. Comparison-only; no candidate has been promoted to runtime music. |
| Kenney Interface Sounds review candidates (5 OGG files under `game_assets/archive/old_assets/audio/samples/ui/kenney/`) | CC0 1.0 Universal | Yes | Creator: Kenney. Official source: https://kenney.nl/assets/interface-sounds . Upstream license text retained at `game_assets/archive/old_assets/audio/samples/ui/kenney/LICENSE.txt`. Transport mirror: https://github.com/ETdoFresh/kenney.nl/tree/master/kenney_interfacesounds . Candidate-only; not runtime-approved. |
| Kenney Music Jingles review candidates (3 OGG files under `game_assets/archive/old_assets/audio/samples/progression/kenney/`) | CC0 1.0 Universal | Yes | Creator: Kenney. Official source: https://kenney.nl/assets/music-jingles . Upstream license text retained at `game_assets/archive/old_assets/audio/samples/progression/kenney/LICENSE.txt`. Transport mirror: https://github.com/ETdoFresh/kenney.nl/tree/master/kenney_musicjingles . Candidate-only; not background music and not runtime-approved. |
| OpenGameArt water/splash review candidates (4 OGG files under `game_assets/archive/old_assets/audio/samples/ambience/water/`) | CC0 1.0 Universal | Yes | Author: rubberduck. Source pack: https://opengameart.org/content/40-cc0-water-splash-slime-sfx . Four files selected from the 40-file pack; no realistic watering-can pour. Candidate-only; not runtime-approved. |
| OpenGameArt level-up review candidates (4 OGG files under `game_assets/archive/old_assets/audio/samples/progression/opengameart/`) | CC0 1.0 Universal | Yes | Author: wobbleboxx. Source pack: https://opengameart.org/content/level-up-power-up-coin-get-13-sounds . AIFF masters converted to OGG Vorbis at 44.1 kHz. Candidate-only; not runtime-approved. |
| Uncommon Ear / Freesound water SFX (`water-pouring.ogg`, `water-splash.ogg`) | CC0 1.0 Universal | Yes | Water pouring by lolamadeus (12.49 s; Uncommon Ear track `fd-c7ba268e0d`, creator catalog identifies all 21 tracks as CC0) and Water splash by blukotek (4.8 s; track `fd-728880493e`, CC0; Freesound source ID 269271). Source pages: https://uncommonear.com/creators/lolamadeus and https://uncommonear.com/t/fd-728880493e/water-splash-by-blukotek . Downloaded and converted 2026-12-08 via GitHub Actions run 47958503698; output validated as OGG Vorbis 44.1 kHz mono. Provisional pending in-game listening/mix QA. |
| Four additional original GrowCrafter playtest music variants (`game_assets/runtime/audio/music/variants/*.ogg`) | Original project-generated audio; no third-party samples, loops, recordings or soundfonts | Project use is free; no subscription, royalty or attribution | Generated deterministically from the in-repository synthesizer `tools/audio/generate_growcrafter_music_variants.py`; four distinct 100 BPM deep-house / dub-techno instrumentals, each 288.0 s (120 bars), OGG Vorbis 44.1 kHz stereo; arrangements include intro, groove development, breakdown, bridge and outro. No external audio source or third-party asset license applies. Human listening and loop/mix approval remain required before release. |
| Original GrowCrafter procedural music (generated by `tools/audio/generate_growcrafter_music.py`) | Original project-generated audio; no third-party sample or soundfont license | Project use is free; no subscription, royalty or attribution | Generated deterministically from oscillators and synthesized noise for this repository. No third-party recordings or loops are used. Built and validated by the music workflow: 288.0 s (120 bars), OGG Vorbis 44.1 kHz stereo, under 8 MB. Requires final listening/mix approval before release. |
| PixelArtVFX game SFX (selected OGG cues: click, confirm, cancel, error, popup, level-up, menu-open, lever-pull) | CC0 1.0 Universal | Yes | Public-domain dedication; attribution not required. Source: https://pixelartvfx.com/free-game_assets/runtime/sounds/ . Original archive: https://pixelartvfx.com/sfx-library/packs/all-sfx.zip . License text stored at `game_assets/archive/old_assets/audio/sfx/PIXELARTVFX-CC0-LICENSE.txt`; source README at `game_assets/archive/old_assets/audio/sfx/PIXELARTVFX-README.txt`. Download/import verified 2026-12-08 via GitHub Actions run 47957372778; SHA-256 checksums of all imported OGGs in `game_assets/audio/sfx/assets_meta.json` verified via `tool/assets/verify_audio_checksums.py`. Imported cues are provisional pending in-game audition and mix QA. |
| Quaternius Ultimate Modular Men & Women Packs (10 CC0 source GLBs under `tools/character_factory/cc0_sources/`, compiled into `game_assets/runtime/characters/modular_humanoid_v1.glb`) | CC0 1.0 Universal | Yes | Author: Quaternius (Tomás Laulhé). Official pack pages: https://quaternius.com/packs/ultimatemodularcharacters.html and https://quaternius.com/packs/ultimatemodularwomen.html . Verified CC0-1.0 snapshot mirror (`trebeljahr/quaternius-showcase`, December 2022, predating QAL); provenance recorded in `tools/character_factory/cc0_sources/QUATERNIUS-CC0-LICENSE.md`. |
| Quaternius Universal Animation Library [Standard] (`tools/character_factory/cc0_sources/ual/AnimationLibrary_Godot_Standard.gltf/.bin`, retargeted into `game_assets/runtime/characters/modular_humanoid_v1.glb`) | CC0 1.0 Universal | Yes | Author: Quaternius (Tomás Laulhé) & Gonzalo Furnier. Official pack page: https://quaternius.com/packs/universalanimationlibrary.html . Verified CC0-1.0 Standard glTF distribution (`J-Ponzo/gltf-universal-animation-library`); provenance recorded in `tools/character_factory/cc0_sources/QUATERNIUS-CC0-LICENSE.md`. |

| ACE-Step 1.5 / `audiohacking/acestep-action` radio-generation toolchain | Action source: MIT; ACE-Step source repository states MIT. **Model-weight grant remains unresolved for release evidence:** the Hugging Face weights repository did not expose a standalone LICENSE during this audit; a maintainer discussion reply states commercial use is permitted, but a separate later issue still requests explicit written clarification. Generated music remains QA-only pending project legal review and originality/listening QA. |

| 30 additional SFX in `game_assets/audio/sfx/` (15 footsteps, 8 glass impacts, 4 door closers, 3 soft-fall cues; older docs attributed them to Kenney) | **Unverified / unresolved** | Not cleared | The current `game_assets/archive/old_assets/audio-downloads.json` does not record an imported source pack matching these files; the Kenney Interface Sounds entry is explicitly candidate-only and not imported. No per-file provenance/license mapping is present. Keep all 30 QA-only until their actual source and license are evidenced. |

## Generated image rights – NebulaCafe / Game Asset Studio

Review date: **2026-12-10**. The [current NebulaCafe Terms of Service](https://nebulacafe.studio/terms), updated 2026-12-10, say users own outputs generated by its AI models, subject to the Terms and applicable law. The Terms also state that similar outputs may be produced for other users. They do not provide a separate SPDX license or a clearly itemized standalone commercial-game license. They also disclaim all warranties, explicitly including non-infringement, and make the user responsible for reviewing and validating outputs.

**Project decision:** this is useful evidence of the provider's ownership wording, but it does not replace the project owner's explicit acceptance requested in K11, nor does it guarantee that each output is free of third-party rights. All Game Asset Studio records therefore remain `licenseVerified: false` and visually `draft` until the project owner confirms acceptance and the images pass visual review.

## ACE-Step 1.5 / generation toolchain license review

Reviewed 2026-12-18. The `audiohacking/acestep-action` repository includes an MIT license for the action code. The ACE-Step 1.5 source repository states MIT, but its model-weight repository did not expose a standalone license file during this review. A maintainer response in the Hugging Face discussion says commercial use is allowed and that an MIT license for weights would be added; a separate open issue still requests explicit clarification for weights and generated output. Therefore this is recorded as a **license evidence gap**, not as a confirmed project release clearance. Do not promote generated ACE-Step tracks to `_OK` or runtime until the project owner/legal review accepts the evidence and each track passes originality and listening QA.

Sources: [ACE-Step 1.5 source repository](https://github.com/ACE-Music/ACE-Step-1.5), [ACE-Step weights discussion #27](https://huggingface.co/ACE-Music/Ace-Step1.5/discussions/27), [ACE-Step weights clarification issue #1392](https://github.com/ACE-Music/ACE-Step-1.5/issues/1392), [audiohacking action repository and MIT license](https://github.com/audiohacking/acestep-action).

## PixelArtVFX CC0 terms re-check

Re-checked on **2026-12-10** against the provider's [Terms of Service](https://pixelartvfx.com/terms/), [CC0 Game State sounds](https://pixelartvfx.com/free-game_assets/runtime/sounds/game-state/) and [CC0 UI sounds](https://pixelartvfx.com/free-game_assets/runtime/sounds/ui/). PixelArtVFX states that its original downloadable sound assets are CC0 1.0 Universal; the sound pages explicitly allow commercial use and modification without attribution. The local CC0 license text and source README remain in `game_assets/audio/sfx/`.

This confirms the licensing basis for the selected original PixelArtVFX cues, but the imported files are still provisional until they pass listening, loudness, clipping and in-game mix QA.

| HookSounds catalog candidates (SFX IDs 1635498, 1605131, 1804100, 1804431, 1604201, 1797589, 1605470) | Not yet established | Not yet established | Catalog research only; preview metadata is not a license grant. No files imported. Do not ship until the selected download's account license is checked for intended commercial game use and evidence is recorded. |


## C01 character reference and derivative walkcycle assets

Reviewed 2026-12-18. The current runtime full-body reference `character_c01_full_front_reference` is recorded in `game_assets/runtime/manifest.json` as `source: user_supplied_reference` / `sourceFile: conversation_reference_front_view`. This establishes provenance as a user-provided reference, but the repository contains no separate written rights confirmation or license grant. Its `licenseVerified` value therefore remains `false`; runtime approval is not a license approval. Any F01–F06 derivative frames must inherit the same unresolved rights gate until the project owner has already granted C01 asset approval in the project conversation. No further approval request is required. Keep this note as provenance/rights documentation; do not treat the metadata flag alone as a reason to block the already-approved C01 asset work.

The six older pose concepts documented in `docs/assets/C01_WALK_CYCLE_CONCEPTS.md` are linked to external NebulaCafe image URLs, are not versioned project assets, and have no recorded per-image rights evidence. They are concept-only, not production sources, and must not be imported into runtime or used as source pixels for new frames. This is also consistent with the current MVP source policy that selects Gemini for new image assets and retires the NebulaCafe / Game Asset Studio workflow. The F01–F06 production source must be a versioned, rights-cleared project reference and the approved project image-generation route.
