# World runtime scene inventory

Generated from `game_assets/runtime/scenes/` and the approved-entry records in
`game_assets/runtime/manifest.json` (manifest schema version 3). Counts include
only entries whose manifest path is under `game_assets/runtime/scenes/`.

**Runtime total:** 1,116 scene assets across 7 present scene directories.
All 1,116 scene entries are marked `approved` in the manifest.
**S08:** 163 approved runtime assets; the city park is a playable destination.

| Scene | Runtime status | Total | L0 behind | L1 base | L2 dynamic | L3 occlusion | L4 FX/light |
| --- | --- | ---: | ---: | ---: | ---: | ---: | ---: |
| S01_growshop | playable | 298 | 44 | 1 | 225 | 14 | 14 |
| S02_seedshop | playable | 124 | 2 | 1 | 118 | 0 | 3 |
| S03_wohnzimmer | playable | 294 | 2 | 2 | 285 | 0 | 5 |
| S04_schlafzimmer_growzelt | playable | 89 | 3 | 2 | 76 | 1 | 7 |
| S05_stadtstrasse_01 | transition | 76 | 4 | 1 | 64 | 3 | 4 |
| S06_stadtstrasse_02 | transition | 72 | 4 | 1 | 60 | 3 | 4 |
| S07_balkon | locked | 0 | 0 | 0 | 0 | 0 | 0 |
| S08_stadtpark | playable | 163 | 0 | 1 | 155 | 3 | 4 |
| S09_job_lager | locked | 0 | 0 | 0 | 0 | 0 | 0 |
| S10_entsorgung | locked | 0 | 0 | 0 | 0 | 0 | 0 |

## Routing and rendering rules

- S01–S04 and S08 are playable; S08 is backed by its own cleanplate, dynamic
  sprites, occlusion and lighting assets.
- S05 and S06 are transition-only cutaways, not city-map destinations. S08
  reuses approved S06 sky plates for its day/evening/night sky while retaining
  its own cleanplate and park lighting.
- S07, S09 and S10 have no runtime scene directory and no approved manifest
  entries. They remain locked; the world-stage renderer returns an empty stage
  instead of inventing a placeholder background.
- A scene explicitly marked `assetsMissing` is likewise non-enterable and
  renders no fallback artwork. Runtime status overrides are available for
  environments whose asset state changes after startup.

## Manifest layer notes

- The layer columns count manifest paths in their respective `l0_behind`,
  `l1_base`, `l2_dynamic`, `l3_occlusion` and `l4_fx_light` directories.
- Missing layers are recorded as zero; the inventory does not imply that
  absent artwork exists or should be synthesized.
- The manifest is the approval source of truth. Source-side `_OK`, `_NEW`
  and `_QA` files outside the runtime tree are not counted.
