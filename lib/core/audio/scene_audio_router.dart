/// Gameplay events that may request a sound cue.
enum SceneAudioAction { plant, water, harvest, purchase, examPass, alert }

/// Resolves gameplay events to the stable cue IDs in AUDIO_NEEDS_MATRIX.
///
/// A null result means that the matrix has no P0 cue for this exact
/// scene/action pair; callers must not substitute an unrelated sound.
abstract final class SceneAudioRouter {
  static const Map<String, Map<SceneAudioAction, String>> _routes = {
    'S01_growshop': {
      SceneAudioAction.purchase: 's01.shop.transaction',
      SceneAudioAction.alert: 'global.ui.error',
    },
    'S02_seedshop': {SceneAudioAction.purchase: 's02.purchase'},
    'S04_schlafzimmer_growzelt': {
      SceneAudioAction.plant: 's04.seed.plant',
      SceneAudioAction.water: 's04.water',
    },
  };

  /// Returns the matrix cue for [scene] and [action], or null if unmapped.
  static String? cueFor(String sceneFolderName, SceneAudioAction action) =>
      _routes[sceneFolderName]?[action];

  /// Returns every scene/action route, keyed by its stable scene and action.
  static Map<String, Map<SceneAudioAction, String>> get routes => _routes;
}
