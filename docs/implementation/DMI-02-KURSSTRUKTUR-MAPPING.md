# DMI-02 – Kurs-, Stage-, Unit- und Seminar-Mapping

**Stand:** 15.12.2026  
**Status:** Strukturabgleich und Ziel-Mapping abgeschlossen; Runtime-Navigation und Persistenz bleiben bis zur Freigabe der relevanten ADRs gesperrt.

## 1. Verbindliche Quellstruktur

Die Datenquelle ist `game_assets/runtime/data/skill_tree.json` (Schema `1.1.0`). Ihre Hierarchie ist eigenständig:

`AcademySkillTree → Track → Stage → Unit`

Ein Track enthält geordnete Stufen (Tier 1–3). Jede Stage besitzt eine explizite `prerequisite_stage_ids`-Liste, eigene Prüfungsparameter und mehrere Units. Units enthalten stabile IDs, Titel und eine Liste `unlocks_categories[]`. Die Quelle enthält keine Markdown-Content-Referenz und keine ausformulierten Unit-Quizfragen.

| Track | Thema | Stages | Units | MVP-Kern |
|---|---|---:|---:|---|
| T1 | Erde und Indoor-Bedarf | 3 | 20 | Ja |
| T2 | Erde und Outdoor-Bedarf | 3 | 17 | Nein |
| T3 | Indoor Living Soil und Organik | 3 | 17 | Nein |
| T4 | Outdoor Living Soil und Bodenleben | 3 | 17 | Nein |
| T5 | Wasserhaltende Substrate (Kokos & Steinwolle) | 3 | 17 | Nein |
| T6 | Durchfluss-Substrate und Tank-Systeme | 3 | 17 | Nein |
| T7 | Substratfreie Hydro- und Aero-Technik | 3 | 17 | Nein |
| T8 | Genetik, Samen und Stecklinge | 3 | 17 | Ja |
| T9 | Ernte, Trocknung und Lagerung / Curing | 3 | 18 | Ja |
| **Gesamt** | **9 Tracks** | **27** | **157** | **3 Kerntracks** |

Die drei MVP-Kerntracks sind ausschließlich über `is_mvp_core: true` in den Quelldaten gekennzeichnet. Die übrigen Tracks bleiben als spätere Inhalte erhalten, dürfen aber nicht als MVP-Pflichtumfang vorausgesetzt werden.

## 2. Zielabbildung auf die Anwendung

| Quelldaten | Ziel-Domäne | Abgrenzung zur bestehenden Kursdomäne |
|---|---|---|
| Track | `AcademyTrack` | Kein `CourseTrack`-Enum-Zwang; Quell-ID und Metadaten erhalten. |
| Stage | `AcademyStage` | Eigene Tier-/Prerequisite-/Exam-Metadaten; kein `CoursePart`. |
| Unit | `AcademyUnit` | Eigene stabile Unit-ID, Titel und Kategorie-Unlocks; keine künstliche `Section`. |
| Seminar | `AcademySeminar` | Eigenständige optionale Lernstrecke; nicht als regulärer Track tarnen. |
| Unit-/Stage-/Seminar-Fortschritt | versionierter Academy-Progress | Nicht in `CourseProgress` oder `completedPartKeys` umdeuten. |

Die bestehenden Klassen `Course`, `CoursePart`, `Section`, `CourseProgress`, `ExamEngine` und `CourseUnlockMap` bleiben für den bisherigen redaktionellen MVP-Kursbestand zuständig. Sie sind keine kompatible Laufzeitrepräsentation der neuen Skill-Tree-Hierarchie.

Empfohlene Navigationsstruktur:

1. Academy-Übersicht: MVP-Kerntracks zuerst, spätere Tracks als gesondert verfügbare Inhalte.
2. Track-Ansicht: drei geordnete Stages samt Status und expliziten Stage-Voraussetzungen.
3. Stage-Ansicht: Units in Quellreihenfolge, Unit-Quiz-Regeln und Stage-Prüfung getrennt darstellen.
4. Unit-Ansicht: Lerninhalt, Quiz und Kategorie-Unlocks erst aktivieren, wenn Content-/Quiz-Daten vollständig und geprüft vorliegen.
5. Seminarbereich: acht optionale Seminare, jeweils mit eigenem Fortschritt und eigener Prüfung.

Das ist ein Ziel-Mapping, keine Freigabe, bereits fehlende Inhalte durch Platzhalter oder fingierte Lektionen zu ersetzen.

## 3. Stage-Progression und Prüfungen

- Stage-Voraussetzungen werden aus `prerequisite_stage_ids` gelesen und als gerichtete Abhängigkeiten validiert. Eine Stage ohne Voraussetzungen ist der Einstieg ihres Tracks.
- Tier 1/2/3 und ihre Labels stammen aus den Quelldaten; keine Ableitung allein aus Unit-ID-Präfixen.
- `unit_quiz_rules_by_tier` definiert Unit-Quiz-Fragenzahl, Poolgröße, Bestehensgrenze, Zeitlimit und XP. Die `stage.exam`-Parameter sind davon getrennt.
- Die acht Seminare haben jeweils eigene Prüfungsparameter in `special_seminars[].exam`.
- Die Quelle enthält keine Unit-Quiz-Pools und keine einzelnen Fragen. Poolgrößen sind Sollwerte, keine vorhandenen Fragenbestände.
- Die Stage-Exam-Poolgrößen und Unit-Quiz-Poolgrößen dürfen nicht mit dem bestehenden `ExamEngine`-Fragenpool gleichgesetzt werden, bevor Frage-IDs, Abdeckung, Quellen und Review-Status nachgewiesen sind.

## 4. Seminare: explizite Content-Lücke

Die Quelle enthält acht Seminar-Metadatensätze (`SEM_01` bis `SEM_08`) mit jeweils `units_count: 3`, empfohlenen Voraussetzungen, Unlock-Kategorien und Prüfungsparametern. Sie enthält keine konkreten Seminar-Unit-Objekte.

Damit fehlen **24 Seminar-Units** sowie deren Lerninhalte und Quizfragen. Diese sind als Content-Produktion zu planen. Bis dahin dürfen Seminar-Metadaten in einer Übersicht angezeigt werden, aber es darf kein scheinbar spielbarer Drei-Unit-Kurs generiert werden.

## 5. MVP-Ladeumfang

- **MVP-Kern:** T1, T8 und T9 – anhand des expliziten `is_mvp_core`-Flags.
- **Nicht-MVP:** T2 bis T7 – im Datenbestand vorhanden, aber nicht Teil des gekennzeichneten Kernumfangs.
- Die Daten können weiterhin vollständig read-only validiert werden. Die spätere Laufzeit darf Kerntracks und optionale Tracks getrennt filtern, ohne die Quelldaten zu duplizieren oder IDs umzuschreiben.
- T8 verweist auf `S02_seedshop`; T1 und T9 auf `S01_growshop`. Das ist Shop-Domänen-Metadatum und keine automatische Szenen-Navigation.

## 6. Noch offene Voraussetzungen für Runtime-Code

1. DMI-ADR-02 freigeben: separater, versionierter Save-Namespace für Track-/Stage-/Unit-/Seminar-Fortschritt.
2. DMI-ADR-01 freigeben: eindeutige fachliche Regel, wann Unit-Abschlüsse Shop-Produkte freischalten; Stage-Prüfungen nicht implizit hinzuerfinden.
3. Datenvertrag für Unit-Content-Referenzen, Lernziele, Quellen und Review-Status definieren.
4. Tatsächliche Unit-Quizfragen und Stage-Prüfungsfragen mit eindeutigen IDs, Quellen und Review-Status bereitstellen.
5. Für Seminare 24 konkrete Unit-Datensätze sowie zugehörige Inhalte und Fragen erstellen.
6. Erst danach Academy-Navigation, Progress-Service und Quiz-Integration implementieren und separat testen.

## 7. Abnahmekriterien für DMI-02 Runtime

- Alle neun Tracks, 27 Stages und 157 Units werden verlustfrei und in Quellreihenfolge geladen.
- Alle Track-, Stage- und Unit-IDs sind eindeutig; alle Stage-Prerequisites zeigen auf existierende Stages und bilden keine Zyklen.
- MVP-Filter liefert exakt T1, T8 und T9; optionale Tracks bleiben erreichbar, aber klar vom MVP-Kern getrennt.
- Stage-Freischaltung folgt ausschließlich den expliziten Voraussetzungen und der später freigegebenen Abschlussregel.
- Unit-, Stage- und Seminar-Fortschritt bleibt getrennt vom bisherigen `CourseProgress`-Save.
- Fehlende Content-/Quizdaten blockieren die jeweilige Aktivität sichtbar und führen nicht zu Dummy-Lektionen oder fingierten Prüfungen.
- Die acht Seminare werden als Metadaten erkannt; ein Start ist erst möglich, wenn alle drei Units je Seminar vollständig vorliegen.
- Bestehende MVP-Kurse, Unlocks und Saves bestehen ihre Regressionstests unverändert.
