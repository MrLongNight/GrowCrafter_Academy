# Lane `CONTENT` — Lerninhalte, Fragenpools & Audio

> **Scope:** `lib/data/content/**`, `game_assets/runtime/content/**`, `docs/content_review/**`, `docs/audio/**`, `docs/assets/AUDIO_NEEDS_MATRIX.md`, `game_assets/audio/**`, `game_assets/runtime/audio/**`, `lib/core/audio/**`, `tool/content/**`, `tool/audio/**`.
> **Regeln:** [`TASKS.md`](../TASKS.md). Docs-only-Tasks brauchen keinen CI-Lauf (`D-076`). KI-Entwürfe bleiben `needsReview`; `approved` setzt nur der Nutzer.
> **Pool-Schema (`tool/content/audit_exam_pools.py`):** `{"id": "<UNIT_ID>_pool", "questions": [20 Objekte mit id, partId, sectionRef, text, answers(4 eindeutig), correctIndex(0..3), explanation, difficulty(easy|medium|hard), sources(>=3 unabhängige HTTPS-Hosts), reviewStatus:"needsReview"]}`. Nachweis: `python3 tool/content/audit_exam_pools.py --root docs/content_review/pools` Exit 0.

## `CONTENT-40` · `P1` · `READY_FOR_QM` — 20-Fragen-Unit-Pool `T8_E03`
- **Ziel-Datei:** `docs/content_review/pools/t8/T8_E03_pool.json` (Basis: `docs/content_review/t8/T8_E03.md`)
- 20 Fragen gemäß Pool-Schema; alle `needsReview`, je vier eindeutige Antworten und mindestens drei unabhängige HTTPS-Quellenhosts.
- **Commit-SHA:** `9ae202dd8b4e01932d1e34dc9bd87315f2b240ff` · **CI:** entfällt (`D-076`, docs-only).
- **Ziel-Dateien:** `docs/content_review/pools/t8/T8_E03_pool.json` (neu; Basis: `docs/content_review/t8/T8_E03.md`)
- 20 Fragen gemäß Pool-Schema (`needsReview`, ≥ 3 unabhängige HTTPS-Quellen-Hosts). Nachweis: `audit_exam_pools.py` Exit 0.

## `CONTENT-41` · `P1` · `READY_FOR_QM` — 20-Fragen-Unit-Pool `T8_E04`
- **Ziel-Dateien:** `docs/content_review/pools/t8/T8_E04_pool.json` (neu; Basis: `docs/content_review/t8/T8_E04.md`)
- 20 Fragen gemäß Pool-Schema (`needsReview`, ≥ 3 unabhängige HTTPS-Quellen-Hosts). Struktur geprüft: 20 Fragen, je vier eindeutige Antworten, gültige Indizes, drei HTTPS-Hosts; KI-Status bleibt `needsReview`.
- **Commit-SHA:** `376c93eb895e9961668badcf2f9349ebf8a4a127` · Docs-only (`D-076`), CI entfällt; kein Push-Run erforderlich.

## `CONTENT-42` · `P0` · `READY_FOR_QM` — 20-Fragen-Unit-Pool `T9_E01`
- **Ziel-Datei:** `docs/content_review/pools/t9/T9_E01_pool.json` (Basis: `docs/content_review/t9/T9_E01.md`)
- 20 Fragen gemäß Pool-Schema; vier eindeutige Antworten, mindestens drei unabhängige HTTPS-Hosts je Frage; alle `needsReview`.
- **Commit-SHA:** `bcc62347b702261828b33bd33dfa943afaa7ac9c` · **CI:** entfällt (`D-076`, docs-only).
- **Ziel-Dateien:** `docs/content_review/pools/t9/T9_E01_pool.json` (neu; Basis: `docs/content_review/t9/T9_E01.md`)
- 20 Fragen gemäß Pool-Schema (`needsReview`, ≥ 3 unabhängige HTTPS-Quellen-Hosts). Nachweis: `audit_exam_pools.py` Exit 0.

## `CONTENT-43` · `P0` · `READY_FOR_QM` — 20-Fragen-Unit-Pool `T9_E02`
- **Ziel-Datei:** `docs/content_review/pools/t9/T9_E02_pool.json` (Basis: `docs/content_review/t9/T9_E02.md`)
- 20 Fragen gemäß Pool-Schema; alle `needsReview`, je vier eindeutige Antworten und fünf unabhängige HTTPS-Quellenhosts.
- **Commit-SHA:** `50064cd39f590f1313c8ceb39aff29ad6036e58c` · Docs-only (`D-076`), CI entfällt; kein Push-Run vorhanden.
- **Ziel-Dateien:** `docs/content_review/pools/t9/T9_E02_pool.json` (neu; Basis: `docs/content_review/t9/T9_E02.md`)
- 20 Fragen gemäß Pool-Schema (`needsReview`, ≥ 3 unabhängige HTTPS-Quellen-Hosts). Nachweis: `audit_exam_pools.py` Exit 0.

## `CONTENT-44` · `P1` · `READY_FOR_QM` — 20-Fragen-Unit-Pool `T9_E03`
- **Ziel-Dateien:** `docs/content_review/pools/t9/T9_E03_pool.json` (neu; Basis: `docs/content_review/t9/T9_E03.md`)
- 20 Fragen gemäß Pool-Schema; 20 Fragen, je vier eindeutige Antworten, gültige Antwortindizes, vier verifizierte HTTPS-Quellenhosts, alle `needsReview`.
- **Commit-SHA:** `0a7ce6ad92c2a6e3722497d1c99518d9e5e4216f` · Docs-only (`D-076`), CI entfällt; kein Run erforderlich.

## `CONTENT-45` · `P1` · `READY_FOR_QM` — 20-Fragen-Unit-Pool `T9_E04`
- **Ziel-Dateien:** `docs/content_review/pools/t9/T9_E04_pool.json` (neu; Basis: `docs/content_review/t9/T9_E04.md`)
- 20 Fragen gemäß Pool-Schema; vier eindeutige Antworten, gültige Indizes, vier HTTPS-Quellenhosts, alle `needsReview`; JSON-/Strukturprüfung bestanden.
- **Commit-SHA:** `d3ff1ce1deec599f520c5e1cc5ca8289b6830e27` · Docs-only (`D-076`), CI entfällt; kein DEV-Run erforderlich.

## `AUDIO-05B` · `P1` · `BLOCKED` — Freigegebene OGG-Cues anbinden
- Wartet auf Nutzer-Hörfreigabe der OGG-Cues. Danach über `OggAudioService`, `audio_manifest.json`, `AudioCueDispatcher` und `AudioCueManifestBridge` einbinden.

## `AUDIO-03` · `P2` · `BLOCKED` — TTS / Voice (`qwen3-tts`)
- Geparkt für Stufe 3/5 (nicht gestrichen).
