# Lane `CONTENT` — Lerninhalte, Fragenpools & Audio

> **Scope:** `lib/data/content/**`, `game_assets/runtime/content/**`, `docs/content_review/**`, `docs/audio/**`, `docs/assets/AUDIO_NEEDS_MATRIX.md`, `game_assets/audio/**`, `game_assets/runtime/audio/**`, `lib/core/audio/**`, `tool/content/**`, `tool/audio/**`.
> **Regeln:** [`TASKS.md`](../TASKS.md). Docs-only-Tasks brauchen keinen CI-Lauf (`D-076`). KI-Entwürfe bleiben `needsReview`; `approved` setzt nur der Nutzer.
> **Pool-Schema (`tool/content/audit_exam_pools.py`):** `{"id": "<UNIT_ID>_pool", "questions": [20 Objekte mit id, partId, sectionRef, text, answers(4 eindeutig), correctIndex(0..3), explanation, difficulty(easy|medium|hard), sources(>=3 unabhängige HTTPS-Hosts), reviewStatus:"needsReview"]}`. Nachweis: `python3 tool/content/audit_exam_pools.py --root docs/content_review/pools` Exit 0.

## `CONTENT-32` · `P0` · `READY_FOR_QM` — 20-Fragen-Unit-Pool `T1_E01`
- **Ziel-Dateien:** `docs/content_review/pools/t1/T1_E01_pool.json` (neu; Basis: `docs/content_review/t1/T1_E01.md`)
- 20 Fragen gemäß Pool-Schema (`reviewStatus: needsReview`, ≥ 3 unabhängige HTTPS-Quellen-Hosts je Frage).
- **Commit-SHA:** `dc4891edcc6f8ebb2d63aab923bc7df00e1f63db` · **CI:** entfällt (`D-076`, docs-only).
- **Ziel-Dateien:** `docs/content_review/pools/t1/T1_E01_pool.json` (neu; Basis: `docs/content_review/t1/T1_E01.md`)
- 20 Fragen gemäß Pool-Schema (`reviewStatus: needsReview`, ≥ 3 unabhängige HTTPS-Quellen-Hosts je Frage).
- Nachweis: `python3 tool/content/audit_exam_pools.py --root docs/content_review/pools` Exit 0 (docs-only).

## `CONTENT-33` · `P0` · `OPEN` — 20-Fragen-Unit-Pool `T1_E02`
- **Ziel-Dateien:** `docs/content_review/pools/t1/T1_E02_pool.json` (neu; Basis: `docs/content_review/t1/T1_E02.md`)
- 20 Fragen gemäß Pool-Schema (`reviewStatus: needsReview`, ≥ 3 unabhängige HTTPS-Quellen-Hosts je Frage).
- Nachweis: `python3 tool/content/audit_exam_pools.py --root docs/content_review/pools` Exit 0 (docs-only).

## `CONTENT-34` · `P0` · `OPEN` — 20-Fragen-Unit-Pool `T1_E03`
- **Ziel-Dateien:** `docs/content_review/pools/t1/T1_E03_pool.json` (neu; Basis: `docs/content_review/t1/T1_E03.md`)
- 20 Fragen gemäß Pool-Schema (`reviewStatus: needsReview`, ≥ 3 unabhängige HTTPS-Quellen-Hosts je Frage).
- Nachweis: `python3 tool/content/audit_exam_pools.py --root docs/content_review/pools` Exit 0 (docs-only).

## `CONTENT-35` · `P1` · `OPEN` — 20-Fragen-Unit-Pool `T1_E04`
- **Ziel-Dateien:** `docs/content_review/pools/t1/T1_E04_pool.json` (neu; Basis: `docs/content_review/t1/T1_E04.md`)
- 20 Fragen gemäß Pool-Schema (`reviewStatus: needsReview`, ≥ 3 unabhängige HTTPS-Quellen-Hosts je Frage).
- Nachweis: `python3 tool/content/audit_exam_pools.py --root docs/content_review/pools` Exit 0 (docs-only).

## `CONTENT-36` · `P1` · `OPEN` — 20-Fragen-Unit-Pool `T1_E05`
- **Ziel-Dateien:** `docs/content_review/pools/t1/T1_E05_pool.json` (neu; Basis: `docs/content_review/t1/T1_E05.md`)
- 20 Fragen gemäß Pool-Schema (`reviewStatus: needsReview`, ≥ 3 unabhängige HTTPS-Quellen-Hosts je Frage).
- Nachweis: `python3 tool/content/audit_exam_pools.py --root docs/content_review/pools` Exit 0 (docs-only).

## `CONTENT-37` · `P1` · `OPEN` — 20-Fragen-Unit-Pool `T1_E06`
- **Ziel-Dateien:** `docs/content_review/pools/t1/T1_E06_pool.json` (neu; Basis: `docs/content_review/t1/T1_E06.md`)
- 20 Fragen gemäß Pool-Schema (`reviewStatus: needsReview`, ≥ 3 unabhängige HTTPS-Quellen-Hosts je Frage).
- Nachweis: `python3 tool/content/audit_exam_pools.py --root docs/content_review/pools` Exit 0 (docs-only).

## `AUDIO-05B` · `P1` · `BLOCKED` — Freigegebene OGG-Cues anbinden
- Wartet auf Nutzer-Hörfreigabe der OGG-Cues. Danach über `OggAudioService`, `audio_manifest.json`, `AudioCueDispatcher` und `AudioCueManifestBridge` einbinden.

## `AUDIO-03` · `P2` · `BLOCKED` — TTS / Voice (`qwen3-tts`)
- Geparkt für Stufe 3/5 (nicht gestrichen).
