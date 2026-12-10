# Additional audio source evaluation

This is a source inventory for the GrowCrafter Academy MVP audio work. Download availability and commercial-use permission are tracked separately.

## Kenney

- [UI Audio](https://kenney.nl/assets/ui-audio) — 50 sounds, Creative Commons CC0. Direct archive is fetched by `.github/workflows/fetch-additional-audio.yml`. Intended as alternate UI click/switch candidates; compare against the existing PixelArtVFX UI cues before replacing anything.
- [Music Jingles](https://kenney.nl/assets/music-jingles) — 85 sounds, Creative Commons CC0. Intended as optional level-up/achievement cue candidates; not background music.

Kenney's own pack pages display CC0 and a direct download button. Credit is not required under CC0.

## OpenGameArt

- [40 CC0 water / splash / slime SFX](https://opengameart.org/content/40-cc0-water-splash-slime-sfx) — 40 effects (bubbles, loops and splashes), CC0. Useful to audition alternatives for watering and water feedback.
- [Level up, power up, Coin get (13 Sounds)](https://opengameart.org/content/level-up-power-up-coin-get-13-sounds) — 13 effects, CC0. Candidate alternative to the existing level-up cue.
- [General Household Sound Effects](https://opengameart.org/content/general-household-sound-effects) — CC0, includes water, sink and fan recordings, but individual WAVs are very large (roughly 9–90 MB); not prioritized for the mobile MVP.
- [Sound Effects Pack](https://opengameart.org/content/sound-effects-pack) — CC0, broad collection including water and ambience, but archive is 142.4 MB; not prioritized unless a specific missing sound warrants it.

The OpenGameArt pages state the license per submission. Preserve the source page and license evidence for each selected file. A collection page is not a substitute for checking each item's license.

## Incompetech / Kevin MacLeod

- [Music library](https://incompetech.com/music/royalty-free/music.html) offers direct MP3 downloads.
- Free CC BY 4.0 use requires visible, accessible attribution in the game credits; the site specifically describes a Credits screen as a common video-game placement.
- [Music FAQ and attribution format](https://incompetech.com/music/royalty-free/faq.html).
- Early candidates include **Limit 70** (102.65 BPM, 5:02, electric piano/synths/percussion, calm/grooving; the current official track page gives CC BY 4.0) and **Secrets of the Schoolyard** (100 BPM, 2:58, synths/percussion, dark/mysterious, CC BY 4.0). Neither is approved or imported; the existing original procedural track is currently a closer match to the requested dub-house direction.

## Godot Asset Library

The official Godot documentation confirms that browsing and downloading do not require login. Each asset has its own license; the library includes open-source licenses such as MIT, GPL and Boost. Inspect the asset-level license before using anything. It is not a preferred source for standalone audio unless a suitable audio asset is found.

## Soundza

- Browsing and limited anonymous downloads are available; anonymous limits can change.
- [Water, Slime & Mud SFX](https://soundza.com/packs/water-slime-and-mud-sfx) includes water pours, splashes, drips and loops. The individual page identifies CC0 source material and a commercial-use license.
- [Water Pour Into Glass Long](https://soundza.com/sound/water-pour-into-glass-long) — 25 s, 24-bit WAV, 44 kHz, 6.3 MB, CC0, commercial use. Possible source for trimming a watering interaction.
- [Clean Water Splash](https://soundza.com/sound/clean-water-splash) — 2.0 s, 24-bit WAV, 44 kHz, 445 KB, CC0, commercial use.
- [Chime Level Up](https://soundza.com/sound/chime-level-up) — 1.8 s, 24-bit WAV, 44 kHz, 417.5 KB, CC0, commercial use.
- These are shortlist references only; no Soundza file has been imported because automated agent/API downloads require a free account API key. Anonymous browser downloads are limited under the service terms.
- Soundza's Standard License permits commercial game embedding, modification and redistribution as part of a game, but forbids standalone redistribution, claiming ownership and AI training. The service terms also state that anonymous downloads are limited and may require a free account after the threshold.
- Agent/API downloads require an account API key; this workflow does not use or create one. No Soundza asset has been imported.

## Selection rule

No source archive is automatically copied into the runtime folder. Candidate assets must first be inventoried, listened to, checked for duplicate roles, converted to mobile-friendly OGG where appropriate, and documented in `docs/licenses.md`. The current runtime assets remain unchanged until a candidate is demonstrably better.


## Download execution notes

The first direct Kenney CDN request returned HTTP 403 from the GitHub-hosted runner. The acquisition workflow therefore uses a sparse checkout of an unofficial GitHub mirror for the two Kenney folders, while retaining the upstream `License.txt` files and official Kenney source-page references. This is a transport workaround, not a change of license. The OpenGameArt candidate archives are fetched from the files linked on their individual source pages.
