import 'package:growcrafter_academy/core/sim/actions/action_context.dart';
import 'package:growcrafter_academy/core/sim/actions/action_result.dart';
import 'package:growcrafter_academy/core/sim/actions/care_actions.dart';
import 'package:growcrafter_academy/core/sim/actions/equipment_actions.dart';
import 'package:growcrafter_academy/core/sim/actions/plant_actions.dart';
import 'package:growcrafter_academy/core/sim/genetics/strain_def.dart';
import 'package:growcrafter_academy/core/sim/plant_state.dart';
import 'package:growcrafter_academy/core/state/game_state.dart';

/// Public façade for immutable, validated player actions.
abstract final class PlayerActions {
  /// Waters one plant.
  static ActionResult water({
    required GameState state,
    required ActionContext context,
    required String actionId,
    required String plantId,
    required double amountMilliliters,
  }) => CareActions.water(
    state: state,
    context: context,
    actionId: actionId,
    plantId: plantId,
    amountMilliliters: amountMilliliters,
  );

  /// Feeds one plant and consumes one fertilizer item.
  static ActionResult feed({
    required GameState state,
    required ActionContext context,
    required String actionId,
    required String plantId,
    required String fertilizerId,
    required double nutrientPoints,
  }) => CareActions.feed(
    state: state,
    context: context,
    actionId: actionId,
    plantId: plantId,
    fertilizerId: fertilizerId,
    nutrientPoints: nutrientPoints,
  );

  /// Updates the timer schedule.
  static ActionResult setLightSchedule({
    required GameState state,
    required ActionContext context,
    required String actionId,
    required int onHour,
    required int offHour,
  }) => EquipmentActions.setLightSchedule(
    state: state,
    context: context,
    actionId: actionId,
    onHour: onHour,
    offHour: offHour,
  );

  /// Updates LED lamp distance.
  static ActionResult setLampHeight({
    required GameState state,
    required ActionContext context,
    required String actionId,
    required double distanceCentimeters,
  }) => EquipmentActions.setLampHeight(
    state: state,
    context: context,
    actionId: actionId,
    distanceCentimeters: distanceCentimeters,
  );

  /// Updates exhaust or circulation fan speed.
  static ActionResult setFan({
    required GameState state,
    required ActionContext context,
    required String actionId,
    required String equipmentId,
    required double speed,
  }) => EquipmentActions.setFan(
    state: state,
    context: context,
    actionId: actionId,
    equipmentId: equipmentId,
    speed: speed,
  );

  /// Plants one approved seed into a free slot.
  static ActionResult plantSeed({
    required GameState state,
    required ActionContext context,
    required String actionId,
    required int slot,
    required String seedId,
    required StrainDef strain,
    required double potSizeLiters,
    required SubstrateType substrate,
  }) => PlantActions.plantSeed(
    state: state,
    context: context,
    actionId: actionId,
    slot: slot,
    seedId: seedId,
    strain: strain,
    potSizeLiters: potSizeLiters,
    substrate: substrate,
  );

  /// Harvests a ripe plant into a pending M4 calculation record.
  static ActionResult harvest({
    required GameState state,
    required ActionContext context,
    required String actionId,
    required String plantId,
  }) => PlantActions.harvest(
    state: state,
    context: context,
    actionId: actionId,
    plantId: plantId,
  );

  /// Removes a dead plant from its slot.
  static ActionResult removeDeadPlant({
    required GameState state,
    required ActionContext context,
    required String actionId,
    required String plantId,
  }) => PlantActions.removeDeadPlant(
    state: state,
    context: context,
    actionId: actionId,
    plantId: plantId,
  );
}
