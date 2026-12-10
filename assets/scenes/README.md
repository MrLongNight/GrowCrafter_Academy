# Scene-first asset structure

All scene assets are owned by one scene folder. Do not generate or import assets across unrelated scenes in one production batch.

## Directory contract

```text
assets/scenes/<scene_id>/
  scene.json
  background/
    base.png                    # exactly one approved base image
    cutouts/                    # transparent holes/masks in the base, only when needed
    behind/                     # animation layers rendered behind the base
  animations/
    ambient/<animation_id>/
      frames/                   # transparent PNG frames, one consistent grid/canvas
      animation.json
    triggered/<animation_id>/
      frames/
      animation.json
  foreground/                   # optional scene-specific static foreground layers
  source/                       # immutable generated originals and reference images
  qa/                           # contact sheets, alpha checks, frame-difference reports
```

The folders are created only when the scene actually needs that layer. Do not create empty placeholder animation folders for effects that are not required.

## Background decision per scene

Keep `background.strategy` as `undecided` until the scene is assessed individually. Then choose one:
- `static_with_cutouts`: fixed real-world structures in `background/base.png`; moving content is placed in `background/behind/` and visible through corresponding transparent cutouts.
- `subtle_animated_background`: one restrained seamless background loop is used as the base; independently triggered effects still live in `animations/`.

Never create multiple complete day/dusk/night or other alternative full-screen backgrounds as a default. Only add a second base when a concrete gameplay requirement justifies it.

## Animation and sprite-sheet rules

- Generate a complete animation as one sprite sheet, not unrelated single-frame images.
- Use a regular grid with explicit rows, columns, frame count, cell width/height and transparent background.
- Every frame in one sequence uses the same canvas, scale, anchor point, camera, lighting and subject identity.
- Frames must show continuous motion; reject species/shape/scale/pose jumps that break continuity.
- Sprite sheets for different assets in the same scene must use a shared scale/proportion guide.
- Extract frames into the sequence's `frames/` directory during processing; preserve the original sheet under `source/`.
- Do not generate people, characters, vehicles, props or decorative effects unless the scene plan explicitly requires them.

## Naming

Use lowercase snake_case IDs. Background base is always `base.png`. Animation folders use descriptive IDs; extracted frames are `frame_0001.png`, `frame_0002.png`, etc. Keep source generation IDs and original files in metadata; never overwrite source originals during processing.

## Quality gates

A scene is not complete until:
1. the base composition supports gameplay placement and required interaction space;
2. cutouts align with behind-layers and have clean alpha edges;
3. each animation is reviewed as a full sequence, not as isolated frames;
4. sprite dimensions, grid and scale are consistent;
5. filenames, metadata and runtime layer order agree;
6. a scene contact sheet and technical QA report are produced.

Rejected candidates are marked in metadata and retained in `source/` until replacement is approved. Do not delete originals as part of QA.
