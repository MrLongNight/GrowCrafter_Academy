# Kitten TTS 2 – Konfiguration und Performance

## Bisheriger Audition-Workflow
| Parameter | Bisher |
|---|---|
| Runtime | Python / PyTorch (kittenml) |
| Runner | ubuntu-latest |
| Runner-Ressourcen (dieses öffentliche Repository) | 4 vCPU, 16 GB RAM, 14 GB SSD |
| Modell | KittenML/kitten-tts-2, 1,7B Parameter |
| Gewichte | emb4, ca. 469–492 MB |
| Decoder | default, ca. 459 MB, Qualitätsdecoder |
| Preset | expressive |
| Stimmen | Bella, Bruno, Maeve, Marcus |
| Generierung | 60 Samples sequenziell |
| Ausgabe | WAV temporär, OGG Vorbis q5 |
| Timeout | 90 Minuten |

## Neuer CPU-Benchmark
- Eine Stimme pro Lauf (Bella oder Bruno auswählbar).
- Zehn englische Sätze mit neutralen und emotionalen Markierungen.
- Jede Ausgabe einzeln als WAV-Datei.
- Erfasst Modell-Ladezeit, Generierungszeit pro Satz und Gesamtdauer.
- JSON-Bericht mit Runner- und Modellparametern.
- Manuell startbar; keine Commits und keine Änderungen an main durch den Benchmark.
- GitHub-hosted ubuntu-latest für dieses öffentliche Repository: 4 vCPU, 16 GB RAM, 14 GB SSD.
- Thread-Vergleich 1/2/4 ist beim Workflow-Start auswählbar.
- Workflow protokolliert tatsächlich zugewiesene CPUs, RAM und Disk und cached pip- sowie Hugging-Face-Downloads.

## Benchmark-Konfiguration
| Parameter | Wert |
|---|---|
| Engine | kitten_tts_cpp – native C++ / GGML / llama.cpp CPU-Inferenz |
| Gewichte | TQ2_1 GGUF, ternär und verlustfrei gepackt |
| Decoder | student_w4 |
| Preset | stable |
| Stimme | Bella oder Bruno |
| Threads | 1, 2 oder 4 |
| Samples | 10 WAV-Dateien, einzeln gespeichert |
| Audioformat | 24 kHz mono float WAV (Engine-Standard) |

student_w4 reduziert vor allem Decoder-Footprint und Speicherbandbreite; daraus folgt nicht automatisch ein proportionaler Geschwindigkeitsgewinn. Der entscheidende Test ist native C++/GGML statt der nicht auf Geschwindigkeit optimierten Python-Demo-Implementierung.

## Modellvarianten (Python/PyTorch)
| weights | Größe | Einordnung |
|---|---:|---|
| emb4 | ca. 469–492 MB | Embedding quantisiert, kleiner Download |
| packed | ca. 954 MB | Verlustfrei gepackte ternäre Gewichte |
| full | ca. 3,47 GB | BF16-Referenz |

Die C++-Engine nutzt ein eigenes TQ2_1-GGUF-Format (ca. 1,03 GB), nicht die emb4-Datei und nicht das 3,47-GB-BF16-Format.

## Weitere Stellschrauben
- Engine: native C++/GGML statt Python/PyTorch auf CPU.
- Threads: 1/2/4 messen; nicht mehr Threads als verfügbare vCPU blind voraussetzen.
- Decoder: student_w4 für den Geschwindigkeitstest; anschließend Audio gegen default vergleichen.
- Preset: stable statt expressive für diesen Geschwindigkeitstest.
- Emotionen: Tags steuern den Vortrag; sie erzeugen keine parallelen Stimmen. Die zehn Sätze werden nacheinander synthetisiert.
- Caching: GitHub-gehostete Runner sind frische VMs; ein Cache muss explizit eingerichtet werden.

## Start
GitHub Actions → Kitten TTS 2 CPU benchmark (10 samples) → Run workflow.
Das Artefakt enthält zehn WAV-Dateien und report.json.
