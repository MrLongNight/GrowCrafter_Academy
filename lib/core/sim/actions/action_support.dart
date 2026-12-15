import 'package:growcrafter_academy/core/sim/actions/action_context.dart';
// M8.7 integration: included in the unified formatting and quality check.
import 'package:growcrafter_academy/core/sim/actions/action_result.dart';
import 'package:growcrafter_academy/core/sim/equipment_setup.dart';
import 'package:growcrafter_academy/core/sim/plant_state.dart';
import 'package:growcrafter_academy/core/state/game_state.dart';
import 'package:growcrafter_academy/core/state/game_state_models.dart';

/// Shared validation and immutable state helpers for player actions.
abstract final class ActionSupport {
  /// Returns a rejection result, or null when the action may proceed.
  static ActionResult? validate({
    required GameState state,
    required ActionContext context,
    required String actionId,
    required String category,
  }) {
    if (actionId.trim().isEmpty) {
      return rejected(state, ActionFailure.invalidActionId);
    }
    if (state.journal.any(
      (entry) => entry is Map && entry['actionId'] == actionId,
    )) {
      return ActionResult(
        state: state,
        status: ActionStatus.duplicate,
        messageKey: ActionMessageKey.actionAlreadyApplied,
      );
    }
    if (!context.isAtHome(state)) {
      return rejected(
        state,
        context.hasValidJob(state)
            ? ActionFailure.playerAtWork
            : ActionFailure.jobScheduleUnavailable,
      );
    }
    if (!state.unlocks.categories.contains(category)) {
      return rejected(state, ActionFailure.categoryLocked);
    }
    return null;
  }

  /// Builds a typed rejection result without mutating [state].
  static ActionResult rejected(GameState state, ActionFailure failure) =>
      ActionResult(
        state: state,
        status: ActionStatus.rejected,
        failure: failure,
        messageKey: _messageKey(failure),
      );

  /// Returns whether an installed equipment item has [type].
  static bool hasEquipment(GameState state, String type) {
    final acceptedTypes = _equipmentTypeAliases[type] ?? {type};
    return state.room.equipment.items.values.any(
          (item) => acceptedTypes.contains(item.type),
        ) ||
        state.inventory.any(
          (entry) =>
              entry is Map &&
              (acceptedTypes.contains(entry['type']) ||
                  acceptedTypes.contains(entry['itemType'])) &&
              entry['quantity'] is int &&
              (entry['quantity'] as int) > 0,
        );
  }

  /// Returns whether inventory contains a positive quantity of [itemId].
  static bool hasInventoryItem(GameState state, String itemId) =>
      state.inventory.any(
        (entry) =>
            entry is Map &&
            (entry['itemId'] == itemId || entry['id'] == itemId) &&
            entry['quantity'] is int &&
            (entry['quantity'] as int) > 0,
      );

  /// Consumes one matching item from the immutable inventory.
  static List<Object?> consumeInventoryItem(
    List<Object?> inventory,
    String itemId,
  ) {
    final next = List<Object?>.from(inventory);
    final index = next.indexWhere(
      (entry) =>
          entry is Map &&
          (entry['itemId'] == itemId || entry['id'] == itemId) &&
          entry['quantity'] is int &&
          (entry['quantity'] as int) > 0,
    );
    if (index < 0) return next;
    final item = Map<String, Object?>.from(next[index]! as Map);
    final quantity = item['quantity']! as int;
    if (quantity == 1) {
      next.removeAt(index);
    } else {
      item['quantity'] = quantity - 1;
      next[index] = item;
    }
    return next;
  }

  /// Records a unique action identifier in the journal.
  static GameState record(
    GameState state,
    String actionId,
    String actionType,
    DateTime realNowUtc, {
    List<PlantState>? plants,
    List<Object?>? inventory,
    RoomState? room,
    List<Object?>? harvests,
  }) {
    final journal = [
      ...state.journal,
      <String, Object?>{
        'actionId': actionId,
        'actionType': actionType,
        'atUtc': realNowUtc.toUtc().toIso8601String(),
      },
    ];
    return state.copyWith(
      plants: plants,
      inventory: inventory,
      room: room,
      harvests: harvests,
      journal: journal,
    );
  }

  /// Replaces one installed equipment item immutably.
  static EquipmentSetup replaceEquipment(
    EquipmentSetup setup,
    EquipmentItemState replacement,
  ) {
    final items = Map<String, EquipmentItemState>.from(setup.items)
      ..[replacement.id] = replacement;
    return EquipmentSetup(items: items);
  }

  static ActionMessageKey _messageKey(
    ActionFailure failure,
  ) => switch (failure) {
    ActionFailure.invalidActionId => ActionMessageKey.actionInvalidId,
    ActionFailure.playerAtWork => ActionMessageKey.actionPlayerAtWork,
    ActionFailure.jobScheduleUnavailable =>
      ActionMessageKey.actionJobScheduleUnavailable,
    ActionFailure.equipmentMissing => ActionMessageKey.actionEquipmentMissing,
    ActionFailure.categoryLocked => ActionMessageKey.actionCategoryLocked,
    ActionFailure.invalidAmount => ActionMessageKey.actionInvalidAmount,
    ActionFailure.plantNotFound => ActionMessageKey.actionPlantNotFound,
    ActionFailure.plantNotReady => ActionMessageKey.actionPlantNotReady,
    ActionFailure.plantNotDead => ActionMessageKey.actionPlantNotDead,
    ActionFailure.plantLimitReached => ActionMessageKey.actionPlantLimitReached,
    ActionFailure.slotUnavailable => ActionMessageKey.actionSlotUnavailable,
    ActionFailure.strainNotApproved => ActionMessageKey.actionStrainNotApproved,
    ActionFailure.itemUnavailable => ActionMessageKey.actionItemUnavailable,
  };
}

const Map<String, Set<String>> _equipmentTypeAliases = {
  'pot': {'pot', 'fabric_pot'},
  'wateringCan': {'wateringCan', 'watering_can'},
  'ledLamp': {'ledLamp', 'led_lamp'},
  'exhaustFan': {'exhaustFan', 'exhaust_fan'},
  'circulationFan': {'circulationFan', 'circulation_fan'},
  'shears': {'shears', 'pruning_scissors'},
};
Formatted 1 file (0 changed) in 0.01 seconds.
