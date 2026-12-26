# Lane `AUDIO` — Sound-Beschaffung & Mix

> **Grundsatz:** Stil = realistisch/natürlich. Download (CC0 / sauber dokumentiertes CC-BY) zuerst; Eigenproduktion nur Plan B nach dokumentierter Suche. Hörproben sind **keine Blocker** und immer **gebündelt pro Szene/Kategorie**.

## `AUDIO-01` · `P0` · `IN_PROGRESS` — 58 vorsortierte WAV-Kandidaten final prüfen & verarbeiten
- **Scope:** `docs/assets/AUDIO_SOURCE_SCREENING.md`, `docs/assets/AUDIO_NEEDS_MATRIX.md` (6-Spalten-Vertrag unverändert), `game_assets/audio/sfx/**`.
- **Stand:** 58/58 WAVs inventarisiert (`cdecbad8`) + Original-CC0-Lizenzbelege vendort (`c434babb`, CI `51881665556` läuft). **Noch offen:** bestätigte Kandidaten gegen konkrete `sound_id`-Zeilen in `AUDIO_NEEDS_MATRIX.md` zuordnen und über `process_audio.py` als QA-OGG ableiten.

## `AUDIO-02` · `P0` · `OPEN` — Fehlende P0-Cue-Familien beschaffen & gebündelte Hörproben bauen
- **Scope:** `docs/assets/AUDIO_ASSET_ACQUISITION_PLAN.md`, `docs/assets/FREESOUND_SOURCES.md`, `docs/assets/AUDIO_NEEDS_MATRIX.md`, `game_assets/audio/**`.
- **Aufgabe:** Nach `AUDIO-01` verbleibende P0-Cue-Familien beschaffen (CC0 zuerst, sonst dokumentiertes CC-BY). Danach pro Szene/Kategorie je **eine gebündelte Sammel-Hörprobe** über `audio-qa-review-mix.yml` erzeugen.
