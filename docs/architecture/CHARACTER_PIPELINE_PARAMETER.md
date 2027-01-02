# Character-Pipeline: Parameterprüfung

Stand: 02.01.2027. Ergänzt `CHARACTER_PIPELINE_REVIEW.md`. Referenz: offizielle `pipeline.json` von `TRELLIS.2-4B` und `app.py`.
**Regel:** Parameter zuerst als Schalter einbauen (Standard = heutiger Stand), dann A/B-Läufe mit gleichem Bild und Seed durchführen. Standardwerte erst nach CEO-Sichtabnahme ändern.

## 1. Image-to-3D (`trellis2_infer.py`)

| Stufe | Parameter | Aktuell | Offiziell |
| --- | --- | --- | --- |
| Struktur | steps / cfg / rescale | 16 / 7,5 / 0,7 | 12 / 7,5 / 0,7 |
| Struktur | Zeitverschiebung (shift) | 5 | 5 |
| Struktur | Guidance-Ende (`start_percent`) | 0,667 | entspricht **0,769** |
| Form | steps / cfg / rescale | 16 / 7,5 / 0,5 | 12 / 7,5 / 0,5 |
| Form | Zeitverschiebung (shift) | kein Knoten | **3** |
| Form | Guidance-Ende (`start_percent`) | 0,769 | entspricht **0,667** |
| Textur | steps / cfg | 16 / 1,0 | 12 / 1,0 |
| Textur | Zeitverschiebung (shift) | kein Knoten | **3** |

*Wichtigster Befund:* `t = 0,6` entspricht bei `shift=5` dem Wert `0,769` und bei `shift=3` dem Wert `0,667` — im Skript stehen die beiden Werte vertauscht.

**A/B-Test (gleiches Bild, gleicher Seed):**
- **A:** heutiger Stand.
- **B:** `ModelSamplingSD3(shift=3)` für Form und Textur, `0,769` für Struktur, `0,667` für Form.
- Erst danach `12` gegen `16` Schritte vergleichen.

Weitere Parameter:
- **Scheduler:** `normal` / Upsample `simple` → einheitlich mit B testen.
- **Seeds:** Struktur `42+14`, Form `42`, Textur `43` → 3 Seed-Sätze testen.
- **UV Padding:** `1` → `4` testen (Nähte bei Verkleinerung).
- **Crease Angle:** `180` → `60–80` testen, wenn Kleidungskanten zu weich wirken.
- **Remesh / Decimate / Textur:** `768 / 150.000 / 2048` beibehalten.

## 2. Bereinigung (`cleanup_and_compare.py`)
- Ziel `15.000` Dreiecke ist passend.
- Weld `0,8 mm` und Bake-Abstand `15 mm` beibehalten (bei Durchschlägen zwischen Jacke und Körper Abstand senken).
- Textur für Mobile mit `1024 px` vergleichen.

## 3. Rigging (`rig_image_to_3d_glb.py`)
- Skelett: `22` Knochen (ohne Finger) beibehalten; Einflüsse je Vertex: `4`.
- Glättung: `8` Durchläufe, Faktor `0,45` (`4` testen, falls Gelenke einfallen).
- Abstandsgewichtung: Potenz `4,5–6` (`3,5` bei harten Knicken testen).
- Körpermaße & Masken: aus der Figur messen (siehe Review).
- Zielhöhe: `targetHeight` je Figur exakt setzen (statt `1,90 m`).
- `--target-tris`: mit der Bereinigung auf einen einheitlichen Wert legen.

## 4. Animation
- **Clips:** nur im Spiel tatsächlich genutzte Clips exportieren (nicht alle 21).
- **`--sample-step`:** Dateigröße mit `1` und `2` vergleichen; `export_optimize_animation_size` testen.
- **Schnelle Clips** (Sprint, Sprung, Rolle, Tanz): Schrittweite `1`; Ruhe- und Sitzclips: `2`.
- **Arme:** Verdrehung (Twist) mit übertragen, dann `Interact` und `PickUp_Table` prüfen.
- **Füße:** Rutschen in `Walk_Loop` messen, Bodenkontakt per IK fixieren und backen.
- **Kontrollbilder:** Vorderansicht und Hand-Nahaufnahme ergänzen.
