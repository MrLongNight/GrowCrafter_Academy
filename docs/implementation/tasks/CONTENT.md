# Lane `CONTENT` — Lerninhalte, Audio & TTS

> Vereint `CONTENT` + `AUDIO`. **Scope:** `lib/data/content/**`, `game_assets/runtime/content/**`, `docs/content_review/**`, `docs/audio/**`, `docs/assets/AUDIO_NEEDS_MATRIX.md`, `game_assets/audio/**`, `game_assets/runtime/audio/**`, `lib/core/audio/**`.
> KI-Entwürfe sind `needsReview`; `approved` setzt nur der Nutzer. `pre-commit.ci - push: error during ci config` ignorieren (keine `.pre-commit-config.yaml`).

## `CONTENT-02` · `P0` · `OPEN` — T1 komplett (DE + EN + Fragenpools)
- Basis: `docs/content_review/CONTENT_MATRIX.md`. 3 Quellen + KCanG-Stand für `T1_E01` geprüft (`d0e2d799`); jetzt konkrete `T1_E01`-Entwürfe (DE + EN + Fragenpool, Status `needsReview`) in `game_assets/runtime/content/` anlegen (≥ 15 Fragen je Prüfung, ≥ 2 Quellen je Frage, `D-051`; `seeds_genetics.md` in T8 einordnen).

## `AUDIO-04` · `P0` · `OPEN` — P0-Liste auf Kern-Loop fokussieren
- `docs/assets/AUDIO_NEEDS_MATRIX.md` (6-Spalten-Vertrag): ca. 25 Kern-Loop-Cues auf P0 behalten, Rest auf P1/Stufe 5.

## `CONTENT-03` · `P1` · `OPEN` — T9 (Ernte, Trocknung, Curing)
- DE + EN Units + Fragenpool analog T1 (`needsReview`).

## `CONTENT-04` · `P1` · `OPEN` — T8 (Genetik/Samen, ohne Klone in 1.0)
- `seeds_genetics.md` integrieren und erweitern (`needsReview`).

## `AUDIO-05` · `P1` · `OPEN` — Runtime-Integration (OGG)
- Freigegebene Cues als OGG einbinden inkl. Lautstärke/Mute, Audio-Fokus, Pause/Resume & fehlende-Datei-Test.

## `CONTENT-05` · `P1` · `OPEN` — Release-Gate Inhalte
- Prüfskript für vollständige Units, erreichbare Quellen, Fragenpools und `approved`-Status.

## `AUDIO-02` · `P0` · `BLOCKED` — Fehlende P0-Cues
- Wartet auf `AUDIO-04` (danach nur die fokussierte Liste abarbeiten; 25 CC0-Imports aus `52182589257` vorhanden).

## `AUDIO-03` · `P2` · `BLOCKED` — TTS / Voice (`qwen3-tts`)
- Geparkt für Stufe 3/5 (nicht gestrichen).
