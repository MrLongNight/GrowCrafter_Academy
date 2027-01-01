# Lane-Prompt (ChatGPT-Spezialisten) — Custom GPTs (`D-080`)

Die 3 Spezialisten-Lanes nutzen eigene **Custom GPTs** (einmalig anlegen, dann in den 9-Min.-Aufgaben nur noch den 1-Zeilen-Trigger aufrufen):

| Lane | Custom-GPT-Spezifikation | 1-Zeilen-Trigger in der ChatGPT-Aufgabe |
| --- | --- | --- |
| `ENGINE` | [`gpts/GCA-Engine.md`](gpts/GCA-Engine.md) | `@GCA-Engine Führe genau einen ENGINE-Lauf auf main aus und plane die Aufgabe +9 Min. neu.` |
| `WORLD` | [`gpts/GCA-World.md`](gpts/GCA-World.md) | `@GCA-World Führe genau einen WORLD-Lauf auf main aus und plane die Aufgabe +9 Min. neu.` |
| `CONTENT` | [`gpts/GCA-Content.md`](gpts/GCA-Content.md) | `@GCA-Content Führe genau einen CONTENT-Lauf auf main aus und plane die Aufgabe +9 Min. neu.` |

> **Hinweis:** ChatGPT erwähnt Custom GPTs per `@Name` (nicht `/Name`). Vollständiges Playbook für Freebuff & Antigravity: [`WORKFLOW_PLAYBOOK.md`](WORKFLOW_PLAYBOOK.md).
