# Generated source assets

This directory stores unmodified PNG downloads from Game Asset Studio.

- Do not edit or overwrite these masters.
- Chroma-keying and sprite-sheet extraction are performed by `tool/assets/process.py`.
- Grid dimensions, output names and transparent canvas sizes are configured in `assets/processing.json`.
- Derived files are written to the runtime asset folders and registered in `assets/manifest.json`.
- Originals are retained so crop boundaries or key colors can be corrected without regenerating the artwork.
