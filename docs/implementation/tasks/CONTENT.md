# Lane `CONTENT` — Lerninhalte, Audio & TTS

> Vereint `CONTENT` + `AUDIO`. **Scope:** `lib/data/content/**`, `game_assets/runtime/content/**`, `docs/content_review/**`, `docs/audio/**`, `docs/assets/AUDIO_NEEDS_MATRIX.md`, `game_assets/audio/**`, `game_assets/runtime/audio/**`, `lib/core/audio/**`.
> KI-Entwürfe sind `needsReview`; `approved` setzt nur der Nutzer. `pre-commit.ci - push: error during ci config` ignorieren (keine `.pre-commit-config.yaml`).

## `AUDIO-02` · `P0` · `IN_PROGRESS` — Fehlende P0-Cues
- Basis: `AUDIO-04` erledigt (`docs/assets/AUDIO_NEEDS_MATRIX.md`: **25 P0-MVP, 114 P1-Polish, 0 P2-Nice**, 25 CC0-Imports aus `52182589257`). Nur die fehlenden der 25 P0-Cues schließen/zuordnen.
- Abgleich 29.12.2026 (Matrixstand auf `main`): exakt 25 P0-Cue-Zeilen: **11 `QA vorhanden`, 13 `CC0-Rohkandidat vorhanden`, 1 `fehlt`**. Der vorherige Task-Vermerk 11/6/8 und die Aussage „sieben ohne Rohkandidat“ waren veraltet; maßgeblich ist die Matrix. Nach den Pass-by-, Ventilator- und Deep-Ventilation-Rohfunden bleibt `s04.ambience.tent` vollständig ohne Rohkandidat. `s01.pedestrian.foley` bleibt trotz CC0-Schrittaufnahme nur teilweise abgedeckt (Leine/Wagen fehlen), daher bleibt diese Anforderung in der Rohkandidaten-Klasse und benötigt weitere passende Foley-Elemente. `s01.ambience.day` besitzt ebenfalls nur einen ungehörten, zusammengesetzten CC0-Rohkandidaten. Keine Nutzer-Hör- oder Runtime-Freigabe; AUDIO-02 bleibt IN_PROGRESS, bis alle 25 P0-Anforderungen passend zugeordnet und geprüft sind.

- Quellenfund 29.12.2026: Freesound-Eintrag „Empty army stock store atmosphere with traffic, fan rotating, air conditioning blowing and counter noise“ von felix.blume (14.11.2023), 5:17.072, WAV 48 kHz/24-bit/Stereo, ausdrücklich CC0. Inhaltlich möglicher Hör-/Importkandidat für `s01.ambience.day` (Shop-Innenraum, Verkehr außen, Ventilator/AC); wegen zusammengesetzter Perspektive kein belegter Ersatz für die separaten `s01.traffic.passby`-/`s01.fan.loop`-Cues. Download erfordert Freesound-Login; deshalb nicht importiert, nicht in der Matrix als Bestand gezählt und keine QA-Freigabe. Quelle: https://freesound.org/people/felix.blume/sounds/710654/ .

## `AUDIO-05` · `P1` · `OPEN` — Runtime-Integration (OGG)
- Freigegebene Cues als OGG einbinden inkl. Lautstärke/Mute, Audio-Fokus, Pause/Resume & fehlende-Datei-Test.

## `CONTENT-05` · `P1` · `OPEN` — Release-Gate Inhalte
- Prüfskript für vollständige Units, erreichbare Quellen, Fragenpools und `approved`-Status.

## `CONTENT-06` · `P1` · `OPEN` — `T1`-Einsteiger-Übersicht + 2 SVG-Infografiken (Single Source of Truth)
- **Eine Basisdatei pro Kursbaustein** als Source of Truth für **eBook**, **Podcast „Weedify“** und **Video „WeedTube“** (gleiche Fakten/Regeln; XP fest aus `skill_tree.json`: **`+60 XP`** / **`+250 XP`**; `T1_E04` inkl. `seedshop_starter_bridge`).
- Gemini-PDF-Export wird nicht weiter verfolgt: die 2 fehlenden Infografiken (1. Lernpfad `T1_E01–E06`, 2. 3-Stufen-/Freischalt-Ablauf) sauber als **SVG** mit exakten deutschen Labels in `docs/content_review/` anlegen (optional später HTML/SVG→PDF per Workflow).

## `CONTENT-02` · `P0` · `BLOCKED` — T1 komplett (DE + EN + Fragenpools)
- **GESTOPPT:** Vorzeitige `t1_e01_*`-Entwürfe aus `7ecff7d2` wurden gelöscht. `00_Master_Curriculum_SimParams.pdf` (1:1-Match, 157/157 Einheiten) und `T2–T5` (v1.1+) liegen vor; es fehlt noch das **Einzel-Dossier `01_` (T1)** vom Nutzer. Keine eigenen Kurstexte/Fragen schreiben!

## `CONTENT-03` · `P1` · `BLOCKED` — T9 (Ernte, Trocknung, Curing)
- Wartet auf das **Einzel-Dossier `09_` (T9)** vom Nutzer — keine Fragen vorab erstellen.

## `CONTENT-04` · `P1` · `BLOCKED` — T8 (Genetik/Samen, ohne Klone in 1.0)
- Wartet auf das **Einzel-Dossier `08_` (T8)** vom Nutzer (`seeds_genetics.md` bereits vorhanden).

## `AUDIO-03` · `P2` · `BLOCKED` — TTS / Voice (`qwen3-tts`)
- Geparkt für Stufe 3/5 (nicht gestrichen).

- Quellenfund 29.12.2026: Freesound „Air vent (looped)“ von lfyaudio (24.03.2026), 2:09, WAV 48 kHz/16-bit/Stereo, ausdrücklich CC0 und laut Beschreibung nahtlos loopbar. Als gemeinsamer Ventilator-/Luftstrom-Rohkandidat für `s01.fan.loop`, `s02.fan.loop` und `s04.tent.fan.loop` eingetragen. Noch ungehört; Gerätecharakter, Perspektive, Pegel und Loop-Naht müssen geprüft werden. Keine QA-, Nutzer-Hör- oder Runtime-Freigabe. Quelle: https://freesound.org/people/lfyaudio/sounds/848969/ .

- Quellenfund 29.12.2026: Freesound „Room Tone, Deep Ventilation“ von Kinoton (23.01.2020), 3:05.414, WAV 48 kHz/24-bit/Stereo, CC0. Als vorläufigen Rohkandidaten für `s02.ambience.cleanroom` eingetragen. Lüftungs-/Raumton passt grundsätzlich, bildet aber die akustische Hygiene-Schleuse/Vorraum-Perspektive nicht nachweislich ab; Download und Hör-/Mixprüfung offen. Keine QA-, Nutzer-Hör- oder Runtime-Freigabe. Quelle: https://freesound.org/people/Kinoton/sounds/503255/ .

- Recherche 29.12.2026 für `s04.ambience.tent`: geprüft wurden aktuelle öffentliche CC0-Treffer zu Ventilator-/Raumton. „room big fan“ (Yuval, Freesound über SoundSpool) ist zwar als CC0 ausgewiesen (WAV, 48 kHz/24-bit/Stereo, 1:25), enthält aber laut Beschreibung einen großen Raum mit lautem Ventilator und entfernter tickender Uhr; eine geschlossene Growzelt-Perspektive ist nicht belegt. Deshalb ausdrücklich **nicht** als Rohkandidat zugeordnet. Quelle: https://soundspool.com/sounds/room-big-fan . Der einzige weiterhin vollständig fehlende P0-Cue bleibt `s04.ambience.tent`; keine Hör-, QA- oder Runtime-Freigabe.

- Recherche 29.12.2026 für `s04.ambience.tent`: „Greenhouse Ambience“ von BM007 beschreibt einen großen, weitgehend leeren Gewächshausraum mit Lüftung und Vögeln, ist aber unter Attribution-NonCommercial 3.0 veröffentlicht und damit kein geeigneter CC0-Rohkandidat für den kommerziell nutzbaren Bestand. Quelle: https://freesound.org/people/BM007/sounds/540966/ . „small cellar room-tone“ von Yuval ist CC0 (WAV, 48 kHz/24-bit/Stereo, 1:40) und beschreibt einen kleinen Kellerraum mit elektrischem Brummen und mechanischer Lüftung; die geschlossene Growzelt-Akustik ist jedoch nicht belegt. Daher ebenfalls nicht zugeordnet. Quelle: https://soundspool.com/sounds/small-cellar-room-tone . `s04.ambience.tent` bleibt **fehlt**; keine Hör-, QA-, Nutzer- oder Runtime-Freigabe.

- Recherche 29.12.2026 für `s04.ambience.tent`: Freesound „Room tone air conditioning equipment 4“ von mbezzola (05.10.2022), 3:09.474, WAV 48 kHz/24-bit/Stereo, CC0. Die Beschreibung verortet die Aufnahme ausdrücklich in einem Kontroll-/Serverraum einer großen Rundfunkanlage. Trotz passender Lüftungsgeräusche belegt sie keine geschlossene Growzelt-Perspektive und wird daher **nicht** als Rohkandidat zugeordnet. Quelle: https://beta.freesound.org/people/mbezzola/sounds/652477/ . `s04.ambience.tent` bleibt **fehlt**; keine Hör-, QA-, Nutzer- oder Runtime-Freigabe.

- Recherche 29.12.2026 für `s04.ambience.tent`: „large indoor fan on low - 1“ von FOSSarts (27.10.2024), 10.562 s, WAV 96 kHz/32-bit/Stereo, ausdrücklich Public Domain/CC0. Laut Beschreibung direkt hinter einem großen Indoor-Ventilator mit Windschutz aufgenommen. Möglicher Geräte-/Ventilator-Foley-Kandidat, belegt aber kein geschlossenes Growzelt-Grundbett und wird deshalb **nicht** `s04.ambience.tent` zugeordnet. Quelle: https://freesound.org/people/FOSSarts/sounds/761929/ . `s04.ambience.tent` bleibt **fehlt**; keine Hör-, QA-, Nutzer- oder Runtime-Freigabe.

- Recherche 29.12.2026 für `s04.ambience.tent`: „24h ambiance pt-03 - 2025 04 16 00h00 - 03h00 Gergueil Greenhouse“ von Sadiquecat (18.04.2025), 3:00:00, OGG 48 kHz/160 kbps/Stereo, laut Beschreibung in einem Gewächshaus aufgenommen und ausdrücklich CC0. Die lange Aufnahme dokumentiert eine reale Gewächshausumgebung, aber keinen geschlossenen Growzelt-Innenraum; sie bleibt **Recherche-/Hörkandidat ohne Matrix-Zuordnung**. „Greenhouse Ambience“ von BM007 ist Attribution-NonCommercial 3.0 und nicht für den kommerziellen Bestand geeignet. `s04.ambience.tent` bleibt **fehlt**; kein Download, keine Hör-, QA-, Nutzer- oder Runtime-Freigabe. Quellen: https://freesound.org/people/Sadiquecat/sounds/799465/ ; https://freesound.org/people/BM007/sounds/540966/ .

- Recherche 29.12.2026 für `s04.ambience.tent`: Freesound „Room Tone, Soft Ventilation“ von Kinoton (20.05.2017), 40.823 s, WAV 48 kHz/24-bit/Stereo, CC0. Allgemeine Innenraum-/Klimaanlagen-Atmosphäre; geschlossener Growzelt-Innenraum nicht belegt. Daher **nicht** als Rohkandidat zugeordnet. Quelle: https://freesound.org/people/Kinoton/sounds/393574/ . `s04.ambience.tent` bleibt **fehlt**; keine Download-, Hör-, QA-, Nutzer- oder Runtime-Freigabe.

- Recherche 29.12.2026 für `s04.ambience.tent`: „room tone fan 801am 220813_0497.wav“ von klankbeeld (13.02.2023), 1:43.612, WAV 48 kHz/24-bit/Stereo, beschreibt einen Wohnraum mit offenen Fenstern, Ventilator-Luftstrom und Außengeräuschen; Attribution 4.0 mit zusätzlicher Einschränkung gegen Royalty-Free-Stockmaterial. Weder akustisch passend noch für den kommerziellen Asset-Bestand freigegeben; nicht zugeordnet. „Greenhouse Ambience“ (BM007; Attribution-NonCommercial 3.0) und „large indoor fan on low - 1“ (FOSSarts; CC0, reine Ventilator-Nahaufnahme) bestätigen ebenfalls keine geschlossene Growzelt-Ambience. `s04.ambience.tent` bleibt **fehlt**. Quellen: https://freesound.org/people/klankbeeld/sounds/674563/ ; https://freesound.org/people/BM007/sounds/540966/ ; https://freesound.org/people/FOSSarts/sounds/761929/ .

- Recherche 29.12.2026 für `s04.ambience.tent`: „Opening and closing greenhouse windows“ von pimstoltz (CC0), 53 s, WAV 96 kHz/24-bit/Mono, ist ein mechanischer Fensterkurbel-One-shot, kein kontinuierliches Zelt-Grundbett. „Sound Atmosphere in a House“ von Joseph SARDIN (CC0), 1:47, Stereo, 48 kHz/24-bit, ist allgemeiner Innenraum-Raumton ohne belegte Growzelt-Perspektive. Beide nicht zugeordnet. Quellen: https://soundspool.com/sounds/opening-and-closing-greenhouse-windows ; https://bigsoundbank.com/sound-atmosphere-in-a-house-s2458.html . `s04.ambience.tent` bleibt **fehlt**.

- Recherche 29.12.2026: „24h ambiance pt-01 - 2025 04 15 20H20 - 21h00 Gergueil Greenhouse“ von Sadiquecat (17.04.2025), 40:00.769, OGG 48 kHz/Stereo, CC0. Gewächshausaufnahme bei Regen, aber weder geschlossenes Growzelt noch spezifische Innenperspektive belegt; nur Recherche-/Hörhinweis, keine P0-Zuordnung. Quelle: https://freesound.org/people/Sadiquecat/sounds/799252/ . `s04.ambience.tent` bleibt **fehlt**.

- Recherche 29.12.2026 für `s04.ambience.tent`: Freesound „Rain as heard from inside a greenhouse“ von richwise (21.02.2024), 3:52.204, WAV 48 kHz/24-bit/Stereo, ausdrücklich CC0. Zwei Mikrofone waren nahe dem Dach eines kleinen Gewächshauses bei leichtem/mittlerem Regen befestigt. Das belegt eine Regen-/Gewächshausperspektive, aber weder ein geschlossenes Growzelt noch dessen Innenraum-/Lüfter-Grundbett; daher **nicht** als Rohkandidat für `s04.ambience.tent` zugeordnet. Quelle: https://freesound.org/people/richwise/sounds/724263/ . `s04.ambience.tent` bleibt **fehlt**; kein Download, keine Hör-, QA-, Nutzer- oder Runtime-Freigabe.


- Recherche 29.12.2026 für `s04.ambience.tent`: Freesound „Rain Storm - Inside a Greenhouse (Storm Austen)“ von justamudkip (22.10.2026), 3:30.943, WAV 48 kHz/24-bit/Mono, ausdrücklich CC0. Die Aufnahme dokumentiert Regen innerhalb eines Gewächshauses während Storm Austen, aber keinen geschlossenen Growzelt-Innenraum und kein kontinuierliches Lüfter-/Raumton-Grundbett. Daher nicht als Rohkandidat für `s04.ambience.tent` zugeordnet; allenfalls separater Regen-Foley-/Layer-Hörhinweis. Kein Download und keine Hör-, QA-, Nutzer- oder Runtime-Freigabe. Quelle: https://freesound.org/people/justamudkip/sounds/875618/ . `s04.ambience.tent` bleibt **fehlt**.
