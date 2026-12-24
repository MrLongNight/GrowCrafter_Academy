# TTS-05 – Qwen3-TTS 1.7B CustomVoice Native CPU Benchmark

Stand: 24.12.2026.

## Verbindlicher Engine-Stand

- Upstream: [gabriele-mastrapasqua/qwen3-tts](https://github.com/gabriele-mastrapasqua/qwen3-tts).
- Gepinnter Commit: `ef339be58a778b062e1c14382347964552eae007`.
- Engine: Pure C, OpenBLAS, Linux CPU; keine Python-/PyTorch-Inferenz und kein GGUF-Backend.
- Modell: `Qwen/Qwen3-TTS-12Hz-1.7B-CustomVoice`, native Safetensors-Dateien aus Hugging Face.
- Build: `make clean && make blas SIMD=portable`.
- Stimmen: die nativen CustomVoice-Presets `vivian`, `ryan`, `aiden`, `dylan` (Upstream enthält weitere Presets).
- Native Quantisierung: `INT8` (`--int8`), `INT4` (`--int4`) und `BF16` (kein Quantisierungsflag). Alte GGUF-Bezeichnungen `Q8_0` und `Q4_K_M` werden nicht mehr verwendet.

## Native Feature-Abbildung

| Benchmark-Feld | Native Engine-Steuerung |
|---|---|
| `emotion` | `--emotion` (z. B. joy, anger, fear, sad, surprise); neutral ohne Flag |
| `steer_weight` | `--steer-weight` |
| `rate` | `--rate` |
| `volume` | `--volume` |
| `instruct_override` | `--instruct` |
| Inline-Tags im Text | Native Composer-/Markup-Parsing: `[pause:500ms]`, `[sigh]`, `[huff]`, `[hmm]`, Mood-Tags |
| Sampling | `--temperature`, `--top-k`, `--rep-penalty`, `--seed` |

Es gibt keine englischen Emotion-Instructions als Ersatz für STEER, keine FFmpeg-Tempo-/Lautstärke-Nachbearbeitung und keine wörtlich durchgereichten Inline-Tags. FFmpeg wird nur optional für die reine Container-Formatkonvertierung verwendet; der Benchmark erzeugt WAV.

## Build, Runner und Test-Gates

- `.github/workflows/tts-cpu-engine-build.yml`: checkt den gepinnten Upstream aus, installiert Build-Tools/OpenBLAS, kompiliert `qwen_tts` und prüft die nativen CLI-Optionen ohne Modelldownload.
- `.github/workflows/tts-runner-tests.yml`: Python-Compile, 37-Job-Dry-Run ohne Modellzugriff und vollständige TTS-Unittests.
- `.github/workflows/tts-benchmark-manual.yml`: manuell, nur mit `confirm_generation=true`; baut die native Engine, lädt das 1.7B-CustomVoice-Safetensors-Modell, führt INT8/INT4 und optional BF16 aus und lädt WAVs/Manifeste/Logs als Artifact hoch.
- `tts_action_runner.py` behält Resume-/Cache-/JSONL-Persistenz. Der native Adapter startet die Engine-CLI pro nicht gecachtem Job; alle Modellparameter werden direkt an die native Engine übergeben.
- `confirm_generation` bleibt Default `false`. CI-Dry-Runs laden weder Modellgewichte noch erzeugen sie Audio.

## Acht Benchmark-Achsen

1. Native Quantisierung: INT8, INT4 und optional BF16.
2. CustomVoice-Stimmen: Vivian, Ryan, Aiden, Dylan.
3. Native Emotion/STEER: neutral, joy, anger, fear, sadness, surprise.
4. Native `--instruct`-Overrides.
5. Sampling: Temperatur 0.7/0.9/1.1, top-k und repetition penalty.
6. Prosodie: rate, volume und steer-weight als native Engine-Parameter.
7. Textlänge: kurz, mittel, lang.
8. Inline-Markup/Disfluencies: `[hmm]`, `[pause:500ms]`, `[sigh]`, `[huff]` sowie geschriebenes Ähm und Wiederholungen.

## Output-Artefakte

- `tts-output/final/manifest.json`: native Engine-Revision, Quantisierung, Parameter, Laufzeit, WAV-Dauer und RTF.
- `tts-output/final/composite/vivian_all_variants.wav`: feste 14-Clip-Reihenfolge mit 300 ms Stille.
- `tts-output/final/composite/manifest_composite.json`: Reihenfolge, Zeitmarken und Parameter.
- `tts-output/probes/inline-tag-hmm-INT8.wav` und `inline_tag_probe.json`: echter nativer Inline-Tag-Probe-Lauf.
- `tts-logs/`: pro Job gespeicherte CLI-Fehler-/Statusantworten.

Produktionsformel: `production_seconds ~= weighted_RTF * average_audio_duration_seconds * N_clips`; Hochrechnungen für N=50/100/250/500 stehen im finalen Manifest und README.

## Manueller Lauf

Actions → **TTS · German CustomVoice Native CPU Benchmark**. `include_reference_quant=false` führt INT8 und INT4 aus. `confirm_generation=true` autorisiert Modell-Download und reale CPU-Generierung. BF16 ist optional.

## Historische Vergleichbarkeit

Der frühere Benchmark-Lauf #180 (37/37 Jobs) verwendete ein anderes GGUF-Backend ohne native STEER-/Markup-Unterstützung. Seine Laufzeit- und Audioergebnisse bleiben als historischer Datensatz erhalten, sind aber **nicht** als Messung der nativen Engine oder als direkte Quantisierungsvergleichswerte zu verwenden. Der neue Benchmark muss mit der nativen Engine erneut ausgeführt werden; ein erfolgreicher Build-/Unit-Test-Lauf ist keine Hör- oder Produktionsfreigabe.
