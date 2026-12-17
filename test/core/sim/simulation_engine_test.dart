import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:growcrafter_academy/core/journal/grow_journal.dart';
import 'package:growcrafter_academy/core/random/seeded_rng.dart';
import 'package:growcrafter_academy/core/sim/climate/tent_climate.dart';
import 'package:growcrafter_academy/core/sim/equipment_setup.dart';
import 'package:growcrafter_academy/core/sim/genetics/strain_catalog.dart';
import 'package:growcrafter_academy/core/sim/plant_state.dart';
import 'package:growcrafter_academy/core/sim/simulation_engine.dart';
import 'package:growcrafter_academy/core/state/game_state.dart';

void main() {
  test('one hour equals sixty one-minute advances across serialization', () {
    final start = DateTime.utc(2026, 12, 9);
    final initial = GameState.initial(nowUtc: start, rng: SeededRng(42))
        .copyWith(
          plants: [
            PlantState(
              id: 'plant-1',
              strainId: 'amber_drift',
              phenotype: const {},
              stage: PlantStage.vegetative,
              ageSimSeconds: 86400,
              size: 0.5,
              moisture: 60,
              nutrients: 60,
              health: 100,
              stress: 0,
              potSizeLiters: 10,
              slotIndex: 0,
              careStats: const {},
            ),
          ],
        );
    final catalog = StrainCatalog.fromJsonString(
      File('game_assets/runtime/data/strains.json').readAsStringSync(),
    );
    final engine = SimulationEngine(
      strains: {
        for (final strain in catalog.availableForMvp) strain.id: strain,
      },
    );

    final oneChunk = engine.advance(initial, const Duration(hours: 1));
    var minuteChunks = initial;
    for (var index = 0; index < 60; index++) {
      minuteChunks = engine
          .advance(minuteChunks, const Duration(minutes: 1))
          .state;
      minuteChunks = GameState.fromJson(minuteChunks.toJson());
    }

    expect(oneChunk.state.toJson(), minuteChunks.toJson());
    expect(oneChunk.events, isEmpty);
    expect(
      oneChunk.state.room.additionalFields['tentClimate'],
      isA<Map<String, Object?>>(),
    );
    expect(
      oneChunk.state.room.additionalFields['measuredClimate'],
      isA<Map<String, Object?>>(),
    );
  });

  test('retains a partial fixed step in the persisted accumulator', () {
    final start = DateTime.utc(2026, 12, 9);
    final initial = GameState.initial(nowUtc: start, rng: SeededRng(7));

    final result = const SimulationEngine().advance(
      initial,
      const Duration(seconds: 90),
    );

    expect(
      result.state.sim['nowUtc'],
      start.add(const Duration(minutes: 1)).toIso8601String(),
    );
    expect(
      result.state.sim['accumulatorMicros'],
      const Duration(seconds: 30).inMicroseconds,
    );
  });

  test('records and persists two environmental journal samples per day', () {
    final initial = GameState.initial(
      nowUtc: DateTime.utc(2026, 12, 9),
      rng: SeededRng(19),
    );

    final result = const SimulationEngine().advance(
      initial,
      const Duration(hours: 13),
    );
    final rawJournal = result.state.journal.single! as Map<String, Object?>;
    expect(rawJournal['recordType'], 'growJournal');
    final journal = GrowJournal.fromJson(rawJournal);

    expect(journal.samples, hasLength(2));
    expect(
      journal.samples.last.timeSeconds - journal.samples.first.timeSeconds,
      greaterThanOrEqualTo(const Duration(hours: 12).inSeconds),
    );
    final restored = GameState.fromJson(result.state.toJson());
    final restoredRecord = restored.journal.single! as Map<String, Object?>;
    expect(GrowJournal.fromJson(restoredRecord).samples, hasLength(2));
  });

  test('rejects negative elapsed simulation time', () {
    final state = GameState.initial(
      nowUtc: DateTime.utc(2026, 12, 9),
      rng: SeededRng(3),
    );

    expect(
      () =>
          const SimulationEngine().advance(state, const Duration(seconds: -1)),
      throwsArgumentError,
    );
  });

  test(
    'applies installed snake_case exhaust_fan and circulation_fan speeds',
    () {
      final start = DateTime.utc(2026, 12, 9, 12);
      final baseState = GameState.initial(nowUtc: start, rng: SeededRng(11));

      final highFlowState = baseState.copyWith(
        room: baseState.room.copyWith(
          tent: 'grow_tent',
          equipment: EquipmentSetup(
            items: {
              'exhaust_fan': EquipmentItemState(
                id: 'exhaust_fan',
                type: 'exhaust_fan',
                tier: 'basic',
                attributes: const {'speed': 1.0},
              ),
              'circulation_fan': EquipmentItemState(
                id: 'circulation_fan',
                type: 'circulation_fan',
                tier: 'basic',
                attributes: const {'speed': 1.0},
              ),
            },
          ),
        ),
      );
      final lowFlowState = baseState.copyWith(
        room: baseState.room.copyWith(
          tent: 'grow_tent',
          equipment: EquipmentSetup(
            items: {
              'exhaust_fan': EquipmentItemState(
                id: 'exhaust_fan',
                type: 'exhaust_fan',
                tier: 'basic',
                attributes: const {'speed': 0.1},
              ),
              'circulation_fan': EquipmentItemState(
                id: 'circulation_fan',
                type: 'circulation_fan',
                tier: 'basic',
                attributes: const {'speed': 0.0},
              ),
            },
          ),
        ),
      );

      final highClimate = TentClimate.fromJson(
        const SimulationEngine()
                .advance(highFlowState, const Duration(minutes: 1))
                .state
                .room
                .additionalFields['tentClimate']!
            as Map<String, Object?>,
      );
      final lowClimate = TentClimate.fromJson(
        const SimulationEngine()
                .advance(lowFlowState, const Duration(minutes: 1))
                .state
                .room
                .additionalFields['tentClimate']!
            as Map<String, Object?>,
      );

      expect(
        lowClimate.airExchangeEffectiveness,
        lessThan(highClimate.airExchangeEffectiveness),
      );
      expect(
        lowClimate.temperatureCelsius,
        greaterThan(highClimate.temperatureCelsius),
      );
    },
  );

  test(
    'applies installed timer, timer_switch and snake_case led_lamp attributes',
    () {
      final start = DateTime.utc(2026, 12, 9, 10);
      final catalog = StrainCatalog.fromJsonString(
        File('game_assets/runtime/data/strains.json').readAsStringSync(),
      );
      final engine = SimulationEngine(
        strains: {
          for (final strain in catalog.availableForMvp) strain.id: strain,
        },
      );
      final plant = PlantState(
        id: 'plant-1',
        strainId: 'amber_drift',
        phenotype: const {},
        stage: PlantStage.vegetative,
        ageSimSeconds: 86400,
        size: 0.5,
        moisture: 60,
        nutrients: 60,
        health: 100,
        stress: 0,
        potSizeLiters: 10,
        slotIndex: 0,
        careStats: const {},
      );
      final baseState = GameState.initial(
        nowUtc: start,
        rng: SeededRng(17),
      ).copyWith(plants: [plant]);

      final lampCloseState = baseState.copyWith(
        room: baseState.room.copyWith(
          tent: 'grow_tent',
          equipment: EquipmentSetup(
            items: {
              'timer': EquipmentItemState(
                id: 'timer',
                type: 'timer',
                tier: 'basic',
                attributes: const {'onHour': 6, 'offHour': 22},
              ),
              'led_lamp': EquipmentItemState(
                id: 'led_lamp',
                type: 'led_lamp',
                tier: 'basic',
                attributes: const {'distanceCentimeters': 15},
              ),
            },
          ),
        ),
      );
      final lampOffViaTimerSwitchState = baseState.copyWith(
        room: baseState.room.copyWith(
          tent: 'grow_tent',
          equipment: EquipmentSetup(
            items: {
              'timer': EquipmentItemState(
                id: 'timer',
                type: 'timer_switch',
                tier: 'basic',
                attributes: const {'onHour': 14, 'offHour': 22},
              ),
              'led_lamp': EquipmentItemState(
                id: 'led_lamp',
                type: 'led_lamp',
                tier: 'basic',
                attributes: const {'distanceCentimeters': 15},
              ),
            },
          ),
        ),
      );
      final lampFarState = baseState.copyWith(
        room: baseState.room.copyWith(
          tent: 'grow_tent',
          equipment: EquipmentSetup(
            items: {
              'timer': EquipmentItemState(
                id: 'timer',
                type: 'timer',
                tier: 'basic',
                attributes: const {'onHour': 6, 'offHour': 22},
              ),
              'led_lamp': EquipmentItemState(
                id: 'led_lamp',
                type: 'led_lamp',
                tier: 'basic',
                attributes: const {'distanceCentimeters': 120},
              ),
            },
          ),
        ),
      );

      final litResult = engine.advance(
        lampCloseState,
        const Duration(minutes: 30),
      );
      final darkResult = engine.advance(
        lampOffViaTimerSwitchState,
        const Duration(minutes: 30),
      );
      final farResult = engine.advance(
        lampFarState,
        const Duration(minutes: 30),
      );

      final litClimate = TentClimate.fromJson(
        litResult.state.room.additionalFields['tentClimate']!
            as Map<String, Object?>,
      );
      final darkClimate = TentClimate.fromJson(
        darkResult.state.room.additionalFields['tentClimate']!
            as Map<String, Object?>,
      );

      expect(
        litClimate.temperatureCelsius,
        greaterThan(darkClimate.temperatureCelsius),
      );
      expect(
        litResult.state.plants.single.size,
        greaterThan(farResult.state.plants.single.size),
      );
    },
  );
}
