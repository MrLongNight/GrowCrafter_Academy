# Lane `AUDIO` — Sound & Voice (gestuft)

> Realistisch/natürlich. CC0 zuerst, sonst dokumentiertes CC-BY. Hörproben gebündelt (kein Blocker). Max. 5 `OPEN`-Tasks. TTS/Voice ist für Stufe 5 (v1.1+) geparkt, nicht gestrichen.

## `AUDIO-04` · `P0` · `OPEN` — P0-Liste auf den Kern-Loop fokussieren
- **Ziel:** Aus den 51 offenen P0-Zeilen die ca. 25 wichtigsten für den 1.0-Kern-Loop markieren; Rest auf P1/Stufe 5.
- **Scope:** `docs/audio/AUDIO_NEEDS_MATRIX.md` (6-Spalten-Vertrag unverändert).
- **Abhängigkeiten:** keine.
- **Schritte:** Cues für T1 → Kauf → Grow → Ernte → Curing → Entsorgung als P0 behalten; Rest umpriorisieren.
- **Abnahme:** Max. ~25 offene P0-Zeilen, 6-Spalten-Vertrag intakt.

## `AUDIO-05` · `P1` · `OPEN` — Runtime-Integration (OGG)
- **Ziel:** Freigegebene Cues als OGG einbinden inkl. Lautstärke/Mute, Audio-Fokus, Pause/Resume.
- **Scope:** `game_assets/runtime/audio/**`, `lib/core/audio/**`, Tests.
- **Abhängigkeiten:** `AUDIO-01`, `AUDIO-02`.
- **Schritte:** Zuordnung, Audio-Fokus, Test gegen fehlende Dateien, Lizenzübersicht im Spiel.
- **Abnahme:** Audio-Tests in CI grün; gebündelte Hörprobe für den Nutzer.

## `AUDIO-01` · `P0` · `IN_PROGRESS` — 58 WAV-Kandidaten
- **Stand:** Inventar, Lizenzen, Mappings, Review-Mix grün (Run `51905533810`).
- **Offen:** Treffer in `AUDIO_NEEDS_MATRIX.md` finalisieren.

## `AUDIO-02` · `P0` · `IN_PROGRESS` — Fehlende P0-Cues
- **Stand:** 25 CC0-Dateien importiert, Run `52182589257` verarbeitete 24; 8 neue warten auf technischen Review.
- **Offen:** Nach `AUDIO-04` nur noch die fokussierte Liste abarbeiten.

## `AUDIO-03` · `P2` · `BLOCKED` — TTS / Voice (Stufe 5, v1.1+)
- **Ursache (BLOCKED):** Bewusst nach dem 1.0-Kern-Loop (Stufe 5) eingeplant; nicht gestrichen.
