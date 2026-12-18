# C01_character-male – Asset-Summary (`GrowCrafter Academy`, 16:9)

- **Charakter-ID:** `C01_character-male`
- **Bezeichnung:** Spieler-Charakter (Männlich) – Modulares 2D-Cutout-Rig
- **Repository-Basisverzeichnis:** `game_assets/sprites/characters/C01_character-male/`
- **Referenz-Canvas:** `1920×1080` (16:9) · **Ziel-Standhöhe:** `480 px` (~44 % Bildhöhe)
- **Repo-Masterformat / Runtimeformat:** `.webp` (verlustfreies Master) → `.webp` (freigestellte Runtime-Assets)
- **Asset-Umfang:** **7 Sprite-Sheets** (**81 Einzel-Zellen** gesamt: Körper, 4 Köpfe, 20 Handposen, 48 Gesichtsteile über 3 Perspektiven)

---

## Vollständige Asset-Übersicht (7 / 7 Sheets)

| Nr. | Asset-ID (`id`) | Perspektive (`view`) | Zielpfad (`repo_path`) | Layout / Größe | Skalierungsmodus | Beschreibung |
|---:|---|---|---|---|---|---|
| `01` | `body` | `three_quarter_and_back` | `game_assets/sprites/characters/C01_character-male/C01_character-male_body__grid3x3__raw_NEW.webp` | `grid3x3` (raw, 9 Zellen) | `uniform_sheet_scale` | Körper-Baukasten mit Joint Caps: R1 `torso_3q`, `pelvis_3q`, `torso_back`; R2 `upper_arm`, `forearm` (ohne Hand), `thigh`; R3 `shin` (ohne Schuh), `shoe_3q`, `pelvis_back`. |
| `02` | `head_hands` | `multi_view_and_3q_hands` | `game_assets/sprites/characters/C01_character-male/C01_character-male_head_hands__grid4x2__raw_NEW.webp` | `grid4x2` (raw, 8 Zellen) | `uniform_sheet_scale` | R1 vier Köpfe (`head_3q_blank`, `head_front_blank`, `head_side_blank` 100 % blanko + `head_back`); R2 vier Basis-Hände (`hand_relaxed`, `hand_grip`, `hand_point`, `hand_open`). |
| `03` | `face_parts_3q` | `three_quarter` | `game_assets/sprites/characters/C01_character-male/C01_character-male_face_parts_3q__grid4x4__xs_NEW.webp` | `grid4x4` (xs, 16 Zellen) | `relative_to_head_width` | 8 Augen+Brauen-Paare (R1–R2) und 8 isolierte Münder inkl. Lip-Sync-Phoneme (R3–R4) in 3/4-Ansicht nach rechts für `head_3q_blank`. |
| `04` | `face_parts_front` | `front_portrait` | `game_assets/sprites/characters/C01_character-male/C01_character-male_face_parts_front__grid4x4__xs_NEW.webp` | `grid4x4` (xs, 16 Zellen) | `relative_to_head_width` | 8 Augen+Brauen-Paare (R1–R2) und 8 isolierte Münder (R3–R4) in gerader Frontalansicht für `head_front_blank`. |
| `05` | `face_parts_side` | `side_profile` | `game_assets/sprites/characters/C01_character-male/C01_character-male_face_parts_side__grid4x4__xs_NEW.webp` | `grid4x4` (xs, 16 Zellen) | `relative_to_head_width` | 8 Profil-Augen+Brauen (R1–R2) und 8 Profil-Münder (R3–R4) im reinen Seitenprofil nach rechts für `head_side_blank`. |
| `06` | `hands_extra` | `three_quarter` | `game_assets/sprites/characters/C01_character-male/C01_character-male_hands_extra__grid4x2__raw_NEW.webp` | `grid4x2` (raw, 8 Zellen) | `uniform_sheet_scale` | 8 zusätzliche Handposen: R1 Faust, Daumen hoch, Pinzettengriff, offene Traghand; R2 seitliche Haltehand, Peace-Geste, Nachdenk-Hand, Handrücken-Ansicht. |
| `07` | `hands_device` | `three_quarter` | `game_assets/sprites/characters/C01_character-male/C01_character-male_hands_device__grid4x2__raw_NEW.webp` | `grid4x2` (raw, 8 Zellen) | `uniform_sheet_scale` | 8 Smartphone-/Tablet-Handposen: R1 Haltegriff vorn, Randgriff, Haltegriff Rückseite, Daumen-Tippen; R2 seitliches Tippen, Wischen, Pinch-to-Zoom, Zwei-Finger-Scrollen. |

---

## Integrationshinweise & Pipeline-Regeln

- **Anti-Skalierungs-Regel (`uniform_sheet_scale`):** Bei den Sheets `01` (`body`), `02` (`head_hands`), `06` (`hands_extra`) und `07` (`hands_device`) dürfen ausgeschnittene Zellen **nicht** einzeln auf eine feste Zielbox hochskaliert werden. Alle Teile teilen sich denselben globalen Skalierungsfaktor (stehende Figur = `480 px` bei `1920×1080`).
- **Perspektiv-Wechsel (`view_modes`):** Alle drei Gesichts-Sheets (`face_parts_3q`, `face_parts_front`, `face_parts_side`) verwenden exakt dieselben 16 logischen Zell-Keys (`eyes_neutral`, `eyes_blink`, …, `mouth_shock_o`). Beim Wechsel zwischen `three_quarter`, `front_portrait` und `side_profile` muss im Code lediglich das aktive Face-Sheet umgeschaltet werden.
- **Symmetrie & Tint:** Alle Master-Teile blicken nach rechts; für Blickrichtung links wird ausschließlich `root.scale.x = -1` gespiegelt. Hintere Gliedmaßen (`leg_back_*`, `arm_back_*`) nutzen dieselben Sprites mit Abdunklungs-Tint `#CFCFCF`.
- **Keying:** Alle 7 Sheets liegen auf reinem Magenta (`#FF00FF`) und werden über die Asset-Pipeline (`process_game_assets.py`) freigestellt und als `.webp` exportiert.

## WebP-Masterkopien (2026-12-18)

Alle sieben Master-Sheets liegen ausschließlich als verlustfreie WebP-Dateien im Repository. Die WebP-Dateien wurden vor Entfernung der JPG-Konvertierungsvorlagen pixelgenau geprüft (identische Abmessungen und RGB-Pixel). Die JPG-Dateien wurden anschließend gelöscht; freigegebene `*_OK.webp`-Runtime-Dateien bleiben getrennt und unverändert.
