# Task-Index (3 Spezialisten-Lanes)

> **Gesamtplan:** [`MVP-Implementierungsplan.md`](MVP-Implementierungsplan.md) · **Entscheidungen:** `D-075`, `D-076`, `D-077`

| Lane | Datei | Thema | Ziel-Vorrat |
| --- | --- | --- | --- |
| `ENGINE` | [`tasks/ENGINE.md`](tasks/ENGINE.md) | CI, `flutter_scene`, Simulation, Balance, Compliance & Release (`DEV` + `GAME`) | **≥ 6 `OPEN`** |
| `WORLD` | [`tasks/WORLD.md`](tasks/WORLD.md) | Szenen, Editor, Stadtkarte, S04-Growzelt, 3D-Pflanzen, Assets & Charakter-Pipeline (`WORLD` + `ASSETS` + `CHAR`) | **≥ 6 `OPEN`** |
| `CONTENT` | [`tasks/CONTENT.md`](tasks/CONTENT.md) | Kurs-Tooling, SVGs, Fragenpool-Loader, l10n, Audio-Engine & Kurse (`CONTENT` + `AUDIO`) | **≥ 6 `OPEN`** |

> **CI-Protokoll:** [`tasks/CI-QA.md`](tasks/CI-QA.md) — eigene Datei des CI-QA-Agents.

## Arbeitsregeln (kompakt, für alle Läufe)
1. **Ein Task pro Lauf:** `REWORK` zuerst, dann laufenden `IN_PROGRESS`-Task prüfen, sonst höchster `OPEN`-Task (`P0` vor `P1` vor `P2`). Ziel-Dateien dürfen sich nicht mit einem laufenden Task derselben Lane überschneiden.
2. **Lokal zuerst:** Wer Flutter/Shell hat (Freebuff, GitHub-Agent), prüft vor dem Push mit `dart format`, `flutter analyze --fatal-infos` und dem im Task genannten `flutter test`. ChatGPT ohne Shell committet direkt per GitHub-Connector auf `main`: keine PRs, kein Rebase, kein lokales Git/Flutter, 1–2 fokussierte `[<TASK-ID>]`-Commits, kein `[skip ci]` bei Code.
3. **Docs-only ohne CI:** Reine `docs/**`-Tasks (CONTENT) starten keinen `DEV · Build Pipeline`-Lauf. Nach Tool-Check (z. B. `report_review_status.py`) direkt `READY_FOR_QM` mit Commit-SHA setzen; der Manager prüft den Diff. Keine `IN_PROGRESS`-Dauerschleife.
4. **Code-Abnahme:** `READY_FOR_QM` erst bei grünem passendem `DEV · Build Pipeline`-Lauf. Bei UI-, Szenen-, 3D- und APK-Tasks muss zusätzlich `Schicht 3 · Build Android APK` gelaufen und grün sein; ein grüner QA-Lauf bei test-only Commit genügt nicht. Sichtänderungen mit den im Task genannten CI-Tags pushen. `pre-commit.ci` ignorieren.
5. **Kein Leerlauf:** Läuft ein Vorgänger-Task noch, direkt den nächsten `OPEN`-Task mit anderen Ziel-Dateien wählen. Echte fachliche Blocker: maximal 1 Bullet `BLOCKED` in der Lane, dann weiter.
6. **Grenzen:** Keine Fragen und keine CI-Tagebücher in Lane-Dateien; CI-Protokoll nur in `tasks/CI-QA.md`. Keine Feature-/Asset-Löschungen ohne Nutzer-`JA`; KI-Inhalte bleiben `needsReview` (`approved` setzt nur der Nutzer). Freigabe 31.12.2026: Grow-Tagebuch-UI und zugehörige Links dürfen entfernt werden; die Kern-Simulationsdaten `GrowJournal` bleiben erhalten.
7. **Kurzformat:** Lane-Kopfzeile ``## `<ID>` · `P0|P1|P2` · `STATUS` — <Titel>``; je Task maximal 5 Bullets (Ziel-Dateien, Auftrag, Nachweis) mit exakten Pfaden und konkreten Werten.

## Rollen & Kommunikation
- **CEO (Nutzer):** steuert das Projekt; `approved` und Lösch-/Recht-/Optik-/Release-`JA` kommen nur von ihm.
- **3 Spezialisten-Lanes** (je 1 ChatGPT-Chat: `ENGINE`, `WORLD`, `CONTENT`): setzen je Lauf genau 1 Task um und antworten mit 1 Zeile.
- **Operations Manager: Antigravity:** führt nur den stündlichen Statuslauf aus (`/gca_manager`); kein 10-Minuten-Takt mehr. Kontaktstelle für den CI-QA-Chat.
- **Freebuff `QM · CI-Fix` (zweiter Chat):** übernimmt den 10-Minuten-Takt: startet die drei Lane-Läufe, prüft `READY_FOR_QM` (Lane-Datei, Commit, CI-Lauf, APK), schließt Tasks, setzt `REWORK`, fixiert rote `DEV · Build Pipeline` direkt auf `main` und stellt die einmalige Aufgabe am Ende erneut auf 10 Minuten. Vertritt Antigravity gegenüber dem CI-QA-Chat.
- **Freebuff Planung (dieser Chat):** hilft dem CEO bei Planung, Aufgabenverteilung und Refill-Vorschlägen; macht kein QM und keine CI-Fixes.
- **CI-QA-Chat:** prüft CI-Läufe, APK-Stand und `READY_FOR_QM`-Nachweise; schreibt nur in `docs/implementation/tasks/CI-QA.md`. Er spricht nie direkt mit den Lane-Chats, sondern nur mit Antigravity oder dem Vertreter `QM · CI-Fix` (z. B. wenn Antigravity pausiert oder das Kontingent erst wieder aufgefüllt wird).

## Befehle & Ausgabe-Disziplin
- Ein Chat pro Lane; keine zusätzlichen Lane-Chats. Der Skill `gca_manager` liegt außerhalb des Repos; den Kurztext unten dort einfügen.
- `/gca_manager` (Antigravity, **stündlich**): liest die Lane-Dateien und meldet Status sowie Lanes unter 6 `OPEN` (maximal 8 Zeilen). Schließt keine Tasks.
- **10-Minuten-Takt (Freebuff `QM · CI-Fix`, zweiter Chat):** läuft über eine einmalige Aufgabe. Am Ende wird die Aufgabe immer wieder angepasst und erneut auf 10 Minuten gestellt (nur ein Wecker). Pro Lauf: drei Lane-Läufe starten, `READY_FOR_QM` prüfen/schließen, `REWORK` setzen, rote Pipeline fixieren. Ausgabe **maximal 4 Zeilen**.
- `/gca_pipeline` (manuell, Freebuff `QM · CI-Fix`): auf Abruf (CEO, Planungs-Chat oder CI-QA-Chat über Antigravity/Vertreter). Prüft die letzte `DEV · Build Pipeline`, fixiert bei Rot direkt auf `main` (ohne Feature-Löschung) und meldet den neuen Run. Ausgabe **maximal 4 Zeilen**.

## Kurzvorlagen
`/gca_manager` (Antigravity, **stündlich**):
> Führe den Statuslauf nach `docs/implementation/TASKS.md` aus: Lies die drei Lane-Dateien und die letzte `DEV · Build Pipeline`. Schließe keine Tasks und fixiere nichts. Antworte mit maximal 8 Zeilen: `LANE OPEN/READY/REWORK · Lanes unter 6 OPEN`. Keine Einzelberichte.

`/gca_pipeline` (manuell, Freebuff `QM · CI-Fix`):
> Prüfe die letzte `DEV · Build Pipeline` auf `main`. Ist sie rot, finde die Ursache und fixe sie direkt auf `main` mit einem `[CI-FIX]`-Commit; keine Features oder Assets löschen. Ist sie grün oder läuft sie, ändere nichts. Antworte mit maximal 4 Zeilen: `CI STATUS · FEHLER · FIX-SHA · RUN`.

## Start-Prompt CI-QA-Chat (neuer Chat, einmal einfügen)
> Du bist der CI-QA-Agent für GrowCrafter Academy (Repo `MrLongNight/GrowCrafter_Academy`, Branch `main`). Lies nur `docs/implementation/TASKS.md` und `docs/implementation/tasks/CI-QA.md`; die drei Lane-Dateien nur lesen. Prüfe pro Lauf den neuesten `DEV · Build Pipeline`-Lauf auf `main` (Status, gelaufene Schichten, `Schicht 3 · Build Android APK`) und ob `READY_FOR_QM`-Tasks ihren Code-SHA und einen passenden grünen Lauf belegen (UI/3D zusätzlich APK); prüfe, ob `latest-dev-apk` zum aktuellen `main` passt. Schreibe nur in `docs/implementation/tasks/CI-QA.md` (direkt auf `main` per GitHub-Connector, keine PRs): erledigte Prüfungen als kurze Tabellenzeile, offene Befunde oben. Keine Kommunikation mit den Lane-Chats; Empfänger der Befunde sind der Operations Manager Antigravity oder der Vertreter Freebuff `QM · CI-Fix`. Antwort im Chat: maximal 4 Zeilen `HEAD · RUN · STATUS · APK · BEFUNDE`.

## Start-Prompt Freebuff `QM · CI-Fix` (zweiter Chat, 10-Minuten-Takt)
> Starte genau einen Lauf für jede Lane `ENGINE`, `WORLD`, `CONTENT`. Jeder Lane-Chat liest nur `docs/implementation/TASKS.md` und seine Lane-Datei, setzt nach Regelwerk genau einen Task um und antwortet mit einer Zeile `LANE · ID · STATUS · SHA · CI-RUN`. Lies zuerst offene Befunde in `docs/implementation/tasks/CI-QA.md`. Prüfe dann alle `READY_FOR_QM`-Tasks in `docs/implementation/TASKS.md` und den drei Lane-Dateien: Lane-Datei, Commit-SHA, grüner passender CI-Lauf (bei UI/3D inkl. `Schicht 3 · Build Android APK`) und Diff. Schließe bestandene Tasks und setze fehlgeschlagene mit 1 Bullet Grund auf `REWORK`. Prüfe danach die letzte `DEV · Build Pipeline`; bei Rot Ursache finden und mit `[CI-FIX]` direkt auf `main` fixieren, ohne Features oder Assets zu löschen. Keine Kommunikation mit den Lane-Chats, nur mit Antigravity oder dem CEO. Passe am Ende die einmalige Aufgabe an und stelle sie erneut auf 10 Minuten (nur einen Wecker), sodass der nächste Lauf automatisch kommt. Antwort: max. 4 Zeilen `CI STATUS · geschlossen · REWORK`.

## Start-Prompt ChatGPT-Lane (Spezialisten; `<LANE>` = `ENGINE`, `WORLD` oder `CONTENT`)
> Setze im Repo `MrLongNight/GrowCrafter_Academy` genau einen `<LANE>`-Task fort. Lies nur `docs/implementation/TASKS.md` und `docs/implementation/tasks/<LANE>.md`; nur diese Lane. Wähle nach Regelwerk genau einen Task (`REWORK` > laufenden `IN_PROGRESS`-Task prüfen > höchster `OPEN`, P0 vor P1 vor P2; Ziel-Dateien ohne Überschneidung). Du hast keine Shell: committe direkt per GitHub-Connector auf `main`, 1–2 fokussierte Commits `[<TASK-ID>] …`, keine PRs, kein Branch, kein Rebase, kein `[skip ci]` bei Code. Docs-only-Tasks nach Tool-Check direkt auf `READY_FOR_QM` mit SHA setzen. Code-Tasks erst auf `READY_FOR_QM`, wenn ein grüner passender `DEV · Build Pipeline`-Lauf vorliegt (bei UI/3D inklusive `Schicht 3 · Build Android APK`). Keine Feature-/Asset-Löschung ohne Nutzer-`JA`; Inhalte bleiben `needsReview`. Aktualisiere nur die Lane-Datei (Status, Code-SHA, CI-Lauf; höchstens 1 `BLOCKED`-Bullet; keine Fragen oder CI-Logs). Antworte mit genau einer Zeile: `LANE · ID · STATUS · SHA · CI-RUN`.

Freebuff-Lanes mit Shell: derselbe Prompt, aber vor dem Push `dart format`, `flutter analyze --no-fatal-infos` und die Task-Tests ausführen (Regel 2).
