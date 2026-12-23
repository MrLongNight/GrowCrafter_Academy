import 'package:growcrafter_academy/game/gameplay_interaction.dart';

/// A scene interaction and the stable target/action identifiers it represents.
final class InteractionDefinition {
  /// Adapts the shared walker event contract to this controller's definition.
  factory InteractionDefinition.fromGameplayInteraction(
    GameplayInteraction interaction,
  ) => InteractionDefinition(
    actionId: interaction.actionId,
    sceneId: interaction.sceneId,
    targetId: interaction.targetId,
    prerequisites: interaction.requirementIds,
    audioCueId: interaction.audioEventId,
    animationActionId: interaction.characterAnimationActionId,
  );
  /// Creates an interaction definition.
  const InteractionDefinition({
    required this.actionId,
    required this.sceneId,
    required this.targetId,
    this.prerequisites = const [],
    this.audioCueId,
    this.animationActionId,
  });

  /// Stable gameplay action identifier.
  final String actionId;

  /// Scene that owns the target.
  final String sceneId;

  /// Stable target identifier used by the movement layer.
  final String targetId;

  /// Runtime capability/equipment requirements.
  final List<String> prerequisites;

  /// Optional audio cue identifier.
  final String? audioCueId;

  /// Optional character animation action identifier.
  final String? animationActionId;
}

/// Coordinates target movement and ensures an action starts only on arrival.
final class InteractionController {
  /// Creates a controller with the scene's movement and action adapters.
  InteractionController({
    required Future<void> Function(InteractionDefinition definition)
    onWalkToTarget,
    required Future<void> Function(InteractionDefinition definition)
    onPerformAction,
    String? Function(InteractionDefinition definition)? lockedReasonFor,
    void Function()? onInteractionStarted,
    void Function(String reason)? onInteractionBlocked,
  }) : _onWalkToTarget = onWalkToTarget,
       _onPerformAction = onPerformAction,
       _lockedReasonFor = lockedReasonFor,
       _onInteractionStarted = onInteractionStarted,
       _onInteractionBlocked = onInteractionBlocked;

  final Future<void> Function(InteractionDefinition) _onWalkToTarget;
  final Future<void> Function(InteractionDefinition) _onPerformAction;
  final String? Function(InteractionDefinition)? _lockedReasonFor;
  final void Function()? _onInteractionStarted;
  final void Function(String)? _onInteractionBlocked;

  int _generation = 0;
  bool _isBusy = false;
  bool _disposed = false;

  /// Whether a walk/action sequence is currently running.
  bool get isBusy => _isBusy;

  /// Validates a [WalkerCharacter.onInteraction] event after its 3D walk.
  ///
  /// The corresponding [WalkerHotspot.onArrive] callback should then call
  /// [interactAfterArrival], avoiding a second movement adapter.
  bool acceptWalkerInteraction(GameplayInteraction interaction) {
    final definition = InteractionDefinition.fromGameplayInteraction(
      interaction,
    );
    if (_disposed || _isBusy || !interaction.isValid) return false;
    final lockedReason = _lockedReasonFor?.call(definition);
    if (lockedReason == null) return true;
    _onInteractionBlocked?.call(lockedReason);
    return false;
  }

  /// Starts an interaction using the controller's scene movement adapter.
  Future<bool> interact(InteractionDefinition definition) =>
      _run(definition, walkToTarget: true);

  /// Runs the action after [WalkerCharacter] has already reached its target.
  Future<bool> interactAfterArrival(InteractionDefinition definition) =>
      _run(definition, walkToTarget: false);

  Future<bool> _run(
    InteractionDefinition definition, {
    required bool walkToTarget,
  }) async {
    if (_disposed || _isBusy) return false;
    final lockedReason = _lockedReasonFor?.call(definition);
    if (lockedReason != null) {
      _onInteractionBlocked?.call(lockedReason);
      return false;
    }

    _isBusy = true;
    final generation = ++_generation;
    _onInteractionStarted?.call();
    try {
      if (walkToTarget) {
        await _onWalkToTarget(definition);
        if (!_isCurrent(generation)) return false;
      }
      await _onPerformAction(definition);
      return _isCurrent(generation);
    } finally {
      if (_isCurrent(generation)) _isBusy = false;
    }
  }

  /// Cancels an in-flight walk/action (for close, scene change or disposal).
  void cancel() {
    _generation++;
    _isBusy = false;
  }

  /// Prevents any future interactions after the owning screen is disposed.
  void dispose() {
    cancel();
    _disposed = true;
  }

  bool _isCurrent(int generation) =>
      !_disposed && generation == _generation;
}
