# TTS-05 – Qwen3-TTS Zugang, Lizenz, CPU-Optimierung und Benchmark

Stand: 2026-12-19. P1, isoliert und nicht release-blockierend.

## Modellentscheidung

Aktiver Kandidat: Qwen/Qwen3-TTS-12Hz-1.7B-VoiceDesign. Öffentlich, nicht-gated, Apache-2.0, Deutsch wird unterstützt. Kartoffelbox ist aus dem aktiven Pfad entfernt.

## CPU-only Implementierung

Der manuelle Hörbenchmark verwendet jetzt ServeurpersoCom/qwentts.cpp statt des Python-/PyTorch-Backends:
- nativer C++/GGML-CPU-Build über buildcpu.sh; keine GPU, CUDA oder Vulkan erforderlich.
- Qwen 1.7B VoiceDesign Talker als Q4_K_M GGUF (ca. 1,18 GB).
- Codec als Q4_K_M GGUF (ca. 255 MB); empfindliche RVQ-/Codec-Pfade bleiben gemäß Upstream-Quantisierungspolitik in höherer Präzision.
- OpenBLAS aktiv (GGML_BLAS=ON).
- Persistenter tts-server lädt Modell und Codec einmal pro Workflow und verarbeitet alle 13 Jobs. Kein Modell-Reload pro Satz.
- CPU explizit über --device CPU und GGML_BACKEND=CPU erzwungen.
- BLAS/OpenMP auf zwei Threads begrenzt, um die vier vCPU des Standard-GitHub-Runners nicht durch konkurrierende Threadpools zu überbuchen.
- Offline-Asset-Erzeugung; kein TTS-Laufzeitcode in der Android-App.

Gepinnte Upstream-Versionen:
- qwentts.cpp: f7e9ad57e01b2fb6a3f55785d683e09a19cc0153
- GGUF-Repository: b7ee2e8c7459c3bea99da23e3d178125a7d1713c

## Weitere CPU-Optimierungen recherchiert

1. Q4_K_M quantisiert den großen Talker, reduziert RAM-/Speicherbandbreite gegenüber F32.
2. Native GGML-Kernels statt Python-Framework-Overhead.
3. OpenBLAS für CPU-Matrixoperationen.
4. GGML CPU-ISA-Backends nutzen optimierte x86-Instruktionen.
5. Thread-Pool-Limits vermeiden Oversubscription.
6. KV-Cache bleibt im persistenten Engine-Prozess erhalten.
7. Modellgewichte werden einmal geladen und für alle Zeilen wiederverwendet.
8. Vorhandener Cache/Resume spart bereits erfolgreich generierte Dateien bei Folge-Runs.

## Benchmark-Einordnung

- qwen3-tts-rs meldet für 1.7B CustomVoice CPU-F32 RTF 5,39–6,48 auf einem DGX Spark mit 20 ARM-CPU-Kernen und 120 GB RAM. Andere Implementierung/Hardware/Präzision.
- Ein anderer Rust/GGUF-Ansatz meldet auf Intel Core i9-13980HX CPU-Int4 RTF 1,144. High-End-Mobil-CPU, nicht der GitHub-Runner.
- qwentts.cpp hat einen dokumentierten CPU-Lauf mit 1.7B VoiceDesign Q4_K_M und 16 Threads; das veröffentlichte Log enthält aber keinen vollständigen Wall-Clock-/RTF-Wert.
- Es gibt daher noch keinen belastbaren RTF-Wert für den GitHub-Runner. Der neue Workflow misst die Generierungszeit, Audiodauer und den RTF jedes Clips auf dem tatsächlichen Zielrunner. Erst diese Messung entscheidet, ob die Geschwindigkeit ausreicht.

Quellen:
https://github.com/TrevorS/qwen3-tts-rs
https://github.com/QwenLM/Qwen3-TTS/discussions/187
https://github.com/ServeurpersoCom/qwentts.cpp/blob/master/tests/tts-CPU-Q4_K_M.log
https://github.com/ServeurpersoCom/qwentts.cpp/blob/master/docs/ARCHITECTURE.md
https://huggingface.co/Serveurperso/Qwen3-TTS-GGUF

## Hörbenchmark

13 Jobs:
- drei deutsche Stimmenprofile × drei identische Testtexte = 9 Jobs.
- fünf Emotionsversionen einer Warnmeldung; der neutrale Clip ist bereits in den neun Basisjobs enthalten.

Stimmprofile:
- de_voice_a: männlich, mittlere bis tiefe Lage, warm/ruhig/sonor.
- de_voice_b: weiblich, mittlere Lage, hell/freundlich/lebendig.
- de_voice_c: männlich, höhere Tenorlage, markant/leicht rau.

Die Stimmkonsistenz und Hörqualität müssen anhand der Audiodateien bewertet werden. Bewertet werden Natürlichkeit, Verständlichkeit, Stimmkonsistenz, Emotionserkennbarkeit, deutsche Aussprache, Prosodie/Tempo, Artefakte und Auslassungen.

## Runner

audio/voice_samples/tts_action_runner.py bleibt backend-neutral. qwentts_cpp_backend.py ist ein persistenter JSONL-Adapter zum einmalig geladenen CPU-Server. Er misst Laufzeit, Audiodauer und RTF und unterstützt WAV/MP3/OGG/FLAC. Cache, Resume, SHA-256, Einzeljob-Isolation und Run-Manifeste bleiben erhalten.

Die manuelle Action ist durch confirm_generation geschützt. CI führt nur Syntax-, Unit- und Dry-run-Tests aus. Ein echter Modelllauf lädt die öffentlichen Q4-Gewichte und erzeugt Audio auf dem GitHub-Runner.

Reproduzierbare Tests:
    python -m py_compile audio/voice_samples/tts_action_runner.py audio/voice_samples/qwentts_cpp_backend.py
    python -m unittest audio/voice_samples/test_tts_action_runner.py audio/voice_samples/test_tts_listening_packs.py audio/voice_samples/test_qwen3_tts_backend.py audio/voice_samples/test_qwentts_cpp_backend.py -v
    python audio/voice_samples/tts_action_runner.py --manifest audio/voice_samples/tts_benchmark_jobs.json --backend python audio/voice_samples/qwentts_cpp_backend.py --backend-persistent --dry-run
