import 'package:growcrafter_academy/app/audio_service.dart';
import 'package:growcrafter_academy/core/audio/scene_audio_router.dart';

/// Dispatches routed scene cues only when their stable IDs are explicitly
/// included in the caller's approved allowlist.
///
/// A cue in `pending_approval` is not approved and therefore remains silent.
final class AudioCueDispatcher {
  AudioCueDispatcher({
    required AudioService audioService,
    required Set<String> approvedCueIds,
  }) : _audioService = audioService,
       _approvedCueIds = Set<String>.unmodifiable(approvedCueIds);

  final AudioService _audioService;
  final Set<String> _approvedCueIds;

  static const Map<String, AudioCue> _audioCues = {
    's04.seed.plant': AudioCue.plantSeed,
    's04.water': AudioCue.waterSplash,
    's04.fan.switch': AudioCue.fanSwitch,
    'global.ui.button': AudioCue.uiConfirm,
    'global.ui.error': AudioCue.uiError,
    'global.academy.pass': AudioCue.levelUp,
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
    await _audioService.play(cue);
    return true;
  }
}
