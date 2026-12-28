# Lane `CONTENT` — Lerninhalte & Prüfungen

> Im Chat nur kurz; Details hier. Regeln: `docs/content_review/`, G15, D-054. KI-Entwürfe sind immer `needsReview`; `approved` setzt nur der Nutzer.

## `CONTENT-01` · `P0` · `OPEN` — Inhaltsplan und Struktur
- Aus `skill_tree.json` alle Units/Prüfungen für T1, T8, T9 als Matrix (DE/EN, Text, Fragen, Quellen, Status). Ordnerschema festlegen, `pubspec.yaml`-Einträge ergänzen (mit `GAME-07` abstimmen).

## `CONTENT-02` · `P0` · `OPEN` — T1 komplett (DE + EN + Fragenpools)
- Pool ≥ 15 Fragen je Prüfung, je Frage ≥ 2 Quellen (D-051). Vorhandenes `seeds_genetics.md` in T8 einordnen. Blockiert M-B.

## `CONTENT-03` · `P1` · `OPEN` — T9 (Ernte, Trocknung, Curing)

## `CONTENT-04` · `P1` · `OPEN` — T8 (Genetik/Samen, ohne Klone)

## `CONTENT-05` · `P1` · `OPEN` — Release-Gate Inhalte
- CI-Check: jede Pflicht-Unit DE+EN vorhanden, Quellen erreichbar, Fragenpool vollständig, für Release `approved`. Rechtsaussagen mit Stand-Datum gegen `docs/legal/legal_status.md` prüfen.

## `CONTENT-06` · `P2` · `OPEN` — Ereignis-Lernlinks
- Alle Lerninhalts-IDs aus Ernte-/Tod-Auswertung zeigen auf existierende Abschnitte; Humor/Meilenstein-Texte DE/EN.
