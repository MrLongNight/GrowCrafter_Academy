# Lane `AUDIO` — Sound-Beschaffung & Mix

> **Grundsatz:** Stil = realistisch/natürlich. Download (CC0 / sauber dokumentiertes CC-BY) zuerst; Eigenproduktion nur Plan B nach dokumentierter Suche. Hörproben sind **keine Blocker** und immer **gebündelt pro Szene/Kategorie**.
> **Chat-Ausgabe:** Im Chat nur kurz (Task-ID, Commit-Hash, 1–2 Zeilen Ergebnis). Alle Details/Probleme hier in die Datei schreiben.

## `AUDIO-01` · `P0` · `IN_PROGRESS` — 58 vorsortierte WAV-Kandidaten final prüfen & verarbeiten
- **Scope:** `docs/assets/AUDIO_SOURCE_SCREENING.md`, `docs/assets/AUDIO_NEEDS_MATRIX.md` (6-Spalten-Vertrag unverändert), `game_assets/audio/sfx/**`, `.github/workflows/audio-qa-review-mix.yml`.
- **Stand:** 58/58 WAVs inventarisiert (`cdecbad8`), CC0-Lizenzbelege vendort (`c434babb`), vorläufige `sound_id`-Mappings erstellt (`adfafab2`), Workflow `AUDIO · SFX QA Listening Review Mix` erweitert & **grün** (`5eb03ab3`, Run `51905533810`). **Noch offen:** bestätigte Treffer in `AUDIO_NEEDS_MATRIX.md` finalisieren (bzw. Workflow zur QA-OGG-Erzeugung nutzen).

## `AUDIO-02` · `P0` · `IN_PROGRESS` — Fehlende P0-Cue-Familien beschaffen & gebündelte Hörproben bauen
- **Scope:** `docs/assets/AUDIO_ASSET_ACQUISITION_PLAN.md`, `docs/assets/FREESOUND_SOURCES.md`, `docs/assets/AUDIO_NEEDS_MATRIX.md`, `game_assets/audio/**`.
- **Aufgabe:** Verbleibende P0-Cue-Familien beschaffen (CC0 zuerst, sonst dokumentiertes CC-BY). Danach pro Szene/Kategorie je **eine gebündelte Sammel-Hörprobe** über `audio-qa-review-mix.yml` erzeugen.
- **Startbefund (26.12.2026):** 51 P0-Cue-Zeilen stehen noch auf `fehlt` (17 Ambience, 17 SFX/Foley, 12 Loops, 5 UI). Beschaffungsplan und Prioritäten: `docs/assets/AUDIO_ASSET_ACQUISITION_PLAN.md`. AUDIO-01 bleibt parallel `IN_PROGRESS`; dessen Kandidaten-Dispatch ist noch offen.

## `AUDIO-03` · `P2` · `OPEN` — Audio-Regression beim 3D-Pflanzenpilot prüfen
- **Abhängigkeit:** Testvorbereitung parallel zu `DEV-05`; Laufzeitprüfung gemeinsam mit `WORLD-06`. Kein Umbau der Audio-Engine aufgrund des 3D-Piloten.
- **Scope:** `lib/audio/**`, `lib/game/**`, `game_assets/audio/**`, Audio-Tests und bei Bedarf `docs/assets/AUDIO_NEEDS_MATRIX.md`.
- **Aufgabe:** Sicherstellen, dass der 3D-Pflanzenpilot bestehende Musik, Ambience, UI-Sounds, Interaktions-SFX und Audio-Lifecycle nicht beeinträchtigt. Insbesondere Szenenwechsel, Öffnen/Schließen des Zelts, App-Pause/Resume und Renderer-Fallback prüfen.
- **Leitplanke:** 2D-Szenen-Audio und bestehende Cue-Zuordnungen bleiben unverändert. Keine neuen positionalen/3D-Audioeffekte ohne belegbaren Bedarf und separate Freigabe.
- **Abnahme:** Keine doppelten, abgeschnittenen oder hängenbleibenden Audio-Cues; Lautstärke-/Mute-Einstellungen und Audio-Fokus bleiben korrekt. Ergebnisse kurz in dieser Lane dokumentieren; Änderungen nur bei reproduzierbarer Regression.
