# C01_character-male – Vollständige Charakter-Rig-Dokumentation & Import-Summary (`GrowCrafter Academy`)

- **Charakter-ID:** `C01_character-male`
- **Projekt:** `GrowCrafter Academy` (Flutter / Flame, 1920×1080 Referenz-Canvas)
- **Schema-Version:** `3.0.0` (vollständig harmonisiertes PNG-Importpaket)
- **Stehende Zielhöhe im Spiel:** `480 px` (kalibriert gegen Turnaround `1000013163.jpg`)
- **Paketumfang:**
  - **81** einzelne transparente PNG-Assets (`sprites/<sheet_id>/<asset_id>.png`, 0 % Rest-Magenta, +4 px Anti-Bleed-Padding)
  - **7** neu aufgebaute transparente RGBA-PNG-Sheets (`sheets/*.png`, exakt `2720×1530`, 100 % `bbox_2720x1530`-kompatibel)
  - **17** definierte Skelett-Bones/Gelenke + **2** Item-Sockets (`grip_socket`, `offhand_socket`)
  - **4** Perspektiven (`three_quarter`, `front_portrait`, `side_profile`, `back`)
  - **20** Handvarianten + **48** Gesichtselemente (je 16 pro Gesichtsperspektive)
  - **14** kalibrierte Animationen + **6** Mood-Presets + **6** Lip-Sync-Phoneme + Auto-Blinzeln
  - **9** Qualitätskontroll-Ansichten (`qa_previews/`) + **1** Flutter/Flame-Referenzkomponente (`flutter/character_rig_component.dart`)

---

## 1. Paketstruktur

```text
C01_character-male_import_package/
├── C01_character-male_manifest.json          # Vollstaendiges Import-Manifest (7 Sheets + 81 PNG-Assets + Widersprueche)
├── C01_character-male_rig_calibrated.json    # Verbindliches kalibriertes Rig-JSON (v3.0.0, alle Zahlenwerte unveraendert)
├── C01_character-male_summary.md             # Diese vollstaendige technische Dokumentation
├── flutter/character_rig_component.dart      # Fertige Flutter/Flame-Komponente (FK + flaches Z-Pass + Ground-Clamping)
├── sheets/                                   # 7 transparente 2720x1530 RGBA-PNG-Sheets
├── sprites/                                  # 81 einzelne transparente PNG-Assets in 7 Gruppenordnern
└── qa_previews/                              # 9 generierte Qualitaetskontroll-Ansichten (QA 00 - QA 08)
```

---

## 2. Verbindliche Skelett-, Gelenk-, Pivot- & Z-Reihenfolge-Dokumentation

**Pelvis ist der Root-Bone** (`parent = null`, `base_offset_px = [0, -205]`, gefolgt von automatischem Ground-Clamping auf `y = 0`).
In Flutter/Flame **dürfen Bones NICHT als verschachtelte `SpriteComponent`-Kinder** aufgebaut werden (Kinder rendern immer über ihrem Parent). Stattdessen berechnet Forward Kinematics in topologischer Reihenfolge `worldPos`/`worldAngle`, und `render(Canvas)` zeichnet flach sortiert nach `z_index` (`10 → 62`).

| Z-Index | Bone-ID | Parent-Bone | Standard-Asset-ID | Pivot `[px, py]` | Attach am Parent `[ax, ay]` | Tint / Blend | Socket |
|---:|---|---|---|---|---|---|---|
| `10` | `leg_back_shoe` | `leg_back_shin` | `shoe_3q` | `[0.28, 0.22]` | `[0.5, 0.88]` | `#CFCFCF` (`modulate`) | – |
| `11` | `leg_back_shin` | `leg_back_thigh` | `shin` | `[0.5, 0.14]` | `[0.48, 0.84]` | `#CFCFCF` (`modulate`) | – |
| `12` | `leg_back_thigh` | `pelvis` | `thigh` | `[0.5, 0.16]` | `[0.66, 0.54]` | `#CFCFCF` (`modulate`) | – |
| `15` | `arm_back_upper` | `torso` | `upper_arm` | `[0.52, 0.22]` | `[0.76, 0.28]` | `#CFCFCF` (`modulate`) | – |
| `16` | `arm_back_forearm` | `arm_back_upper` | `forearm` | `[0.48, 0.14]` | `[0.44, 0.84]` | `#CFCFCF` (`modulate`) | – |
| `17` | `arm_back_hand` | `arm_back_forearm` | `hand_relaxed_back` | `sprite.wrist_pivot` + `base_rotation_deg` | `[0.52, 0.92]` | `#CFCFCF` (`modulate`) | `offhand_socket` @ `[0.55, 0.55]` (z=18) |
| `29` | `leg_front_shoe` | `leg_front_shin` | `shoe_3q` | `[0.28, 0.22]` | `[0.5, 0.88]` | – (`normal`) | – |
| `30` | `pelvis` | `ROOT` | `pelvis_3q` | `[0.5, 0.5]` | `root (0, -205px)` | – (`normal`) | – |
| `31` | `leg_front_shin` | `leg_front_thigh` | `shin` | `[0.5, 0.14]` | `[0.48, 0.84]` | – (`normal`) | – |
| `32` | `leg_front_thigh` | `pelvis` | `thigh` | `[0.5, 0.16]` | `[0.33, 0.54]` | – (`normal`) | – |
| `40` | `torso` | `pelvis` | `torso_3q` | `[0.5, 0.88]` | `[0.5, 0.14]` | – (`normal`) | – |
| `50` | `head` | `torso` | `head_3q_blank` | `[0.46, 0.9]` | `[0.48, 0.13]` | – (`normal`) | – |
| `51` | `face_eyes` | `head` | `eyes_3q_neutral` | `[0.5, 0.5]` | `[0.54, 0.51]` | – (`normal`) | – |
| `52` | `face_mouth` | `head` | `mouth_3q_smile_closed` | `[0.5, 0.5]` | `[0.58, 0.74]` | – (`normal`) | – |
| `60` | `arm_front_upper` | `torso` | `upper_arm` | `[0.58, 0.24]` | `[0.22, 0.27]` | – (`normal`) | – |
| `61` | `arm_front_forearm` | `arm_front_upper` | `forearm` | `[0.48, 0.14]` | `[0.44, 0.84]` | – (`normal`) | – |
| `62` | `arm_front_hand` | `arm_front_forearm` | `hand_relaxed` | `sprite.wrist_pivot` + `base_rotation_deg` | `[0.52, 0.92]` | – (`normal`) | `grip_socket` @ `[0.6, 0.6]` (z=61) |

---

## 3. Perspektiven- & Spiegelungsregeln

- **Standard-Ausrichtung:** Alle Master-Assets blicken nach **rechts** (`default_facing: right`).
- **Blickrichtung links:** Ausschließlich über `canvas.scale(-1.0, 1.0)` am Charakter-Root (`facingLeft = true`). Einzelne Gliedmaßen werden **niemals** isoliert gespiegelt.
- **Hintere Gliedmaßen:** `leg_back_*` (`z = 10..12`) und `arm_back_*` (`z = 15..17`) nutzen dieselben Sprites wie die vorderen Gliedmaßen mit `ColorFilter.mode(#CFCFCF, BlendMode.modulate)`.
- **Winkelkonvention (Y-down in Flame, Blick rechts):** Negativer Winkel dreht Gliedmaßen nach **vorn/oben** (Oberschenkel vor, Unterarm beugen), positiver Winkel dreht nach **hinten/unten** (Knie nach hinten beugen).

| View-Mode | `torso` | `pelvis` | `head` (`head_pivot`) | Gesicht aktiv | Face-Sheet (`unified_sheet_scale`) | `face_eyes` Attach | `face_mouth` Attach |
|---|---|---|---|---|---|---|---|
| `three_quarter` | `torso_3q` | `pelvis_3q` | `head_3q_blank` (`[0.46, 0.9]`) | Ja | `face_parts_3q` (`0.062923`) | `[0.54, 0.51]` | `[0.58, 0.74]` |
| `front_portrait` | `torso_3q` | `pelvis_3q` | `head_front_blank` (`[0.5, 0.9]`) | Ja | `face_parts_front` (`0.068111`) | `[0.5, 0.52]` | `[0.5, 0.74]` |
| `side_profile` | `torso_3q` | `pelvis_3q` | `head_side_blank` (`[0.42, 0.9]`) | Ja | `face_parts_side` (`0.063127`) | `[0.68, 0.5]` | `[0.74, 0.72]` |
| `back` | `torso_back` | `pelvis_back` | `head_back` (`[0.5, 0.9]`) | Nein | – | – | – |

**Gesichts-Skalierungsregel (Anti-Verzerrung):** Jedes Face-Sheet besitzt genau **einen** konstanten Skalierungsfaktor (`unified_sheet_scale`), der auf alle 16 Zellen (8 Augen + 8 Münder) identisch angewendet wird. Dadurch bleiben kleine Münder wie `mouth_*_round_uw` anatomisch proportional und ihre Outlines bleiben konsistent.

---

## 4. Vollständige Asset-ID- & Variantenübersicht (81 / 81 Einzel-PNGs)

### 4.1 Körperteile & Köpfe (13 Assets)

| Nr. | Asset-ID | Datei (`sprites/...`) | Gruppe | Roh-BBox `(x,y,w,h)` | PNG-Größe | Zielgröße `@480px` | Perspektiven |
|---:|---|---|---|---|---|---|---|
| `01` | `torso_3q` | `sprites/body/torso_3q.png` | `torso` | `[585, 82, 338, 518]` | `[346, 526]` | `[118.76, 182.0]` | `three_quarter, front_portrait, side_profile` |
| `02` | `pelvis_3q` | `sprites/body/pelvis_3q.png` | `pelvis` | `[1210, 172, 299, 372]` | `[307, 380]` | `[81.98, 102.0]` | `three_quarter, front_portrait, side_profile` |
| `03` | `torso_back` | `sprites/body/torso_back.png` | `torso` | `[1790, 87, 341, 514]` | `[349, 522]` | `[120.74, 182.0]` | `back` |
| `04` | `upper_arm` | `sprites/body/upper_arm.png` | `upper_arm` | `[696, 685, 152, 306]` | `[160, 314]` | `[45.7, 92.0]` | `three_quarter, front_portrait, side_profile, back` |
| `05` | `forearm` | `sprites/body/forearm.png` | `forearm` | `[1281, 666, 113, 344]` | `[121, 352]` | `[30.88, 94.0]` | `three_quarter, front_portrait, side_profile, back` |
| `06` | `thigh` | `sprites/body/thigh.png` | `thigh` | `[1871, 672, 171, 362]` | `[179, 370]` | `[51.02, 108.0]` | `three_quarter, front_portrait, side_profile, back` |
| `07` | `shin` | `sprites/body/shin.png` | `shin` | `[696, 1081, 146, 371]` | `[154, 379]` | `[44.08, 112.0]` | `three_quarter, front_portrait, side_profile, back` |
| `08` | `shoe_3q` | `sprites/body/shoe_3q.png` | `shoe` | `[1201, 1156, 318, 232]` | `[326, 240]` | `[60.31, 44.0]` | `three_quarter, front_portrait, side_profile, back` |
| `09` | `pelvis_back` | `sprites/body/pelvis_back.png` | `pelvis` | `[1786, 1123, 329, 292]` | `[337, 300]` | `[112.67, 100.0]` | `back` |
| `10` | `head_3q_blank` | `sprites/head_hands/head_3q_blank.png` | `head` | `[163, 118, 486, 682]` | `[494, 690]` | `[76.96, 108.0]` | `three_quarter` |
| `11` | `head_front_blank` | `sprites/head_hands/head_front_blank.png` | `head` | `[794, 114, 485, 685]` | `[493, 693]` | `[76.47, 108.0]` | `front_portrait` |
| `12` | `head_side_blank` | `sprites/head_hands/head_side_blank.png` | `head` | `[1427, 122, 511, 678]` | `[519, 686]` | `[81.4, 108.0]` | `side_profile` |
| `13` | `head_back` | `sprites/head_hands/head_back.png` | `head` | `[2086, 117, 486, 650]` | `[494, 658]` | `[77.76, 104.0]` | `back` |

### 4.2 Alle 20 Handvarianten (inkl. kalibriertem `wrist_pivot` & `base_rotation_deg`)

| Nr. | Asset-ID | Sheet | Datei (`sprites/...`) | PNG-Größe | Zielgröße `@480px` | `wrist_pivot` | `base_rotation_deg` |
|---:|---|---|---|---|---|---|---:|
| `14` | `hand_relaxed` | `head_hands` | `sprites/head_hands/hand_relaxed.png` | `[477, 448]` | `[42.0, 39.4]` | `[0.14, 0.88]` | `132.0°` |
| `15` | `hand_grip` | `head_hands` | `sprites/head_hands/hand_grip.png` | `[427, 443]` | `[40.46, 42.0]` | `[0.14, 0.9]` | `140.0°` |
| `16` | `hand_point` | `head_hands` | `sprites/head_hands/hand_point.png` | `[522, 425]` | `[42.0, 34.07]` | `[0.1, 0.84]` | `108.0°` |
| `17` | `hand_open` | `head_hands` | `sprites/head_hands/hand_open.png` | `[452, 510]` | `[37.15, 42.0]` | `[0.15, 0.92]` | `145.0°` |
| `18` | `hand_fist` | `hands_ext_general` | `sprites/hands_ext_general/hand_fist.png` | `[420, 501]` | `[35.1, 42.0]` | `[0.2, 0.9]` | `135.0°` |
| `19` | `hand_thumbs_up` | `hands_ext_general` | `sprites/hands_ext_general/hand_thumbs_up.png` | `[456, 535]` | `[35.7, 42.0]` | `[0.12, 0.86]` | `100.0°` |
| `20` | `hand_pinch` | `hands_ext_general` | `sprites/hands_ext_general/hand_pinch.png` | `[473, 545]` | `[36.37, 42.0]` | `[0.16, 0.9]` | `135.0°` |
| `21` | `hand_carry_flat` | `hands_ext_general` | `sprites/hands_ext_general/hand_carry_flat.png` | `[594, 414]` | `[42.0, 29.1]` | `[0.12, 0.85]` | `115.0°` |
| `22` | `hand_hold_flat_side` | `hands_ext_general` | `sprites/hands_ext_general/hand_hold_flat_side.png` | `[626, 362]` | `[42.0, 24.06]` | `[0.08, 0.78]` | `95.0°` |
| `23` | `hand_peace` | `hands_ext_general` | `sprites/hands_ext_general/hand_peace.png` | `[314, 609]` | `[21.38, 42.0]` | `[0.42, 0.93]` | `170.0°` |
| `24` | `hand_chin_think` | `hands_ext_general` | `sprites/hands_ext_general/hand_chin_think.png` | `[424, 525]` | `[33.79, 42.0]` | `[0.2, 0.92]` | `150.0°` |
| `25` | `hand_relaxed_back` | `hands_ext_general` | `sprites/hands_ext_general/hand_relaxed_back.png` | `[445, 552]` | `[33.74, 42.0]` | `[0.16, 0.1]` | `30.0°` |
| `26` | `hand_phone_cradle` | `hands_ext_devices` | `sprites/hands_ext_devices/hand_phone_cradle.png` | `[444, 543]` | `[34.23, 42.0]` | `[0.22, 0.9]` | `140.0°` |
| `27` | `hand_tablet_edge_clamp` | `hands_ext_devices` | `sprites/hands_ext_devices/hand_tablet_edge_clamp.png` | `[551, 295]` | `[42.0, 22.2]` | `[0.06, 0.52]` | `90.0°` |
| `28` | `hand_phone_back_grip` | `hands_ext_devices` | `sprites/hands_ext_devices/hand_phone_back_grip.png` | `[424, 549]` | `[32.3, 42.0]` | `[0.24, 0.9]` | `145.0°` |
| `29` | `hand_thumb_type` | `hands_ext_devices` | `sprites/hands_ext_devices/hand_thumb_type.png` | `[558, 421]` | `[42.0, 31.54]` | `[0.88, 0.8]` | `-140.0°` |
| `30` | `hand_touch_tap_side` | `hands_ext_devices` | `sprites/hands_ext_devices/hand_touch_tap_side.png` | `[635, 306]` | `[42.0, 19.96]` | `[0.06, 0.62]` | `85.0°` |
| `31` | `hand_touch_swipe` | `hands_ext_devices` | `sprites/hands_ext_devices/hand_touch_swipe.png` | `[488, 485]` | `[42.0, 41.74]` | `[0.16, 0.14]` | `40.0°` |
| `32` | `hand_touch_pinch_zoom` | `hands_ext_devices` | `sprites/hands_ext_devices/hand_touch_pinch_zoom.png` | `[542, 458]` | `[42.0, 35.39]` | `[0.88, 0.18]` | `-40.0°` |
| `33` | `hand_touch_two_finger_scroll` | `hands_ext_devices` | `sprites/hands_ext_devices/hand_touch_two_finger_scroll.png` | `[522, 494]` | `[42.0, 39.71]` | `[0.86, 0.14]` | `-35.0°` |

### 4.3 Alle 48 Gesichtselemente (16× `3q`, 16× `front`, 16× `side`)

Alle drei Perspektiv-Sheets verwenden exakt dieselben 16 Suffixe (`{p}` ∈ `{3q, front, side}`):

- **Augen+Brauen (24 Assets, 8 pro Perspektive):** `eyes_{p}_neutral`, `eyes_{p}_blink`, `eyes_{p}_skeptical`, `eyes_{p}_surprised`, `eyes_{p}_happy`, `eyes_{p}_worried`, `eyes_{p}_focused`, `eyes_{p}_side_look`
- **Münder (24 Assets, 8 pro Perspektive):** `mouth_{p}_smile_closed`, `mouth_{p}_neutral_mbp`, `mouth_{p}_parted`, `mouth_{p}_open_ao`, `mouth_{p}_wide_ei`, `mouth_{p}_round_uw`, `mouth_{p}_skeptical_frown`, `mouth_{p}_shock_o`

| Nr. | Asset-ID | Perspektive | Datei (`sprites/...`) | PNG-Größe | Zielgröße `@480px` |
|---:|---|---|---|---|---|
| `34` | `eyes_3q_neutral` | `three_quarter` | `sprites/face_parts_3q/eyes_3q_neutral.png` | `[485, 217]` | `[30.01, 13.15]` |
| `35` | `eyes_3q_blink` | `three_quarter` | `sprites/face_parts_3q/eyes_3q_blink.png` | `[484, 218]` | `[29.95, 13.21]` |
| `36` | `eyes_3q_skeptical` | `three_quarter` | `sprites/face_parts_3q/eyes_3q_skeptical.png` | `[494, 230]` | `[30.58, 13.97]` |
| `37` | `eyes_3q_surprised` | `three_quarter` | `sprites/face_parts_3q/eyes_3q_surprised.png` | `[465, 261]` | `[28.76, 15.92]` |
| `38` | `eyes_3q_happy` | `three_quarter` | `sprites/face_parts_3q/eyes_3q_happy.png` | `[481, 227]` | `[29.76, 13.78]` |
| `39` | `eyes_3q_worried` | `three_quarter` | `sprites/face_parts_3q/eyes_3q_worried.png` | `[472, 241]` | `[29.2, 14.66]` |
| `40` | `eyes_3q_focused` | `three_quarter` | `sprites/face_parts_3q/eyes_3q_focused.png` | `[494, 190]` | `[30.58, 11.45]` |
| `41` | `eyes_3q_side_look` | `three_quarter` | `sprites/face_parts_3q/eyes_3q_side_look.png` | `[481, 224]` | `[29.76, 13.59]` |
| `42` | `mouth_3q_smile_closed` | `three_quarter` | `sprites/face_parts_3q/mouth_3q_smile_closed.png` | `[368, 129]` | `[22.65, 7.61]` |
| `43` | `mouth_3q_neutral_mbp` | `three_quarter` | `sprites/face_parts_3q/mouth_3q_neutral_mbp.png` | `[247, 72]` | `[15.04, 4.03]` |
| `44` | `mouth_3q_parted` | `three_quarter` | `sprites/face_parts_3q/mouth_3q_parted.png` | `[230, 136]` | `[13.97, 8.05]` |
| `45` | `mouth_3q_open_ao` | `three_quarter` | `sprites/face_parts_3q/mouth_3q_open_ao.png` | `[164, 188]` | `[9.82, 11.33]` |
| `46` | `mouth_3q_wide_ei` | `three_quarter` | `sprites/face_parts_3q/mouth_3q_wide_ei.png` | `[317, 190]` | `[19.44, 11.45]` |
| `47` | `mouth_3q_round_uw` | `three_quarter` | `sprites/face_parts_3q/mouth_3q_round_uw.png` | `[119, 171]` | `[6.98, 10.26]` |
| `48` | `mouth_3q_skeptical_frown` | `three_quarter` | `sprites/face_parts_3q/mouth_3q_skeptical_frown.png` | `[266, 90]` | `[16.23, 5.16]` |
| `49` | `mouth_3q_shock_o` | `three_quarter` | `sprites/face_parts_3q/mouth_3q_shock_o.png` | `[223, 162]` | `[13.53, 9.69]` |
| `50` | `eyes_front_neutral` | `front_portrait` | `sprites/face_parts_front/eyes_front_neutral.png` | `[502, 232]` | `[33.65, 15.26]` |
| `51` | `eyes_front_blink` | `front_portrait` | `sprites/face_parts_front/eyes_front_blink.png` | `[500, 232]` | `[33.51, 15.26]` |
| `52` | `eyes_front_skeptical` | `front_portrait` | `sprites/face_parts_front/eyes_front_skeptical.png` | `[500, 247]` | `[33.51, 16.28]` |
| `53` | `eyes_front_surprised` | `front_portrait` | `sprites/face_parts_front/eyes_front_surprised.png` | `[470, 266]` | `[31.47, 17.57]` |
| `54` | `eyes_front_happy` | `front_portrait` | `sprites/face_parts_front/eyes_front_happy.png` | `[507, 246]` | `[33.99, 16.21]` |
| `55` | `eyes_front_worried` | `front_portrait` | `sprites/face_parts_front/eyes_front_worried.png` | `[496, 251]` | `[33.24, 16.55]` |
| `56` | `eyes_front_focused` | `front_portrait` | `sprites/face_parts_front/eyes_front_focused.png` | `[505, 204]` | `[33.85, 13.35]` |
| `57` | `eyes_front_side_look` | `front_portrait` | `sprites/face_parts_front/eyes_front_side_look.png` | `[500, 236]` | `[33.51, 15.53]` |
| `58` | `mouth_front_smile_closed` | `front_portrait` | `sprites/face_parts_front/mouth_front_smile_closed.png` | `[414, 162]` | `[27.65, 10.49]` |
| `59` | `mouth_front_neutral_mbp` | `front_portrait` | `sprites/face_parts_front/mouth_front_neutral_mbp.png` | `[296, 95]` | `[19.62, 5.93]` |
| `60` | `mouth_front_parted` | `front_portrait` | `sprites/face_parts_front/mouth_front_parted.png` | `[266, 153]` | `[17.57, 9.88]` |
| `61` | `mouth_front_open_ao` | `front_portrait` | `sprites/face_parts_front/mouth_front_open_ao.png` | `[205, 205]` | `[13.42, 13.42]` |
| `62` | `mouth_front_wide_ei` | `front_portrait` | `sprites/face_parts_front/mouth_front_wide_ei.png` | `[400, 209]` | `[26.7, 13.69]` |
| `63` | `mouth_front_round_uw` | `front_portrait` | `sprites/face_parts_front/mouth_front_round_uw.png` | `[185, 163]` | `[12.06, 10.56]` |
| `64` | `mouth_front_skeptical_frown` | `front_portrait` | `sprites/face_parts_front/mouth_front_skeptical_frown.png` | `[330, 96]` | `[21.93, 5.99]` |
| `65` | `mouth_front_shock_o` | `front_portrait` | `sprites/face_parts_front/mouth_front_shock_o.png` | `[330, 190]` | `[21.93, 12.4]` |
| `66` | `eyes_side_neutral` | `side_profile` | `sprites/face_parts_side/eyes_side_neutral.png` | `[253, 209]` | `[15.47, 12.69]` |
| `67` | `eyes_side_blink` | `side_profile` | `sprites/face_parts_side/eyes_side_blink.png` | `[261, 224]` | `[15.97, 13.64]` |
| `68` | `eyes_side_skeptical` | `side_profile` | `sprites/face_parts_side/eyes_side_skeptical.png` | `[292, 222]` | `[17.93, 13.51]` |
| `69` | `eyes_side_surprised` | `side_profile` | `sprites/face_parts_side/eyes_side_surprised.png` | `[220, 292]` | `[13.38, 17.93]` |
| `70` | `eyes_side_happy` | `side_profile` | `sprites/face_parts_side/eyes_side_happy.png` | `[263, 231]` | `[16.1, 14.08]` |
| `71` | `eyes_side_worried` | `side_profile` | `sprites/face_parts_side/eyes_side_worried.png` | `[264, 246]` | `[16.16, 15.02]` |
| `72` | `eyes_side_focused` | `side_profile` | `sprites/face_parts_side/eyes_side_focused.png` | `[295, 191]` | `[18.12, 11.55]` |
| `73` | `eyes_side_side_look` | `side_profile` | `sprites/face_parts_side/eyes_side_side_look.png` | `[245, 229]` | `[14.96, 13.95]` |
| `74` | `mouth_side_smile_closed` | `side_profile` | `sprites/face_parts_side/mouth_side_smile_closed.png` | `[285, 132]` | `[17.49, 7.83]` |
| `75` | `mouth_side_neutral_mbp` | `side_profile` | `sprites/face_parts_side/mouth_side_neutral_mbp.png` | `[249, 112]` | `[15.21, 6.57]` |
| `76` | `mouth_side_parted` | `side_profile` | `sprites/face_parts_side/mouth_side_parted.png` | `[232, 164]` | `[14.14, 9.85]` |
| `77` | `mouth_side_open_ao` | `side_profile` | `sprites/face_parts_side/mouth_side_open_ao.png` | `[182, 231]` | `[10.98, 14.08]` |
| `78` | `mouth_side_wide_ei` | `side_profile` | `sprites/face_parts_side/mouth_side_wide_ei.png` | `[304, 219]` | `[18.69, 13.32]` |
| `79` | `mouth_side_round_uw` | `side_profile` | `sprites/face_parts_side/mouth_side_round_uw.png` | `[149, 180]` | `[8.9, 10.86]` |
| `80` | `mouth_side_skeptical_frown` | `side_profile` | `sprites/face_parts_side/mouth_side_skeptical_frown.png` | `[279, 113]` | `[17.11, 6.63]` |
| `81` | `mouth_side_shock_o` | `side_profile` | `sprites/face_parts_side/mouth_side_shock_o.png` | `[255, 202]` | `[15.59, 12.25]` |

---

## 5. Dokumentation der Animationstauglichkeit (alle 14 geforderten Animationen)

Jede Bewegung erfolgt ausschließlich über die hierarchische Gelenkkette (Pelvis → Beine / Torso → Kopf + Arme → Hände) plus Mood-/Hand-Slot-Swaps und Ground-Clamping – niemals über unabhängiges Verschieben einzelner Gliedmaßen:

| # | Geforderte Animation | Umsetzung im Rig (`C01_character-male_rig_calibrated.json`) | Beteiligte Gelenke / Slots |
|---:|---|---|---|
| `1` | **Neutral stehen** | State `idle` (Basiswinkel `0°`, Unterarme `-8°`, Ground-Clamping `y = 0`) | `pelvis` + alle 17 Bones, `hand_relaxed` / `hand_relaxed_back` |
| `2` | **Atmen** | State `idle` (`torso.scaleY = 1 ± 0.015·sin(2.2t)`, `head ±1.5°`, `arm_upper ±2°`) | `torso` (ScaleY über Hüft-Pivot), `head`, `arm_*_upper` |
| `3` | **Blinzeln** | Unabhängiger `FaceController`: alle `2.8–5.5 s` für `120 ms` Swap auf `eyes_{p}_blink` | `face_eyes` (an `head` gebunden, dreht sich mit) |
| `4` | **Kopf drehen** | View-Mode-Wechsel `front_portrait` ↔ `three_quarter` ↔ `side_profile` ↔ `back` + `head`-Neigung | `head`, `face_eyes`, `face_mouth` (synchroner Sheet-Swap) |
| `5` | **Nach links und rechts schauen** | `facingLeft` (`root scale.x = -1`) + `eyes_{p}_side_look` + `head`-Neigung | `root` FlipX, `head`, `face_eyes` |
| `6` | **Gehen** | State `walk` (`omega = 6.5 rad/s`, gegenläufige Bein-/Arm-Sinuszyklen, Ground-Clamping) | `leg_*_thigh/shin/shoe`, `arm_*_upper/forearm`, `torso +4°`, `head -3°` |
| `7` | **Laufen** | State `jog` (`omega = 10.0 rad/s`, größere Bein-/Arm-Amplituden, `torso +9°`, `hand_fist`) | `leg_*`, `arm_*`, `torso`, `head`, `hand_fist` |
| `8` | **Sitzen** | State `sit` (`thigh -85°`, `shin +85°`, `shoe 0°`, `torso -4°`, Arme locker auf Schoß) | `leg_*`, `torso`, `head`, `arm_*`, `hand_relaxed` |
| `9` | **Hocken** | State `crouch_inspect` (`pelvis +12°`, `torso +12°`, `head -16°`, tiefe Kniebeugung + Ground-Clamping) | `pelvis`, `leg_*`, `torso`, `head`, `arm_*`, `hand_pinch` |
| `10` | **Greifen** | State `use_tool` / Hand-Swap `hand_relaxed → hand_grip → hand_fist` bzw. `hand_pinch` | `arm_front_upper/forearm/hand`, `grip_socket` |
| `11` | **Gegenstände halten** | States `carry_box` (`hand_carry_flat` + `hand_hold_flat_side`), `use_tablet` (`hand_tablet_edge_clamp`), `use_smartphone` (`hand_phone_cradle`) | `arm_front_hand` (`grip_socket`), `arm_back_hand` (`offhand_socket`) |
| `12` | **Arbeiten und interagieren** | States `use_tablet` (`hand_cycles.tablet_operate`), `use_smartphone` (`hand_cycles.smartphone_scroll`), `turn_back` (Growzelt/Regal) | `arm_*`, 4 Tablet-Touch-Hände, `view_modes.back` |
| `13` | **Werkzeuge benutzen** | State `use_tool` (`arm_front_upper -38°`, `forearm -32° ± 10°·sin(5t)`, `hand_grip` + `grip_socket`) | `arm_front_*`, `grip_socket`, `torso +6°`, `head +8°` |
| `14` | **Reaktionen und Emotionen** | States `wave_greet`, `celebrate_ok`, `think_ponder`, `shock_react` + 6 `mood_presets` + Lip-Sync (`6` Phoneme) | `face_eyes`, `face_mouth`, `arm_*`, `hand_open`/`hand_thumbs_up`/`hand_peace`/`hand_chin_think` |

---

## 6. Dokumentierte Widersprüche zwischen den verbindlichen Quelldateien

Alle festgestellten Abweichungen zwischen `C01_character-male_manifest.json` (v2.1.0), `C01_character-male_summary.md` (Altstand) und `C01_character-male_rig_calibrated.json` (v3.0.0) wurden **nicht stillschweigend versteckt**, sondern transparent protokolliert:

### `DISC-01` – Runtime-Bildformat (.webp vs. .png)
- **Alt-Manifest (v2.1.0):** target_runtime_format: 'webp'; Roh-Sheets: '.png'
- **Alt-Summary:** .png -> .webp (mit Alpha-Kanal)
- **Kalibriertes Rig-JSON (v3.0.0):** slicing_rules.output_format: 'webp', sprites.*.file: '*.webp'
- **Umsetzung im Importpaket:** Gemaess Neugenerierungs-Vorgabe (Abschnitt 3 & 7) werden alle 81 Einzel-Assets und alle 7 neu aufgebauten transparenten Sheets als verlustfreie transparente PNGs exportiert; alle Referenzen im Paket zeigen konsistent auf '.png'. Kalibrierte Zahlenwerte wurden nicht veraendert.

### `DISC-02` – Skalierungsmodell fuer Koerper, Koepfe, Haende & Gesicht
- **Alt-Manifest (v2.1.0):** uniform_sheet_scale fuer body & head_hands; relative_to_head_width (eyes 0.44/0.48/0.22, mouth 0.24/0.26/0.16); relative_to_forearm_length (0.52)
- **Alt-Summary:** Identisch zu manifest v2.1.0 (Anti-Skalierungs-Regel uniform_sheet_scale)
- **Kalibriertes Rig-JSON (v3.0.0):** Kalibrierte Einzel-Zielgroessen (target_size_px) je Koerperteil gegen 480px Standhoehe; pro Face-Sheet EIN einheitlicher Faktor (unified_sheet_scale: 3q=0.062923, front=0.068111, side=0.063127); alle 20 Haende max_dim=42px
- **Umsetzung im Importpaket:** Kalibrierte Werte aus rig_calibrated.json v3.0.0 unveraendert uebernommen, da Roh-Sheets head_hands (Kopf 682px) und body (Torso 518px) unterschiedliche Roh-Skalen besitzen.

### `DISC-03` – Skelett-Root, Z-Indizes Vorderbein, Pivots, Attach-Punkte & Sockets
- **Alt-Manifest (v2.1.0):** Separater logischer root (pelvis.parent='root'); leg_front z=20/21/22 (< pelvis 30); pauschaler Hand-Pivot [0.45, 0.15] ohne base_rotation_deg; leg_*_thigh attach y=0.68/0.70; offhand_socket z_offset=-1 (=16)
- **Alt-Summary:** Verweist auf manifest v2.1.0
- **Kalibriertes Rig-JSON (v3.0.0):** pelvis direkt als Root-Bone (parent=null, base_offset_px=[0,-205] + Ground-Clamping); leg_front_shoe=29, shin=31, thigh=32 (> pelvis 30, < torso 40); individuelle wrist_pivot & base_rotation_deg fuer alle 20 Haende; leg_*_thigh attach y=0.54; offhand_socket z=18, grip_socket z=61
- **Umsetzung im Importpaket:** Verbindliche kalibrierte Werte aus rig_calibrated.json v3.0.0 unveraendert uebernommen (entspricht auch Vorgabe 'Pelvis als Root').

### `DISC-04` – Chroma-Keying-Verfahren
- **Alt-Manifest (v2.1.0):** JPEG-robust flood-fill from 4 corners around #FF00FF
- **Alt-Summary:** Flood-Fill-Chroma-Key ab Raendern
- **Kalibriertes Rig-JSON (v3.0.0):** float32_global_magenta_key_plus_2px_edge_despill (globale Entfernung, damit geschlossene Finger-Oeffnungen bei hand_pinch/hand_grip/hand_touch_pinch_zoom transparent werden)
- **Umsetzung im Importpaket:** Globales Float32-Keying aus rig_calibrated.json v3.0.0 verwendet (0 Rest-Magenta-Pixel bei allen 81 PNGs verifiziert).

### `DISC-05` – Animations- und Hand-Zyklen-Umfang
- **Alt-Manifest (v2.1.0):** 11 Animationen (ohne jog, sit, shock_react); 4 hand_transitions (grab_item, pinch_delicate, tablet_operate_cycle, smartphone_scroll_cycle); wave_greet nutzt arm_front; crouch_inspect nutzt statisches pelvis_y_px=95
- **Alt-Summary:** Keine Einzel-Animationstabelle
- **Kalibriertes Rig-JSON (v3.0.0):** 14 Animationen (+ jog, sit, shock_react); 2 hand_cycles (tablet_operate, smartphone_scroll); wave_greet nutzt arm_back (-132 deg) um Gesichts-Verdeckung zu vermeiden; crouch_inspect nutzt pelvis=12 deg + kinematisches Ground-Clamping
- **Umsetzung im Importpaket:** Alle 14 kalibrierten Animationen aus rig_calibrated.json v3.0.0 unveraendert beibehalten; zusaetzliche hand_transitions aus manifest v2.1.0 im Guide als dokumentierte Referenz vermerkt.

---

## 7. Ausdrücklich gekennzeichnete fehlende Informationen & bekannte Einschränkungen

- **`MISS-01` (Dedizierte Koerper-Sprites fuer Frontal- & Seitenprofil):** Fuer front_portrait und side_profile existieren eigene Koepfe (head_front_blank, head_side_blank) und eigene 16er Face-Sheets (face_parts_front, face_parts_side), aber KEINE eigenen Frontal- oder Seitenprofil-Sprites fuer torso, pelvis, Gliedmassen oder Schuhe. Laut view_modes nutzen beide Perspektiven weiterhin torso_3q und pelvis_3q.
- **`MISS-02` (Dedizierte linkshaendige Gegenstuecke / Hand-Zustands-Uebergaenge):** Alle 20 Handvarianten liegen als einmalige Master-Sprites vor. Bei beidhaendigen Posen oder Spiegelung wird per root.scale.x = -1 gespiegelt; ein separater Satz dedizierter linker/rechter Hand-Sprites existiert nicht.
- **`MISS-03` (Explizite Item-Prop-Sprites fuer grip_socket / offhand_socket):** Das Charakterpaket enthaelt alle leeren Hand-Sockets und kalibrierten Socket-Punkte (grip_socket, offhand_socket), aber keine separaten Werkzeug-, Tablet-, Smartphone- oder Giesskannen-Sprites (diese stammen aus den Szenen-/Shop-Assetpaketen).
- **`MISS-04` (Explizite Rueckansicht-Fuesse (shoe_back)):** Fuer view_mode 'back' existieren torso_back, pelvis_back und head_back, jedoch kein eigenes shoe_back-Sprite; die Beine nutzen weiterhin thigh, shin und shoe_3q.

---

## 8. Qualitätskontrolle (QA-Ansichten in `qa_previews/`)

Alle 7 zwingend geforderten Kontrollansichten plus Gesamt-Katalog und Kontaktbogen wurden direkt aus den exportierten 81 transparenten PNGs und der unveränderten `C01_character-male_rig_calibrated.json` gerendert und visuell geprüft:

- `qa_previews/qa_00_master_contact_sheet.png` – Gesamtuebersicht aller zusammengesetzten Kontrollansichten (4x2)
- `qa_previews/qa_01_neutral_position.png` – 1. Vollstaendig zusammengesetzter Charakter in Neutralposition (3/4, 480 px)
- `qa_previews/qa_02_exploded_parts.png` – 2. Charakter mit auseinandergezogenen Koerperteilen, Asset-IDs, Z-Indizes, Pivots (rot) & Attach-Punkten (gruen)
- `qa_previews/qa_03_front_view.png` – 3. Vorderansicht (front_portrait + face_parts_front)
- `qa_previews/qa_04_three_quarter_view.png` – 4. Dreiviertelansicht (three_quarter + face_parts_3q, happy)
- `qa_previews/qa_05_back_view.png` – 5. Rueckansicht (view_mode back: torso_back, pelvis_back, head_back, Gesicht ausgeblendet)
- `qa_previews/qa_06_walk_two_phases.png` – 6. Gehposition mit zwei unterschiedlichen Bewegungsphasen (phi=75 deg & phi=255 deg)
- `qa_previews/qa_07_grip_pose.png` – 7. Greifposen mit korrekt zugeordneten Haenden & markierten Item-Sockets (use_tool + use_tablet)
- `qa_previews/qa_08_hands_and_faces_catalog.png` – 8. Vollstaendiger Katalog aller 20 Handvarianten (inkl. wrist_pivot) & aller 48 Gesichtselemente
