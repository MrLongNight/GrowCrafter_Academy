import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:growcrafter_academy/core/sim/balance/sim_balance_harness.dart';
import 'package:growcrafter_academy/core/sim/genetics/strain_catalog.dart';
import 'package:growcrafter_academy/core/sim/plant_state.dart';

void main() {
  test('keeps feminized plants on 12/12 after entering preflower', () {
    final catalog = StrainCatalog.fromJsonString(
      File('game_assets/runtime/data/strains.json').readAsStringSync(),
    );
    final strain = catalog.availableForMvp.firstWhere(
      (entry) => entry.id == 'amber_drift',
    );
    final plant = PlantState(
      id: 'preflower-test',
      strainId: strain.id,
      phenotype: const {},
      stage: PlantStage.preflower,
      ageSimSeconds: 35 * 86400,
      size: 0.5,
      moisture: 60,
      nutrients: 60,
      health: 100,
      stress: 0,
      potSizeLiters: 10,
      careStats: const {'stageStartedAtSeconds': 30 * 86400},
    );

    expect(
      SimBalanceHarness.floweringHoursPerDay(plant: plant, strain: strain),
      12,
    );
  });

  test('keeps vegetative feminized plants on 18/6 before transition', () {
    final catalog = StrainCatalog.fromJsonString(
      File('game_assets/runtime/data/strains.json').readAsStringSync(),
    );
    final strain = catalog.availableForMvp.firstWhere(
      (entry) => entry.id == 'amber_drift',
    );
    final plant = PlantState(
      id: 'vegetative-test',
      strainId: strain.id,
      phenotype: const {},
      stage: PlantStage.vegetative,
      ageSimSeconds: 10 * 86400,
      size: 0.5,
      moisture: 60,
      nutrients: 60,
      health: 100,
      stress: 0,
      potSizeLiters: 10,
      careStats: const {'stageStartedAtSeconds': 0},
    );

    expect(
      SimBalanceHarness.floweringHoursPerDay(plant: plant, strain: strain),
      18,
    );
  });

  test('mini balancing report is formatted and deterministic', () {
    final catalog = StrainCatalog.fromJsonString(
      File('game_assets/runtime/data/strains.json').readAsStringSync(),
    );

    final first = SimBalanceHarness.run(
      catalog: catalog,
      seedCount: 5,
      strategies: [BalanceStrategy.perfect],
    );
    final second = SimBalanceHarness.run(
      catalog: catalog,
      seedCount: 5,
      strategies: [BalanceStrategy.perfect],
    );

    expect(first, second);
    expect(first, contains('# Simulation balance report'));
    expect(first, contains('| perfect | 5 |'));
    expect(first, contains('Death rate'));
    expect(first, contains('Alive unfinished'));
    expect(first, contains('\\n| Strategy |'));
    expect(first, isNot(contains(r'\\n| Strategy |')));
    final divider = first
        .split('\\n')
        .singleWhere((line) => line.startsWith('|---|'));
    expect(divider.split('|'), hasLength(10));
  });

  test('runs all six strategies against the same seed catalogue', () {
    final catalog = StrainCatalog.fromJsonString(
      File('game_assets/runtime/data/strains.json').readAsStringSync(),
    );

    final report = SimBalanceHarness.run(
      catalog: catalog,
      seedCount: 1,
      strategies: BalanceStrategy.values,
    );

    for (final strategy in BalanceStrategy.values) {
      expect(report, contains('| ${strategy.name} | 1 |'));
    }
  });

  test('rejects a catalogue without selectable MVP strains', () {
    expect(
      () => SimBalanceHarness.run(
        catalog: StrainCatalog([]),
        seedCount: 1,
        strategies: [BalanceStrategy.perfect],
      ),
      throwsStateError,
    );
  });

  test('rejects empty seed counts and strategy lists', () {
    final catalog = StrainCatalog.fromJsonString(
      File('game_assets/runtime/data/strains.json').readAsStringSync(),
    );

    expect(
      () => SimBalanceHarness.run(
        catalog: catalog,
        seedCount: 0,
        strategies: [BalanceStrategy.perfect],
      ),
      throwsArgumentError,
    );
    expect(
      () => SimBalanceHarness.run(
        catalog: catalog,
        seedCount: 5,
        strategies: const [],
      ),
      throwsArgumentError,
    );
  });
}
