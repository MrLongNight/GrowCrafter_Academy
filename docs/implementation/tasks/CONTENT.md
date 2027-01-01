# Lane `CONTENT` — Lerninhalte, Audio & TTS

> **Scope:** `lib/data/content/**`, `game_assets/runtime/content/**`, `docs/content_review/**`, `docs/audio/**`, `docs/assets/AUDIO_NEEDS_MATRIX.md`, `game_assets/audio/**`, `game_assets/runtime/audio/**`, `lib/core/audio/**`, `tool/content/**`, `tool/audio/**`. **Regeln/Kurzprompt:** [`TASKS.md`](../TASKS.md). Ein Task/Lauf; `REWORK` > `IN_PROGRESS`-Check > höchster `OPEN` (P0→P2). Docs-only-Tasks brauchen keinen CI-Lauf (D-076). KI-Entwürfe bleiben `needsReview`; `approved` setzt nur der Nutzer.
> **Quellen:** `docs/content_review/part_template.md` und `docs/content_review/deepsearch/` (`00_Master_Curriculum_SimParams.md`; `01_Recherche_Track1_Erde_Indoor.md`; `08_Recherche_Track8_Genetiker_Samen_und_Stecklinge.md`; `09_Recherche_Track9_Ernte_Trocknung_Curing_und_Lagerung.md`). 
> **Standard für `CONTENT-26`–`31`:** Entwurf nach `part_template.md` (Frontmatter `id`, `reviewStatus: needsReview`; Lernziele; `# Basiswissen`; `# Vertiefung`; `# Fragenpool-Entwurf` mit genau 5 Fragen, 4 Optionen, eine richtig; `# Quellenhinweise` mit ≥ 3 unabhängigen, geöffneten HTTPS-Quellen). Keine Marken, keine Verbrauchsanleitung, kein `approved`. Nachweis: `python3 tool/content/report_review_status.py --root docs/content_review/<t1|t8|t9>` Exit 0, `needsReview` steigt um 1; docs-only.

## `CONTENT-28` · `P1` · `READY_FOR_QM` — T1_E06 Vom Blütenansatz bis zur rechtskonformen Basis-Ernte (DE, `needsReview`)
- **Ziel-Datei:** `docs/content_review/t1/T1_E06.md` · **Quelle:** `01_Recherche_Track1_Erde_Indoor.md`
- **Inhalts-Commit:** `318d380201d4573cbf98d2789934b1e190a4cf13` · Docs-only gemäß D-076; kein CI-Lauf erforderlich.
- Rechtsaussagen sind mit amtlichen Einzelvorschriften und Prüfdatum belegt; wegen der am 21.12.2026 verkündeten, in der amtlichen Datenbank noch nicht abschließend dokumentierten Änderung ist die juristische QM-Prüfung vor Freigabe zwingend.

## `CONTENT-29` · `P1` · `READY_FOR_QM` — T8_E04 Saatgut-Lagerung, Keimphysiologie und frühe Sämlings-Sicherheit (DE, `needsReview`)
- **Ziel-Datei:** `docs/content_review/t8/T8_E04.md` · **Quelle:** `08_Recherche_Track8_Genetiker_Samen_und_Stecklinge.md`; `game_assets/runtime/content/de/indoor_basics/seeds_genetics.md` nur als Bestandsmaterial.
- **Inhalts-Commit:** `e65f5f921117d958389d6f2c0ecc0726b2b5ce24` · Docs-only gemäß D-076; kein CI-Lauf erforderlich.

## `CONTENT-30` · `P1` · `OPEN` — T9_E04 Sicheres Trocknen im Dunkeln: Klima und Luftbewegung (DE, `needsReview`)
- **Ziel-Datei:** `docs/content_review/t9/T9_E04.md` · **Quelle:** `09_Recherche_Track9_Ernte_Trocknung_Curing_und_Lagerung.md`

## `CONTENT-31` · `P1` · `OPEN` — T9_E05 Einstieg in das Curing und sichere Lagerung im Glas (DE, `needsReview`)
- **Ziel-Datei:** `docs/content_review/t9/T9_E05.md` · **Quelle:** `09_Recherche_Track9_Ernte_Trocknung_Curing_und_Lagerung.md`

## `AUDIO-05B` · `P1` · `BLOCKED` *(wartet auf Nutzer-Hörfreigabe der OGG-Cues)* — Freigegebene OGG-Cues anbinden
- Sobald Cues freigegeben sind, über `OggAudioService`, `audio_manifest.json`, `AudioCueDispatcher` und `AudioCueManifestBridge` einbinden.

## `AUDIO-03` · `P2` · `BLOCKED` — TTS / Voice (`qwen3-tts`)
- Geparkt für Stufe 3/5 (nicht gestrichen).
