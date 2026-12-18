# AUDIO_SPEC.md – Modulare Audio-Architektur, Bestand & Import-Matrix

**Stand:** 17.12.2026 · **Konsolidiert:** `game_assets/archive/old_assets/audio/README.md`, `AUDIO-ASSET-MATRIX.md` und `AUDIO-IMPORT-BACKLOG.md` in das einheitliche `game_assets/`-Suffix-Schema (`_NEW` / `_QA` / `_FAIL` / `_OK`).

---

**Verbindliche Inventur und Fehlbestandsliste:** [AUDIO_INVENTORY.md](AUDIO_INVENTORY.md). Game-Audio wird ausschließlich unter game_assets/audio/{sfx,equipment,scene-audio,music}/ gepflegt. Szenen erhalten keine eigenen Audio-Unterordner; Szenen-IDs stehen im Dateinamen und in assets_meta.json. game_assets/runtime/audio/ ist ausschließlich der freigegebene Runtime-Spiegel.

**Abgrenzung:** Podcasts, Weedify, Lern-Audios und TTS-Lerninhalte sind separate Lern-/Medieninhalte und ausdrücklich nicht Teil dieser Game-Audio-Spezifikation.

## 1. Grundprinzipien & Format

- **Modulares, eventgetriebenes Audio:** Da Szenen über dynamische Overlays und spielergesteuerte Geräte funktionieren, gibt es **keine** lauten, durchgehenden „Stadt-/Park-Lärmteppiche“. Die Grundszene wirkt bewusst ruhig.
- **Verbindliche Phasenfolge:** Zuerst MVP-Game-SFX für Animation, Bewegung, Interaktion, Pflanzen und Geräte. Voice Generation (TTS) folgt erst nach dem SFX-MVP. Keine Sprach-Samples, kein Stimmengewirr und keine vorproduzierten Voiceover-Packs importieren.
- **Musik ist Post-MVP:** Hintergrundmusik, BGM-Loops, vollständige Tracks und Radio-Sender sind keine Release-1.0-Voraussetzung. Die bestehende Ablage `game_assets/audio/music/` bleibt als spätere Erweiterung erhalten; im aktuellen MVP keine Musik-/Radio-Generierung oder Playback-Integration beginnen.
- **Laufzeitformat:** `.ogg` (Vorbis, 44.1 kHz; Mono für SFX/Events/Geräte, Stereo für Musik).
- **Ablage & Suffix-Workflow (identisch zu Bildern):**
  - Rohdatei: `<name>__<loop|oneshot|track>_NEW.<wav|mp3|ogg|m4a|flac>`
  - Verarbeitet (direkt im selben Ordner): `<name>_<loop|oneshot|track>_<QA|FAIL|OK>.ogg`
  - Lizenz- & Quellennachweis (CC0 bevorzugt, Creator, URL, SHA-256) in `docs/legal/licenses.md` bzw. `assets_meta.json`.

---

## 2. Vier modulare Wiedergabeklassen

1. **Quiet Ambience Beds (`_loop`):** Sehr leise Raum- oder Außenluft (z. B. Roomtone in `S03_wohnzimmer` und `S04_schlafzimmer`, zarter Wind in Außen-Szenen). Darf den Mix nie dominieren (-24 LUFS Zielpegel).
2. **Ambient Event One-Shots (`_oneshot`):** Kurze, unabhängige Einzelgeräusche aus Szenen-/Tageszeit-/Wetter-Pools (einzelnes Auto, Vogelruf, Hundebellen, Fahrradklingel) mit großzügigen zufälligen Pausen, Cooldowns und No-Repeat-Regel.
3. **Kontextuelle Gameplay- & Comedy-One-Shots (`_oneshot`):** Nur durch explizite Spielbedingungen getriggert (Zelt-Reißverschluss, Gießen, Schere, Hupe *nur* bei Verkehrskonflikt, Laden-Türglocke, Kasse, Easter-Egg-Gags). Haben immer Vorrang vor zufälliger Ambience (Ducking).
4. **Stateful Device Beds (`_loop`):** Eigene Klangfarbe je Gerätefamilie (**Clip-Umluftventilator** vs. **Rohr-Abluftventilator** – niemals derselbe Sound!) und eigene Aufnahmen je Stufe (`off→start`, `low`, `medium`, `high`, `stop`), synchron zur Rotor-Animation mit sauberem Crossfade.

---

## 3. Vorhandener Startbestand im Repo (zu prüfen → `_OK`)

Bereits im Repo vorhanden (alle CC0-Kandidaten, noch ohne finale Hör-/Mix-Freigabe):
- **10 Basis-SFX (`game_assets/audio/sfx/`):** 6× UI (`click`, `confirm`, `cancel`, `error`, `popup`, `menu_open`), 1× `level_up`, 1× `lever_pull`, 2× Wasser (`water_pour` 12,5 s → muss auf kurze Segmente getrimmt werden!, `water_splash` 4,8 s).
- **30 zusätzliche SFX (`game_assets/audio/sfx/`):** 15× Schritte, 8× Glas-Impacts, 4× Türschließer, 3× Soft-Fall-Akzente. Ältere Inventurtexte ordnen sie Kenney zu; ein passender Import-/Downloadnachweis und eine eindeutige Datei-zu-Lizenz-Zuordnung sind im aktuellen `audio-downloads.json`/Lizenzregister nicht vorhanden. Daher Lizenzstatus für diese 30 Dateien bis zum Herkunftsnachweis ungeklärt; keine Runtime-Freigabe.
- **5 prozedurale Musik-OGGs (`game_assets/audio/music/`):** Eigene Generierung (Hör-/Loop-Abnahme offen). *(Die 2 Incompetech-MP3s liegen unter `game_assets/archive/old_assets/audio/music/candidates/incompetech/`, sind nur Vergleichskandidaten mit CC BY 4.0 und bleiben außerhalb des Builds.)*
- **0 freigegebene `scene-audio`-Beds / Geräte-Loops.**

---

## 4. Fehlende Audio-Assets (Priorisierte Produktions-Matrix)

### P0 – MVP-Sounds für Animation, Interaktion und Gameplay (Zuerst beschaffen/verarbeiten)

| Gruppe | Ablage unter `game_assets/` | Benötigte Einzeldateien / Varianten | Trigger |
| --- | --- | --- | --- |
| **Schritte / Charakterbewegung** | `audio/sfx/` | Mehrere kurze, saubere Schritte-Takes; mindestens neutraler Indoor-Untergrund, optional Kies/Asphalt erst bei Bedarf | C01-Walkcycle; Trigger synchron zur tatsächlichen Bewegung, Cooldown/Variationen gegen hörbare Wiederholung |
| **Pflanzenpflege & Ernteaktionen** | `audio/sfx/` | Gießen (kurze Segmente), Sprühflasche, Erde schütten/Topf abstellen, Schere-Schnipp und Ernte-/Objektakzente | Sichtbare Game-Interaktionen an Pflanze, Topf und Grow-Equipment |
| **Zelt-Reißverschluss** | `audio/sfx/` | `tent_zipper_open_short/long`, `close_short/long` (je 2–3 Takes) | Zelt öffnen/schließen |
| **Zelt-Stoff & Klett** | `audio/sfx/` | `tent_fabric_rustle`, `tent_velcro_peel/attach` | Zeltklappe bewegen |
| **Clip-Umluftventilator** | `audio/equipment/` | Eigene Klangfarbe: `start`, `low`, `mid`, `high`, `stop` + Speed-Übergang | Lüfterstufe & Rotor-Loop |
| **Rohr-Abluftventilator** | `audio/equipment/` | Tieferer Motor/Luftstrom: `start`, `low`, `mid`, `high`, `stop` | Abluft-Zustand |
| **Grow-Controller** | `audio/equipment/` | Taster-Klick, Drehregler-Rasten, Bestätigungs-/Warn-Piep, Relais | Controller & Alarme |
| **Gießen (getrimmt)** | `audio/sfx/` | Kurzer Start, Gieß-Segmente, Stopp, Wasser in Erde, Tropfen | Gieß-Aktion |
| **Schritte (ergänzen)** | `audio/sfx/` | Vorhandene 15 Kenney-Takes prüfen + ggf. Fliesen/Kies ergänzen | Laufzyklus je Untergrund |

### P1 – Atmosphäre, Gärtnern & Szenen-Pools

| Gruppe | Ablage unter `game_assets/` | Benötigte Einzeldateien / Varianten | Trigger |
| --- | --- | --- | --- |
| **Pflanzenpflege & Ernte** | `audio/sfx/` | Sprühflasche, Erde schütten/Topf abstellen, Flaschendeckel/Dünger, Schere-Schnipp (mehrere), Glas-Deckel | Pflege- & Ernte-Aktionen |
| **`S01_growshop` / `S02_seedshop` – Shops** | `audio/scene-audio/` (Präfixe `s01_growshop_`, `s02_seedshop_`) | Türglocke, Kassen-Klingel/Schublade, ruhiges Shop-Roomtone, Flaschen-/Tütenrascheln | Shop-Eintritt & Kauf |
| **`S03_wohnzimmer` und `S04_schlafzimmer_growzelt`** | `audio/scene-audio/` (Präfixe `s03_wohnzimmer_`, `s04_schlafzimmer_growzelt_`) | Sehr leises Roomtone (Tag/Nacht), Möbelknarren, Lichtschalter/Zeitschaltuhr, leise Regentropfen; Zelt-Reißverschluss-/Pflege-SFX bleiben kontextuelle One-Shots in `audio/sfx/` | Wohnen, Indoor-Anbau & Pflanzenpflege |
| **`S05_stadtstrasse_01`, `S06_stadtstrasse_02`, `S07_balkon`, `S08_stadtpark` und `S09_job_lager`** | `audio/scene-audio/` (jeweilige kanonische Scene-ID als Dateipräfix) | Sehr leise Luft-/Blätter-Beds + separate One-Shots (einzelnes Auto, Vogelruf, Flügelschlag, Fahrradklingel, einzelnes Bellen; Hupe nur kontextuell!) | Randomizer mit Cooldown |

---

## 5. Low-Animation Comedy- & Easter-Egg-Shortlist (Bild + Audio gekoppelt)

Jeder Gag nutzt maximal 1–2 einfache Overlays + kurze One-Shots (mit Cooldown & optionalem `once_per_day`-Flag; Sprache ggf. separat via TTS):

| Event-ID | Visuelle Mini-Umsetzung | Audio-Layer (`_oneshot`) |
| --- | --- | --- |
| `COMEDY_SHOP_DOOR_BELL` | Vorhandene Tür / Shop-Eintritt | Türbewegung + Laden-Glöckchen |
| `COMEDY_CASH_REGISTER` | Theken-Interaktion | Kassenschublade + Klingel |
| `COMEDY_BIRD_FLYBY` | 4-Frame Vogel-Loop über Szene | Flügelschlag + 1–2 Piepser |
| `COMEDY_PIGEON_SCATTER` | 2–3 Vogel-Sprites starten hoch | Kollektives Flügelrauschen |
| `COMEDY_BALL_WINDOW` | Ball-Sprite + 1 Fensterriss-Overlay | Tritt + Glas-Impact (Kenney vorhanden!) + Ball-Abprall |
| `COMEDY_DOG_POO_STEP` | Kurzer Schritt-Stopp + Schuh-Anheben | Feuchtes Schmatzen + Klebe-Geräusch |
| `COMEDY_TRASH_BIN_CLANG` | Deckel rotiert 1× per Code | Hohles Metall-Klong + kurzes Klappern |
| `COMEDY_SWING_SQUEAK` | Schaukel schwingt leicht per Code | Kurzes Ketten-Quietschen |
| `COMEDY_SKATEBOARD_PASS` | 1 Skater-Sprite gleitet vorbei (`l0`) | Rollen + 1 Pflasterstein-Klack |
| `COMEDY_SLIP_RECOVER` | 2-Frame Rutsch-Pose | Schuh-Quietsch + Soft-Fall (Kenney vorhanden!) |
| `COMEDY_DOG_BARK_STARTLE` | Hund-Sprite + kleiner Code-Hopser | Einzelnes Bellen + Halsband-Klimpern |


## 6. Verbindliche Scope- und Strukturentscheidung

Die zentrale Quellstruktur und der Runtime-Spiegel sind in game_assets/README.md beschrieben. Keine Audioquellen unter game_assets/scenes/<scene_id>/audio/ anlegen. Vor der ersten Datei in audio/scene-audio/ sind verify_audio_checksums.py samt Tests um diese Kategorie zu erweitern und game_assets/runtime/audio/scene-audio/ in pubspec.yaml zu deklarieren. Podcasts und Lern-Audios bleiben vollständig außerhalb dieser Game-Audio-Pipeline.
## 9. MVP-Scope und spätere Phasen

- **Jetzt / MVP:** P0-One-Shots für Animationen und Charakterbewegung, Pflanzenaktionen, UI-/Game-Interaktionen, Zelt, Geräte und Shops; anschließend nur ausgewählte leise Szenen-Ambience. Überlappende Ereignisse müssen technisch unterstützt werden, ohne dass jeder neue SFX den vorherigen abschneidet.
- **Danach / Phase 2:** Voice Generation für Charaktere, Hinweise, Tutorials und Ereignisse. Erst starten, wenn das MVP-SFX-Paket integriert, quellen-/lizenzgeprüft und zur Hörfreigabe bereit ist.
- **Post-MVP:** Musik, BGM-Loops, vollständige Musiktitel, Radio-Katalog, Senderkennungen, RadioService, Trackrotation, Crossfade und optionale Musik-Downloads. Diese Funktionen blockieren Release 1.0 nicht.
- Alle Audiodateien bleiben `_QA`, bis technische Prüfung, eindeutiger Herkunfts-/Lizenznachweis und Nutzer-Hörfreigabe erfolgt sind.
