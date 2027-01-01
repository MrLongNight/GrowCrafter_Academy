# Lane `CONTENT` — Lerninhalte, Audio & TTS

> **Scope:** `lib/data/content/**`, `game_assets/runtime/content/**`, `docs/content_review/**`, `docs/audio/**`, `docs/assets/AUDIO_NEEDS_MATRIX.md`, `game_assets/audio/**`, `game_assets/runtime/audio/**`, `lib/core/audio/**`, `tool/content/**`, `tool/audio/**`. **Regeln/Kurzprompt:** [`TASKS.md`](../TASKS.md). Ein Task/Lauf; `REWORK` > `IN_PROGRESS`-Check > höchster `OPEN` (P0→P2). Docs-only-Tasks brauchen keinen CI-Lauf (D-076). KI-Entwürfe bleiben `needsReview`; `approved` setzt nur der Nutzer.
> **Quellen:** `docs/content_review/part_template.md` und `docs/content_review/deepsearch/` (`00_Master_Curriculum_SimParams.md`; `01_Recherche_Track1_Erde_Indoor.md`; `08_Recherche_Track8_Genetiker_Samen_und_Stecklinge.md`; `09_Recherche_Track9_Ernte_Trocknung_Curing_und_Lagerung.md`). 
> **Standard für `CONTENT-26`–`31`:** Entwurf nach `part_template.md` (Frontmatter `id`, `reviewStatus: needsReview`; Lernziele; `# Basiswissen`; `# Vertiefung`; `# Fragenpool-Entwurf` mit genau 5 Fragen, 4 Optionen, eine richtig; `# Quellenhinweise` mit ≥ 3 unabhängigen, geöffneten HTTPS-Quellen). Keine Marken, keine Verbrauchsanleitung, kein `approved`. Nachweis: `python3 tool/content/report_review_status.py --root docs/content_review/<t1|t8|t9>` Exit 0, `needsReview` steigt um 1; docs-only.

## `CONTENT-02` · `P0` · `READY_FOR_QM` — T1_E01 Basis-Textdatei (DE, `needsReview`)
- **Code-SHA:** `5b3d9b3b5b0b1b7cf37c3baea2e68a4735dd253c` · `docs/content_review/t1/T1_E01.md` · docs-only · Rechtsaussagen zur QM markiert.

## `CONTENT-21` · `P1` · `READY_FOR_QM` — T1_E02 Basis-Textdatei (DE, `needsReview`)
- **Code-SHA:** `0e7f164507e347383d7e64ccfeb5ddd59dda514f` · `docs/content_review/t1/T1_E02.md` · docs-only

## `CONTENT-22` · `P1` · `READY_FOR_QM` — T1_E03 Basis-Textdatei (DE, `needsReview`)
- **Code-SHA:** `4639d4b6ac45b5b33757538be783b9ce3b2c0e59` · `docs/content_review/t1/T1_E03.md` · docs-only

## `CONTENT-23` · `P1` · `READY_FOR_QM` — T8_E02 Basis-Textdatei (DE, `needsReview`)
- **Code-SHA:** `a3b5106892957b804699a402ee224925efb68c5a` · `docs/content_review/t8/T8_E02.md` · docs-only · Rechtsaussagen zur QM markiert.

## `CONTENT-24` · `P1` · `READY_FOR_QM` — T8_E03 Basis-Textdatei (DE, `needsReview`)
- **Code-SHA:** `5dbb027540ca07664bcda38a53562ad5c2a8c0e7` · `docs/content_review/t8/T8_E03.md` · docs-only · Rechtsaussagen zur QM markiert.

## `CONTENT-25` · `P1` · `READY_FOR_QM` — T9_E03 hygienisches Ernten und Masseverlust (DE, `needsReview`)
- **Code-SHA:** `874416e2b6c418aa684b3b357fd4477b0a77d15e` · `docs/content_review/t9/T9_E03.md` · docs-only

## `CONTENT-03` · `P1` · `READY_FOR_QM` — T9_E01/E02 Basis-Textdateien (DE, `needsReview`)
- **Code-SHA:** `45190db40f3a1c90d69bbbf8562fab555a96e090` (T9_E01), `04fc23a72de9bbaf3986778d19c1e190701d724d` (T9_E02) · `docs/content_review/t9/T9_E01.md`, `docs/content_review/t9/T9_E02.md` · docs-only

## `CONTENT-04` · `P1` · `READY_FOR_QM` — T8_E01 Basis-Textdatei (DE, `needsReview`)
- **Code-SHA:** `17d7e46bf8af3dbdbcd24f5e6ea80a3a23bb68fd` · `docs/content_review/t8/T8_E01.md` · docs-only

## `CONTENT-26` · `P1` · `READY_FOR_QM` — T1_E04 Pflanzsubstrat, Topfwahl und Keimung auf Erde (DE, `needsReview`)
- **Code-SHA:** `d2bdde3d7f54151dad4db150dcc6e571b8154ae5` · `docs/content_review/t1/T1_E04.md` · docs-only · Quellen und Fragenpool im Entwurf; Review ausstehend.

## `CONTENT-27` · `P1` · `READY_FOR_QM` — T1_E05 Richtig Gießen, Klima-Leitplanken und Basis-Düngung (DE, `needsReview`)
- **Code-SHA:** `97935323367de7e2587ca5cbef29e93388828cb7` · `docs/content_review/t1/T1_E05.md` · docs-only · Entwurf nach Dossier; Review ausstehend.

## `CONTENT-28` · `P1` · `OPEN` — T1_E06 Vom Blütenansatz bis zur rechtskonformen Basis-Ernte (DE, `needsReview`)
- **Ziel-Datei:** `docs/content_review/t1/T1_E06.md` · **Quelle:** `01_Recherche_Track1_Erde_Indoor.md`
- Rechtsaussagen zu Besitzgrenzen/Entsorgung nur mit amtlicher Primärquelle und Prüfdatum; als juristische QM-Prüfung markieren.

## `CONTENT-29` · `P1` · `OPEN` — T8_E04 Saatgut-Lagerung, Keimphysiologie und frühe Sämlings-Sicherheit (DE, `needsReview`)
- **Ziel-Datei:** `docs/content_review/t8/T8_E04.md` · **Quelle:** `08_Recherche_Track8_Genetiker_Samen_und_Stecklinge.md`; `game_assets/runtime/content/de/indoor_basics/seeds_genetics.md` nur als Bestandsmaterial.

## `CONTENT-30` · `P1` · `OPEN` — T9_E04 Sicheres Trocknen im Dunkeln: Klima und Luftbewegung (DE, `needsReview`)
- **Ziel-Datei:** `docs/content_review/t9/T9_E04.md` · **Quelle:** `09_Recherche_Track9_Ernte_Trocknung_Curing_und_Lagerung.md`

## `CONTENT-31` · `P1` · `OPEN` — T9_E05 Einstieg in das Curing und sichere Lagerung im Glas (DE, `needsReview`)
- **Ziel-Datei:** `docs/content_review/t9/T9_E05.md` · **Quelle:** `09_Recherche_Track9_Ernte_Trocknung_Curing_und_Lagerung.md`

## `AUDIO-05B` · `P1` · `BLOCKED` *(wartet auf Nutzer-Hörfreigabe der OGG-Cues)* — Freigegebene OGG-Cues anbinden
- Sobald Cues freigegeben sind, über `OggAudioService`, `audio_manifest.json`, `AudioCueDispatcher` und `AudioCueManifestBridge` einbinden.

## `AUDIO-03` · `P2` · `BLOCKED` — TTS / Voice (`qwen3-tts`)
- Geparkt für Stufe 3/5 (nicht gestrichen).
