# Lane `CONTENT` — Lerninhalte & Prüfungen

> Im Chat nur kurz; Details hier. Max. 5 `OPEN`-Tasks. KI-Entwürfe sind immer `needsReview`; `approved` setzt nur der Nutzer.

## `CONTENT-01` · `P0` · `OPEN` — Inhaltsplan und Struktur
- **Ziel:** Vollständige Matrix aller Units/Prüfungen für T1, T8, T9 (DE/EN, Text, Fragen, Quellen, Status).
- **Scope:** `docs/content_review/**`, `pubspec.yaml` (mit `GAME-07` abstimmen).
- **Abhängigkeiten:** keine.
- **Schritte:** Aus `skill_tree.json` extrahieren, Ordnerschema festlegen.
- **Abnahme:** Matrix deckt T1, T8, T9 vollständig ab.

## `CONTENT-02` · `P0` · `OPEN` — T1 komplett (DE + EN + Fragenpools)
- **Ziel:** Vollständige T1-Units inkl. ≥ 15 Fragen je Prüfung und ≥ 2 Quellen je Frage (D-051).
- **Scope:** `lib/data/content/**` (oder vereinbartes Content-Verzeichnis).
- **Abhängigkeiten:** `CONTENT-01`.
- **Schritte:** DE + EN erstellen, `seeds_genetics.md` in T8 einordnen.
- **Abnahme:** Status `needsReview`, Quellen prüfbar, ≥ 15 Fragen/Prüfung.

## `CONTENT-03` · `P1` · `OPEN` — T9 (Ernte, Trocknung, Curing)
- **Ziel:** DE + EN Units und Fragenpool für T9 (`needsReview`).
- **Scope:** Content-Verzeichnis.
- **Abhängigkeiten:** `CONTENT-01`.
- **Schritte:** Analog T1 erstellen.
- **Abnahme:** ≥ 15 Fragen/Prüfung, ≥ 2 Quellen/Frage.

## `CONTENT-04` · `P1` · `OPEN` — T8 (Genetik/Samen, ohne Klone in 1.0)
- **Ziel:** DE + EN Units und Fragenpool für T8 (`needsReview`); Klone-Teil für Stufe 5 markieren.
- **Scope:** Content-Verzeichnis.
- **Abhängigkeiten:** `CONTENT-01`.
- **Schritte:** `seeds_genetics.md` integrieren und erweitern.
- **Abnahme:** ≥ 15 Fragen/Prüfung, ≥ 2 Quellen/Frage.

## `CONTENT-05` · `P1` · `OPEN` — Release-Gate Inhalte
- **Ziel:** Automatisierter CI-Check für Pflicht-Units, Quellen, Fragenpools und `approved`-Status vor Release.
- **Scope:** `tool/check_content.dart` oder Python-Pendant + Tests.
- **Abhängigkeiten:** `CONTENT-02`.
- **Schritte:** Prüfskript + Rechtsaussagen gegen `docs/legal/legal_status.md` abgleichen.
- **Abnahme:** Skript meldet fehlende Units/Quellen zuverlässig.

<!-- Backlog:
- CONTENT-06 (P2): Ereignis-Lernlinks & Humor/Meilenstein-Texte DE/EN
-->
