# Original source assets

This directory is an archive of the original, unmodified PNG files imported for the game.

- These files are source masters, not runtime game assets.
- Keep them unchanged so sprite sheets can be cropped again if grid boundaries or output sizes change.
- The import pipeline only crops grids and normalizes dimensions.
- Existing PNG alpha transparency is preserved. Opaque background pixels are never removed or guessed.
- New standalone sprites that need transparency must arrive with a real PNG alpha channel.
- Derived sprites are written to `assets/sprites/` and `assets/ui/`, then reviewed before approval.

## User-provided transparent grow tent sources

- `grow_tent_closed.png`: closed front flaps.
- `grow_tent_open.png`: open front flaps.
- Earlier opaque generated tent versions are retained under `legacy/` for reference only.
