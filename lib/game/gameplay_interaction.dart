/// Stable cross-system contract for a player-triggered gameplay interaction.
///
/// Scene widgets own hit testing and movement. Gameplay services own the
/// validation and state mutation. Audio and character animation are requested
/// through stable event/action identifiers; this type does not implement either.
final class GameplayInteraction {
  /// Creates an immutable interaction descriptor.
  const GameplayInteraction({
    required this.actionId,
    required this.targetId,
    required this.sceneId,
    this.requirementIds = const [],
    this.resultId,
    this.saveMutationId,
    this.audioEventId,
    this.characterAnimationActionId,
  });

  /// Stable verb identifier, e.g. `world.open_grow_room`.
  final String actionId;

  /// Stable hotspot/object identifier within the scene.
  final String targetId;

  /// Canonical scene folder ID, e.g. `S03_wohnzimmer`.
  final String sceneId;

  /// Stable prerequisite identifiers evaluated by the gameplay owner.
  final List<String> requirementIds;

  /// Optional result/event identifier emitted after a successful action.
  final String? resultId;

  /// Optional save mutation identifier handled by the gameplay owner.
  final String? saveMutationId;

  /// Optional AUDIO-02 cue identifier; no audio implementation is coupled here.
  final String? audioEventId;

  /// Optional CHAR-01 action identifier; no animation implementation is coupled.
  final String? characterAnimationActionId;

  /// Whether all required stable identifiers are present and non-empty.
  bool get isValid =>
      _hasText(actionId) &&
      _hasText(targetId) &&
      _hasText(sceneId) &&
      requirementIds.every(_hasText);

  static bool _hasText(String value) => value.trim().isNotEmpty;
}

