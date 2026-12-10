# Kitten TTS 2 Mini – Voice comparison run

## Zweck

Reproduzierbarer Hörtest auf einem normalen GitHub-hosted CPU-Runner. Der Workflow erzeugt WAV-Vergleichsdateien und konvertiert jede Probe in das repository-einheitliche OGG-Vorbis-Format. Die OGG-Dateien werden dauerhaft im Repository gespeichert und zusätzlich als Actions-Artefakt gebündelt.

## Start

GitHub → Actions → **Kitten TTS 2 Mini voice comparison** → **Run workflow**.

Nach erfolgreichem Lauf liegen die OGG-Dateien unter `assets/audio/samples/voices/kitten_tts_2_mini/`. Das Artefakt `kitten-tts-2-mini-voice-comparison` enthält außerdem WAVs, OGGs, `REPORT.md`, `manifest.csv` und `texts.json`.

## Umfang

- 7 Profile: 3 weibliche Charakterstimmen, 3 männliche Charakterstimmen und 1 weibliche Erzählerstimme.
- Deutsch und Englisch mit je einem festen, sprachlich angepassten GrowCrafter-Text.
- Pro Stimme und Sprache: neutral, langsamer (Calm-Pacing-Proxy) und schneller (Upbeat-Pacing-Proxy).
- Insgesamt 42 WAV/OGG-Paare, sofern alle Profile erfolgreich erzeugt werden.
- WAV-Vergleich: PCM 16-bit, mono, 24 kHz.
- Repository-Assets: OGG Vorbis, mono, 44.1 kHz, FFmpeg libvorbis quality 5.

## Einheitliche Dateinamen

Schema: `sample_voice_<language>_<voice_id>_<delivery>.ogg`

Beispiel: `sample_voice_de_female_01_eleanor_neutral.ogg`

Alle Dateien liegen unter `assets/audio/samples/voices/kitten_tts_2_mini/`. Sie bleiben Hörproben und sind ausdrücklich nicht in `pubspec.yaml` als Runtime-Assets registriert.

Die Stimmen Eleanor, Serena, Diana, Otis, Vincent und Martha sind als englische Stimmen mit deutscher Sprachunterstützung dokumentiert. Für das dritte männliche Profil wird Max auf Englisch und Jonas auf Deutsch verwendet, da Max nicht als deutsches Mini-Voice-Profil aufgeführt ist. Das ist ausdrücklich kein identischer Sprechervergleich für dieses Profil.

## Einschränkung: Mood-Steuerung

Kitten TTS 2 Mini dokumentiert Voice- und Speed-Parameter, aber keine explizite Emotion-/Mood-Steuerung. Die beiden Varianten ändern deshalb nur das Sprechtempo und sind Mood-Proxys, keine echte Emotionserzeugung. Die Demo des größeren Kitten-TTS-2-Modells mit Emotionstags ist nicht mit der Mini-ONNX-Laufzeit gleichzusetzen.

## Lizenz und Einsatz

Dieses Experiment nutzt ausschließlich das offene Modell `KittenML/kitten-tts-2-mini` lokal im Runner, ohne API-Key. Generierte Dateien bleiben Hörproben und sind nicht automatisch für Runtime freigegeben. Vor einer Produktintegration Modell- und Paketlizenz für den konkreten Release-Stand erneut prüfen und die Stimmen persönlich abnehmen.
