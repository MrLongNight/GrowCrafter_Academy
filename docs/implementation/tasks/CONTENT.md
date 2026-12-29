# Lane `CONTENT` — Lerninhalte, Audio & TTS

> Vereint `CONTENT` + `AUDIO`. **Scope:** `lib/data/content/**`, `game_assets/runtime/content/**`, `docs/content_review/**`, `docs/audio/**`, `docs/assets/AUDIO_NEEDS_MATRIX.md`, `game_assets/audio/**`, `game_assets/runtime/audio/**`, `lib/core/audio/**`.
> KI-Entwürfe sind `needsReview`; `approved` setzt nur der Nutzer. `pre-commit.ci - push: error during ci config` ignorieren (keine `.pre-commit-config.yaml`).

## `AUDIO-04` · `P0` · `IN_PROGRESS` — P0-Liste auf Kern-Loop fokussieren
- `docs/assets/AUDIO_NEEDS_MATRIX.md` (6-Spalten-Vertrag): ca. 25 Kern-Loop-Cues auf P0 behalten, Rest auf P1/Stufe 5.
  - Verifizierter Matrixstand 29.12.2026: 139 Cue-Zeilen; **25 P0-MVP, 114 P1-Polish, 0 P2-Nice**. Sechs-Spalten-Vertrag eingehalten. Die ältere 25/108/6-Angabe in diesem Task-Protokoll war überholt und ist durch den aktuellen Tabellen-/Summenabgleich ersetzt.
  - Bestand laut Matrix: 20 QA vorhanden, 10 CC0-Rohkandidaten (ungeprüft), 109 fehlen/beschaffen/erzeugen; 0 Nutzer-Hörfreigaben und 0 Runtime-Freigaben.
  - CI-Prüfung des aktuellen `main`-Commits `6b8b508dfc43fc3f4ae55d884779d37e6489fb43` am 29.12.2026, 14:18 CET: GitHub Actions Runs `0`, Check Runs `0`; einziger Commit-Status `pre-commit.ci - push: error` (`error during ci config`, laut Lane-Regel ignorierbar). Da kein maßgeblicher Build-/Testlauf existiert, ist CI nicht vollständig grün und ein grüner Nachweis für diesen exakten SHA fehlt. AUDIO-04 bleibt `IN_PROGRESS`; kein `READY_FOR_QM`.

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
