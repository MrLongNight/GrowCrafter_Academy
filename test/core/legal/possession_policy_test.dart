import 'package:flutter_test/flutter_test.dart';
import 'package:growcrafter_academy/core/legal/cang_rules.dart';
import 'package:growcrafter_academy/core/legal/possession_policy.dart';

void main() {
  group('assessPossession', () {
    test('classifies the legal and administrative thresholds exactly', () {
      expect(assessPossession(0).status, PossessionStatus.legal);
      expect(
        assessPossession(maximumResidencePossessionGrams).status,
        PossessionStatus.legal,
      );
      expect(
        assessPossession(50.01).status,
        PossessionStatus.administrativeOffense,
      );
      expect(
        assessPossession(criminalResidencePossessionThresholdGrams).status,
        PossessionStatus.administrativeOffense,
      );
      expect(assessPossession(60.01).status, PossessionStatus.criminal);
    });

    test('rejects invalid possession weights', () {
      expect(() => assessPossession(-1), throwsArgumentError);
      expect(() => assessPossession(double.nan), throwsArgumentError);
    });
  });

  group('storedDryWeightFromSaveRecords', () {
    test('counts stored and completed batches but not active batches', () {
      final total = storedDryWeightFromSaveRecords([
        {'id': 'stored', 'stage': 'stored', 'storedWeightGrams': 31.5},
        {'id': 'completed', 'stage': 'completed', 'storedWeightGrams': 20.0},
        {'id': 'drying', 'stage': 'drying', 'storedWeightGrams': 80.0},
        {'id': 'curing', 'stage': 'curing', 'storedWeightGrams': 40.0},
      ]);

      expect(total, 51.5);
      expect(total > maximumResidencePossessionGrams, isTrue);
    });

    test(
      'uses the legacy dry-weight fallback and ignores malformed weights',
      () {
        expect(
          storedDryWeightFromSaveRecords([
            {'stage': 'stored', 'dryWeightGrams': 50},
            {'stage': 'completed', 'storedWeightGrams': double.nan},
            {'stage': 'stored', 'storedWeightGrams': -1},
            {'stage': 'spoiled', 'storedWeightGrams': 100},
            null,
          ]),
          50,
        );
      },
    );
  });

  group('disposeSurplus', () {
    final harvests = [
      StoredHarvest(id: 'a', strainId: 'strain_a', dryWeightGrams: 35),
      StoredHarvest(id: 'b', strainId: 'strain_b', dryWeightGrams: 25),
    ];

    test('keeps the player-selected portions and emits a disposal event', () {
      final result = disposeSurplus(
        harvests: harvests,
        gramsToKeepByHarvestId: {'a': 30, 'b': 20},
      );

      expect(result.remainingGrams, 50);
      expect(result.disposedGrams, 10);
      expect(result.remainingHarvests.map((item) => item.dryWeightGrams), [
        30,
        20,
      ]);
      expect(result.event?.disposedGrams, 10);
      expect(result.event?.remainingGrams, 50);
    });

    test('does not alter a legal amount or emit an event', () {
      final result = disposeSurplus(
        harvests: [harvests.first],
        gramsToKeepByHarvestId: {},
      );
      expect(result.remainingGrams, 35);
      expect(result.disposedGrams, 0);
      expect(result.event, isNull);
    });

    test('rejects selections that remain above the legal limit', () {
      expect(
        () => disposeSurplus(
          harvests: harvests,
          gramsToKeepByHarvestId: {'a': 35, 'b': 25},
        ),
        throwsStateError,
      );
    });

    test('requires explicit selection for every stored harvest', () {
      expect(
        () => disposeSurplus(
          harvests: harvests,
          gramsToKeepByHarvestId: {'a': 20},
        ),
        throwsArgumentError,
      );
    });
  });

  test('stored harvest records round-trip through JSON', () {
    final harvest = StoredHarvest(
      id: 'harvest_1',
      strainId: 'strain_a',
      dryWeightGrams: 42.5,
    );
    expect(StoredHarvest.fromJson(harvest.toJson()).toJson(), harvest.toJson());
  });
}
