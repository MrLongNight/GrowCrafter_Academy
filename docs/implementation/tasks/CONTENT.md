# Lane `CONTENT` — Lerninhalte, Fragenpools & Audio

> **Scope:** `lib/data/content/**`, `game_assets/runtime/content/**`, `docs/content_review/**`, `docs/audio/**`, `docs/assets/AUDIO_NEEDS_MATRIX.md`, `game_assets/audio/**`, `game_assets/runtime/audio/**`, `lib/core/audio/**`, `tool/content/**`, `tool/audio/**`.
> **Regeln:** [`TASKS.md`](../TASKS.md). Docs-only-Tasks brauchen keinen CI-Lauf (`D-076`). KI-Entwürfe bleiben `needsReview`; `approved` setzt nur der Nutzer.
> **Pool-Schema (`tool/content/audit_exam_pools.py`):** `{"id": "<UNIT_ID>_pool", "questions": [20 Objekte mit id, partId, sectionRef, text, answers(4 eindeutig), correctIndex(0..3), explanation, difficulty(easy|medium|hard), sources(>=3 unabhängige HTTPS-Hosts), reviewStatus:"needsReview"]}`. Nachweis: `python3 tool/content/audit_exam_pools.py --root docs/content_review/pools` Exit 0.

## `AUDIO-05B` · `P1` · `BLOCKED` — Freigegebene OGG-Cues anbinden
- Wartet auf Nutzer-Hörfreigabe der OGG-Cues. Danach über `OggAudioService`, `audio_manifest.json`, `AudioCueDispatcher` und `AudioCueManifestBridge` einbinden.

## `AUDIO-03` · `P2` · `BLOCKED` — TTS / Voice (`qwen3-tts`)
- Geparkt für Stufe 3/5 (nicht gestrichen).

## `CNT-QUEST-02` · `P1` · `READY_FOR_QM` — Datenpaket für 6 temporäre Glücks-Events (DE/EN, `needsReview`)
- **Commit-SHA:** `40a5107984c4e5cca6f9c6381de81078cb18c7e4`
- **Ziel-Dateien:** `docs/content_review/quests/lucky_encounters.json` (neu)
- 6 zeit-/orts-/wetterabhängige Glücks-Events (Entlaufener Hund, Regen-Kurier, Straßenmusiker, Flohmarkt, Zeitungsrunde, Einkaufstüten; `needsReview`). Schema-Selbstprüfung: 6 eindeutige IDs, DE/EN-Titel und -Beschreibungen, Szene-/Zeit-/Wetterbedingungen, Reward-Spannen, `cannabisReference: false`, alle `needsReview`. Docs-only gemäß D-076; kein CI-Lauf erforderlich.

## `CNT-DIALOG-01` · `P2` · `OPEN` — 24 humorvolle Alltags-Oneliner für `S01`/`S02`/`S05`/`S06`/`S08` (DE/EN, `needsReview`)
- **Ziel-Dateien:** `docs/content_review/dialogs/npc_oneliners.json` (neu)
- Kurze, zitierfähige Comic-Sprüche für `ComicSpeechBubble` (DE/EN, `reviewStatus: needsReview`).

## `CONTENT-46` · `P1` · `OPEN` — 20-Fragen-Unit-Pool `T9_E05`
- **Ziel-Dateien:** `docs/content_review/pools/t9/T9_E05_pool.json` (neu; Basis: `docs/content_review/t9/T9_E05.md`)
- 20 Fragen gemäß Pool-Schema (`needsReview`, ≥ 3 unabhängige HTTPS-Quellen-Hosts). Nachweis: `audit_exam_pools.py` Exit 0.

## `CONTENT-48` · `P1` · `OPEN` — 35-Fragen-Stufenexam-Pool `T8_S1`
- **Ziel-Dateien:** `docs/content_review/pools/exams/T8_S1_exam_pool.json` (neu; Basis: `docs/content_review/t8/T8_E01..04.md`)
- 35 eindeutige Fragen quer über `T8_E01`–`T8_E04` ohne Klon-Freischaltung in 1.0 (`needsReview`). Nachweis: `audit_exam_pools.py` Exit 0.

## `CONTENT-49` · `P1` · `OPEN` — 35-Fragen-Stufenexam-Pool `T9_S1`
- **Ziel-Dateien:** `docs/content_review/pools/exams/T9_S1_exam_pool.json` (neu; Basis: `docs/content_review/t9/T9_E01..05.md`)
- 35 eindeutige Fragen quer über `T9_E01`–`T9_E05` (`needsReview`). Nachweis: `audit_exam_pools.py` Exit 0.

## `CONTENT-50` · `P1` · `OPEN` — EN-Spiegel `T1_E01` (`needsReview`)
- **Ziel-Dateien:** `docs/content_review/en/t1/T1_E01.md` (neu; Basis: `docs/content_review/t1/T1_E01.md`)
- Strukturgleiche englische Übersetzung inkl. Frontmatter (`reviewStatus: needsReview`); Nachweis: `report_review_status.py` Exit 0.
