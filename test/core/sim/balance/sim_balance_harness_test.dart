import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:growcrafter_academy/core/sim/balance/sim_balance_harness.dart';
import 'package:growcrafter_academy/core/sim/genetics/strain_catalog.dart';

void main() {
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
