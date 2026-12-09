import 'package:growcrafter_academy/core/events/game_event.dart';
import 'package:growcrafter_academy/core/state/game_state.dart';

/// Result state of a player action.
enum ActionStatus { success, duplicate, rejected }

/// Stable failure reasons returned by the simulation core.
enum ActionFailure {
  invalidActionId,
  playerAtWork,
  jobScheduleUnavailable,
  equipmentMissing,
  categoryLocked,
  invalidAmount,
  plantNotFound,
  plantNotReady,
  plantNotDead,
  plantLimitReached,
  slotUnavailable,
  strainNotApproved,
  itemUnavailable,
}

/// Localization keys for player-action feedback.
enum ActionMessageKey {
  actionSucceeded,
  actionAlreadyApplied,
  actionInvalidId,
  actionPlayerAtWork,
  actionJobScheduleUnavailable,
  actionEquipmentMissing,
  actionCategoryLocked,
  actionInvalidAmount,
  actionPlantNotFound,
  actionPlantNotReady,
  actionPlantNotDead,
  actionPlantLimitReached,
  actionSlotUnavailable,
  actionStrainNotApproved,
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
