# Lane `CONTENT` — Lerninhalte, Fragenpools & Audio

> **Scope:** `lib/data/content/**`, `game_assets/runtime/content/**`, `docs/content_review/**`, `docs/audio/**`, `docs/assets/AUDIO_NEEDS_MATRIX.md`, `game_assets/audio/**`, `game_assets/runtime/audio/**`, `lib/core/audio/**`, `tool/content/**`, `tool/audio/**`.
> **Regeln:** [`TASKS.md`](../TASKS.md). Docs-only-Tasks brauchen keinen CI-Lauf (`D-076`). KI-Entwürfe bleiben `needsReview`; `approved` setzt nur der Nutzer.
> **Pool-Schema (`tool/content/audit_exam_pools.py`):** `{"id": "<UNIT_ID>_pool", "questions": [20 Objekte mit id, partId, sectionRef, text, answers(4 eindeutig), correctIndex(0..3), explanation, difficulty(easy|medium|hard), sources(>=3 unabhängige HTTPS-Hosts), reviewStatus:"needsReview"]}`. Nachweis: `python3 tool/content/audit_exam_pools.py --root docs/content_review/pools` Exit 0.

## `AUDIO-05B` · `P1` · `BLOCKED` — Freigegebene OGG-Cues anbinden
- Wartet auf Nutzer-Hörfreigabe der OGG-Cues. Danach über `OggAudioService`, `audio_manifest.json`, `AudioCueDispatcher` und `AudioCueManifestBridge` einbinden.

## `AUDIO-03` · `P2` · `BLOCKED` — TTS / Voice (`qwen3-tts`)
- Geparkt für Stufe 3/5 (nicht gestrichen).

## `CNT-QUEST-01` · `P1` · `OPEN` — Datenpaket für 5 immer zugängliche Alltags-Sidequests (DE/EN, `needsReview`)
- **Ziel-Dateien:** `docs/content_review/quests/everyday_sidequests.json` (neu)
- 5 normale Alltags-Sidequests (0 % Weed-Bezug, Texte DE/EN, Minispiel-Typ, Belohnungsbereich, `reviewStatus: needsReview`).

## `CNT-QUEST-02` · `P1` · `OPEN` — Datenpaket für 6 temporäre Glücks-Events (DE/EN, `needsReview`)
- **Ziel-Dateien:** `docs/content_review/quests/lucky_encounters.json` (neu)
- 6 zeit-/orts-/wetterabhängige Glücks-Events (Entlaufener Hund, Regen-Kurier, Straßenmusiker, Flohmarkt, Zeitungsrunde, Einkaufstüten; `needsReview`).

## `CNT-DIALOG-01` · `P2` · `OPEN` — 24 humorvolle Alltags-Oneliner für `S01`/`S02`/`S05`/`S06`/`S08` (DE/EN, `needsReview`)
- **Ziel-Dateien:** `docs/content_review/dialogs/npc_oneliners.json` (neu)
- Kurze, zitierfähige Comic-Sprüche für `ComicSpeechBubble` (DE/EN, `reviewStatus: needsReview`).

## `CONTENT-46` · `P1` · `OPEN` — 20-Fragen-Unit-Pool `T9_E05`
- **Ziel-Dateien:** `docs/content_review/pools/t9/T9_E05_pool.json` (neu; Basis: `docs/content_review/t9/T9_E05.md`)
- 20 Fragen gemäß Pool-Schema (`needsReview`, ≥ 3 unabhängige HTTPS-Quellen-Hosts). Nachweis: `audit_exam_pools.py` Exit 0.

## `CONTENT-47` · `P0` · `READY_FOR_QM` — 35-Fragen-Stufenexam-Pool `T1_S1`
- **Ziel-Datei:** `docs/content_review/pools/exams/T1_S1_exam_pool.json`
- **Nachweis:** 35 eindeutige Fragen aus `T1_E01`–`T1_E06`; vier eindeutige Antwortoptionen je Frage; `correctIndex` 0–3; mindestens drei unabhängige HTTPS-Hosts je Frage; ausschließlich `reviewStatus: needsReview`.
- **Inhalts-Commit:** `a1ef1d31b6e2390817b033ef07d9bbaee9d30bdf` (Docs-only gemäß D-076; Schema-Selbstprüfung bestanden).

## `CONTENT-48` · `P1` · `OPEN` — 35-Fragen-Stufenexam-Pool `T8_S1`
- **Ziel-Dateien:** `docs/content_review/pools/exams/T8_S1_exam_pool.json` (neu; Basis: `docs/content_review/t8/T8_E01..04.md`)
- 35 eindeutige Fragen quer über `T8_E01`–`T8_E04` ohne Klon-Freischaltung in 1.0 (`needsReview`). Nachweis: `audit_exam_pools.py` Exit 0.
