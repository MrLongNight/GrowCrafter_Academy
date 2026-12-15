import 'package:growcrafter_academy/core/sim/actions/action_context.dart';
// M8.7 integration: included in the unified formatting and quality check.
import 'package:growcrafter_academy/core/sim/actions/action_result.dart';
import 'package:growcrafter_academy/core/sim/actions/action_support.dart';
import 'package:growcrafter_academy/core/sim/equipment_setup.dart';
import 'package:growcrafter_academy/core/state/game_state.dart';

/// Equipment configuration actions.
abstract final class EquipmentActions {
  /// Changes the lamp's daily on/off hours.
  static ActionResult setLightSchedule({
    required GameState state,
    required ActionContext context,
    required String actionId,
    required int onHour,
    required int offHour,
  }) {
    final validation = ActionSupport.validate(
      state: state,
      context: context,
      actionId: actionId,
      category: 'lighting',
    );
    if (validation != null) return validation;
    if (onHour < 0 ||
        onHour > 23 ||
        offHour < 0 ||
        offHour > 23 ||
        onHour == offHour) {
      return ActionSupport.rejected(state, ActionFailure.invalidAmount);
    }
    final timer = _findEquipment(state, 'timer');
    if (timer == null) {
      return ActionSupport.rejected(state, ActionFailure.equipmentMissing);
    }
    final updated = EquipmentItemState(
      id: timer.id,
      type: timer.type,
      tier: timer.tier,
      attributes: {...timer.attributes, 'onHour': onHour, 'offHour': offHour},
      additionalFields: timer.additionalFields,
    );
    final room = state.room.copyWith(
      equipment: ActionSupport.replaceEquipment(state.room.equipment, updated),
    );
    final next = ActionSupport.record(
      state,
      actionId,
      'setLightSchedule',
      context.realNowUtc,
      room: room,
    );
    return ActionResult(
      state: next,
      status: ActionStatus.success,
      messageKey: ActionMessageKey.actionSucceeded,
    );
  }

  /// Changes the installed LED lamp height.
  static ActionResult setLampHeight({
    required GameState state,
    required ActionContext context,
    required String actionId,
    required double distanceCentimeters,
  }) {
    final validation = ActionSupport.validate(
      state: state,
      context: context,
      actionId: actionId,
      category: 'lighting',
    );
    if (validation != null) return validation;
    if (!distanceCentimeters.isFinite ||
        distanceCentimeters < 10 ||
        distanceCentimeters > 150) {
      return ActionSupport.rejected(state, ActionFailure.invalidAmount);
    }
    final lamp = _findEquipment(state, 'ledLamp');
    if (lamp == null) {
      return ActionSupport.rejected(state, ActionFailure.equipmentMissing);
    }
    final updated = EquipmentItemState(
      id: lamp.id,
      type: lamp.type,
      tier: lamp.tier,
      attributes: {
        ...lamp.attributes,
        'distanceCentimeters': distanceCentimeters,
      },
      additionalFields: lamp.additionalFields,
    );
    final room = state.room.copyWith(
      equipment: ActionSupport.replaceEquipment(state.room.equipment, updated),
    );
    final next = ActionSupport.record(
      state,
      actionId,
      'setLampHeight',
      context.realNowUtc,
      room: room,
    );
    return ActionResult(
      state: next,
      status: ActionStatus.success,
      messageKey: ActionMessageKey.actionSucceeded,
    );
  }

  /// Changes exhaust or circulation fan speed.
  static ActionResult setFan({
    required GameState state,
    required ActionContext context,
    required String actionId,
    required String equipmentId,
    required double speed,
  }) {
    final validation = ActionSupport.validate(
      state: state,
      context: context,
      actionId: actionId,
      category: 'climate',
    );
    if (validation != null) return validation;
    if (!speed.isFinite || speed < 0 || speed > 1) {
      return ActionSupport.rejected(state, ActionFailure.invalidAmount);
    }
    final fan = state.room.equipment.items[equipmentId];
    if (fan == null ||
        (!_matchesEquipmentType(fan.type, 'exhaustFan') &&
            !_matchesEquipmentType(fan.type, 'circulationFan'))) {
      return ActionSupport.rejected(state, ActionFailure.equipmentMissing);
    }
    final updated = EquipmentItemState(
      id: fan.id,
      type: fan.type,
      tier: fan.tier,
      attributes: {...fan.attributes, 'speed': speed},
      additionalFields: fan.additionalFields,
    );
    final room = state.room.copyWith(
      equipment: ActionSupport.replaceEquipment(state.room.equipment, updated),
    );
    final next = ActionSupport.record(
      state,
      actionId,
      'setFan',
      context.realNowUtc,
      room: room,
    );
    return ActionResult(
      state: next,
      status: ActionStatus.success,
      messageKey: ActionMessageKey.actionSucceeded,
    );
  }
}

EquipmentItemState? _findEquipment(GameState state, String type) {
  for (final item in state.room.equipment.items.values) {
    if (_matchesEquipmentType(item.type, type)) return item;
  }
  return null;
}

bool _matchesEquipmentType(String actual, String expected) {
  const aliases = <String, Set<String>>{
    'ledLamp': {'ledLamp', 'led_lamp'},
    'exhaustFan': {'exhaustFan', 'exhaust_fan'},
    'circulationFan': {'circulationFan', 'circulation_fan'},
  };
  return (aliases[expected] ?? {expected}).contains(actual);
}
Formatted 1 file (0 changed) in 0.01 seconds.
