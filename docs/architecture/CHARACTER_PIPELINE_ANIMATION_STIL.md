# Character-Pipeline: Vorlagen, Vierbeiner, Rigging, Animation, Comic-Stil

Stand: 02.01.2027. Ergänzt `CHARACTER_PIPELINE_REVIEW.md` und `CHARACTER_PIPELINE_PARAMETER.md`.

## 1. Vorlagenbilder (`C01–C10`)

| Figur | Risiko | Maßnahme |
| --- | --- | --- |
| alle | Bodenschatten | im Cutout prüfen und entfernen |
| `C01` | Kopfhörer (verformen sich) | neu ohne Kopfhörer; 3D-Figur neu bauen |
| `C02`, `C06` | Werkzeugtaschen | starr an Hüfte binden |
| `C05` | Schrift auf Shirt (unleserlich / markenähnlich) | neu mit schlichtem Motiv |
| `C07` | lose Haarsträhnen | gehen vermutlich verloren, akzeptieren |
| `C09` | hängende Beingurte (verzerren beim Gehen) | neu ohne Gurte |
| `C10` | reine Frontansicht, Körperlänge unsichtbar | neu als 3/4-Seitenansicht generieren |

## 2. `C10`: eigener Vierbeiner-Zweig (`bodyType: "quadruped"`)
- Queue-Feld `bodyType: "quadruped"`; der Humanoid-Rig bricht bei diesem Wert ab.
- Neues Vorlagenbild: Dreiviertel-Seitenansicht, alle vier Beine und Schwanz frei.
- Eigenes Skelett (~`25` Knochen): Wirbel, Hals, Kopf, Ohren, je Bein 3–4, Schwanz 5–6.
- Clips: Ruhe mit Atmung, Schwanzschwingen, Ohrzucken, Sitzen, Liegen/Schlafen, Gehen (hinten links, vorn links, hinten rechts, vorn rechts), Strecken, Putzen.
- Quelle: zuerst freie CC0-Tieranimationen suchen und Lizenz prüfen; sonst per Skript keyframen.
- Zielgröße: Schulterhöhe ca. `0,28 m`.

## 3. Rigging
1. Gelenke messen statt fester Maße (2D-Pose-Erkennung auf dem Cutout).
2. Gewichte übertragen: UAL-Referenzfigur an Gelenke anpassen, Data Transfer auf die Figur; Abstandsgewichtung als Rückfall.
3. Starre Teile (Taschen, Brillen) an genau einen Knochen binden.
4. Körpergröße je Figur als `targetHeight` (Vorschlag: Männer ~`1,80 m`, Frauen ~`1,68 m`).

## 4. Flüssige, natürliche Animationen
- **Retargeting-Bug:** Quaternionen ohne `make_compatible` zum Vorgängerbild können Vorzeichensprünge/Zuckungen erzeugen → beheben.
- Arme mit Schwung und Verdrehung übertragen.
- Füße beim Bodenkontakt per IK fixieren, dann backen.
- Gehen auf der Stelle (`in-place`); Wiedergabetempo an die Laufgeschwindigkeit im Spiel koppeln.
- Im Spiel zwischen Clips `0,2–0,3 s` überblenden.
- Lebendigkeit: `2–3` Ruhevarianten, je Figur versetzter Start und leicht anderes Tempo, Blinzeln per Texturwechsel.
- Haare/Kapuzen mit Federbewegung erst später und nur nach Messung.
- **Abnahme als Video** (Gehen, Ruhe, Übergänge) auf dem Gerät, nicht nur als Standbilder.

## 5. 2D-Comic-Stil in 3D (Reihenfolge nach Wirkung)
1. **Frontprojektion für die ganze Figur** (nicht nur Gesicht): gleiche Koordinatenrechnung wie F1, Überblendung nach Flächenwinkel, Rücken farblich angleichen, Arme/verdeckte Stellen auf Doppelprojektion prüfen.
2. **Textur glätten:** Farbflächen beruhigen und auf Figurenpalette begrenzen.
3. **Comic-Shader (`.fmat`, wie `plant_comic.fmat`):** ohne Glanz, eine weiche Schattenstufe mit warmer Tönung, Licht von oben links (schwach halten, da Textur bereits Schatten enthält).
4. **Kontur:** nach außen versetzte Hülle, nur Rückseiten, Farbe `#3B2A20`, aus vereinfachtem Mesh. Vorab prüfen, ob `flutter_scene` Backface-Culling erlaubt; Dreiecke und FPS mit 3 Figuren messen.
5. **Kontaktschatten** als weiche Fläche.

**Tor:** Vergleichsblatt Vorlage neben Gerätebild für `C02` und `C07`.
