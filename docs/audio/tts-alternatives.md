# Kostenlose TTS-Alternativen – Recherche

Stand: 12.12.2026

## Ziel

Gesucht ist eine kostenlose bzw. lokal ohne laufende API-Gebühren nutzbare deutsche TTS-Lösung für natürlich klingende Stimmen mit deutlich steuerbarer Sprechweise und Emotionen. Die Lösung soll später reproduzierbare Sprachdateien für GrowCrafter erzeugen können.

## Ergebnis in Kürze

**Erster Kandidat für einen Hörtest: Qwen3-TTS 1.7B (VoiceDesign und CustomVoice).**

Qwen3-TTS unterstützt Deutsch und erlaubt bei den 1.7B-Modellen die Steuerung über natürlichsprachliche Anweisungen. Das betrifft ausdrücklich Timbre, Emotion und Prosodie. Es gibt ein offizielles Hugging-Face-Demo, das ohne lokale Installation ausprobiert werden kann; dort sind Warteschlangen und Nutzungsgrenzen möglich. Für regelmäßige Generierung kann das Modell lokal betrieben werden, dann entstehen keine API-Gebühren, aber Hardware- und Laufzeitkosten.

Offizielle Quellen:
- Projekt und technische Dokumentation: https://github.com/QwenLM/Qwen3-TTS
- Offizielles Demo: https://huggingface.co/spaces/Qwen/Qwen3-TTS
- Modellfamilie: https://huggingface.co/Qwen

## Kandidatenvergleich

| Kandidat | Deutsch | Ausdruck / Steuerung | Kosten / Lizenz | Einschätzung |
|---|---|---|---|---|
| **Qwen3-TTS 1.7B VoiceDesign** | Ja | Natürlichsprachliche Voice-Design-Anweisungen; Emotion, Tonfall und Prosodie | Apache 2.0; lokal ohne API-Gebühr; offizielles HF-Demo mit Queue/Limit | **Priorität 1** – passt am besten zum Bedarf nach gezielter emotionaler Gestaltung und eigenen Stimmen |
| **Qwen3-TTS 1.7B CustomVoice** | Ja | Anweisungen zur Sprechweise mit vorgegebenen Sprecherprofilen | Apache 2.0; lokal kostenlos | **Priorität 1** – parallel zu VoiceDesign testen |
| **Qwen3-TTS 1.7B Base** | Ja | Klonen einer Stimme aus kurzem Referenzaudio; eher für eine definierte eigene Stimme | Apache 2.0; lokal kostenlos | Priorität 2 – nur mit rechtmäßig nutzbarer Referenzstimme |
| **MOSS-TTS-v1.5** | Ja, 31 Sprachen | Mehrsprachige Synthese, Zero-shot Voice Cloning, Langform; auf ausdrucksstarke Sprache ausgelegt | Apache 2.0; lokale Hardware nötig | Priorität 2 – interessanter Qualitätsvergleich, aber deutlich größerer Modell-/Hardwarebedarf |
| **Piper (OHF-Voice)** | Ja, mehrere deutsche Stimmen | Vor allem stabile Standardstimme; keine vergleichbare natürliche Emotionsanweisung | Engine GPL-3.0-or-later; Lizenz jeder Stimme einzeln prüfen | Fallback für einfache, schnelle Offline-Ansagen, nicht erste Wahl für emotionale Moderation |

### Qwen3-TTS – warum zuerst testen?

Die offizielle Modellübersicht nennt zehn unterstützte Sprachen einschließlich Deutsch. Die 1.7B-Varianten umfassen:
- **VoiceDesign:** Stimme anhand einer Textbeschreibung entwerfen.
- **CustomVoice:** vorgegebene Sprecherprofile mit natürlichsprachlichen Stil-Anweisungen steuern.
- **Base:** Voice Cloning mit kurzem Referenzaudio.

Die Projektbeschreibung nennt explizit adaptive Steuerung von Tonfall, Sprechtempo und emotionalem Ausdruck. Das ist eine deutlich passendere technische Grundlage als ein System, das lediglich einzelne Emotions-Tags anbietet.

Wichtig: Die Dokumentation ist kein Qualitätsbeweis. Erst ein kontrollierter Hörtest mit identischen deutschen Texten kann zeigen, ob Ärger, Überraschung, Freude, Trauer, Nervosität und ruhige Moderation tatsächlich hörbar voneinander abweichen.

### MOSS-TTS-v1.5 – zweiter Qualitätskandidat

MOSS-TTS-v1.5 unterstützt laut Modellkarte 31 Sprachen einschließlich Deutsch, Zero-shot Voice Cloning und Langform-Synthese. Die Familie ist auf ausdrucksstarke Sprachgenerierung ausgerichtet. Die große v1.5-Variante ist jedoch ein schwereres Modell; deshalb zunächst nur als Vergleichskandidat einplanen, nicht als sofortigen Standard für CPU-only GitHub Actions.

Offizielle Quellen:
- https://github.com/OpenMOSS/MOSS-TTS
- https://huggingface.co/OpenMOSS-Team/MOSS-TTS-v1.5

### Piper – nur als nüchterne Offline-Alternative

Piper ist schnell und lokal nutzbar und besitzt zahlreiche deutsche Stimmen. Es ist geeignet, um neutrale Systemansagen ohne Cloud-Abhängigkeit zu erzeugen. Die deutsche Stimmenauswahl enthält aber nur wenige als ausdrucksstark gekennzeichnete Modelle. Außerdem gelten für die Engine und die einzelnen Stimmen unterschiedliche Lizenzbedingungen. Daher kein Ersatz für den geforderten emotionalen Moderationsumfang.

Quellen:
- https://github.com/OHF-Voice/piper1-gpl
- https://piperhub.org/de/voices/language/de/

## Lizenz- und Kostenhinweise

- **Kostenloser Modellbetrieb ist nicht dasselbe wie kostenloses Hosting.** Lokal fallen keine Gebühren pro generiertem Zeichen an; Hardware, Strom und Laufzeit bleiben relevant.
- Das offizielle Hugging-Face-Demo ist ein schneller Ersttest, kann aber durch Queue, Rate-Limits oder Änderungen des Demo-Betriebs eingeschränkt sein.
- Qwen3-TTS und MOSS-TTS führen Apache-2.0 als Lizenz. Vor Veröffentlichung trotzdem die konkrete Modellkarte und alle Drittanbieter-Abhängigkeiten prüfen.
- Beim Voice Cloning nur eigene Stimmen oder Aufnahmen mit ausdrücklicher Zustimmung der betroffenen Person verwenden.
- Keine Modellgewichte in das Git-Repository committen. Modelle zur Laufzeit bzw. in einen lokalen Cache laden; nur freigegebene Hörproben und Metadaten in den Assets ablegen.

## Vorgeschlagener nächster Test

1. Qwen3-TTS 1.7B VoiceDesign über das offizielle Demo mit kurzen deutschen Texten testen.
2. Für alle Emotionen exakt denselben Text verwenden, damit nur die Sprech-Anweisung variiert.
3. Pro Emotion mindestens zwei deutlich unterschiedliche Anweisungen testen, zum Beispiel glaubhaft wütend/konfrontativ und freudig/überschwänglich statt nur das Wort „angry“.
4. Eine neutrale Referenz, eine weiblich gelesene und eine männlich gelesene Stimme getrennt vergleichen.
5. Hörprüfung auf Natürlichkeit, emotionale Eindeutigkeit, deutsche Aussprache, Artefakte und Konsistenz.
6. Erst nach positivem Hörtest eine lokale Generierungs-Pipeline und reproduzierbare Audio-Assets aufbauen.

**Abnahmekriterium:** Eine Emotion gilt nur dann als gelungen, wenn sie ohne Kenntnis des Dateinamens beim Hören eindeutig erkennbar ist. Bloß leicht veränderte, weiterhin gelangweilt klingende Varianten gelten als durchgefallen.
