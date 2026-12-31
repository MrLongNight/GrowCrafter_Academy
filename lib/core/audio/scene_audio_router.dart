import 'package:growcrafter_academy/game/scene_manager.dart';

/// Gameplay events that may request a sound cue.
enum SceneAudioAction {
  plant,
  water,
  harvest,
  purchase,
  examPass,
  alert,
}

/// Resolves gameplay events to the stable cue IDs in AUDIO_NEEDS_MATRIX.
///
/// A null result means that the matrix has no P0 cue for this exact
/// scene/action pair; callers must not substitute an unrelated sound.
abstract final class SceneAudioRouter {
  static const Map<SceneId, Map<SceneAudioAction, String>> _routes = {
    SceneId.s01Growshop: {
      SceneAudioAction.purchase: 's01.shop.transaction',
      SceneAudioAction.alert: 'global.ui.error',
    },
    SceneId.s02Seedshop: {
      SceneAudioAction.purchase: 's02.purchase',
    },
    SceneId.s04SchlafzimmerGrowzelt: {
      SceneAudioAction.plant: 's04.seed.plant',
      SceneAudioAction.water: 's04.water',
    },
    SceneId.s09JobLager: {
      SceneAudioAction.purchase: 'global.ui.button',
      SceneAudioAction.alert: 'global.ui.error',
    },
    SceneId.s10Entsorgung: {
      SceneAudioAction.harvest: 's04.curing.workflow',
      SceneAudioAction.alert: 'global.ui.error',
    },
  };

  /// Returns the matrix cue for [scene] and [action], or null if unmapped.
  static String? cueFor(SceneId scene, SceneAudioAction action) =>
      _routes[scene]?[action];

  /// Returns every scene/action route, keyed by its stable scene and action.
  static Map<SceneId, Map<SceneAudioAction, String>> get routes =>
      _routes;
}
