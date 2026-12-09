import 'package:growcrafter_academy/core/events/game_event.dart';
import 'package:growcrafter_academy/core/state/game_state.dart';

/// Result state of a player action.
enum ActionStatus {

  /// Action changed the game state.
  success,


  /// Action identifier was already applied.
  duplicate,


  /// Action was rejected without changing the state.
  rejected,
}

/// Stable failure reasons returned by the simulation core.
enum ActionFailure {

  /// Stable identifier for invalid action id.
  invalidActionId,

  /// Stable identifier for player at work.
  playerAtWork,

  /// Stable identifier for job schedule unavailable.
  jobScheduleUnavailable,

  /// Stable identifier for equipment missing.
  equipmentMissing,

  /// Stable identifier for category locked.
  categoryLocked,

  /// Stable identifier for invalid amount.
  invalidAmount,

  /// Stable identifier for plant not found.
  plantNotFound,

  /// Stable identifier for plant not ready.
  plantNotReady,

  /// Stable identifier for plant not dead.
  plantNotDead,

  /// Stable identifier for plant limit reached.
  plantLimitReached,

  /// Stable identifier for slot unavailable.
  slotUnavailable,

  /// Stable identifier for strain not approved.
  strainNotApproved,

  /// Stable identifier for item unavailable.
  itemUnavailable,
}

/// Localization keys for player-action feedback.
enum ActionMessageKey {

  /// Stable identifier for action succeeded.
  actionSucceeded,

  /// Stable identifier for action already applied.
  actionAlreadyApplied,

  /// Stable identifier for action invalid id.
  actionInvalidId,

  /// Stable identifier for action player at work.
  actionPlayerAtWork,

  /// Stable identifier for action job schedule unavailable.
  actionJobScheduleUnavailable,

  /// Stable identifier for action equipment missing.
  actionEquipmentMissing,

  /// Stable identifier for action category locked.
  actionCategoryLocked,

  /// Stable identifier for action invalid amount.
  actionInvalidAmount,

  /// Stable identifier for action plant not found.
  actionPlantNotFound,

  /// Stable identifier for action plant not ready.
  actionPlantNotReady,

  /// Stable identifier for action plant not dead.
  actionPlantNotDead,

  /// Stable identifier for action plant limit reached.
  actionPlantLimitReached,

  /// Stable identifier for action slot unavailable.
  actionSlotUnavailable,

  /// Stable identifier for action strain not approved.
  actionStrainNotApproved,

  /// Stable identifier for action item unavailable.
  actionItemUnavailable,
}

/// Immutable result; the caller adopts [state] only after success.
final class ActionResult {
  /// Creates an action result.
  ActionResult({
    required this.state,
    required this.status,
    required this.messageKey,
    this.failure,
    List<GameEvent> events = const [],
  }) : events = List<GameEvent>.unmodifiable(events);

  /// New state, or the unchanged input state after a rejected/duplicate action.
  final GameState state;

  /// Outcome of the requested action.
  final ActionStatus status;

  /// Stable localization key for the UI.
  final ActionMessageKey messageKey;

  /// Typed rejection reason, or null when the action was accepted.
  final ActionFailure? failure;

  /// Typed domain events emitted by the action.
  final List<GameEvent> events;

  /// Whether this action changed the state successfully.
  bool get succeeded => status == ActionStatus.success;
}
