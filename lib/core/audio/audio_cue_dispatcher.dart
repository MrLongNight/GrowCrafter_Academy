import 'package:growcrafter_academy/core/audio/audio_cue_manifest_bridge.dart';
import 'package:growcrafter_academy/core/audio/audio_service.dart';
import 'package:growcrafter_academy/core/audio/scene_audio_router.dart';

/// Pure Core identifiers for approved runtime SFX cues routed by
/// [SceneAudioRouter].
enum AudioCueTarget {
  /// Planting a seed in S04.
  plantSeed,

  /// Watering a plant in S04.
  waterSplash,

  /// Toggling a fan in S04.
  fanSwitch,

  /// Generic UI confirmation cue.
  uiConfirm,

  /// Generic UI error cue.
  uiError,

  /// Academy exam/stage completion cue.
  levelUp,
}

/// Dispatches routed scene cues only when their stable IDs are explicitly
/// included in the caller's approved allowlist.
///
/// A cue in `pending_approval` is not approved and therefore remains silent.
final class AudioCueDispatcher {
  /// Creates a cue dispatcher that forwards approved cues to [onPlayCue].
  AudioCueDispatcher({
    required Future<void> Function(AudioCueTarget cue) onPlayCue,
    required Set<String> approvedCueIds,
  }) : _onPlayCue = onPlayCue,
       _approvedCueIds = Set<String>.unmodifiable(approvedCueIds);

  /// Creates a dispatcher from a decoded runtime manifest and [AudioService].
  ///
  /// Only manifest entries with the exact `approved` status are dispatched.
  factory AudioCueDispatcher.fromManifest({
    required AudioService audioService,
    required Map<String, Object?> manifest,
  }) => AudioCueDispatcher.forAudioService(
    audioService: audioService,
    approvedCueIds: AudioCueManifestBridge.approvedCueIds(manifest),
  );

  /// Creates a dispatcher backed by [AudioService], including [OggAudioService].
  ///
  /// The service is called only after the manifest-derived allowlist passes.
  factory AudioCueDispatcher.forAudioService({
    required AudioService audioService,
    required Set<String> approvedCueIds,
  }) => AudioCueDispatcher(
    onPlayCue: (cue) async {
      await audioService.play(_assetPaths[cue]!, channel: AudioChannel.sfx);
    },
    approvedCueIds: approvedCueIds,
  );

  static const Map<AudioCueTarget, String> _assetPaths = {
    AudioCueTarget.plantSeed:
        'game_assets/runtime/audio/sfx/s04_seed_plant.ogg',
    AudioCueTarget.waterSplash: 'game_assets/runtime/audio/sfx/s04_water.ogg',
    AudioCueTarget.fanSwitch:
        'game_assets/runtime/audio/sfx/s04_fan_switch.ogg',
    AudioCueTarget.uiConfirm:
        'game_assets/runtime/audio/sfx/global_ui_button.ogg',
    AudioCueTarget.uiError: 'game_assets/runtime/audio/sfx/global_ui_error.ogg',
    AudioCueTarget.levelUp:
        'game_assets/runtime/audio/sfx/global_academy_pass.ogg',
  };

  final Future<void> Function(AudioCueTarget cue) _onPlayCue;
  final Set<String> _approvedCueIds;

  static const Map<String, AudioCueTarget> _audioCues = {
    's04.seed.plant': AudioCueTarget.plantSeed,
    's04.water': AudioCueTarget.waterSplash,
    's04.fan.switch': AudioCueTarget.fanSwitch,
    'global.ui.button': AudioCueTarget.uiConfirm,
    'global.ui.error': AudioCueTarget.uiError,
    'global.academy.pass': AudioCueTarget.levelUp,
  };

  /// Plays a scene/action cue when it is routed, mapped and explicitly allowed.
  ///
  /// Returns false for unmapped, unknown or not-yet-approved cues. In
  /// particular, callers must not put `pending_approval` IDs in the allowlist.
  Future<bool> dispatch({
    required String sceneFolderName,
    required SceneAudioAction action,
  }) async {
    final cueId = SceneAudioRouter.cueFor(sceneFolderName, action);
    if (cueId == null || !_approvedCueIds.contains(cueId)) return false;
    final cue = _audioCues[cueId];
    if (cue == null) return false;
    await _onPlayCue(cue);
    return true;
  }
}
