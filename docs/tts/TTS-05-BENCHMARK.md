# TTS-05 – Qwen3-TTS 1.7B CustomVoice CPU Benchmark

Stand: 2026-12-23.

## Fixed constraints

- Model: Qwen3-TTS 1.7B CustomVoice; German input text and English instructions.
- Runner: GitHub Actions ubuntu-latest, CPU-only, server started with --device CPU.
- Engine: Serveurperso/qwentts.cpp at f7e9ad57e01b2fb6a3f55785d683e09a19cc0153.
- Persistent inference: one server process per quantization batch; Talker and Codec load once per batch.
- Quantizations: Q8_0 reference and Q4_K_M; optional BF16 reference controlled by include_reference_quant (default false). Talker and codec quantizations always match.
- Workflow is manual only and requires confirm_generation=true.
- CI runs syntax, unit and dry-run checks only. It never downloads model weights or generates audio.
- Existing cache and resume are enabled.
- QWEN_TTS_MODEL_ALIAS matches the running server alias for each quantization.
- BF16 split and finalization are rejected unless include_reference_quant=true; the manual workflow passes --include-reference only for its optional BF16 batch.
- The manual Q8_0 batch performs one real [hmm] audio probe before the benchmark batch, saves the WAV and records the probe result in manifest.json. The probe runs only after confirm_generation=true.

## Important upstream capability boundary

The pinned qwentts.cpp revision supports CustomVoice speaker selection, English instructions, temperature, top_k, repetition_penalty and seed. It does not expose native --emotion/STEER, --rate, --volume or --steer-weight controls, and it has no inline-tag parser.

The benchmark labels its implementation honestly:
- emotion recipe is supplied as English CustomVoice instruction text;
- secondary instruct override is appended after the emotion recipe;
- rate and volume are applied after synthesis using FFmpeg;
- steer_weight adds a stronger English intensity instruction, not native model steering;
- inline tags are passed through unchanged as text. The upstream has no tag parser, so tags may be spoken literally; the actual [hmm] probe WAV and measured metadata are included in the output manifest for listening review.

These are not native STEER measurements. Implementing genuine STEER requires an upstream model/ABI capability; adding a CLI spelling alone would not create that capability.

## Eight axes

1. Quantization: Q8_0, Q4_K_M and optional BF16; Vivian, joy recipe, growshop text.
2. Voices: Vivian, Ryan, Aiden, Dylan; Q8_0, neutral.
3. Emotion recipes: neutral, joy, anger, fear, sadness, surprise; Vivian, Q8_0.
4. Anger instruct overrides: baseline, strong, very strong, multidimensional.
5. Temperature: 0.7, 0.9, 1.1; top_k=50 and repetition_penalty=1.05.
6. Sadness prosody: baseline, rate=0.85, volume=0.9, both, and both plus steer_weight=12.
7. Text length: short, medium, long; neutral.
8. Natural language/disfluencies: baseline, hmm, pause, sigh, huff, written Ähm, and repetition penalty 1.0/1.05/1.10.

## Outputs

- tts-output/final/manifest.json: per-clip timing, audio duration, RTF, characters, sampling settings, seed, inline tags, and production estimates.
- tts-output/final/composite/vivian_all_variants.wav: 14 clips in requested order with 300 ms silence.
- tts-output/final/composite/manifest_composite.json: composite order, timing and per-clip parameters.
- tts-output/probes/inline-tag-hmm-Q8_0.wav and inline_tag_probe.json: actual single-clip probe output, duration, RTF and parser-capability result.
- tts-logs/server-*.log: persistent server logs.
- README.md includes the per-clip metrics table and N=50/100/250/500 production-estimate table.
- talker_ms_per_frame is parsed from the pinned upstream server log line [Perf] TalkerDecode; server_ms_per_frame_estimate is separately labelled end-to-end.

Production formula: production_seconds ~= weighted_RTF * average_audio_duration_seconds * N_clips. Estimates for N=50, 100, 250 and 500 are written to both manifest.json and README.md.

## Manual run

Open Actions → TTS · German CustomVoice CPU Benchmark. Keep include_reference_quant=false for Q8_0 and Q4_K_M. Set confirm_generation=true to authorize actual CPU generation.

## Verifizierter manueller Benchmark-Lauf #180

- GitHub Actions: [Run #180](https://github.com/MrLongNight/GrowCrafter_Academy/actions/runs/51421048855) — **success**, Job `generate` vollständig erfolgreich.
- Commit des Laufs: `4dbb75b3cdb1af28ba17885a374bd4787fbce370`.
- Manuelle Freigabe: `confirm_generation=true`; optionaler Referenzlauf `include_reference_quant=true` (deshalb Q8_0, Q4_K_M **und** BF16 generiert).
- Ergebnis: **37/37 Jobs erfolgreich, 0 fehlgeschlagen**; 35 Q8_0-Jobs, 1 Q4_K_M-Job, 1 BF16-Job.
- Gesamte Audiodauer: **550,071 s**; gesamte gemessene Generierungs-Wall-Clock-Zeit: **1.397,188 s**; gewichteter RTF: **2,54001**.
- Nach Quantisierung: Q8_0 520,391 s Audio / 1.318,397 s Wall-Clock / RTF 2,53347; Q4_K_M 16,000 s / 33,606 s / RTF 2,10036; BF16 13,680 s / 45,186 s / RTF 3,30306.
- Vivian-Composite: **14 Clips**, 300 ms Stille zwischen Clips, Gesamtdauer **195,02 s**.
- Inline-Probe: `[hmm]` erfolgreich generiert; 16,56 s Audio, 42,5425 s Laufzeit, RTF 2,56899, Talker 63,29 ms/Frame. Der gepinnte Parser unterstützt das Tag nicht nativ; tatsächliche Aussprache muss anhand der WAV auditiv bewertet werden.
- Hochrechnung laut finalem README: N=50 **31,47 min**, N=100 **62,94 min**, N=250 **157,34 min**, N=500 **314,68 min**.
- Artefakt: `qwen3-customvoice-german-cpu-benchmark`, ID `17700904376`, 89 Dateien/Einträge, ZIP-Größe 27.973.002 Bytes. Enthält Einzel-WAVs, Probe, Composite, Manifeste, README und Engine-Logs.

**Interpretation:** Die CPU-Pipeline und alle 37 Generierungsjobs sind technisch erfolgreich. Der RTF > 1 bedeutet, dass die Generierung auf dem getesteten Runner langsamer als Echtzeit ist. Die Werte sind ein einzelner Runner-Lauf, kein statistischer Benchmark über mehrere Maschinen/Läufe. Klangqualität, Emotionsunterscheidbarkeit und die wörtliche Behandlung der Inline-Tags benötigen weiterhin eine menschliche Hörprüfung; es gibt dadurch keine Runtime-Freigabe.
