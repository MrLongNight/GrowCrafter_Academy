# Interaction matrix — MVP hotspots

Stable IDs are runtime contracts; target IDs are the tap targets and actions run
only after the movement adapter reports arrival. Locked actions return a localized
reason and do not start movement.

| Scene | Hotspot / target ID | Action ID | Prerequisites | Audio cue | Animation |
| --- | --- | --- | --- | --- | --- |
| S01_growshop | `growshop-counter` | `open_growshop` | `shop_available` | `shop_open` | `interact_reach` |
| S02_seedshop | `seedshop-counter` | `open_seedshop` | `shop_available` | `shop_open` | `interact_reach` |
| S03_wohnzimmer | `livingroom-phone` | `open_growlink` | `phone_owned` | `phone_open` | `inspect` |
| S03_wohnzimmer | `livingroom-notebook` | `open_journal` | — *(Legacy — Entfernung nach Nutzer-`JA` vorgemerkt)* | `paper_flip` | `inspect` |
| S03_wohnzimmer | `livingroom-door-bedroom` | `open_grow_room` | — | `door_open` | `interact_reach` |
| S04_schlafzimmer_growzelt | `tent-zone-ceiling` | `ceiling` | `tent_open` | — | `interact_reach` |
| S04_schlafzimmer_growzelt | `tent-zone-lamp` | `lamp` | `tent_open` | `lamp_switch` | `interact_reach` |
| S04_schlafzimmer_growzelt | `tent-zone-poleWall` | `poleWall` | `tent_open` | — | `inspect` |
| S04_schlafzimmer_growzelt | `tent-zone-floorPots` | `floorPots` | `tent_open` | — | `inspect` |
| S04_schlafzimmer_growzelt | `tent-zone-floorUtility` | `floorUtility` | `tent_open` | — | `interact_reach` |

Begehbare Szenen verwenden `WalkerCharacter` als Bewegungs-Owner: dessen
`Modular3DCharacterSprite` zeigt während des Laufens `walk` und nach Ankunft die
`characterAnimationActionId`. `WalkerCharacter.onInteraction` wird nach Ankunft
zur Validierung an `InteractionController.acceptWalkerInteraction` gereicht;
`WalkerHotspot.onArrive` ruft danach `interactAfterArrival` auf. Dadurch wird
kein zweiter Lauf ausgelöst. `GrowRoomScreen` ist dagegen ein nicht begehbares
Zelt-Close-up und verwendet für seine lokale Aktion einen Zero-Duration-Adapter.
Der Controller bleibt für Reihenfolge, Sperren, Abbruch und Doppel-Tap-Schutz zuständig.
