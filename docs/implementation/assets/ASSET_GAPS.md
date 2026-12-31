# ASSET_GAPS — Grafik-Lücken S01–S10 und Charaktere

Stand: 31.12.2026  
Quelle der Runtime-Szenenbestände: `docs/archive/SCENE_RUNTIME_INVENTORY.md` (Manifest-basierter Snapshot).  
Charakter-Pipeline: `docs/implementation/tasks/WORLD.md`.

## Szenen S01–S10

| Szene | Runtime-Bestand | 1.0-Einschätzung | Konkrete Lücke / Folge |
|---|---:|---|---|
| S01 Growshop | 298 freigegebene Einträge | vorhanden / spielbar | Aus dem Bestandszähler allein keine konkrete fehlende Grafik ableitbar; Detail-QA der Ebenen bleibt separat. |
| S02 Seedshop | 124 freigegebene Einträge | vorhanden / spielbar | Die drei geforderten Teilansichten (Tresen, Mutterpflanzenraum außen, innen) sind nicht durch den Runtime-Zähler einzeln belegt; Mutterpflanzenraum-Cleanplates müssen separat nachgewiesen werden (WORLD-01). |
| S03 Wohnzimmer | 294 freigegebene Einträge | vorhanden / spielbar | Balkontür-/Balkon-Zielgrafik S07 fehlt als Runtime-Szene; S03-Tür-Hotspots benötigen visuelle Cleanplate-Kalibrierung (WORLD-13). |
| S04 Growzelt | 89 freigegebene Einträge | vorhanden / spielbar | 3D-Pflanzeninspektor ist Code-seitig in Arbeit; fehlende Runtime-Grafik nicht aus dem Szenenzähler ableitbar (WORLD-12). |
| S05 Wohnstraße | 76 freigegebene Einträge | nur Übergang | Kein eigenständiger Spielort; weitere Props/Wetter-/Pfadkopplung sind laut Runtime-Integrationsinventar offen und nicht pauschal 1.0-Pflicht. |
| S06 Einkaufsstraße | 72 freigegebene Einträge | nur Übergang | Kein eigenständiger Spielort; weitere Props/Wetter-/Pfadkopplung sind laut Runtime-Integrationsinventar offen und nicht pauschal 1.0-Pflicht. |
| S07 Balkon | 0 freigegebene Einträge | fehlt / gesperrt | Gesamte Runtime-Szenenbasis fehlt: Cleanplate, dynamische Ebenen, Occlusion und FX/Licht. |
| S08 Stadtpark | 163 freigegebene Einträge | vorhanden / spielbar | Eigene Cleanplate und Runtime-Layer vorhanden; keine konkrete fehlende 1.0-Grafik durch Inventar belegt. |
| S09 Job-Lager | 0 freigegebene Einträge | fehlt / gesperrt | Gesamte Runtime-Szenenbasis fehlt: Cleanplate, dynamische Ebenen, Occlusion und FX/Licht. |
| S10 Entsorgung | 0 freigegebene Einträge | fehlt / gesperrt | Gesamte Runtime-Szenenbasis fehlt: Cleanplate, dynamische Ebenen, Occlusion und FX/Licht. |

**Einordnung:** Das Inventar zählt ausschließlich genehmigte Einträge unter `game_assets/runtime/scenes/`. Null bedeutet fehlende freigegebene Runtime-Einträge, nicht die Erlaubnis, Platzhaltergrafiken zu erfinden. S05/S06 sind ausdrücklich Übergangsszenen; S07/S09/S10 bleiben mangels Runtime-Basis gesperrt.

## Charaktere

### 1.0 — vorhandene / spielbare Pipeline-Basis
- Die Charakter-Pipeline besitzt einen dokumentierten Testcharakter (`game_assets/source/characters/test/apose.png`) und die Runtime-/Renderer-Anbindung wird über `lib/game/character/glb_character_model.dart` geführt.
- Die Produktionsfreigabe einzelner Charaktermodelle ist nicht aus dem Pipeline-Status allein ableitbar. CHAR-15D wartet auf Nutzerentscheidung zur Gesichtsoptik; CHAR-15E ist davon abhängig.
- Für bestehende Charaktere keine fehlenden Runtime-Grafiken behaupten, solange Manifest-/Modellprüfung pro ID fehlt.

### v1.1+ — Erweiterungen / nicht MVP-blockierend
- Zusätzliche spielbare Charaktere aus `c03`–`c05`, `c08`, `c09`, `c11`–`c16` sind als Vorlagen dokumentiert, aber ihre vollständige Modell-/Rig-/Animationsfreigabe ist nicht belegt.
- Viseme, Blinzeln, Lächeln und weitere Blendshape-Ausdrücke (CHAR-15G) sind offene Pipeline-Erweiterungen.
- Batch-/Hash-Cache und Dual-T4-Skalierung (CHAR-15H) sind Pipeline-Verbesserungen, keine fehlenden 1.0-Spielgrafiken.
- Katze `c10` benötigt ein separates Vierbeiner-Rig und ist nicht Teil des humanoiden 1.0-Umfangs.

## Verbindliche Nachweisgrenzen
- Die Szene-Zahlen stammen aus dem archivierten Runtime-Inventar und sind ein Snapshot, keine Live-Prüfung jedes Bildes.
- Source-Dateien mit Suffixen wie `_OK`, `_NEW` oder `_QA` gelten ohne Eintrag im Runtime-Manifest nicht als freigegebene Runtime-Grafik.
- Keine Assets wurden entfernt oder ersetzt. Neue Cleanplates, Charaktermodelle oder Animationen werden nur nach belegter Quelle, Lizenz- und visueller QA als verfügbar geführt.
