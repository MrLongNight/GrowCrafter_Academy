import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:growcrafter_academy/core/jobs/job_def.dart';
import 'package:growcrafter_academy/core/legal/cang_rules.dart';
import 'package:growcrafter_academy/core/random/seeded_rng.dart';
import 'package:growcrafter_academy/core/sim/actions/action_context.dart';
import 'package:growcrafter_academy/core/sim/actions/action_result.dart';
import 'package:growcrafter_academy/core/sim/actions/player_actions.dart';
import 'package:growcrafter_academy/core/sim/equipment_setup.dart';
import 'package:growcrafter_academy/core/sim/genetics/strain_catalog.dart';
import 'package:growcrafter_academy/core/sim/plant_state.dart';
import 'package:growcrafter_academy/core/state/game_state.dart';

void main() {
  final strain = StrainCatalog.fromJsonString(
    File('assets/data/strains.json').readAsStringSync(),
  ).availableForMvp.first;

  final home = ActionContext(
    realNowUtc: DateTime.utc(2026, 12, 9, 10),
    utcOffset: Duration.zero,
  );

  GameState createState({
    List<String> categories = const [],
    List<String> equipmentTypes = const [],
    Map<String, Map<String, Object?>> equipmentAttributes = const {},
    List<PlantState> plants = const [],
    List<Object?> inventory = const [],
    String? jobId,
  }) {
    final initial = GameState.initial(
      nowUtc: DateTime.utc(2026, 12, 9),
      rng: SeededRng(42),
    );
    final equipment = EquipmentSetup(
      items: {
        for (final type in equipmentTypes)
          type: EquipmentItemState(
            id: type,
            type: type,
            tier: 'basic',
            attributes: equipmentAttributes[type] ?? const {},
          ),
      },
    );
    return initial.copyWith(
      player: initial.player.copyWith(jobId: jobId),
      unlocks: initial.unlocks.copyWith(categories: categories),
      room: initial.room.copyWith(tent: 'starter_tent', equipment: equipment),
      plants: plants,
      inventory: inventory,
    );
  }

  PlantState plant({
    String id = 'plant-1',
    int slot = 0,
    PlantStage stage = PlantStage.vegetative,
    double moisture = 50,
    double nutrients = 45,
    double health = 100,
  }) => PlantState(
    id: id,
    strainId: strain.id,
    phenotype: const {},
    stage: stage,
    ageSimSeconds: 86400,
    size: 0.2,
    moisture: moisture,
    nutrients: nutrients,
    health: health,
    stress: 0,
    potSizeLiters: 10,
    slotIndex: slot,
    careStats: const {},
  );

  test('CanG thresholds and legal review date are centralized', () {
    expect(maximumPublicPossessionGrams, 25);
    expect(maximumResidencePossessionGrams, 50);
    expect(criminalResidencePossessionThresholdGrams, 60);
    expect(maximumLivingPlants, 3);
    expect(legalStatusDate, '2026-12-10');
  });

  test(
    'locked category and missing equipment reject without state changes',
    () {
      final locked = createState(plants: [plant()]);
      final lockedResult = PlayerActions.water(
        state: locked,
        context: home,
        actionId: 'locked-water',
        plantId: 'plant-1',
        amountMilliliters: 500,
      );
      expect(lockedResult.failure, ActionFailure.categoryLocked);
      expect(identical(lockedResult.state, locked), isTrue);

      final missingEquipment = createState(
        categories: ['watering'],
        plants: [plant()],
      );
      final equipmentResult = PlayerActions.water(
        state: missingEquipment,
        context: home,
        actionId: 'no-can',
        plantId: 'plant-1',
        amountMilliliters: 500,
      );
      expect(equipmentResult.failure, ActionFailure.equipmentMissing);
      expect(equipmentResult.state.plants.single.moisture, 50);
    },
  );

  test('missing selected job definition is rejected explicitly', () {
    final state = createState(
      categories: ['watering'],
      equipmentTypes: ['wateringCan'],
      plants: [plant()],
      jobId: 'missing-job',
    );
    final result = PlayerActions.water(
      state: state,
      context: home,
      actionId: 'job-missing',
      plantId: 'plant-1',
      amountMilliliters: 500,
    );

    expect(result.failure, ActionFailure.jobScheduleUnavailable);
    expect(result.messageKey, ActionMessageKey.actionJobScheduleUnavailable);
  });

  test(
    'fourth living plant is rejected with the legal learning message key',
    () {
      final state = createState(
        categories: ['genetics'],
        equipmentTypes: ['pot'],
        plants: [
          plant(),
          plant(id: 'plant-2', slot: 1),
          plant(id: 'plant-3', slot: 2),
        ],
        inventory: [
          {'itemId': 'seed-4', 'quantity': 1},
        ],
      );

      final result = PlayerActions.plantSeed(
        state: state,
        context: home,
        actionId: 'plant-four',
        slot: 0,
        seedId: 'seed-4',
        strain: strain,
        potSizeLiters: 10,
        substrate: SubstrateType.light,
      );

      expect(result.status, ActionStatus.rejected);
      expect(result.failure, ActionFailure.plantLimitReached);
      expect(result.messageKey, ActionMessageKey.actionPlantLimitReached);
      expect(identical(result.state, state), isTrue);
    },
  );

  test('action during a scheduled work shift is rejected', () {
    final state = createState(
      categories: ['watering'],
      equipmentTypes: ['wateringCan'],
      plants: [plant()],
      jobId: 'warehouse',
    );
    final workContext = ActionContext(
      realNowUtc: DateTime.utc(2026, 12, 9, 10),
      utcOffset: Duration.zero,
      currentJob: JobDef(
        id: 'warehouse',
        shiftStart: const Duration(hours: 9),
        shiftEnd: const Duration(hours: 17),
        payPerShift: 100,
      ),
    );

    final result = PlayerActions.water(
      state: state,
      context: workContext,
      actionId: 'water-at-work',
      plantId: 'plant-1',
      amountMilliliters: 500,
    );

    expect(result.failure, ActionFailure.playerAtWork);
    expect(result.messageKey, ActionMessageKey.actionPlayerAtWork);
    expect(result.state.plants.single.moisture, 50);
  });

  test('watering is plausible and duplicate action IDs are idempotent', () {
    final state = createState(
      categories: ['watering'],
      equipmentTypes: ['wateringCan'],
      plants: [plant()],
    );
    final first = PlayerActions.water(
      state: state,
      context: home,
      actionId: 'water-001',
      plantId: 'plant-1',
      amountMilliliters: 500,
    );
    final duplicate = PlayerActions.water(
      state: first.state,
      context: home,
      actionId: 'water-001',
      plantId: 'plant-1',
      amountMilliliters: 500,
    );

    expect(first.succeeded, isTrue);
    expect(first.state.plants.single.moisture, 55);
    expect(duplicate.status, ActionStatus.duplicate);
    expect(duplicate.state.plants.single.moisture, 55);
    expect(duplicate.state.journal, hasLength(1));
  });

  test('feeding consumes one fertilizer and updates nutrient reserve', () {
    final state = createState(
      categories: ['nutrients'],
      plants: [plant()],
      inventory: [
        {'itemId': 'fertilizer-basic', 'quantity': 2},
      ],
    );

    final result = PlayerActions.feed(
      state: state,
      context: home,
      actionId: 'feed-001',
      plantId: 'plant-1',
      fertilizerId: 'fertilizer-basic',
      nutrientPoints: 10,
    );

    expect(result.succeeded, isTrue);
    expect(result.state.plants.single.nutrients, 55);
    expect(
      (result.state.inventory.single! as Map<String, Object?>)['quantity'],
      1,
    );
  });

  test(
    'planting consumes a seed and persists phenotype, substrate and slot',
    () {
      final state = createState(
        categories: ['genetics'],
        equipmentTypes: ['pot'],
        inventory: [
          {'itemId': 'seed-001', 'quantity': 1},
        ],
      );

      final result = PlayerActions.plantSeed(
        state: state,
        context: home,
        actionId: 'plant-001',
        slot: 1,
        seedId: 'seed-001',
        strain: strain,
        potSizeLiters: 11,
        substrate: SubstrateType.preFertilized,
      );

      expect(result.succeeded, isTrue);
      expect(result.state.plants.single.slotIndex, 1);
      expect(
        result.state.plants.single.substrateType,
        SubstrateType.preFertilized,
      );
      expect(result.state.plants.single.nutrients, 75);
      expect(result.state.inventory, isEmpty);
    },
  );

  test('planting rejects invalid size, unavailable seed and occupied slot', () {
    final available = createState(
      categories: ['genetics'],
      equipmentTypes: ['pot'],
      inventory: [
        {'itemId': 'seed-available', 'quantity': 1},
      ],
    );

    final invalidSize = PlayerActions.plantSeed(
      state: available,
      context: home,
      actionId: 'plant-invalid-size',
      slot: 0,
      seedId: 'seed-available',
      strain: strain,
      potSizeLiters: 0,
      substrate: SubstrateType.light,
    );
    expect(invalidSize.failure, ActionFailure.invalidAmount);

    final missingSeed = PlayerActions.plantSeed(
      state: available,
      context: home,
      actionId: 'plant-missing-seed',
      slot: 0,
      seedId: 'seed-missing',
      strain: strain,
      potSizeLiters: 10,
      substrate: SubstrateType.light,
    );
    expect(missingSeed.failure, ActionFailure.itemUnavailable);

    final occupiedState = createState(
      categories: ['genetics'],
      equipmentTypes: ['pot'],
      plants: [plant(slot: 1)],
      inventory: [
        {'itemId': 'seed-occupied', 'quantity': 1},
      ],
    );
    final occupiedSlot = PlayerActions.plantSeed(
      state: occupiedState,
      context: home,
      actionId: 'plant-occupied-slot',
      slot: 1,
      seedId: 'seed-occupied',
      strain: strain,
      potSizeLiters: 10,
      substrate: SubstrateType.light,
    );
    expect(occupiedSlot.failure, ActionFailure.slotUnavailable);
  });

  test('equipment actions update the timer, lamp and fan immutably', () {
    final state = createState(
      categories: ['lighting', 'climate'],
      equipmentTypes: ['timer', 'ledLamp', 'exhaustFan'],
    );
    final schedule = PlayerActions.setLightSchedule(
      state: state,
      context: home,
      actionId: 'timer-001',
      onHour: 18,
      offHour: 6,
    );
    final lamp = PlayerActions.setLampHeight(
      state: schedule.state,
      context: home,
      actionId: 'lamp-001',
      distanceCentimeters: 45,
    );
    final fan = PlayerActions.setFan(
      state: lamp.state,
      context: home,
      actionId: 'fan-001',
      equipmentId: 'exhaustFan',
      speed: 0.75,
    );

    expect(schedule.succeeded, isTrue);
    expect(
      schedule.state.room.equipment.items['timer']?.attributes['onHour'],
      18,
    );
    expect(
      lamp
          .state
          .room
          .equipment
          .items['ledLamp']
          ?.attributes['distanceCentimeters'],
      45,
    );
    expect(
      fan.state.room.equipment.items['exhaustFan']?.attributes['speed'],
      0.75,
    );
    expect(state.room.equipment.items['timer']?.attributes, isEmpty);
  });

  test('canonical shop equipment IDs are accepted by player actions', () {
    final state = createState(
      categories: ['watering', 'lighting', 'climate'],
      equipmentTypes: ['watering_can', 'timer', 'led_lamp', 'exhaust_fan'],
      plants: [plant()],
    );

    final watered = PlayerActions.water(
      state: state,
      context: home,
      actionId: 'canonical-water',
      plantId: 'plant-1',
      amountMilliliters: 500,
    );
    final scheduled = PlayerActions.setLightSchedule(
      state: watered.state,
      context: home,
      actionId: 'canonical-timer',
      onHour: 18,
      offHour: 6,
    );
    final lamp = PlayerActions.setLampHeight(
      state: scheduled.state,
      context: home,
      actionId: 'canonical-lamp',
      distanceCentimeters: 45,
    );
    final fan = PlayerActions.setFan(
      state: lamp.state,
      context: home,
      actionId: 'canonical-fan',
      equipmentId: 'exhaust_fan',
      speed: 0.6,
    );

    expect(watered.succeeded, isTrue);
    expect(scheduled.succeeded, isTrue);
    expect(lamp.succeeded, isTrue);
    expect(fan.succeeded, isTrue);
    expect(
      fan
          .state
          .room
          .equipment
          .items['led_lamp']
          ?.attributes['distanceCentimeters'],
      45,
    );
    expect(
      fan.state.room.equipment.items['exhaust_fan']?.attributes['speed'],
      0.6,
    );
  });

  test('harvest rejects locked, unequipped, missing and unripe targets', () {
    final locked = PlayerActions.harvest(
      state: createState(
        equipmentTypes: ['shears'],
        plants: [plant(stage: PlantStage.ripe)],
      ),
      context: home,
      actionId: 'harvest-locked',
      plantId: 'plant-1',
    );
    final noShears = PlayerActions.harvest(
      state: createState(
        categories: ['harvest'],
        plants: [plant(stage: PlantStage.ripe)],
      ),
      context: home,
      actionId: 'harvest-no-shears',
      plantId: 'plant-1',
    );
    final missingPlant = PlayerActions.harvest(
      state: createState(
        categories: ['harvest'],
        equipmentTypes: ['shears'],
      ),
      context: home,
      actionId: 'harvest-missing',
      plantId: 'missing',
    );
    final unripe = PlayerActions.harvest(
      state: createState(
        categories: ['harvest'],
        equipmentTypes: ['shears'],
        plants: [plant()],
      ),
      context: home,
      actionId: 'harvest-unripe',
      plantId: 'plant-1',
    );

    expect(locked.failure, ActionFailure.categoryLocked);
    expect(noShears.failure, ActionFailure.equipmentMissing);
    expect(missingPlant.failure, ActionFailure.plantNotFound);
    expect(unripe.failure, ActionFailure.plantNotReady);
  });

  test('harvest uses a valid timer schedule to calculate light hours', () {
    final state = createState(
      categories: ['harvest'],
      equipmentTypes: ['shears', 'timer'],
      equipmentAttributes: {
        'timer': {'onHour': 18, 'offHour': 6},
      },
      plants: [plant(stage: PlantStage.ripe)],
    );

    final result = PlayerActions.harvest(
      state: state,
      context: home,
      actionId: 'harvest-timed',
      plantId: 'plant-1',
    );
    final record = result.state.harvests.single! as Map<String, Object?>;

    expect(result.succeeded, isTrue);
    expect(record['dailyLightHours'], 12);
  });

  test('harvest and dead-plant removal update state only when allowed', () {
    final harvestState = createState(
      categories: ['harvest'],
      equipmentTypes: ['shears'],
      plants: [plant(stage: PlantStage.ripe)],
    );
    final harvest = PlayerActions.harvest(
      state: harvestState,
      context: home,
      actionId: 'harvest-001',
      plantId: 'plant-1',
    );
    expect(harvest.succeeded, isTrue);
    expect(harvest.state.plants, isEmpty);
    expect(harvest.state.harvests, hasLength(1));
    final harvestRecord = harvest.state.harvests.single! as Map<String, Object?>;
    expect(harvestRecord['plantSnapshot'], isA<Map<String, Object?>>());
    expect(harvestRecord['harvestedAtSimSeconds'], isA<int>());
    expect(harvestRecord['dailyLightHours'], 18);
    expect(harvestRecord['plantCount'], 1);

    final deadState = createState(
      categories: ['genetics'],
      equipmentTypes: ['shears'],
      plants: [plant(health: 0)],
    );
    final removal = PlayerActions.removeDeadPlant(
      state: deadState,
      context: home,
      actionId: 'remove-001',
      plantId: 'plant-1',
    );
    expect(removal.succeeded, isTrue);
    expect(removal.state.plants, isEmpty);
  });
}
