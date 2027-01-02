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

## `CONTENT-49` · `P1` · `READY_FOR_QM` — 35-Fragen-Stufenexam-Pool `T9_S1`
- **Ziel-Dateien:** `docs/content_review/pools/exams/T9_S1_exam_pool.json` (neu; Basis: `docs/content_review/t9/T9_E01..05.md`)
- Commit-SHA: `b1de0f805ef64323ffe96dbb2149b665813dd6c9`.
- 35 eindeutige Fragen (7 je Dossier), IDs eindeutig, je 4 eindeutige Antworten, correctIndex 0–3, mindestens 3 HTTPS-Hosts je Frage; alle `reviewStatus: needsReview`. Schema-Selbstprüfung am gespeicherten JSON bestanden; D-076 (docs-only), kein CI-Lauf erforderlich.

## `CONTENT-50` · `P1` · `READY_FOR_QM` — EN-Spiegel `T1_E01` (`needsReview`)
- **Ziel-Dateien:** `docs/content_review/en/t1/T1_E01.md` (neu; Basis: `docs/content_review/t1/T1_E01.md`)
- Strukturgleiche englische Übersetzung inkl. Frontmatter; gespeicherte Datei geprüft (Frontmatter, Pflichtfelder, Kernabschnitte), `reviewStatus: needsReview`.
- Commit-SHA: `7e802873420bf7aa831feea2b7340cf0df7122ee`; D-076 (docs-only), kein CI-Lauf erforderlich.

## `CONTENT-51` · `P1` · `READY_FOR_QM` — EN-Spiegel `T1_E02` (`needsReview`)
- **Ziel-Dateien:** `docs/content_review/en/t1/T1_E02.md` (neu; Basis: `docs/content_review/t1/T1_E02.md`)
- Commit-SHA: `a31e9e0e4a646bcaf5dfeffc2d2ac78ea84ceae5`.
- Gespeicherte Datei erneut abgerufen; Frontmatter, `needsReview` und alle Kernabschnitte geprüft. Docs-only nach D-076; kein CI-Lauf erforderlich.

## `CONTENT-52` · `P1` · `READY_FOR_QM` — EN-Spiegel `T1_E03` (`needsReview`)
- **Ziel-Dateien:** `docs/content_review/en/t1/T1_E03.md` (neu; Basis: `docs/content_review/t1/T1_E03.md`)
- Strukturgleiche englische Übersetzung inkl. Frontmatter gespeichert und erneut abgerufen; Frontmatter, `needsReview`, Kernabschnitte und alle drei Dossier-DOIs geprüft. Commit-SHA: `3dd4a69b151bd817be06eff5134508f82d293b45`; D-076 (docs-only), kein CI-Lauf erforderlich.
