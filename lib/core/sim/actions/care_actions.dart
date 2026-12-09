import 'package:growcrafter_academy/core/sim/actions/action_context.dart';
import 'package:growcrafter_academy/core/sim/actions/action_result.dart';
import 'package:growcrafter_academy/core/sim/actions/action_support.dart';
import 'package:growcrafter_academy/core/sim/plant_state.dart';
import 'package:growcrafter_academy/core/state/game_state.dart';

/// Watering and nutrition actions.
abstract final class CareActions {
  /// Applies a watering amount to one living plant.
  static ActionResult water({
    required GameState state,
    required ActionContext context,
    required String actionId,
    required String plantId,
    required double amountMilliliters,
  }) {
    final validation = ActionSupport.validate(
      state: state,
      context: context,
      actionId: actionId,
      category: 'watering',
    );
    if (validation != null) return validation;
    if (!ActionSupport.hasEquipment(state, 'wateringCan')) {
      return ActionSupport.rejected(state, ActionFailure.equipmentMissing);
    }
    if (!amountMilliliters.isFinite ||
        amountMilliliters <= 0 ||
        amountMilliliters > 3000) {
      return ActionSupport.rejected(state, ActionFailure.invalidAmount);
    }
    final index = state.plants.indexWhere((plant) => plant.id == plantId);
    if (index < 0) {
      return ActionSupport.rejected(state, ActionFailure.plantNotFound);
    }
    final plant = state.plants[index];
    if (plant.health <= 0 || plant.rootHealth <= 0) {
      return ActionSupport.rejected(state, ActionFailure.plantNotFound);
    }
    final increase = amountMilliliters / (plant.potSizeLiters * 1000) * 100;
    final updatedPlant = plant.copyWith(
      moisture: (plant.moisture + increase).clamp(0, 100).toDouble(),
    );
    final plants = List<PlantState>.from(state.plants)..[index] = updatedPlant;
    final next = ActionSupport.record(
      state,
      actionId,
      'water',
      context.realNowUtc,
      plants: plants,
    );
    return ActionResult(
      state: next,
      status: ActionStatus.success,
      messageKey: ActionMessageKey.actionSucceeded,
    );
  }

  /// Applies one fertilizer dose and consumes one inventory item.
  static ActionResult feed({
    required GameState state,
    required ActionContext context,
    required String actionId,
    required String plantId,
    required String fertilizerId,
    required double nutrientPoints,
  }) {
    final validation = ActionSupport.validate(
      state: state,
      context: context,
      actionId: actionId,
      category: 'nutrients',
    );
    if (validation != null) return validation;
    if (!ActionSupport.hasInventoryItem(state, fertilizerId)) {
      return ActionSupport.rejected(state, ActionFailure.itemUnavailable);
    }
    if (!nutrientPoints.isFinite ||
        nutrientPoints <= 0 ||
        nutrientPoints > 50) {
      return ActionSupport.rejected(state, ActionFailure.invalidAmount);
    }
    final index = state.plants.indexWhere((plant) => plant.id == plantId);
    if (index < 0) {
      return ActionSupport.rejected(state, ActionFailure.plantNotFound);
    }
    final plant = state.plants[index];
    if (plant.health <= 0 || plant.rootHealth <= 0) {
      return ActionSupport.rejected(state, ActionFailure.plantNotFound);
    }
    final updatedPlant = plant.copyWith(
      nutrients: (plant.nutrients + nutrientPoints).clamp(0, 100).toDouble(),
    );
    final plants = List<PlantState>.from(state.plants)..[index] = updatedPlant;
    final inventory = _consumeItem(state.inventory, fertilizerId);
    final next = ActionSupport.record(
      state,
      actionId,
      'feed',
      context.realNowUtc,
      plants: plants,
      inventory: inventory,
    );
    return ActionResult(
      state: next,
      status: ActionStatus.success,
      messageKey: ActionMessageKey.actionSucceeded,
    );
  }
}

List<Object?> _consumeItem(List<Object?> inventory, String itemId) {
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
