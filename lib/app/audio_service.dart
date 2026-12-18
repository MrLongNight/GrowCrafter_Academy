import 'dart:async' show unawaited;

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// Sound-effect cues the game may request. Each cue maps to candidate runtime
/// asset paths (`*_oneshot.ogg` produced by `sync_ok_to_runtime.py` as well as
/// un-suffixed legacy stems).
enum AudioCue {
  /// Light click UI feedback.
  uiClick(<String>[
    'game_assets/runtime/audio/sfx/ui_click_oneshot.ogg',
    'game_assets/runtime/audio/sfx/ui_click.ogg',
  ]),

  /// Positive UI feedback.
  uiConfirm(<String>[
    'game_assets/runtime/audio/sfx/ui_confirm_oneshot.ogg',
    'game_assets/runtime/audio/sfx/ui_confirm.ogg',
  ]),

  /// Dismiss / back UI feedback.
  uiCancel(<String>[
    'game_assets/runtime/audio/sfx/ui_cancel_oneshot.ogg',
    'game_assets/runtime/audio/sfx/ui_cancel.ogg',
  ]),

  /// Error UI feedback.
  uiError(<String>[
    'game_assets/runtime/audio/sfx/ui_error_oneshot.ogg',
    'game_assets/runtime/audio/sfx/ui_error.ogg',
  ]),

  /// Progression / achievement jingle.
  levelUp(<String>[
    'game_assets/runtime/audio/sfx/level_up_oneshot.ogg',
    'game_assets/runtime/audio/sfx/level_up.ogg',
  ]),

  /// Short water impact for a completed watering interaction.
  waterSplash(<String>[
    'game_assets/runtime/audio/sfx/water_splash_oneshot.ogg',
  ]),

  /// Planting a seed in a pot.
  plantSeed(<String>['game_assets/runtime/audio/sfx/plant_seed_oneshot.ogg']),

  /// Pruning scissors during harvest; rotates original takes before legacy fallbacks.
  harvestSnip(<String>[
    'game_assets/runtime/audio/sfx/pruning_shear_snip_01_oneshot.ogg',
    'game_assets/runtime/audio/sfx/pruning_shear_snip_02_oneshot.ogg',
    'game_assets/runtime/audio/sfx/pruning_shear_snip_03_oneshot.ogg',
    'game_assets/runtime/audio/sfx/pruning_shear_snip_oneshot.ogg',
    'game_assets/runtime/audio/sfx/scissors_snip_oneshot.ogg',
  ]),

  /// Applying liquid fertilizer.
  fertilizerPour(<String>[
    'game_assets/runtime/audio/sfx/fertilizer_dose_oneshot.ogg',
    'game_assets/runtime/audio/sfx/fertilizer_pour_oneshot.ogg',
  ]),

  /// Zipper direction and length are separate, triggerable interactions.
  tentZipOpen(<String>[
    'game_assets/runtime/audio/sfx/tent_zipper_open_short_oneshot.ogg',
    'game_assets/runtime/audio/sfx/tent_zipper_open_long_oneshot.ogg',
  ]),
  tentZipClose(<String>[
    'game_assets/runtime/audio/sfx/tent_zipper_close_short_oneshot.ogg',
    'game_assets/runtime/audio/sfx/tent_zipper_close_long_oneshot.ogg',
  ]),
  tentFabricRustle(<String>[
    'game_assets/runtime/audio/sfx/tent_fabric_rustle_oneshot.ogg',
  ]),
  tentVelcroDetach(<String>[
    'game_assets/runtime/audio/sfx/tent_velcro_detach_oneshot.ogg',
  ]),
  tentVelcroAttach(<String>[
    'game_assets/runtime/audio/sfx/tent_velcro_attach_oneshot.ogg',
  ]),
  clipFanStart(<String>[
    'game_assets/runtime/audio/sfx/clip_fan_start_oneshot.ogg',
  ]),
  clipFanStop(<String>[
    'game_assets/runtime/audio/sfx/clip_fan_stop_oneshot.ogg',
  ]),
  clipFanTransitionUp(<String>[
    'game_assets/runtime/audio/sfx/clip_fan_transition_up_oneshot.ogg',
  ]),
  clipFanTransitionDown(<String>[
    'game_assets/runtime/audio/sfx/clip_fan_transition_down_oneshot.ogg',
  ]),
  exhaustFanStart(<String>[
    'game_assets/runtime/audio/sfx/exhaust_fan_start_oneshot.ogg',
  ]),
  exhaustFanStop(<String>[
    'game_assets/runtime/audio/sfx/exhaust_fan_stop_oneshot.ogg',
  ]),
  exhaustFanTransitionUp(<String>[
    'game_assets/runtime/audio/sfx/exhaust_fan_transition_up_oneshot.ogg',
  ]),
  exhaustFanTransitionDown(<String>[
    'game_assets/runtime/audio/sfx/exhaust_fan_transition_down_oneshot.ogg',
  ]),
  waterStart(<String>['game_assets/runtime/audio/sfx/water_start_oneshot.ogg']),
  waterPourSegment(<String>[
    'game_assets/runtime/audio/sfx/water_pour_segment_01_oneshot.ogg',
    'game_assets/runtime/audio/sfx/water_pour_segment_02_oneshot.ogg',
    'game_assets/runtime/audio/sfx/water_pour_segment_03_oneshot.ogg',
  ]),
  waterStop(<String>['game_assets/runtime/audio/sfx/water_stop_oneshot.ogg']),
  waterOnSoil(<String>[
    'game_assets/runtime/audio/sfx/water_on_soil_oneshot.ogg',
  ]),
  waterDrop(<String>[
    'game_assets/runtime/audio/sfx/water_drop_01_oneshot.ogg',
    'game_assets/runtime/audio/sfx/water_drop_02_oneshot.ogg',
  ]),
  controllerButton(<String>[
    'game_assets/runtime/audio/sfx/controller_button_oneshot.ogg',
  ]),
  controllerRotaryDetent(<String>[
    'game_assets/runtime/audio/sfx/controller_rotary_detent_oneshot.ogg',
  ]),
  controllerConfirmBeep(<String>[
    'game_assets/runtime/audio/sfx/controller_confirm_beep_oneshot.ogg',
  ]),
  controllerWarningBeep(<String>[
    'game_assets/runtime/audio/sfx/controller_warning_beep_oneshot.ogg',
  ]),
  controllerRelay(<String>[
    'game_assets/runtime/audio/sfx/controller_relay_oneshot.ogg',
  ]),

  /// Wooden-floor footsteps with several selectable takes.
  footstepWood(<String>[
    'game_assets/runtime/audio/sfx/footstep_wood_001_oneshot.ogg',
    'game_assets/runtime/audio/sfx/footstep_wood_002_oneshot.ogg',
    'game_assets/runtime/audio/sfx/footstep_wood_003_oneshot.ogg',
    'game_assets/runtime/audio/sfx/footstep_wood_004_oneshot.ogg',
    'game_assets/runtime/audio/sfx/footstep_wood_005_oneshot.ogg',
    'game_assets/runtime/audio/sfx/footstep_wood_006_oneshot.ogg',
    'game_assets/runtime/audio/sfx/footstep_wood_007_oneshot.ogg',
    'game_assets/runtime/audio/sfx/footstep_wood_008_oneshot.ogg',
    'game_assets/runtime/audio/sfx/footstep_wood_009_oneshot.ogg',
    'game_assets/runtime/audio/sfx/footstep_wood_010_oneshot.ogg',
  ]),

  /// Concrete-floor footsteps with several selectable takes.
  footstepConcrete(<String>[
    'game_assets/runtime/audio/sfx/footstep_concrete_001_oneshot.ogg',
    'game_assets/runtime/audio/sfx/footstep_concrete_002_oneshot.ogg',
    'game_assets/runtime/audio/sfx/footstep_concrete_003_oneshot.ogg',
    'game_assets/runtime/audio/sfx/footstep_concrete_004_oneshot.ogg',
    'game_assets/runtime/audio/sfx/footstep_concrete_005_oneshot.ogg',
    'game_assets/runtime/audio/sfx/footstep_concrete_006_oneshot.ogg',
    'game_assets/runtime/audio/sfx/footstep_concrete_007_oneshot.ogg',
    'game_assets/runtime/audio/sfx/footstep_concrete_008_oneshot.ogg',
    'game_assets/runtime/audio/sfx/footstep_concrete_009_oneshot.ogg',
    'game_assets/runtime/audio/sfx/footstep_concrete_010_oneshot.ogg',
  ]),

  /// Grass footsteps with several selectable takes.
  footstepGrass(<String>[
    'game_assets/runtime/audio/sfx/footstep_grass_001_oneshot.ogg',
    'game_assets/runtime/audio/sfx/footstep_grass_002_oneshot.ogg',
    'game_assets/runtime/audio/sfx/footstep_grass_003_oneshot.ogg',
    'game_assets/runtime/audio/sfx/footstep_grass_004_oneshot.ogg',
    'game_assets/runtime/audio/sfx/footstep_grass_005_oneshot.ogg',
    'game_assets/runtime/audio/sfx/footstep_grass_006_oneshot.ogg',
    'game_assets/runtime/audio/sfx/footstep_grass_007_oneshot.ogg',
    'game_assets/runtime/audio/sfx/footstep_grass_008_oneshot.ogg',
    'game_assets/runtime/audio/sfx/footstep_grass_009_oneshot.ogg',
    'game_assets/runtime/audio/sfx/footstep_grass_010_oneshot.ogg',
  ]),

  /// Tent opening / closing.
  tentZip(<String>[
    'game_assets/runtime/audio/sfx/tent_zipper_open_short_oneshot.ogg',
    'game_assets/runtime/audio/sfx/tent_zip_oneshot.ogg',
    'game_assets/runtime/audio/sfx/tent_zip.ogg',
  ]),

  /// Fan level change.
  fanSwitch(<String>[
    'game_assets/runtime/audio/sfx/fan_switch_oneshot.ogg',
    'game_assets/runtime/audio/sfx/lever_pull_oneshot.ogg',
    'game_assets/runtime/audio/sfx/fan_switch.ogg',
  ]);

  const AudioCue(this.candidatePaths);

  /// Prioritized runtime asset paths checked against bundled assets.
  final List<String> candidatePaths;

  /// Primary bundled asset path of the cue.
  String get assetPath => candidatePaths.first;
}

/// Fan motor loop candidates are resolved separately from one-shot SFX.
enum AudioLoopCue {
  clipFanLow('clip_fan_low'),
  clipFanMid('clip_fan_mid'),
  clipFanHigh('clip_fan_high'),
  exhaustFanLow('exhaust_fan_low'),
  exhaustFanMid('exhaust_fan_mid'),
  exhaustFanHigh('exhaust_fan_high');

  const AudioLoopCue(this.stem);

  final String stem;

  /// Bundled equipment loop path after explicit audio approval/promotion.
  String get assetPath =>
      'game_assets/runtime/audio/equipment/${stem}_loop.ogg';
}

/// Platform playback abstraction (kept small so tests can fake it).
abstract interface class AudioBackend {
  /// Plays a one-shot [assetPath] at [volume] (0..1).
  Future<void> playSfx(String assetPath, double volume);

  /// Starts looping music from [assetPath] at [volume] (0..1).
  Future<void> playMusic(String assetPath, double volume);

  /// Applies a new music volume to the running track.
  Future<void> setMusicVolume(double volume);

  /// Pauses music while the app is backgrounded.
  Future<void> pauseMusic();

  /// Resumes music when the app returns to foreground.
  Future<void> resumeMusic();

  /// Stops music.
  Future<void> stopMusic();

  /// Releases native audio players.
  Future<void> dispose();
}

/// Backend that does nothing (used in tests or when lifecycle is disabled).
final class SilentAudioBackend implements AudioBackend {
  /// Creates the silent backend.
  const SilentAudioBackend();

  @override
  Future<void> playSfx(String assetPath, double volume) async {}

  @override
  Future<void> playMusic(String assetPath, double volume) async {}

  @override
  Future<void> setMusicVolume(double volume) async {}

  @override
  Future<void> pauseMusic() async {}

  @override
  Future<void> resumeMusic() async {}

  @override
  Future<void> stopMusic() async {}

  @override
  Future<void> dispose() async {}
}

/// Allocates SFX playback voices in round-robin order.
///
/// A voice is reused only after every voice in the pool has been selected once.
/// When the pool is full, the oldest selected voice is the next one eligible
/// for reuse.
final class SfxVoiceAllocator {
  /// Creates an allocator with [voiceCount] independent playback voices.
  SfxVoiceAllocator({required this.voiceCount}) : _nextVoice = 0 {
    if (voiceCount < 1) {
      throw ArgumentError.value(voiceCount, 'voiceCount', 'Must be positive.');
    }
  }

  /// Number of independently addressable SFX voices.
  final int voiceCount;
  int _nextVoice;

  /// Returns the next voice index.
  int acquire() {
    final voice = _nextVoice;
    _nextVoice = (_nextVoice + 1) % voiceCount;
    return voice;
  }
}

/// `package:audioplayers` backed runtime audio player.
final class AudioplayersBackend implements AudioBackend {
  /// Creates one music player and a pool of low-latency SFX players.
  ///
  /// [sfxPlayer] remains available for compatibility with callers that inject
  /// a single player (primarily tests). Production uses four SFX voices unless
  /// an explicit [sfxPlayers] pool is supplied.
  factory AudioplayersBackend({
    AudioPlayer? musicPlayer,
    AudioPlayer? sfxPlayer,
    List<AudioPlayer>? sfxPlayers,
  }) {
    final voices =
        sfxPlayers ??
        (sfxPlayer != null
            ? <AudioPlayer>[sfxPlayer]
            : List<AudioPlayer>.generate(
                4,
                (index) =>
                    AudioPlayer(playerId: 'growcrafter_sfx_$index')
                      ..audioCache = AudioCache(prefix: 'game_assets/runtime/'),
              ));
    if (voices.isEmpty) {
      throw ArgumentError.value(sfxPlayers, 'sfxPlayers', 'Must not be empty.');
    }
    return AudioplayersBackend._(
      musicPlayer ??
          (AudioPlayer(playerId: 'growcrafter_music')
            ..audioCache = AudioCache(prefix: 'game_assets/runtime/')),
      voices,
    );
  }

  AudioplayersBackend._(this._musicPlayer, this._sfxPlayers)
    : _sfxVoiceAllocator = SfxVoiceAllocator(voiceCount: _sfxPlayers.length);

  final AudioPlayer _musicPlayer;
  final List<AudioPlayer> _sfxPlayers;
  final SfxVoiceAllocator _sfxVoiceAllocator;
  bool _musicPlaying = false;

  static String _toAssetSourcePath(String assetPath) =>
      assetPath.startsWith('game_assets/runtime/')
      ? assetPath.substring('game_assets/runtime/'.length)
      : assetPath;

  @override
  Future<void> playSfx(String assetPath, double volume) async {
    final player = _sfxPlayers[_sfxVoiceAllocator.acquire()];
    try {
      // Do not stop a different voice: short gameplay cues may overlap.
      // If every voice is occupied, round-robin reuse replaces the oldest.
      await player.play(
        AssetSource(_toAssetSourcePath(assetPath)),
        volume: volume.clamp(0.0, 1.0),
        mode: PlayerMode.lowLatency,
      );
    } on Object catch (_) {
      // Missing plugins or codecs must never interrupt gameplay.
    }
  }

  @override
  Future<void> playMusic(String assetPath, double volume) async {
    try {
      await _musicPlayer.setReleaseMode(ReleaseMode.loop);
      await _musicPlayer.play(
        AssetSource(_toAssetSourcePath(assetPath)),
        volume: volume.clamp(0.0, 1.0),
      );
      _musicPlaying = true;
    } on Object catch (_) {
      _musicPlaying = false;
    }
  }

  @override
  Future<void> setMusicVolume(double volume) async {
    try {
      await _musicPlayer.setVolume(volume.clamp(0.0, 1.0));
    } on Object catch (_) {}
  }

  @override
  Future<void> pauseMusic() async {
    if (!_musicPlaying) return;
    try {
      await _musicPlayer.pause();
    } on Object catch (_) {}
  }

  @override
  Future<void> resumeMusic() async {
    if (!_musicPlaying) return;
    try {
      await _musicPlayer.resume();
    } on Object catch (_) {}
  }

  @override
  Future<void> stopMusic() async {
    _musicPlaying = false;
    try {
      await _musicPlayer.stop();
    } on Object catch (_) {}
  }

  @override
  Future<void> dispose() async {
    for (final player in <AudioPlayer>{_musicPlayer, ..._sfxPlayers}) {
      try {
        await player.dispose();
      } on Object catch (_) {}
    }
  }
}

/// Central audio facade with independent music / SFX volumes.
///
/// Cues whose asset is not bundled (not yet approved) are skipped silently, so
/// the game degrades gracefully without fabricated audio.
class AudioService {
  /// Creates the service.
  AudioService({
    required AudioBackend backend,
    required Set<String> availableAssets,
    double musicVolume = 0.6,
    double sfxVolume = 0.8,
  }) : _backend = backend,
       _available = Set<String>.from(availableAssets),
       musicVolume = ValueNotifier(_clamp(musicVolume)),
       sfxVolume = ValueNotifier(_clamp(sfxVolume));

  final AudioBackend _backend;
  final Map<AudioCue, int> _cueRotations = <AudioCue, int>{};
  Set<String> _available;
  String? _currentMusicAsset;

  /// Music volume (0..1).
  final ValueNotifier<double> musicVolume;

  /// SFX volume (0..1).
  final ValueNotifier<double> sfxVolume;

  /// Currently started background music track, or null if stopped.
  String? get currentMusicAsset => _currentMusicAsset;

  /// Discovers approved `.ogg` files bundled under `game_assets/runtime/audio/`.
  static Future<Set<String>> discoverBundledAssets([
    AssetBundle? bundle,
  ]) async {
    try {
      final manifest = await AssetManifest.loadFromAssetBundle(
        bundle ?? rootBundle,
      );
      return manifest
          .listAssets()
          .where(
            (key) =>
                key.startsWith('game_assets/runtime/audio/') &&
                key.endsWith('.ogg'),
          )
          .toSet();
    } on Object catch (_) {
      return <String>{};
    }
  }

  /// Replaces the set of bundled runtime audio paths.
  void updateAvailableAssets(Set<String> assets) {
    _available = Set<String>.from(assets);
  }

  /// Returns the first sorted bundled music asset, if any.
  String? firstAvailableMusicAsset() {
    final tracks =
        _available
            .where(
              (path) => path.startsWith('game_assets/runtime/audio/music/'),
            )
            .toList()
          ..sort();
    return tracks.isEmpty ? null : tracks.first;
  }

  /// Resolves the first bundled asset path for [cue], or null when absent.
  String? resolveCuePath(AudioCue cue) {
    for (final path in cue.candidatePaths) {
      if (_available.contains(path)) return path;
    }
    return null;
  }

  /// Resolves an equipment loop without sending it through the SFX voice pool.
  String? resolveLoopCuePath(AudioLoopCue cue) =>
      _available.contains(cue.assetPath) ? cue.assetPath : null;

  /// Whether at least one asset candidate of [cue] is bundled.
  bool isAvailable(AudioCue cue) => resolveCuePath(cue) != null;

  /// Plays [cue] unless muted or missing.
  Future<void> play(AudioCue cue) async {
    final volume = sfxVolume.value;
    if (volume <= 0) return;
    final available = cue.candidatePaths
        .where(_available.contains)
        .toList(growable: false);
    if (available.isEmpty) return;
    final rotation = _cueRotations[cue] ?? 0;
    final path = available[rotation % available.length];
    _cueRotations[cue] = rotation + 1;
    await _backend.playSfx(path, volume);
  }

  /// Sets the SFX volume.
  void setSfxVolume(double value) => sfxVolume.value = _clamp(value);

  /// Sets the music volume and forwards it to the running track.
  Future<void> setMusicVolume(double value) async {
    musicVolume.value = _clamp(value);
    await _backend.setMusicVolume(musicVolume.value);
  }

  /// Starts looping background music if [assetPath] is bundled.
  Future<void> startMusic(String assetPath) async {
    if (!_available.contains(assetPath)) return;
    _currentMusicAsset = assetPath;
    await _backend.playMusic(assetPath, musicVolume.value);
  }

  /// Pauses running music while the app is backgrounded.
  Future<void> pauseMusic() => _backend.pauseMusic();

  /// Resumes music when returning to the foreground.
  Future<void> resumeMusic() async {
    if (_currentMusicAsset == null) return;
    await _backend.resumeMusic();
  }

  /// Stops music.
  Future<void> stopMusic() async {
    _currentMusicAsset = null;
    await _backend.stopMusic();
  }

  /// Releases notifiers and backend players.
  void dispose() {
    musicVolume.dispose();
    sfxVolume.dispose();
    unawaited(_backend.dispose());
  }

  static double _clamp(double v) => v.isNaN ? 0 : v.clamp(0.0, 1.0);
}
