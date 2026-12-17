PixelArtVFX CC0 game sound effects
https://pixelartvfx.com/free-assets/sounds/

Pack: all · 48 themes · 60 clips
Original deterministic DSP synthesis. Dedicated to the public domain under CC0 1.0 Universal.
PCM WAV masters are 44.1 kHz / 16-bit. OGG is Vorbis q5. M4A is AAC 128 kb/s.
Use one delivery format per event, except when supplying browser format fallbacks.
Files ending in _01, _02, and _03 are alternate takes for randomized playback.

Godot 4: Import WAV. For the torch and low-HP WAVs, choose Import > Edit > Loop Mode > Forward.
Use the WAV smpl points if the importer has not picked them up automatically. End points are inclusive here:
  torch-crackle-loop: frames 132–114791
  low-hp-loop: frames 132–60107
Use AudioStreamPlayer2D / 3D for positional mono clips.

Unity: Import WAV, choose Decompress On Load under Load Type for short cues, and trigger from an AudioSource.
For continuous playback, use AudioSource.loop with a clip trimmed to the embedded WAV loop points if needed.

Phaser 3: Serve both web formats. For an event, set the paths in preload():
  this.load.audio('click', ['OGG/click.ogg', 'M4A/click.m4a']);
Play from create() or a user gesture with this.sound.play(key, { loop: true }) for loops.
