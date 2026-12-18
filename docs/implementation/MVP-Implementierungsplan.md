# MVP-Implementierungsplan (v5 – Chat-Erkennung und fünf Fachbereiche)
**Stand: 18.12.2026 · Verbindliche Chat-Erkennung, Ausführungs- und Reporting-Steuerung**
> **MVP-Ziel (Release 1.0): Ein begehbarer 2D-Adult-Comic-Life-Sim im 16:9-Querformat: MVP-Kerntracks (T1, T8, T9 aus skill_tree.json) abschließbar, ein vollständiger Indoor-Grow (Keimung bis Curing) direkt an Zelt/Pflanze inkl. Vollbild-S01_growshop und S02_seedshop (Saatgut) spielbar, hardwareabhängige Smart-Controller-Alarme, KCanG-Entsorgung in S10_entsorgung, Speichern/Laden/Offline.**

## 1. Verbindliche Architektur- & Prozessentscheidungen
| Thema | Verbindliche Festlegung |
| --- | --- |
| Datenmodell (exklusiv) | Es wird ausschließlich das große Datenmodell genutzt: game_assets/runtime/data/skill_tree.json (1.1.0), game_assets/runtime/data/growshop_catalog.json (1.0.0, S01_growshop) und game_assets/runtime/data/seedshop_catalog.json (1.1.0, S02_seedshop). Die alten MVP-Altdateien (catalog.json, course_unlock_map.json, altes strains.json) sind abgelöst. |
| MVP-Zuschnitt (v1.0) | Aktiv im MVP sind die als is_mvp_core: true markierten Kerntracks T1 (Erde & Indoor), T8 (Genetik, Samen & Stecklinge) und T9 (Ernte, Trocknung & Curing) sowie S01_growshop und S02_seedshop (nur Saatgut; die 15 Klone bleiben gemäß DMI-ADR-05 bis F1 + Legal-Review deaktiviert). Tracks T2–T7 und die 8 Seminare (SEM_01–SEM_08) bleiben im Schema vorbereitet für v1.1+. |
| Visual- & Audio-MVP | Kanonische IDs gemäß docs/assets/SCENE_REGISTRY.md: S01_growshop, S02_seedshop, S03_wohnzimmer, S04_schlafzimmer_growzelt, S09_job_lager, S10_entsorgung + Pflanzenkörper-Sprites + 1 MVP-Charakter + P0-Interaktions-SFX. Übrige Szenen (S05–S08) folgen in v1.1. |
| Game-First 2D-Spielwelt | Begehbare 16:9-Szenen mit Tap-to-Walk (Point-&-Click) statt Material-3-Statistik-Dashboard als Hauptscreen. 1 fester MVP-Charakter (Datenmodell characterId für spätere Auswahl vorbereitet). Wer wissen will, wie es den Pflanzen geht, muss ins Spiel und ans Growzelt gehen – sofern kein Funksensor/Controller verbaut ist. |
| Ausrichtung (D-023-Präzisierung) | App startet und läuft durchgehend im 16:9-Querformat + Vollbild, außer in der schriftlichen eBook-POV (AcademyScreen-Lesemodus): nur dort wird Hochformat/Drehen erlaubt und beim Verlassen sofort wieder auf Querformat gesperrt. |
| Hardware-abhängige Smart-Controller-Alarme | Kein Fernwissen ohne Hardware: Ohne Funksensor/Controller keine Fern-Pflanzenwerte und keine Klima-/Pflanzen-Pushs (met_t1_01/met_t1_02 nur lokal im geöffneten Zelt ablesbar). Produktabhängige Erweiterung: met_t1_03 (Temp/rH-Funk + Alarme), sem01_01/sem01_02 (+ VPD/Lüfter/Licht), met_t2_04/met_t3_02/sem01_03/sem06_03/ha_t3_02 (+ Substratfeuchte, pH/EC, Blatt-Temp, CO₂/Strom). Im In-Game-Handy („GrowLink“) wählt und konfiguriert der Spieler Kanäle, Min/Max-Schwellwerte und Ruhezeiten individuell (optionaler manueller Wecker bleibt). |
| 2D-Adult-Comic-/Cartoon-UI überall | Einheitliches Comic-Designsystem (lib/ui/comic/) gemäß docs/assets/ASSET_SPEC.md (#3B2A20 Tusche-Outlines, harte Cel-Schatten, warmes Papier-Beige #F2D9B3/#FFF5E1, Holz #B67B4B, Grün #5FAE4B, WCAG AA) vom Hauptmenü über Age-Gate/Einstellungen bis zu Tablet, Handy, Shop und Notizbuch. |
| Content- & Bild-Quelle | Gemini liefert sämtliche Kursinhalte, Fragenpools sowie sämtliche neuen Bild-Assets (Import via GitHub Action ASSETS · Process One Scene). Game Asset Studio / NebulaCafe ist abgekündigt; Altbestände unter game_assets/archive/old_assets/ bleiben ungenutzt. |
| Lokale Vorab-Checks | Antigravity führt dart format, flutter analyze --no-fatal-infos, flutter test --coverage, tool/check_coverage.py, tool/check.dart, Audio-SHA-256-Check und Python-Tests lokal in der VM vor jedem Push aus (D-014-Update). GitHub Actions auf main bleibt verbindlicher End- & APK-Nachweis. |
| Git-Workflow | Weiterhin direkt auf main, kleine logische Commits nach Schema [<Chat-ID>] <Task-ID>: <kurze Beschreibung> (z. B. [GAME-04] GAME-04-A01: Save/Load-Regression). |

## 2. Technische Basis & Schutzregeln
Der vorhandene Projektstand ist Arbeitsgrundlage, aber kein pauschaler Fertig- oder QA-Nachweis. Jeder Fachbereich prüft vor Änderungen den aktuellen Code, vorhandene Assets, Spezifikationen und Tests im eigenen Bereich. Freigegebene C01-Referenzen und modulare Assets dürfen nicht überschrieben werden.

- Direkt auf `main`, keine Pull Requests. Kleine, logisch getrennte Commits.
- Ausschließlich die für den jeweiligen Fachbereich freigegebenen Pfade ändern.
- Diese Plan-Datei wird ausschließlich durch die zentrale Koordination (dieser Chat) gepflegt.
- Fehler zuerst anhand des konkreten Jobs, Steps, Logs und Artefakts diagnostizieren. Danach kleinste Korrektur und gezielter Einzeltest.
- Keine identischen Retries, keine ungeprüften Asset-Packs und keine unbelegten Fertigmeldungen.
- Vorhanden, importiert, getestet, integriert und vom Nutzer visuell/auditiv freigegeben sind getrennte Zustände.

## 3. Chat-Erkennung, IDs & Rollen

### Verbindliche Erkennung beim Chatstart
Jeder Fachchat muss **vor jeder Statusmeldung oder Ausführung** zuerst sein Gesprächsthema und den bisherigen Chatverlauf prüfen. Danach ordnet er sich genau einer Fachchat-ID zu und lädt ausschließlich den dazugehörigen Auftrag aus Abschnitt 6. Die ID kennzeichnet den Chat/Fachbereich dauerhaft; sie ist nicht bloß eine einzelne Aufgaben-ID.

| Erkanntes Chat-Thema | Verbindliche Chat-ID | Zugehöriger Auftrag |
| --- | --- | --- |
| Character Animation, C01, Walkcycle | **CHAR-01** | Abschnitt 6 – CHAR-01 |
| Audio Assets, Soundeffekte, SFX | **AUDIO-02** | Abschnitt 6 – AUDIO-02 |
| World, Szenen, S08, City-Map | **WORLD-03** | Abschnitt 6 – WORLD-03 |
| Gameplay, Integration, Save/Load, Quality/APK | **GAME-04** | Abschnitt 6 – GAME-04 |
| TTS, Voice, Kartoffelbox, Chatterbox | **TTS-05** | Abschnitt 6 – TTS-05 |

**Erkennungsregeln:**
- Die Zuordnung erfolgt anhand des tatsächlichen Chat-Themas und Verlaufs, nicht anhand einer vom Nutzer zu wiederholenden Auswahl.
- Bei eindeutiger Übereinstimmung die erkannte Chat-ID zu Beginn des Reports nennen und den zugehörigen Auftrag aus Abschnitt 6 ausführen.
- Bei widersprüchlichem oder nicht eindeutig erkennbarem Thema keine Aufgaben ausführen oder fremde Bereiche übernehmen; stattdessen nur die eine notwendige Klärungsfrage stellen.
- Die IDs sind verbindlich und dürfen nicht mit Präfixen wie „GC-“ oder „WS“ erweitert werden.
- Innerhalb eines Fachbereichs werden die Aufgaben über die in Abschnitt 6 aufgeführten Task-IDs unterschieden.

### Rollen & Ownership
| Rolle | Verantwortung | Verbotener Scope |
| --- | --- | --- |
| Zentrale Koordination (dieser Chat) | Einzige Master-Liste pflegen, Reports prüfen, Status konsolidieren, Konflikte/Abhängigkeiten entscheiden. | Keine stillschweigende Änderung fremder Workstream-Dateien. |
| CHAR-01 Character Animation | C01-Walkcycle: sechs konsistente Full-Body-Frames und echter alternierender Cycle im Walker. | Szenen-, Audio- und sonstige Gameplay-Logik; Plan-Datei. |
| AUDIO-02 Audio Assets/SFX | Belastbare SFX-Assets für tatsächlich verdrahtete MVP-Cues. | Musik, Radio, Ambience, TTS, Szenen, Workflows. |
| WORLD-03 World & Scenes | S08-Import; anschließend City-Map-Pfade abgleichen. | Gameplay, Audio, Workflows, andere Szenen. |
| GAME-04 Gameplay & Integration | Regressionstests und Quality-/APK-Nachweis auf identischem HEAD. | Assets, Audio-Dateien, Workflows, Plan-Datei. |
| TTS-05 TTS/Voice | Modellzugang, Lizenz und reproduzierbare Hörprobe isoliert prüfen. | Runtime-Integration, Workflow-Dateien, ungeprüfte Alternativmodelle, kostenpflichtige Generierung ohne Freigabe. |
| Nutzer | Zugangsentscheidungen sowie Sicht-/Hörfreigaben. | — |

Die fünf Chats sind die fünf ausführenden Fachbereiche. Frühere GPT-G1–GPT-G5-Paketbeschreibungen und AGY-G6 sind keine zusätzlichen Fach-Chats und werden hier nicht als aktive Zuständigkeiten geführt.

## 4. Master-Liste — fünf Workstreams
Diese Tabelle ist die einzige aktive Statusübersicht. Fach-Chats berichten an diesen Koordinations-Chat; nur dieser Chat ändert die Tabelle. Es werden keine erledigten Alt-Tasks oder historischen Fertigmeldungen gesammelt.

| Task-ID | Fach-Chat | Prio | Aktueller Auftrag | Status | Letzter belastbarer Stand |
| --- | --- | --- | --- | --- | --- |
| CHAR-01 | Character Animation | P0 | Sechs C01-Full-Body-Walkcycle-Frames fertigstellen, im Walker verwenden und gezielt testen. | IN_ARBEIT | Walkcycle offen; Nutzer-Sichtfreigabe ausstehend. |
| AUDIO-02 | Audio Assets/SFX | P0 | Tatsächlich verdrahtete MVP-Cues mit CC0-belegten oder deterministisch synthetisierten Assets versorgen; Pegel, Round-Robin und Tests prüfen. | IN_ARBEIT | Frühere itch.io-Quelle war HTML statt ZIP (28.783 Byte); ausgeschlossen. |
| WORLD-03 | World & Scenes | P1 | Nach Workflow-Korrektur S08 gezielt importieren; danach City-Map-Pfade abgleichen. | WARTET_AUF_NUTZER | Run 50272291458 scheiterte durch leeres KEYING_PIPELINE bei Push; Workflow-Korrektur durch Nutzer, neuer Run ausstehend. |
| GAME-04 | Gameplay & Integration | P0 | Save-/S10- und S03→S04→Rückkehr-Regressionen ergänzen; Quality und APK auf identischem SHA erzeugen. | IN_ARBEIT | Frühere Quality-Läufe auf älterem SHA zählen nicht als Nachweis für aktuellen HEAD. |
| TTS-05 | TTS/Voice | P1 | Kartoffelbox-Zugang, Lizenz, Gewichtszugriff, Hardware- und CI-Tauglichkeit klären; erst danach einen gezielten Hörproben-Test. | WARTET_AUF_NUTZER | Generierung 50265203687 scheiterte mit HF 403 GatedRepoError; es existiert keine Hörprobe. |

### Priorität & Abhängigkeiten
- P0 parallel: CHAR-01, AUDIO-02 und GAME-04. Keine künstliche Abhängigkeit zwischen diesen Chats.
- P1: WORLD-03 wartet auf Workflow-Korrektur und neuen Run. TTS-05 wartet auf geklärten Modellzugang und Lizenz.
- WORLD-03 ist nicht Teil des WorldStage-Hauptflows S01–S04/S09/S10 und darf dessen Fortschritt nicht blockieren.
- GAME-04: Smartphone-Test erst nach erfolgreichem DEV Quality Checks und APK-Build auf exakt demselben Commit-SHA.
- TTS-05 bleibt isoliert und nicht release-blockierend. Keine Runtime-Integration.
- Nutzer-Sicht-/Hörfreigaben bleiben eigene Freigabeschritte.

## 5. Einheitliches Reporting für alle Fach-Chats
Jeder Fach-Chat liefert nach einem sinnvollen Arbeitspaket einen kopierbaren Report an diesen Koordinations-Chat. Nicht täglich „weiterhin in Arbeit“ melden. Bei Statusänderung oder neuem belastbarem Ergebnis melden.

**Pflichtfelder jedes Reports:**
1. Chat-ID, Task-ID und Status
2. Commit-SHA (oder ausdrücklich „kein Commit“)
3. Vollständige Liste geänderter Pfade
4. Konkret umgesetzte Änderung bzw. Prüfergebnis
5. Tests/Prüfungen: Befehl oder Workflow-Run-ID, Ergebnis und relevante Logstelle
6. Abnahmekriterien: je Kriterium erfüllt/offen
7. Blocker oder konkrete Nutzeraktion
8. Nächster konkreter Schritt

**Statuswerte:** `OFFEN`, `IN_ARBEIT`, `BLOCKIERT`, `WARTET_AUF_NUTZER`, `REVIEW`, `ABGENOMMEN`.
- `REVIEW`: Implementierung und eigene Tests geliefert, unabhängige Prüfung oder Nutzerfreigabe offen.
- `ABGENOMMEN`: alle Kriterien erfüllt und erforderliche Nutzerfreigabe tatsächlich erteilt. Kein Agent darf sich selbst abnehmen.
- Ein Commit allein ist kein Testnachweis. Ein grüner Test auf einem anderen SHA zählt nicht.
- Bei Fehlern zusätzlich Job/Step, exaktes Fehlerzitat, belegte Ursache und kleinste Korrektur nennen.
- Die zentrale Koordination übernimmt die Reports und aktualisiert ausschließlich die passende Zeile in Abschnitt 4. Alte Statusmeldungen werden ersetzt, nicht angehängt.

## 6. Verbindliche Arbeitsaufträge der fünf Fach-Chats

### CHAR-01 — Character Animation (P0)
**Task-ID: CHAR-01-A01**
**Aufgabe:** Sechs konsistente Full-Body-Walkcycle-Frames für C01 fertigstellen und als echten alternierenden Cycle im Walker verwenden.

**Ausgangslage:** C01-Referenz und modulare Assets sind freigegeben und dürfen nicht überschrieben werden. Rig-Teile nicht neu montieren. Idle und Reduced Motion sind vorhanden. Der Walkcycle ist der offene Abnahmepunkt.

**Erlaubt:** `game_assets/sprites/characters/C01*`, der Charakter-Renderer in `lib/`, zugehörige Tests.

**Verboten:** Szenen-, Audio- und sonstige Gameplay-Logik; Plan-Datei.

**Abnahme:** Genau sechs konsistente Frames, gleiches Canvas, fester Fußanker, nahtloser Loop, alternierender Links-/Rechts-Wechsel und Reduced-Motion-Fallback. Gezielte Unit-/Widget-Tests für Frame-Anzahl, Loop und Anker.

**Vorgehen:** Bestehende Referenz und Assets prüfen, Rig nicht neu zusammensetzen. Lokal und gezielt testen; keine Push-Schleifen. Nutzer-Sichtfreigabe bleibt offen, bis erteilt.

**Report:** Commit-SHA, Testausgabe, geänderte Pfade, Kriterienstatus und Sichtfreigabe-Status.

### AUDIO-02 — Audio Assets/SFX (P0)
**Task-ID: AUDIO-02-A01**
**Aufgabe:** Nur die im Code tatsächlich verdrahteten MVP-Sound-Cues mit prüfbaren Assets versorgen: Interaktionen, Geräte/Controller und Schritte.

**Ausgangslage:** SFX-Player und Cue-Verdrahtung existieren. Der itch.io-Import lieferte eine HTML-Datei statt eines ZIP (28.783 Byte) und gilt als fehlgeschlagen. Dieses Pack nicht erneut verwenden; keine ungeprüften Packs vorschlagen.

**Erlaubt:** Audio-Assets, Audio-Tools, SFX-Player, Audio-Tests, Lizenz-/Provenienztabelle.

**Verboten:** Musik, Radio, Ambience, TTS, Szenen, Workflows.

**Vorgehen je Cue:** Tatsächliche Code-Verdrahtung prüfen; Quelle und CC0-Lizenz mit Nachweis dokumentieren; SHA-256 und Format erfassen; anschließend importieren und technisch prüfen. Zielpegel -22 dBFS, Peak-Ceiling -3 dBFS; Round-Robin bei wiederholten Cues. Fehlt eine belastbare Quelle, deterministische Foley-Synthese statt ungeprüfter Downloads.

**Abnahme:** Jeder verdrahtete Cue besitzt eine konkrete Datei und Herkunftsnachweis; Pegel-/Formatprüfung und Tests grün. Hörfreigabe ausschließlich durch den Nutzer.

**Report:** Commit-SHA, Cue-Liste (vorhanden/fehlt), Quellen-/Lizenznachweise, Hashes, Testausgabe und Hörfreigabe-Status.

### WORLD-03 — World & Scenes (P1)
**Task-IDs: WORLD-03-A01 (S08-Import), WORLD-03-A02 (City-Map-Abgleich)**
**Aufgabe:** S08_stadtpark importieren, danach City-Map-Pfade abgleichen. S08 ist nicht Teil des WorldStage-Hauptflows S01–S04/S09/S10.

**Gesicherter Stand:** Run `50272291458` scheiterte in `process_images`, weil `KEYING_PIPELINE` bei Push-Events leer war. Workflow-Ursache, kein Bildfehler. Der Nutzer korrigiert den Workflow. Transfer, Import, Manifest und Plan mit 28 Render-Aufträgen und 0 Planfehlern funktionieren und dürfen nicht unnötig angefasst werden. Die fehlende Quelle `patrol_officer_inspect__loop4x2__l_NEW.png` ist dokumentiert; nicht duplizieren oder ersetzen.

**Erlaubt:** `tool/assets/**`, `game_assets/scenes/**`, `game_assets/transfer_mapping.json`.

**Verboten:** Gameplay, Audio, Workflows, andere Szenen.

**Vorgehen:** Workflow-Korrektur abwarten. Danach neuen Run und Job-Log sowie `build/process_images.log` prüfen. Nur einen neu belegten Fehler beheben. Bereits erfolgreiche Transfer-/Plan-Schritte nicht wiederholen oder ändern, solange kein konkreter Fehlernachweis vorliegt.

**Abnahme:** 28/28 Render-Aufträge verarbeitet oder einzeln nachvollziehbar behandelt; QA grün; QA-Paket vorhanden; Veröffentlichung erfolgreich. Bis dahin ist S08 nicht fertig.

**Report:** Run-ID, Commit-SHA, exaktes Fehlerzitat, Ergebnis je Abnahmekriterium und geänderte Pfade.

### GAME-04 — Gameplay & Integration (P0)
**Task-IDs: GAME-04-A01 (Save/Load), GAME-04-A02 (S03/S04), GAME-04-A03 (Smart-Controller), GAME-04-A04 (Quality/APK)**
**Aufgabe:** Offene Regressionstests schreiben und danach Quality- sowie APK-Nachweis erzeugen.

**Pflichttests:**
1. Save/Load mit gespeichertem Trockengewicht über die 50-g-Prüfung bis zum S10-Flow.
2. Persistenter Integrationstest S03 → S04 → Rückkehr.
3. Smart-Controller-Alarme und Zustandslogik, soweit noch ungetestet.

**Erlaubt:** Gameplay-Code in `lib/`, WorldStage, HUD, Save, `test/`.

**Verboten:** Assets, Audio-Dateien, Workflows, Plan-Datei.

**Gate:** Lokal formatieren und analysieren, dann gezielt die neuen Tests ausführen. Anschließend integrieren und exakten HEAD notieren. DEV Quality Checks und APK-Build müssen auf exakt demselben SHA erfolgreich sein. Smartphone-Test erst danach.

**Fehlerbehandlung:** Job und Step benennen, Log lesen, Ursache belegen, kleinste Korrektur. Kein identischer Retry. Ein grüner Lauf auf älterem SHA zählt nicht.

**Report:** SHA, geänderte Pfade, Testausgaben sowie Quality- und APK-Run-IDs mit jeweiligem SHA; Smartphone-Teststatus.

### TTS-05 — TTS/Voice (P1, isoliert, nicht release-blockierend)
**Task-IDs: TTS-05-A01 (Zugang/Lizenz), TTS-05-A02 (Testgenerierung/Hörprobe)**
**Aufgabe:** Zugang und technische Machbarkeit der Kartoffelbox-/Chatterbox-Pipeline klären und erst danach einen reproduzierbaren Hörprobentest ausführen.

**Ausgangslage:** Smoke-Test `50265093871` belegt nur den Workflow-Start. Generierung `50265203687` scheiterte mit 403 GatedRepoError: `SebastianBodza/Kartoffelbox-v0.1` ist für den verwendeten Token nicht freigeschaltet. Es gibt keine Hörprobe.

**Erlaubt:** TTS-Tools und Workflow-Dokumentation im zugewiesenen Bereich.

**Verboten:** Runtime-Integration, Workflow-Dateien, ungeprüfte Alternativmodelle, kostenpflichtige Generierung ohne ausdrückliche Nutzerfreigabe.

**Vorgehen:** Prüfen, ob HF-Freischaltung/Nutzeraktion erforderlich ist; Lizenz, Gewichtszugriff, Hardwarebedarf und CI-Tauglichkeit getrennt bewerten. Keine Wiederholung mit unverändertem Token. Erst bei bestätigtem Zugang und geklärter Lizenz genau einen gezielten Einzeltest starten.

**Abnahme:** Prüfergebnis je Punkt; bei Erfolg Run-ID und tatsächlich erzeugtes Hörproben-Artefakt. Nutzer erteilt die Hörfreigabe. Bis dahin keine Runtime-Promotion.

**Report:** Ergebnis je Prüfpunkt, konkrete Nutzeraktion, Commit-SHA falls vorhanden, Run-ID und Link/Pfad zum realen Hörproben-Artefakt oder eindeutige Bestätigung, dass keines existiert.

## 7. Zentrale Koordination — Arbeitsrhythmus
1. Fach-Chat prüft aktuellen Stand und Spezifikation im eigenen Scope.
2. Fach-Chat arbeitet nur innerhalb seiner Ownership und führt gezielte lokale Prüfungen aus.
3. Abgeschlossene Änderungen werden mit kleinen Commits direkt auf `main` gesichert.
4. Fach-Chat liefert den Pflicht-Report aus Abschnitt 5 an diesen Koordinations-Chat.
5. Zentrale Koordination prüft den Nachweis, aktualisiert die eigene Zeile in Abschnitt 4 und benennt den nächsten konkreten Schritt.

Bei Scope-Konflikt, fehlender Berechtigung, unklarer Spezifikation oder notwendiger Nutzeraktion nicht improvisieren. Status auf `BLOCKIERT` oder `WARTET_AUF_NUTZER` setzen und die konkrete Ursache nennen.
