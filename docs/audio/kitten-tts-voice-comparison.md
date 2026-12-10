# Kitten TTS 2 Mini – Voice comparison run

## Zweck

Manueller, reproduzierbarer Hörtest auf einem normalen GitHub-hosted CPU-Runner. Es werden ausschließlich Vergleichsdateien als Actions-Artefakt erzeugt; es wird nichts nach `assets/audio/` importiert oder committed.

## Start

GitHub → Actions → **Kitten TTS 2 Mini voice comparison** → **Run workflow**.

Nach erfolgreichem Lauf das Artefakt `kitten-tts-2-mini-voice-comparison` herunterladen und entpacken. `REPORT.md` und `manifest.csv` enthalten die Zuordnung; die WAVs sind nach Sprache, Stimme und Variante benannt.

## Umfang

- 7 Profile: 3 weibliche Charakterstimmen, 3 männliche Charakterstimmen und 1 weibliche Erzählerstimme.
- Deutsch und Englisch mit je einem festen, sprachlich angepassten GrowCrafter-Text.
- Pro Stimme und Sprache: neutral, langsamer (Calm-Pacing-Proxy) und schneller (Upbeat-Pacing-Proxy).
- Insgesamt 42 WAV-Dateien, sofern alle Profile erfolgreich erzeugt werden.
- WAV PCM 16-bit, mono, 24 kHz.

Die Stimmen Eleanor, Serena, Diana, Otis, Vincent und Martha sind als englische Stimmen mit deutscher Sprachunterstützung dokumentiert. Für das dritte männliche Profil wird Max auf Englisch und Jonas auf Deutsch verwendet, da Max nicht als deutsches Mini-Voice-Profil aufgeführt ist. Das ist ausdrücklich kein identischer Sprechervergleich für dieses Profil.

## Einschränkung: Mood-Steuerung

Kitten TTS 2 Mini dokumentiert Voice- und Speed-Parameter, aber keine explizite Emotion-/Mood-Steuerung. Die beiden Varianten ändern deshalb nur das Sprechtempo und sind Mood-Proxys, keine echte Emotionserzeugung. Die Demo des größeren Kitten-TTS-2-Modells mit Emotionstags ist nicht mit der Mini-ONNX-Laufzeit gleichzusetzen.

## Lizenz und Einsatz

Dieses Experiment nutzt ausschließlich das offene Modell `KittenML/kitten-tts-2-mini` lokal im Runner, ohne API-Key. Generierte Dateien bleiben Hörproben und sind nicht automatisch für Runtime freigegeben. Vor einer Produktintegration Modell- und Paketlizenz für den konkreten Release-Stand erneut prüfen und die Stimmen persönlich abnehmen.
