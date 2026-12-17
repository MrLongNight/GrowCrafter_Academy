# Game Assets – Einheitliche Arbeits- & Ablagekonvention

`game_assets/` ist die **einzige Arbeits- und QA-Zone** für alle Grafik- und Audio-Assets von *GrowCrafter Academy*.
`game_assets/runtime/` ist der **einzige Flutter-Runtime-Ordner**. Es gibt keine parallelen `assets/`- oder `old_assets/`-Wurzeln mehr. Historische Dateien bleiben unter `game_assets/archive/old_assets/` erhalten.

---

## 1. Goldene Regel (Sofortige Kontrolle ohne Extra-Ordner)

Unbearbeitete Originale (`*_NEW`) und verarbeitete Ergebnisse (`*_QA`, `*_FAIL`, `*_OK`) liegen **immer gemeinsam im selben Ordner direkt untereinander**.

- Steht eine `*_NEW`-Datei allein ohne Geschwisterdatei → noch nicht verarbeitet.
- `*_NEW` bleibt unverändert liegen, bis das Ergebnis `_OK` ist (so ist jederzeit ein Re-Run ohne neuen Bild-Call möglich).
- Es gibt **keine** separaten `_raw/`, `source/`- oder `anim/`-Unterordner mehr.

---

## 2. Ordnerstruktur (5-Ebenen-Sandwich + Sprites + Audio)

```text
game_assets/
├── README.md                  # Diese Kurzreferenz\n├── runtime/                   # Einziger Flutter-Bundle-Ordner (data/, content/, manifest.json, scenes/, sprites/, audio/)\n├── archive/old_assets/        # Vollständig erhaltenes historisches Altmaterial
├── import_queue.json          # Download-Queue für ChatGPT / Game Asset Studio URLs
├── style_anchors/             # 2–3 verbindliche Stil-Referenzbilder
├── scenes/                    # Alle 11 Szenen + _shared (maximal 1 Unterebene!)
│   ├── <scene_id>/             # S01_growshop bis S11_entsorgung; IDs siehe `docs/assets/SCENE_REGISTRY.md`
│   │   │                      # plus _shared (szenenübergreifend)
│   │   ├── l0_behind/         # Layer 0: Außenwelt hinter Fenstern/Türen (Himmel, Straße, Autos)
│   │   ├── l1_base/           # Layer 1: Statische Clean Plate (16:9, ohne bewegliche Objekte)
│   │   ├── l2_dynamic/        # Layer 2: Wechsel-Overlays (Regale, Props), NPCs & Animationen
│   │   ├── l3_occlusion/      # Layer 3: Vordergrund-Blenden vor Layer 2 (Thekenfront, Rahmen)
│   │   ├── l4_fx_light/       # Layer 4: Licht-Glows, Tageszeit-Tints, Wetter-Overlays
├── sprites/                   # Szenenübergreifende Kerngruppen (flach pro Kategorie)
│   ├── pflanzen/              # Wachstum (00–11), Stecklinge (00–02), Zustände
│   ├── gefaesse/              # Leere & gefüllte Töpfe
│   ├── ernte/                 # Trocknung, Netze, Gläser
│   ├── equipment/             # Shop- & In-Game-Ansichten + Zustände/Rotorframes
│   ├── charaktere/            # Spieler-Teile, NPCs, Portraits
│   └── ui/                    # Spielspezifische UI-, Kurs-, Shop-Kategorie-Icons
└── audio/                     # Globales Audio (Details in docs/assets/AUDIO_SPEC.md)
    ├── sfx/                   # UI, Schritte, Türen, Gießen, Gärtnern, Comedy-One-Shots
    ├── equipment/             # Geräte-Loops und Geräte-One-Shots
    ├── scene-audio/           # Szenen-Ambience, Dateinamen mit Szenen-ID
    └── music/                 # Prozedurale Deep-House/Dub-Techno-Tracks (separat von SFX)
```

> Leere Unterordner müssen nur angelegt werden, wenn eine Szene den jeweiligen Layer nutzt.

### Audio-Ablage (verbindlich)

Game-Audio wird ausschließlich zentral unter game_assets/audio/ gepflegt: sfx/ für One-Shots, equipment/ für Geräteklänge, scene-audio/ für leise szenenspezifische Ambience und music/ für Hintergrundmusik. Szenenordner erhalten keine eigenen audio/-Unterordner. Die Szenenzuordnung erfolgt über Dateinamen und assets_meta.json (z. B. s03_wohnzimmer_roomtone_day_loop). Podcasts, Weedify und Lern-Audios sind separate Lerninhalte und gehören ausdrücklich nicht in diese Game-Audio-Struktur. Der Runtime-Spiegel liegt ausschließlich unter game_assets/runtime/audio/ und enthält nur freigegebene OGG-Dateien ohne Statussuffix.

---

## 3. Dateinamen & Suffix-Schema (`snake_case`, ASCII, Suffix in GROSSBUCHSTABEN)

### A. Eingang (Rohdatei → Verarbeitung über manuell gestartete Asset-Workflows)

- **Bild:** `<name>__<modus>__<groesse>_NEW.{png,jpg,jpeg,webp}`
  - `<modus>`: `full` | `fulltrans` | `crop` | `trans` | `gridCxR` (z. B. `grid4x2`, `grid3x3`, `grid4x4`) | `loopCxR` (z. B. `loop6x1`, `loop4x2`)
  - `<groesse>`: `raw` | `xs` | `s` | `m` | `l` | `xl`
- **Audio:** `<name>__<loop|oneshot>_NEW.<wav|mp3|ogg|m4a|flac>`

### B. Ausgang (von der GitHub Action direkt neben `_NEW` erzeugt)

- **Bild:** `<name>_<typ>[_f01..fNN]_<QA|FAIL|OK>.webp`
  - `<typ>` (Bildeigenschaft):
    - `full`      = Standard Fullscreen 16:9 (1920×1080, opak, ohne Transparenz)
    - `fulltrans` = Fullscreen 16:9 mit Transparenz (Clean Plate mit Fensterausschnitt, Vollbild-FX)
    - `crop`      = Bildausschnitt (Patch/Blende mit gespeichertem `(x, y)`-Offset relativ zu 1920×1080)
    - `trans`     = Transparenter Hintergrund (frei platzierbares Einzelobjekt oder Animations-Frame)
  - `_f01`, `_f02`, … = zweistellige Einzelbildnummer (nur bei Bildsequenzen für eindeutige Loop-Reihenfolge)
- **Audio:** `<name>_<loop|oneshot>_<STATUS>.ogg` (Vorbis, 44.1 kHz)

### C. Verbindliche Status-Suffixe (ersetzen alte Präfixe `NEW_`/`QA_`/`FAIL_`/`OK_` und `_final`)

| Suffix | Bedeutung |
| --- | --- |
| `_NEW` | Neu heruntergeladen / generiert, unbearbeitet |
| `_QA` | Durch GitHub Action verarbeitet & technisch vorgeprüft, wartet auf deine Sicht-/Hörprüfung |
| `_FAIL` | Automatisch oder manuell beanstandet → Nacharbeit erforderlich (Grund in `QA_REPORT.md`) |
| `_OK` | Von dir freigegeben → einzig gültiger Status für den Export nach `game_assets/runtime/` |

---

## 4. Praxisbeispiel (`game_assets/scenes/S01_growshop/l2_dynamic/`)

```text
cat_sleep__loop6x1__s_NEW.png         # Original-Sheet (6x1, Größe s)
cat_sleep_trans_f01_QA.webp            # Frame 1 (geslicet, bottom_center-normiert)
...
cat_sleep_trans_f06_QA.webp            # Frame 6
shelf_set_a__grid4x2__s_NEW.png       # Original-Sheet (8 Regalinhalte)
shelf_set_a_01_trans_OK.webp           # Von dir freigegeben
...
poster_02__trans__s_NEW.png           # ALLEIN -> sofort sichtbar: noch nicht verarbeitet!
```

---

## 5. Kurz-Ablauf (ChatGPT + GitHub Action)

1. **Drive-Transfer-Sync vor der Asset-Verarbeitung:** Der allgemeine Asset-Workflow lädt den öffentlichen Google-Drive-Hauptordner `1LCEfE12TT5wLepw6aqlqmcrJuBkD3yPb`. Der Einzelszenen-Workflow lädt ausschließlich den ausgewählten Szenenordner: `S01_growshop` über seine direkt konfigurierte Drive-Ordner-ID, andere Szenen über den gleichnamigen direkten Unterordner des Hauptordners. Zielauflösung beim allgemeinen Import erfolgt strikt in dieser Reihenfolge: `game_assets/transfer_mapping.json` bzw. Drive-`transfer_mapping.json` (`source_filename` → `repo_target_path`), danach Dateinamen mit `--` als Pfadtrenner, danach Inbox-Fallback für ungemappte Zufallsnamen. Die aktuell visuell geprüfte Transfercharge ist mit 55 `source_filename`-Einträgen in `game_assets/transfer_mapping.json` zugeordnet. Unzugeordnete Bilder bleiben unverändert unter `game_assets/_inbox_unmapped/`; dazu entstehen `UNMAPPED_REPORT.md` und `build/asset-qa/unmapped_contact_sheet.png` mit Originaldateinamen. Begleitende `.json`-/`.md`-Dateien werden zeitgestempelt in `game_assets/_transfer_logs/` archiviert. Ohne Credentials nutzt der Sync anonym den öffentlichen Betrachterzugriff via `gdown`.
2. Neue Bild-Sheets können zusätzlich direkt in die Zielordner gepusht werden. `game_assets/import_queue.json` bleibt optionaler Fallback für unterstützte Download-URLs.
3. Der Einzelszenen-Workflow `.github/workflows/assets-process-one-scene.yml` nutzt standardmäßig die optimierte zweistufige Magenta-Freistellung (`two-pass` / `two_pass_v1`, umschaltbar auf `legacy`) inklusive inhaltsbewusster Raster-Gutter-Erkennung, Alpha-Diagnose-Bögen und Inkremental-Ledger; `.github/workflows/assets-process-chroma.yml` steht weiterhin als dedizierter Zwei-Pass-Workflow zur Verfügung, und `.github/workflows/assets-process-batch.yml` deckt Batch-Läufe ab. Alle Asset-Workflows starten ausschließlich per `workflow_dispatch`. QA-Freigabe (`_OK`) und Runtime-Promotion bleiben manuell.
3. Bei `*_FAIL` bessert ChatGPT max. 1× nach.
4. Du prüfst am Ende eines Batches nur die fertigen `*_QA`-Dateien (oder Kontaktbögen) und gibst sie ausdrücklich frei.
5. Die Freigabe erfolgt über den Approval-Workflow; erst nach erfolgreicher Prüfung werden Dateien als `_OK` markiert.
6. `tool/assets/sync_ok_to_runtime.py` übernimmt ausschließlich freigegebene `*_OK`-Dateien in den Flutter-Ordner `game_assets/runtime/` und aktualisiert `game_assets/runtime/manifest.json`.


## 6. Separater Charakter-Import

Der manuelle Workflow `.github/workflows/assets-process-one-scene.yml` bietet die Auswahl `asset_source`:
- `scene`: lädt ausschließlich die ausgewählte Szene aus dem bisherigen Szenen-Drive-Ordner und führt den bestehenden Szenenprozess aus.
- `characters`: lädt ausschließlich den separaten Drive-Ordner `Assets_Character` (Ordner-ID `1iUgH2i9TgAEozKHTK5uWMHa5-fWDTb7E`). Die zehn kanonischen Ordner `C01_character-male` bis `C05_character-male` und `C01_character-female` bis `C05_character-female` werden einzeln aus dem Charakter-Drive-Ordner `1iUgH2i9TgAEozKHTK5uWMHa5-fWDTb7E` geladen. Das Charaktermanifest ordnet die Sheets zu; die gemeinsame Bildpipeline teilt die Rasterzellen, entfernt den Magenta-Hintergrund mit Two-Pass-Keying und exportiert transparente WebP-Frames nach `game_assets/sprites/characters/<character-folder>/`. Die Original-Sheets bleiben als `*_NEW` erhalten. Kontaktbogen und Keying-Diagnosen werden als Workflow-Artefakt bereitgestellt. Der Lauf schlägt fehl, wenn Zuordnung, Frame-Anzahl, Transparenz, WebP-Ausgabe oder QA nicht stimmen.
- Die Nutzerfreigabe wird als JSON-Anforderung unter `game_assets/approval_requests/characters/<character-id>.json` dokumentiert. Der Workflow `.github/workflows/assets-approve-character.yml` benennt alle QA-Frames des ausgewählten Charakters in `_OK` um, schreibt `assets_meta.json`, synchronisiert sie nach `game_assets/runtime/sprites/characters/<character-id>/` und aktualisiert das Runtime-Manifest. Die Freigabe wird nur als abgeschlossen gewertet, wenn die Action erfolgreich ist und alle erwarteten Einträge im Runtime-Manifest `status: approved` sowie `approval: approved` besitzen.
- Ein Charakter-Dry-Run lädt und validiert die Charakterquelle, schreibt aber keine Dateien ins Asset-Verzeichnis und committet nichts. Unterschiedliche vorhandene Dateien werden nicht überschrieben; identische Dateien bleiben unverändert.
