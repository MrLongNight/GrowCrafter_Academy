# Lane `CONTENT` — Lerninhalte, Audio & TTS

> Vereint `CONTENT` + `AUDIO`. **Scope:** `lib/data/content/**`, `game_assets/runtime/content/**`, `docs/content_review/**`, `docs/audio/**`, `docs/assets/AUDIO_NEEDS_MATRIX.md`, `game_assets/audio/**`, `game_assets/runtime/audio/**`, `lib/core/audio/**`.
> KI-Entwürfe sind `needsReview`; `approved` setzt nur der Nutzer. `pre-commit.ci - push: error during ci config` ignorieren (keine `.pre-commit-config.yaml`).

## `AUDIO-02` · `P0` · `IN_PROGRESS` — Fehlende P0-Cues (Abschluss fachlich dokumentiert; CI-Nachweis offen)
- **Nutzer-Entscheidung (30.12.2026):** Web-Suche nach `s04.ambience.tent` **sofort stoppen**. Vorhandenen CC0-Lüfter-Loop **Freesound `848969` („Air vent (looped)“, lfyaudio, 2:09, WAV 48 kHz/16-bit/Stereo, CC0)** bzw. einen leisen Eigen-Loop als Rohkandidat für `s04.ambience.tent` in `docs/assets/AUDIO_NEEDS_MATRIX.md` eintragen.
- **Weitere offene Rohkandidaten-Hinweise (aus Matrix):** `s02.ambience.cleanroom` (`503255`, Kinoton, CC0), `s01.fan.loop` / `s02.fan.loop` / `s04.tent.fan.loop` (`848969`, CC0).
- **P0-Bilanz:** 25/25 Cue-Zeilen sind in der Matrix zugeordnet: 11 mit QA-Bestand und 14 mit CC0-Rohkandidat. Das ist eine Bestands-/Zuordnungsbilanz, keine Nutzer-Hör- oder Runtime-Freigabe; diese bleiben bei 0. Die Matrix enthält weiterhin 114 P1-Zeilen und 0 P2-Zeilen.
- **Nächster Gate-Schritt:** `AUDIO-02` erst nach vollständig grüner CI für den exakten Commit-SHA auf `READY_FOR_QM` setzen. Der letzte geprüfte SHA `d5aadc718f3eaa1bcdb414529d1df42a3fd4e4e7` hat Combined Status `failure` (pre-commit.ci-Konfigurationsfehler; 0 GitHub Actions Check-Runs). Die dokumentierte Ausnahme ist kein grüner Gesamtnachweis. Danach mit **`CONTENT-06`** weitermachen. *(Keine weiteren Websuchen zu `s04.ambience.tent`!)*

## `AUDIO-05` · `P1` · `OPEN` — Runtime-Integration (OGG)
- Freigegebene Cues als OGG einbinden inkl. Lautstärke/Mute, Audio-Fokus, Pause/Resume & fehlende-Datei-Test.

## `CONTENT-05` · `P1` · `OPEN` — Release-Gate Inhalte
- Prüfskript für vollständige Units, erreichbare Quellen, Fragenpools und `approved`-Status.

## `CONTENT-06` · `P1` · `OPEN` — `T1`-Einsteiger-Übersicht + 2 SVG-Infografiken (Single Source of Truth)
- **Eine Basisdatei pro Kursbaustein** als Source of Truth für **eBook**, **Podcast „Weedify“** und **Video „WeedTube“** (gleiche Fakten/Regeln; XP fest aus `skill_tree.json`: **`+60 XP`** / **`+250 XP`**; `T1_E04` inkl. `seedshop_starter_bridge`).
- Gemini-PDF-Export wird nicht weiter verfolgt: die 2 fehlenden Infografiken (1. Lernpfad `T1_E01–E06`, 2. 3-Stufen-/Freischalt-Ablauf) sauber als **SVG** mit exakten deutschen Labels in `docs/content_review/` anlegen (optional später HTML/SVG→PDF per Workflow).

## `CONTENT-02` · `P0` · `BLOCKED` — T1 komplett (DE + EN + Fragenpools)
- **GESTOPPT:** Vorzeitige `t1_e01_*`-Entwürfe aus `7ecff7d2` wurden gelöscht. `00_Master_Curriculum_SimParams.pdf` (1:1-Match, 157/157 Einheiten) und `T2–T5` (v1.1+) liegen vor; es fehlt noch das **Einzel-Dossier `01_` (T1)** vom Nutzer. Keine eigenen Kurstexte/Fragen schreiben!

## `CONTENT-03` · `P1` · `BLOCKED` — T9 (Ernte, Trocknung, Curing)
- Wartet auf das **Einzel-Dossier `09_` (T9)** vom Nutzer — keine Fragen vorab erstellen.

## `CONTENT-04` · `P1` · `BLOCKED` — T8 (Genetik/Samen, ohne Klone in 1.0)
- Wartet auf das **Einzel-Dossier `08_` (T8)** vom Nutzer (`seeds_genetics.md` bereits vorhanden).

## `AUDIO-03` · `P2` · `BLOCKED` — TTS / Voice (`qwen3-tts`)
- Geparkt für Stufe 3/5 (nicht gestrichen).
