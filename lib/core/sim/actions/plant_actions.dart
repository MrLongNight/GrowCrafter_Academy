import 'package:collection/collection.dart';
import 'package:growcrafter_academy/core/config/plant_config.dart';
import 'package:growcrafter_academy/core/legal/cang_rules.dart';
import 'package:growcrafter_academy/core/random/seeded_rng.dart';
import 'package:growcrafter_academy/core/sim/actions/action_context.dart';
import 'package:growcrafter_academy/core/sim/climate/climate_equipment.dart';
import 'package:growcrafter_academy/core/sim/actions/action_result.dart';
import 'package:growcrafter_academy/core/sim/actions/action_support.dart';
import 'package:growcrafter_academy/core/sim/genetics/phenotype.dart';
import 'package:growcrafter_academy/core/sim/genetics/strain_def.dart';
import 'package:growcrafter_academy/core/sim/plant_state.dart';
import 'package:growcrafter_academy/core/state/game_state.dart';
import 'package:growcrafter_academy/core/time/sim_clock.dart';

/// Planting, harvesting and removal actions.
abstract final class PlantActions {
  /// Plants one approved seed into a free room slot.
  static ActionResult plantSeed({
    required GameState state,
    required ActionContext context,
    required String actionId,
    required int slot,
    required String seedId,
    required StrainDef strain,
    required double potSizeLiters,
    required SubstrateType substrate,
  }) {
    final validation = ActionSupport.validate(
      state: state,
      context: context,
      actionId: actionId,
      category: 'genetics',
    );
    if (validation != null) return validation;
    if (strain.status != StrainReviewStatus.approved ||
        strain.type == StrainType.regular) {
      return ActionSupport.rejected(state, ActionFailure.strainNotApproved);
    }
    final living = state.plants
        .where((plant) => plant.health > 0 && plant.rootHealth > 0)
        .length;
    if (living >= maximumLivingPlants) {
      return ActionSupport.rejected(state, ActionFailure.plantLimitReached);
    }
    if (slot < 0 ||
        slot >= state.room.plantSlots ||
        slot >= maximumLivingPlants) {
      return ActionSupport.rejected(state, ActionFailure.slotUnavailable);
    }
    if (state.room.tent == null || !ActionSupport.hasEquipment(state, 'pot')) {
      return ActionSupport.rejected(state, ActionFailure.equipmentMissing);
    }
    if (!potSizeLiters.isFinite ||
        potSizeLiters < 1 ||
        potSizeLiters > 50 ||
        seedId.trim().isEmpty) {
      return ActionSupport.rejected(state, ActionFailure.invalidAmount);
    }
    if (!ActionSupport.hasInventoryItem(state, seedId)) {
      return ActionSupport.rejected(state, ActionFailure.itemUnavailable);
    }
    final occupied = state.plants.any((plant) => plant.slotIndex == slot);
    if (occupied) {
      return ActionSupport.rejected(state, ActionFailure.slotUnavailable);
    }
    final rng = SeededRng.fromJson(state.rng);
    final phenotype = Phenotype.generate(strain, rng, seedId: seedId);
    final initialNutrients = substrate == SubstrateType.preFertilized
        ? plantPreFertilizedSubstrateInitialNutrients
        : plantLightSubstrateInitialNutrients;
    final plant = PlantState(
      id: 'plant-$seedId',
      strainId: strain.id,
      phenotype: phenotype.toJson(),
      stage: PlantStage.seed,
      ageSimSeconds: 0,
      size: 0.05,
      moisture: 55,
      nutrients: initialNutrients,
      health: 100,
      stress: 0,
      potSizeLiters: potSizeLiters,
      rootHealth: 100,
      substratePh: 6.3,
      substrateType: substrate,
      slotIndex: slot,
      careStats: const {'stageStartedAtSeconds': 0},
    );
    final next = ActionSupport.record(
      state,
      actionId,
      'plantSeed',
      context.realNowUtc,
      plants: [...state.plants, plant],
      inventory: ActionSupport.consumeInventoryItem(state.inventory, seedId),
    );
    return ActionResult(
      state: next,
      status: ActionStatus.success,
      messageKey: ActionMessageKey.actionSucceeded,
    );
  }

  /// Converts a ripe plant into a pending harvest record.
  static ActionResult harvest({
    required GameState state,
    required ActionContext context,
    required String actionId,
    required String plantId,
  }) {
    final validation = ActionSupport.validate(
      state: state,
      context: context,
      actionId: actionId,
      category: 'harvest',
    );
    if (validation != null) return validation;
    if (!ActionSupport.hasEquipment(state, 'shears')) {
      return ActionSupport.rejected(state, ActionFailure.equipmentMissing);
    }
    final plant = state.plants.where((item) => item.id == plantId).firstOrNull;
    if (plant == null) {
      return ActionSupport.rejected(state, ActionFailure.plantNotFound);
    }
    if (plant.stage != PlantStage.ripe) {
      return ActionSupport.rejected(state, ActionFailure.plantNotReady);
    }
    final timer = state.room.equipment.items.values.firstWhereOrNull(
      (item) => item.type == 'timer',
    );
    final onHour = timer?.attributes['onHour'];
    final offHour = timer?.attributes['offHour'];
    final validTimer = onHour is int &&
        offHour is int &&
        onHour >= 0 &&
        onHour < 24 &&
        offHour >= 0 &&
        offHour < 24 &&
        onHour != offHour;
    final dailyLightHours = validTimer
        ? (offHour as int - onHour as int + 24) % 24
        : ClimateEquipmentSetup.basic.timer.hoursOn;
    final simSeconds =
        SimClock.fromState(state.sim).simNow.millisecondsSinceEpoch ~/ 1000;
    final basicEquipment = ClimateEquipmentSetup.basic;
    final harvest = <String, Object?>{
      'id': 'harvest-$plantId',
      'plantId': plantId,
      'strainId': plant.strainId,
      'harvestedAtUtc': context.realNowUtc.toUtc().toIso8601String(),
      'harvestedAtSimSeconds': simSeconds,
      'plantSnapshot': plant.toJson(),
      'plantCount': state.plants.length,
      'lampPowerWatts': basicEquipment.lamp.powerWatts,
      'lampEfficiency': basicEquipment.lamp.efficiency,
      'dailyLightHours': dailyLightHours,
      'coverageFraction': 0.8,
      'dryWeightGrams': null,
      'qualityScore': null,
      'status': 'pendingCalculation',
    };
    final next = ActionSupport.record(
      state,
      actionId,
      'harvest',
      context.realNowUtc,
      plants: state.plants.where((item) => item.id != plantId).toList(),
      harvests: [...state.harvests, harvest],
    );
    return ActionResult(
      state: next,
      status: ActionStatus.success,
      messageKey: ActionMessageKey.actionSucceeded,
    );
  }

  /// Removes a dead plant and frees its occupied slot.
  static ActionResult removeDeadPlant({
    required GameState state,
    required ActionContext context,
    required String actionId,
    required String plantId,
  }) {
    final validation = ActionSupport.validate(
      state: state,
      context: context,
      actionId: actionId,
      category: 'genetics',
    );
    if (validation != null) return validation;
    if (!ActionSupport.hasEquipment(state, 'shears')) {
      return ActionSupport.rejected(state, ActionFailure.equipmentMissing);
    }
    final plant = state.plants.where((item) => item.id == plantId).firstOrNull;
    if (plant == null) {
      return ActionSupport.rejected(state, ActionFailure.plantNotFound);
    }
    if (plant.health > 0 && plant.rootHealth > 0) {
      return ActionSupport.rejected(state, ActionFailure.plantNotDead);
    }
    final next = ActionSupport.record(
      state,
      actionId,
      'removeDeadPlant',
      context.realNowUtc,
      plants: state.plants.where((item) => item.id != plantId).toList(),
    );
    return ActionResult(
      state: next,
      status: ActionStatus.success,
      messageKey: ActionMessageKey.actionSucceeded,
    );
  }
}
