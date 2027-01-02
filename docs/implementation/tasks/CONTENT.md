# Lane `CONTENT` — Lerninhalte, Fragenpools & Audio

> **Scope:** `lib/data/content/**`, `game_assets/runtime/content/**`, `docs/content_review/**`, `docs/audio/**`, `docs/assets/AUDIO_NEEDS_MATRIX.md`, `game_assets/audio/**`, `game_assets/runtime/audio/**`, `lib/core/audio/**`, `tool/content/**`, `tool/audio/**`.
> **Regeln:** [`TASKS.md`](../TASKS.md). Docs-only-Tasks brauchen keinen CI-Lauf (`D-076`). KI-Entwürfe bleiben `needsReview`; `approved` setzt nur der Nutzer.
> **Pool-Schema (`tool/content/audit_exam_pools.py`):** `{"id": "<UNIT_ID>_pool", "questions": [20 Objekte mit id, partId, sectionRef, text, answers(4 eindeutig), correctIndex(0..3), explanation, difficulty(easy|medium|hard), sources(>=3 unabhängige HTTPS-Hosts), reviewStatus:"needsReview"]}`. Nachweis: `python3 tool/content/audit_exam_pools.py --root docs/content_review/pools` Exit 0.

## `AUDIO-05B` · `P1` · `IN_PROGRESS` — Freigegebene OGG-Cues anbinden
- Code-SHA: `1bd4c7a792ce80c9fa58e4ed5ac6850b21237608`; Runtime-OGGs: `71aaa2ef20eb8c4398082a414dcccc54933c0744`; Manifest: `31358567481cf0832cd4459a3bf34f1beb86b639`.
- **Hörfreigabe erteilt (CEO `DEC-AUDIO-05B` APPROVED, 2027-01-02T14:05:26Z):** Cues klingen gut; zweite Endabnahme folgt, sobald die Sounds mit den visuellen Elementen verbunden sind (mehrere Sounds gleichzeitig, Mix-Lautstärke). Jetzt über `OggAudioService`, `audio_manifest.json`, `AudioCueDispatcher` und `AudioCueManifestBridge` einbinden.

## `AUDIO-03` · `P2` · `BLOCKED` — TTS / Voice (`qwen3-tts`)
- Geparkt für Stufe 3/5 (nicht gestrichen).

## `CNT-DIALOG-01` · `P2` · `OPEN` — 24 humorvolle Alltags-Oneliner für `S01`/`S02`/`S05`/`S06`/`S08` (DE/EN, `needsReview`)
- **Ziel-Dateien:** `docs/content_review/dialogs/npc_oneliners.json` (neu)
- Kurze, zitierfähige Comic-Sprüche für `ComicSpeechBubble` (DE/EN, `reviewStatus: needsReview`).

## `CONTENT-52` · `P1` · `READY_FOR_QM` — EN-Spiegel `T1_E03` (`needsReview`)
- Content-SHA: `6ad9f591c0574e456926efb69acc5485fa557e69`; D-076 (docs-only, kein CI-Lauf erforderlich). REWORK behoben: fünf Fragen mit Antwortoptionen und korrekten Lösungen ergänzt; `reviewStatus: needsReview` beibehalten.
- **Ziel-Dateien:** `docs/content_review/en/t1/T1_E03.md` (neu; Basis: `docs/content_review/t1/T1_E03.md`)

## `CONTENT-53` · `P2` · `OPEN` — EN-Spiegel `T1_E04` (`needsReview`)
- **Ziel-Dateien:** `docs/content_review/en/t1/T1_E04.md` (neu; Basis: `docs/content_review/t1/T1_E04.md`)
- Strukturgleiche englische Übersetzung inkl. Frontmatter (`reviewStatus: needsReview`); Nachweis: `report_review_status.py` Exit 0.

## `CONTENT-54` · `P2` · `OPEN` — EN-Spiegel `T1_E05` (`needsReview`)
- **Ziel-Dateien:** `docs/content_review/en/t1/T1_E05.md` (neu; Basis: `docs/content_review/t1/T1_E05.md`)
- Strukturgleiche englische Übersetzung inkl. Frontmatter (`reviewStatus: needsReview`); Nachweis: `report_review_status.py` Exit 0.

## `CONTENT-55` · `P2` · `OPEN` — EN-Spiegel `T1_E06` (`needsReview`)
- **Ziel-Dateien:** `docs/content_review/en/t1/T1_E06.md` (neu; Basis: `docs/content_review/t1/T1_E06.md`)
- Strukturgleiche englische Übersetzung inkl. Frontmatter (`reviewStatus: needsReview`); Nachweis: `report_review_status.py` Exit 0.

## `CONTENT-56` · `P1` · `IN_PROGRESS` — EN-Spiegel `T8_E01` (`needsReview`)
- Code-/Content-SHA: `fbf0a0abe7783eb2c2d46ae5bf9811f42c5aee93` (docs-only; D-076).
- **Ziel-Dateien:** `docs/content_review/en/t8/T8_E01.md` (neu; Basis: `docs/content_review/t8/T8_E01.md`)
- Strukturgleiche englische Übersetzung inkl. Frontmatter (`reviewStatus: needsReview`); Nachweis: `report_review_status.py` Exit 0.

## `CNT-57` · `P1` · `READY_FOR_QM` — EN-Spiegel `T8_E02` (`needsReview`)
- Content-SHA: `32aeb146706cf4b2d4bd1ee130b286188b2c03eb`; D-076 (docs-only, kein CI-Lauf erforderlich).
- **Ziel-Dateien:** `docs/content_review/en/t8/T8_E02.md` (neu; Basis: `docs/content_review/t8/T8_E02.md`)
- Strukturgleiche englische Übersetzung inkl. Frontmatter; `reviewStatus: needsReview` beibehalten.

## `CONTENT-58` · `P1` · `OPEN` — EN-Spiegel `T8_E03` (`needsReview`)
- **Ziel-Dateien:** `docs/content_review/en/t8/T8_E03.md` (neu; Basis: `docs/content_review/t8/T8_E03.md`)
- Strukturgleiche englische Übersetzung inkl. Frontmatter (`reviewStatus: needsReview`); Nachweis: `report_review_status.py` Exit 0.
