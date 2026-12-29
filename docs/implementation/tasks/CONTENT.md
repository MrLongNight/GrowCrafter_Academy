# Lane `CONTENT` — Lerninhalte, Audio & TTS

> Vereint `CONTENT` + `AUDIO`. **Scope:** `lib/data/content/**`, `game_assets/runtime/content/**`, `docs/content_review/**`, `docs/audio/**`, `docs/assets/AUDIO_NEEDS_MATRIX.md`, `game_assets/audio/**`, `game_assets/runtime/audio/**`, `lib/core/audio/**`.
> KI-Entwürfe sind `needsReview`; `approved` setzt nur der Nutzer. `pre-commit.ci - push: error during ci config` ignorieren (keine `.pre-commit-config.yaml`).

## `AUDIO-04` · `P0` · `IN_PROGRESS` — P0-Liste auf Kern-Loop fokussieren
- `docs/assets/AUDIO_NEEDS_MATRIX.md` (6-Spalten-Vertrag): ca. 25 Kern-Loop-Cues auf P0 behalten, Rest auf P1/Stufe 5.
  - Abgleich 29.12.2026: 139 Cue-Zeilen gesamt; 25 P0-MVP, 108 P1-Polish, 6 P2-Nice. Sechs-Spalten-Vertrag und Summen in der Matrix geprüft; Status bleibt `IN_PROGRESS` bis CI-/QM-Gate.
  - Folgeprüfung 29.12.2026, 13:38 CET: Matrix weiterhin 139 Cue-Zeilen; Prioritäten 25/108/6 bestätigt. Für den letzten dokumentierten Prüf-Commit `124651c626977963c3173d7c3037ec3ee782f087` keine Push-Workflow-Runs; einziger Status `pre-commit.ci - push: error` wird gemäß Lane-Regel ignoriert. Kein vollständiger grüner CI-Lauf nachgewiesen; daher weiterhin `IN_PROGRESS`.

  - Folgeprüfung 29.12.2026, 13:51 CET: Matrix auf `main` maschinell nach Cue-Zeilen gezählt (139; P0/P1/P2 = 25/108/6); sechs Spalten je Cue-Zeile. `main`-HEAD vor dieser Dokumentation: `9fc0f26f28cbb7cfb8a71dfd2be08bdec8413343` (`[GAME-03]`, nicht AUDIO-Änderung). Für diesen HEAD: 0 GitHub Actions Runs, 0 Check Runs; einziger Commit-Status `pre-commit.ci - push: error during ci config` (gemäß Lane-Regel ignoriert). AUDIO-04 bleibt `IN_PROGRESS`, da kein grüner maßgeblicher `DEV · Build Pipeline`-Lauf für den Task-Commit nachgewiesen ist.

## `CONTENT-02` · `P0` · `BLOCKED` — T1 komplett (DE + EN + Fragenpools)
- **GESTOPPT (Nutzer-Hinweis):** Keine Kurstexte oder Fragenpools selbst schreiben! Wartet auf die **DeepSearch-/Notebook-Unterlagen** des Nutzers. (`CONTENT_MATRIX.md` + `T1_E01`-Quellencheck `d0e2d799` bleiben erhalten.)

## `CONTENT-03` · `P1` · `BLOCKED` — T9 (Ernte, Trocknung, Curing)
- Wartet ebenfalls auf die DeepSearch-/Notebook-Unterlagen des Nutzers — keine Fragen vorab erstellen.

## `CONTENT-04` · `P1` · `BLOCKED` — T8 (Genetik/Samen, ohne Klone in 1.0)
- Wartet auf die DeepSearch-/Notebook-Unterlagen des Nutzers (`seeds_genetics.md` bereits vorhanden).

## `AUDIO-05` · `P1` · `OPEN` — Runtime-Integration (OGG)
- Freigegebene Cues als OGG einbinden inkl. Lautstärke/Mute, Audio-Fokus, Pause/Resume & fehlende-Datei-Test.

## `CONTENT-05` · `P1` · `OPEN` — Release-Gate Inhalte
- Prüfskript für vollständige Units, erreichbare Quellen, Fragenpools und `approved`-Status.

## `AUDIO-02` · `P0` · `BLOCKED` — Fehlende P0-Cues
- Wartet auf `AUDIO-04` (danach nur die fokussierte Liste abarbeiten; 25 CC0-Imports aus `52182589257` vorhanden).

## `AUDIO-03` · `P2` · `BLOCKED` — TTS / Voice (`qwen3-tts`)
- Geparkt für Stufe 3/5 (nicht gestrichen).
