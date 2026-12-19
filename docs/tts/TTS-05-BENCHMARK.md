# TTS-05 – Qwen3-TTS Zugang, Lizenz, Benchmark und Runner

Stand: 2026-12-19. P1, isoliert und nicht release-blockierend.

## A01 – Modellentscheidung

**Kartoffelbox v0.1/v0.2 und Kartoffelbox Turbo sind aus dem aktiven Pfad entfernt.** Der auto-gated Zugang zum Drittanbieter-Repository ist keine Projektvoraussetzung mehr. Es gibt keine HF_TOKEN-Abhängigkeit und keine Freischaltung durch einen Modellautor.

**Aktiver Kandidat:** `Qwen/Qwen3-TTS-12Hz-1.7B-VoiceDesign`
- Öffentliches, nicht-gated Hugging-Face-Modell; der Download erfordert keinen persönlichen HF-Token.
- Apache-2.0 laut offizieller Model Card.
- Deutsch wird ausdrücklich unterstützt.
- VoiceDesign erlaubt die Beschreibung unterscheidbarer Stimmprofile in natürlicher Sprache.
- Emotion und Prosodie können über natürliche Sprachinstruktionen gesteuert werden.
- Ein Modellprozess bleibt für den gesamten Batch geladen; der vorhandene JSONL-Runner übernimmt Cache, Resume, Job-Isolation, Logs und Artefakte.

Offizielle Modellquellen: [Qwen3-TTS Model Card](https://huggingface.co/Qwen/Qwen3-TTS-12Hz-1.7B-VoiceDesign), [Qwen3-TTS GitHub](https://github.com/QwenLM/Qwen3-TTS). Das Modell ist öffentlich und nicht gated; es wird kein HF_TOKEN benötigt.

**Verworfene Kandidaten:**
- Kartoffelbox-v0.1 und Kartoffelbox Turbo: HF-Zugriff manuell beschränkt; damit aus dem aktiven Pfad entfernt.
- Offizielles Chatterbox Multilingual: öffentlich, MIT und deutschfähig, aber Upstream seit August 2026 archiviert und ohne Wartung/Support. Daher nicht als neue Hauptabhängigkeit gewählt.
- Fish Audio S2: starke freie Emotionssteuerung, aber S2 Pro erlaubt laut Lizenz nur Forschung/nicht-kommerzielle Nutzung; für ein kommerziell nutzbares Spiel ungeeignet, solange keine separate kommerzielle Lizenz vorliegt.

## A02 – Hörbenchmark

Der Benchmark enthält **13 Jobs**:
- Stimmenvergleich: drei definierte deutsche Stimmprofile × drei identische Testtexte = 9 Jobs.
- Emotionsvergleich: dieselbe Warnmeldung neutral sowie freundlich/ermutigend, neugierig/überrascht, besorgt/ernst und bestimmt/verärgert = 5 Clips; der neutrale Clip ist bereits in den neun Basisjobs enthalten.

Stimmprofile:
- de_voice_a: männlich, mittlere bis tiefe Lage, warm/ruhig/sonor.
- de_voice_b: weiblich, mittlere Lage, hell/freundlich/lebendig.
- de_voice_c: männlich, höhere Tenorlage, markant/leicht rau.

Die Profile werden über stabile, wiederverwendete VoiceDesign-Instruktionen beschrieben. Ob die Sprecheridentität über mehrere Jobs ausreichend konsistent bleibt und ob die Emotionsunterschiede hörbar funktionieren, wird erst anhand der erzeugten Hörproben bewertet. Keine Modellkarten-Aussage wird als Hörfreigabe ausgegeben.

Bewertung je Clip (1–5): Natürlichkeit, Verständlichkeit, Stimmkonsistenz, Emotionserkennbarkeit, deutsche Aussprache und Prosodie/Tempo. Zusätzlich binär: Artefakte, Auslassungen/Wiederholungen, falsche Zahlen/Aussprache. Technische Kennzahlen: Modell-Ladezeit, Generierungszeit, Audiodauer, Echtzeitfaktor, Dateigröße und Fehlerstatus.

## A03 – Action-Runner

`audio/voice_samples/tts_action_runner.py` bleibt backend-neutral und stellt bereit:
- JSON-Matrix mit voiceId, Text, Emotion/Instruktion und Ausgabeformat.
- deterministischen Cache-Key, Resume, isolierte Einzeljobs und atomare Run-Manifeste.
- persistentes JSONL-Backend: Qwen3-TTS wird einmal geladen und verarbeitet die Jobs nacheinander.
- WAV-Prüfung, SHA-256, Laufzeiten, strukturierte Logs und MP3/OGG/FLAC-Konvertierung.
- `--dry-run` validiert den Plan, ohne Modellgewichte zu laden oder Audio zu erzeugen.

Backend: `audio/voice_samples/qwen3_tts_backend.py`. Paketversion: `qwen-tts==0.1.1`.

Die manuelle Action ist durch `confirm_generation` geschützt. Ein echter Modelllauf erzeugt Audio und lädt öffentliche Modellgewichte; er wird erst nach ausdrücklicher Nutzerfreigabe gestartet. CI führt nur Syntax-, Unit- und Dry-run-Tests aus.

## Reproduzierbare Prüfung

```bash
python -m py_compile audio/voice_samples/tts_action_runner.py audio/voice_samples/qwen3_tts_backend.py audio/voice_samples/tts_listening_packs.py
python -m unittest audio/voice_samples/test_tts_action_runner.py audio/voice_samples/test_tts_listening_packs.py audio/voice_samples/test_qwen3_tts_backend.py -v
python audio/voice_samples/tts_action_runner.py --manifest audio/voice_samples/tts_benchmark_jobs.json --backend python audio/voice_samples/qwen3_tts_backend.py --backend-persistent --dry-run
```

Die Generierung bleibt separat und manuell geschützt. Erst nach den Hörproben werden Stimmen und Emotionen freigegeben.
