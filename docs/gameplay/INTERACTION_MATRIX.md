# Interaction matrix — MVP hotspots

Stable IDs are runtime contracts; target IDs are the tap targets and actions run
only after the movement adapter reports arrival. Locked actions return a localized
reason and do not start movement.

| Scene | Hotspot / target ID | Action ID | Prerequisites | Audio cue | Animation |
| --- | --- | --- | --- | --- | --- |
| S01_growshop | `growshop-counter` | `open_growshop` | `shop_available` | `shop_open` | `interact_reach` |
| S02_seedshop | `seedshop-counter` | `open_seedshop` | `shop_available` | `shop_open` | `interact_reach` |
| S03_wohnzimmer | `livingroom-phone` | `open_growlink` | `phone_owned` | `phone_open` | `inspect` |
| S03_wohnzimmer | `livingroom-notebook` | `open_journal` | — | `paper_flip` | `inspect` |
| S04_schlafzimmer_growzelt | `tent-zone-ceiling` | `ceiling` | `tent_open` | — | `interact_reach` |
| S04_schlafzimmer_growzelt | `tent-zone-lamp` | `lamp` | `tent_open` | `lamp_switch` | `interact_reach` |
| S04_schlafzimmer_growzelt | `tent-zone-poleWall` | `poleWall` | `tent_open` | — | `inspect` |
| S04_schlafzimmer_growzelt | `tent-zone-floorPots` | `floorPots` | `tent_open` | — | `inspect` |
| S04_schlafzimmer_growzelt | `tent-zone-floorUtility` | `floorUtility` | `tent_open` | — | `interact_reach` |

The interaction controller is scene-agnostic. Scene adapters own actual character
movement, localization, audio playback and animation dispatch; the controller owns
ordering, cancellation and duplicate-tap protection.
