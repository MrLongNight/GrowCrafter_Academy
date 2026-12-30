# Content Review

## Zweck

Dieser Ordner definiert das verbindliche Format, die redaktionelle Prüfung und die Freigabe aller Lerninhalte der GrowCrafter Academy. Die Inhalte sind deutschsprachige Lerntexte für ein Spiel; sie sind keine Rechts-, Gesundheits- oder Anbauberatung.

## Verbindliche Qualitätsregeln

- Jeder Kursteil besitzt ein vollständiges YAML-Frontmatter mit `id`, `title`, `updatedAt`, `reviewStatus`, `learningGoals` und `sources`.
- Mindestens drei voneinander unabhängige, überprüfbare Quellen pro Kursteil. Bevorzugt werden Primärquellen, Hochschulen, wissenschaftliche Publikationen und etablierte öffentliche Fachstellen.
- Jede Quelle muss tatsächlich geöffnet, inhaltlich geprüft und für die konkrete Aussage relevant sein. Keine erfundenen Quellen, Zitate oder URLs.
- **Keine Zweiteilung in Basiswissen / Vertiefung** (`00_Master_Curriculum_SimParams.pdf`): die Kompetenzsteigerung erfolgt über drei Stufen — **Einsteiger** (kompakt, Erst-Durchgang ohne Vorwissen), **Standard** (pH, EC, VPD, DLI, Diagnose) und **Experte** (Massenbilanz, Crop Steering, Spektral-Physiologie, `a_w`, Genetik).
- **Fragenpool-Größen:** Jeder Unit-Fragenpool umfasst in allen drei Stufen (Einsteiger, Standard, Experte) einheitlich **20 Fragen**. Pro Versuch werden gemäß `skill_tree.json` Tier 1/2 jeweils 5 und Tier 3 jeweils 6 Fragen gezogen. Stufen-Abschlussprüfungen sind separate Pools mit **35 Fragen** (je 4 Optionen, genau 1 richtig, Erklärung, Schwierigkeit, Abschnittsreferenz und ≥ 2 Quellen).
- Einsteiger-Einheiten nutzen kompakte „Merke“- und „Fehler vermeiden“-Hinweise; Humor bleibt sachlich und respektvoll.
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
