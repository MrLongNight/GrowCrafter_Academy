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
| CHAR-01 Character Animation | Einen echten alternierenden C01-Walkcycle im aktuell verbindlichen Renderer fertigstellen; genau einen Animationspfad verwenden. | Szenen-, Audio- und sonstige Gameplay-Logik; Plan-Datei. |
| AUDIO-02 Audio Assets/SFX | Belastbare SFX-Assets für tatsächlich verdrahtete MVP-Cues. | Musik, Radio, Ambience, TTS, Szenen, Workflows. |
| WORLD-03 World & Scenes | Fehlende Release-1.0-Assets für S10 und Pflanzen-Lifecycle bereitstellen; MVP-Szenen sauber an GAME-04 übergeben. | Gameplay, Audio, Workflows, nicht benötigte v1.1-Szenen. |
| GAME-04 Gameplay & Integration | Regressionstests und Quality-/APK-Nachweis auf identischem HEAD. | Assets, Audio-Dateien, Workflows, Plan-Datei. |
| TTS-05 TTS/Voice | Modellzugang, Lizenz und reproduzierbare Hörprobe isoliert prüfen. | Runtime-Integration, Workflow-Dateien, ungeprüfte Alternativmodelle, kostenpflichtige Generierung ohne Freigabe. |
| Nutzer | Zugangsentscheidungen sowie Sicht-/Hörfreigaben. | — |

Die fünf Chats sind die fünf ausführenden Fachbereiche. Frühere GPT-G1–GPT-G5-Paketbeschreibungen und AGY-G6 sind keine zusätzlichen Fach-Chats und werden hier nicht als aktive Zuständigkeiten geführt.

## 4. Master-Liste — fünf Workstreams
Diese Tabelle ist die einzige aktive Statusübersicht. Fach-Chats berichten an diesen Koordinations-Chat; nur dieser Chat ändert die Tabelle. Es werden keine erledigten Alt-Tasks oder historischen Fertigmeldungen gesammelt.

| Task-ID | Fach-Chat | Prio | Aktueller Auftrag | Status | Letzter belastbarer Stand |
| --- | --- | --- | --- | --- | --- |
| CHAR-01 | Character Animation | P0 | Einen echten alternierenden C01-Walkcycle im aktuellen Character-Renderer fertigstellen; genau einen Animationspfad verwenden. | IN_ARBEIT | Idle/Walk-Grundintegration vorhanden; echter alternierender Cycle und Nutzer-Sichtfreigabe offen. Architekturpfad vor Umsetzung gegen aktuellen Code verifizieren. |
| AUDIO-02 | Audio Assets/SFX | P0 | Vollständiges Code-Cue-Inventar der Release-1.0-SFX erstellen und jeden tatsächlich benötigten Cue mit belegtem oder deterministisch synthetisiertem Asset versorgen. | IN_ARBEIT | SFX-Player/Verdrahtung vorhanden; Cue-Umfang muss aus aktuellem Code abgeleitet und eingefroren werden. itch.io-HTML-Download ausgeschlossen. |
| WORLD-03 | World & Scenes | P0 | Release-1.0-Assets für S10_entsorgung und Pflanzen-Lifecycle bereitstellen; S08 nicht erneut importieren. | IN_ARBEIT | S08: 163 Assets ausdrücklich freigegeben und `_OK`; kein Runtime-Sync. S10 und Pflanzenkörper laut Asset-Tracker offen. |
| GAME-04 | Gameplay & Integration | P0 | MVP-Abnahmematrix für T1/T8/T9, Shops, Indoor-Grow, Smart-Controller, Save/Load, Offline und S10 erfüllen; Quality/APK auf identischem SHA nachweisen. | IN_ARBEIT | Einzelne Regressionen sind benannt; vollständiger End-to-End-Nachweis aller Release-1.0-Kernpfade fehlt. |
| TTS-05 | TTS/Voice | P1 | Kartoffelbox-Zugang, Lizenz, Gewichtszugriff, Hardware- und CI-Tauglichkeit klären; erst danach einen gezielten Hörproben-Test. | WARTET_AUF_NUTZER | Generierung 50265203687 scheiterte mit HF 403 GatedRepoError; es existiert keine Hörprobe. |

### Priorität & Abhängigkeiten
- P0 parallel: CHAR-01, AUDIO-02, WORLD-03 und GAME-04. WORLD-03 liefert fehlende Release-1.0-Assets; GAME-04 integriert sie erst nach eindeutigem Übergabe- und Pfadnachweis.
- P1: TTS-05 bleibt isoliert und wartet auf geklärten Modellzugang und Lizenz.
- S08 ist ausdrücklich kein MVP-Release-Blocker. Die 163 Assets sind als Quelldateien freigegeben; Runtime-Sync und Lizenzprüfung sind davon getrennte Entscheidungen und werden nur bei tatsächlichem MVP-Bedarf eingeplant.
- WORLD-03 priorisiert S10_entsorgung und die für T1/T8/T9 benötigten Pflanzenkörper-/Wachstumszustände. City-Map-Arbeiten sind nachrangig und nur zulässig, wenn ein konkreter Release-1.0-Pfad davon abhängt.
- AUDIO-02 friert den Cue-Umfang erst nach vollständiger Code-Inventur ein; keine Assets für nicht verdrahtete oder nicht benötigte Funktionen produzieren.
- GAME-04: Smartphone-Test erst nach erfolgreichem DEV Quality Checks und APK-Build auf exakt demselben Commit-SHA.
- TTS-05 bleibt nicht release-blockierend. Keine Runtime-Integration in v1.0.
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
**Aufgabe:** Einen echten, nahtlosen und alternierenden C01-Walkcycle im aktuell verwendeten Character-Renderer fertigstellen. Das Ergebnis muss in Idle/Walk konsistent aussehen und Reduced Motion unterstützen.

**Architektur-Gate vor Umsetzung:** Zuerst aktuellen Code, Renderer, Walker, Asset-Tracker und Tests prüfen. Der Tracker dokumentiert sowohl einen vorbereiteten F01–F06-Full-Body-Pfad als auch eine spätere Wiederintegration des modularen Rigs. Diese Ansätze dürfen nicht parallel weitergebaut werden. CHAR-01 entscheidet anhand des aktuellen HEADs und der tatsächlichen visuellen Qualität verbindlich zwischen (a) sechs vollständigen Full-Body-Frames oder (b) einem anatomisch korrekt kalibrierten modularen Rig. Entscheidung, betroffene Dateien und verworfener Pfad im Report festhalten. Keine Rig-Pivots aus Alpha-Bounds ableiten.

**Erlaubt:** `game_assets/sprites/characters/C01*`, C01-Runtime-Assets und Character-Renderer in `lib/`, zugehörige Tests.

**Verboten:** Szenen-, Audio- und sonstige Gameplay-Logik; Plan-Datei; Änderungen an freigegebenen Referenzen ohne explizite Freigabe.

**Abnahme:** Sichtbar alternierender Links-/Rechts-Schritt statt bloßem Schrittimpuls; stabiler Fuß-/Bodenanker; nahtloser Loop; gleichbleibende Größe/Proportion; Idle-Fallback; Reduced-Motion-Fallback; gezielte Tests; Smartphone-Sichtprüfung durch Nutzer. Genau ein produktiver Animationspfad bleibt aktiv.

**Vorgehen:** Erst Architektur-Gate, dann Umsetzung in kleinen Schritten. Keine parallele Frame- und Rig-Implementierung. Keine Freigabe allein aufgrund grüner Unit-Tests.

**Report:** Commit-SHA, Architekturentscheidung mit Codebeleg, geänderte Pfade, Tests, Abnahmekriterien und Sichtfreigabe-Status.

### AUDIO-02 — Audio Assets/SFX (P0)
**Task-ID: AUDIO-02-A01**
**Aufgabe:** Jeden tatsächlich benötigten und im Release-1.0-Code verdrahteten SFX-Cue mit einem technisch geeigneten, rechtlich belegten oder deterministisch synthetisierten Audio-Asset versorgen.

**Umfangs-Gate:** Zuerst den aktuellen Code nach Cue-IDs, Player-Aufrufen, Szenen-/UI-Triggern und Fallbacks durchsuchen. Eine vollständige Cue-Matrix erstellen (Cue-ID, Trigger, Datei/Status, Format, Quelle/Lizenz, Hash, Pegel, Test). Der Asset-Tracker nennt beispielhaft UI, Gießen, Zelt-Reißverschluss und Lüfterstufen; diese Liste ist gegen den Code zu verifizieren. Schritte/Fußgeräusche nur aufnehmen, wenn sie im MVP tatsächlich verdrahtet und erforderlich sind. Danach Umfang einfrieren und nicht verdrahtete Sounds aus dem Auftrag ausschließen.

**Erlaubt:** Audio-Assets, Audio-Tools, SFX-Player, Audio-Tests, Lizenz-/Provenienztabelle.

**Verboten:** Musik, Radio, Ambience, TTS, Szenen, Workflows und neue Gameplay-Trigger.

**Vorgehen je Cue:** Vorhandene Assets prüfen; andernfalls CC0-/lizenzrechtlich belastbare Quelle mit Nachweis verwenden oder deterministische Foley-Synthese erstellen. SHA-256 und Format erfassen. Zielpegel -22 dBFS, Peak-Ceiling -3 dBFS; Round-Robin nur bei wiederholten Cues, bei denen Variation sinnvoll ist. Das frühere itch.io-Ergebnis (HTML statt ZIP) bleibt ausgeschlossen.

**Abnahme:** Jeder eingefrorene Cue hat genau eine dokumentierte aktive Asset-Zuordnung, korrekte Format-/Pegelwerte, Herkunft/Lizenz oder Synthese-Rezept, Hash und bestandenen Wiedergabetest. Keine ungenutzten SFX-Bestände als MVP-Fortschritt zählen. Hörfreigabe ausschließlich durch den Nutzer.

**Report:** Commit-SHA, vollständige Cue-Matrix, Quellen-/Lizenznachweise, Hashes, Pegel-/Formatprüfung, Testausgabe und Hörfreigabe-Status.

### WORLD-03 — World & Scenes (P0)
**Task-IDs: WORLD-03-A01 (S08-Bestandsabschluss), WORLD-03-A02 (S10-Assets), WORLD-03-A03 (Pflanzen-Lifecycle-Assets), WORLD-03-A04 (MVP-Szenenübergabe)**

**Release-Ziel:** Alle noch fehlenden Welt-/Szenen-Assets bereitstellen, die für die Release-1.0-Pfade S01, S02, S03, S04 und S10 sowie den vollständigen Indoor-Grow von T1/T8/T9 tatsächlich benötigt werden.

**Statuskorrektur S08 (A01):** S08 ist kein offener Importauftrag mehr. Die 163 verarbeiteten Quelldateien wurden auf ausdrückliche Nutzeranweisung auf `_OK` gesetzt und die Metadaten aktualisiert. Diese Freigabe bedeutet weder Runtime-Sync noch Lizenzfreigabe. Keine erneute Verarbeitung oder Umbenennung ohne neuen konkreten Befund. Da S08 laut MVP-Zuschnitt v1.1 zugeordnet ist, ist es kein Release-1.0-Blocker. A01 ist als Asset-Freigabe abgeschlossen; Runtime-Sync wird nur bei späterer Produktentscheidung bearbeitet.

**A02 — S10_entsorgung:** Benötigte Hintergründe, Interaktionsobjekte und Layer inventarisieren; Quellenstatus prüfen; fehlende Assets gezielt erzeugen/importieren und technische QA dokumentieren. S10 ist für den KCanG-Entsorgungspfad des MVP erforderlich. Keine Änderungen an Gameplay-Logik.

**A03 — Pflanzen-Lifecycle:** Die für T1/T8/T9 tatsächlich benötigten Pflanzenkörper, Wachstumsphasen und Zustände gegen Skill-Tree, Grow-Logik und vorhandene Runtime-Assets abgleichen. Fehlende Zustände gezielt bereitstellen; Gefäße bleiben separate Layer. Keine unnötigen v1.1-Zustände produzieren.

**A04 — MVP-Szenenübergabe:** Für S01/S02/S03/S04/S10 und Pflanzenkörper eine eindeutige Asset-Übergabeliste mit Pfad, Layer, Format, Status, Abmessungen, Metadaten und offenem QA-/Lizenzstatus erstellen. Bereits freigegebene S01–S04-Bestände nicht erneut importieren oder duplizieren. City-Map nur bearbeiten, wenn GAME-04 einen konkreten Release-1.0-Blocker nachweist.

**Erlaubt:** `tool/assets/**`, `game_assets/scenes/**`, `game_assets/transfer_mapping.json`, relevante Asset-Manifeste und Szenen-Metadaten.

**Verboten:** Gameplay, Audio, Workflows, andere Szenen außerhalb eines nachgewiesenen MVP-Bedarfs und Plan-Datei.

**Abnahme:** S10 und alle für die MVP-Kernpfade erforderlichen Pflanzenzustände sind vorhanden oder einzeln mit konkretem Blocker dokumentiert; technische QA ist nachvollziehbar; Asset-Pfade und Metadaten sind konsistent; GAME-04 kann die Dateien ohne Raten zuordnen. Asset-Freigabe, Runtime-Sync, Lizenzprüfung und Spielintegration bleiben getrennte Status.

**Vorgehen:** Vorhandene Dateien und Runtime-Bestand zuerst inventarisieren. Nur echte Lücken schließen. Fehler anhand des konkreten Jobs/Steps/Logs untersuchen; keine identischen Workflow-Retries. S08 nicht wieder öffnen, solange kein neuer Fehlernachweis vorliegt.

**Report:** Task-ID, Commit-SHA, geänderte Pfade, Inventar vorher/nachher, QA-/Importnachweise, Übergabeliste und offene Nutzerentscheidungen.

### GAME-04 — Gameplay & Integration (P0)
**Task-IDs: GAME-04-A01 (Save/Load), GAME-04-A02 (S03/S04), GAME-04-A03 (Smart-Controller), GAME-04-A04 (Quality/APK), GAME-04-A05 (MVP-End-to-End-Abnahme)**

**Release-Ziel:** Die in Abschnitt 1 definierten v1.0-Kernpfade sind in einem zusammenhängenden 16:9-Spielablauf technisch funktionsfähig, persistent und auf einem identischen Commit durch Quality und APK nachgewiesen.

**A01 — Save/Load:** Save/Load-Regression einschließlich gespeichertem Trockengewicht, 50-g-Prüfung und Übergang in den S10-Entsorgungspfad. Offline-Neustart und Wiederherstellung einbeziehen.

**A02 — S03/S04:** Persistenter Integrationstest S03 → S04 → Rückkehr, einschließlich Growzelt-/Pflanzenzustand und UI-/Szenenstatus.

**A03 — Smart-Controller:** Hardwareabhängigkeit testen: Ohne Sensor/Controller keine Fernwerte und keine Klima-/Pflanzen-Pushs; lokale Werte nur im geöffneten Zelt. Mit vorhandener Hardware nur die jeweils unterstützten Messkanäle, Schwellenwerte, Ruhezeiten und Alarme prüfen.

**A04 — Quality/APK:** Lokale Pflichtprüfungen gemäß Abschnitt 1 ausführen. DEV Quality Checks und APK-Build müssen auf exakt demselben Commit-SHA erfolgreich sein. Smartphone-Test erst danach.

**A05 — MVP-End-to-End-Abnahme:** Eine nachvollziehbare Testmatrix aus dem verbindlichen Release-Ziel erstellen und ausführen:
1. T1, T8 und T9 sind gemäß Skill-Tree abschließbar.
2. S01 Growshop und S02 Seedshop funktionieren im festgelegten Umfang (Seedshop nur Saatgut).
3. Vollständiger Indoor-Grow von Keimung bis Curing ist direkt an Zelt/Pflanze spielbar.
4. Hardwareabhängige Smart-Controller-Regeln sind eingehalten.
5. Speichern/Laden und Offline-Betrieb funktionieren.
6. 50-g-Prüfung führt bei Überschuss korrekt in S10_entsorgung.
7. S03 → S04 → Rückkehr erhält den Spielzustand.
8. Spiel bleibt im 16:9-Querformat/Vollbild, ausgenommen der definierte eBook-Lesemodus.

**Erlaubt:** Gameplay-Code in `lib/`, WorldStage, HUD, Save, `test/`.

**Verboten:** Asset-Dateien, Audio-Dateien, Workflows, Plan-Datei und eigenmächtige Änderungen an fremden Fachbereichsdateien. Fehlende Lieferungen werden als Blocker mit exakten Pfaden gemeldet.

**Gate:** Erst Code-/Datenfluss prüfen, dann gezielte Regressionen ergänzen, danach MVP-Matrix ausführen. Format, Analyze, Tests, Coverage und weitere lokale Pflichtprüfungen gemäß Abschnitt 1. Quality und APK auf identischem SHA; Smartphone-Test danach.

**Abnahme:** Alle acht End-to-End-Punkte mit konkretem Testnachweis oder explizit dokumentierter, vom Nutzer akzeptierter Ausnahme; Quality und APK auf demselben SHA erfolgreich; Smartphone-Prüfung dokumentiert. Ein grüner Einzeltest ersetzt keine MVP-Abnahme.

**Report:** SHA, geänderte Pfade, Testmatrix mit Einzelstatus, Befehle/Run-IDs, Quality-/APK-SHA, Smartphone-Ergebnis und konkrete Blocker.

### TTS-05 — TTS/Voice (P1, isoliert, nicht release-blockierend)
**Task-IDs: TTS-05-A01 (Zugang/Lizenz), TTS-05-A02 (Testgenerierung/Hörprobe)**

**Aufgabe:** Eine belastbare Go-/No-Go-Entscheidung zur Kartoffelbox-/Chatterbox-Pipeline für eine mögliche spätere Version treffen und – nur bei bestätigtem Zugang und geklärter Lizenz – eine reproduzierbare Hörprobe erzeugen.

**Ausgangslage:** Smoke-Test `50265093871` belegt nur den Workflow-Start. Generierung `50265203687` scheiterte mit 403 GatedRepoError: `SebastianBodza/Kartoffelbox-v0.1` ist für den verwendeten Token nicht freigeschaltet. Es gibt keine Hörprobe.

**Erlaubt:** TTS-Tools und Workflow-Dokumentation im zugewiesenen Bereich.

**Verboten:** Runtime-Integration in v1.0, Workflow-Dateien, ungeprüfte Alternativmodelle, kostenpflichtige Generierung ohne ausdrückliche Nutzerfreigabe.

**Vorgehen:** HF-Freischaltung/Nutzeraktion, Lizenz, Gewichtszugriff, Hardwarebedarf und CI-Tauglichkeit getrennt bewerten. Keine Wiederholung mit unverändertem Token. Erst bei bestätigtem Zugang und geklärter Lizenz genau einen gezielten Einzeltest starten. Falls Zugang oder Lizenz nicht beschaffbar sind, dokumentiertes No-Go mit Ursache liefern und Aufgabe schließen.

**Abnahme:** Go/No-Go je Prüfpunkt; bei Erfolg Run-ID und tatsächlich erzeugtes Hörproben-Artefakt. Nutzer erteilt die Hörfreigabe. TTS bleibt außerhalb der Release-1.0-Freigabe, bis eine spätere Produktentscheidung erfolgt.

**Report:** Ergebnis je Prüfpunkt, konkrete Nutzeraktion, Commit-SHA falls vorhanden, Run-ID und Link/Pfad zum realen Hörproben-Artefakt oder eindeutige Bestätigung, dass keines existiert.
## 7. Zentrale Koordination — Arbeitsrhythmus
1. Fach-Chat prüft aktuellen Stand und Spezifikation im eigenen Scope.
2. Fach-Chat arbeitet nur innerhalb seiner Ownership und führt gezielte lokale Prüfungen aus.
3. Abgeschlossene Änderungen werden mit kleinen Commits direkt auf `main` gesichert.
4. Fach-Chat liefert den Pflicht-Report aus Abschnitt 5 an diesen Koordinations-Chat.
5. Zentrale Koordination prüft den Nachweis, aktualisiert die eigene Zeile in Abschnitt 4 und benennt den nächsten konkreten Schritt.

Bei Scope-Konflikt, fehlender Berechtigung, unklarer Spezifikation oder notwendiger Nutzeraktion nicht improvisieren. Status auf `BLOCKIERT` oder `WARTET_AUF_NUTZER` setzen und die konkrete Ursache nennen.
