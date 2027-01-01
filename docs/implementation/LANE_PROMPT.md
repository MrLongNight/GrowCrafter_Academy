# Lane-Prompt (ChatGPT-Spezialisten) — `.agents/skills/` Workaround (`D-080`)

## 1. Empfohlen: ChatGPT Free via GitHub Connector + `.agents/skills/`

Die 3 Spezialisten-Skills liegen im offenen Standard direkt in diesem Repository unter `.agents/skills/`:
- `.agents/skills/gca-engine/SKILL.md`
- `.agents/skills/gca-world/SKILL.md`
- `.agents/skills/gca-content/SKILL.md`

### Einmalige Custom Instruction („Skill-Router“) in ChatGPT
In ChatGPT unter **Einstellungen → Personalisierung → Custom Instructions** einmalig eintragen:
```text
Wenn ich einen Befehl mit / oder $ starte (z. B. /gca-engine, /gca-world, /gca-content) oder dich bitte, einen Skill auszuführen: Nutze den GitHub Connector, lies im Repository MrLongNight/GrowCrafter_Academy (Branch main) im Pfad .agents/skills/<skill-name>/SKILL.md die dortige Datei (sowie ggf. verlinkte Dateien im Ordner) vollständig ein und führe die darin definierten Anweisungen exakt aus.
```

### 1-Zeilen-Trigger für die wiederkehrenden 9-Min.-Aufgaben
| Lane | Skill-Datei | 1-Zeilen-Trigger |
| --- | --- | --- |
| `ENGINE` | [`.agents/skills/gca-engine/SKILL.md`](../../.agents/skills/gca-engine/SKILL.md) | `/gca-engine Führe genau einen ENGINE-Lauf auf main aus und plane die Aufgabe +9 Min. neu.` |
| `WORLD` | [`.agents/skills/gca-world/SKILL.md`](../../.agents/skills/gca-world/SKILL.md) | `/gca-world Führe genau einen WORLD-Lauf auf main aus und plane die Aufgabe +9 Min. neu.` |
| `CONTENT` | [`.agents/skills/gca-content/SKILL.md`](../../.agents/skills/gca-content/SKILL.md) | `/gca-content Führe genau einen CONTENT-Lauf auf main aus und plane die Aufgabe +9 Min. neu.` |

> **Einschränkung:** Prompt-/Workflow-Skills laufen sofort; lokale Python-/Bash-Skripte führt ChatGPT Free nicht selbst aus. Für 3D-Charakter-Builds trägt `/gca-world` stattdessen den Auftrag in `tools/character_factory/kaggle/dispatch_queue.json` ein — GitHub Actions startet `CHAR · Kaggle GPU Pipeline` dann vollautomatisch.

---

## 2. Optional (ChatGPT Plus): Custom GPTs (`@GCA-*`)
| Lane | Custom-GPT-Spezifikation | 1-Zeilen-Trigger |
| --- | --- | --- |
| `ENGINE` | [`gpts/GCA-Engine.md`](gpts/GCA-Engine.md) | `@GCA-Engine Führe genau einen ENGINE-Lauf auf main aus und plane die Aufgabe +9 Min. neu.` |
| `WORLD` | [`gpts/GCA-World.md`](gpts/GCA-World.md) | `@GCA-World Führe genau einen WORLD-Lauf auf main aus und plane die Aufgabe +9 Min. neu.` |
| `CONTENT` | [`gpts/GCA-Content.md`](gpts/GCA-Content.md) | `@GCA-Content Führe genau einen CONTENT-Lauf auf main aus und plane die Aufgabe +9 Min. neu.` |

Vollständiges Playbook für Freebuff & Antigravity: [`WORKFLOW_PLAYBOOK.md`](WORKFLOW_PLAYBOOK.md).
