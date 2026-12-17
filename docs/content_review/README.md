# Content Review

## Zweck

Dieser Ordner definiert das verbindliche Format, die redaktionelle Prüfung und die Freigabe aller Lerninhalte der GrowCrafter Academy. Die Inhalte sind deutschsprachige Lerntexte für ein Spiel; sie sind keine Rechts-, Gesundheits- oder Anbauberatung.

## Verbindliche Qualitätsregeln

- Jeder Kursteil besitzt ein vollständiges YAML-Frontmatter mit `id`, `title`, `updatedAt`, `reviewStatus`, `learningGoals` und `sources`.
- Mindestens drei voneinander unabhängige, überprüfbare Quellen pro Kursteil. Bevorzugt werden Primärquellen, Hochschulen, wissenschaftliche Publikationen und etablierte öffentliche Fachstellen.
- Jede Quelle muss tatsächlich geöffnet, inhaltlich geprüft und für die konkrete Aussage relevant sein. Keine erfundenen Quellen, Zitate oder URLs.
- Basiswissen: 600–900 Wörter. Vertiefung: 800–1.200 Wörter. Kurze Zusammenfassung und klare Lernziele ergänzen.
- Im Basiswissen 1–2 kurze „Merke“-Boxen und eine „Fehler vermeiden“-Box verwenden; Humor bleibt sachlich und respektvoll.
- Zum Kursteil gehört ein Fragenpool mit 20 Multiple-Choice-Fragen (4 Optionen, genau eine richtige Antwort, Erklärung, Schwierigkeit, Abschnittsreferenz und Quellen).
- Fachbegriffe beim ersten Auftreten erklären. Aussagen von gesicherten Fakten, Näherungen und Spielvereinfachungen trennen.
- Rechtsangaben benötigen eine offizielle Primärquelle und ein Prüfdatum. Keine individuelle Rechtsberatung formulieren.
- Keine Gesundheits- oder Wirkversprechen, keine Konsumtipps, keine Kauf- oder Bezugsquellen, keine Marken- oder Lieferantenwerbung.
- Keine Übernahme längerer fremder Textpassagen. Inhalte eigenständig und präzise zusammenfassen.

## Statusmodell

| Status | Bedeutung | Verwendung |
|---|---|---|
| `draft` | Rohentwurf, noch nicht vollständig quellengeprüft | Interne Bearbeitung |
| `needsReview` | Inhalt und Quellen vorbereitet, fachliche/redaktionelle Prüfung offen | Entwicklung und Review |
| `approved` | Quellen, Fakten, Sprache, Recht und Lernziele geprüft | Release zulässig |

Nur `approved` darf in einem Release-Build geladen werden. Die App-Validierung weist fehlende Quellen und nicht freigegebene Inhalte zurück.

## Review-Ablauf

1. Teil anhand von `part_template.md` erstellen.
2. Quellen öffnen und jede tragende Aussage gegen mindestens eine geeignete Quelle prüfen.
3. Rechtsbezüge zusätzlich mit dem aktuellen Stand in `docs/legal/COMPLIANCE.md` und `docs/legal/legal_status.md` abgleichen.
4. Wortumfang, Lernziele, Begriffe, Verständlichkeit und Neutralität prüfen.
5. Status zunächst auf `needsReview` setzen; Datum in `updatedAt` aktualisieren.
6. Eine zweite fachkundige Person prüft Inhalt, Quellen, Rechtsstand und Lernkontrolle.
7. Erst nach dokumentierter Prüfung auf `approved` setzen und Änderung im Changelog festhalten.

## Dateien

- `part_template.md`: verbindliche Vorlage.
- `review_prompt.md`: Arbeits-Prompt für einen neuen Kursteil.
- `game_assets/runtime/content/de/indoor_basics/seeds_genetics.md`: Beispielteil und Formatmuster; bewusst noch `needsReview`.
