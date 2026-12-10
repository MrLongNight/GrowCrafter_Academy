# Prompt: GrowCrafter Academy – Kursteil erstellen

Erstelle genau einen deutschsprachigen Kursteil für GrowCrafter Academy. Verwende die verbindliche Vorlage aus `docs/content_review/part_template.md`.

## Umfang und Aufbau

- Vollständiges YAML-Frontmatter: `id`, `title`, `updatedAt`, `reviewStatus: needsReview`, 3–5 `learningGoals`, mindestens drei unabhängige `sources`.
- Basiswissen: 600–900 Wörter.
- Vertiefung: 800–1.200 Wörter.
- 1–2 kurze „Merke“-Boxen mit zurückhaltendem Humor und eine „Fehler vermeiden“-Box.
- Kurze Zusammenfassung und klarer Bezug zum Spielmodell.
- Erkläre Fachbegriffe beim ersten Auftreten und trenne gesicherte Fakten von Vereinfachungen.

## Recherche und Quellen

- Öffne jede Quelle und prüfe, ob sie die Aussage tatsächlich stützt.
- Nutze bevorzugt Primärquellen, öffentliche Fachstellen, Hochschulen und wissenschaftliche Publikationen.
- Rechtsangaben ausschließlich mit aktueller amtlicher Quelle und Prüfdatum.
- Erfinde keine Quellen, Zitate, Zahlen oder rechtlichen Aussagen.
- Paraphrasiere eigenständig; keine längeren Übernahmen.

## Harte Inhaltsgrenzen

- Keine Gesundheits-, Heil- oder Wirkversprechen.
- Keine Konsumtipps, Kaufberatung, Bezugsquellen, Lieferanten oder Marken.
- Keine individuelle Rechtsberatung. Gesetzeslage knapp, neutral und mit Stand/Quelle darstellen.
- Keine unbelegten Ertrags-, Potenz- oder Qualitätsversprechen.
- Keine unnötigen Schritt-für-Schritt-Anleitungen außerhalb des freigegebenen Spiel- und Lernumfangs.

## Fragenpool

Erzeuge zusätzlich 20 Multiple-Choice-Fragen als separates JSON im Schema von `ExamPool`: `id`, `partId`, `sectionRef`, `text`, genau vier `answers`, `correctIndex`, `explanation`, `difficulty` (`easy`, `medium`, `hard`), mindestens zwei `sources` und `reviewStatus: needsReview`. Jede Frage muss durch den Lerntext und die Quellen gestützt sein. Keine doppelten Fragen oder Mehrdeutigkeiten.

## Ergebnis

Gib zwei klar getrennte Artefakte aus: die vollständige Markdown-Datei einschließlich Frontmatter und den JSON-Fragenpool. Setze beide Status auf `needsReview`; niemals selbstständig auf `approved`. Weise am Ende auf offene Fakten- oder Rechtsfragen hin, statt sie zu erraten.

