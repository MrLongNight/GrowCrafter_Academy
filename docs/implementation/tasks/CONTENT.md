# Lane `CONTENT` — Lerninhalte, Audio & TTS

> Vereint `CONTENT` + `AUDIO`. **Scope:** `lib/data/content/**`, `game_assets/runtime/content/**`, `docs/content_review/**`, `docs/audio/**`, `docs/assets/AUDIO_NEEDS_MATRIX.md`, `game_assets/audio/**`, `game_assets/runtime/audio/**`, `lib/core/audio/**`.
> KI-Entwürfe sind `needsReview`; `approved` setzt nur der Nutzer. `pre-commit.ci - push: error during ci config` ignorieren (keine `.pre-commit-config.yaml`).
> **Batch- & Entblockungs-Regel:** Alle in dieser Lane referenzierten Docs/Specs unter `docs/` sind ausdrücklich zum **Lesen** freigegeben. Pro Stundenlauf **möglichst mehrere unabhängige `OPEN`-Tasks** abarbeiten — ist ein Task blockiert, Blocker in 1 Bullet dokumentieren und **sofort mit dem nächsten unblockierten `OPEN`-Task fortfahren** (nie den Lauf still beenden).

## `AUDIO-05` · `P1` · `OPEN` — Runtime-Integration (OGG)
- Freigegebene Cues als OGG einbinden inkl. Lautstärke/Mute, Audio-Fokus, Pause/Resume & fehlende-Datei-Test.

## `CONTENT-05` · `P1` · `OPEN` — Release-Gate Inhalte
- Prüfskript für vollständige Units, erreichbare Quellen, Fragenpools und `approved`-Status.
- Gate muss read-only und fail-closed prüfen: Frontmatter/Reviewstatus, Unit-Vollständigkeit DE+EN, Quellen-URLs sowie Tier-Poolgrößen und Fragefelder gemäß Review-Vertrag; es darf niemals Inhalte auf `approved` setzen.
- **Ermittelte Artefaktkonvention (Prüfung 30.12.2026):** Der Runtime-Loader bildet `game_assets/runtime/content/<language>/<courseId>/<partId>.md` (`language`: `de` oder `en`). Das Review-Format verlangt Markdown-Frontmatter mit `id`, `title`, `updatedAt`, `reviewStatus`, `learningGoals`, `sources`; Fragenpools sind separate JSON-Artefakte mit `id`, `partId`, `sectionRef`, `text`, vier `answers`, `correctIndex`, `explanation`, `difficulty`, mindestens zwei `sources` und `reviewStatus`. KI-Artefakte bleiben `needsReview`.
- **Noch nicht implementierbar – konkrete Konflikte:** `docs/content_review/README.md` und die CONTENT-Matrix/`skill_tree.json` definieren Unit-Poolgrößen mit 20/25/25 Fragen (Tier 1/2/3); `docs/content_review/review_prompt.md` fordert dagegen pauschal 20 Fragen je Unit. Ein fail-closed Gate kann Tier-2/3-Pools deshalb nicht ohne verbindliche Auflösung dieser widersprüchlichen Vorgabe als vollständig bewerten. Außerdem sind in den geprüften Runtime-Verzeichnissen derzeit keine Unit-Markdown- oder JSON-Pooldateien vorhanden (DE enthält nur den Ordner `indoor_basics`, EN nur `.gitkeep`); ein Vollständigkeitslauf wäre daher aktuell nur ein erwartetes Fail-closed-Ergebnis.
- **Erforderliche Entscheidung:** Soll für Tier 2/3 die Runtime-/Matrix-Vorgabe 25 gelten und der Review-Prompt angepasst werden, oder soll die Runtime-/Matrix-Vorgabe geändert werden? Bis zur Entscheidung keine der beiden Vorgaben stillschweigend bevorzugen.
- **Umsetzung in diesem Lauf:** Kein Prüfskript hinzugefügt, da die widersprüchliche Sollgröße die fachliche Pass-Bedingung verändert und ein neu erfundener Speicherort/Testvertrag nicht durch die Task-Unterlagen festgelegt ist. Keine Inhaltsdateien erzeugt, keine Freigabe erteilt, kein Status auf `approved` gesetzt.
- **Nächster Schritt:** Nach dokumentierter Entscheidung die Poolregel konsistent festlegen und anschließend das read-only/fail-closed Gate samt Tests an einem im Repository etablierten Skript-/Testort implementieren.

## `CONTENT-06` · `P1` · `OPEN` — `T1`-Einsteiger-Übersicht + 2 SVG-Infografiken (Single Source of Truth)
- **Eine Basisdatei pro Kursbaustein** als Source of Truth für **eBook**, **Podcast „Weedify“** und **Video „WeedTube“** (gleiche Fakten/Regeln; XP fest aus `skill_tree.json`: **`+60 XP`** / **`+250 XP`**; `T1_E04` inkl. `seedshop_starter_bridge`).
- Gemini-PDF-Export wird nicht weiter verfolgt: die 2 fehlenden Infografiken (1. Lernpfad `T1_E01–E06`, 2. 3-Stufen-/Freischalt-Ablauf) sauber als **SVG** mit exakten deutschen Labels in `docs/content_review/` anlegen (optional später HTML/SVG→PDF per Workflow).

## `CONTENT-02` · `P0` · `BLOCKED` — T1 komplett (DE + EN + Fragenpools)
- **GESTOPPT:** Vorzeitige `t1_e01_*`-Entwürfe aus `7ecff7d2` wurden gelöscht. `00_Master_Curriculum_SimParams.pdf` (1:1-Match, 157/157 Einheiten) und `T2–T5` (v1.1+) liegen vor; es fehlt noch das **Einzel-Dossier `01_` (T1)** vom Nutzer. Keine eigenen Kurstexte/Fragen schreiben!

## `CONTENT-03` · `P1` · `BLOCKED` — T9 (Ernte, Trocknung, Curing)
- Wartet auf das **Einzel-Dossier `09_` (T9)** vom Nutzer — keine Fragen vorab erstellen.

## `CONTENT-04` · `P1` · `BLOCKED` — T8 (Genetik/Samen, ohne Klone in 1.0)
- Wartet auf das **Einzel-Dossier `08_` (T8)** vom Nutzer (`seeds_genetics.md` bereits vorhanden).

## `AUDIO-03` · `P2` · `BLOCKED` — TTS / Voice (`qwen3-tts`)
- Geparkt für Stufe 3/5 (nicht gestrichen).
