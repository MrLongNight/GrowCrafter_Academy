# Lane-Prompt (ChatGPT-Spezialisten) — `.agents/skills/` Workaround (`D-083`)

## 1. Empfohlen: ChatGPT Free via GitHub Connector + `.agents/skills/`

Die 3 Spezialisten-Skills liegen im offenen Standard direkt in diesem Repository unter `.agents/skills/` (`gca_<plattform>_<rolle>`):
- `.agents/skills/gca_cgpt_engine/SKILL.md`
- `.agents/skills/gca_cgpt_world/SKILL.md`
- `.agents/skills/gca_cgpt_content/SKILL.md`

### Einmalige Custom Instruction („Skill-Router“) in ChatGPT
In ChatGPT unter **Einstellungen → Personalisierung → Custom Instructions** einmalig eintragen:
```text
Wenn ich einen Befehl mit / oder $ starte (z. B. /gca_cgpt_engine, /gca_cgpt_world, /gca_cgpt_content) oder dich bitte, einen Skill auszuführen: Nutze den GitHub Connector, lies im Repository MrLongNight/GrowCrafter_Academy (Branch main) im Pfad .agents/skills/<skill-name>/SKILL.md die dortige Datei (sowie ggf. verlinkte Dateien im Ordner) vollständig ein und führe die darin definierten Anweisungen exakt aus.
```

### 1-Zeilen-Trigger für die wiederkehrenden Aufgaben
| Lane | Skill-Datei | 1-Zeilen-Trigger |
| --- | --- | --- |
| `ENGINE` | [`.agents/skills/gca_cgpt_engine/SKILL.md`](../../.agents/skills/gca_cgpt_engine/SKILL.md) | `/gca_cgpt_engine Führe genau einen ENGINE-Lauf auf main aus (Takt gemäß ops/pipeline_control.json).` |
| `WORLD` | [`.agents/skills/gca_cgpt_world/SKILL.md`](../../.agents/skills/gca_cgpt_world/SKILL.md) | `/gca_cgpt_world Führe genau einen WORLD-Lauf auf main aus (Takt gemäß ops/pipeline_control.json).` |
| `CONTENT` | [`.agents/skills/gca_cgpt_content/SKILL.md`](../../.agents/skills/gca_cgpt_content/SKILL.md) | `/gca_cgpt_content Führe genau einen CONTENT-Lauf auf main aus (Takt gemäß ops/pipeline_control.json).` |

> **3-Zustands-Steuerung (`ops/pipeline_control.json`):**
> - **`RUNNING`**: Normaler Lauf → danach **`+9 Minuten`** neu planen.
> - **`SLEEP` (Schlummer-Modus)**: Keine Arbeit, 0 Alerts → danach **`+<sleepMinutes> Minuten`** (Default **`+20 Min.`**, wählbar `15/20/30 Min.`) neu planen (wacht bei `START_ALL` automatisch wieder auf!).
> - **`PAUSED` (`STOP_ALL`)**: Hard-Stop → Aufgabe **nicht** neu planen.
>
> **Einschränkung:** Prompt-/Workflow-Skills laufen sofort; lokale Python-/Bash-Skripte führt ChatGPT Free nicht selbst aus. Für 3D-Charakter-Builds trägt `/gca_cgpt_world` stattdessen den Auftrag in `tools/character_factory/kaggle/dispatch_queue.json` ein — GitHub Actions startet `CHAR · Kaggle GPU Pipeline` dann vollautomatisch.

---

## 2. Optional (ChatGPT Plus): Custom GPTs (`@GCA-*`)
| Lane | Custom-GPT-Spezifikation | 1-Zeilen-Trigger |
| --- | --- | --- |
| `ENGINE` | [`gpts/GCA-Engine.md`](gpts/GCA-Engine.md) | `@GCA-Engine Führe genau einen ENGINE-Lauf auf main aus (Takt gemäß ops/pipeline_control.json).` |
| `WORLD` | [`gpts/GCA-World.md`](gpts/GCA-World.md) | `@GCA-World Führe genau einen WORLD-Lauf auf main aus (Takt gemäß ops/pipeline_control.json).` |
| `CONTENT` | [`gpts/GCA-Content.md`](gpts/GCA-Content.md) | `@GCA-Content Führe genau einen CONTENT-Lauf auf main aus (Takt gemäß ops/pipeline_control.json).` |

Vollständiges Playbook für Freebuff & Antigravity: [`WORKFLOW_PLAYBOOK.md`](WORKFLOW_PLAYBOOK.md).
