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

/// Stable mapping for the existing MVP world-stage hotspot inventory.
/// Keep target IDs aligned with the corresponding WalkerHotspot.id values.
/// World routing remains owned by WORLD-03; this catalog lets the shared
/// WalkerCharacter dispatch the same event contract without changing scenes.
abstract final class GameplayInteractionCatalog {
  static final Map<String, GameplayInteraction> _worldHotspots =
      Map<String, GameplayInteraction>.unmodifiable({
        'tablet-academy': const GameplayInteraction(
          actionId: 'academy.open',
          targetId: 'tablet-academy',
          sceneId: 'S03_wohnzimmer',
          resultId: 'academy.open',
          audioEventId: 'ui.confirm',
          characterAnimationActionId: 'inspect',
        ),
        'notebook-journal': const GameplayInteraction(
          actionId: 'journal.open',
          targetId: 'notebook-journal',
          sceneId: 'S03_wohnzimmer',
          resultId: 'journal.open',
          audioEventId: 'ui.confirm',
          characterAnimationActionId: 'inspect',
        ),
        'bedroom-door': const GameplayInteraction(
          actionId: 'world.open_grow_room',
          targetId: 'bedroom-door',
          sceneId: 'S03_wohnzimmer',
          resultId: 'scene.open_grow_room',
        ),
        'apartment-door': const GameplayInteraction(
          actionId: 'world.open_map',
          targetId: 'apartment-door',
          sceneId: 'S03_wohnzimmer',
          resultId: 'map.open',
          characterAnimationActionId: 'turn',
        ),
        'start-shift': const GameplayInteraction(
          actionId: 'job.start_shift',
          targetId: 'start-shift',
          sceneId: 'S09_job_lager',
          requirementIds: ['job.unlocked'],
          resultId: 'job.shift_started',
          saveMutationId: 'job.start_shift',
          audioEventId: 'ui.confirm',
          characterAnimationActionId: 'use_tool',
        ),
        'dispose-surplus': const GameplayInteraction(
          actionId: 'inventory.dispose_surplus',
          targetId: 'dispose-surplus',
          sceneId: 'S10_entsorgung',
          requirementIds: ['inventory.surplus_available'],
          resultId: 'wallet.credited',
          saveMutationId: 'wallet.credit_surplus',
          audioEventId: 'ui.confirm',
          characterAnimationActionId: 'use_tool',
        ),
      });

  /// Stable IDs for the current MVP world-stage hotspot inventory.
  static Iterable<String> get worldHotspotIds => _worldHotspots.keys;

  /// Resolves an existing world hotspot to its cross-system event contract.
  static GameplayInteraction? forHotspotId(String hotspotId) =>
      _worldHotspots[hotspotId];
}
