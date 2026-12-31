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
