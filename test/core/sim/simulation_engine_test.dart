import 'dart:io';
// M8.7 integration: included in the unified formatting and quality check.

import 'package:flutter_test/flutter_test.dart';
import 'package:growcrafter_academy/core/journal/grow_journal.dart';
import 'package:growcrafter_academy/core/random/seeded_rng.dart';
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
      File('assets/data/strains.json').readAsStringSync(),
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

  test('records and persists two environmental journal samples per day', () {
    final initial = GameState.initial(
      nowUtc: DateTime.utc(2026, 12, 9),
      rng: SeededRng(19),
    );

    final result = const SimulationEngine().advance(
      initial,
      const Duration(hours: 13),
    );
    final rawJournal = result.state.journal.single! as Map;
    expect(rawJournal['recordType'], 'growJournal');
    final journal = GrowJournal.fromJson(Map<String, Object?>.from(rawJournal));

    expect(journal.samples, hasLength(2));
    expect(
      journal.samples.last.timeSeconds - journal.samples.first.timeSeconds,
      greaterThanOrEqualTo(const Duration(hours: 12).inSeconds),
    );
    final restored = GameState.fromJson(result.state.toJson());
    final restoredRecord = restored.journal.single! as Map;
    expect(
      GrowJournal.fromJson(Map<String, Object?>.from(restoredRecord)).samples,
      hasLength(2),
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
}
Formatted 1 file (1 changed) in 0.01 seconds.
