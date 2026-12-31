import 'package:flutter_test/flutter_test.dart';
import 'package:growcrafter_academy/core/economy/inventory.dart';
import 'package:growcrafter_academy/core/economy/wallet.dart';
import 'package:growcrafter_academy/core/events/game_event.dart';
import 'package:growcrafter_academy/core/legal/possession_policy.dart';
import 'package:growcrafter_academy/core/random/seeded_rng.dart';
import 'package:growcrafter_academy/core/state/game_state.dart';
import 'package:growcrafter_academy/core/state/save_migrator.dart';
import 'package:growcrafter_academy/core/state/save_restore_validator.dart';

Map<String, Object?> _validSave() => GameState.initial(
  nowUtc: DateTime.utc(2026, 12, 31),
  rng: SeededRng(73),
).toJson();

void main() {
  group('save schema edge cases', () {
    test('rejects unknown future and invalid schema versions', () {
      expect(
        () => SaveMigrator.migrate({
          'schemaVersion': SaveMigrator.currentVersion + 1,
        }),
        throwsFormatException,
      );
      expect(
        () => SaveMigrator.migrate({'schemaVersion': 0}),
        throwsFormatException,
      );
      expect(
        () => SaveMigrator.migrate({'schemaVersion': '10'}),
        throwsFormatException,
      );
    });

    test('rejects corrupted nested save structures', () {
      final invalidSettings = _validSave()..['settings'] = 'corrupted';
      expect(() => GameState.fromJson(invalidSettings), throwsFormatException);

      final invalidRoom = _validSave()
        ..['room'] = <String, Object?>{
          'plantSlots': 3,
          'tent': null,
          'equipment': <String, Object?>{},
          'environment': 'not-an-object',
        };
      expect(() => GameState.fromJson(invalidRoom), throwsFormatException);
    });

    test(
      'rejects malformed migration payloads instead of silently repairing them',
      () {
        expect(
          () => SaveMigrator.migrate({
            'schemaVersion': 9,
            'smartMonitor': 'not-an-object',
          }),
          throwsFormatException,
        );
        expect(
          () => SaveMigrator.migrate({
            'schemaVersion': 7,
            'inventory': 'not-an-array',
          }),
          throwsFormatException,
        );
      },
    );
  });

  group('wallet save validation', () {
    test('GameState rejects a negative persisted wallet balance', () {
      final save = _validSave();
      final wallet = Map<String, Object?>.from(
        save['wallet']! as Map<String, Object?>,
      )..['coins'] = -1;
      save['wallet'] = wallet;

      expect(() => GameState.fromJson(save), throwsFormatException);
    });

    test('Wallet.fromJson rejects negative ledger amounts and balances', () {
      final base = {
        'atUtc': '2026-12-31T00:00:00.000Z',
        'direction': 'credit',
        'reason': 'jobPay',
        'amount': 10,
        'balanceAfter': 10,
      };
      expect(
        () => Wallet.fromJson({
          'coins': 10,
          'ledger': [
            {...base, 'amount': -10},
          ],
        }),
        throwsFormatException,
      );
      expect(
        () => Wallet.fromJson({'coins': -1, 'ledger': <Object?>[]}),
        throwsFormatException,
      );
    });
  });

  group('inventory and possession quantity validation', () {
    test('rejects zero or negative inventory quantities', () {
      for (final quantity in [0, -1]) {
        expect(
          () => InventoryEntry.fromJson({
            'itemId': 'substrate_mix',
            'quantity': quantity,
          }),
          throwsFormatException,
        );
      }
    });

    test('rejects negative and non-finite remaining inventory units', () {
      for (final units in [-0.1, double.nan, double.infinity]) {
        expect(
          () => InventoryEntry.fromJson({
            'itemId': 'substrate_mix',
            'quantity': 1,
            'remainingUnits': units,
          }),
          throwsFormatException,
        );
      }
    });

    test('rejects invalid stored possession weights from save records', () {
      for (final weight in [0, -1, double.nan, double.infinity]) {
        expect(
          () => StoredHarvest.fromJson({
            'id': 'harvest_1',
            'strainId': 'strain_a',
            'dryWeightGrams': weight,
          }),
          throwsFormatException,
        );
      }
      expect(() => assessPossession(-0.1), throwsArgumentError);
      expect(() => assessPossession(double.nan), throwsArgumentError);
      expect(() => assessPossession(double.infinity), throwsArgumentError);
    });

    test('ignores malformed persisted possession weights in aggregation', () {
      final total = storedDryWeightFromSaveRecords([
        {'stage': 'stored', 'storedWeightGrams': 12.5},
        {'stage': 'stored', 'storedWeightGrams': -3},
        {'stage': 'completed', 'storedWeightGrams': double.infinity},
        {'stage': 'stored', 'storedWeightGrams': double.nan},
      ]);

      expect(total, 12.5);
    });
  });

  group('save schema migration edge cases', () {
    test('migration preserves unknown metadata without mutating its input', () {
      final source = <String, Object?>{
        'schemaVersion': 9,
        'customMetadata': <String, Object?>{'origin': 'legacy'},
      };
      final migrated = SaveMigrator.migrate(source);

      expect(migrated['schemaVersion'], SaveMigrator.currentVersion);
      expect(migrated['customMetadata'], source['customMetadata']);
      expect(migrated['smartMonitor'], isA<Map<String, Object?>>());
      expect(source, {
        'schemaVersion': 9,
        'customMetadata': <String, Object?>{'origin': 'legacy'},
      });
    });

    test('migrating the current schema is deterministic and idempotent', () {
      final first = SaveMigrator.migrate(_validSave());
      final second = SaveMigrator.migrate(first);

      expect(second, first);
    });

    test('rejects malformed settings keys during v2 migration', () {
      expect(
        () => SaveMigrator.migrate({
          'schemaVersion': 2,
          'settings': <Object, Object?>{1: 'invalid-key'},
        }),
        throwsFormatException,
      );
    });
  });

  group('save restore timestamp validation', () {
    GameState stateWithDates(DateTime createdAt, DateTime lastSeen) {
      final json = GameState.initial(
        nowUtc: createdAt,
        rng: SeededRng(91),
      ).toJson()..['lastSeenUtc'] = lastSeen.toUtc().toIso8601String();
      return GameState.fromJson(json);
    }

    test('accepts the exact future clock-skew boundary', () {
      final state = stateWithDates(
        DateTime.utc(2026, 12, 31),
        DateTime.utc(2026, 12, 31, 0, 5),
      );

      expect(
        SaveRestoreValidator.inspect(
          state: state,
          nowUtc: DateTime.utc(2026, 12, 31),
        ),
        isEmpty,
      );
    });

    test('reports future creation and last-seen timestamps independently', () {
      final state = stateWithDates(
        DateTime.utc(2026, 12, 31, 0, 10),
        DateTime.utc(2026, 12, 31, 0, 11),
      );

      expect(
        SaveRestoreValidator.inspect(
          state: state,
          nowUtc: DateTime.utc(2026, 12, 31),
        ),
        [
          SaveRestoreWarningReason.createdAtInFuture,
          SaveRestoreWarningReason.lastSeenInFuture,
        ],
      );
    });
  });
}
