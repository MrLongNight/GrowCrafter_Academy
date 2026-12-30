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
- **Einheitliche Sollvorgabe (Entscheidung 30.12.2026):** Jeder Unit-Fragenpool umfasst unabhängig von Tier 1/2/3 exakt **20 Fragen**. Die Zahl der pro Versuch gezogenen Fragen bleibt eine getrennte Gameplay-Regel (Tier 1/2: 5; Tier 3: 6). Stufen-Abschlussprüfungen sind separate Pools und bleiben bei 35 Fragen.
- **Umsetzung in diesem Lauf:** `docs/content_review/README.md`, `docs/content_review/CONTENT_MATRIX.md` und `game_assets/runtime/data/skill_tree.json` wurden auf 20 Fragen je Unit-Pool vereinheitlicht. `docs/content_review/review_prompt.md` verlangte bereits 20 und bleibt unverändert. Keine Inhaltsdateien erzeugt, keine Freigabe erteilt, kein Status auf `approved` gesetzt.
- **Prüflauf 30.12.2026, 19:29 CET – Umsetzungsblocker konkretisiert:** `CONTENT-05` bleibt der höchste ausführbare CONTENT-Task; `AUDIO-05` ist mangels Nutzer-Hör-/Runtime-Freigaben seiner Cue-Kandidaten nicht ausführbar, `CONTENT-06` wartet weiterhin auf das T1-Einzeldossier `01_`. Für `CONTENT-05` sind Unit-Sollgröße (20) und Exam-Abgrenzung (35) jetzt konsistent. Das Gate kann dennoch nicht belastbar implementiert/getestet werden: Die freigegebenen Spezifikationsdateien definieren keinen verbindlichen Repository-Pfad bzw. Dateinamensvertrag für die separaten Unit-Fragenpool-JSONs und es liegt kein repräsentatives Pool-Artefakt vor, gegen das das vollständige Feld-/Referenzschema getestet werden könnte. Die Runtime-Matrix weist die Pools als fehlend aus. Der vorhandene Loader prüft nur Markdown-Frontmatter und mindestens drei Source-Strings; er implementiert weder Quellen-Erreichbarkeit noch Fragenpool-Validierung. Ein frei erfundener Poolpfad oder ein nur angenommener Schema-Vertrag würde das Release-Gate unzuverlässig machen. Zusätzlich existiert für den aktuellen `main`-SHA `e5f39673864fd2f54687f568a359fd67ea81929a` kein zugeordneter Push-Workflow-Lauf (GitHub Actions liefert für diesen exakten SHA eine leere Run-Liste); daher ist kein CI-Nachweis verfügbar.
- **Benötigte Eingaben für die Fortsetzung:** (1) verbindlicher Pfad-/Namensvertrag für Unit-Fragenpool-JSONs, (2) ein repräsentatives vollständiges JSON-Poolbeispiel inklusive `sectionRef`-Referenz und Quellenfeldern, (3) Definition, ob Quellen-Erreichbarkeit beim Gate live per HTTP oder über einen gepflegten Offline-Nachweis geprüft werden soll. Danach Gate und Regressionstests implementieren; bis dahin fail-closed bleiben und keine Pools oder Freigaben erfinden.
- **Noch offen:** Das read-only/fail-closed Release-Gate samt Tests ist noch nicht implementiert. Die derzeit fehlenden DE-/EN-Unit-Artefakte und Unit-Fragenpools müssen vom Gate als unvollständig erkannt werden; erreichbare Quellen und vollständige Fragenfelder sind ebenfalls zu prüfen.
- **Nächster Schritt:** Gate und Tests an einem etablierten Tool-/Testort implementieren; fehlende Runtime-Inhalte dürfen nicht durch Platzhalter oder erfundene Lerninhalte kaschiert werden.

- **Folgeprüfung 30.12.2026, 19:38 CET:** Aktueller `main`-HEAD bei Prüfung: `59e647f7f8ef65386015685ba55502048fa872c3`. Für exakt diesen SHA liefert GitHub Actions keine Push-Workflow-Runs (leere Run-Liste). Der einzige Commit-Status ist `pre-commit.ci - push: error during ci config` (Status `error`, [Lauf 1798655579](https://results.pre-commit.ci/run/github/1486432070/1798655579.gSvRD_f1TTCi_jiRLAxXBw)); gemäß Lane-Regel wird dieser nicht als fachlicher CI-Run gewertet. Damit liegt für diesen SHA kein vollständig grüner CI-Nachweis vor. `READY_FOR_QM` bleibt ausgeschlossen. Die drei fehlenden Eingaben unten sind weiterhin nicht durch Repository-Artefakte ersetzt worden; Gate-Implementierung bleibt deshalb fail-closed blockiert.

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
