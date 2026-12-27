# CHAR-08 — 3D character model evaluation

Stand: 2026-12-28  
Status: IN_PROGRESS — visual reference and candidate research recorded; no model selected.

## 1. Binding visual reference: existing 2D character assets

Primary source: `game_assets/sprites/characters/C01_character-male/`

- Reference canvas: 1920×1080 (16:9); standing character target height 480 px (about 44% of canvas height).
- Asset system: 7 sprite sheets / 81 cells, including body parts, four head variants, 20 hand poses and 48 facial parts across three views.
- Style bible: modern, clean 2D adult comic / cartoon game art; controlled dark-brown outline `#3B2A20`; upper-left key light.
- Core palette: mustard `#D69E36`, hair brown `#6B442A`, olive shirt `#6E7B51`, cream `#EFE6D5`, charcoal trousers `#3E4042`, warm skin `#F2C59E`.
- Shape language: readable adult proportions, rounded joint transitions, clean shapes and restrained material detail. Three-quarter view is the principal gameplay view; front portrait, side profile and back are supported.
- Existing runtime reference `character_c01_full_front_reference` is user-supplied. Its manifest records `licenseVerified: false`; this is provenance evidence, not a third-party license grant.

Relevant implementation constraints already present:
- `Modular3DCharacterSprite` projects a humanoid GLB into a comic-style painter; it has deterministic vector fallback.
- Comic contour ink, upper-left cel-lighting and a ground-anchored contact shadow are part of the current rendering treatment.
- The current modular humanoid asset was compiled from Quaternius Ultimate Modular Men & Women sources and the Universal Animation Library. It is the baseline to beat, not an automatically approved replacement.

## 2. Candidate research (preliminary, not visually approved)

### Candidate A — Quaternius Universal Base Characters

Source: https://quaternius.com/packs/universalbasecharacters.html

- Six base models across Superhero, Regular and Teen proportions (male/female).
- Humanoid rig, retarget-friendly topology, 20 interchangeable hairstyles, glTF/FBX/Blend; publisher lists average 13k triangles.
- Publisher lists CC0 1.0 and commercial use.
- Evaluation: strongest technical candidate for a controlled comparison because body proportions and rig are explicitly provided as variants. Visual risk: the low-poly/stylized finish may still read too angular or game-generic beside the clean adult-comic 2D world. Must be judged in the actual game render, not from pack thumbnails.

### Candidate B — Quaternius Modular Character Outfits - Fantasy

Source: https://quaternius.com/packs/modularcharacteroutfitsfantasy.html

- 12 outfits assembled from 62 modular parts; three texture variants per outfit.
- Designed for the Universal Base Characters; humanoid rig and glTF/FBX/Blend.
- Publisher lists CC0 1.0 and commercial use.
- Evaluation: useful as a modular-clothing/wardrobe stress test if Candidate A is shortlisted. Visual risk is high: fantasy outfit language is not a direct fit for contemporary grower clothing. Do not import the fantasy look wholesale.

### Existing baseline — current Quaternius modular humanoid

Source provenance: `docs/legal/licenses.md`, `tools/character_factory/cc0_sources/QUATERNIUS-CC0-LICENSE.md`.

- Existing runtime model is the control sample for proportion, material and animation comparisons.
- It already integrates with the wardrobe catalog and animation clip resolver.
- It is not a new candidate and should not receive a positive style score merely because integration is complete.

## 3. Comparison rubric

Score each candidate only after rendering it through the real game pipeline:

| Criterion | What to inspect |
|---|---|
| 2D style fidelity | Reads as the same clean adult-comic universe; not generic low-poly or glossy realism |
| Silhouette | Head/body/limb proportions and outer contour remain clear at normal gameplay size |
| Face and expression | Face remains legible; supports the game's comic expression treatment |
| Clothing and modularity | Contemporary grower outfits; head, top, bottom, shoes and accessories can be swapped without clipping |
| Rig and animation | Humanoid mapping supports the required idle, walk, interact, water, harvest, crouch and sit actions |
| Rendering compatibility | Works with current cel-light, comic ink, materials, alpha and ground-shadow treatment |
| License/provenance | Exact source version, license file and commercial-use permission are archived |
| Performance | GLB size, triangles, materials, textures, draw calls and animation cost are measured on target Android |

No weighted aggregate score should override a clear failure in style fidelity or in-game readability.

## 4. In-game comparison presentation

- Use the existing Character Designer capture as the first controlled comparison surface (`character_designer` screenshot scenario).
- Baseline capture requested from current main via the tagged documentation commit; candidate comparison captures follow after the candidate assets are prepared.
- Keep existing 2D scene backgrounds and props untouched; do not replace the 2D world with a 3D scene.
- Render baseline and each candidate at the same camera, scale, pose, outfit colors and light direction.
- Required views: three-quarter gameplay view, front portrait and side view; include idle, walk and one interaction pose.
- Capture both `reference_16_9` and `phone_20_9` viewports. Screenshot CI tags: `[ci:screenshots=character_designer]` plus `[ci:viewport=all]`.
- Compare at the actual in-game character size, with a second close-up only for face/outline inspection.
- No candidate may be selected from a Blender viewport render or a vendor thumbnail.

## 5. Current result and remaining work

Completed:
- Recorded the 2D visual reference and the current renderer's style constraints.
- Identified two externally documented CC0 candidate packs and the existing runtime baseline.
- Defined the controlled in-game comparison method and rubric.

Remaining:
1. Obtain the exact candidate package versions and retain their included license files/source snapshots.
2. Inspect candidate geometry, materials, rig hierarchy, facial geometry and clothing modularity.
3. Prepare candidate GLBs for the current renderer without changing production wardrobe assets.
4. Add a comparison-only selection/configuration path or isolated preview fixture; keep the current runtime model as default.
5. Capture and inspect real in-game screenshots at 16:9 and 20:9.
6. Record measurements and side-by-side evidence; leave final model choice to the project owner.

## 6. Guardrails

- Do not change the current production character model, renderer, wardrobe catalog or save data in this evaluation task.
- Do not alter the 2D scene assets.
- Do not mark any model as selected or approved before the in-game visual comparison.
- Keep source archives and large raw model files out of Git unless the existing asset-source policy explicitly permits them.
