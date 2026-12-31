/// Gameplay events that may request a sound cue.
enum SceneAudioAction {
  /// Planting a seed or placing a starter pot.
  plant,

  /// Watering an active plant.
  water,

  /// Harvesting a mature plant.
  harvest,

  /// Completing a shop purchase.
  purchase,

  /// Passing a unit quiz or stage exam.
  examPass,

  /// Raising a warning or validation alert.
  alert,
}

/// Resolves canonical scene IDs and gameplay events to `AUDIO_NEEDS_MATRIX`
/// cue IDs without importing UI or `lib/game/` layers into Core.
///
/// Pass `SceneId.folderName` (for example `'S01_growshop'`) from callers in
/// `lib/game/` or `lib/ui/`. A `null` result means the matrix has no P0 cue
/// for this exact scene/action pair; callers must not substitute an unrelated
/// sound.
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

  /// Returns the matrix cue for [sceneId] and [action], or `null` if unmapped.
  static String? cueFor(String sceneId, SceneAudioAction action) =>
      _routes[sceneId]?[action];

  /// Returns every scene/action route, keyed by canonical scene folder ID.
  static Map<String, Map<SceneAudioAction, String>> get routes => _routes;
}
