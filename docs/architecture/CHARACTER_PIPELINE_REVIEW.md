# Character-Pipeline (2D → 3D): Prüfung und Optimierung

Stand: 02.01.2027. Ergänzt `3D_MODELS_MASTER_PLAN.md`, `CHARACTER_PIPELINE_PARAMETER.md` und `CHARACTER_PIPELINE_ANIMATION_STIL.md`.
*Hinweis:* Die beiden bisherigen 3D-Modelle (`c01`, `c07`) wurden verworfen; es werden neue Vorlagenbilder genutzt.

## 1. Fehler, die falsche Ergebnisse liefern können (`P0` — zuerst)

### F1: Gesichtsprojektion rechnet in zwei Koordinatensystemen
Die Auto-Box wird auf `apose_cutout_rgba.png` ermittelt (neu gerahmt, 1024×1024) und dann nur skaliert auf das Originalbild angewendet. Beschnitt und Zentrierung gehen verloren. Zusätzlich hängt die Box an der Armspannweite (38–62 % der Breite) und passt maßlich nicht zur Zielfläche am Mesh (±0,095 m).

**Korrektur:** Aus dem Cutout ausschneiden und mit einem gemeinsamen Maßstab vom Mesh ins Bild rechnen:
```python
bx0, by0, bx1, by1 = alpha_bbox(cutout)           # Pixel
ppm = (by1 - by0) / (mesh_max_z - mesh_min_z)     # Pixel je Meter
cx = (bx0 + bx1) / 2
crop = (
    cx + face_x_min * ppm,
    by1 - (face_z_max - mesh_min_z) * ppm,
    cx + face_x_max * ppm,
    by1 - (face_z_min - mesh_min_z) * ppm,
)
```
Dafür zuerst die Gesichtsgrenzen am Mesh bestimmen, dann zuschneiden. Mit Unit-Test absichern.

### F2: Der Kernel kann ein altes Eingabebild verwenden
Nach `kaggle datasets version` wird sofort der Kernel gestartet; die Dataset-Verarbeitung läuft asynchron.

### F3: Ein alter Lauf kann als neues Ergebnis gelten
Direkt nach dem Push kann der Status noch `complete` vom Vorlauf zeigen. Ausgabedatei und Bericht tragen keine Auftragskennung.

**Korrektur für F2 und F3:**
- Vor dem Push: erwarteten Hash (`__EXPECTED_SHA__`) und Auftragskennung (`__REQUEST_ID__`) in `trellis2_infer.py` injizieren.
- Im Kernel: SHA-256 des Eingabebilds prüfen und bei Abweichung abbrechen; `request_id` in `infer_report.json` schreiben.
- Im Workflow: vor dem Push auf Dataset-Status `ready` warten und beim Abholen `request_id` vergleichen. Passt sie nicht, weiter pollen.

### F4: Gefährliche Rückfallwerte
- `find_input_image()` nimmt notfalls irgendein PNG → ersatzlos streichen.
- `cleanup_and_face` ohne Eingabebild projiziert das Testgesicht → `input_image` zur Pflicht machen.
- Alle Figuren werden auf `1,90 m` gezogen → `targetHeight` je Figur in die Queue aufnehmen und an beide Blender-Skripte übergeben (Vorschlag: Männer ~`1,80 m`, Frauen ~`1,68 m`, `C10` Katze ~`0,28 m` Schulterhöhe).
- `--yaw-deg` wird nicht übergeben → sauber aus der Queue durchreichen.

## 2. Rigging: größte Schwachstelle
- Schultern, Hüfte, Wirbel, Hals und Gewichtsgrenzen (`x > 0.235`) sind feste Maße einer Figur. Breite Jacken, kurze Beine oder große Köpfe verformen sich.
- Das Rigging ist noch nicht Teil des Workflows.

**Vorschlag:**
1. Gelenkpunkte per 2D-Pose-Erkennung (z. B. RTMPose, Lizenz prüfen) auf dem Cutout bestimmen, mit demselben Maßstab wie in F1 ins Mesh übertragen und Gewichtsgrenzen daraus ableiten.
2. Gewichte per Data Transfer von der UAL-Referenzfigur übertragen (bisherige Abstandsgewichtung als Rückfall).
3. Starre Teile (Taschen, Brillen) an genau einen Knochen binden.
4. Als eigenen Job `rig-and-validate` anhängen, mit Testbildern im Gehzyklus.

## 2a. Gesichtsqualität
Reihenfolge einhalten, nach jedem Schritt mit gleichem Bild und Seed vergleichen:
1. F1 beheben (ein Maßstab für Ausschnitt und Mesh).
2. Optionales Feld `faceImage` in der Queue (frontal, neutral, gleicher Stil, mind. 1024 px). Ausrichtung über Augen- und Mundpunkte statt Körperbox. Ohne Porträt Rückfall auf den Cutout-Ausschnitt.
3. Kopf-UV-Inseln vor dem Backen vergrößern (Startwert Faktor `2`), mit 1024 und 2048 px vergleichen.
4. Weicher Übergang: Projektion nur auf nach vorn zeigende Flächen, Rand zu Haaren/Ohren/Hals ausblenden, Hautton angleichen.
5. Dreiecke im Kopf beim Dezimieren im Rig-Skript schützen.
6. Kontrollbilder: Nahaufnahme frontal und 3/4 von beiden Seiten neben dem Porträt.

**Abnahme:** Augen, Nase und Mund sitzen bei zwei verschiedenen Figuren deckungsgleich auf der Geometrie, ohne sichtbare Kante.

## 3. Qualität & Kontingent (`P2`)
- Je Sitzung `3 Seeds` erzeugen und die beste Figur wählen.
- Eingabebild-Prüfung vor GPU-Start (Arme frei, Füße sichtbar, frontal, Mindestauflösung).
- Textur für Mobile auf `1024 px` testen statt `2048 px`.
- Mehrere Figuren je Kernel-Start verarbeiten (8,5 GB Gewichte nicht jedes Mal neu laden).
- `rembg`-Modell mit `actions/cache` (`~/.u2net`) zwischenspeichern.
- Versionen von `kaggle`, `rembg`, `onnxruntime`, `pillow`, `numpy` festpinnen.
- Eingebettete Python-Blöcke aus `.github/workflows/char-kaggle.yml` und `exec()` in `cleanup_and_compare.py` in testbare Python-Module auslagern.

## 4. Lizenz
TRELLIS.2 nutzt **DINOv3** für die Bildkodierung, das unter einer eigenen Meta-Lizenz steht. Bedingungen vor Release prüfen.
