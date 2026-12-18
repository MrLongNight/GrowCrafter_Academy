# TTS-05 – Zugang, Lizenz, Benchmark und Runner

Stand: 2026-12-18. Dieser Workstream ist P1 und nicht release-blockierend.

## A01 – Zugang und Modellvergleich

| Kandidat | Modellbasis | HF-Metadaten-Lizenz | HF-Gate | Deutsch / Hinweise | Entscheidung |
| --- | --- | --- | --- | --- | --- |
| SebastianBodza/Kartoffelbox-v0.1 | ResembleAI/Chatterbox Standard | MIT | auto-gated | Deutscher Fine-Tune; Model Card nennt Entwicklungsstand und 600k Trainingssamples. v0.2-Vokalausdrücke sind Preview/experimentell. | Qualitätskandidat, bis HF-Zugriff freigeschaltet ist blockiert. |
| SebastianBodza/Kartoffelbox_Turbo | ResembleAI/Chatterbox-Turbo | CC-BY-4.0 | auto-gated | 350M-Basis; Model Card sagt ausdrücklich, dass Training nach Loss-Divergenz abgebrochen wurde und Paralinguistic Tags wahrscheinlich nicht unterstützt werden. | Kein MVP-Favorit; separate Lizenzprüfung und Hörtest nötig. |
| ResembleAI/chatterbox (Multilingual) | offizielles Chatterbox Multilingual | MIT | nicht gated | 23 Sprachen inkl. Deutsch; V3 ist laut Model Card die neuere multilingual Basis. Upstream-Repository erklärt Chatterbox seit August 2026 ausdrücklich als eingestelltes Research-Projekt ohne Wartung/Support. | Technisch prüfbarer No-Gate-Kandidat, aber archiviert; DE-Qualität noch nicht auditiert. |

Das offizielle Chatterbox-GitHub-Repository bestätigt MIT für den Code, erklärt das Projekt aber seit August 2026 als archiviertes Research-Projekt ohne Wartung, Support oder kostenpflichtigen TTS-Dienst. Daher ist es kein aktiver Anbieter-/Supportpfad.

HF-Repository-Metadaten zuletzt live abgefragt: v0.1 gated=auto, license=mit, usedStorage≈7.50 GB; Turbo gated=auto, license=cc-by-4.0, usedStorage≈31.63 GB; offizielles Chatterbox gated=false, license=mit.

**Reproduzierter Blocker:** GitHub Actions Run 50265203687 / Run #89, Job 155033395874, Step „Generate MP3 files“ scheitert mit huggingface_hub.errors.GatedRepoError: 403 Client Error; HF sagt, dass das Repository eingeschränkt ist und der Token nicht auf der autorisierten Liste steht. Eine erneute reine Metadaten-/Pfadprüfung mit dem aktuell verbundenen HF-Konto am 18.12.2026 ergab ebenfalls „access denied for this token“. Es wurde kein Gewicht heruntergeladen und kein unveränderter Generierungs-Retry gestartet.

**Aktuelle A01-Entscheidung: NO-GO für Produktion.** Kartoffelbox v0.1 bleibt der einzige bevorzugte Hörtest-Kandidat, ist aber bis zur bestätigten Freischaltung und Klärung der Sprecherrechte nicht ausführbar. Das ist ein Zugangs-/Freigabe-No-Go, kein negatives Qualitätsurteil. Turbo wird wegen Trainingsabbruch, separater Lizenz und unsicherer Tag-Unterstützung nicht als Ersatz gewählt. Das offizielle Chatterbox ist zugänglich, aber archiviert und ohne Wartung/Support; es wird nicht ungeprüft als Ersatz eingeführt. Weitere unveränderte Zugriffsversuche sind ausgeschlossen.

**Nutzeraktion für Kartoffelbox:** Mit dem eigenen HF-Konto auf der Modellseite anmelden und Zugriff anfragen/Terms akzeptieren. Danach einen HF-Token mit Read-Rechten als GitHub Actions Secret HF_TOKEN hinterlegen/aktualisieren. Token niemals in Chat, Commit oder Logs einfügen. Die Freischaltung muss über einen kontrollierten Zugriffstest bestätigt werden.

**Lizenzhinweis:** Die HF-Metadaten deklarieren die genannten Modelllizenzen. Das ersetzt keine Prüfung von Trainingsdaten, Referenzstimmen, Sprecherrechten oder etwaigen Drittkomponenten. Insbesondere Turbo ist nicht MIT. Keine Referenzstimme ohne dokumentierte Einwilligung/Nutzungsrechte verwenden.

## A02 – Hörbenchmark (noch nicht generiert)

Es werden keine Audiodateien erzeugt, solange Zugriff, Lizenzprüfung und Nutzerfreigabe fehlen. Der Benchmark ist als kontrollierter Hörvergleich vorbereitet:

### Stimmensatz
Drei deutlich unterschiedliche, rechtmäßig nutzbare deutsche Referenzstimmen:
- de_voice_a: männlich, mittlere bis tiefe Lage, ruhig/warm.
- de_voice_b: weiblich, mittlere Lage, klar/lebendig.
- de_voice_c: männlich oder weiblich, höhere Lage bzw. markant anderer Klang als A/B.

Die Beschreibungen sind Auswahlziele, keine Behauptung über bereits vorhandene Stimmen. Referenzdateien und Sprecher-Einwilligungen fehlen noch; vorliegende Referenzdateien nicht voraussetzen.

### Identische Testtexte
1. Alltag/Prosodie: „Willkommen zurück. Wir prüfen gemeinsam den nächsten Schritt und nehmen uns dafür die nötige Zeit.“
2. Zahlen/Aussprache: „Die Temperatur liegt bei zweiundzwanzig Komma fünf Grad. Die Luftfeuchtigkeit beträgt fünfundfünfzig Prozent.“
3. Warnung: „Achtung: Der Filter ist ausgefallen. Bitte prüfe die Abluft, bevor du weitermachst.“

### Vergleichsmatrix (20 Jobs vorbereitet)
- **Stimmenvergleich:** alle drei Stimmen × alle drei Texte × neutrales Profil (9 Jobs).
- **Emotionsvergleich:** eine nach Stimmvergleich ausgewählte Stimme × identischer Warntext in vier zusätzlichen Profilen; neutral ist bereits in den neun Basisjobs enthalten (4 Jobs).
- **Vokal-Tag-Test:** separat und einzeln <haha>, <chuckle>, <wow>, <hmm_neugierig>, <hmph>, <huh>, <ohhh> (7 Jobs). Keine Tags als erfolgreich werten, bevor ein echter Clip hörbar geprüft wurde.

**Wichtige Trennung:** exaggeration und cfg_weight sind Intensitäts-/Sampling-Regler, keine garantierten Emotion-Klassen. Die Tags aus Kartoffelbox v0.2 sind laut Model Card Preview-Funktionen; sie werden separat bewertet und nicht als allgemeine Emotionssteuerung verkauft. Turbo unterstützt die Kartoffelbox-v0.2-Tags laut Modellkarte wahrscheinlich nicht.

### Bewertungsbogen (je Clip, 1–5)
Natürlichkeit, Verständlichkeit, Stimmkonsistenz, Emotionserkennbarkeit, deutsche Aussprache, Prosodie/Tempo. Zusätzlich binär: Artefakte, Auslassungen/Wiederholungen, falsche Zahlen/Aussprache. Technische Kennzahlen: Modell-Ladezeit, Generierungszeit, Audiodauer, Echtzeitfaktor, Dateigröße, Fehlerstatus. Ziel ist eine kleine Auswahl von 2–3 Stimmen, nicht eine große Stimmenbibliothek.

## A03 – Action-Runner

audio/voice_samples/tts_action_runner.py stellt einen schlanken, backend-neutralen Batch-Runner bereit:
- JSON-Matrix mit voiceId, text, emotion, output_format und beliebigen zusätzlichen Modell-/Profilfeldern.
- deterministischer Cache-Key über alle Jobdaten außer Job-ID und Ausgabeziel; Referenz-Audiodateien fließen zusätzlich mit ihrem SHA-256-Inhaltshash ein;
- Resume über vorhandene Cache-Artefakte;
- jeder Job wird isoliert ausgeführt; Fehler stoppen den Batch nicht;
- pro Job ein Log, SHA-256 und Laufzeit; run_manifest.json wird nach jedem Job atomar aktualisiert;
- --dry-run validiert und zeigt den Plan ohne Audio-Generierung;
- Backend wird als argv ohne Shell ausgeführt. Der Standardmodus startet es je Job; der optionale persistente JSONL-Modus hält ein Modell im Speicher und verarbeitet alle Jobs nacheinander in einem Prozess.
- audio/voice_samples/kartoffelbox_backend.py lädt Kartoffelbox-v0.1 einmalig, verwendet pro Job voiceReference, seed und emotionProfile und gibt Dauer/Generierungszeit als strukturierte Antwort zurück. WAV ist nativ; MP3/OGG/FLAC werden über ffmpeg kodiert.
- Die Kartoffelbox-v0.1-Modellkarte dokumentiert audio_prompt_path sowie exaggeration, temperature und cfg_weight. Die installierte chatterbox-tts-Laufzeit ist beim ersten autorisierten Durchlauf trotzdem technisch zu verifizieren; bis dahin ist kein erfolgreicher Modelllauf behauptet.
- Der persistente Backend-Modus spricht JSON Lines: eine Job-Anfrage pro Zeile, genau eine JSON-Antwort pro Zeile auf stdout. Diagnoseausgaben gehören auf stderr.

Beispiel:
```bash
python audio/voice_samples/tts_action_runner.py \
  --manifest audio/voice_samples/tts_benchmark_jobs.json \
  --backend python audio/voice_samples/kartoffelbox_backend.py \
  --backend-persistent \
  --dry-run
```

**Kosten-/Trigger-Schutz:** Der bisherige automatische Push-Trigger für die TTS-Action wurde entfernt. Die Action in `.github/workflows/tts-benchmark-manual.yml` ist nur noch per workflow_dispatch verfügbar; der Boolean confirm_generation steht standardmäßig auf false und muss ausdrücklich aktiviert werden. In diesem Auftrag wurde die Action nicht gestartet.

Der vorhandene generate_kartoffelbox.py bleibt als historisches Einzel-Batch-Skript erhalten. Der neue kartoffelbox_backend.py implementiert den per-Job-Vertrag und hält das Modell im persistenten Runner-Prozess geladen. Die Modell-API audio_prompt_path ist durch das Kartoffelbox-v0.1-README belegt; der echte Modelllauf ist weiterhin durch HF-Zugriff und Referenzstimmen blockiert.

## Offene Nutzerentscheidungen
1. HF-Zugriff auf Kartoffelbox v0.1 beantragen/freischalten und Secret HF_TOKEN aktualisieren.
2. Drei Referenzstimmen mit dokumentierten Nutzungsrechten bereitstellen oder ausdrücklich erlauben, nur die vorhandenen Modell-Demos als erste Vorprüfung zu nutzen.
3. Vor dem ersten echten Benchmark-Run ausdrückliche Freigabe erteilen.

## Reproduzierbare lokale Prüfung

```bash
python -m unittest audio/voice_samples/test_tts_action_runner.py -v
python audio/voice_samples/tts_action_runner.py --manifest audio/voice_samples/tts_benchmark_jobs.json --backend python audio/voice_samples/kartoffelbox_backend.py --backend-persistent --dry-run
```


## Technischer Stand nach Runner-Ausbau

- Der Runner kann ein Backend einmal starten und für die gesamte Matrix offenhalten. Damit wird das Modell nicht mehr für jeden Clip neu geladen.
- Die manuelle Action sichert erfolgreiche Job-Caches über `actions/cache` zwischen Runs; fehlgeschlagene Einzeljobs können bei erneutem manuellen Start übersprungen werden, sofern Manifest und Referenz-Audios unverändert sind.
- Dry-run schreibt jetzt ebenfalls einen vollständigen `run_manifest.json`; damit sind Plan- und echte Runs gleichartig auswertbar.
- Die Action bleibt ausschließlich manuell startbar. Zusätzlich prüft sie vor Installation/Modellzugriff, ob `HF_TOKEN` gesetzt ist und alle Referenzdateien vorhanden sind.
- Die Referenzpfade in `tts_benchmark_jobs.json` sind Platzhalter. Die drei WAV-Dateien müssen vor einem autorisierten Run unter `audio/voice_samples/references/` liegen und rechtmäßig nutzbar sein.
- Zehn isolierte Unit-Tests liefen in GitHub Actions Run #8 (Commit e35cfc9) erfolgreich durch: Dry-run, Manifest, Cache, Referenz-Audio-Hash, Fehlerisolation im Einmal- und Persistent-Modus, persistente Mehrfachjobs, RTF-Metriken, Lazy-Start bei vollständigem Cache und doppelte IDs. Zusätzlich wurden beide Python-Dateien kompiliert und die vollständige 20-Job-Matrix im Dry-run mit 20/20 geplanten Jobs validiert. Ein separater CI-Assert bestätigte 20 geplante Jobs, 0 Fehler und keinerlei erzeugte WAV-Dateien.


### Verifizierter CI-Nachweis

- GitHub Actions Workflow: `TTS action runner tests`
- Run #8: `50369406692`, Job `155392034097`
- Checkout-Commit: `e35cfc9937b7468156b98277fa2c2009a2d4afd3`
- Ergebnis: **10 Tests bestanden**. Matrix-Dry-run: **20/20 Jobs geplant**, 0 fehlgeschlagen; WAV-Erzeugung: **0 Dateien**.
- Der Lazy-Start- und Metrik-Ausbau ist damit ebenfalls durch CI abgedeckt. Der komplette Benchmark-Manifest-Dry-run und die Python-Syntaxprüfung waren ebenfalls erfolgreich.
